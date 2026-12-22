-- Convert legacy player farm stocks and Private Farm vault stock into item rows.
-- Keep a durable legacy snapshot before clearing the old MyISAM fields.
-- IMPORTANT: stop the gamemode before applying this migration.

CREATE TABLE IF NOT EXISTS `inventory_farm_legacy_backup` (
    `player_id` INT UNSIGNED NOT NULL,
    `item_name` VARCHAR(32) NOT NULL,
    `item_model` INT NOT NULL DEFAULT 0,
    `quantity` INT UNSIGNED NOT NULL DEFAULT 0,
    `migrated` TINYINT(1) NOT NULL DEFAULT 0,
    `source_cleared` TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (`player_id`, `item_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO `inventory_farm_legacy_backup`
    (`player_id`, `item_name`, `item_model`, `quantity`)
SELECT `reg_id`, 'Seed', 1279, `seed`
FROM `players` WHERE `seed` > 0;

INSERT IGNORE INTO `inventory_farm_legacy_backup`
    (`player_id`, `item_name`, `item_model`, `quantity`)
SELECT `reg_id`, 'Potato', 760, `potato`
FROM `players` WHERE `potato` > 0;

INSERT IGNORE INTO `inventory_farm_legacy_backup`
    (`player_id`, `item_name`, `item_model`, `quantity`)
SELECT `reg_id`, 'Orange', 949, `orange`
FROM `players` WHERE `orange` > 0;

INSERT IGNORE INTO `inventory_farm_legacy_backup`
    (`player_id`, `item_name`, `item_model`, `quantity`)
SELECT `reg_id`, 'Wheat', 804, `wheat`
FROM `players` WHERE `wheat` > 0;

START TRANSACTION;

-- If a matching item row already exists, merge the old numeric balance into
-- the lowest invID row for that character/item before creating missing rows.
UPDATE `inventory` i
INNER JOIN `inventory_farm_legacy_backup` b
    ON b.`player_id` = i.`ID` AND b.`item_name` = i.`invItem`
INNER JOIN (
    SELECT `ID`, `invItem`, MIN(`invID`) AS `target_invID`
    FROM `inventory`
    GROUP BY `ID`, `invItem`
) target
    ON target.`ID` = i.`ID`
    AND target.`invItem` = i.`invItem`
    AND target.`target_invID` = i.`invID`
SET i.`invQuantity` = i.`invQuantity` + b.`quantity`
WHERE b.`migrated` = 0 AND b.`quantity` > 0;

INSERT INTO `inventory` (`ID`, `invItem`, `invModel`, `invQuantity`)
SELECT b.`player_id`, b.`item_name`, b.`item_model`, b.`quantity`
FROM `inventory_farm_legacy_backup` b
WHERE b.`migrated` = 0 AND b.`quantity` > 0
  AND NOT EXISTS (
      SELECT 1 FROM `inventory` i
      WHERE i.`ID` = b.`player_id` AND i.`invItem` = b.`item_name`
  );

UPDATE `inventory_farm_legacy_backup`
SET `migrated` = 1 WHERE `migrated` = 0;

COMMIT;

-- players is MyISAM in the supplied s9_vedusa schema. Clear its old numeric
-- columns only after the InnoDB inventory transfer has committed.
UPDATE `players` p
INNER JOIN `inventory_farm_legacy_backup` b ON b.`player_id` = p.`reg_id`
SET p.`seed` = 0, p.`potato` = 0, p.`orange` = 0, p.`wheat` = 0
WHERE b.`migrated` = 1 AND b.`source_cleared` = 0;

UPDATE `inventory_farm_legacy_backup`
SET `source_cleared` = 1
WHERE `migrated` = 1 AND `source_cleared` = 0;

CREATE TABLE IF NOT EXISTS `privatefarm_storage_items` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `farm_id` INT NOT NULL,
    `slot_id` TINYINT UNSIGNED NOT NULL,
    `item_name` VARCHAR(32) NOT NULL,
    `item_model` INT NOT NULL DEFAULT 0,
    `quantity` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_privatefarm_storage_slot` (`farm_id`, `slot_id`),
    KEY `idx_privatefarm_storage_item` (`farm_id`, `item_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `privatefarm_storage_legacy_backup` (
    `farm_id` INT NOT NULL,
    `seeds` INT UNSIGNED NOT NULL DEFAULT 0,
    `potato` INT UNSIGNED NOT NULL DEFAULT 0,
    `orange` INT UNSIGNED NOT NULL DEFAULT 0,
    `wheat` INT UNSIGNED NOT NULL DEFAULT 0,
    `migrated` TINYINT(1) NOT NULL DEFAULT 0,
    `source_cleared` TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (`farm_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO `privatefarm_storage_legacy_backup`
    (`farm_id`, `seeds`, `potato`, `orange`, `wheat`)
SELECT `id`, GREATEST(`seeds`, 0), GREATEST(`potato`, 0),
       GREATEST(`orange`, 0), GREATEST(`wheat`, 0)
FROM `privatefarm`
WHERE `seeds` > 0 OR `potato` > 0 OR `orange` > 0 OR `wheat` > 0;

START TRANSACTION;

INSERT INTO `privatefarm_storage_items`
    (`farm_id`, `slot_id`, `item_name`, `item_model`, `quantity`)
SELECT `farm_id`, 0, 'Seed', 1279, `seeds`
FROM `privatefarm_storage_legacy_backup`
WHERE `migrated` = 0 AND `seeds` > 0
ON DUPLICATE KEY UPDATE `quantity` = VALUES(`quantity`);

INSERT INTO `privatefarm_storage_items`
    (`farm_id`, `slot_id`, `item_name`, `item_model`, `quantity`)
SELECT `farm_id`, 1, 'Potato', 760, `potato`
FROM `privatefarm_storage_legacy_backup`
WHERE `migrated` = 0 AND `potato` > 0
ON DUPLICATE KEY UPDATE `quantity` = VALUES(`quantity`);

INSERT INTO `privatefarm_storage_items`
    (`farm_id`, `slot_id`, `item_name`, `item_model`, `quantity`)
SELECT `farm_id`, 2, 'Orange', 949, `orange`
FROM `privatefarm_storage_legacy_backup`
WHERE `migrated` = 0 AND `orange` > 0
ON DUPLICATE KEY UPDATE `quantity` = VALUES(`quantity`);

INSERT INTO `privatefarm_storage_items`
    (`farm_id`, `slot_id`, `item_name`, `item_model`, `quantity`)
SELECT `farm_id`, 3, 'Wheat', 804, `wheat`
FROM `privatefarm_storage_legacy_backup`
WHERE `migrated` = 0 AND `wheat` > 0
ON DUPLICATE KEY UPDATE `quantity` = VALUES(`quantity`);

UPDATE `privatefarm_storage_legacy_backup`
SET `migrated` = 1 WHERE `migrated` = 0;

COMMIT;

-- privatefarm is MyISAM in the supplied schema; clear only after storage rows
-- are committed. The backup tables remain available for audit/rollback.
UPDATE `privatefarm` pf
INNER JOIN `privatefarm_storage_legacy_backup` b ON b.`farm_id` = pf.`id`
SET pf.`seeds` = 0, pf.`potato` = 0, pf.`orange` = 0, pf.`wheat` = 0
WHERE b.`migrated` = 1 AND b.`source_cleared` = 0;

UPDATE `privatefarm_storage_legacy_backup`
SET `source_cleared` = 1
WHERE `migrated` = 1 AND `source_cleared` = 0;
