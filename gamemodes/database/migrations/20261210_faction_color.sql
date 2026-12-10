-- =============================================================================
-- Archantum Roleplay - Dynamic faction color migration
-- Target database: s9_vedusa
--
-- Run after the Faction Core schema migration has created the factions table.
-- Additive only. Does not alter membership, names, types, or other faction data.
-- Safe to run when faction_color already exists (MariaDB).
--
-- Storage format: unsigned RGB integer 0xRRGGBB. Pawn appends alpha 0xFF.
-- =============================================================================

USE `s9_vedusa`;

ALTER TABLE `factions`
    ADD COLUMN IF NOT EXISTS `faction_color` INT UNSIGNED NOT NULL DEFAULT 16777215
    AFTER `faction_type`;

-- Preserve the old hardcoded faction colors for legacy IDs 1-5.
-- New factions keep the neutral white default.
UPDATE `factions`
SET `faction_color` = CASE `faction_id`
    WHEN 1 THEN 19455       -- COLOR_BLUE:    0x004BFF
    WHEN 2 THEN 3394815     -- COLOR_LBLUE:   0x33CCFF
    WHEN 3 THEN 16745090    -- COLOR_PINK2:   0xFF8282
    WHEN 4 THEN 16732160    -- COLOR_ORANGE2: 0xFF5000
    WHEN 5 THEN 3915076     -- COLOR_GREEN:   0x3BBD44
    ELSE `faction_color`
END
WHERE `faction_id` BETWEEN 1 AND 5;

-- Verification
SHOW COLUMNS FROM `factions` LIKE 'faction_color';
SELECT `faction_id`, `faction_name`, `faction_color`
FROM `factions`
ORDER BY `faction_id`;
