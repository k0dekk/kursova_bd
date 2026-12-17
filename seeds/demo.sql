BEGIN;

-- Числові посилання з лабораторної розраховані на початкову нумерацію.
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM products) OR EXISTS (SELECT 1 FROM customers)
       OR EXISTS (SELECT 1 FROM prefectures) OR EXISTS (SELECT 1 FROM flavors)
       OR EXISTS (SELECT 1 FROM postal_codes) THEN
        RAISE EXCEPTION 'Demo data requires an empty shop';
    END IF;
END $$;

ALTER SEQUENCE customers_customer_id_seq RESTART WITH 1;
ALTER SEQUENCE products_product_id_seq RESTART WITH 1;
ALTER SEQUENCE orders_order_id_seq RESTART WITH 1;

INSERT INTO prefectures (name) VALUES
    ('Сішуанбаньна'), ('Пуер'), ('Ліньцан');

INSERT INTO regions (name, prefecture_id)
SELECT v.region, pf.prefecture_id
FROM (VALUES ('Іу', 'Сішуанбаньна'), ('Менхай', 'Сішуанбаньна'), ('Цзінмай', 'Пуер'),
             ('Менку', 'Ліньцан'), ('Улян', 'Пуер')) AS v(region, prefecture)
JOIN prefectures AS pf ON pf.name = v.prefecture;

INSERT INTO producers (name, region_id)
SELECT v.producer, r.region_id
FROM (VALUES ('Yiwu Tea Works', 'Іу'), ('Menghai Tea Works', 'Менхай'),
             ('Jingmai Tea Works', 'Цзінмай'), ('Lincang Tea Works', 'Менку'),
             ('Wuliang Tea Works', 'Улян')) AS v(producer, region)
JOIN regions AS r ON r.name = v.region;

INSERT INTO flavors (name) VALUES
    ('медовий'), ('квітковий'), ('землистий'), ('горіховий'), ('фруктовий'),
    ('деревний'), ('камфорний'), ('какао'), ('трав’яний');

INSERT INTO postal_codes (postal_code, city) VALUES
    ('01001', 'Київ'), ('02000', 'Київ'), ('03056', 'Київ'), ('03134', 'Київ'),
    ('23100', 'Жмеринка'), ('45000', 'Ковель');

INSERT INTO customers (full_name, email, phone, registered_at) VALUES
    ('Олександр Оксюк',   'oleksandr.o@example.com', '+3800000001', '2026-01-14 10:20'),
    ('Володимир Потужний', 'volodymyr@example.com',    '+3800000002', '2026-03-02 14:05'),
    ('Артем Романюк',     'artem.r@example.com',     NULL,          '2026-05-19 09:40'),
    ('Артем Прокопюк',    'artem.p@example.com',     '+3800000004', '2026-07-08 18:30'),
    ('Олександр Баняк',   'oleksandr.b@example.com', '+3800000005', '2026-08-23 12:15'),
    ('Остап Бігудь',      'ostap@example.com',       NULL,          '2026-10-11 16:50');

INSERT INTO products (sku, name, tea_type, form, harvest_year, weight_g, price, stock_qty, producer_id)
SELECT v.sku, v.name, v.tea_type, v.form, v.harvest_year, v.weight_g, v.price, v.stock_qty, pr.producer_id
FROM (VALUES
    ('PU-001', 'Шен Іу',       'sheng', 'bing',  2021, 200, 520, 18, 'Yiwu Tea Works'),
    ('PU-002', 'Шу Менхай',    'shou',  'bing',  2022, 200, 400, 30, 'Menghai Tea Works'),
    ('PU-003', 'Шен Цзінмай',  'sheng', 'tuo',   2020, 150, 750, 9,  'Jingmai Tea Works'),
    ('PU-004', 'Шу Булан',     'shou',  'zhuan', 2019, 250, 600, 15, 'Menghai Tea Works'),
    ('PU-005', 'Шу Ліньцан',   'shou',  'loose', 2023, 100, 420, 21, 'Lincang Tea Works'),
    ('PU-006', 'Шен Менку',    'sheng', 'bing',  2021, 200, 650, 11, 'Lincang Tea Works'),
    ('PU-007', 'Шу Іу',        'shou',  'tuo',   2024, 100, 320, 25, 'Yiwu Tea Works'),
    ('PU-008', 'Шен Улян',     'sheng', 'bing',  2023, 200, 540, 10, 'Wuliang Tea Works')
) AS v(sku, name, tea_type, form, harvest_year, weight_g, price, stock_qty, producer_name)
JOIN producers AS pr ON pr.name = v.producer_name
ORDER BY v.sku;

INSERT INTO product_flavors (product_id, flavor_id)
SELECT p.product_id, f.flavor_id
FROM (VALUES
    ('PU-001', 'медовий'),   ('PU-001', 'квітковий'),
    ('PU-002', 'землистий'), ('PU-002', 'горіховий'),
    ('PU-003', 'медовий'),   ('PU-003', 'фруктовий'),
    ('PU-004', 'деревний'),  ('PU-004', 'камфорний'),
    ('PU-005', 'какао'),     ('PU-005', 'землистий'),
    ('PU-006', 'фруктовий'), ('PU-006', 'трав’яний'),
    ('PU-007', 'горіховий'), ('PU-007', 'какао'),
    ('PU-008', 'квітковий'), ('PU-008', 'трав’яний')
) AS v(sku, flavor)
JOIN products AS p ON p.sku = v.sku
JOIN flavors AS f ON f.name = v.flavor;

INSERT INTO orders (customer_id, order_date, status, delivery_street, delivery_postal_code) VALUES
    (1, '2026-11-03 10:00', 'delivered', 'вул. Борщагівська, 144', '03056'),
    (2, '2026-11-05 11:00', 'delivered', 'вул. Олекси Тихого, 8',  '03134'),
    (3, '2026-11-07 12:00', 'delivered', 'вул. Ковельська, 15',    '45000'),
    (5, '2026-11-18 15:00', 'new',       'вул. Леніна, 3',         '02000'),
    (4, '2026-11-09 09:00', 'cancelled', 'вул. Перемоги, 10',      '23100'),
    (1, '2026-11-12 14:00', 'delivered', 'вул. Борщагівська, 144', '03056'),
    (2, '2026-11-15 10:00', 'shipped',   'вул. Олекси Тихого, 8',  '03134'),
    (5, '2026-11-20 16:00', 'new',       'вул. Леніна, 3',         '02000'),
    (3, '2026-11-22 10:00', 'paid',      'вул. Незалежності, 21',  '01001');

INSERT INTO order_items (order_id, product_id, product_name, quantity, unit_price) VALUES
    (1, 1, 'Шен Іу', 2, 500), (1, 2, 'Шу Менхай', 1, 400),
    (2, 3, 'Шен Цзінмай', 2, 750),
    (3, 2, 'Шу Менхай', 1, 400), (3, 4, 'Шу Булан', 1, 600),
    (4, 1, 'Шен Іу', 1, 520),
    (5, 3, 'Шен Цзінмай', 1, 750),
    (6, 5, 'Шу Ліньцан', 2, 420),
    (7, 4, 'Шу Булан', 1, 600), (7, 6, 'Шен Менку', 1, 650),
    (8, 8, 'Шен Улян', 1, 540),
    (9, 5, 'Шу Ліньцан', 1, 420), (9, 7, 'Шу Іу', 2, 320);

INSERT INTO payments (order_id, amount, method, status, paid_at) VALUES
    (1, 1400, 'card',             'completed', '2026-11-03 10:05'),
    (2, 1500, 'bank_transfer',    'completed', '2026-11-06 10:00'),
    (3, 1000, 'card',             'completed', '2026-11-07 12:10'),
    (4, 520,  'cash_on_delivery', 'pending',   NULL),
    (5, 750,  'card',             'refunded',  '2026-11-09 09:04'),
    (6, 840,  'card',             'completed', '2026-11-12 14:10'),
    (7, 1250, 'bank_transfer',    'completed', '2026-11-16 11:00'),
    (9, 1060, 'card',             'completed', '2026-11-22 10:04');

COMMIT;
