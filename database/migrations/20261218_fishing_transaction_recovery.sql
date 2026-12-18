-- Fishing transaction recovery ledger.
-- Additive migration: apply once to s9_vedusa.
-- Ledger rows are inserted inside the same InnoDB transaction as the stock changes.
-- COMMITTED/PAYOUT_PENDING is written before COMMIT, in that same transaction.
-- Resolve an uncertain COMMIT through a separate connection using SELECT ... FOR UPDATE.
-- The locking read must wait for the original transaction, then observe the committed row
-- or no row after rollback; a plain consistent SELECT is not sufficient.

CREATE TABLE IF NOT EXISTS `fish_transaction_ledger` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `transaction_type` ENUM('SELL','CARGO','FISH_CENTER') NOT NULL,
  `state` ENUM('PREPARED','COMMITTED','PAYOUT_PENDING','PAID','ABORTED','RECOVERY_REQUIRED') NOT NULL DEFAULT 'PREPARED',
  `player_id` INT NOT NULL,
  `player_name` VARCHAR(24) NOT NULL DEFAULT '',
  `entity_id` INT NOT NULL DEFAULT 0,
  `direction` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `amount` INT NOT NULL DEFAULT 0,
  `total_weight` INT NOT NULL DEFAULT 0,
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
  ADD COLUMN `fish_sell_txn` INT NOT NULL DEFAULT 0
  AFTER `fish`;
