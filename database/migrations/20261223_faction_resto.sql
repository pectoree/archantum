-- Faction RESTO Food Table and shared Component deposit.
-- Apply after 20261223_faction_invoice_bank.sql.
START TRANSACTION;

CREATE TABLE IF NOT EXISTS faction_food_recipes(
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
 faction_id INT UNSIGNED NOT NULL,
 recipe_key VARCHAR(32) NOT NULL,
 food_name VARCHAR(48) NOT NULL,
 output_item VARCHAR(32) NOT NULL,
 output_model SMALLINT UNSIGNED NOT NULL,
 output_quantity SMALLINT UNSIGNED NOT NULL DEFAULT 1,
 fish_cost SMALLINT UNSIGNED NOT NULL DEFAULT 0,
 beef_cost SMALLINT UNSIGNED NOT NULL DEFAULT 0,
 water_cost SMALLINT UNSIGNED NOT NULL DEFAULT 0,
 milk_cost SMALLINT UNSIGNED NOT NULL DEFAULT 0,
 bread_cost SMALLINT UNSIGNED NOT NULL DEFAULT 0,
 price BIGINT UNSIGNED NOT NULL DEFAULT 0,
 output_weight SMALLINT UNSIGNED NOT NULL DEFAULT 400,
 cooldown_seconds SMALLINT UNSIGNED NOT NULL DEFAULT 5,
 active TINYINT UNSIGNED NOT NULL DEFAULT 1,
 PRIMARY KEY(id),
 UNIQUE KEY uq_faction_food_recipe(faction_id,recipe_key),
 CONSTRAINT fk_faction_food_recipe FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT IGNORE INTO faction_food_recipes
(faction_id,recipe_key,food_name,output_item,output_model,output_quantity,fish_cost,beef_cost,water_cost,milk_cost,bread_cost,price,output_weight,cooldown_seconds,active)
SELECT f.id,'BIG_BURGER','Big Burger','Big Burger',2703,1,0,1,1,0,1,500,400,5,1
FROM factions f WHERE f.type='RESTO' AND f.is_active=1;
INSERT IGNORE INTO faction_food_recipes
(faction_id,recipe_key,food_name,output_item,output_model,output_quantity,fish_cost,beef_cost,water_cost,milk_cost,bread_cost,price,output_weight,cooldown_seconds,active)
SELECT f.id,'STEAK','Steak','Steak',19882,1,0,1,1,1,0,650,450,5,1
FROM factions f WHERE f.type='RESTO' AND f.is_active=1;
INSERT IGNORE INTO faction_food_recipes
(faction_id,recipe_key,food_name,output_item,output_model,output_quantity,fish_cost,beef_cost,water_cost,milk_cost,bread_cost,price,output_weight,cooldown_seconds,active)
SELECT f.id,'PATTY_BURGER','Patty Burger','Patty Burger',2703,1,1,0,1,0,1,450,300,5,1
FROM factions f WHERE f.type='RESTO' AND f.is_active=1;
INSERT IGNORE INTO faction_food_recipes
(faction_id,recipe_key,food_name,output_item,output_model,output_quantity,fish_cost,beef_cost,water_cost,milk_cost,bread_cost,price,output_weight,cooldown_seconds,active)
SELECT f.id,'PIZZA_STACK','Pizza Stack','Pizza Stack',19580,1,1,0,0,1,1,550,500,5,1
FROM factions f WHERE f.type='RESTO' AND f.is_active=1;

INSERT IGNORE INTO faction_services(faction_id,service_code,service_name,price,enabled)
SELECT MIN(id),'restaurant_food','RESTO food sale price override',0,1
FROM factions WHERE type='GOV' AND is_active=1
HAVING MIN(id)>0;

DELIMITER $$

DROP PROCEDURE IF EXISTS Faction_RestoDeposit$$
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

DROP PROCEDURE IF EXISTS Faction_DepositComponent$$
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

DROP PROCEDURE IF EXISTS Faction_RestoCraft$$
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



DROP PROCEDURE IF EXISTS Faction_RestoPurchase$$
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

DROP PROCEDURE IF EXISTS Faction_RestoRefundPurchase$$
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

DELIMITER ;
COMMIT;
