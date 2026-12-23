-- Canonical faction stored procedures.
-- Replaces the truncated routine definitions from the database export.
-- Apply while the game server is stopped to avoid calls during DROP/CREATE.
-- Source order: invoice_bank, permissions, resto, property, workshop.
DELIMITER $$

DROP PROCEDURE IF EXISTS `Faction_CreateInvoice`$$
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

DROP PROCEDURE IF EXISTS `Faction_AcceptInvoice`$$
CREATE PROCEDURE Faction_AcceptInvoice(IN p_receiver INT UNSIGNED,IN p_invoice BIGINT UNSIGNED)
BEGIN
 UPDATE faction_invoices SET status=1,accepted_at=NOW() WHERE id=p_invoice AND receiver_id=p_receiver AND status=0;
 SELECT ROW_COUNT() AS accepted;
END$$

DROP PROCEDURE IF EXISTS `Faction_PayInvoice`$$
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

DROP PROCEDURE IF EXISTS `Faction_RepairVehicle`$$
CREATE PROCEDURE Faction_RepairVehicle(IN p_faction INT UNSIGNED,IN p_asset BIGINT UNSIGNED,IN p_actor INT UNSIGNED)
BEGIN
 DECLARE v_cost INT UNSIGNED DEFAULT 0;
 DECLARE v_broke TINYINT UNSIGNED DEFAULT 0;
 DECLARE v_spawned TINYINT UNSIGNED DEFAULT 0;
 DECLARE v_stock BIGINT UNSIGNED DEFAULT 0;
 DECLARE v_access INT UNSIGNED DEFAULT 0;
 START TRANSACTION;
 SELECT COUNT(*) INTO v_access
  FROM players pl JOIN faction_permissions a
   ON a.faction_id=pl.faction AND a.rank_level=pl.factionrank
  WHERE pl.reg_id=p_actor AND pl.faction=p_faction AND pl.duty=1
   AND a.permission_key='vehicle.repair' AND a.allowed=1;
 IF v_access=0 THEN
  ROLLBACK; SELECT 0 AS success,3 AS reason;
 ELSE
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
 END IF;
END$$

DROP PROCEDURE IF EXISTS `Faction_CreditGovTreasury`$$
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

DROP PROCEDURE IF EXISTS `Faction_CraftGun`$$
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

DROP PROCEDURE IF EXISTS `Faction_TakeWeapon`$$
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

DROP PROCEDURE IF EXISTS `Faction_TakeArmor`$$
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

DROP PROCEDURE IF EXISTS `Faction_ReturnArmor`$$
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

DROP PROCEDURE IF EXISTS `Faction_CraftDrug`$$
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

DROP PROCEDURE IF EXISTS `Faction_TakeMedicine`$$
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

DROP PROCEDURE IF EXISTS `Faction_ReturnMedicine`$$
CREATE PROCEDURE Faction_ReturnMedicine(IN p_faction INT UNSIGNED,IN p_item VARCHAR(48),IN p_amount INT UNSIGNED)
BEGIN
 INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at)
  VALUES(p_faction,'MEDICINE',p_item,p_amount,5,NOW())
  ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity),updated_at=NOW();
 SELECT 1 AS success;
END$$

DROP PROCEDURE IF EXISTS `Faction_ImportMarijuana`$$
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

DROP PROCEDURE IF EXISTS `Faction_BankTransfer`$$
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

DROP PROCEDURE IF EXISTS `Faction_PayPublicService`$$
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

DROP PROCEDURE IF EXISTS `Faction_RefundPublicService`$$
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

DROP PROCEDURE IF EXISTS `Faction_ClaimVehicle`$$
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
 DECLARE v_access INT UNSIGNED DEFAULT 0;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found=0;
 START TRANSACTION;
 SELECT id INTO v_lock FROM factions WHERE id=p_faction AND is_active=1 FOR UPDATE;
 IF v_found=0 THEN
  ROLLBACK; SELECT 0 AS success,3 AS reason;
 ELSE
  SELECT COUNT(*) INTO v_access
   FROM players pl JOIN faction_permissions a
    ON a.faction_id=pl.faction AND a.rank_level=pl.factionrank
   WHERE pl.reg_id=p_actor AND pl.faction=p_faction
    AND a.permission_key='vehicle.access' AND a.allowed=1;
  IF v_access=0 THEN
   ROLLBACK; SELECT 0 AS success,4 AS reason;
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
 END IF;
END$$

DROP PROCEDURE IF EXISTS `Faction_RestoDeposit`$$
CREATE PROCEDURE Faction_RestoDeposit(
 IN p_faction INT UNSIGNED,IN p_player INT UNSIGNED,IN p_item VARCHAR(48),IN p_amount INT UNSIGNED
)
BEGIN
 DECLARE v_found TINYINT DEFAULT 1;
 DECLARE v_faction INT UNSIGNED DEFAULT 0;
 DECLARE v_duty TINYINT UNSIGNED DEFAULT 0;
 DECLARE v_slot INT UNSIGNED DEFAULT 0;
 DECLARE v_quantity INT UNSIGNED DEFAULT 0;
 DECLARE v_key VARCHAR(32) DEFAULT '';
 DECLARE v_weight INT UNSIGNED DEFAULT 0;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found=0;
 START TRANSACTION;
 SELECT pl.faction,pl.duty INTO v_faction,v_duty
 FROM players pl JOIN factions f ON f.id=pl.faction
 WHERE pl.reg_id=p_player AND pl.faction=p_faction AND f.type='RESTO' AND f.is_active=1
 FOR UPDATE;
 IF v_found=0 OR v_duty=0 OR p_amount<1 THEN
  ROLLBACK; SELECT 0 AS success,0 AS remaining;
 ELSE
  IF p_item='Ikan' THEN SET v_key='FISH'; SET v_weight=1000;
  ELSEIF p_item='Kemasan Daging Sapi' THEN SET v_key='BEEF'; SET v_weight=600;
  ELSEIF p_item='Water' THEN SET v_key='WATER'; SET v_weight=600;
  ELSEIF p_item='Milk' THEN SET v_key='MILK'; SET v_weight=1000;
  ELSEIF p_item='Roti' THEN SET v_key='BREAD'; SET v_weight=250;
  ELSE SET v_key=''; END IF;
  IF v_key='' THEN
   ROLLBACK; SELECT 0 AS success,0 AS remaining;
  ELSE
   SET v_found=1;
   SELECT invID,invQuantity INTO v_slot,v_quantity
   FROM inventory WHERE ID=p_player AND invItem=p_item LIMIT 1 FOR UPDATE;
   IF v_found=0 OR v_quantity<p_amount THEN
    ROLLBACK; SELECT 0 AS success,0 AS remaining;
   ELSE
    IF v_quantity=p_amount THEN
     DELETE FROM inventory WHERE ID=p_player AND invID=v_slot;
     SET v_quantity=0;
    ELSE
     UPDATE inventory SET invQuantity=invQuantity-p_amount WHERE ID=p_player AND invID=v_slot;
     SET v_quantity=v_quantity-p_amount;
    END IF;
    INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at)
     VALUES(p_faction,'FOOD_MATERIAL',v_key,p_amount,v_weight,NOW())
     ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity),unit_weight=VALUES(unit_weight),updated_at=NOW();
    INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
     VALUES(p_faction,p_player,'RESTO_DEPOSIT',CONCAT(p_item,' x',p_amount),NOW());
    COMMIT; SELECT 1 AS success,v_quantity AS remaining;
   END IF;
  END IF;
 END IF;
END$$

DROP PROCEDURE IF EXISTS `Faction_DepositComponent`$$
CREATE PROCEDURE Faction_DepositComponent(
 IN p_faction INT UNSIGNED,IN p_player INT UNSIGNED,IN p_amount INT UNSIGNED
)
BEGIN
 DECLARE v_found TINYINT DEFAULT 1;
 DECLARE v_duty TINYINT UNSIGNED DEFAULT 0;
 DECLARE v_slot INT UNSIGNED DEFAULT 0;
 DECLARE v_quantity INT UNSIGNED DEFAULT 0;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found=0;
 START TRANSACTION;
 SELECT pl.duty INTO v_duty FROM players pl JOIN factions f ON f.id=pl.faction
 WHERE pl.reg_id=p_player AND pl.faction=p_faction AND f.is_active=1 FOR UPDATE;
 IF v_found=0 OR v_duty=0 OR p_amount<1 THEN
  ROLLBACK; SELECT 0 AS success,0 AS remaining;
 ELSE
  SET v_found=1;
  SELECT invID,invQuantity INTO v_slot,v_quantity
  FROM inventory WHERE ID=p_player AND invItem='Component' LIMIT 1 FOR UPDATE;
  IF v_found=0 OR v_quantity<p_amount THEN
   ROLLBACK; SELECT 0 AS success,0 AS remaining;
  ELSE
   IF v_quantity=p_amount THEN
    DELETE FROM inventory WHERE ID=p_player AND invID=v_slot;
    SET v_quantity=0;
   ELSE
    UPDATE inventory SET invQuantity=invQuantity-p_amount WHERE ID=p_player AND invID=v_slot;
    SET v_quantity=v_quantity-p_amount;
   END IF;
   INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at)
    VALUES(p_faction,'COMPONENT','COMPONENT',p_amount,100,NOW())
    ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity),unit_weight=100,updated_at=NOW();
   INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
    VALUES(p_faction,p_player,'COMPONENT_DEPOSIT',CONCAT('Component x',p_amount),NOW());
   COMMIT; SELECT 1 AS success,v_quantity AS remaining;
  END IF;
 END IF;
END$$

DROP PROCEDURE IF EXISTS `Faction_RestoCraft`$$
CREATE PROCEDURE Faction_RestoCraft(IN p_faction INT UNSIGNED,IN p_actor INT UNSIGNED,IN p_recipe VARCHAR(32))
BEGIN
 DECLARE v_missing TINYINT DEFAULT 0;
 DECLARE v_type VARCHAR(8) DEFAULT '';
 DECLARE v_fish INT UNSIGNED DEFAULT 0;
 DECLARE v_beef INT UNSIGNED DEFAULT 0;
 DECLARE v_water INT UNSIGNED DEFAULT 0;
 DECLARE v_milk INT UNSIGNED DEFAULT 0;
 DECLARE v_bread INT UNSIGNED DEFAULT 0;
 DECLARE v_fish_stock INT UNSIGNED DEFAULT 0;
 DECLARE v_beef_stock INT UNSIGNED DEFAULT 0;
 DECLARE v_water_stock INT UNSIGNED DEFAULT 0;
 DECLARE v_milk_stock INT UNSIGNED DEFAULT 0;
 DECLARE v_bread_stock INT UNSIGNED DEFAULT 0;
 DECLARE v_output VARCHAR(32) DEFAULT '';
 DECLARE v_quantity INT UNSIGNED DEFAULT 1;
 DECLARE v_weight INT UNSIGNED DEFAULT 400;
 DECLARE v_cooldown INT UNSIGNED DEFAULT 5;
 DECLARE v_until INT UNSIGNED DEFAULT 0;
 DECLARE v_stock INT UNSIGNED DEFAULT 0;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing=1;
 START TRANSACTION;
 SELECT f.type INTO v_type
 FROM factions f JOIN players p ON p.faction=f.id
 WHERE f.id=p_faction AND f.is_active=1 AND p.reg_id=p_actor AND p.duty=1
 FOR UPDATE;
 IF v_missing=1 OR v_type<>'RESTO' THEN
  ROLLBACK; SELECT 0 AS success,3 AS reason,0 AS stock;
 ELSE
  SET v_missing=0;
  SELECT fish_cost,beef_cost,water_cost,milk_cost,bread_cost,output_item,output_quantity,output_weight,cooldown_seconds
   INTO v_fish,v_beef,v_water,v_milk,v_bread,v_output,v_quantity,v_weight,v_cooldown
   FROM faction_food_recipes WHERE faction_id=p_faction AND recipe_key=p_recipe AND active=1 FOR UPDATE;
  IF v_missing=1 THEN
   ROLLBACK; SELECT 0 AS success,3 AS reason,0 AS stock;
  ELSE
   SET v_fish_stock=COALESCE((SELECT quantity FROM faction_storage WHERE faction_id=p_faction AND item_type='FOOD_MATERIAL' AND item_key='FISH'),0);
   SET v_beef_stock=COALESCE((SELECT quantity FROM faction_storage WHERE faction_id=p_faction AND item_type='FOOD_MATERIAL' AND item_key='BEEF'),0);
   SET v_water_stock=COALESCE((SELECT quantity FROM faction_storage WHERE faction_id=p_faction AND item_type='FOOD_MATERIAL' AND item_key='WATER'),0);
   SET v_milk_stock=COALESCE((SELECT quantity FROM faction_storage WHERE faction_id=p_faction AND item_type='FOOD_MATERIAL' AND item_key='MILK'),0);
   SET v_bread_stock=COALESCE((SELECT quantity FROM faction_storage WHERE faction_id=p_faction AND item_type='FOOD_MATERIAL' AND item_key='BREAD'),0);
   SET v_until=COALESCE((SELECT cooldown_until FROM faction_crafting WHERE faction_id=p_faction AND recipe_key=CONCAT('RESTO_',p_recipe)),0);
   IF v_until>UNIX_TIMESTAMP() THEN
    ROLLBACK; SELECT 0 AS success,2 AS reason,0 AS stock;
   ELSEIF v_fish_stock<v_fish OR v_beef_stock<v_beef OR v_water_stock<v_water OR v_milk_stock<v_milk OR v_bread_stock<v_bread THEN
    ROLLBACK; SELECT 0 AS success,1 AS reason,0 AS stock;
   ELSE
    UPDATE faction_storage SET quantity=quantity-v_fish,updated_at=NOW()
     WHERE faction_id=p_faction AND item_type='FOOD_MATERIAL' AND item_key='FISH' AND v_fish>0;
    UPDATE faction_storage SET quantity=quantity-v_beef,updated_at=NOW()
     WHERE faction_id=p_faction AND item_type='FOOD_MATERIAL' AND item_key='BEEF' AND v_beef>0;
    UPDATE faction_storage SET quantity=quantity-v_water,updated_at=NOW()
     WHERE faction_id=p_faction AND item_type='FOOD_MATERIAL' AND item_key='WATER' AND v_water>0;
    UPDATE faction_storage SET quantity=quantity-v_milk,updated_at=NOW()
     WHERE faction_id=p_faction AND item_type='FOOD_MATERIAL' AND item_key='MILK' AND v_milk>0;
    UPDATE faction_storage SET quantity=quantity-v_bread,updated_at=NOW()
     WHERE faction_id=p_faction AND item_type='FOOD_MATERIAL' AND item_key='BREAD' AND v_bread>0;
    INSERT INTO faction_crafting(faction_id,recipe_key,cooldown_until,stock,updated_at)
     VALUES(p_faction,CONCAT('RESTO_',p_recipe),0,0,NOW())
     ON DUPLICATE KEY UPDATE updated_at=NOW();
    UPDATE faction_crafting SET cooldown_until=UNIX_TIMESTAMP()+GREATEST(v_cooldown,1),updated_at=NOW()
     WHERE faction_id=p_faction AND recipe_key=CONCAT('RESTO_',p_recipe);
    INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at)
     VALUES(p_faction,'FOOD_READY',p_recipe,v_quantity,v_weight,NOW())
     ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity),unit_weight=VALUES(unit_weight),updated_at=NOW();
    SELECT COALESCE(MAX(quantity),0) INTO v_stock FROM faction_storage
     WHERE faction_id=p_faction AND item_type='FOOD_READY' AND item_key=p_recipe;
    INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
     VALUES(p_faction,p_actor,'RESTO_CRAFT',CONCAT(p_recipe,' x',v_quantity),NOW());
    COMMIT; SELECT 1 AS success,0 AS reason,v_stock AS stock;
   END IF;
  END IF;
 END IF;
END$$

DROP PROCEDURE IF EXISTS `Faction_RestoPurchase`$$
CREATE PROCEDURE Faction_RestoPurchase(
 IN p_faction INT UNSIGNED,IN p_player INT UNSIGNED,IN p_recipe VARCHAR(32),
 IN p_actor INT UNSIGNED,IN p_staff TINYINT UNSIGNED
)
BEGIN
 DECLARE v_missing TINYINT DEFAULT 0;
 DECLARE v_stock INT UNSIGNED DEFAULT 0;
 DECLARE v_price BIGINT UNSIGNED DEFAULT 0;
 DECLARE v_money BIGINT UNSIGNED DEFAULT 0;
 DECLARE v_gov INT UNSIGNED DEFAULT 0;
 DECLARE v_duty INT UNSIGNED DEFAULT 0;
 DECLARE v_staff_ok INT UNSIGNED DEFAULT 0;
 DECLARE v_item VARCHAR(32) DEFAULT '';
 DECLARE v_model SMALLINT UNSIGNED DEFAULT 0;
 DECLARE v_quantity SMALLINT UNSIGNED DEFAULT 1;
 DECLARE v_weight SMALLINT UNSIGNED DEFAULT 400;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing=1;
 START TRANSACTION;
 SELECT money INTO v_money FROM players WHERE reg_id=p_player FOR UPDATE;
 IF v_missing=1 THEN
  ROLLBACK; SELECT 0 AS success,4 AS reason,'' AS output_item,0 AS output_model,0 AS output_quantity,0 AS price,0 AS money;
 ELSE
  SELECT COALESCE(MIN(id),0) INTO v_gov FROM factions WHERE type='GOV' AND is_active=1;
  SELECT COUNT(*) INTO v_duty FROM players pl JOIN factions f ON f.id=pl.faction
   WHERE f.id=p_faction AND f.type='RESTO' AND f.is_active=1 AND pl.duty=1;
  SELECT COUNT(*) INTO v_staff_ok FROM players pl JOIN factions f ON f.id=pl.faction
   WHERE pl.reg_id=p_actor AND pl.faction=p_faction AND pl.duty=1 AND f.type='RESTO' AND f.is_active=1;
  SET v_missing=0;
  SELECT r.output_item,r.output_model,r.output_quantity,r.output_weight,
   CASE WHEN COALESCE(g.price,0)>0 THEN g.price ELSE r.price END
   INTO v_item,v_model,v_quantity,v_weight,v_price
   FROM faction_food_recipes r
   LEFT JOIN faction_services g ON g.faction_id=v_gov AND g.service_code='restaurant_food' AND g.enabled=1
   WHERE r.faction_id=p_faction AND r.recipe_key=p_recipe AND r.active=1 FOR UPDATE;
  IF v_missing=1 OR v_gov<1 THEN
   ROLLBACK; SELECT 0 AS success,4 AS reason,'' AS output_item,0 AS output_model,0 AS output_quantity,0 AS price,v_money AS money;
  ELSE
   SET v_missing=0;
   SELECT quantity INTO v_stock FROM faction_storage
    WHERE faction_id=p_faction AND item_type='FOOD_READY' AND item_key=p_recipe FOR UPDATE;
   IF v_missing=1 THEN SET v_stock=0; END IF;
   IF (p_staff=1 AND v_staff_ok=0) OR (p_staff=0 AND v_duty>0) THEN
    ROLLBACK; SELECT 0 AS success,3 AS reason,'' AS output_item,0 AS output_model,0 AS output_quantity,0 AS price,v_money AS money;
   ELSEIF v_stock<v_quantity OR v_price<1 THEN
    ROLLBACK; SELECT 0 AS success,1 AS reason,'' AS output_item,0 AS output_model,0 AS output_quantity,v_price AS price,v_money AS money;
   ELSEIF v_money<v_price THEN
    ROLLBACK; SELECT 0 AS success,2 AS reason,'' AS output_item,0 AS output_model,0 AS output_quantity,v_price AS price,v_money AS money;
   ELSE
    UPDATE players SET money=money-v_price WHERE reg_id=p_player AND money>=v_price;
    IF ROW_COUNT()=0 THEN
     ROLLBACK; SELECT 0 AS success,2 AS reason,'' AS output_item,0 AS output_model,0 AS output_quantity,v_price AS price,v_money AS money;
    ELSE
     UPDATE faction_storage SET quantity=quantity-v_quantity,updated_at=NOW()
      WHERE faction_id=p_faction AND item_type='FOOD_READY' AND item_key=p_recipe AND quantity>=v_quantity;
     IF ROW_COUNT()=0 THEN
      ROLLBACK; SELECT 0 AS success,1 AS reason,'' AS output_item,0 AS output_model,0 AS output_quantity,v_price AS price,v_money AS money;
     ELSE
      UPDATE factions SET bank_balance=bank_balance+v_price WHERE id=v_gov;
      INSERT INTO faction_finance(faction_id,actor_id,direction,amount,source,reference_id,created_at)
       VALUES(v_gov,p_actor,'IN',v_price,'RESTO_FOOD',p_faction,NOW());
      INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
       VALUES(p_faction,p_actor,'RESTO_SALE',CONCAT(p_recipe,' x',v_quantity),NOW());
      SELECT money INTO v_money FROM players WHERE reg_id=p_player;
      COMMIT;
      SELECT 1 AS success,0 AS reason,v_item AS output_item,v_model AS output_model,v_quantity AS output_quantity,v_price AS price,v_money AS money;
     END IF;
    END IF;
   END IF;
  END IF;
 END IF;
END$$

DROP PROCEDURE IF EXISTS `Faction_RestoRefundPurchase`$$
CREATE PROCEDURE Faction_RestoRefundPurchase(
 IN p_player INT UNSIGNED,IN p_faction INT UNSIGNED,IN p_recipe VARCHAR(32),
 IN p_amount BIGINT UNSIGNED,IN p_quantity INT UNSIGNED
)
BEGIN
 DECLARE v_gov INT UNSIGNED DEFAULT 0;
 DECLARE v_money BIGINT UNSIGNED DEFAULT 0;
 START TRANSACTION;
 SELECT COALESCE(MIN(id),0) INTO v_gov FROM factions WHERE type='GOV' AND is_active=1;
 IF v_gov<1 OR p_amount<1 OR p_quantity<1 THEN
  ROLLBACK; SELECT 0 AS success,0 AS money;
 ELSE
  INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at)
   SELECT p_faction,'FOOD_READY',p_recipe,p_quantity,COALESCE(MAX(output_weight),400),NOW()
   FROM faction_food_recipes WHERE faction_id=p_faction AND recipe_key=p_recipe
   ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity),updated_at=NOW();
  UPDATE factions SET bank_balance=GREATEST(0,bank_balance-p_amount) WHERE id=v_gov;
  UPDATE players SET money=money+p_amount WHERE reg_id=p_player;
  SELECT money INTO v_money FROM players WHERE reg_id=p_player;
  INSERT INTO faction_finance(faction_id,actor_id,direction,amount,source,reference_id,created_at)
   VALUES(v_gov,p_player,'OUT',p_amount,'RESTO_FOOD_REFUND',p_faction,NOW());
  COMMIT; SELECT 1 AS success,v_money AS money;
 END IF;
END$$

DROP PROCEDURE IF EXISTS `Faction_GovBuybackProperty`$$
CREATE PROCEDURE Faction_GovBuybackProperty(
 IN p_player INT UNSIGNED,
 IN p_type TINYINT UNSIGNED,
 IN p_asset INT UNSIGNED,
 IN p_business_name VARCHAR(128)
)
BEGIN
 DECLARE v_missing TINYINT DEFAULT 0;
 DECLARE v_username VARCHAR(32) DEFAULT '';
 DECLARE v_player_money BIGINT DEFAULT 0;
 DECLARE v_gov INT UNSIGNED DEFAULT 0;
 DECLARE v_gov_balance BIGINT UNSIGNED DEFAULT 0;
 DECLARE v_owner VARCHAR(50) DEFAULT '';
 DECLARE v_owner2 VARCHAR(50) DEFAULT '';
 DECLARE v_price BIGINT UNSIGNED DEFAULT 0;
 DECLARE v_locked TINYINT UNSIGNED DEFAULT 0;
 DECLARE v_payout BIGINT UNSIGNED DEFAULT 0;
 DECLARE v_new_money BIGINT DEFAULT 0;
 DECLARE v_type TINYINT UNSIGNED DEFAULT 0;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing=1;

 START TRANSACTION;
 SELECT username,money INTO v_username,v_player_money
 FROM players WHERE reg_id=p_player FOR UPDATE;
 IF v_missing=1 THEN
  ROLLBACK; SELECT 0 AS success,4 AS reason,0 AS payout,0 AS money;
 ELSE
  SET v_missing=0;
  SELECT id,bank_balance INTO v_gov,v_gov_balance
  FROM factions WHERE type='GOV' AND is_active=1 ORDER BY id ASC LIMIT 1 FOR UPDATE;
  IF v_missing=1 OR v_gov<1 THEN
   ROLLBACK; SELECT 0 AS success,3 AS reason,0 AS payout,v_player_money AS money;
  ELSE
   IF p_type=1 THEN
    SET v_missing=0;
    SELECT owner,owner2,price,locked INTO v_owner,v_owner2,v_price,v_locked
    FROM houses WHERE ID=p_asset FOR UPDATE;
   ELSEIF p_type=2 THEN
    SET v_missing=0;
    SELECT owner,price,locked,type INTO v_owner,v_price,v_locked,v_type
    FROM bisnis WHERE ID=p_asset FOR UPDATE;
   ELSEIF p_type=3 THEN
    SET v_missing=0;
    SET v_locked=0;
    SELECT leader,price INTO v_owner,v_price
    FROM workshop WHERE ID=p_asset FOR UPDATE;
   ELSE
    SET v_missing=1;
   END IF;

   IF v_missing=1 OR v_owner<>v_username OR v_locked>=2 OR v_price<2 THEN
    ROLLBACK; SELECT 0 AS success,1 AS reason,0 AS payout,v_player_money AS money;
   ELSE
    SET v_payout=FLOOR(v_price/2);
    IF v_payout<1 OR v_gov_balance<v_payout THEN
     ROLLBACK; SELECT 0 AS success,2 AS reason,v_payout AS payout,v_player_money AS money;
    ELSEIF v_player_money>2147483647-v_payout THEN
     ROLLBACK; SELECT 0 AS success,5 AS reason,v_payout AS payout,v_player_money AS money;
    ELSE
     IF p_type=1 THEN
      UPDATE houses SET owner='-',owner2='-',locked=1,money=0,component=0,material=0,
       marijuana=0,ephedrine=0,cocaine=0,meth=0,
       houseWeapon1=0,houseAmmo1=0,houseWeapon2=0,houseAmmo2=0,
       houseWeapon3=0,houseAmmo3=0,houseWeapon4=0,houseAmmo4=0,
       houseWeapon5=0,houseAmmo5=0,houseWeapon6=0,houseAmmo6=0,
       houseWeapon7=0,houseAmmo7=0,houseWeapon8=0,houseAmmo8=0,
       houseWeapon9=0,houseAmmo9=0,houseWeapon10=0,houseAmmo10=0,visit=0
      WHERE ID=p_asset AND owner=v_username AND locked<2;
     ELSEIF p_type=2 THEN
      UPDATE bisnis SET owner='-',name=LEFT(p_business_name,40),song_url='-',locked=0,
       money=0,prod=100,visit=0,
       bprice0=CASE type WHEN 1 THEN 3 WHEN 2 THEN 2 WHEN 3 THEN 9 WHEN 4 THEN 10 WHEN 5 THEN 3000 WHEN 6 THEN 10 ELSE 0 END,
       bprice1=CASE type WHEN 1 THEN 4 WHEN 2 THEN 2 WHEN 3 THEN 5 WHEN 4 THEN 12 WHEN 5 THEN 5000 WHEN 6 THEN 22 ELSE 0 END,
       bprice2=CASE type WHEN 1 THEN 5 WHEN 2 THEN 15 WHEN 3 THEN 5 WHEN 4 THEN 13 WHEN 5 THEN 7000 WHEN 6 THEN 13 ELSE 0 END,
       bprice3=CASE type WHEN 1 THEN 3 WHEN 2 THEN 18 WHEN 3 THEN 7 WHEN 4 THEN 13 WHEN 5 THEN 10000 WHEN 6 THEN 19 ELSE 0 END,
       bprice4=CASE type WHEN 4 THEN 17 WHEN 5 THEN 3000 WHEN 6 THEN 24 ELSE 0 END,
       bprice5=CASE type WHEN 2 THEN 6 WHEN 4 THEN 10 WHEN 5 THEN 6000 WHEN 6 THEN 16 ELSE 0 END,
       bprice6=CASE type WHEN 2 THEN 4 WHEN 4 THEN 11 WHEN 5 THEN 9000 ELSE 0 END,
       bprice7=CASE type WHEN 2 THEN 8 WHEN 4 THEN 1 ELSE 0 END,
       bprice8=CASE type WHEN 2 THEN 9 ELSE 0 END,
       bprice9=CASE type WHEN 2 THEN 5 ELSE 0 END
      WHERE ID=p_asset AND owner=v_username AND locked<2;
     ELSE
      UPDATE workshop SET leader='-',name='No Name',status=1,money=0,component=0
      WHERE ID=p_asset AND leader=v_username;
     END IF;

     IF ROW_COUNT()<>1 THEN
      ROLLBACK; SELECT 0 AS success,1 AS reason,0 AS payout,v_player_money AS money;
     ELSE
      IF p_type=1 THEN
       DELETE FROM house_storage_items WHERE house_id=p_asset;
      END IF;
      UPDATE factions SET bank_balance=bank_balance-v_payout
       WHERE id=v_gov AND bank_balance>=v_payout;
      IF ROW_COUNT()<>1 THEN
       ROLLBACK; SELECT 0 AS success,2 AS reason,v_payout AS payout,v_player_money AS money;
      ELSE
       UPDATE players SET money=money+v_payout WHERE reg_id=p_player;
       SELECT money INTO v_new_money FROM players WHERE reg_id=p_player;
       INSERT INTO faction_finance(faction_id,actor_id,direction,amount,source,reference_id,created_at)
        VALUES(v_gov,p_player,'OUT',v_payout,
          IF(p_type=1,'HOUSE_BUYBACK',IF(p_type=2,'BUSINESS_BUYBACK','WORKSHOP_BUYBACK')),p_asset,NOW());
       INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
        VALUES(v_gov,p_player,'PROPERTY_BUYBACK',
          CONCAT(IF(p_type=1,'HOUSE',IF(p_type=2,'BUSINESS','WORKSHOP')),' #',p_asset,' payout ',v_payout),NOW());
       COMMIT;
       SELECT 1 AS success,0 AS reason,v_payout AS payout,v_new_money AS money;
      END IF;
     END IF;
    END IF;
   END IF;
  END IF;
 END IF;
END$$

DELIMITER ;
