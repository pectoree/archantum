-- Extend public driving invoice guard: one active Basic/Commercial invoice
-- blocks starting either driving test until the existing invoice is resolved.
-- Apply after 20261226_public_service_invoice.sql.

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
    DECLARE v_base_price BIGINT UNSIGNED DEFAULT 0;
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
      AND o.status IN (0,2)
      AND i.status IN (0,1,2)
      AND (
          o.service_code=p_service
          OR (p_service IN ('driver_license','truck_license')
              AND o.service_code IN ('driver_license','truck_license'))
      );

    IF v_count>0 THEN
        ROLLBACK;
        SELECT 0 AS success,4 AS reason,0 AS invoice_id,0 AS amount,'Invoice layanan ini masih aktif' AS service_name;
        LEAVE main;
    END IF;

    SET v_missing=0;
    SELECT COUNT(*),COALESCE(MAX(price),0),COALESCE(MAX(service_name),'')
    INTO v_count,v_price,v_service_name
    FROM faction_services
    WHERE faction_id=p_faction AND service_code=p_service AND enabled=1;

    IF v_count=0 THEN
        ROLLBACK;
        SELECT 0 AS success,6 AS reason,0 AS invoice_id,0 AS amount,'Layanan belum dikonfigurasi oleh faction' AS service_name;
        LEAVE main;
    END IF;

    IF p_service='restaurant_food' THEN
        SET v_missing=0;
        SELECT r.price,CONCAT('RESTO - ',r.food_name),COALESCE(st.quantity,0)
        INTO v_base_price,v_service_name,v_stock
        FROM faction_food_recipes r
        LEFT JOIN faction_storage st
          ON st.faction_id=r.faction_id AND st.item_type='FOOD_READY' AND st.item_key=r.recipe_key
        WHERE r.faction_id=p_faction AND r.recipe_key=p_payload AND r.active=1
        LIMIT 1;

        IF v_missing=1 OR v_stock<1 THEN
            ROLLBACK;
            SELECT 0 AS success,5 AS reason,0 AS invoice_id,0 AS amount,'Menu RESTO tidak tersedia atau stok makanan habis' AS service_name;
            LEAVE main;
        END IF;
        IF v_price=0 THEN SET v_price=v_base_price; END IF;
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
