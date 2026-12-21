-- Configurable model whitelist for Rental Custom locations.
CREATE TABLE IF NOT EXISTS `rental_custom_models` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `rental_id` INT NOT NULL,
    `model` SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_rental_custom_model` (`rental_id`, `model`),
    KEY `idx_rental_custom_rental` (`rental_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
