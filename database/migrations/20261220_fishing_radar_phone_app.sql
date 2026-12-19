-- Persist Radar Mod installation in the existing Phone App Store system.
-- MariaDB 10.11 supports IF NOT EXISTS; safe when the updated s9_vedusa.sql
-- already contains players.radarin.
ALTER TABLE `players`
  ADD COLUMN IF NOT EXISTS `radarin` TINYINT(1) NOT NULL DEFAULT 0
  AFTER `aonains`;
