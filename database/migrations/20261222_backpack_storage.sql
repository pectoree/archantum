-- Backpack storage and dropped-bag ownership.
-- Run with the gamemode stopped. Existing "Tas" inventory rows are renamed
-- but their quantities are preserved; review the backup snapshot before deploy.

CREATE TABLE IF NOT EXISTS `backpack_inventory_legacy_backup` (
    `inv_id` INT NOT NULL,
    `owner_id` INT NOT NULL DEFAULT 0,
    `legacy_name` VARCHAR(32) NOT NULL,
    `legacy_quantity` INT NOT NULL DEFAULT 0,
    `captured_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`inv_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

INSERT IGNORE INTO `backpack_inventory_legacy_backup`
    (`inv_id`, `owner_id`, `legacy_name`, `legacy_quantity`)
SELECT `invID`, `ID`, `invItem`, `invQuantity`
FROM `inventory`
WHERE `invItem` IN ('Tas', 'Backpack');

UPDATE `inventory`
SET `invItem` = 'Backpack', `invModel` = 3026
WHERE `invItem` = 'Tas';

CREATE TABLE IF NOT EXISTS `backpack_bags` (
    `id` INT NOT NULL,
    `owner_id` INT NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0=carried, 1=dropped, 2=empty drop removed',
    `created_at` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `idx_backpack_owner` (`owner_id`),
    KEY `idx_backpack_state` (`state`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

INSERT IGNORE INTO `backpack_bags` (`id`, `owner_id`, `state`, `created_at`)
SELECT `invID`, `ID`, 0, UNIX_TIMESTAMP()
FROM `inventory`
WHERE `invItem` = 'Backpack' AND `invQuantity` > 0;

CREATE TABLE IF NOT EXISTS `backpack_storage_items` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `backpack_id` INT NOT NULL,
    `slot_id` TINYINT UNSIGNED NOT NULL,
    `item_name` VARCHAR(32) NOT NULL,
    `item_model` INT NOT NULL DEFAULT 0,
    `quantity` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_backpack_storage_slot` (`backpack_id`, `slot_id`),
    KEY `idx_backpack_storage_item` (`backpack_id`, `item_name`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `backpack_weapons` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `backpack_id` INT NOT NULL,
    `slot_id` TINYINT UNSIGNED NOT NULL COMMENT '0=melee, 1-2=firearms',
    `weapon_id` SMALLINT UNSIGNED NOT NULL,
    `ammo` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_backpack_weapon_slot` (`backpack_id`, `slot_id`),
    KEY `idx_backpack_weapon_id` (`backpack_id`, `weapon_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- Diagnostic query: each carried backpack should have a quantity of exactly 1.
-- Resolve any rows returned here before enabling the new Backpack commands.
-- SELECT ID, invID, invQuantity FROM inventory
-- WHERE invItem='Backpack' AND invQuantity<>1;
