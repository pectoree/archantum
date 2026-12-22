-- General item storage tables for Family and House.
-- Each owner has independent numbered slots. Item identity is validated
-- against g_aInventoryItems by the gamemode before any row is written.
-- All tables use InnoDB so deposit/withdraw can be committed atomically.

ALTER TABLE `familys`
    ADD COLUMN `storage_slots` TINYINT UNSIGNED NOT NULL DEFAULT 10;

CREATE TABLE IF NOT EXISTS `family_storage_items` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `family_id` INT NOT NULL,
    `slot_id` TINYINT UNSIGNED NOT NULL,
    `item_name` VARCHAR(32) NOT NULL,
    `item_model` INT NOT NULL DEFAULT 0,
    `quantity` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_family_storage_slot` (`family_id`, `slot_id`),
    KEY `idx_family_storage_item` (`family_id`, `item_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `house_storage_items` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `house_id` INT NOT NULL,
    `slot_id` TINYINT UNSIGNED NOT NULL,
    `item_name` VARCHAR(32) NOT NULL,
    `item_model` INT NOT NULL DEFAULT 0,
    `quantity` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_house_storage_slot` (`house_id`, `slot_id`),
    KEY `idx_house_storage_item` (`house_id`, `item_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
