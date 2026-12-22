-- Per-family storage settings. Values are scoped to each familys.ID.
ALTER TABLE `familys`
  ADD COLUMN `storage_max` INT UNSIGNED NOT NULL DEFAULT 100000,
  ADD COLUMN `max_gun` TINYINT UNSIGNED NOT NULL DEFAULT 15;
