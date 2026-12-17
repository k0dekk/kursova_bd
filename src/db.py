import os
from functools import lru_cache

from sqlalchemy import URL, column, create_engine, table


@lru_cache
def get_engine():
    url = URL.create(
        "postgresql+psycopg",
        username=os.environ["POSTGRES_USER"],
        password=os.environ["POSTGRES_PASSWORD"],
        host=os.environ["DB_HOST"],
        database=os.environ["POSTGRES_DB"],
    )
    return create_engine(url, pool_pre_ping=True)


customers = table("customers", column("customer_id"), column("full_name"))
postal_codes = table("postal_codes", column("postal_code"), column("city"))
producers = table("producers", column("producer_id"), column("name"))
products = table("products", column("product_id"), column("sku"), column("name"),
                 column("tea_type"), column("form"), column("harvest_year"),
                 column("weight_g"), column("price"), column("stock_qty"), column("producer_id"))
orders = table("orders", column("order_id"), column("customer_id"), column("order_date"),
               column("status"), column("delivery_street"), column("delivery_postal_code"))
items = table("order_items", column("order_id"), column("product_id"),
              column("product_name"), column("quantity"), column("unit_price"))
payments = table("payments", column("order_id"), column("status"))
