BEGIN;

-- У примірника може бути лише одна незакрита видача.
CREATE UNIQUE INDEX idx_active_copy ON loan_items (copy_id) WHERE returned_on IS NULL;
CREATE INDEX idx_reader_loans ON loans (reader_id, issued_on DESC, id DESC);
CREATE INDEX idx_book_copies ON copies (book_id);
CREATE INDEX idx_books_genre_title ON books (genre, title, id);

COMMIT;
