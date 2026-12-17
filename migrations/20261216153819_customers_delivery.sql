BEGIN;

CREATE TABLE customers (
    customer_id   SERIAL PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    phone         VARCHAR(20),
    registered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE postal_codes (
    postal_code CHAR(5) PRIMARY KEY CHECK (postal_code ~ '^[0-9]{5}$'),
    city        VARCHAR(100) NOT NULL
);

COMMIT;
