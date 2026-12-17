from datetime import date
from decimal import Decimal
from typing import Annotated

from fastapi import Depends, FastAPI, HTTPException, Query
from fastapi.responses import JSONResponse
from sqlalchemy import Engine
from sqlalchemy.exc import IntegrityError

from . import orders, queries, schemas
from .db import get_engine

app = FastAPI(title="Магазин пуеру")
Database = Annotated[Engine, Depends(get_engine)]
Limit = Annotated[int, Query(ge=1, le=100)]
Offset = Annotated[int, Query(ge=0)]


@app.exception_handler(IntegrityError)
async def constraint_error(request, exc):
    messages = {
        "23503": "Пов’язаний запис відсутній або використовується",
        "23505": "Запис уже існує",
        "23514": "Порушено обмеження CHECK",
    }
    detail = messages.get(exc.orig.sqlstate, "Порушено обмеження бази даних")
    return JSONResponse(status_code=409, content={"detail": detail})


@app.post("/orders", status_code=201, response_model=schemas.OrderDetails,
          summary="Оформити замовлення")
def create(data: schemas.NewOrder, db: Database):
    with db.begin() as conn:
        return orders.create_order(conn, data)


@app.patch("/orders/{order_id}/cancel", response_model=schemas.CancelledOrder,
           summary="Скасувати нове замовлення і повернути товар на склад")
def cancel(order_id: schemas.Id, db: Database):
    with db.begin() as conn:
        return orders.cancel_order(conn, order_id)


@app.delete("/orders/{order_id}", status_code=204, summary="Видалити скасоване замовлення")
def delete(order_id: schemas.Id, db: Database):
    with db.begin() as conn:
        orders.delete_order(conn, order_id)


@app.get("/products", response_model=list[schemas.Product], summary="Каталог пуеру")
def products(db: Database, tea_type: schemas.TeaType | None = None,
             max_price: Decimal | None = Query(None, gt=0, max_digits=10, decimal_places=2),
             harvest_year: int | None = Query(None, ge=1950, le=2100),
             limit: Limit = 20, offset: Offset = 0):
    with db.connect() as conn:
        query = queries.catalog(tea_type, max_price, harvest_year, limit, offset)
        return conn.execute(query).mappings().all()


@app.get("/customers/{customer_id}/orders", response_model=list[schemas.OrderInfo],
         summary="Історія замовлень покупця")
def history(customer_id: schemas.Id, db: Database, limit: Limit = 20, offset: Offset = 0):
    with db.connect() as conn:
        return conn.execute(queries.history(customer_id, limit, offset)).mappings().all()


@app.get("/stats/top-products", response_model=list[schemas.SalesRow],
         summary="Три товари з найбільшою виручкою за типом пуеру")
def stats(db: Database, start: date, end: date, min_units: int = Query(1, ge=1)):
    if start > end:
        raise HTTPException(422, "Початок періоду пізніше за кінець")
    with db.connect() as conn:
        params = {"start": start, "end": end, "min_units": min_units}
        return conn.execute(queries.top_sales, params).mappings().all()
