from decimal import Decimal

from fastapi import HTTPException
from sqlalchemy import select

from .db import customers, items, orders, payments, postal_codes, products


def order_total(lines):
    return sum((line["quantity"] * line["unit_price"] for line in lines), Decimal("0.00"))


def lock_products(conn, ids):
    # Однаковий порядок блокування під час купівлі та скасування.
    return conn.execute(
        select(products).where(products.c.product_id.in_(ids))
        .order_by(products.c.product_id).with_for_update()
    ).mappings().all()


def create_order(conn, data):
    name = conn.scalar(select(customers.c.full_name).where(
        customers.c.customer_id == data.customer_id))
    if name is None:
        raise HTTPException(404, "Покупця не знайдено")
    city = conn.scalar(select(postal_codes.c.city).where(
        postal_codes.c.postal_code == data.delivery_postal_code))
    if city is None:
        raise HTTPException(404, "Невідомий поштовий індекс")

    quantities = {i.product_id: i.quantity for i in data.items}
    selected = lock_products(conn, list(quantities))
    if len(selected) != len(quantities):
        raise HTTPException(404, "Одного з товарів не знайдено")

    lines = []
    for p in selected:
        qty = quantities[p.product_id]
        if qty > p.stock_qty:
            raise HTTPException(409, f"Недостатньо товару {p.sku}. Залишок {p.stock_qty}")
        lines.append({"product_id": p.product_id, "product_name": p.name,
                      "quantity": qty, "unit_price": p.price})

    order = conn.execute(
        orders.insert().values(customer_id=data.customer_id,
                               delivery_street=data.delivery_street,
                               delivery_postal_code=data.delivery_postal_code)
        .returning(*orders.c)
    ).mappings().one()
    for line in lines:
        conn.execute(products.update().where(products.c.product_id == line["product_id"])
                     .values(stock_qty=products.c.stock_qty - line["quantity"]))
        conn.execute(items.insert().values(order_id=order.order_id, **line))
    return {**order, "customer_name": name, "city": city, "items": lines,
            "total": order_total(lines)}


def check_order(conn, order_id, required_status):
    status = conn.scalar(select(orders.c.status).where(
        orders.c.order_id == order_id).with_for_update())
    if status is None:
        raise HTTPException(404, "Замовлення не знайдено")
    if status != required_status:
        raise HTTPException(409, f"Потрібен статус {required_status}, поточний статус {status}")
    payment = conn.scalar(select(payments.c.status).where(payments.c.order_id == order_id))
    if payment is not None:
        raise HTTPException(409, "Замовлення має запис платежу")


def cancel_order(conn, order_id):
    check_order(conn, order_id, "new")
    lines = conn.execute(select(items).where(items.c.order_id == order_id)).all()
    lock_products(conn, [i.product_id for i in lines])
    for line in lines:
        conn.execute(products.update().where(products.c.product_id == line.product_id)
                     .values(stock_qty=products.c.stock_qty + line.quantity))
    conn.execute(orders.update().where(orders.c.order_id == order_id).values(status="cancelled"))
    return {"order_id": order_id, "status": "cancelled"}


def delete_order(conn, order_id):
    check_order(conn, order_id, "cancelled")
    conn.execute(orders.delete().where(orders.c.order_id == order_id))
