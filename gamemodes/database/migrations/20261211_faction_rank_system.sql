-- =============================================================================
-- Archantum Roleplay - Dynamic Faction Rank System
-- Target database: s9_vedusa
-- Run after 20261210_faction_core_schema.sql and faction type migrations.
--
-- SAFETY:
--   * Draft migration only. It has NOT been executed against any database.
--   * Additive schema; does not modify players.factionrank or factionlead.
--   * Existing factions receive six ranks preserving their legacy rank labels.
--   * No permission rows are seeded: Pawn applies the default 50/30/20 tiers.
--     A row in faction_rank_permissions is an explicit manual override (0/1).
--   * Back up the database before applying. Execute once after checking schema.
-- =============================================================================

USE `s9_vedusa`;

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

-- Seed only factions that have no rank records yet. Rank IDs remain 1-6,
-- matching the existing players.factionrank values.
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
    SELECT 1 FROM `faction_ranks` AS existing
    WHERE existing.`faction_id` = f.`faction_id`
);

-- Verification: rank count per faction should be six for the existing factions.
SELECT `faction_id`, COUNT(*) AS `rank_count`,
       MIN(`rank_order`) AS `lowest_order`, MAX(`rank_order`) AS `highest_order`
FROM `faction_ranks`
GROUP BY `faction_id`
ORDER BY `faction_id`;

SELECT `faction_id`, `rank_id`, `rank_name`, `rank_order`
FROM `faction_ranks`
ORDER BY `faction_id`, `rank_order`;

-- Permission overrides start empty; defaults are calculated from rank_order.
SELECT COUNT(*) AS `manual_permission_overrides`
FROM `faction_rank_permissions`;
