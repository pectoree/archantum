-- Runtime routines for the faction rework.
-- Apply after 20261225_faction_rework.sql.
-- The original routines remain available in version control for rollback.

DELIMITER $$

DROP TRIGGER IF EXISTS faction_storage_catalog_ai$$
CREATE TRIGGER faction_storage_catalog_ai
AFTER INSERT ON faction_storage
FOR EACH ROW
BEGIN
    IF NEW.item_type NOT IN ('WEAPON', 'AMMO', 'ARMOR') THEN
        INSERT INTO faction_storage_catalog
            (faction_id, item_type, item_key, item_model, display_name, enabled, source_table)
        VALUES
            (NEW.faction_id, NEW.item_type, NEW.item_key, 0, NEW.item_key, 1, 'AUTO')
        ON DUPLICATE KEY UPDATE
            enabled = IF(source_table = 'MANUAL', enabled, 1),
            source_table = IF(source_table = 'MANUAL', source_table, 'AUTO');
    END IF;
END$$

DROP TRIGGER IF EXISTS faction_storage_catalog_au$$
CREATE TRIGGER faction_storage_catalog_au
AFTER UPDATE ON faction_storage
FOR EACH ROW
BEGIN
    IF NEW.item_type NOT IN ('WEAPON', 'AMMO', 'ARMOR') THEN
        INSERT INTO faction_storage_catalog
            (faction_id, item_type, item_key, item_model, display_name, enabled, source_table)
        VALUES
            (NEW.faction_id, NEW.item_type, NEW.item_key, 0, NEW.item_key, 1, 'AUTO')
        ON DUPLICATE KEY UPDATE
            enabled = IF(source_table = 'MANUAL', enabled, 1),
            source_table = IF(source_table = 'MANUAL', source_table, 'AUTO');
    END IF;
END$$

DROP PROCEDURE IF EXISTS Faction_TakeStorageItem$$
CREATE PROCEDURE Faction_TakeStorageItem(
    IN p_faction INT UNSIGNED,
    IN p_type VARCHAR(32),
    IN p_item VARCHAR(48),
    IN p_amount INT UNSIGNED,
    IN p_actor INT UNSIGNED
)
BEGIN
    START TRANSACTION;
    UPDATE faction_storage
       SET quantity = quantity - p_amount, updated_at = NOW()
     WHERE faction_id = p_faction
       AND item_type = p_type
       AND item_key = p_item
       AND quantity >= p_amount
       AND p_amount > 0
       AND p_type NOT IN ('WEAPON', 'AMMO', 'ARMOR');

    IF ROW_COUNT() = 0 THEN
        ROLLBACK;
        SELECT 0 AS success;
    ELSE
        INSERT INTO faction_logs (faction_id, actor_id, action, detail, created_at)
        VALUES (p_faction, p_actor, 'STORAGE_TAKE', CONCAT(p_type, ':', p_item, ' x', p_amount), NOW());
        COMMIT;
        SELECT 1 AS success;
    END IF;
END$$

DROP PROCEDURE IF EXISTS Faction_ReturnStorageItem$$
CREATE PROCEDURE Faction_ReturnStorageItem(
    IN p_faction INT UNSIGNED,
    IN p_type VARCHAR(32),
    IN p_item VARCHAR(48),
    IN p_amount INT UNSIGNED
)
BEGIN
    IF p_amount > 0 AND p_type NOT IN ('WEAPON', 'AMMO', 'ARMOR') THEN
        INSERT INTO faction_storage (faction_id, item_type, item_key, quantity, unit_weight, updated_at)
        VALUES (p_faction, p_type, p_item, p_amount, 0, NOW())
        ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity), updated_at = NOW();
    END IF;
    SELECT 1 AS success;
END$$

DROP PROCEDURE IF EXISTS Faction_TakeWeapon$$
CREATE PROCEDURE Faction_TakeWeapon(
    IN p_faction INT UNSIGNED,
    IN p_weapon VARCHAR(48),
    IN p_actor INT UNSIGNED
)
BEGIN
    DECLARE v_ammo INT UNSIGNED DEFAULT 0;
    DECLARE v_enabled TINYINT UNSIGNED DEFAULT 0;

    START TRANSACTION;
    SELECT enabled, ammo_per_take
      INTO v_enabled, v_ammo
      FROM faction_weapon_settings
     WHERE faction_id = p_faction
       AND weapon_id = CAST(p_weapon AS UNSIGNED)
     LIMIT 1
     FOR UPDATE;

    IF v_enabled <> 1 THEN
        ROLLBACK;
        SELECT 0 AS success, 0 AS ammo;
    ELSE
        UPDATE faction_storage
           SET quantity = quantity - 1, updated_at = NOW()
         WHERE faction_id = p_faction
           AND item_type = 'WEAPON'
           AND item_key = p_weapon
           AND quantity > 0;

        IF ROW_COUNT() = 0 THEN
            ROLLBACK;
            SELECT 0 AS success, 0 AS ammo;
        ELSEIF v_ammo > 0 THEN
            UPDATE faction_storage
               SET quantity = quantity - v_ammo, updated_at = NOW()
             WHERE faction_id = p_faction
               AND item_type = 'AMMO'
               AND item_key = p_weapon
               AND quantity >= v_ammo;

            IF ROW_COUNT() = 0 THEN
                ROLLBACK;
                SELECT 0 AS success, 0 AS ammo;
            ELSE
                INSERT INTO faction_logs (faction_id, actor_id, action, detail, created_at)
                VALUES (p_faction, p_actor, 'WEAPON_TAKE', CONCAT('Weapon ', p_weapon, ' ammo ', v_ammo), NOW());
                COMMIT;
                SELECT 1 AS success, v_ammo AS ammo;
            END IF;
        ELSE
            INSERT INTO faction_logs (faction_id, actor_id, action, detail, created_at)
            VALUES (p_faction, p_actor, 'WEAPON_TAKE', CONCAT('Weapon ', p_weapon), NOW());
            COMMIT;
            SELECT 1 AS success, 1 AS ammo;
        END IF;
    END IF;
END$$

DROP PROCEDURE IF EXISTS Faction_TakeArmor$$
CREATE PROCEDURE Faction_TakeArmor(
    IN p_faction INT UNSIGNED,
    IN p_amount INT UNSIGNED,
    IN p_actor INT UNSIGNED
)
BEGIN
    START TRANSACTION;
    UPDATE faction_storage
       SET quantity = quantity - p_amount, updated_at = NOW()
     WHERE faction_id = p_faction
       AND item_type = 'ARMOR'
       AND item_key = 'ARMOR'
       AND quantity >= p_amount
       AND p_amount BETWEEN 1 AND 100;

    IF ROW_COUNT() = 0 THEN
        ROLLBACK;
        SELECT 0 AS success, 0 AS stock;
    ELSE
        INSERT INTO faction_logs (faction_id, actor_id, action, detail, created_at)
        VALUES (p_faction, p_actor, 'ARMOR_TAKE', CONCAT('Armor value ', p_amount), NOW());
        COMMIT;
        SELECT 1 AS success,
               (SELECT quantity FROM faction_storage WHERE faction_id = p_faction AND item_type = 'ARMOR' AND item_key = 'ARMOR') AS stock;
    END IF;
END$$

DROP PROCEDURE IF EXISTS Faction_ReturnArmor$$
CREATE PROCEDURE Faction_ReturnArmor(
    IN p_faction INT UNSIGNED,
    IN p_amount INT UNSIGNED,
    IN p_issued INT UNSIGNED,
    IN p_actor INT UNSIGNED
)
BEGIN
    IF p_amount > 0 THEN
        INSERT INTO faction_storage (faction_id, item_type, item_key, quantity, unit_weight, updated_at)
        VALUES (p_faction, 'ARMOR', 'ARMOR', p_amount, 0, NOW())
        ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity), updated_at = NOW();
        INSERT INTO faction_logs (faction_id, actor_id, action, detail, created_at)
        VALUES (p_faction, p_actor, 'ARMOR_RETURN', CONCAT('Returned armor value ', p_amount, ' of ', p_issued), NOW());
    END IF;
    SELECT 1 AS success;
END$$

DELIMITER ;

-- Post-checks
SELECT faction_id, item_type, item_key, quantity
FROM faction_storage
WHERE item_type IN ('ARMOR', 'WEAPON', 'AMMO')
ORDER BY faction_id, item_type, item_key;

SELECT faction_id, weapon_id, ammo_per_take, enabled
FROM faction_weapon_settings
ORDER BY faction_id, weapon_id;
