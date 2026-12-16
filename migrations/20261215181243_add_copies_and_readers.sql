BEGIN;

CREATE TABLE copies (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    book_id integer NOT NULL REFERENCES books(id) ON DELETE RESTRICT,
    inventory_number varchar(30) NOT NULL UNIQUE CHECK (btrim(inventory_number) <> ''),
    shelf varchar(20) NOT NULL CHECK (btrim(shelf) <> ''),
    acquired_on date NOT NULL DEFAULT CURRENT_DATE,
    condition varchar(15) NOT NULL DEFAULT 'good'
        CHECK (condition IN ('good', 'worn', 'damaged'))
);

CREATE TABLE readers (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    card_number varchar(20) NOT NULL UNIQUE CHECK (btrim(card_number) <> ''),
    full_name varchar(150) NOT NULL CHECK (btrim(full_name) <> ''),
    email varchar(254) NOT NULL UNIQUE CHECK (btrim(email) <> ''),
    phone varchar(20),
    registered_on date NOT NULL DEFAULT CURRENT_DATE,
    is_active boolean NOT NULL DEFAULT true
);

COMMIT;
