-- Persist remaining online rental duration.
-- Run once on the Archantum database after the rental hourly-price migration.
ALTER TABLE `vehicle`
    ADD COLUMN `rental_remaining` INT UNSIGNED NOT NULL DEFAULT 0 AFTER `rental`;
