from datetime import datetime
from decimal import Decimal
from typing import Annotated, Literal

from pydantic import BaseModel, ConfigDict, Field, field_validator

Id = Annotated[int, Field(gt=0, le=2147483647)]
TeaType = Literal["sheng", "shou"]


class OrderItem(BaseModel):
    product_id: Id
    quantity: Id


class NewOrder(BaseModel):
    model_config = ConfigDict(
        str_strip_whitespace=True,
        json_schema_extra={"examples": [{
            "customer_id": 1,
            "delivery_street": "вул. Борщагівська, 144",
            "delivery_postal_code": "03056",
            "items": [{"product_id": 1, "quantity": 2}, {"product_id": 2, "quantity": 1}],
        }]},
    )
    customer_id: Id
    delivery_street: str = Field(min_length=1, max_length=150, examples=["вул. Борщагівська, 144"])
    delivery_postal_code: str = Field(pattern=r"^[0-9]{5}$", examples=["03056"])
    items: list[OrderItem] = Field(min_length=1)

    @field_validator("items")
    @classmethod
    def check_items(cls, items):
        if len({i.product_id for i in items}) != len(items):
            raise ValueError("Вкажіть кожен товар один раз і задайте кількість")
        return items


class Product(BaseModel):
    product_id: int
    sku: str
    name: str
    tea_type: TeaType
    form: str
    harvest_year: int
    weight_g: int
    price: Decimal
    stock_qty: int
    producer: str


class ItemDetails(OrderItem):
    product_name: str
    unit_price: Decimal


class OrderInfo(BaseModel):
    order_id: int
    customer_id: int
    order_date: datetime
    status: str
    delivery_street: str
    delivery_postal_code: str
    total: Decimal


class OrderDetails(OrderInfo):
    customer_name: str
    city: str
    items: list[ItemDetails]


class CancelledOrder(BaseModel):
    order_id: int
    status: str


class SalesRow(BaseModel):
    tea_type: TeaType
    product_id: int
    name: str
    units: int
    revenue: Decimal
    position: int
