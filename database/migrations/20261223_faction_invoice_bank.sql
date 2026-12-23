-- Dynamic faction, invoice, and Arch Bank Card migration. Legacy faction IDs are kept.
-- Player money and invoice-slot updates must participate in the same ACID transaction.
ALTER TABLE players ENGINE=InnoDB;
ALTER TABLE players ADD COLUMN IF NOT EXISTS faction_duty_minutes SMALLINT UNSIGNED NOT NULL DEFAULT 0;
START TRANSACTION;
ALTER TABLE players MODIFY COLUMN faction INT UNSIGNED NOT NULL DEFAULT 0,
 MODIFY COLUMN factionrank SMALLINT UNSIGNED NOT NULL DEFAULT 0,
 ADD COLUMN IF NOT EXISTS bankcard_expiry INT UNSIGNED NOT NULL DEFAULT 0 AFTER brek,
 ADD COLUMN IF NOT EXISTS invoice_count TINYINT UNSIGNED NOT NULL DEFAULT 0 AFTER bankcard_expiry;

CREATE TABLE IF NOT EXISTS factions(
 id INT UNSIGNED NOT NULL AUTO_INCREMENT,type ENUM('PD','MD','GOV','NEWS','RESTO') NOT NULL,
 name VARCHAR(48) NOT NULL,color INT UNSIGNED NOT NULL DEFAULT 16777215,
 paycheck_interval SMALLINT UNSIGNED NOT NULL DEFAULT 60,paycheck_amount BIGINT UNSIGNED NOT NULL DEFAULT 0,
 bank_balance BIGINT UNSIGNED NOT NULL DEFAULT 0,is_active TINYINT UNSIGNED NOT NULL DEFAULT 1,
 created_by INT UNSIGNED NOT NULL DEFAULT 0,created_at DATETIME NOT NULL,deleted_at DATETIME NULL,
 PRIMARY KEY(id),KEY idx_factions_type_active(type,is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT IGNORE INTO factions(id,type,name,color,paycheck_interval,paycheck_amount,bank_balance,is_active,created_by,created_at) VALUES
(1,'PD','San Andreas Police Department',255,60,0,0,1,0,NOW()),
(2,'GOV','San Andreas Government',16776960,60,0,0,1,0,NOW()),
(3,'MD','San Andreas Medical Department',16711935,60,0,0,1,0,NOW()),
(4,'NEWS','San Andreas News Agency',16753920,60,0,0,1,0,NOW()),
(5,'RESTO','San Andreas Restaurant',65280,60,0,0,1,0,NOW());

CREATE TABLE IF NOT EXISTS faction_ranks(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,faction_id INT UNSIGNED NOT NULL,rank_level SMALLINT UNSIGNED NOT NULL,
 rank_name VARCHAR(32) NOT NULL,access_tier TINYINT UNSIGNED NOT NULL DEFAULT 1,PRIMARY KEY(id),
 UNIQUE KEY uq_faction_rank(faction_id,rank_level),
 CONSTRAINT fk_faction_ranks FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT IGNORE INTO faction_ranks(faction_id,rank_level,rank_name,access_tier) SELECT id,1,'Trainee',1 FROM factions WHERE id BETWEEN 1 AND 5;
INSERT IGNORE INTO faction_ranks(faction_id,rank_level,rank_name,access_tier) SELECT id,2,'Junior',1 FROM factions WHERE id BETWEEN 1 AND 5;
INSERT IGNORE INTO faction_ranks(faction_id,rank_level,rank_name,access_tier) SELECT id,3,'Senior',2 FROM factions WHERE id BETWEEN 1 AND 5;
INSERT IGNORE INTO faction_ranks(faction_id,rank_level,rank_name,access_tier) SELECT id,4,'Supervisor',2 FROM factions WHERE id BETWEEN 1 AND 5;
INSERT IGNORE INTO faction_ranks(faction_id,rank_level,rank_name,access_tier) SELECT id,5,'Manager',3 FROM factions WHERE id BETWEEN 1 AND 5;
INSERT IGNORE INTO faction_ranks(faction_id,rank_level,rank_name,access_tier) SELECT id,6,'Director',3 FROM factions WHERE id BETWEEN 1 AND 5;

CREATE TABLE IF NOT EXISTS faction_permissions(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,faction_id INT UNSIGNED NOT NULL,rank_level SMALLINT UNSIGNED NOT NULL,
 permission_key VARCHAR(48) NOT NULL,allowed TINYINT UNSIGNED NOT NULL DEFAULT 0,PRIMARY KEY(id),
 UNIQUE KEY uq_faction_permission(faction_id,rank_level,permission_key),
 CONSTRAINT fk_faction_permissions FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT IGNORE INTO faction_permissions(faction_id,rank_level,permission_key,allowed) SELECT id,5,'management.access',1 FROM factions WHERE id BETWEEN 1 AND 5;
INSERT IGNORE INTO faction_permissions(faction_id,rank_level,permission_key,allowed) SELECT id,6,'management.access',1 FROM factions WHERE id BETWEEN 1 AND 5;


INSERT IGNORE INTO faction_permissions(faction_id,rank_level,permission_key,allowed)
SELECT r.faction_id,r.rank_level,p.permission_key,IF(r.rank_level>=5,1,0)
FROM faction_ranks r
CROSS JOIN (
 SELECT 'management.access' AS permission_key UNION ALL
 SELECT 'member.manage' UNION ALL SELECT 'finance.manage' UNION ALL
 SELECT 'rank.manage' UNION ALL SELECT 'logs.view' UNION ALL
 SELECT 'service.manage' UNION ALL SELECT 'locker.manage' UNION ALL
 SELECT 'vehicle.manage'
) p;

CREATE TABLE IF NOT EXISTS faction_points(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,faction_id INT UNSIGNED NOT NULL,point_type VARCHAR(24) NOT NULL,
 point_code SMALLINT UNSIGNED NOT NULL DEFAULT 0,posx FLOAT NOT NULL DEFAULT 0,posy FLOAT NOT NULL DEFAULT 0,
 posz FLOAT NOT NULL DEFAULT 0,posa FLOAT NOT NULL DEFAULT 0,world INT NOT NULL DEFAULT 0,interior INT NOT NULL DEFAULT 0,
 created_at DATETIME NOT NULL,PRIMARY KEY(id),UNIQUE KEY uq_faction_point(faction_id,point_type,point_code),
 CONSTRAINT fk_faction_points FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS faction_services(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,faction_id INT UNSIGNED NOT NULL,service_code VARCHAR(40) NOT NULL,
 service_name VARCHAR(64) NOT NULL,price BIGINT UNSIGNED NOT NULL DEFAULT 0,enabled TINYINT UNSIGNED NOT NULL DEFAULT 1,
 PRIMARY KEY(id),UNIQUE KEY uq_faction_service(faction_id,service_code),
 CONSTRAINT fk_faction_services FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT IGNORE INTO faction_services(faction_id,service_code,service_name,price,enabled)
SELECT f.id,s.service_code,s.service_name,0,1
FROM factions f JOIN (
 SELECT 'weapon_license' AS service_code,'Weapon License' AS service_name UNION ALL
 SELECT 'driver_license','Basic Driver License' UNION ALL
 SELECT 'truck_license','Commercial Driver License' UNION ALL
 SELECT 'lumber_license','Lumber License' UNION ALL
 SELECT 'criminal_clearance','Criminal Clearance Certificate' UNION ALL
 SELECT 'vehicle_plate','Vehicle Plate' UNION ALL
 SELECT 'health_certificate','Health Certificate' UNION ALL
 SELECT 'medicine','Medicine' UNION ALL
 SELECT 'antidepressant','Antidepressant' UNION ALL
 SELECT 'bandage','Bandage' UNION ALL
 SELECT 'public_salve','Public Salve' UNION ALL
 SELECT 'arch_id_card','Arch ID Card' UNION ALL
 SELECT 'property_purchase','Government Property Purchase' UNION ALL
 SELECT 'restaurant_food','Restaurant Food'
) s
WHERE f.type='GOV' AND f.is_active=1
AND f.id=(SELECT MIN(id) FROM factions WHERE type='GOV' AND is_active=1);

CREATE TABLE IF NOT EXISTS faction_storage(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,faction_id INT UNSIGNED NOT NULL,item_type VARCHAR(32) NOT NULL,
 item_key VARCHAR(48) NOT NULL,quantity BIGINT UNSIGNED NOT NULL DEFAULT 0,unit_weight DECIMAL(12,3) NOT NULL DEFAULT 0,
 updated_at DATETIME NOT NULL,PRIMARY KEY(id),UNIQUE KEY uq_faction_storage(faction_id,item_type,item_key),
 CONSTRAINT fk_faction_storage FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS faction_crafting(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,faction_id INT UNSIGNED NOT NULL,recipe_key VARCHAR(48) NOT NULL,
 cooldown_until INT UNSIGNED NOT NULL DEFAULT 0,stock BIGINT UNSIGNED NOT NULL DEFAULT 0,updated_at DATETIME NOT NULL,
 PRIMARY KEY(id),UNIQUE KEY uq_faction_recipe(faction_id,recipe_key),
 CONSTRAINT fk_faction_crafting FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS faction_garages(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,faction_id INT UNSIGNED NOT NULL,garage_type ENUM('MAIN','BROKE') NOT NULL,
 name VARCHAR(48) NOT NULL DEFAULT '',posx FLOAT NOT NULL DEFAULT 0,posy FLOAT NOT NULL DEFAULT 0,posz FLOAT NOT NULL DEFAULT 0,
 posa FLOAT NOT NULL DEFAULT 0,world INT NOT NULL DEFAULT 0,interior INT NOT NULL DEFAULT 0,active TINYINT UNSIGNED NOT NULL DEFAULT 1,
 PRIMARY KEY(id),KEY idx_faction_garage(faction_id,garage_type,active),
 CONSTRAINT fk_faction_garage FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
ALTER TABLE faction_garages
 ADD COLUMN IF NOT EXISTS spawnx FLOAT NOT NULL DEFAULT 0,
 ADD COLUMN IF NOT EXISTS spawny FLOAT NOT NULL DEFAULT 0,
 ADD COLUMN IF NOT EXISTS spawnz FLOAT NOT NULL DEFAULT 0,
 ADD COLUMN IF NOT EXISTS spawna FLOAT NOT NULL DEFAULT 0;
CREATE TABLE IF NOT EXISTS faction_vehicles(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,faction_id INT UNSIGNED NOT NULL,model_id SMALLINT UNSIGNED NOT NULL,
 color1 SMALLINT UNSIGNED NOT NULL DEFAULT 0,color2 SMALLINT UNSIGNED NOT NULL DEFAULT 0,home_garage_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 responsible_id INT UNSIGNED NOT NULL DEFAULT 0,broke TINYINT UNSIGNED NOT NULL DEFAULT 0,vehicle_health FLOAT NOT NULL DEFAULT 1000,
 component_cost INT UNSIGNED NOT NULL DEFAULT 0,is_spawned TINYINT UNSIGNED NOT NULL DEFAULT 0,repairing TINYINT UNSIGNED NOT NULL DEFAULT 0,active TINYINT UNSIGNED NOT NULL DEFAULT 1,PRIMARY KEY(id),
 KEY idx_faction_vehicles(faction_id,active,broke),
 CONSTRAINT fk_faction_vehicles FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS faction_logs(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,faction_id INT UNSIGNED NOT NULL,actor_id INT UNSIGNED NOT NULL DEFAULT 0,
 action VARCHAR(32) NOT NULL,detail VARCHAR(255) NOT NULL DEFAULT '',created_at DATETIME NOT NULL,
 PRIMARY KEY(id),KEY idx_faction_logs(faction_id,created_at),
 CONSTRAINT fk_faction_logs FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS faction_finance(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,faction_id INT UNSIGNED NOT NULL,actor_id INT UNSIGNED NOT NULL DEFAULT 0,
 direction ENUM('IN','OUT') NOT NULL,amount BIGINT UNSIGNED NOT NULL,source VARCHAR(48) NOT NULL,
 reference_id BIGINT UNSIGNED NOT NULL DEFAULT 0,created_at DATETIME NOT NULL,PRIMARY KEY(id),
 KEY idx_faction_finance(faction_id,created_at),
 CONSTRAINT fk_faction_finance FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS faction_invoices(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,faction_id INT UNSIGNED NOT NULL,sender_id INT UNSIGNED NOT NULL,
 receiver_id INT UNSIGNED NOT NULL,amount BIGINT UNSIGNED NOT NULL,service VARCHAR(64) NOT NULL,
 status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0=pending acceptance,1=accepted,2=paid,3=cancelled',
 created_at DATETIME NOT NULL,accepted_at DATETIME NULL,paid_at DATETIME NULL,PRIMARY KEY(id),
 KEY idx_invoice_receiver_status(receiver_id,status,id),KEY idx_invoice_sender(sender_id,id),
 CONSTRAINT fk_faction_invoice FOREIGN KEY(faction_id) REFERENCES factions(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS faction_bank_points(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,faction_id INT UNSIGNED NOT NULL,point_type ENUM('TREASURY','PUBLIC') NOT NULL,
 posx FLOAT NOT NULL DEFAULT 0,posy FLOAT NOT NULL DEFAULT 0,posz FLOAT NOT NULL DEFAULT 0,posa FLOAT NOT NULL DEFAULT 0,
 world INT NOT NULL DEFAULT 0,interior INT NOT NULL DEFAULT 0,active TINYINT UNSIGNED NOT NULL DEFAULT 1,
 PRIMARY KEY(id),KEY idx_faction_bank_point(faction_id,point_type,active),
 CONSTRAINT fk_faction_bank_point FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS faction_mdc_points(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,faction_id INT UNSIGNED NOT NULL,posx FLOAT NOT NULL DEFAULT 0,
 posy FLOAT NOT NULL DEFAULT 0,posz FLOAT NOT NULL DEFAULT 0,world INT NOT NULL DEFAULT 0,interior INT NOT NULL DEFAULT 0,
 active TINYINT UNSIGNED NOT NULL DEFAULT 1,PRIMARY KEY(id),KEY idx_faction_mdc_point(faction_id,active),
 CONSTRAINT fk_faction_mdc_point FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DELIMITER $$
DROP PROCEDURE IF EXISTS Faction_CreateInvoice$$
CREATE PROCEDURE Faction_CreateInvoice(IN p_sender INT UNSIGNED,IN p_receiver INT UNSIGNED,IN p_faction INT UNSIGNED,IN p_amount BIGINT UNSIGNED,IN p_service VARCHAR(64))
BEGIN
 DECLARE v_slots INT DEFAULT 0; DECLARE v_card INT UNSIGNED DEFAULT 0; DECLARE v_invoice BIGINT UNSIGNED DEFAULT 0;
 START TRANSACTION;
 SELECT invoice_count,bankcard_expiry INTO v_slots,v_card FROM players WHERE reg_id=p_receiver FOR UPDATE;
 IF v_card<=UNIX_TIMESTAMP() THEN ROLLBACK; SELECT 0 AS success,1 AS reason,0 AS invoice_id;
 ELSEIF v_slots>=3 THEN ROLLBACK; SELECT 0 AS success,2 AS reason,0 AS invoice_id;
 ELSE
  UPDATE players SET invoice_count=invoice_count+1 WHERE reg_id=p_receiver;
  INSERT INTO faction_invoices(faction_id,sender_id,receiver_id,amount,service,status,created_at) VALUES(p_faction,p_sender,p_receiver,p_amount,p_service,0,NOW());
  SET v_invoice=LAST_INSERT_ID(); COMMIT; SELECT 1 AS success,0 AS reason,v_invoice AS invoice_id;
 END IF;
END$$
DROP PROCEDURE IF EXISTS Faction_AcceptInvoice$$
CREATE PROCEDURE Faction_AcceptInvoice(IN p_receiver INT UNSIGNED,IN p_invoice BIGINT UNSIGNED)
BEGIN
 UPDATE faction_invoices SET status=1,accepted_at=NOW() WHERE id=p_invoice AND receiver_id=p_receiver AND status=0;
 SELECT ROW_COUNT() AS accepted;
END$$
DROP PROCEDURE IF EXISTS Faction_PayInvoice$$
CREATE PROCEDURE Faction_PayInvoice(IN p_receiver INT UNSIGNED,IN p_invoice BIGINT UNSIGNED)
BEGIN
 DECLARE v_faction INT UNSIGNED DEFAULT 0; DECLARE v_receiver INT UNSIGNED DEFAULT 0;
 DECLARE v_amount BIGINT UNSIGNED DEFAULT 0; DECLARE v_status TINYINT UNSIGNED DEFAULT 0;
 DECLARE v_balance BIGINT DEFAULT 0; DECLARE v_card INT UNSIGNED DEFAULT 0;
 START TRANSACTION;
 SELECT faction_id,receiver_id,amount,status INTO v_faction,v_receiver,v_amount,v_status FROM faction_invoices WHERE id=p_invoice FOR UPDATE;
 IF v_status<>1 OR v_receiver<>p_receiver THEN ROLLBACK; SELECT 0 AS success,1 AS reason,0 AS amount;
 ELSE
  SELECT bmoney,bankcard_expiry INTO v_balance,v_card FROM players WHERE reg_id=p_receiver FOR UPDATE;
  IF v_card<=UNIX_TIMESTAMP() THEN ROLLBACK; SELECT 0 AS success,3 AS reason,0 AS amount;
  ELSEIF v_balance<v_amount THEN ROLLBACK; SELECT 0 AS success,2 AS reason,0 AS amount;
  ELSE
   UPDATE players SET bmoney=bmoney-v_amount,invoice_count=IF(invoice_count>0,invoice_count-1,0) WHERE reg_id=p_receiver;
   UPDATE factions SET bank_balance=bank_balance+v_amount WHERE id=v_faction;
   UPDATE faction_invoices SET status=2,paid_at=NOW() WHERE id=p_invoice;
   INSERT INTO faction_finance(faction_id,actor_id,direction,amount,source,reference_id,created_at) VALUES(v_faction,p_receiver,'IN',v_amount,'PUBLIC_INVOICE',p_invoice,NOW());
   COMMIT; SELECT 1 AS success,0 AS reason,v_amount AS amount;
  END IF;
 END IF;
END$$

DROP PROCEDURE IF EXISTS Faction_RepairVehicle$$
CREATE PROCEDURE Faction_RepairVehicle(IN p_faction INT UNSIGNED,IN p_asset BIGINT UNSIGNED,IN p_actor INT UNSIGNED)
BEGIN
 DECLARE v_cost INT UNSIGNED DEFAULT 0;
 DECLARE v_broke TINYINT UNSIGNED DEFAULT 0;
 DECLARE v_spawned TINYINT UNSIGNED DEFAULT 0;
 DECLARE v_stock BIGINT UNSIGNED DEFAULT 0;
 START TRANSACTION;
 SELECT component_cost,broke,is_spawned INTO v_cost,v_broke,v_spawned
   FROM faction_vehicles WHERE id=p_asset AND faction_id=p_faction AND active=1 FOR UPDATE;
 IF v_broke<>1 OR v_spawned<>1 THEN
  ROLLBACK; SELECT 0 AS success,1 AS reason;
 ELSE
  SELECT COALESCE(MAX(quantity),0) INTO v_stock
   FROM faction_storage WHERE faction_id=p_faction AND item_type='COMPONENT' AND item_key='COMPONENT';
  IF v_cost<1 OR v_stock<v_cost THEN
   ROLLBACK; SELECT 0 AS success,2 AS reason;
  ELSE
   UPDATE faction_storage SET quantity=quantity-v_cost,updated_at=NOW()
    WHERE faction_id=p_faction AND item_type='COMPONENT' AND item_key='COMPONENT' AND quantity>=v_cost;
   IF ROW_COUNT()=0 THEN
    ROLLBACK; SELECT 0 AS success,2 AS reason;
   ELSE
    UPDATE faction_vehicles SET vehicle_health=1000,broke=0,is_spawned=0,repairing=0
      WHERE id=p_asset AND faction_id=p_faction;
    INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
      VALUES(p_faction,p_actor,'VEHICLE_REPAIR',CONCAT('Asset ',p_asset,' repaired; component ',v_cost),NOW());
    COMMIT; SELECT 1 AS success,0 AS reason;
   END IF;
  END IF;
 END IF;
END$$


DROP PROCEDURE IF EXISTS Faction_CreditGovTreasury$$
CREATE PROCEDURE Faction_CreditGovTreasury(IN p_amount BIGINT UNSIGNED,IN p_actor INT UNSIGNED,IN p_source VARCHAR(48))
BEGIN
 DECLARE v_faction INT UNSIGNED DEFAULT 0;
 START TRANSACTION;
 SELECT MIN(id) INTO v_faction FROM factions WHERE type='GOV' AND is_active=1;
 IF v_faction=0 OR p_amount=0 THEN
  ROLLBACK; SELECT 0 AS success,0 AS faction_id;
 ELSE
  UPDATE factions SET bank_balance=bank_balance+p_amount WHERE id=v_faction;
  INSERT INTO faction_finance(faction_id,actor_id,direction,amount,source,reference_id,created_at)
    VALUES(v_faction,p_actor,'IN',p_amount,p_source,0,NOW());
  COMMIT; SELECT 1 AS success,v_faction AS faction_id;
 END IF;
END$$

DELIMITER ;
COMMIT;
