from concurrent.futures import ThreadPoolExecutor
from threading import Barrier


def test_last_packages(client, db, payload):
    start = Barrier(2)

    def buy(customer):
        start.wait(timeout=10)
        return client.post("/orders", json={**payload, "customer_id": customer}).status_code

    with ThreadPoolExecutor(max_workers=2) as pool:
        assert sorted(pool.map(buy, [1, 2])) == [201, 409]
    with db.connect() as conn:
        assert conn.exec_driver_sql("SELECT count(*) FROM orders").scalar() == 1
        assert conn.exec_driver_sql("SELECT stock_qty FROM products WHERE product_id = 1").scalar() == 1


def test_parallel_cancellations(client, db, payload):
    oid = client.post("/orders", json=payload).json()["order_id"]
    start = Barrier(2)

    def cancel(_):
        start.wait(timeout=10)
        return client.patch(f"/orders/{oid}/cancel").status_code

    with ThreadPoolExecutor(max_workers=2) as pool:
        assert sorted(pool.map(cancel, [1, 2])) == [200, 409]
    with db.connect() as conn:
        assert conn.exec_driver_sql("SELECT stock_qty FROM products WHERE product_id = 1").scalar() == 3
