-- Faction general-item storage is deposit-only.
-- A deposit is accepted only when the item is enabled in faction_storage_catalog,
-- inventory quantity is available, and the faction storage capacity/slot limit allows it.
DELIMITER $$

DROP PROCEDURE IF EXISTS Faction_DepositStorageItem$$
CREATE PROCEDURE Faction_DepositStorageItem(
    IN p_faction INT UNSIGNED,
    IN p_actor INT UNSIGNED,
    IN p_item_type VARCHAR(32),
    IN p_item_key VARCHAR(48),
    IN p_amount INT UNSIGNED,
    IN p_unit_weight DECIMAL(12,3)
)
BEGIN
    DECLARE v_faction_count INT DEFAULT 0;
    DECLARE v_catalog_count INT DEFAULT 0;
    DECLARE v_inventory_count INT DEFAULT 0;
    DECLARE v_inventory_id INT UNSIGNED DEFAULT 0;
    DECLARE v_inventory_qty INT UNSIGNED DEFAULT 0;
    DECLARE v_storage_capacity INT UNSIGNED DEFAULT 0;
    DECLARE v_storage_slots INT UNSIGNED DEFAULT 0;
    DECLARE v_storage_weight DECIMAL(16,3) DEFAULT 0;
    DECLARE v_storage_items INT DEFAULT 0;
    DECLARE v_existing INT DEFAULT 0;
    DECLARE v_new_qty INT UNSIGNED DEFAULT 0;

    START TRANSACTION;

    -- Serialise deposits for one faction so concurrent requests cannot exceed
    -- the configured capacity or slot count.
    SELECT COUNT(*) INTO v_faction_count
      FROM factions
     WHERE id=p_faction AND is_active=1
     FOR UPDATE;

    IF v_faction_count=0 OR p_amount=0 OR p_unit_weight<0
       OR p_item_type IN ('WEAPON','AMMO','ARMOR') THEN
        ROLLBACK;
        SELECT 0 AS success, 5 AS reason, 0 AS stored_quantity, 0 AS storage_weight;
    ELSE
        SELECT storage_max,storage_slots
          INTO v_storage_capacity,v_storage_slots
          FROM factions
         WHERE id=p_faction AND is_active=1
         LIMIT 1
         FOR UPDATE;

        SELECT COUNT(*) INTO v_catalog_count
          FROM faction_storage_catalog
         WHERE faction_id=p_faction
           AND item_type=p_item_type
           AND item_key=p_item_key
           AND enabled=1
         FOR UPDATE;

        SELECT COUNT(*) INTO v_inventory_count
          FROM inventory
         WHERE ID=p_actor AND invItem=p_item_key
         FOR UPDATE;

        IF v_catalog_count=0 THEN
            ROLLBACK;
            SELECT 0 AS success, 1 AS reason, 0 AS stored_quantity, 0 AS storage_weight;
        ELSEIF v_inventory_count=0 THEN
            ROLLBACK;
            SELECT 0 AS success, 2 AS reason, 0 AS stored_quantity, 0 AS storage_weight;
        ELSE
            SELECT invID,invQuantity
              INTO v_inventory_id,v_inventory_qty
              FROM inventory
             WHERE ID=p_actor AND invItem=p_item_key
             LIMIT 1
             FOR UPDATE;

            IF v_inventory_qty<p_amount THEN
                ROLLBACK;
                SELECT 0 AS success, 2 AS reason, 0 AS stored_quantity, 0 AS storage_weight;
            ELSE
                -- Repair old auto-created rows that had a default zero weight.
                UPDATE faction_storage
                   SET unit_weight=p_unit_weight,updated_at=NOW()
                 WHERE faction_id=p_faction
                   AND item_type=p_item_type
                   AND item_key=p_item_key;

                SELECT COALESCE(SUM(quantity*unit_weight),0),COUNT(*)
                  INTO v_storage_weight,v_storage_items
                  FROM faction_storage
                 WHERE faction_id=p_faction AND quantity>0;

                SELECT COUNT(*) INTO v_existing
                  FROM faction_storage
                 WHERE faction_id=p_faction
                   AND item_type=p_item_type
                   AND item_key=p_item_key
                   AND quantity>0;

                IF v_storage_weight+(p_amount*p_unit_weight)>v_storage_capacity THEN
                    ROLLBACK;
                    SELECT 0 AS success, 3 AS reason, 0 AS stored_quantity, v_storage_weight AS storage_weight;
                ELSEIF v_existing=0 AND v_storage_items>=v_storage_slots THEN
                    ROLLBACK;
                    SELECT 0 AS success, 4 AS reason, 0 AS stored_quantity, v_storage_weight AS storage_weight;
                ELSE
                    IF v_inventory_qty=p_amount THEN
                        DELETE FROM inventory
                         WHERE ID=p_actor AND invID=v_inventory_id;
                    ELSE
                        UPDATE inventory
                           SET invQuantity=invQuantity-p_amount
                         WHERE ID=p_actor AND invID=v_inventory_id
                           AND invQuantity>=p_amount;
                    END IF;

                    INSERT INTO faction_storage
                        (faction_id,item_type,item_key,quantity,unit_weight,updated_at)
                    VALUES
                        (p_faction,p_item_type,p_item_key,p_amount,p_unit_weight,NOW())
                    ON DUPLICATE KEY UPDATE
                        quantity=quantity+VALUES(quantity),
                        unit_weight=VALUES(unit_weight),
                        updated_at=NOW();

                    SELECT quantity INTO v_new_qty
                      FROM faction_storage
                     WHERE faction_id=p_faction
                       AND item_type=p_item_type
                       AND item_key=p_item_key
                     LIMIT 1;

                    INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
                    VALUES(p_faction,p_actor,'STORAGE_DEPOSIT',
                        CONCAT(p_item_type,':',p_item_key,' x',p_amount),NOW());

                    COMMIT;

                    SELECT 1 AS success,0 AS reason,
                           v_new_qty AS stored_quantity,
                           v_storage_weight+(p_amount*p_unit_weight) AS storage_weight;
                END IF;
            END IF;
        END IF;
    END IF;
END$$

DELIMITER ;

-- Verification
SHOW PROCEDURE STATUS WHERE Db=DATABASE() AND Name='Faction_DepositStorageItem';
