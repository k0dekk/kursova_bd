import pytest


def state(db):
    with db.connect() as conn:
        row = conn.exec_driver_sql("""
            SELECT (SELECT count(*) FROM orders), (SELECT count(*) FROM order_items),
                   (SELECT stock_qty FROM products WHERE product_id = 1),
                   (SELECT stock_qty FROM products WHERE product_id = 2)
        """).one()
        return tuple(row)


def test_order_cycle(client, db, payload):
    response = client.post("/orders", json=payload)
    assert response.status_code == 201, response.text
    order = response.json()
    assert order["total"] == "501.00" and order["status"] == "new"
    assert order["customer_name"] == "Іван" and order["city"] == "Київ"
    assert order["items"][0]["unit_price"] == "150.50"
    assert len(order["items"]) == 2
    assert state(db) == (1, 2, 1, 4)
    url = f"/orders/{order['order_id']}"
    assert client.delete(url).status_code == 409
    assert client.patch(url + "/cancel").json()["status"] == "cancelled"
    assert state(db) == (1, 2, 3, 5)
    assert client.patch(url + "/cancel").status_code == 409
    assert client.delete(url).status_code == 204
    assert state(db) == (0, 0, 3, 5)
    assert client.delete(url).status_code == 404


@pytest.mark.parametrize("change, code", [
    ({"customer_id": 999}, 404),
    ({"delivery_postal_code": "99999"}, 404),
    ({"items": [{"product_id": 999, "quantity": 1}]}, 404),
    ({"items": [{"product_id": 1, "quantity": 4}]}, 409),
    ({"items": [{"product_id": 5, "quantity": 1}]}, 409),
    ({"items": []}, 422),
])
def test_rejected_order(client, db, payload, change, code):
    assert client.post("/orders", json={**payload, **change}).status_code == code
    assert state(db) == (0, 0, 3, 5)


def test_payment_protects_order(client, db, payload):
    oid = client.post("/orders", json=payload).json()["order_id"]
    with db.begin() as conn:
        conn.exec_driver_sql("INSERT INTO payments (order_id, amount, method) "
                             "VALUES (%s, 501, 'cash_on_delivery')", (oid,))
    assert client.patch(f"/orders/{oid}/cancel").status_code == 409
    assert state(db) == (1, 2, 1, 4)


def test_rollback_after_stock_change(client, db, payload):
    with db.begin() as conn:
        conn.exec_driver_sql("ALTER TABLE order_items ADD CONSTRAINT fail_second CHECK (product_id <> 2)")
    try:
        response = client.post("/orders", json=payload)
        assert response.status_code == 409
        assert "CHECK" in response.json()["detail"]
        assert state(db) == (0, 0, 3, 5)
        with db.connect() as conn:
            assert conn.exec_driver_sql("SELECT is_called FROM orders_order_id_seq").scalar()
    finally:
        with db.begin() as conn:
            conn.exec_driver_sql("ALTER TABLE order_items DROP CONSTRAINT fail_second")
