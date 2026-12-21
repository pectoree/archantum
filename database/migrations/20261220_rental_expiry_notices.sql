CREATE TABLE IF NOT EXISTS rental_expiry_notices (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    owner_id INT NOT NULL,
    vehicle_model SMALLINT UNSIGNED NOT NULL,
    transferred_items INT UNSIGNED NOT NULL DEFAULT 0,
    created_at INT UNSIGNED NOT NULL,
    delivered_at INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    KEY idx_rental_notice_owner_pending (owner_id, delivered_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
