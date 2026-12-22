-- Per-family storage settings. Safe for legacy schemas and the full database dump.
-- The full s9_vedusa.sql dump already includes these columns, so do not fail
-- when a dump import is followed by this migration.

SET @family_storage_max_ddl = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='familys' AND COLUMN_NAME='storage_max'),
    'SELECT 1',
    'ALTER TABLE `familys` ADD COLUMN `storage_max` INT UNSIGNED NOT NULL DEFAULT 100000');
PREPARE family_storage_max_stmt FROM @family_storage_max_ddl;
EXECUTE family_storage_max_stmt;
DEALLOCATE PREPARE family_storage_max_stmt;

SET @family_max_gun_ddl = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='familys' AND COLUMN_NAME='max_gun'),
    'SELECT 1',
    'ALTER TABLE `familys` ADD COLUMN `max_gun` TINYINT UNSIGNED NOT NULL DEFAULT 15');
PREPARE family_max_gun_stmt FROM @family_max_gun_ddl;
EXECUTE family_max_gun_stmt;
DEALLOCATE PREPARE family_max_gun_stmt;
