-- =============================================================================
-- Archantum Roleplay - Faction Editor database import
-- Systems: NAME, COLOR, TYPE, RANK
-- Target: s9_vedusa
-- Source of truth: latest gamemodes/database/s9_vedusa.sql (11 Dec 2026 00:53)
--
-- IMPORTANT
--   * NAME, COLOR and TYPE columns already exist in the latest database dump:
--       factions.faction_name
--       factions.faction_color
--       factions.faction_type
--   * Their existing values are intentionally preserved. This import does not
--     rename factions, overwrite colors, or remap faction types.
--   * RANK is the only system in this import that requires new tables/data.
--   * Additive and safe to re-run: no DROP, TRUNCATE, or DELETE statements.
--   * Back up s9_vedusa before import. This file is NOT executed automatically.
-- =============================================================================

SET NAMES utf8mb4;
USE `s9_vedusa`;

-- ---------------------------------------------------------------------------
-- 1. NAME / COLOR / TYPE
-- Already present in the latest s9_vedusa dump. No ALTER or UPDATE required.
-- The queries below are read-only checks of the existing faction metadata.
-- ---------------------------------------------------------------------------

SHOW COLUMNS FROM `factions` LIKE 'faction_name';
SHOW COLUMNS FROM `factions` LIKE 'faction_color';
SHOW COLUMNS FROM `factions` LIKE 'faction_type';

SELECT
    `faction_id`,
    `faction_name`,
    `faction_type`,
    `faction_color`,
    `enabled`
FROM `factions`
ORDER BY `faction_id`;

-- ---------------------------------------------------------------------------
-- 2. RANK
-- rank_id remains compatible with existing players.factionrank values.
-- Permission overrides are stored only when manually changed; otherwise
-- Pawn calculates the default 50% LOW / 30% MEDIUM / 20% HIGH permissions.
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `faction_ranks` (
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `rank_id` TINYINT UNSIGNED NOT NULL,
    `rank_name` VARCHAR(32) NOT NULL,
    `rank_order` SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (`faction_id`, `rank_id`),
    UNIQUE KEY `uq_faction_rank_order` (`faction_id`, `rank_order`),
    CONSTRAINT `fk_faction_ranks_faction`
        FOREIGN KEY (`faction_id`) REFERENCES `factions` (`faction_id`)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `faction_rank_permissions` (
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `rank_id` TINYINT UNSIGNED NOT NULL,
    `permission_key` VARCHAR(39) NOT NULL,
    `allowed` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`faction_id`, `rank_id`, `permission_key`),
    CONSTRAINT `fk_faction_rank_permissions_rank`
        FOREIGN KEY (`faction_id`, `rank_id`)
        REFERENCES `faction_ranks` (`faction_id`, `rank_id`)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Seed six default ranks only for factions with no rank rows yet.
-- Existing rank names, IDs, order, and manual permission settings are kept.
INSERT INTO `faction_ranks` (`faction_id`, `rank_id`, `rank_name`, `rank_order`)
SELECT
    f.`faction_id`,
    r.`rank_id`,
    CASE r.`rank_id`
        WHEN 1 THEN CASE f.`faction_type`
            WHEN 'SAPD' THEN 'Officer' WHEN 'SAGS' THEN 'Officer'
            WHEN 'SAMD' THEN 'Officer' WHEN 'SANA' THEN 'Officer'
            WHEN 'SACF' THEN 'Officer' ELSE 'Rank 1' END
        WHEN 2 THEN CASE f.`faction_type`
            WHEN 'SAPD' THEN 'Staff' WHEN 'SAGS' THEN 'Agent Staff'
            WHEN 'SAMD' THEN 'Staff' WHEN 'SANA' THEN 'Staff'
            WHEN 'SACF' THEN 'Staff' ELSE 'Rank 2' END
        WHEN 3 THEN CASE f.`faction_type`
            WHEN 'SAPD' THEN 'Warden' WHEN 'SAGS' THEN 'Regent'
            WHEN 'SAMD' THEN 'Paramedic' WHEN 'SANA' THEN 'Reporter'
            WHEN 'SACF' THEN 'Senior Staff' ELSE 'Rank 3' END
        WHEN 4 THEN CASE f.`faction_type`
            WHEN 'SAPD' THEN 'Captain' WHEN 'SAGS' THEN 'Mayor'
            WHEN 'SAMD' THEN 'Specialist' WHEN 'SANA' THEN 'Producer'
            WHEN 'SACF' THEN 'Juru Masak' ELSE 'Rank 4' END
        WHEN 5 THEN CASE f.`faction_type`
            WHEN 'SAPD' THEN 'Commander' WHEN 'SAGS' THEN 'Gubernur'
            WHEN 'SAMD' THEN 'Commissioner' WHEN 'SANA' THEN 'Manager'
            WHEN 'SACF' THEN 'Wakil Bos' ELSE 'Rank 5' END
        WHEN 6 THEN CASE f.`faction_type`
            WHEN 'SAPD' THEN 'General' WHEN 'SAGS' THEN 'President'
            WHEN 'SAMD' THEN 'Doctor' WHEN 'SANA' THEN 'Director'
            WHEN 'SACF' THEN 'Bos Pedagang' ELSE 'Rank 6' END
    END,
    r.`rank_id`
FROM `factions` AS f
CROSS JOIN (
    SELECT 1 AS `rank_id` UNION ALL SELECT 2 UNION ALL SELECT 3
    UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6
) AS r
WHERE NOT EXISTS (
    SELECT 1
    FROM `faction_ranks` AS existing
    WHERE existing.`faction_id` = f.`faction_id`
);

-- ---------------------------------------------------------------------------
-- 3. READ-ONLY VERIFICATION
-- ---------------------------------------------------------------------------

SELECT
    `faction_id`,
    COUNT(*) AS `rank_count`,
    MIN(`rank_order`) AS `lowest_order`,
    MAX(`rank_order`) AS `highest_order`
FROM `faction_ranks`
GROUP BY `faction_id`
ORDER BY `faction_id`;

SELECT `faction_id`, `rank_id`, `rank_name`, `rank_order`
FROM `faction_ranks`
ORDER BY `faction_id`, `rank_order`;

SELECT COUNT(*) AS `manual_permission_overrides`
FROM `faction_rank_permissions`;
