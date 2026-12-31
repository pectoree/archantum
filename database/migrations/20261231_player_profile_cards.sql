-- Archantum character profile and Arch ID Card fields.
-- Apply once to the production database selected for this deployment (s9_vedusa).
-- Back up the players table before applying this migration.

ALTER TABLE `players`
    ADD COLUMN `origin` VARCHAR(48) NOT NULL DEFAULT '' AFTER `age`,
    ADD COLUMN `height` SMALLINT UNSIGNED NOT NULL DEFAULT 0 AFTER `origin`,
    ADD COLUMN `weight` SMALLINT UNSIGNED NOT NULL DEFAULT 0 AFTER `height`,
    ADD COLUMN `ethnic_race` VARCHAR(24) NOT NULL DEFAULT '' AFTER `weight`,
    ADD COLUMN `arch_id_no` CHAR(5) NULL DEFAULT NULL AFTER `ethnic_race`,
    ADD COLUMN `idcard_issued_at` INT UNSIGNED NOT NULL DEFAULT 0 AFTER `arch_id_no`;

-- Preserve existing players by assigning each one a five-digit registration code.
-- The code space is 90,000 unique numbers (10000-99999).
UPDATE `players`
SET `arch_id_no` = LPAD(10000 + MOD(`reg_id`, 90000), 5, '0')
WHERE `arch_id_no` IS NULL OR `arch_id_no` = '';

ALTER TABLE `players`
    ADD UNIQUE KEY `uq_players_arch_id_no` (`arch_id_no`);
