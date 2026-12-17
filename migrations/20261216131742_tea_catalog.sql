BEGIN;

CREATE TABLE prefectures (
    prefecture_id SERIAL PRIMARY KEY,
    name          VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE regions (
    region_id     SERIAL PRIMARY KEY,
    name          VARCHAR(100) NOT NULL UNIQUE,
    prefecture_id INTEGER NOT NULL REFERENCES prefectures (prefecture_id)
);

CREATE TABLE producers (
    producer_id SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    region_id   INTEGER NOT NULL REFERENCES regions (region_id)
);

CREATE TABLE products (
    product_id   SERIAL PRIMARY KEY,
    sku          VARCHAR(20) NOT NULL UNIQUE,
    name         VARCHAR(100) NOT NULL,
    tea_type     VARCHAR(10) NOT NULL CHECK (tea_type IN ('sheng', 'shou')),
    form         VARCHAR(10) NOT NULL CHECK (form IN ('bing', 'tuo', 'zhuan', 'loose')),
    harvest_year INTEGER NOT NULL CHECK (harvest_year BETWEEN 1950 AND 2100),
    weight_g     INTEGER NOT NULL CHECK (weight_g > 0),
    price        NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    stock_qty    INTEGER NOT NULL DEFAULT 0 CHECK (stock_qty >= 0),
    producer_id  INTEGER NOT NULL REFERENCES producers (producer_id)
);

CREATE TABLE flavors (
    flavor_id SERIAL PRIMARY KEY,
    name      VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE product_flavors (
    product_id INTEGER REFERENCES products (product_id),
    flavor_id  INTEGER REFERENCES flavors (flavor_id),
    PRIMARY KEY (product_id, flavor_id)
);

COMMIT;
