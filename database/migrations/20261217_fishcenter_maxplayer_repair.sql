-- Repair existing Fish Center installations created before maxplayer was added.
-- MariaDB supports ADD COLUMN IF NOT EXISTS, making this safe to re-run.
ALTER TABLE `fish_centers`
  ADD COLUMN IF NOT EXISTS `maxplayer` INT UNSIGNED NOT NULL DEFAULT 1 AFTER `id`;

-- Existing capacity was calculated as maxplayer * 5000 kg.
UPDATE `fish_centers`
SET `maxplayer` = GREATEST(1, CEIL(`capacity_kg` / 5000))
WHERE `maxplayer` IS NULL OR `maxplayer` < 1;
