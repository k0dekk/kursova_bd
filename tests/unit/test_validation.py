from decimal import Decimal

import pytest
from pydantic import ValidationError

from src.orders import order_total
from src.schemas import NewOrder


def test_total():
    lines = [{"unit_price": Decimal("10.10"), "quantity": 3},
             {"unit_price": Decimal("2.05"), "quantity": 2}]
    assert order_total(lines) == Decimal("34.40")


@pytest.mark.parametrize("change", [
    {"items": []},
    {"items": [{"product_id": 1, "quantity": 0}]},
    {"items": [{"product_id": 1, "quantity": -1}]},
    {"items": [{"product_id": 1, "quantity": 1}] * 2},
    {"customer_id": 0},
    {"delivery_street": "  "},
    {"delivery_postal_code": "1001"},
])
def test_invalid_input(change):
    data = {"customer_id": 1, "delivery_street": "Лісова, 5", "delivery_postal_code": "01001",
            "items": [{"product_id": 1, "quantity": 1}]}
    with pytest.raises(ValidationError):
        NewOrder(**{**data, **change})
