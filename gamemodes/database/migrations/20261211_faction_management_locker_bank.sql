-- Archantum Faction Management Locker + Bank
-- MariaDB 10.11+ migration. Re-runnable after an interrupted attempt.
-- IMPORTANT: DDL causes implicit commits; this migration is resumable, not atomic.
-- Back up the database and run during a maintenance window.
-- This file has NOT been executed against the live database.

USE `s9_vedusa`;

CREATE TABLE IF NOT EXISTS `faction_locker_settings` (
    `point_id` BIGINT UNSIGNED NOT NULL,
    `take_enabled` TINYINT(1) NOT NULL DEFAULT 1,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`point_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Convert the legacy Bank / Management Point to the single Management Locker.
-- Repeating this UPDATE is safe.
UPDATE `faction_points`
SET `point_type` = 'LOCKER_MANAGEMENT'
WHERE `point_type` = 'BANK_MANAGEMENT';

-- Preserve all rows; disable duplicate active rows, keeping the oldest Point ID.
UPDATE `faction_points` AS p
INNER JOIN (
    SELECT `faction_id`, `point_type`, MIN(`point_id`) AS `keep_point_id`
    FROM `faction_points`
    WHERE `point_type` IN ('LOCKER', 'LOCKER_MANAGEMENT')
    GROUP BY `faction_id`, `point_type`
    HAVING COUNT(*) > 1
) AS duplicates
    ON duplicates.`faction_id` = p.`faction_id`
   AND duplicates.`point_type` = p.`point_type`
SET p.`enabled` = 0
WHERE p.`point_id` <> duplicates.`keep_point_id`
  AND p.`enabled` = 1;

-- MariaDB supports IF NOT EXISTS on ALTER TABLE subclauses. This allows the
-- migration to resume if a previous attempt stopped after either DDL change.
ALTER TABLE `faction_points`
    ADD COLUMN IF NOT EXISTS `active_locker_key` VARCHAR(64)
        GENERATED ALWAYS AS (
            CASE
                WHEN `enabled` = 1 AND `point_type` IN ('LOCKER', 'LOCKER_MANAGEMENT')
                THEN CONCAT(`faction_id`, ':', `point_type`)
                ELSE NULL
            END
        ) STORED,
    ADD UNIQUE INDEX IF NOT EXISTS `uq_faction_active_locker_point` (`active_locker_key`);

INSERT IGNORE INTO `faction_locker_settings` (`point_id`, `take_enabled`)
SELECT `point_id`, 1
FROM `faction_points`
WHERE `point_type` = 'LOCKER_MANAGEMENT';

-- The legacy price field remains for schema compatibility; Management Locker
-- stock is free, so its stored price is normalized to zero on every run.
UPDATE `faction_point_items` AS i
INNER JOIN `faction_points` AS p ON p.`point_id` = i.`point_id`
SET i.`price` = 0
WHERE p.`point_type` = 'LOCKER_MANAGEMENT'
  AND i.`price` <> 0;

-- Convert only when required. Avoid rebuilding an already-InnoDB players table
-- when the migration is safely re-run.
SET @archantum_players_engine = (
    SELECT `ENGINE`
    FROM information_schema.`TABLES`
    WHERE `TABLE_SCHEMA` = DATABASE()
      AND `TABLE_NAME` = 'players'
    LIMIT 1
);
SET @archantum_players_ddl = IF(
    @archantum_players_engine = 'InnoDB',
    'SELECT ''players already uses InnoDB'' AS migration_status',
    'ALTER TABLE `players` ENGINE=InnoDB'
);
PREPARE archantum_players_stmt FROM @archantum_players_ddl;
EXECUTE archantum_players_stmt;
DEALLOCATE PREPARE archantum_players_stmt;

DROP PROCEDURE IF EXISTS `FactionBankTransfer`;
DELIMITER //
CREATE PROCEDURE `FactionBankTransfer`(
    IN p_reg_id INT UNSIGNED,
    IN p_faction_id TINYINT UNSIGNED,
    IN p_amount BIGINT UNSIGNED,
    IN p_deposit TINYINT UNSIGNED
)
proc: BEGIN
    DECLARE v_money BIGINT DEFAULT NULL;
    DECLARE v_balance BIGINT UNSIGNED DEFAULT NULL;
    DECLARE v_not_found TINYINT UNSIGNED DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_not_found = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_reg_id IS NULL OR p_reg_id < 1
       OR p_faction_id IS NULL OR p_faction_id < 1
       OR p_amount IS NULL OR p_amount < 1 OR p_amount > 2000000000
       OR p_deposit IS NULL OR p_deposit NOT IN (0, 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid faction bank transfer arguments';
    END IF;

    START TRANSACTION;

    SELECT `money` INTO v_money
    FROM `players`
    WHERE `reg_id` = p_reg_id
    FOR UPDATE;

    SELECT `balance` INTO v_balance
    FROM `faction_finances`
    WHERE `faction_id` = p_faction_id
    FOR UPDATE;

    IF v_not_found = 1 OR v_money IS NULL OR v_balance IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Player or faction finance record not found';
    END IF;

    IF p_deposit = 1 THEN
        IF v_money < p_amount THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient player funds';
        END IF;

        UPDATE `players`
        SET `money` = `money` - p_amount
        WHERE `reg_id` = p_reg_id;

        UPDATE `faction_finances`
        SET `balance` = `balance` + p_amount
        WHERE `faction_id` = p_faction_id;

        INSERT INTO `faction_transactions`
            (`faction_id`, `actor_reg_id`, `transaction_type`, `amount`,
             `balance_before`, `balance_after`, `description`)
        VALUES
            (p_faction_id, p_reg_id, 'DEPOSIT', p_amount, v_balance,
             v_balance + p_amount, 'Deposit melalui Management Locker');

        SET v_money = v_money - p_amount;
        SET v_balance = v_balance + p_amount;
    ELSE
        IF v_balance < p_amount
           OR v_money > (2147483647 - CAST(p_amount AS SIGNED)) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient faction funds or player wallet limit exceeded';
        END IF;

        UPDATE `players`
        SET `money` = `money` + p_amount
        WHERE `reg_id` = p_reg_id;

        UPDATE `faction_finances`
        SET `balance` = `balance` - p_amount
        WHERE `faction_id` = p_faction_id;

        INSERT INTO `faction_transactions`
            (`faction_id`, `actor_reg_id`, `transaction_type`, `amount`,
             `balance_before`, `balance_after`, `description`)
        VALUES
            (p_faction_id, p_reg_id, 'WITHDRAW', p_amount, v_balance,
             v_balance - p_amount, 'Withdraw melalui Management Locker');

        SET v_money = v_money + p_amount;
        SET v_balance = v_balance - p_amount;
    END IF;

    COMMIT;
    SELECT 1 AS `success`, v_money AS `player_money`,
           CAST(v_balance AS CHAR) AS `faction_balance`;
END//
DELIMITER ;

-- Post-migration checks. Confirm one enabled row per faction and both DDL
-- objects exist before considering this migration complete.
SELECT `faction_id`, `point_type`, COUNT(*) AS `point_rows`,
       SUM(`enabled` = 1) AS `enabled_points`
FROM `faction_points`
WHERE `point_type` IN ('LOCKER', 'LOCKER_MANAGEMENT')
GROUP BY `faction_id`, `point_type`
ORDER BY `faction_id`, `point_type`;

SELECT p.`faction_id`, p.`point_id`, s.`take_enabled`
FROM `faction_points` AS p
LEFT JOIN `faction_locker_settings` AS s ON s.`point_id` = p.`point_id`
WHERE p.`point_type` = 'LOCKER_MANAGEMENT'
ORDER BY p.`faction_id`;

SELECT `ENGINE` AS `players_engine`
FROM information_schema.`TABLES`
WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = 'players';

SELECT COUNT(*) AS `active_locker_unique_index`
FROM information_schema.`STATISTICS`
WHERE `TABLE_SCHEMA` = DATABASE()
  AND `TABLE_NAME` = 'faction_points'
  AND `INDEX_NAME` = 'uq_faction_active_locker_point';

SELECT COUNT(*) AS `bank_transfer_procedure`
FROM information_schema.`ROUTINES`
WHERE `ROUTINE_SCHEMA` = DATABASE()
  AND `ROUTINE_TYPE` = 'PROCEDURE'
  AND `ROUTINE_NAME` = 'FactionBankTransfer';
