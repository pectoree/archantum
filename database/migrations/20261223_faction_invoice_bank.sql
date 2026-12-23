-- Dynamic faction, invoice, and Arch Bank Card migration. Legacy faction IDs are kept.
-- Player money and invoice-slot updates must participate in the same ACID transaction.
ALTER TABLE players ENGINE=InnoDB;
ALTER TABLE players ADD COLUMN IF NOT EXISTS faction_duty_minutes SMALLINT UNSIGNED NOT NULL DEFAULT 0;
ALTER TABLE players ADD COLUMN IF NOT EXISTS faction_armor TINYINT UNSIGNED NOT NULL DEFAULT 0;
ALTER TABLE players
 ADD COLUMN IF NOT EXISTS drug_use_count INT UNSIGNED NOT NULL DEFAULT 0,
 ADD COLUMN IF NOT EXISTS drug_test_value INT UNSIGNED NOT NULL DEFAULT 0,
 ADD COLUMN IF NOT EXISTS drug_test_time INT UNSIGNED NOT NULL DEFAULT 0,
 ADD COLUMN IF NOT EXISTS health_cert_time INT UNSIGNED NOT NULL DEFAULT 0,
 ADD COLUMN IF NOT EXISTS testdrug INT UNSIGNED NOT NULL DEFAULT 0,
 ADD COLUMN IF NOT EXISTS criminal_cert_time INT UNSIGNED NOT NULL DEFAULT 0;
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
INSERT IGNORE INTO faction_ranks(faction_id,rank_level,rank_name,access_tier) SELECT id,3,'Senior',1 FROM factions WHERE id BETWEEN 1 AND 5;
INSERT IGNORE INTO faction_ranks(faction_id,rank_level,rank_name,access_tier) SELECT id,4,'Supervisor',1 FROM factions WHERE id BETWEEN 1 AND 5;
INSERT IGNORE INTO faction_ranks(faction_id,rank_level,rank_name,access_tier) SELECT id,5,'Manager',1 FROM factions WHERE id BETWEEN 1 AND 5;
INSERT IGNORE INTO faction_ranks(faction_id,rank_level,rank_name,access_tier) SELECT id,6,'Director',1 FROM factions WHERE id BETWEEN 1 AND 5;
INSERT IGNORE INTO faction_ranks(faction_id,rank_level,rank_name,access_tier) SELECT id,7,'Deputy Manager',2 FROM factions WHERE id BETWEEN 1 AND 5;
INSERT IGNORE INTO faction_ranks(faction_id,rank_level,rank_name,access_tier) SELECT id,8,'Assistant Director',2 FROM factions WHERE id BETWEEN 1 AND 5;
INSERT IGNORE INTO faction_ranks(faction_id,rank_level,rank_name,access_tier) SELECT id,9,'Deputy Chief',2 FROM factions WHERE id BETWEEN 1 AND 5;
INSERT IGNORE INTO faction_ranks(faction_id,rank_level,rank_name,access_tier) SELECT id,10,'Chief',3 FROM factions WHERE id BETWEEN 1 AND 5;

CREATE TABLE IF NOT EXISTS faction_permissions(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,faction_id INT UNSIGNED NOT NULL,rank_level SMALLINT UNSIGNED NOT NULL,
 permission_key VARCHAR(48) NOT NULL,allowed TINYINT UNSIGNED NOT NULL DEFAULT 0,PRIMARY KEY(id),
 UNIQUE KEY uq_faction_permission(faction_id,rank_level,permission_key),
 CONSTRAINT fk_faction_permissions FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT IGNORE INTO faction_permissions(faction_id,rank_level,permission_key,allowed) SELECT id,10,'management.access',1 FROM factions WHERE id BETWEEN 1 AND 5;


INSERT IGNORE INTO faction_permissions(faction_id,rank_level,permission_key,allowed)
SELECT r.faction_id,r.rank_level,p.permission_key,IF(r.rank_level>=10,1,0)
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
 SELECT 'restaurant_food','Restaurant Food' UNION ALL
 SELECT 'news_advertisement','News Advertisement'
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

CREATE TABLE IF NOT EXISTS faction_recipes(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
 faction_id INT UNSIGNED NOT NULL,
 recipe_key VARCHAR(48) NOT NULL,
 output_item VARCHAR(48) NOT NULL,
 component_cost INT UNSIGNED NOT NULL DEFAULT 0,
 material_cost INT UNSIGNED NOT NULL DEFAULT 0,
 marijuana_cost INT UNSIGNED NOT NULL DEFAULT 0,
 batch_size SMALLINT UNSIGNED NOT NULL DEFAULT 1,
 cooldown_seconds INT UNSIGNED NOT NULL DEFAULT 0,
 PRIMARY KEY(id),
 UNIQUE KEY uq_faction_recipe_config(faction_id,recipe_key),
 CONSTRAINT fk_faction_recipe_config FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS faction_armor_stock(
 faction_id INT UNSIGNED NOT NULL,
 quantity INT UNSIGNED NOT NULL DEFAULT 0,
 last_regen INT UNSIGNED NOT NULL DEFAULT 0,
 PRIMARY KEY(faction_id),
 CONSTRAINT fk_faction_armor_stock FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


INSERT IGNORE INTO faction_recipes(faction_id,recipe_key,output_item,component_cost,material_cost,batch_size,cooldown_seconds)
SELECT f.id,r.weapon_id,r.weapon_id,0,0,1,3600
FROM factions f
CROSS JOIN (SELECT '3' AS weapon_id UNION ALL SELECT '24' UNION ALL SELECT '22' UNION ALL SELECT '29' UNION ALL SELECT '31' UNION ALL SELECT '34') r
WHERE f.type='PD' AND f.is_active=1;


INSERT IGNORE INTO faction_recipes(faction_id,recipe_key,output_item,marijuana_cost,batch_size,cooldown_seconds)
SELECT f.id,r.key_name,r.output_name,0,5,1 FROM factions f
CROSS JOIN (
 SELECT 'MEDICINE' AS key_name,'Medicine' AS output_name UNION ALL
 SELECT 'ANTIDEPRESSANT','Antidepressant' UNION ALL SELECT 'BANDAGE','Bandage'
) r
WHERE f.type='MD' AND f.is_active=1;

INSERT IGNORE INTO faction_services(faction_id,service_code,service_name,price,enabled)
SELECT id,'import_marijuana','Import Marijuana',0,1 FROM factions WHERE type='MD' AND is_active=1;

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
 component_cost INT UNSIGNED NOT NULL DEFAULT 0,is_spawned TINYINT UNSIGNED NOT NULL DEFAULT 0,repairing TINYINT UNSIGNED NOT NULL DEFAULT 0,broke_at DATETIME NULL,active TINYINT UNSIGNED NOT NULL DEFAULT 1,PRIMARY KEY(id),
 KEY idx_faction_vehicles(faction_id,active,broke),
 CONSTRAINT fk_faction_vehicles FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
ALTER TABLE faction_vehicles ADD COLUMN IF NOT EXISTS broke_at DATETIME NULL;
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


DROP PROCEDURE IF EXISTS Faction_CraftGun$$
CREATE PROCEDURE Faction_CraftGun(IN p_faction INT UNSIGNED,IN p_recipe VARCHAR(48),IN p_actor INT UNSIGNED)
BEGIN
 DECLARE v_exists INT DEFAULT 0;
 DECLARE v_component INT UNSIGNED DEFAULT 0;
 DECLARE v_material INT UNSIGNED DEFAULT 0;
 DECLARE v_cooldown INT UNSIGNED DEFAULT 0;
 DECLARE v_until INT UNSIGNED DEFAULT 0;
 DECLARE v_comp_stock BIGINT UNSIGNED DEFAULT 0;
 DECLARE v_mat_stock BIGINT UNSIGNED DEFAULT 0;
 DECLARE v_output VARCHAR(48) DEFAULT '';
 DECLARE v_ammo INT UNSIGNED DEFAULT 0;
 DECLARE v_weight DECIMAL(12,3) DEFAULT 0;
 START TRANSACTION;
 SELECT COUNT(*) INTO v_exists FROM factions WHERE id=p_faction AND type='PD' AND is_active=1 FOR UPDATE;
 SELECT COALESCE(MAX(output_item),''),COALESCE(MAX(component_cost),0),COALESCE(MAX(material_cost),0),COALESCE(MAX(cooldown_seconds),3600)
 INTO v_output,v_component,v_material,v_cooldown
 FROM faction_recipes WHERE faction_id=p_faction AND recipe_key=p_recipe;
 INSERT IGNORE INTO faction_crafting(faction_id,recipe_key,cooldown_until,stock,updated_at)
 VALUES(p_faction,p_recipe,0,0,NOW());
 SELECT cooldown_until INTO v_until FROM faction_crafting WHERE faction_id=p_faction AND recipe_key=p_recipe FOR UPDATE;
 SELECT COALESCE(SUM(quantity),0) INTO v_comp_stock FROM faction_storage WHERE faction_id=p_faction AND item_type='COMPONENT' AND item_key='COMPONENT' FOR UPDATE;
 SELECT COALESCE(SUM(quantity),0) INTO v_mat_stock FROM faction_storage WHERE faction_id=p_faction AND item_type='MATERIAL' AND item_key='MATERIAL' FOR UPDATE;
 IF v_exists=0 OR v_output='' THEN
  ROLLBACK; SELECT 0 AS success,3 AS reason;
 ELSEIF v_until>UNIX_TIMESTAMP() THEN
  ROLLBACK; SELECT 0 AS success,1 AS reason;
 ELSEIF v_comp_stock<v_component OR v_mat_stock<v_material THEN
  ROLLBACK; SELECT 0 AS success,2 AS reason;
 ELSE
  UPDATE faction_storage SET quantity=quantity-v_component,updated_at=NOW()
   WHERE faction_id=p_faction AND item_type='COMPONENT' AND item_key='COMPONENT' AND v_component>0;
  UPDATE faction_storage SET quantity=quantity-v_material,updated_at=NOW()
   WHERE faction_id=p_faction AND item_type='MATERIAL' AND item_key='MATERIAL' AND v_material>0;
  SET v_ammo=CASE p_recipe WHEN '24' THEN 100 WHEN '22' THEN 100 WHEN '29' THEN 120 WHEN '31' THEN 120 WHEN '34' THEN 30 ELSE 0 END;
  SET v_weight=CASE p_recipe WHEN '3' THEN 500 WHEN '24' THEN 1000 WHEN '22' THEN 900 WHEN '29' THEN 3000 WHEN '31' THEN 3500 WHEN '34' THEN 6000 ELSE 0 END;
  INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at)
   VALUES(p_faction,'WEAPON',v_output,1,v_weight,NOW())
   ON DUPLICATE KEY UPDATE quantity=quantity+1,unit_weight=VALUES(unit_weight),updated_at=NOW();
  IF v_ammo>0 THEN
   INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at)
    VALUES(p_faction,'AMMO',p_recipe,v_ammo,10,NOW())
    ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity),unit_weight=VALUES(unit_weight),updated_at=NOW();
  END IF;
  UPDATE faction_crafting SET cooldown_until=UNIX_TIMESTAMP()+v_cooldown,updated_at=NOW()
   WHERE faction_id=p_faction AND recipe_key=p_recipe;
  INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
   VALUES(p_faction,p_actor,'GUN_CRAFT',CONCAT('Crafted weapon ',v_output),NOW());
  COMMIT; SELECT 1 AS success,0 AS reason;
 END IF;
END$$

DROP PROCEDURE IF EXISTS Faction_TakeWeapon$$
CREATE PROCEDURE Faction_TakeWeapon(IN p_faction INT UNSIGNED,IN p_weapon VARCHAR(48),IN p_actor INT UNSIGNED)
BEGIN
 DECLARE v_ammo INT UNSIGNED DEFAULT 0;
 DECLARE v_exists INT DEFAULT 0;
 START TRANSACTION;
 SET v_ammo=CASE p_weapon WHEN '24' THEN 100 WHEN '22' THEN 100 WHEN '29' THEN 120 WHEN '31' THEN 120 WHEN '34' THEN 30 ELSE 0 END;
 UPDATE faction_storage SET quantity=quantity-1,updated_at=NOW()
  WHERE faction_id=p_faction AND item_type='WEAPON' AND item_key=p_weapon AND quantity>0;
 IF ROW_COUNT()=0 THEN
  ROLLBACK; SELECT 0 AS success,0 AS ammo;
 ELSE
  IF v_ammo>0 THEN
   UPDATE faction_storage SET quantity=quantity-v_ammo,updated_at=NOW()
    WHERE faction_id=p_faction AND item_type='AMMO' AND item_key=p_weapon AND quantity>=v_ammo;
   SET v_exists=ROW_COUNT();
   IF v_exists=0 THEN
    ROLLBACK; SELECT 0 AS success,0 AS ammo;
   ELSE
    INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
     VALUES(p_faction,p_actor,'WEAPON_TAKE',CONCAT('Weapon ',p_weapon),NOW());
    COMMIT; SELECT 1 AS success,v_ammo AS ammo;
   END IF;
  ELSE
   INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
    VALUES(p_faction,p_actor,'WEAPON_TAKE',CONCAT('Weapon ',p_weapon),NOW());
   COMMIT; SELECT 1 AS success,1 AS ammo;
  END IF;
 END IF;
END$$

DROP PROCEDURE IF EXISTS Faction_TakeArmor$$
CREATE PROCEDURE Faction_TakeArmor(IN p_faction INT UNSIGNED,IN p_amount INT UNSIGNED,IN p_actor INT UNSIGNED)
BEGIN
 DECLARE v_stock INT UNSIGNED DEFAULT 0;
 DECLARE v_last INT UNSIGNED DEFAULT 0;
 DECLARE v_now INT UNSIGNED DEFAULT UNIX_TIMESTAMP();
 DECLARE v_added INT UNSIGNED DEFAULT 0;
 START TRANSACTION;
 INSERT IGNORE INTO faction_armor_stock(faction_id,quantity,last_regen) VALUES(p_faction,0,v_now);
 SELECT quantity,last_regen INTO v_stock,v_last FROM faction_armor_stock WHERE faction_id=p_faction FOR UPDATE;
 SET v_added=FLOOR((v_now-v_last)/3600)*200;
 SET v_stock=LEAST(200,v_stock+v_added);
 IF p_amount<1 OR p_amount>80 THEN
  ROLLBACK; SELECT 0 AS success,0 AS stock;
 ELSEIF v_stock<p_amount THEN
  UPDATE faction_armor_stock SET quantity=v_stock,last_regen=v_last+FLOOR((v_now-v_last)/3600)*3600 WHERE faction_id=p_faction;
  COMMIT; SELECT 0 AS success,v_stock AS stock;
 ELSE
  UPDATE faction_armor_stock SET quantity=v_stock-p_amount,last_regen=v_last+FLOOR((v_now-v_last)/3600)*3600 WHERE faction_id=p_faction;
  INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at)
   VALUES(p_faction,'ARMOR','ARMOR',p_amount,10,NOW())
   ON DUPLICATE KEY UPDATE quantity=quantity+p_amount,unit_weight=10,updated_at=NOW();
  INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
   VALUES(p_faction,p_actor,'ARMOR_TAKE',CONCAT('Armor ',p_amount),NOW());
  COMMIT; SELECT 1 AS success,v_stock-p_amount AS stock;
 END IF;
END$$

DROP PROCEDURE IF EXISTS Faction_ReturnArmor$$
CREATE PROCEDURE Faction_ReturnArmor(IN p_faction INT UNSIGNED,IN p_amount INT UNSIGNED,IN p_issued INT UNSIGNED,IN p_actor INT UNSIGNED)
BEGIN
 DECLARE v_stock INT UNSIGNED DEFAULT 0;
 DECLARE v_last INT UNSIGNED DEFAULT 0;
 DECLARE v_now INT UNSIGNED DEFAULT UNIX_TIMESTAMP();
 DECLARE v_added INT UNSIGNED DEFAULT 0;
 START TRANSACTION;
 INSERT IGNORE INTO faction_armor_stock(faction_id,quantity,last_regen) VALUES(p_faction,0,v_now);
 SELECT quantity,last_regen INTO v_stock,v_last FROM faction_armor_stock WHERE faction_id=p_faction FOR UPDATE;
 SET v_added=FLOOR((v_now-v_last)/3600)*200;
 SET v_stock=LEAST(200,v_stock+v_added+p_amount);
 UPDATE faction_armor_stock SET quantity=v_stock,last_regen=v_last+FLOOR((v_now-v_last)/3600)*3600 WHERE faction_id=p_faction;
 UPDATE faction_storage SET quantity=GREATEST(0,quantity-p_issued),updated_at=NOW()
  WHERE faction_id=p_faction AND item_type='ARMOR' AND item_key='ARMOR';
 INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
  VALUES(p_faction,p_actor,'ARMOR_RETURN',CONCAT('Returned ',p_amount,' of ',p_issued),NOW());
 COMMIT; SELECT 1 AS success;
END$$


DROP PROCEDURE IF EXISTS Faction_CraftDrug$$
CREATE PROCEDURE Faction_CraftDrug(IN p_faction INT UNSIGNED,IN p_recipe VARCHAR(48),IN p_actor INT UNSIGNED)
BEGIN
 DECLARE v_exists INT DEFAULT 0;
 DECLARE v_output VARCHAR(48) DEFAULT '';
 DECLARE v_cost INT UNSIGNED DEFAULT 0;
 DECLARE v_batch INT UNSIGNED DEFAULT 5;
 DECLARE v_cooldown INT UNSIGNED DEFAULT 1;
 DECLARE v_until INT UNSIGNED DEFAULT 0;
 DECLARE v_stock BIGINT UNSIGNED DEFAULT 0;
 START TRANSACTION;
 SELECT COUNT(*) INTO v_exists FROM factions WHERE id=p_faction AND type='MD' AND is_active=1 FOR UPDATE;
 SELECT COALESCE(MAX(output_item),''),COALESCE(MAX(marijuana_cost),0),COALESCE(MAX(batch_size),5),COALESCE(MAX(cooldown_seconds),1)
 INTO v_output,v_cost,v_batch,v_cooldown FROM faction_recipes WHERE faction_id=p_faction AND recipe_key=p_recipe;
 INSERT IGNORE INTO faction_crafting(faction_id,recipe_key,cooldown_until,stock,updated_at)
 VALUES(p_faction,p_recipe,0,0,NOW());
 SELECT cooldown_until INTO v_until FROM faction_crafting WHERE faction_id=p_faction AND recipe_key=p_recipe FOR UPDATE;
 SELECT COALESCE(SUM(quantity),0) INTO v_stock FROM faction_storage
  WHERE faction_id=p_faction AND item_type='DRUG_RAW' AND item_key='Marijuana' FOR UPDATE;
 IF v_exists=0 OR v_output='' OR v_cost<1 THEN
  ROLLBACK; SELECT 0 AS success,3 AS reason;
 ELSEIF v_until>UNIX_TIMESTAMP() THEN
  ROLLBACK; SELECT 0 AS success,1 AS reason;
 ELSEIF v_stock<v_cost THEN
  ROLLBACK; SELECT 0 AS success,2 AS reason;
 ELSE
  UPDATE faction_storage SET quantity=quantity-v_cost,updated_at=NOW()
   WHERE faction_id=p_faction AND item_type='DRUG_RAW' AND item_key='Marijuana' AND quantity>=v_cost;
  INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at)
   VALUES(p_faction,'MEDICINE',v_output,v_batch,5,NOW())
   ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity),unit_weight=VALUES(unit_weight),updated_at=NOW();
  UPDATE faction_crafting SET cooldown_until=UNIX_TIMESTAMP()+GREATEST(v_cooldown,1),updated_at=NOW()
   WHERE faction_id=p_faction AND recipe_key=p_recipe;
  INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
   VALUES(p_faction,p_actor,'DRUG_CRAFT',CONCAT(v_output,' x',v_batch),NOW());
  COMMIT; SELECT 1 AS success,0 AS reason;
 END IF;
END$$

DROP PROCEDURE IF EXISTS Faction_TakeMedicine$$
CREATE PROCEDURE Faction_TakeMedicine(IN p_faction INT UNSIGNED,IN p_item VARCHAR(48),IN p_amount INT UNSIGNED,IN p_actor INT UNSIGNED)
BEGIN
 START TRANSACTION;
 UPDATE faction_storage SET quantity=quantity-p_amount,updated_at=NOW()
  WHERE faction_id=p_faction AND item_type='MEDICINE' AND item_key=p_item AND quantity>=p_amount AND p_amount>0;
 IF ROW_COUNT()=0 THEN
  ROLLBACK; SELECT 0 AS success;
 ELSE
  INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
   VALUES(p_faction,p_actor,'MEDICINE_TAKE',CONCAT(p_item,' x',p_amount),NOW());
  COMMIT; SELECT 1 AS success;
 END IF;
END$$

DROP PROCEDURE IF EXISTS Faction_ReturnMedicine$$
CREATE PROCEDURE Faction_ReturnMedicine(IN p_faction INT UNSIGNED,IN p_item VARCHAR(48),IN p_amount INT UNSIGNED)
BEGIN
 INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at)
  VALUES(p_faction,'MEDICINE',p_item,p_amount,5,NOW())
  ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity),updated_at=NOW();
 SELECT 1 AS success;
END$$

DROP PROCEDURE IF EXISTS Faction_ImportMarijuana$$
CREATE PROCEDURE Faction_ImportMarijuana(IN p_faction INT UNSIGNED,IN p_grams INT UNSIGNED,IN p_total BIGINT UNSIGNED,IN p_actor INT UNSIGNED)
BEGIN
 DECLARE v_gov INT UNSIGNED DEFAULT 0;
 START TRANSACTION;
 SELECT MIN(id) INTO v_gov FROM factions WHERE type='GOV' AND is_active=1;
 UPDATE factions SET bank_balance=bank_balance-p_total WHERE id=p_faction AND type='MD' AND bank_balance>=p_total AND p_grams>=10 AND MOD(p_grams,10)=0;
 IF ROW_COUNT()=0 OR v_gov=0 THEN
  ROLLBACK; SELECT 0 AS success,1 AS reason;
 ELSE
  UPDATE factions SET bank_balance=bank_balance+p_total WHERE id=v_gov;
  INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at)
   VALUES(p_faction,'DRUG_RAW','Marijuana',p_grams,1,NOW())
   ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity),unit_weight=1,updated_at=NOW();
  INSERT INTO faction_finance(faction_id,actor_id,direction,amount,source,reference_id,created_at)
   VALUES(p_faction,p_actor,'OUT',p_total,'MARIJUANA_IMPORT',0,NOW());
  INSERT INTO faction_finance(faction_id,actor_id,direction,amount,source,reference_id,created_at)
   VALUES(v_gov,p_actor,'IN',p_total,'MARIJUANA_IMPORT',0,NOW());
  INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
   VALUES(p_faction,p_actor,'MARIJUANA_IMPORT',CONCAT(p_grams,' grams'),NOW());
  COMMIT; SELECT 1 AS success,0 AS reason;
 END IF;
END$$


DROP PROCEDURE IF EXISTS Faction_BankTransfer$$
CREATE PROCEDURE Faction_BankTransfer(IN p_faction INT UNSIGNED,IN p_player INT UNSIGNED,IN p_amount BIGINT UNSIGNED,IN p_direction TINYINT UNSIGNED)
BEGIN
 DECLARE v_type VARCHAR(8) DEFAULT '';
 DECLARE v_cash BIGINT DEFAULT 0;
 DECLARE v_balance BIGINT DEFAULT 0;
 START TRANSACTION;
 SELECT type,bank_balance INTO v_type,v_balance FROM factions WHERE id=p_faction AND is_active=1 FOR UPDATE;
 SELECT money INTO v_cash FROM players WHERE reg_id=p_player FOR UPDATE;
 IF p_amount<1 OR v_type='' THEN
  ROLLBACK; SELECT 0 AS success,3 AS reason,0 AS bank_balance;
 ELSEIF p_direction=1 AND v_cash<p_amount THEN
  ROLLBACK; SELECT 0 AS success,1 AS reason,v_balance AS bank_balance;
 ELSEIF p_direction=2 AND v_balance<p_amount THEN
  ROLLBACK; SELECT 0 AS success,2 AS reason,v_balance AS bank_balance;
 ELSEIF p_direction=1 THEN
  UPDATE players SET money=money-p_amount WHERE reg_id=p_player;
  UPDATE factions SET bank_balance=bank_balance+p_amount WHERE id=p_faction;
  INSERT INTO faction_finance(faction_id,actor_id,direction,amount,source,reference_id,created_at)
   VALUES(p_faction,p_player,'IN',p_amount,'MEMBER_DEPOSIT',0,NOW());
  COMMIT;
  SELECT 1 AS success,0 AS reason,bank_balance FROM factions WHERE id=p_faction;
 ELSE
  UPDATE factions SET bank_balance=bank_balance-p_amount WHERE id=p_faction;
  UPDATE players SET money=money+p_amount WHERE reg_id=p_player;
  INSERT INTO faction_finance(faction_id,actor_id,direction,amount,source,reference_id,created_at)
   VALUES(p_faction,p_player,'OUT',p_amount,'MEMBER_WITHDRAW',0,NOW());
  COMMIT;
  SELECT 1 AS success,0 AS reason,bank_balance FROM factions WHERE id=p_faction;
 END IF;
END$$


DROP PROCEDURE IF EXISTS Faction_PayPublicService$$
CREATE PROCEDURE Faction_PayPublicService(
 IN p_player INT UNSIGNED,
 IN p_actor INT UNSIGNED,
 IN p_service VARCHAR(40)
)
BEGIN
 DECLARE v_found TINYINT DEFAULT 1;
 DECLARE v_player INT UNSIGNED DEFAULT 0;
 DECLARE v_gov INT UNSIGNED DEFAULT 0;
 DECLARE v_gov_lock INT UNSIGNED DEFAULT 0;
 DECLARE v_price BIGINT DEFAULT -1;
 DECLARE v_cash BIGINT DEFAULT 0;
 DECLARE v_new_cash BIGINT DEFAULT 0;
 DECLARE v_md_duty INT DEFAULT 0;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found=0;

 START TRANSACTION;
 SELECT reg_id,money INTO v_player,v_cash
  FROM players WHERE reg_id=p_player FOR UPDATE;
 IF v_found=0 THEN
  ROLLBACK; SELECT 0 AS success,1 AS reason,0 AS price,0 AS money;
 ELSE
  SELECT COALESCE(MIN(id),0) INTO v_gov
   FROM factions WHERE type='GOV' AND is_active=1;
  SELECT COALESCE(MAX(price),-1) INTO v_price
   FROM faction_services WHERE faction_id=v_gov AND service_code=p_service AND enabled=1;
  IF p_service='public_salve' THEN
   SELECT COUNT(*) INTO v_md_duty FROM players pl JOIN factions fm ON fm.id=pl.faction
    WHERE fm.type='MD' AND fm.is_active=1 AND pl.duty=1;
  END IF;
  IF v_gov<1 THEN
   ROLLBACK; SELECT 0 AS success,2 AS reason,0 AS price,v_cash AS money;
  ELSEIF v_price<0 THEN
   ROLLBACK; SELECT 0 AS success,3 AS reason,0 AS price,v_cash AS money;
  ELSEIF p_service='public_salve' AND v_md_duty>0 THEN
   ROLLBACK; SELECT 0 AS success,5 AS reason,v_price AS price,v_cash AS money;
  ELSEIF v_cash<v_price THEN
   ROLLBACK; SELECT 0 AS success,4 AS reason,v_price AS price,v_cash AS money;
  ELSE
   IF v_price>0 THEN
    UPDATE players SET money=money-v_price WHERE reg_id=p_player AND money>=v_price;
    IF ROW_COUNT()=0 THEN
     ROLLBACK; SELECT 0 AS success,4 AS reason,v_price AS price,v_cash AS money;
    ELSE
     UPDATE factions SET bank_balance=bank_balance+v_price WHERE id=v_gov AND is_active=1;
     IF ROW_COUNT()=0 THEN
      ROLLBACK; SELECT 0 AS success,2 AS reason,v_price AS price,v_cash AS money;
     ELSE
      INSERT INTO faction_finance(faction_id,actor_id,direction,amount,source,reference_id,created_at)
       VALUES(v_gov,p_actor,'IN',v_price,'PUBLIC_SERVICE',0,NOW());
     END IF;
    END IF;
   END IF;
   SELECT money INTO v_new_cash FROM players WHERE reg_id=p_player;
   COMMIT;
   SELECT 1 AS success,0 AS reason,v_price AS price,v_new_cash AS money;
  END IF;
 END IF;
END$$

DROP PROCEDURE IF EXISTS Faction_RefundPublicService$$
CREATE PROCEDURE Faction_RefundPublicService(
 IN p_player INT UNSIGNED,
 IN p_actor INT UNSIGNED,
 IN p_amount BIGINT UNSIGNED,
 IN p_service VARCHAR(40)
)
BEGIN
 DECLARE v_found TINYINT DEFAULT 1;
 DECLARE v_player INT UNSIGNED DEFAULT 0;
 DECLARE v_gov INT UNSIGNED DEFAULT 0;
 DECLARE v_lock INT UNSIGNED DEFAULT 0;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found=0;

 START TRANSACTION;
 SELECT reg_id INTO v_player FROM players WHERE reg_id=p_player FOR UPDATE;
 IF v_found=0 THEN
  ROLLBACK; SELECT 0 AS success;
 ELSE
  SELECT COALESCE(MIN(id),0) INTO v_gov FROM factions WHERE type='GOV' AND is_active=1;
  SET v_found=1;
  SELECT id INTO v_lock FROM factions WHERE id=v_gov AND is_active=1 FOR UPDATE;
  IF v_found=0 OR p_amount=0 THEN
   ROLLBACK; SELECT 0 AS success;
  ELSE
   UPDATE factions SET bank_balance=bank_balance-p_amount WHERE id=v_gov AND bank_balance>=p_amount;
   IF ROW_COUNT()=0 THEN
    ROLLBACK; SELECT 0 AS success;
   ELSE
    UPDATE players SET money=money+p_amount WHERE reg_id=p_player;
    INSERT INTO faction_finance(faction_id,actor_id,direction,amount,source,reference_id,created_at)
     VALUES(v_gov,p_actor,'OUT',p_amount,'PUBLIC_SERVICE_REFUND',0,NOW());
    COMMIT; SELECT 1 AS success;
   END IF;
  END IF;
 END IF;
END$$

DROP PROCEDURE IF EXISTS Faction_ClaimVehicle$$
CREATE PROCEDURE Faction_ClaimVehicle(
 IN p_faction INT UNSIGNED,
 IN p_asset BIGINT UNSIGNED,
 IN p_garage BIGINT UNSIGNED,
 IN p_actor INT UNSIGNED,
 IN p_repair TINYINT UNSIGNED
)
BEGIN
 DECLARE v_found TINYINT DEFAULT 1;
 DECLARE v_lock INT UNSIGNED DEFAULT 0;
 DECLARE v_type VARCHAR(8) DEFAULT '';
 DECLARE v_home BIGINT UNSIGNED DEFAULT 0;
 DECLARE v_broke TINYINT UNSIGNED DEFAULT 0;
 DECLARE v_spawned TINYINT UNSIGNED DEFAULT 0;
 DECLARE v_other INT UNSIGNED DEFAULT 0;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found=0;
 START TRANSACTION;
 SELECT id INTO v_lock FROM factions WHERE id=p_faction AND is_active=1 FOR UPDATE;
 IF v_found=0 THEN
  ROLLBACK; SELECT 0 AS success,3 AS reason;
 ELSE
  SET v_found=1;
  SELECT garage_type INTO v_type FROM faction_garages
   WHERE id=p_garage AND faction_id=p_faction AND active=1 FOR UPDATE;
  IF v_found=0 THEN
   ROLLBACK; SELECT 0 AS success,3 AS reason;
  ELSE
   SET v_found=1;
   SELECT home_garage_id,broke,is_spawned INTO v_home,v_broke,v_spawned
    FROM faction_vehicles WHERE id=p_asset AND faction_id=p_faction AND active=1 FOR UPDATE;
   IF v_found=0 OR v_spawned<>0 THEN
    ROLLBACK; SELECT 0 AS success,1 AS reason;
   ELSEIF p_repair=1 AND (v_type<>'BROKE' OR v_broke<>1) THEN
    ROLLBACK; SELECT 0 AS success,3 AS reason;
   ELSEIF p_repair=0 AND (v_type<>'MAIN' OR v_home<>p_garage OR v_broke<>0) THEN
    ROLLBACK; SELECT 0 AS success,3 AS reason;
   ELSEIF p_repair=1 THEN
    SELECT COUNT(*) INTO v_other FROM faction_vehicles
     WHERE faction_id=p_faction AND broke=1 AND is_spawned=1 AND active=1 AND id<>p_asset;
    IF v_other>0 THEN
     ROLLBACK; SELECT 0 AS success,2 AS reason;
    ELSE
     UPDATE faction_vehicles SET is_spawned=1,responsible_id=p_actor
      WHERE id=p_asset AND faction_id=p_faction AND is_spawned=0;
     COMMIT; SELECT 1 AS success,0 AS reason;
    END IF;
   ELSE
    UPDATE faction_vehicles SET is_spawned=1,responsible_id=p_actor
     WHERE id=p_asset AND faction_id=p_faction AND is_spawned=0;
    COMMIT; SELECT 1 AS success,0 AS reason;
   END IF;
  END IF;
 END IF;
END$$

DELIMITER ;
COMMIT;
