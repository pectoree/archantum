-- Faction GPS location and display-name support.
-- Safe for both an existing database and a fresh import of s9_vedusa.sql.

SET @has_gps_name := (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'factions'
      AND COLUMN_NAME = 'gps_name'
);
SET @gps_name_ddl := IF(
    @has_gps_name = 0,
    'ALTER TABLE `factions` ADD COLUMN `gps_name` varchar(48) NOT NULL DEFAULT '''' AFTER `name`',
    'SELECT 1'
);
PREPARE faction_gps_stmt FROM @gps_name_ddl;
EXECUTE faction_gps_stmt;
DEALLOCATE PREPARE faction_gps_stmt;

-- Seed the five legacy factions from their existing public GPS destinations.
-- New factions save the creator's exact position through /createfaction.
INSERT IGNORE INTO `faction_points`
    (`faction_id`, `point_type`, `point_code`, `posx`, `posy`, `posz`, `posa`, `world`, `interior`, `created_at`)
SELECT
    f.`id`,
    'gps',
    0,
    CASE f.`id`
        WHEN 1 THEN 1542.34
        WHEN 2 THEN 1481.16
        WHEN 3 THEN 1184.55
        WHEN 4 THEN 645.63
        WHEN 5 THEN 333.95
    END,
    CASE f.`id`
        WHEN 1 THEN -1675.75
        WHEN 2 THEN -1771.32
        WHEN 3 THEN -1323.80
        WHEN 4 THEN -1356.65
        WHEN 5 THEN -1809.59
    END,
    CASE f.`id`
        WHEN 1 THEN 13.55
        WHEN 2 THEN 18.79
        WHEN 3 THEN 13.57
        WHEN 4 THEN 13.56
        WHEN 5 THEN 4.48
    END,
    0,
    0,
    0,
    NOW()
FROM `factions` f
WHERE f.`id` IN (1, 2, 3, 4, 5)
  AND f.`is_active` = 1;
