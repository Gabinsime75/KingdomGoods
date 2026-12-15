-- +goose NO TRANSACTION
-- +goose Up
-- Store currency amounts exactly, in dollars with two decimal places.
ALTER TABLE products
    MODIFY COLUMN price DECIMAL(13,2) NOT NULL,
    MODIFY COLUMN original_price DECIMAL(13,2) NULL;

ALTER TABLE orders
    MODIFY COLUMN total_amount DECIMAL(13,2) NOT NULL;

ALTER TABLE order_items
    MODIFY COLUMN price DECIMAL(13,2) NOT NULL;
