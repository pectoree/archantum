-- =============================================================================
-- Archantum Roleplay - Faction Core schema patch
-- Target database: s9_vedusa
-- Target source branch: codex/source-audit-upload
--
-- PURPOSE
--   Bring the existing live-imported `factions` table in line with the current
--   Faction Core source, which reads/writes faction_type and needs persistent
--   faction_color data.
--
-- SAFETY
--   * Additive only: does not DROP, truncate, recreate, or replace any table.
--   * Preserves faction IDs, names, enabled state, timestamps, and player data.
--   * Run once after taking a database backup.
--   * This file changes the database schema/data only. It does not update Pawn
--     code to read faction_color; that source integration is a separate task.
--
-- COLOR FORMAT
--   faction_color stores the SA-MP packed color value as an unsigned 32-bit
--   integer (0xRRGGBBAA). Default 4294967295 = 0xFFFFFFFF (white).
-- =============================================================================

USE `s9_vedusa`;

-- Add the fields required by Faction Core.
-- This migration is intended to be executed ONCE. If either column already
-- exists, inspect the schema first rather than blindly rerunning this ALTER.
ALTER TABLE `factions`
    ADD COLUMN `faction_type` VARCHAR(16) NOT NULL DEFAULT 'NONE'
        AFTER `faction_name`,
    ADD COLUMN `faction_color` INT UNSIGNED NOT NULL DEFAULT 4294967295
        AFTER `faction_type`;

-- Preserve all existing faction records and assign their known legacy types.
-- IDs not listed here remain NONE; no faction row is inserted or deleted.
UPDATE `factions`
SET `faction_type` = CASE `faction_id`
    WHEN 1 THEN 'SAPD'
    WHEN 2 THEN 'SAMD'
    WHEN 3 THEN 'SANA'
    WHEN 4 THEN 'SAGS'
    WHEN 5 THEN 'SACF'
    ELSE 'NONE'
END
WHERE `faction_type` = 'NONE';

-- New/general factions retain the neutral white default until an admin color
-- editor is implemented and source code is wired to load faction_color.
-- No assumptions are made about the old hardcoded COLOR_* constants here.

-- Verification: expected columns and preserved faction rows.
SHOW COLUMNS FROM `factions`;
SELECT
    `faction_id`,
    `faction_name`,
    `faction_type`,
    `faction_color`,
    `enabled`
FROM `factions`
ORDER BY `faction_id`;

-- Verification: existing player membership fields remain untouched.
SHOW COLUMNS FROM `players` LIKE 'faction';
SHOW COLUMNS FROM `players` LIKE 'factionrank';
SHOW COLUMNS FROM `players` LIKE 'factionlead';
