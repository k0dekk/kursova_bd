from sqlalchemy import func, select, text

from .db import items, orders, producers, products


def catalog(tea_type, max_price, harvest_year, limit, offset):
    query = (select(products, producers.c.name.label("producer"))
             .join(producers, products.c.producer_id == producers.c.producer_id))
    if tea_type:
        query = query.where(products.c.tea_type == tea_type)
    if max_price is not None:
        query = query.where(products.c.price <= max_price)
    if harvest_year is not None:
        query = query.where(products.c.harvest_year == harvest_year)
    return query.order_by(products.c.price, products.c.product_id).limit(limit).offset(offset)


def history(customer_id, limit, offset):
    return (
        select(orders, func.sum(items.c.quantity * items.c.unit_price).label("total"))
        .join(items, items.c.order_id == orders.c.order_id)
        .where(orders.c.customer_id == customer_id)
        .group_by(orders.c.order_id)
        .order_by(orders.c.order_date.desc(), orders.c.order_id.desc())
        .limit(limit).offset(offset)
    )


top_sales = text("""
    WITH sales AS (
        SELECT p.tea_type, p.product_id, p.name,
               SUM(i.quantity) AS units,
               SUM(i.quantity * i.unit_price) AS revenue
        FROM payments pay
        JOIN orders o ON o.order_id = pay.order_id
        JOIN order_items i ON i.order_id = o.order_id
        JOIN products p ON p.product_id = i.product_id
        WHERE pay.status = 'completed' AND o.status <> 'cancelled'
          AND pay.paid_at >= CAST(:start AS date)
          AND pay.paid_at < CAST(:end AS date) + 1
        GROUP BY p.tea_type, p.product_id, p.name
        HAVING SUM(i.quantity) >= :min_units
    ), ranked AS (
        SELECT sales.*, ROW_NUMBER() OVER (
            PARTITION BY tea_type ORDER BY revenue DESC, product_id
        ) AS position
        FROM sales
    )
    SELECT * FROM ranked WHERE position <= 3 ORDER BY tea_type, position
""")
