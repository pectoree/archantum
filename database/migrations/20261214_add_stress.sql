-- Archantum Stress System migration; run once on the existing database.
ALTER TABLE `players`
    ADD COLUMN `stress` SMALLINT(5) UNSIGNED NOT NULL DEFAULT 0 AFTER `energy`;
