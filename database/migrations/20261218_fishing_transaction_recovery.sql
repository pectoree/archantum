-- Fishing transaction recovery ledger.
-- Additive migration: apply once to s9_vedusa.
-- The ledger intent is inserted in autocommit mode before a Fishing transaction.
-- State changes to COMMITTED/PAYOUT_PENDING are committed atomically with InnoDB stock changes.
-- PREPARED rows are reconciled only after the transaction connection is known to be idle/dead.

CREATE TABLE IF NOT EXISTS `fish_transaction_ledger` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `transaction_type` ENUM('SELL','CARGO','FISH_CENTER') NOT NULL,
  `state` ENUM('PREPARED','COMMITTED','PAYOUT_PENDING','PAID','ABORTED','RECOVERY_REQUIRED') NOT NULL DEFAULT 'PREPARED',
  `player_id` INT NOT NULL,
  `player_name` VARCHAR(24) NOT NULL DEFAULT '',
  `entity_id` BIGINT UNSIGNED NOT NULL DEFAULT 0,
  `direction` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `amount` BIGINT UNSIGNED NOT NULL DEFAULT 0,
  `total_weight` BIGINT UNSIGNED NOT NULL DEFAULT 0,
  `created_at` INT UNSIGNED NOT NULL,
  `updated_at` INT UNSIGNED NOT NULL,
  `reconciled_at` INT UNSIGNED NOT NULL DEFAULT 0,
  `last_error` VARCHAR(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`id`),
  KEY `idx_fish_txn_player_state` (`player_id`, `state`),
  KEY `idx_fish_txn_state_created` (`state`, `created_at`),
  KEY `idx_fish_txn_entity` (`transaction_type`, `entity_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- MyISAM players cannot participate in an InnoDB transaction. This marker makes
-- the final payout UPDATE idempotent if the server loses the callback after it ran.
ALTER TABLE `players`
  ADD COLUMN `fish_sell_txn` BIGINT UNSIGNED NOT NULL DEFAULT 0
  AFTER `fish`;
