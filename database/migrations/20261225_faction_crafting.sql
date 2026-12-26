-- Generic recipe execution for faction Gun/Drug/Food Tables.
-- Requires 20261225_faction_rework.sql and 20261225_faction_runtime.sql.

DELIMITER $$

DROP PROCEDURE IF EXISTS Faction_CraftConfigured$$
CREATE PROCEDURE Faction_CraftConfigured(
    IN p_faction INT UNSIGNED,
    IN p_recipe_id BIGINT UNSIGNED,
    IN p_actor INT UNSIGNED
)
BEGIN
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_missing INT DEFAULT 0;
    DECLARE v_type VARCHAR(16) DEFAULT '';
    DECLARE v_kind VARCHAR(12) DEFAULT '';
    DECLARE v_storage_type VARCHAR(32) DEFAULT '';
    DECLARE v_output VARCHAR(48) DEFAULT '';
    DECLARE v_quantity INT UNSIGNED DEFAULT 1;
    DECLARE v_model INT DEFAULT 0;
    DECLARE v_weight DECIMAL(12,3) DEFAULT 0;
    DECLARE v_ammo INT UNSIGNED DEFAULT 0;
    DECLARE v_cooldown INT UNSIGNED DEFAULT 0;
    DECLARE v_recipe_key VARCHAR(48) DEFAULT '';
    DECLARE v_until INT UNSIGNED DEFAULT 0;
    DECLARE v_faction_type VARCHAR(12) DEFAULT '';
    DECLARE v_valid TINYINT DEFAULT 0;

    START TRANSACTION;

    SELECT COUNT(*), COALESCE(MAX(r.table_type),''), COALESCE(MAX(r.output_kind),''),
           COALESCE(MAX(r.storage_type),''), COALESCE(MAX(r.output_key),''),
           COALESCE(MAX(r.output_quantity),1), COALESCE(MAX(r.output_model),0),
           COALESCE(MAX(r.output_weight),0), COALESCE(MAX(r.ammo_quantity),0),
           COALESCE(MAX(r.cooldown_seconds),0), CONCAT('CFG',p_recipe_id)
      INTO v_count, v_type, v_kind, v_storage_type, v_output,
           v_quantity, v_model, v_weight, v_ammo, v_cooldown, v_recipe_key
      FROM faction_craft_recipes r
     WHERE r.id=p_recipe_id AND r.faction_id=p_faction AND r.enabled=1
     FOR UPDATE;

    SELECT COALESCE(MAX(type),'') INTO v_faction_type
      FROM factions WHERE id=p_faction AND is_active=1 FOR UPDATE;

    SET v_valid = CASE
        WHEN v_type='GUN' AND v_faction_type='PD' THEN 1
        WHEN v_type='DRUG' AND v_faction_type='MD' THEN 1
        WHEN v_type='FOOD' AND v_faction_type IN ('RESTO','SACF') THEN 1
        ELSE 0
    END;

    INSERT IGNORE INTO faction_crafting(faction_id,recipe_key,cooldown_until,stock,updated_at)
    VALUES(p_faction,v_recipe_key,0,0,NOW());
    SELECT cooldown_until INTO v_until
      FROM faction_crafting
     WHERE faction_id=p_faction AND recipe_key=v_recipe_key
     FOR UPDATE;

    SELECT COUNT(*) INTO v_missing
      FROM faction_craft_ingredients i
      LEFT JOIN faction_storage s
        ON s.faction_id=p_faction
       AND s.item_type=i.item_type
       AND s.item_key=i.item_key
     WHERE i.recipe_id=p_recipe_id
       AND (s.id IS NULL OR s.quantity<i.quantity);

    IF v_count=0 OR v_valid=0 OR v_output='' OR v_quantity<1 THEN
        ROLLBACK;
        SELECT 0 AS success, 3 AS reason;
    ELSEIF v_until>UNIX_TIMESTAMP() THEN
        ROLLBACK;
        SELECT 0 AS success, 1 AS reason;
    ELSEIF v_missing>0 THEN
        ROLLBACK;
        SELECT 0 AS success, 2 AS reason;
    ELSE
        UPDATE faction_storage s
        JOIN faction_craft_ingredients i
          ON i.item_type=s.item_type
         AND i.item_key=s.item_key
         SET s.quantity=s.quantity-i.quantity, s.updated_at=NOW()
        WHERE i.recipe_id=p_recipe_id
          AND s.faction_id=p_faction
          AND s.quantity>=i.quantity;

        IF v_kind='ITEM' THEN
            INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at)
            VALUES(p_faction,v_storage_type,v_output,v_quantity,v_weight,NOW())
            ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity),
                unit_weight=VALUES(unit_weight),updated_at=NOW();

            INSERT INTO faction_storage_catalog
                (faction_id,item_type,item_key,item_model,display_name,enabled,source_table)
            VALUES
                (p_faction,v_storage_type,v_output,v_model,v_output,1,'AUTO')
            ON DUPLICATE KEY UPDATE
                item_model=VALUES(item_model),
                display_name=VALUES(display_name),
                enabled=1,
                source_table='AUTO';

        ELSEIF v_kind='WEAPON' THEN
            INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at)
            VALUES(p_faction,'WEAPON',v_output,v_quantity,v_weight,NOW())
            ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity),
                unit_weight=VALUES(unit_weight),updated_at=NOW();

            INSERT INTO faction_weapon_settings(faction_id,weapon_id,ammo_per_take,enabled)
            VALUES(p_faction,CAST(v_output AS UNSIGNED),v_ammo,1)
            ON DUPLICATE KEY UPDATE ammo_per_take=VALUES(ammo_per_take),enabled=1;

        ELSEIF v_kind='ARMOR' THEN
            INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at)
            VALUES(p_faction,'ARMOR','ARMOR',v_quantity,0,NOW())
            ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity),updated_at=NOW();

        ELSE
            ROLLBACK;
            SELECT 0 AS success, 3 AS reason;
        END IF;

        UPDATE faction_crafting
           SET cooldown_until=UNIX_TIMESTAMP()+v_cooldown,updated_at=NOW()
         WHERE faction_id=p_faction AND recipe_key=v_recipe_key;

        INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at)
        VALUES(p_faction,p_actor,'TABLE_CRAFT',CONCAT(v_type,':',v_kind,':',v_output,' x',v_quantity),NOW());

        COMMIT;
        SELECT 1 AS success, 0 AS reason, v_kind AS output_kind,
               v_storage_type AS storage_type, v_output AS output_key,
               v_quantity AS output_quantity, v_model AS output_model,
               v_ammo AS ammo_quantity;
    END IF;
END$$

DELIMITER ;

-- Verification: recipe/ingredient catalog sizes.
SELECT table_type, output_kind, COUNT(*) AS recipes
FROM faction_craft_recipes
GROUP BY table_type, output_kind
ORDER BY table_type, output_kind;

SELECT COUNT(*) AS recipe_ingredients FROM faction_craft_ingredients;
