-- Fish Center capacity is based on configured player slots.
-- Each registered player slot represents up to 5,000 kg of active deposits.
ALTER TABLE `fish_centers`
  ADD COLUMN IF NOT EXISTS `maxplayer` INT UNSIGNED NOT NULL DEFAULT 10 AFTER `id`;

-- Preserve existing capacity as closely as possible when migrating old locations.
UPDATE `fish_centers`
SET `maxplayer` = GREATEST(1, CEIL(`capacity_kg` / 5000)),
    `capacity_kg` = GREATEST(1, CEIL(`capacity_kg` / 5000)) * 5000;
