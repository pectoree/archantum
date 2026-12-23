-- GOV public property buyback extension: house, business and workshop.
-- Apply after 20261223_faction_property.sql.
ALTER TABLE workshop ENGINE=InnoDB;

DELIMITER $$

DROP PROCEDURE IF EXISTS Faction_GovBuybackProperty$$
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
