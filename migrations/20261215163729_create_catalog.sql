BEGIN;

CREATE TABLE authors (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name varchar(150) NOT NULL CHECK (btrim(full_name) <> ''),
    birth_year smallint CHECK (birth_year > 0),
    country varchar(80)
);

CREATE TABLE books (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    isbn varchar(13) NOT NULL UNIQUE CHECK (isbn ~ '^[0-9]{13}$'),
    title varchar(250) NOT NULL CHECK (btrim(title) <> ''),
    genre varchar(60) NOT NULL CHECK (btrim(genre) <> ''),
    publisher varchar(120) NOT NULL CHECK (btrim(publisher) <> ''),
    publication_year smallint NOT NULL CHECK (publication_year BETWEEN 1450 AND 9999),
    language_code varchar(2) NOT NULL CHECK (language_code ~ '^[a-z]{2}$'),
    page_count integer NOT NULL CHECK (page_count > 0)
);

CREATE TABLE book_authors (
    book_id integer NOT NULL REFERENCES books(id) ON DELETE CASCADE,
    author_id integer NOT NULL REFERENCES authors(id) ON DELETE RESTRICT,
    author_order smallint NOT NULL CHECK (author_order > 0),
    PRIMARY KEY (book_id, author_id),
    UNIQUE (book_id, author_order)
);

COMMIT;
