INSERT INTO customers (full_name, email) VALUES ('Іван', 'a@example.org'), ('Ірина', 'b@example.org');
INSERT INTO postal_codes VALUES ('01001', 'Київ');
INSERT INTO prefectures (name) VALUES ('Пуер');
INSERT INTO regions (name, prefecture_id) VALUES ('Цзінмай', 1);
INSERT INTO producers (name, region_id) VALUES ('Tea Works', 1);
INSERT INTO products (sku, name, tea_type, form, harvest_year, weight_g, price, stock_qty, producer_id)
VALUES ('T1', 'Шен 1', 'sheng', 'bing', 2021, 100, 150.50, 3, 1),
       ('T2', 'Шу 2', 'shou', 'tuo', 2023, 200, 200, 5, 1),
       ('T3', 'Шен 3', 'sheng', 'bing', 2021, 100, 125, 4, 1),
       ('T4', 'Шен 4', 'sheng', 'loose', 2022, 100, 250, 8, 1),
       ('T5', 'Шен 5', 'sheng', 'bing', 2021, 200, 400, 0, 1);
