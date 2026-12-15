-- Archantum Help Description Mode migration; run once on the existing database.
ALTER TABLE `players`
    ADD COLUMN `helptype` TINYINT(1) UNSIGNED NOT NULL DEFAULT 0 AFTER `hbemode`;
