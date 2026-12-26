-- Automatic Public Service invoices.
-- The existing faction_invoices table and Faction_PayInvoice procedure remain the payment system.
-- Public-service invoices are auto-accepted and attributed to the system (sender_id=0).

CREATE TABLE IF NOT EXISTS faction_public_service_orders (
    invoice_id BIGINT(20) UNSIGNED NOT NULL,
    faction_id INT(10) UNSIGNED NOT NULL,
    receiver_id INT(10) UNSIGNED NOT NULL,
    service_code VARCHAR(40) NOT NULL,
    action SMALLINT(5) UNSIGNED NOT NULL,
    payload VARCHAR(128) NOT NULL DEFAULT '',
    status TINYINT(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT '0=pending,1=completed,2=processing',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at DATETIME DEFAULT NULL,
    PRIMARY KEY (invoice_id),
    KEY idx_public_service_receiver (receiver_id,status,invoice_id),
    KEY idx_public_service_faction (faction_id,service_code,status),
    CONSTRAINT fk_public_service_invoice
        FOREIGN KEY (invoice_id) REFERENCES faction_invoices(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Seed a per-faction price row for every self-service shown by /pservice.
-- Prices deliberately start at zero and must be configured by the faction.
INSERT IGNORE INTO faction_services
    (faction_id,service_code,service_name,price,enabled)
SELECT f.id,s.service_code,s.service_name,0,1
FROM factions f
JOIN (
    SELECT 'PD' AS faction_type,'weapon_license' AS service_code,'Weapon License' AS service_name
    UNION ALL SELECT 'PD','driver_license','Basic Driver License'
    UNION ALL SELECT 'PD','lumber_license','Lumber License'
    UNION ALL SELECT 'PD','truck_license','Commercial Driver License'
    UNION ALL SELECT 'PD','vehicle_plate','Vehicle Plate'
    UNION ALL SELECT 'GOV','arch_id_card','Arch ID Card'
    UNION ALL SELECT 'MD','medicine','Medicine'
    UNION ALL SELECT 'MD','antidepressant','Antidepressant'
    UNION ALL SELECT 'MD','bandage','Bandage'
    UNION ALL SELECT 'NEWS','news_advertisement','Advertisement'
    UNION ALL SELECT 'RESTO','restaurant_food','Restaurant Food'
) s ON s.faction_type=f.type
WHERE f.is_active=1;

DELIMITER $$

DROP PROCEDURE IF EXISTS Faction_CreatePublicServiceInvoice$$
CREATE PROCEDURE Faction_CreatePublicServiceInvoice(
    IN p_receiver INT UNSIGNED,
    IN p_faction INT UNSIGNED,
    IN p_service VARCHAR(40),
    IN p_action SMALLINT UNSIGNED,
    IN p_payload VARCHAR(128)
)
main: BEGIN
    DECLARE v_missing TINYINT DEFAULT 0;
    DECLARE v_card_expiry INT UNSIGNED DEFAULT 0;
    DECLARE v_price BIGINT UNSIGNED DEFAULT 0;
    DECLARE v_service_name VARCHAR(64) DEFAULT '';
    DECLARE v_invoice BIGINT UNSIGNED DEFAULT 0;
    DECLARE v_count INT UNSIGNED DEFAULT 0;
    DECLARE v_stock BIGINT UNSIGNED DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing=1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT bankcard_expiry INTO v_card_expiry
    FROM players
    WHERE reg_id=p_receiver
    FOR UPDATE;

    IF v_missing=1 THEN
        ROLLBACK;
        SELECT 0 AS success,1 AS reason,0 AS invoice_id,0 AS amount,'Player tidak ditemukan' AS service_name;
        LEAVE main;
    END IF;

    IF v_card_expiry<=UNIX_TIMESTAMP() THEN
        ROLLBACK;
        SELECT 0 AS success,2 AS reason,0 AS invoice_id,0 AS amount,'Arch Bank Card belum aktif' AS service_name;
        LEAVE main;
    END IF;

    SET v_missing=0;
    SELECT COUNT(*) INTO v_count
    FROM faction_invoices
    WHERE receiver_id=p_receiver AND status IN (0,1);

    IF v_count>=3 THEN
        ROLLBACK;
        SELECT 0 AS success,3 AS reason,0 AS invoice_id,0 AS amount,'Batas invoice aktif tercapai' AS service_name;
        LEAVE main;
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM faction_public_service_orders o
    JOIN faction_invoices i ON i.id=o.invoice_id
    WHERE o.receiver_id=p_receiver AND o.faction_id=p_faction
      AND o.service_code=p_service AND o.status IN (0,2)
      AND i.status IN (0,1);

    IF v_count>0 THEN
        ROLLBACK;
        SELECT 0 AS success,4 AS reason,0 AS invoice_id,0 AS amount,'Invoice layanan ini masih aktif' AS service_name;
        LEAVE main;
    END IF;

    SET v_missing=0;
    IF p_service='restaurant_food' THEN
        SELECT COALESCE(NULLIF(s.price,0),r.price),
               CONCAT('RESTO - ',r.food_name),
               COALESCE(st.quantity,0)
        INTO v_price,v_service_name,v_stock
        FROM faction_food_recipes r
        LEFT JOIN faction_services s
          ON s.faction_id=r.faction_id AND s.service_code='restaurant_food' AND s.enabled=1
        LEFT JOIN faction_storage st
          ON st.faction_id=r.faction_id AND st.item_type='FOOD_READY' AND st.item_key=r.recipe_key
        WHERE r.faction_id=p_faction AND r.recipe_key=p_payload AND r.active=1
        LIMIT 1;

        IF v_missing=1 OR v_stock<1 THEN
            ROLLBACK;
            SELECT 0 AS success,5 AS reason,0 AS invoice_id,0 AS amount,'Menu RESTO tidak tersedia atau stok habis' AS service_name;
            LEAVE main;
        END IF;
    ELSE
        SELECT price,service_name
        INTO v_price,v_service_name
        FROM faction_services
        WHERE faction_id=p_faction AND service_code=p_service AND enabled=1
        LIMIT 1;

        IF v_missing=1 THEN
            ROLLBACK;
            SELECT 0 AS success,6 AS reason,0 AS invoice_id,0 AS amount,'Layanan belum dikonfigurasi oleh faction' AS service_name;
            LEAVE main;
        END IF;
    END IF;

    IF v_price<1 THEN
        ROLLBACK;
        SELECT 0 AS success,7 AS reason,0 AS invoice_id,0 AS amount,'Harga layanan belum diatur' AS service_name;
        LEAVE main;
    END IF;

    INSERT INTO faction_invoices
        (faction_id,sender_id,receiver_id,amount,service,status,created_at,due_at,accepted_at)
    VALUES
        (p_faction,0,p_receiver,v_price,
         CONCAT('Public Service: ',LEFT(v_service_name,46)),
         1,NOW(),DATE_ADD(NOW(),INTERVAL 3 DAY),NOW());

    SET v_invoice=LAST_INSERT_ID();

    INSERT INTO faction_public_service_orders
        (invoice_id,faction_id,receiver_id,service_code,action,payload,status,created_at)
    VALUES
        (v_invoice,p_faction,p_receiver,p_service,p_action,COALESCE(p_payload,''),0,NOW());

    COMMIT;

    SELECT 1 AS success,0 AS reason,v_invoice AS invoice_id,
           v_price AS amount,v_service_name AS service_name;
END$$

DELIMITER ;

-- Recover orders left in the processing state by a gamemode restart.
UPDATE faction_public_service_orders
SET status=0
WHERE status=2 AND completed_at IS NULL;
