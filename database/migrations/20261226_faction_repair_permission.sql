-- Make vehicle repair use the same tier permission system as Pawn.
-- Apply after 20261225_faction_rework.sql and 20261224_faction_routines.sql.
-- Run with the game server stopped.

DELIMITER $$

DROP PROCEDURE IF EXISTS Faction_RepairVehicle$$
CREATE PROCEDURE Faction_RepairVehicle(
    IN p_faction INT UNSIGNED,
    IN p_asset BIGINT UNSIGNED,
    IN p_actor INT UNSIGNED
)
BEGIN
    DECLARE v_cost INT UNSIGNED DEFAULT 0;
    DECLARE v_broke TINYINT UNSIGNED DEFAULT 0;
    DECLARE v_spawned TINYINT UNSIGNED DEFAULT 0;
    DECLARE v_stock BIGINT UNSIGNED DEFAULT 0;
    DECLARE v_access INT UNSIGNED DEFAULT 0;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_access
    FROM players pl
    WHERE pl.reg_id = p_actor
      AND pl.faction = p_faction
      AND pl.duty = 1
      AND Faction_HasPermission(p_faction, pl.factionrank, 'vehicle.repair') = 1;

    IF v_access = 0 THEN
        ROLLBACK;
        SELECT 0 AS success, 3 AS reason;
    ELSE
        SELECT component_cost, broke, is_spawned
        INTO v_cost, v_broke, v_spawned
        FROM faction_vehicles
        WHERE id = p_asset
          AND faction_id = p_faction
          AND active = 1
        FOR UPDATE;

        IF v_broke <> 1 OR v_spawned <> 1 THEN
            ROLLBACK;
            SELECT 0 AS success, 1 AS reason;
        ELSE
            SELECT COALESCE(MAX(quantity), 0)
            INTO v_stock
            FROM faction_storage
            WHERE faction_id = p_faction
              AND item_type = 'COMPONENT'
              AND item_key = 'COMPONENT';

            IF v_cost < 1 OR v_stock < v_cost THEN
                ROLLBACK;
                SELECT 0 AS success, 2 AS reason;
            ELSE
                UPDATE faction_storage
                SET quantity = quantity - v_cost, updated_at = NOW()
                WHERE faction_id = p_faction
                  AND item_type = 'COMPONENT'
                  AND item_key = 'COMPONENT'
                  AND quantity >= v_cost;

                IF ROW_COUNT() = 0 THEN
                    ROLLBACK;
                    SELECT 0 AS success, 2 AS reason;
                ELSE
                    UPDATE faction_vehicles
                    SET vehicle_health = 1000,
                        broke = 0,
                        is_spawned = 0,
                        repairing = 0
                    WHERE id = p_asset
                      AND faction_id = p_faction;

                    INSERT INTO faction_logs
                        (faction_id, actor_id, action, detail, created_at)
                    VALUES
                        (p_faction, p_actor, 'VEHICLE_REPAIR',
                         CONCAT('Asset ', p_asset, ' repaired; component ', v_cost), NOW());

                    COMMIT;
                    SELECT 1 AS success, 0 AS reason;
                END IF;
            END IF;
        END IF;
    END IF;
END$$

DELIMITER ;
