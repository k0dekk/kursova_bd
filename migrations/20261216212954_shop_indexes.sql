BEGIN;

CREATE INDEX idx_products_type_price ON products (tea_type, price, product_id);
CREATE INDEX idx_orders_customer_date ON orders (customer_id, order_date DESC, order_id DESC);
CREATE INDEX idx_items_product ON order_items (product_id);
CREATE INDEX idx_completed_payments_date ON payments (paid_at, order_id) WHERE status = 'completed';

COMMIT;
