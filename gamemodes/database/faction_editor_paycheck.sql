-- Faction rank-based paycheck configuration and persistent duty progress.
-- Safe additive migration: legacy faction_payroll_config/state tables are preserved.
-- Run this file once against the Archantum database before enabling the Pawn module.

CREATE TABLE IF NOT EXISTS `faction_rank_payroll_config` (
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `rank_id` INT UNSIGNED NOT NULL,
    `salary_amount` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `interval_seconds` INT UNSIGNED NOT NULL DEFAULT 3600,
    `enabled` TINYINT(1) NOT NULL DEFAULT 0,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`faction_id`, `rank_id`),
    KEY `idx_faction_rank_payroll_enabled` (`faction_id`, `enabled`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `faction_rank_payroll_state` (
    `player_reg_id` INT UNSIGNED NOT NULL,
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `rank_id` INT UNSIGNED NOT NULL,
    `accumulated_seconds` INT UNSIGNED NOT NULL DEFAULT 0,
    `last_paid_at` DATETIME DEFAULT NULL,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`player_reg_id`),
    KEY `idx_faction_rank_payroll_state_faction` (`faction_id`, `rank_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- No default payroll is activated. Configure each rank with:
-- /editfaction [factionid] paycheck
-- or /editfaction [factionid] paycheck [rankid] [minutes] [salary]
