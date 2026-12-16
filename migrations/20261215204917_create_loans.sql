BEGIN;

CREATE TABLE loans (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    reader_id integer NOT NULL REFERENCES readers(id) ON DELETE RESTRICT,
    issued_on date NOT NULL DEFAULT CURRENT_DATE,
    due_on date NOT NULL,
    CHECK (due_on > issued_on)
);

CREATE TABLE loan_items (
    loan_id integer NOT NULL REFERENCES loans(id) ON DELETE CASCADE,
    copy_id integer NOT NULL REFERENCES copies(id) ON DELETE RESTRICT,
    returned_on date,
    PRIMARY KEY (loan_id, copy_id)
);

COMMIT;
