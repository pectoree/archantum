-- Archantum Faction Core only.
-- Safe additive setup for the existing s9_vedusa database.
-- This file does not migrate lockers, vehicles, payroll, finance, or faction points.
-- Back up the database before running. No live database changes are performed by this file.

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS `factions` (
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `faction_name` VARCHAR(64) NOT NULL,
    `faction_type` VARCHAR(16) NOT NULL DEFAULT 'NONE',
    `enabled` TINYINT(1) NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`faction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Add the type column to an already-existing factions table (MariaDB).
ALTER TABLE `factions`
    ADD COLUMN IF NOT EXISTS `faction_type` VARCHAR(16) NOT NULL DEFAULT 'NONE';

-- Assign sensible metadata to the five legacy organization IDs when still generic.
UPDATE `factions` SET `faction_type` = CASE `faction_id`
    WHEN 1 THEN 'PD'
    WHEN 2 THEN 'GOV'
    WHEN 3 THEN 'MD'
    WHEN 4 THEN 'MEDIA'
    WHEN 5 THEN 'GANG'
    ELSE `faction_type`
END
WHERE `faction_id` BETWEEN 1 AND 5 AND `faction_type` = 'NONE';

-- Preserve the five existing organization IDs used by legacy gameplay.
INSERT IGNORE INTO `factions` (`faction_id`, `faction_name`, `faction_type`, `enabled`) VALUES
(1, 'SAPD', 'PD', 1),
(2, 'SAGS', 'GOV', 1),
(3, 'SAMD', 'MD', 1),
(4, 'SANA', 'MEDIA', 1),
(5, 'SACF', 'GANG', 1);

-- Faction IDs 1-255 are supported by the existing TINYINT UNSIGNED
-- columns in both factions.faction_id and players.faction.
-- ID 0 remains reserved for players with no faction.
