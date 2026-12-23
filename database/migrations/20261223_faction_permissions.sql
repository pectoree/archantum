-- Faction per-rank locker, services and vehicle permissions.
-- Apply after 20261223_faction_invoice_bank.sql.
START TRANSACTION;

INSERT IGNORE INTO faction_permissions(faction_id,rank_level,permission_key,allowed)
SELECT r.faction_id,r.rank_level,p.permission_key,1
FROM faction_ranks r
CROSS JOIN (
 SELECT 'service.staff' AS permission_key
 UNION ALL SELECT 'locker.access'
 UNION ALL SELECT 'locker.duty'
 UNION ALL SELECT 'locker.uniform'
 UNION ALL SELECT 'locker.weapon'
 UNION ALL SELECT 'locker.armor'
 UNION ALL SELECT 'locker.medical'
 UNION ALL SELECT 'locker.items'
 UNION ALL SELECT 'vehicle.access'
 UNION ALL SELECT 'vehicle.repair'
) p;

DELIMITER $$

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

DROP PROCEDURE IF EXISTS Faction_RepairVehicle$$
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

DELIMITER ;
COMMIT;
