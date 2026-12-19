-- Persist Radar Mod installation in the existing Phone App Store system.
ALTER TABLE `players`
  ADD COLUMN `radarin` TINYINT(1) NOT NULL DEFAULT 0
  AFTER `aonains`;
