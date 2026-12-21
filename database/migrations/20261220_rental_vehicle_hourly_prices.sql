-- Rental per-vehicle hourly pricing
-- Safe to run once on the Archantum database.
CREATE TABLE IF NOT EXISTS rental_vehicle_prices (
    rental_id INT(11) NOT NULL,
    model SMALLINT(5) UNSIGNED NOT NULL,
    hourly_price INT(11) UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (rental_id, model),
    KEY idx_rental_vehicle_price_rental (rental_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
