-- Fishing Point access radius and independent two-species rotation.
-- Run once on the Archantum database before deploying the matching gamemode.
ALTER TABLE `fish_points`
    ADD COLUMN `radius` FLOAT NOT NULL DEFAULT 3.5 AFTER `max_fish_id`,
    ADD COLUMN `fish_id_a` TINYINT UNSIGNED NOT NULL DEFAULT 1 AFTER `radius`,
    ADD COLUMN `fish_id_b` TINYINT UNSIGNED NOT NULL DEFAULT 2 AFTER `fish_id_a`;
