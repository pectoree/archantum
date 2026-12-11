-- Faction Vehicle Modshop and Attachment schema
-- MariaDB 10.11+; safe to re-run.
-- Existing vehicle records are preserved.

ALTER TABLE `faction_vehicles`
  ADD COLUMN IF NOT EXISTS `paintjob` TINYINT UNSIGNED NOT NULL DEFAULT 3 AFTER `color2`;

CREATE TABLE IF NOT EXISTS `faction_vehicle_mods` (
  `vehicle_id` BIGINT UNSIGNED NOT NULL,
  `slot_id` TINYINT UNSIGNED NOT NULL,
  `component_id` SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (`vehicle_id`, `slot_id`),
  CONSTRAINT `fk_faction_vehicle_mods_vehicle`
    FOREIGN KEY (`vehicle_id`) REFERENCES `faction_vehicles` (`vehicle_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `faction_vehicle_attachments` (
  `vehicle_id` BIGINT UNSIGNED NOT NULL,
  `slot_id` TINYINT UNSIGNED NOT NULL,
  `model_id` INT UNSIGNED NOT NULL,
  `offset_x` DOUBLE NOT NULL DEFAULT 0,
  `offset_y` DOUBLE NOT NULL DEFAULT 0,
  `offset_z` DOUBLE NOT NULL DEFAULT 0,
  `rotation_x` DOUBLE NOT NULL DEFAULT 0,
  `rotation_y` DOUBLE NOT NULL DEFAULT 0,
  `rotation_z` DOUBLE NOT NULL DEFAULT 0,
  PRIMARY KEY (`vehicle_id`, `slot_id`),
  CONSTRAINT `fk_faction_vehicle_attachments_vehicle`
    FOREIGN KEY (`vehicle_id`) REFERENCES `faction_vehicles` (`vehicle_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
