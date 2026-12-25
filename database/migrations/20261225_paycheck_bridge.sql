-- Bridge legacy salary history to the built-in Paycheck App.
-- Apply after 20261225_faction_paycheck_invoice.sql while the server is stopped.
ALTER TABLE player_paychecks
    ADD COLUMN IF NOT EXISTS source_salary_id BIGINT UNSIGNED NULL AFTER status;
ALTER TABLE player_paychecks
    ADD UNIQUE INDEX IF NOT EXISTS uq_paycheck_salary(source_salary_id);

-- Snapshot existing wallet rows before importing. This avoids querying the
-- target table from the INSERT statement itself.
DROP TEMPORARY TABLE IF EXISTS tmp_paycheck_import;
CREATE TEMPORARY TABLE tmp_paycheck_import AS
SELECT owner,info,amount,received_at FROM player_paychecks;

INSERT IGNORE INTO player_paychecks
    (owner,info,amount,received_at,available_at,status,source_salary_id)
SELECT s.owner,LEFT(s.info,64),s.money-FLOOR(s.money/10),NOW(),
       DATE_ADD(NOW(),INTERVAL 30 MINUTE),0,s.id
FROM salary s
LEFT JOIN tmp_paycheck_import p
  ON p.owner=s.owner
 AND p.info=LEFT(s.info,64)
 AND p.amount=s.money-FLOOR(s.money/10)
 AND p.received_at BETWEEN s.date AND DATE_ADD(s.date,INTERVAL 1 DAY)
WHERE s.money>0
  AND s.money-FLOOR(s.money/10)>0
  AND p.owner IS NULL;

DROP TEMPORARY TABLE tmp_paycheck_import;

DELIMITER $$
DROP PROCEDURE IF EXISTS Paycheck_AddSalary$$
CREATE PROCEDURE Paycheck_AddSalary(IN p_owner INT UNSIGNED,IN p_salary_id BIGINT UNSIGNED)
BEGIN
    DECLARE v_found TINYINT DEFAULT 1;
    DECLARE v_owner INT UNSIGNED DEFAULT 0;
    DECLARE v_info VARCHAR(64) DEFAULT 'Salary';
    DECLARE v_amount BIGINT UNSIGNED DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found=0;

    SELECT owner,LEFT(info,64),money
      INTO v_owner,v_info,v_amount
      FROM salary
      WHERE id=p_salary_id AND owner=p_owner
      LIMIT 1;

    IF v_found=1 AND v_owner=p_owner AND v_amount>0 THEN
        SET v_amount=v_amount-FLOOR(v_amount/10);
        IF v_amount>0 THEN
            INSERT IGNORE INTO player_paychecks
                (owner,info,amount,received_at,available_at,status,source_salary_id)
            VALUES
                (p_owner,v_info,v_amount,NOW(),DATE_ADD(NOW(),INTERVAL 30 MINUTE),0,p_salary_id);
        END IF;
    END IF;
END$$
DELIMITER ;
