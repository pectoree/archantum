-- Durable, idempotent application of Fish Sell server-economy effects.
-- Apply after 20261218_fishing_transaction_recovery.sql.
-- Existing PAID rows already had their Food/ServerMoney side effects applied by
-- the previous implementation; mark them reconciled to prevent duplicate credit.
ALTER TABLE `fish_transaction_ledger`
  ADD COLUMN `economy_applied` TINYINT(1) NOT NULL DEFAULT 0
  AFTER `state`;

UPDATE `fish_transaction_ledger`
SET `economy_applied` = 1
WHERE `transaction_type` <> 'SELL' OR `state` = 'PAID';

-- The economy row and Fish Sell ledger marker must commit atomically in one
-- multi-table UPDATE. MyISAM cannot provide that guarantee.
ALTER TABLE `server` ENGINE=InnoDB;
