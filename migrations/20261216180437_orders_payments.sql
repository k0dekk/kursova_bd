BEGIN;

CREATE TABLE orders (
    order_id             SERIAL PRIMARY KEY,
    customer_id          INTEGER NOT NULL REFERENCES customers (customer_id),
    order_date           TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status               VARCHAR(20) NOT NULL DEFAULT 'new'
                         CHECK (status IN ('new', 'paid', 'shipped', 'delivered', 'cancelled')),
    delivery_street      VARCHAR(150) NOT NULL CHECK (btrim(delivery_street) <> ''),
    delivery_postal_code CHAR(5) NOT NULL REFERENCES postal_codes (postal_code)
);

CREATE TABLE order_items (
    order_id     INTEGER REFERENCES orders (order_id) ON DELETE CASCADE,
    product_id   INTEGER REFERENCES products (product_id),
    product_name VARCHAR(100) NOT NULL,
    quantity     INTEGER NOT NULL CHECK (quantity > 0),
    unit_price   NUMERIC(10, 2) NOT NULL CHECK (unit_price > 0),
    PRIMARY KEY (order_id, product_id)
);

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id   INTEGER NOT NULL UNIQUE REFERENCES orders (order_id),
    amount     NUMERIC(10, 2) NOT NULL CHECK (amount > 0),
    method     VARCHAR(20) NOT NULL CHECK (method IN ('card', 'cash_on_delivery', 'bank_transfer')),
    status     VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'refunded')),
    paid_at    TIMESTAMP
);

COMMIT;
