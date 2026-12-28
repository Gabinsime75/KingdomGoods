-- +goose NO TRANSACTION
-- +goose Up
ALTER TABLE products
    ADD COLUMN image_url VARCHAR(2048) NOT NULL DEFAULT '';
