-- +goose NO TRANSACTION
-- +goose Up
-- Link a verified OpenID Connect identity to an internal user.
CREATE TABLE customer_identities (
    issuer VARBINARY(255) NOT NULL,
    subject VARBINARY(255) NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (issuer, subject),
    KEY idx_customer_identities_user_id (user_id),
    CONSTRAINT fk_customer_identities_user
        FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;
