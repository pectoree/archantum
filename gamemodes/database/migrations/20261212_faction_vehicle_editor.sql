-- Archantum Faction Vehicle Editor: persistent Modshop and Modif data.
-- Additive migration for the existing faction_vehicles registry.
-- Run on the target database before enabling the corresponding editor menus.
-- This migration is NOT executed automatically and has NOT been run on production.

ALTER TABLE `faction_vehicles`
    ADD COLUMN IF NOT EXISTS `paintjob` TINYINT(3) UNSIGNED NOT NULL DEFAULT 3;

CREATE TABLE IF NOT EXISTS `faction_vehicle_mods` (
    `vehicle_id` BIGINT(20) UNSIGNED NOT NULL,
    `slot_id` TINYINT(3) UNSIGNED NOT NULL,
    `component_id` SMALLINT(5) UNSIGNED NOT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`vehicle_id`, `slot_id`),
    KEY `idx_faction_vehicle_mods_vehicle` (`vehicle_id`),
    CONSTRAINT `fk_faction_vehicle_mods_vehicle`
        FOREIGN KEY (`vehicle_id`) REFERENCES `faction_vehicles` (`vehicle_id`)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `faction_vehicle_attachments` (
    `attachment_id` BIGINT(20) UNSIGNED NOT NULL AUTO_INCREMENT,
    `vehicle_id` BIGINT(20) UNSIGNED NOT NULL,
    `slot_id` TINYINT(3) UNSIGNED NOT NULL,
    `model_id` SMALLINT(5) UNSIGNED NOT NULL,
    `offset_x` FLOAT NOT NULL DEFAULT 0,
    `offset_y` FLOAT NOT NULL DEFAULT 0,
    `offset_z` FLOAT NOT NULL DEFAULT 0,
    `rotation_x` FLOAT NOT NULL DEFAULT 0,
    `rotation_y` FLOAT NOT NULL DEFAULT 0,
    `rotation_z` FLOAT NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`attachment_id`),
    UNIQUE KEY `uq_faction_vehicle_attachment_slot` (`vehicle_id`, `slot_id`),
    KEY `idx_faction_vehicle_attachments_vehicle` (`vehicle_id`),
    CONSTRAINT `fk_faction_vehicle_attachments_vehicle`
        FOREIGN KEY (`vehicle_id`) REFERENCES `faction_vehicles` (`vehicle_id`)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Verify schema after applying this migration.
SHOW COLUMNS FROM `faction_vehicles` LIKE 'paintjob';
SHOW CREATE TABLE `faction_vehicle_mods`;
SHOW CREATE TABLE `faction_vehicle_attachments`;
