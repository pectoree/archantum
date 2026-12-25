-- Paycheck wallet and invoice automatic settlement.
-- Apply after 20261224_faction_routines.sql while the server is stopped.
ALTER TABLE faction_invoices
    ADD COLUMN IF NOT EXISTS due_at DATETIME NULL AFTER created_at;
UPDATE faction_invoices SET due_at=DATE_ADD(created_at,INTERVAL 3 DAY) WHERE due_at IS NULL;
ALTER TABLE faction_invoices MODIFY due_at DATETIME NOT NULL;
ALTER TABLE faction_invoices ADD INDEX IF NOT EXISTS idx_invoice_due(status,due_at,id);

CREATE TABLE IF NOT EXISTS player_paychecks(
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    owner INT UNSIGNED NOT NULL,
    info VARCHAR(64) NOT NULL DEFAULT 'Salary',
    amount BIGINT UNSIGNED NOT NULL DEFAULT 0,
    received_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    available_at DATETIME NOT NULL,
    status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0=waiting/ready,1=claimed',
    claimed_at DATETIME NULL,
    PRIMARY KEY(id),
    KEY idx_paycheck_owner(owner,status,available_at,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS faction_uniforms(
    faction_id INT UNSIGNED NOT NULL,
    rank_level TINYINT UNSIGNED NOT NULL,
    skin_id SMALLINT UNSIGNED NOT NULL,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY(faction_id,rank_level),
    CONSTRAINT fk_faction_uniform_faction FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE bill ENGINE=InnoDB;
ALTER TABLE bill
    ADD COLUMN IF NOT EXISTS status TINYINT UNSIGNED NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS due_time INT UNSIGNED NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS paid_at INT UNSIGNED NOT NULL DEFAULT 0;
UPDATE bill SET due_time=UNIX_TIMESTAMP()+259200 WHERE due_time=0;

DELIMITER $$
DROP PROCEDURE IF EXISTS Paycheck_Add$$
CREATE PROCEDURE Paycheck_Add(IN p_owner INT UNSIGNED,IN p_info VARCHAR(64),IN p_amount BIGINT UNSIGNED)
BEGIN
    DECLARE v_net BIGINT UNSIGNED DEFAULT 0;
    IF p_owner>0 AND p_amount>0 THEN
        SET v_net=p_amount-FLOOR(p_amount/10);
        IF v_net>0 THEN
            INSERT INTO player_paychecks(owner,info,amount,received_at,available_at,status)
            VALUES(p_owner,LEFT(p_info,64),v_net,NOW(),DATE_ADD(NOW(),INTERVAL 30 MINUTE),0);
        END IF;
    END IF;
END$$

DROP PROCEDURE IF EXISTS Paycheck_Claim$$
CREATE PROCEDURE Paycheck_Claim(IN p_owner INT UNSIGNED,IN p_paycheck BIGINT UNSIGNED)
BEGIN
    DECLARE v_found TINYINT DEFAULT 1;
    DECLARE v_amount BIGINT UNSIGNED DEFAULT 0;
    DECLARE v_status TINYINT UNSIGNED DEFAULT 0;
    DECLARE v_available DATETIME DEFAULT NULL;
    DECLARE v_rek INT UNSIGNED DEFAULT 0;
    DECLARE v_balance BIGINT DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found=0;
    START TRANSACTION;
    SELECT amount,status,available_at INTO v_amount,v_status,v_available
      FROM player_paychecks WHERE id=p_paycheck AND owner=p_owner FOR UPDATE;
    IF v_found=0 OR v_status<>0 THEN
        ROLLBACK; SELECT 0 AS success,2 AS reason,0 AS amount,0 AS balance;
    ELSEIF v_available>NOW() THEN
        ROLLBACK; SELECT 0 AS success,1 AS reason,0 AS amount,0 AS balance;
    ELSE
        SET v_found=1;
        SELECT brek,bmoney INTO v_rek,v_balance FROM players WHERE reg_id=p_owner FOR UPDATE;
        IF v_found=0 OR v_rek<1 THEN
            ROLLBACK; SELECT 0 AS success,3 AS reason,0 AS amount,0 AS balance;
        ELSE
            UPDATE players SET bmoney=bmoney+v_amount WHERE reg_id=p_owner;
            UPDATE player_paychecks SET status=1,claimed_at=NOW() WHERE id=p_paycheck AND owner=p_owner AND status=0;
            SELECT bmoney INTO v_balance FROM players WHERE reg_id=p_owner;
            COMMIT; SELECT 1 AS success,0 AS reason,v_amount AS amount,v_balance AS balance;
        END IF;
    END IF;
END$$

DROP PROCEDURE IF EXISTS Faction_CreateInvoice$$
CREATE PROCEDURE Faction_CreateInvoice(IN p_sender INT UNSIGNED,IN p_receiver INT UNSIGNED,IN p_faction INT UNSIGNED,IN p_amount BIGINT UNSIGNED,IN p_service VARCHAR(64))
BEGIN
    DECLARE v_slots INT DEFAULT 0;
    DECLARE v_card INT UNSIGNED DEFAULT 0;
    DECLARE v_invoice BIGINT UNSIGNED DEFAULT 0;
    START TRANSACTION;
    SELECT invoice_count,bankcard_expiry INTO v_slots,v_card FROM players WHERE reg_id=p_receiver FOR UPDATE;
    IF v_card<=UNIX_TIMESTAMP() THEN
        ROLLBACK; SELECT 0 AS success,1 AS reason,0 AS invoice_id;
    ELSEIF v_slots>=3 THEN
        ROLLBACK; SELECT 0 AS success,2 AS reason,0 AS invoice_id;
    ELSE
        UPDATE players SET invoice_count=invoice_count+1 WHERE reg_id=p_receiver;
        INSERT INTO faction_invoices(faction_id,sender_id,receiver_id,amount,service,status,created_at,due_at)
        VALUES(p_faction,p_sender,p_receiver,p_amount,p_service,0,NOW(),DATE_ADD(NOW(),INTERVAL 3 DAY));
        SET v_invoice=LAST_INSERT_ID();
        COMMIT;
        SELECT 1 AS success,0 AS reason,v_invoice AS invoice_id;
    END IF;
END$$

DROP PROCEDURE IF EXISTS Faction_AutoPayInvoice$$
CREATE PROCEDURE Faction_AutoPayInvoice(IN p_invoice BIGINT UNSIGNED)
BEGIN
    DECLARE v_found TINYINT DEFAULT 1;
    DECLARE v_faction INT UNSIGNED DEFAULT 0;
    DECLARE v_receiver INT UNSIGNED DEFAULT 0;
    DECLARE v_amount BIGINT UNSIGNED DEFAULT 0;
    DECLARE v_status TINYINT UNSIGNED DEFAULT 0;
    DECLARE v_due DATETIME DEFAULT NULL;
    DECLARE v_rek INT UNSIGNED DEFAULT 0;
    DECLARE v_balance BIGINT DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found=0;
    START TRANSACTION;
    SELECT faction_id,receiver_id,amount,status,due_at
      INTO v_faction,v_receiver,v_amount,v_status,v_due
      FROM faction_invoices WHERE id=p_invoice FOR UPDATE;
    IF v_found=0 OR v_status NOT IN (0,1) THEN
        ROLLBACK; SELECT 0 AS success,1 AS reason,0 AS amount,0 AS balance,0 AS receiver;
    ELSEIF v_due>NOW() THEN
        ROLLBACK; SELECT 0 AS success,4 AS reason,0 AS amount,0 AS balance,v_receiver AS receiver;
    ELSE
        SET v_found=1;
        SELECT brek,bmoney INTO v_rek,v_balance FROM players WHERE reg_id=v_receiver FOR UPDATE;
        IF v_found=0 OR v_rek<1 THEN
            ROLLBACK; SELECT 0 AS success,3 AS reason,0 AS amount,0 AS balance,v_receiver AS receiver;
        ELSEIF v_balance<v_amount THEN
            ROLLBACK; SELECT 0 AS success,2 AS reason,0 AS amount,v_balance AS balance,v_receiver AS receiver;
        ELSE
            UPDATE players SET bmoney=bmoney-v_amount,invoice_count=IF(invoice_count>0,invoice_count-1,0) WHERE reg_id=v_receiver;
            UPDATE factions SET bank_balance=bank_balance+v_amount WHERE id=v_faction;
            UPDATE faction_invoices SET status=2,paid_at=NOW() WHERE id=p_invoice AND status IN (0,1);
            INSERT INTO faction_finance(faction_id,actor_id,direction,amount,source,reference_id,created_at)
            VALUES(v_faction,v_receiver,'IN',v_amount,'AUTO_INVOICE',p_invoice,NOW());
            SELECT bmoney INTO v_balance FROM players WHERE reg_id=v_receiver;
            COMMIT; SELECT 1 AS success,0 AS reason,v_amount AS amount,v_balance AS balance,v_receiver AS receiver;
        END IF;
    END IF;
END$$

DROP PROCEDURE IF EXISTS Bill_Pay$$
CREATE PROCEDURE Bill_Pay(IN p_receiver INT UNSIGNED,IN p_bill INT UNSIGNED)
BEGIN
    DECLARE v_found TINYINT DEFAULT 1;
    DECLARE v_target INT UNSIGNED DEFAULT 0;
    DECLARE v_amount BIGINT UNSIGNED DEFAULT 0;
    DECLARE v_status TINYINT UNSIGNED DEFAULT 0;
    DECLARE v_rek INT UNSIGNED DEFAULT 0;
    DECLARE v_balance BIGINT DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found=0;
    START TRANSACTION;
    SELECT target,ammount,status INTO v_target,v_amount,v_status
      FROM bill WHERE bid=p_bill FOR UPDATE;
    IF v_found=0 OR v_target<>p_receiver OR v_status<>0 THEN
        ROLLBACK; SELECT 0 AS success,1 AS reason,0 AS amount,0 AS balance;
    ELSE
        SET v_found=1;
        SELECT brek,bmoney INTO v_rek,v_balance FROM players WHERE reg_id=p_receiver FOR UPDATE;
        IF v_found=0 OR v_rek<1 THEN
            ROLLBACK; SELECT 0 AS success,3 AS reason,0 AS amount,0 AS balance;
        ELSEIF v_balance<v_amount THEN
            ROLLBACK; SELECT 0 AS success,2 AS reason,0 AS amount,v_balance AS balance;
        ELSE
            UPDATE players SET bmoney=bmoney-v_amount WHERE reg_id=p_receiver;
            UPDATE bill SET status=1,paid_at=UNIX_TIMESTAMP() WHERE bid=p_bill AND status=0;
            DELETE FROM bill WHERE bid=p_bill AND status=1;
            SELECT bmoney INTO v_balance FROM players WHERE reg_id=p_receiver;
            COMMIT; SELECT 1 AS success,0 AS reason,v_amount AS amount,v_balance AS balance;
        END IF;
    END IF;
END$$

DROP PROCEDURE IF EXISTS Bill_AutoPay$$
CREATE PROCEDURE Bill_AutoPay(IN p_bill INT UNSIGNED)
BEGIN
    DECLARE v_found TINYINT DEFAULT 1;
    DECLARE v_target INT UNSIGNED DEFAULT 0;
    DECLARE v_amount BIGINT UNSIGNED DEFAULT 0;
    DECLARE v_status TINYINT UNSIGNED DEFAULT 0;
    DECLARE v_due INT UNSIGNED DEFAULT 0;
    DECLARE v_rek INT UNSIGNED DEFAULT 0;
    DECLARE v_balance BIGINT DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found=0;
    START TRANSACTION;
    SELECT target,ammount,status,due_time INTO v_target,v_amount,v_status,v_due
      FROM bill WHERE bid=p_bill FOR UPDATE;
    IF v_found=0 OR v_status<>0 THEN
        ROLLBACK; SELECT 0 AS success,1 AS reason,0 AS amount,0 AS balance,0 AS target;
    ELSEIF v_due=0 OR v_due>UNIX_TIMESTAMP() THEN
        ROLLBACK; SELECT 0 AS success,4 AS reason,0 AS amount,0 AS balance,v_target AS target;
    ELSE
        SET v_found=1;
        SELECT brek,bmoney INTO v_rek,v_balance FROM players WHERE reg_id=v_target FOR UPDATE;
        IF v_found=0 OR v_rek<1 THEN
            ROLLBACK; SELECT 0 AS success,3 AS reason,0 AS amount,0 AS balance,v_target AS target;
        ELSEIF v_balance<v_amount THEN
            ROLLBACK; SELECT 0 AS success,2 AS reason,0 AS amount,v_balance AS balance,v_target AS target;
        ELSE
            UPDATE players SET bmoney=bmoney-v_amount WHERE reg_id=v_target;
            UPDATE bill SET status=1,paid_at=UNIX_TIMESTAMP() WHERE bid=p_bill AND status=0;
            DELETE FROM bill WHERE bid=p_bill AND status=1;
            SELECT bmoney INTO v_balance FROM players WHERE reg_id=v_target;
            COMMIT; SELECT 1 AS success,0 AS reason,v_amount AS amount,v_balance AS balance,v_target AS target;
        END IF;
    END IF;
END$$
DELIMITER ;
