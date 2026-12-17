from pathlib import Path
from uuid import uuid4

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine

from src.db import get_engine
from src.main import app

ROOT = Path(__file__).resolve().parents[2]


@pytest.fixture(scope="session")
def test_engine():
    name = "puer_test_" + uuid4().hex
    url = get_engine().url
    admin = create_engine(url.set(database="postgres"), isolation_level="AUTOCOMMIT")
    engine = create_engine(url.set(database=name))
    with admin.connect() as conn:
        conn.exec_driver_sql(f'CREATE DATABASE "{name}"')
        try:
            with engine.connect().execution_options(isolation_level="AUTOCOMMIT") as db:
                for migration in sorted((ROOT / "migrations").glob("*.sql")):
                    db.exec_driver_sql(migration.read_text(encoding="utf-8"))
            yield engine
        finally:
            engine.dispose()
            conn.exec_driver_sql(f'DROP DATABASE "{name}"')
    admin.dispose()


@pytest.fixture
def db(test_engine):
    with test_engine.begin() as conn:
        conn.exec_driver_sql("TRUNCATE payments, order_items, orders, customers, postal_codes, "
                             "products, product_flavors, flavors, producers, regions, prefectures RESTART IDENTITY")
        conn.exec_driver_sql(Path(__file__).with_name("data.sql").read_text(encoding="utf-8"))
    return test_engine


@pytest.fixture
def client(db):
    app.dependency_overrides[get_engine] = lambda: db
    try:
        with TestClient(app) as http:
            yield http
    finally:
        del app.dependency_overrides[get_engine]


@pytest.fixture
def payload():
    return {
        "customer_id": 1,
        "delivery_street": "вул. Лісова, 5",
        "delivery_postal_code": "01001",
        "items": [{"product_id": 1, "quantity": 2}, {"product_id": 2, "quantity": 1}],
    }
