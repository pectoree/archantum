-- Persist Radar Mod's 30-minute activation cooldown across reconnects and restarts.
-- Apply this migration once to the target database before deploying the matching AMX.
ALTER TABLE `players`
    ADD COLUMN `radar_cooldown_until` INT(10) UNSIGNED NOT NULL DEFAULT 0
    AFTER `radarin`;
