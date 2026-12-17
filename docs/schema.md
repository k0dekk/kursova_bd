# Схема магазину пуеру

![ER-діаграма](puer.svg)

Кожна лінія веде від батьківської таблиці до таблиці з зовнішнім ключем. Позначення 0..N означає від нуля до багатьох, 0..1 — необов’язковий одиничний запис. За відсутності явної дії ON DELETE діє NO ACTION. Поля складених первинних ключів завжди обов’язкові.

## Префектури · `prefectures`

Префектура об’єднує регіони вирощування.

| Поле | Тип | Обмеження | Значення |
|---|---|---|---|
| `prefecture_id` | SERIAL | `PRIMARY KEY` | Код префектури |
| `name` | VARCHAR(100) | `NOT NULL UNIQUE` | Назва |

## Регіони · `regions`

Кожен регіон належить одній префектурі.

| Поле | Тип | Обмеження | Значення |
|---|---|---|---|
| `region_id` | SERIAL | `PRIMARY KEY` | Код регіону |
| `name` | VARCHAR(100) | `NOT NULL UNIQUE` | Назва |
| `prefecture_id` | INTEGER | `NOT NULL REFERENCES prefectures (prefecture_id)` | Префектура |

## Виробники · `producers`

Один виробник працює в одному регіоні й випускає різні чаї.

| Поле | Тип | Обмеження | Значення |
|---|---|---|---|
| `producer_id` | SERIAL | `PRIMARY KEY` | Код виробника |
| `name` | VARCHAR(100) | `NOT NULL UNIQUE` | Назва |
| `region_id` | INTEGER | `NOT NULL REFERENCES regions (region_id)` | Регіон виробництва |

## Товари · `products`

Картка конкретної фасовки пуеру. Один рядок відповідає одному артикулу.

| Поле | Тип | Обмеження | Значення |
|---|---|---|---|
| `product_id` | SERIAL | `PRIMARY KEY` | Код товару |
| `sku` | VARCHAR(20) | `NOT NULL UNIQUE` | Артикул |
| `name` | VARCHAR(100) | `NOT NULL` | Назва чаю |
| `tea_type` | VARCHAR(10) | `NOT NULL CHECK (tea_type IN ('sheng', 'shou'))` | Шен або шу |
| `form` | VARCHAR(10) | `NOT NULL CHECK (form IN ('bing', 'tuo', 'zhuan', 'loose'))` | Млинець, гніздо, цеглина або розсипний чай |
| `harvest_year` | INTEGER | `NOT NULL CHECK (harvest_year BETWEEN 1950 AND 2100)` | Рік урожаю |
| `weight_g` | INTEGER | `NOT NULL CHECK (weight_g > 0)` | Маса упаковки у грамах |
| `price` | NUMERIC(10,2) | `NOT NULL CHECK (price > 0)` | Ціна упаковки у гривнях |
| `stock_qty` | INTEGER | `NOT NULL DEFAULT 0 CHECK (stock_qty >= 0)` | Залишок в упаковках |
| `producer_id` | INTEGER | `NOT NULL REFERENCES producers (producer_id)` | Виробник |

## Смакові ноти · `flavors`

Словник смаків і ароматів.

| Поле | Тип | Обмеження | Значення |
|---|---|---|---|
| `flavor_id` | SERIAL | `PRIMARY KEY` | Код ноти |
| `name` | VARCHAR(50) | `NOT NULL UNIQUE` | Назва |

## Ноти товару · `product_flavors`

Реалізує зв’язок M:N. Кожну ноту можна додати до одного чаю лише раз.

| Поле | Тип | Обмеження | Значення |
|---|---|---|---|
| `product_id` | INTEGER | `NOT NULL REFERENCES products (product_id)` | Товар |
| `flavor_id` | INTEGER | `NOT NULL REFERENCES flavors (flavor_id)` | Смакова нота |


`PRIMARY KEY (product_id, flavor_id)`

## Покупці · `customers`

Кожен покупець може мати кілька замовлень.

| Поле | Тип | Обмеження | Значення |
|---|---|---|---|
| `customer_id` | SERIAL | `PRIMARY KEY` | Код покупця |
| `full_name` | VARCHAR(100) | `NOT NULL` | Ім’я та прізвище |
| `email` | VARCHAR(100) | `NOT NULL UNIQUE` | Електронна адреса |
| `phone` | VARCHAR(20) | `NULL` | Телефон |
| `registered_at` | TIMESTAMP | `NOT NULL DEFAULT CURRENT_TIMESTAMP` | Дата й час реєстрації |

## Поштові індекси · `postal_codes`

Один індекс відповідає одному місту. Місто може мати кілька індексів.

| Поле | Тип | Обмеження | Значення |
|---|---|---|---|
| `postal_code` | CHAR(5) | `PRIMARY KEY CHECK (postal_code ~ '^[0-9]{5}$')` | П’ять цифр із можливим початковим нулем |
| `city` | VARCHAR(100) | `NOT NULL` | Місто |

## Замовлення · `orders`

Зберігає покупця, стан та адресу доставки на момент покупки.

| Поле | Тип | Обмеження | Значення |
|---|---|---|---|
| `order_id` | SERIAL | `PRIMARY KEY` | Номер замовлення |
| `customer_id` | INTEGER | `NOT NULL REFERENCES customers (customer_id)` | Покупець |
| `order_date` | TIMESTAMP | `NOT NULL DEFAULT CURRENT_TIMESTAMP` | Дата оформлення |
| `status` | VARCHAR(20) | `NOT NULL DEFAULT 'new' CHECK (status IN ('new', 'paid', 'shipped', 'delivered', 'cancelled'))` | Стан замовлення |
| `delivery_street` | VARCHAR(150) | `NOT NULL CHECK (btrim(delivery_street) <> '')` | Вулиця і будинок |
| `delivery_postal_code` | CHAR(5) | `NOT NULL REFERENCES postal_codes (postal_code)` | Індекс доставки |

## Позиції замовлення · `order_items`

Поєднують товари й замовлення у зв’язку M:N. Видалення замовлення каскадно видаляє його позиції.

| Поле | Тип | Обмеження | Значення |
|---|---|---|---|
| `order_id` | INTEGER | `NOT NULL REFERENCES orders (order_id) ON DELETE CASCADE` | Замовлення |
| `product_id` | INTEGER | `NOT NULL REFERENCES products (product_id)` | Товар |
| `product_name` | VARCHAR(100) | `NOT NULL` | Назва у чеку на момент покупки |
| `quantity` | INTEGER | `NOT NULL CHECK (quantity > 0)` | Кількість упаковок |
| `unit_price` | NUMERIC(10,2) | `NOT NULL CHECK (unit_price > 0)` | Ціна одиниці під час продажу |


`PRIMARY KEY (order_id, product_id)`

## Платежі · `payments`

Одне замовлення може мати нуль або один платіж. Повторне використання номера замовлення заборонене.

| Поле | Тип | Обмеження | Значення |
|---|---|---|---|
| `payment_id` | SERIAL | `PRIMARY KEY` | Код платежу |
| `order_id` | INTEGER | `NOT NULL UNIQUE REFERENCES orders (order_id)` | Замовлення |
| `amount` | NUMERIC(10,2) | `NOT NULL CHECK (amount > 0)` | Сума у гривнях |
| `method` | VARCHAR(20) | `NOT NULL CHECK (method IN ('card', 'cash_on_delivery', 'bank_transfer'))` | Метод розрахунку |
| `status` | VARCHAR(20) | `NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'refunded'))` | Стан платежу |
| `paid_at` | TIMESTAMP | `NULL` | Час оплати |

## Нормалізація та компроміси

У схемі 11 таблиць. Для 1НФ кожна смакова нота та кожна позиція замовлення зберігаються окремо. Для 2НФ кількість і зафіксована ціна залежать від усієї пари (order_id, product_id). Для 3НФ назва міста визначається через postal_code, а регіон виробника і префектура зберігаються в окремих довідниках. У межах цієї моделі назви регіонів і виробників унікальні.

Назва і ціна у чеку описують історичний продаж. Наприклад, PU-001 коштує 520 грн у каталозі, а в замовленні 1 його продали за 500 грн. Зміна каталогу не переписує минулі чеки. Сума замовлення обчислюється з позицій, а payments.amount є фактичною сумою окремої операції оплати. Сервіс не звіряє зовнішні платежі. Залишок зберігається в products, оскільки журнал постачання не входить до обсягу роботи.

## Індекси й блокування

Первинні ключі та UNIQUE автоматично мають відповідні унікальні індекси. Окрім них, [четверта міграція](../migrations/20261216212954_shop_indexes.sql) створює чотири індекси.

| Індекс | Призначення |
|---|---|
| idx_products_type_price | Фільтр за типом і порядок за ціною та кодом |
| idx_orders_customer_date | Історія покупця за спаданням дати й номера |
| idx_items_product | Пошук усіх позицій конкретного товару |
| idx_completed_payments_date | Діапазон дат для завершених оплат |

Під час купівлі функція lock_products бере FOR UPDATE за зростанням product_id. Друга покупка того самого товару чекає й перевіряє актуальний залишок. Під час скасування спочатку блокується саме замовлення. Друге скасування побачить статус cancelled. Обидві операції блокують товари в однаковому порядку, зменшуючи ризик взаємного очікування. Обмеження CHECK додатково відхиляє від’ємний залишок. Правила переходу статусів та наявності хоча б однієї позиції перевіряє API.
