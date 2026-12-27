-- Faction service reward points and per-member balances.
ALTER TABLE factions
    ADD COLUMN IF NOT EXISTS shortname VARCHAR(16) NOT NULL DEFAULT '' AFTER name;

UPDATE factions
SET shortname = CASE id
    WHEN 1 THEN 'SAPD'
    WHEN 2 THEN 'SAGS'
    WHEN 3 THEN 'SAMD'
    WHEN 4 THEN 'SANA'
    WHEN 5 THEN 'SACF'
    ELSE shortname
END
WHERE shortname = '';

CREATE TABLE IF NOT EXISTS faction_service_point_settings (
    faction_id INT UNSIGNED NOT NULL,
    service_code VARCHAR(32) NOT NULL,
    point_amount INT UNSIGNED NOT NULL DEFAULT 0,
    enabled TINYINT UNSIGNED NOT NULL DEFAULT 1,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (faction_id, service_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS faction_member_points (
    faction_id INT UNSIGNED NOT NULL,
    player_id INT UNSIGNED NOT NULL,
    points BIGINT UNSIGNED NOT NULL DEFAULT 0,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (faction_id, player_id),
    KEY idx_faction_points_rank (faction_id, points)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS faction_service_point_logs (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    faction_id INT UNSIGNED NOT NULL,
    player_id INT UNSIGNED NOT NULL,
    service_code VARCHAR(32) NOT NULL,
    point_amount INT UNSIGNED NOT NULL,
    balance_after BIGINT UNSIGNED NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_service_point_player (faction_id, player_id, created_at),
    KEY idx_service_point_service (faction_id, service_code, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

DROP PROCEDURE IF EXISTS Faction_AwardServicePoints;
DELIMITER $$
CREATE PROCEDURE Faction_AwardServicePoints(
    IN p_faction INT UNSIGNED,
    IN p_player INT UNSIGNED,
    IN p_service VARCHAR(32)
)
BEGIN
    DECLARE v_points INT UNSIGNED DEFAULT 0;
    DECLARE v_player_faction INT DEFAULT 0;
    DECLARE v_duty TINYINT DEFAULT 0;
    DECLARE v_total BIGINT UNSIGNED DEFAULT 0;
    DECLARE v_missing TINYINT DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT point_amount INTO v_points
    FROM faction_service_point_settings
    WHERE faction_id=p_faction AND service_code=p_service AND enabled=1
    LIMIT 1 FOR UPDATE;

    IF v_missing=1 OR v_points=0 THEN
        ROLLBACK;
        SELECT 0 AS success,0 AS awarded,0 AS total_points;
    ELSE
        SET v_missing=0;
        SELECT faction,duty INTO v_player_faction,v_duty
        FROM players WHERE reg_id=p_player LIMIT 1 FOR UPDATE;

        IF v_missing=1 OR v_player_faction<>p_faction OR v_duty<>1 THEN
            ROLLBACK;
            SELECT 0 AS success,0 AS awarded,0 AS total_points;
        ELSE
            INSERT INTO faction_member_points(faction_id,player_id,points)
            VALUES(p_faction,p_player,v_points)
            ON DUPLICATE KEY UPDATE points=points+VALUES(points),updated_at=NOW();

            SELECT points INTO v_total
            FROM faction_member_points
            WHERE faction_id=p_faction AND player_id=p_player
            LIMIT 1;

            INSERT INTO faction_service_point_logs
                (faction_id,player_id,service_code,point_amount,balance_after,created_at)
            VALUES(p_faction,p_player,p_service,v_points,v_total,NOW());

            COMMIT;
            SELECT 1 AS success,v_points AS awarded,v_total AS total_points;
        END IF;
    END IF;
END$$
DELIMITER ;
