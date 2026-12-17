from decimal import Decimal


def test_catalog(client):
    params = {"tea_type": "sheng", "max_price": 160, "harvest_year": 2021, "limit": 1}
    first = client.get("/products", params=params).json()
    assert len(first) == 1 and first[0]["sku"] == "T3"
    assert first[0]["producer"] == "Tea Works"
    params["offset"] = 1
    assert client.get("/products", params=params).json()[0]["sku"] == "T1"
    assert client.get("/products?tea_type=green").status_code == 422


def test_history(client, db, payload):
    first = client.post("/orders", json=payload).json()["order_id"]
    with db.begin() as conn:
        conn.exec_driver_sql("UPDATE products SET price = 900 WHERE product_id = 1")
    second = client.post("/orders", json={**payload, "items": [{"product_id": 1, "quantity": 1}]})
    rows = client.get("/customers/1/orders?limit=1").json()
    assert len(rows) == 1 and rows[0]["order_id"] == second.json()["order_id"]
    old = client.get("/customers/1/orders?offset=1").json()[0]
    assert old["order_id"] == first and Decimal(old["total"]) == 501
    assert client.get("/customers/2/orders").json() == []


def test_sales(client, db):
    with db.begin() as conn:
        conn.exec_driver_sql("""
            INSERT INTO orders (customer_id, delivery_street, delivery_postal_code, status)
            VALUES (1,'Лісова','01001','paid'), (1,'Лісова','01001','paid'),
                   (2,'Лісова','01001','new'), (2,'Лісова','01001','cancelled'),
                   (1,'Лісова','01001','paid');
            INSERT INTO order_items VALUES
                (1,1,'Шен 1',2,100), (1,2,'Шу 2',1,80), (1,3,'Шен 3',1,300),
                (1,4,'Шен 4',1,250), (1,5,'Шен 5',1,200), (2,1,'Шен 1',1,100),
                (3,5,'Шен 5',2,900), (4,5,'Шен 5',2,900), (5,5,'Шен 5',2,900);
            INSERT INTO payments (order_id, amount, method, status, paid_at) VALUES
                (1,1030,'card','completed','2026-11-01 00:00'),
                (2,100,'card','completed','2026-11-30 23:59'),
                (3,1800,'card','pending',NULL),
                (4,1800,'card','refunded','2026-11-09'),
                (5,1800,'card','completed','2026-12-01 00:00');
        """)
    params = {"start": "2026-11-01", "end": "2026-11-30"}
    rows = client.get("/stats/top-products", params=params).json()
    assert [(r["product_id"], r["position"], Decimal(r["revenue"])) for r in rows] == [
        (1, 1, 300), (3, 2, 300), (4, 3, 250), (2, 1, 80)]
    params["min_units"] = 2
    assert client.get("/stats/top-products", params=params).json() == [rows[0]]
    params["start"] = "2026-12-01"
    assert client.get("/stats/top-products", params=params).status_code == 422
