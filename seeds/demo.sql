\encoding UTF8
BEGIN;

SELECT NOT EXISTS (
    SELECT 1 FROM authors UNION ALL SELECT 1 FROM books
    UNION ALL SELECT 1 FROM readers
) AS empty_library \gset

\if :empty_library
INSERT INTO authors (full_name, birth_year, country) VALUES
    ('Олена Коваль', 1983, 'Україна'),
    ('Марко Савчук', 1976, 'Україна'),
    ('Ірина Левчук', 1991, 'Україна'),
    ('Ян Новак', 1980, 'Польща');

INSERT INTO books (isbn, title, genre, publisher, publication_year, language_code, page_count) VALUES
    ('9786170000019', 'Останній трамвай', 'Детектив', 'Берег', 2021, 'uk', 256),
    ('9786170000026', 'Лист із Подолу', 'Детектив', 'Берег', 2022, 'uk', 304),
    ('9786170000033', 'Третій ключ', 'Детектив', 'Вежа', 2020, 'uk', 220),
    ('9786170000040', 'Справа на вокзалі', 'Детектив', 'Вежа', 2023, 'uk', 312),
    ('9786170000057', 'Місто під кригою', 'Фантастика', 'Обрій', 2022, 'uk', 368),
    ('9786170000064', 'Сигнал із орбіти', 'Фантастика', 'Обрій', 2023, 'uk', 288);

INSERT INTO book_authors (book_id, author_id, author_order)
SELECT b.id, a.id, v.pos
FROM (VALUES
    ('Останній трамвай', 'Олена Коваль', 1),
    ('Лист із Подолу', 'Марко Савчук', 1),
    ('Третій ключ', 'Ян Новак', 1),
    ('Справа на вокзалі', 'Олена Коваль', 1),
    ('Місто під кригою', 'Ірина Левчук', 1),
    ('Місто під кригою', 'Марко Савчук', 2),
    ('Сигнал із орбіти', 'Ірина Левчук', 1)
) AS v(title, author, pos)
JOIN books b ON b.title = v.title
JOIN authors a ON a.full_name = v.author;

INSERT INTO copies (book_id, inventory_number, shelf, condition, acquired_on)
SELECT b.id, v.num, v.shelf, v.state, DATE '2024-01-10'
FROM (VALUES
    ('Останній трамвай', 'INV-01', 'A1', 'good'),
    ('Лист із Подолу', 'INV-02', 'A1', 'good'),
    ('Третій ключ', 'INV-03', 'A2', 'worn'),
    ('Справа на вокзалі', 'INV-04', 'A2', 'good'),
    ('Місто під кригою', 'INV-05', 'B1', 'good'),
    ('Сигнал із орбіти', 'INV-06', 'B1', 'good'),
    ('Останній трамвай', 'INV-07', 'A1', 'good'),
    ('Місто під кригою', 'INV-08', 'B1', 'damaged')
) AS v(title, num, shelf, state)
JOIN books b ON b.title = v.title
ORDER BY v.num;

INSERT INTO readers (card_number, full_name, email, registered_on, is_active) VALUES
    ('R001', 'Дарина Мельник', 'daryna@example.org', '2024-02-14', true),
    ('R002', 'Олег Бондар', 'oleh@example.org', '2024-03-05', true),
    ('R003', 'Софія Гнатюк', 'sofia@example.org', '2024-04-12', false);

INSERT INTO loans (reader_id, issued_on, due_on)
SELECT r.id, v.issued, v.issued + 14
FROM (VALUES
    ('R001', CURRENT_DATE - 70), ('R002', CURRENT_DATE - 56),
    ('R001', CURRENT_DATE - 42), ('R002', CURRENT_DATE - 28),
    ('R001', CURRENT_DATE - 18), ('R002', CURRENT_DATE - 3)
) AS v(card, issued)
JOIN readers r ON r.card_number = v.card
ORDER BY v.issued;

INSERT INTO loan_items (loan_id, copy_id, returned_on)
SELECT l.id, c.id, l.issued_on + v.days_kept
FROM (VALUES
    (70, 'INV-01', 8), (70, 'INV-02', 8), (70, 'INV-03', 9),
    (56, 'INV-01', 7), (56, 'INV-02', 6), (56, 'INV-05', 7),
    (42, 'INV-07', 5), (42, 'INV-03', 5), (42, 'INV-04', 5),
    (28, 'INV-01', 8), (28, 'INV-02', 8),
    (18, 'INV-05', NULL), (18, 'INV-06', 10),
    (3, 'INV-07', NULL)
) AS v(days_ago, num, days_kept)
JOIN loans l ON l.issued_on = CURRENT_DATE - v.days_ago
JOIN copies c ON c.inventory_number = v.num;
\else
\echo Library is not empty. No data added.
\endif
COMMIT;
