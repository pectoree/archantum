-- Public Box Item locations and owner-bound recovery storage.
-- Rental expiry transfers existing vehicle storage into this system.
CREATE TABLE IF NOT EXISTS `box_item_locations` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `box_name` VARCHAR(48) NOT NULL DEFAULT 'Public Box Item',
  `retrieval_fee` INT UNSIGNED NOT NULL DEFAULT 0,
  `pos_x` FLOAT NOT NULL,
  `pos_y` FLOAT NOT NULL,
  `pos_z` FLOAT NOT NULL,
  `interior` INT NOT NULL DEFAULT 0,
  `virtual_world` INT NOT NULL DEFAULT 0,
  `created_by` VARCHAR(24) NOT NULL,
  `created_at` INT UNSIGNED NOT NULL,
  `updated_at` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `box_item_items` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `box_id` INT UNSIGNED NOT NULL,
  `owner_id` INT NOT NULL,
  `item_type` ENUM('inventory','fish','junk') NOT NULL DEFAULT 'inventory',
  `item_name` VARCHAR(32) NOT NULL DEFAULT '',
  `item_model` INT UNSIGNED NOT NULL DEFAULT 0,
  `item_quantity` INT UNSIGNED NOT NULL DEFAULT 0,
  `species_key` VARCHAR(32) NOT NULL DEFAULT '',
  `total_weight` INT UNSIGNED NOT NULL DEFAULT 0,
  `junk_key` VARCHAR(24) NOT NULL DEFAULT '',
  `created_at` INT UNSIGNED NOT NULL,
  `expires_at` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_box_owner_expiry` (`owner_id`, `expires_at`),
  KEY `idx_box_location` (`box_id`),
  KEY `idx_box_expiry` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
