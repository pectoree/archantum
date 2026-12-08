-- Archantum Faction Management
-- Stage 1: additive foundation only.
-- Safe intent: creates new tables and seeds faction identities.
-- Does NOT alter, rename, truncate, or delete any legacy table or row.
-- Do NOT migrate lockers/faction_vehpoint/pedagang data until the Pawn
-- compatibility layer and legacy ID mapping have been reviewed.

CREATE TABLE IF NOT EXISTS `factions` (
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `faction_name` VARCHAR(32) NOT NULL,
    `enabled` TINYINT(1) NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`faction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO `factions` (`faction_id`, `faction_name`) VALUES
    (1, 'SAPD'),
    (2, 'SAGS'),
    (3, 'SAMD'),
    (4, 'SANA'),
    (5, 'SACF');

CREATE TABLE IF NOT EXISTS `faction_finances` (
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `balance` BIGINT NOT NULL DEFAULT 0,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`faction_id`),
    KEY `idx_faction_finances_balance` (`balance`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO `faction_finances` (`faction_id`, `balance`) VALUES
    (1, 0), (2, 0), (3, 0), (4, 0), (5, 0);

CREATE TABLE IF NOT EXISTS `faction_points` (
    `point_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `point_type` VARCHAR(32) NOT NULL,
    `point_name` VARCHAR(64) NOT NULL DEFAULT '',
    `pos_x` FLOAT NOT NULL DEFAULT 0,
    `pos_y` FLOAT NOT NULL DEFAULT 0,
    `pos_z` FLOAT NOT NULL DEFAULT 0,
    `pos_a` FLOAT NOT NULL DEFAULT 0,
    `virtual_world` INT NOT NULL DEFAULT 0,
    `interior` INT NOT NULL DEFAULT 0,
    `min_rank` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `enabled` TINYINT(1) NOT NULL DEFAULT 1,
    `config` LONGTEXT NULL,
    `legacy_table` VARCHAR(32) NULL,
    `legacy_id` INT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`point_id`),
    KEY `idx_faction_points_faction_type` (`faction_id`, `point_type`),
    KEY `idx_faction_points_enabled` (`enabled`),
    UNIQUE KEY `uq_faction_points_legacy` (`legacy_table`, `legacy_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `faction_point_items` (
    `item_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `point_id` INT UNSIGNED NOT NULL,
    `item_type` VARCHAR(24) NOT NULL DEFAULT 'ITEM',
    `item_name` VARCHAR(64) NOT NULL,
    `item_model` INT NOT NULL DEFAULT 0,
    `quantity` INT UNSIGNED NOT NULL DEFAULT 0,
    `price` INT UNSIGNED NOT NULL DEFAULT 0,
    `min_rank` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `enabled` TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (`item_id`),
    KEY `idx_faction_point_items_point` (`point_id`),
    KEY `idx_faction_point_items_enabled` (`enabled`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `faction_transactions` (
    `transaction_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `actor_reg_id` INT UNSIGNED NULL,
    `transaction_type` VARCHAR(24) NOT NULL,
    `amount` BIGINT UNSIGNED NOT NULL,
    `balance_before` BIGINT NOT NULL,
    `balance_after` BIGINT NOT NULL,
    `description` VARCHAR(255) NOT NULL DEFAULT '',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`transaction_id`),
    KEY `idx_faction_transactions_faction_date` (`faction_id`, `created_at`),
    KEY `idx_faction_transactions_actor` (`actor_reg_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Intentionally not included in this stage:
-- * No changes to players (faction/rank/duty columns already exist).
-- * No changes to lockers, faction_vehpoint, or pedagang.
-- * No VIP Locker migration.
-- * No faction vehicle records yet; the vehicle persistence design needs
--   to be agreed separately from the legacy garage-point table.
-- * No automatic legacy data copy. This prevents accidental duplication
--   or misclassification of existing point IDs.
