-- Archantum Fishing + Fish Center foundation
-- Additive migration: does not modify or replace existing player/vehicle records.
-- Apply once to s9_vedusa. All weights are integer kilograms.

CREATE TABLE IF NOT EXISTS `fish_species` (
  `species_key` VARCHAR(32) NOT NULL,
  `display_name` VARCHAR(48) NOT NULL,
  `english_name` VARCHAR(48) NOT NULL,
  `min_weight` SMALLINT UNSIGNED NOT NULL,
  `max_weight` SMALLINT UNSIGNED NOT NULL,
  `price_per_kg` INT UNSIGNED NOT NULL DEFAULT 0,
  `production_value` TINYINT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (`species_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `fish_species`
(`species_key`, `display_name`, `english_name`, `min_weight`, `max_weight`, `price_per_kg`, `production_value`)
VALUES
('kembung', 'Ikan Kembung', 'Indian Mackerel', 1, 2, 0, 1),
('baronang', 'Ikan Baronang', 'Rabbitfish', 2, 4, 0, 1),
('ekor_kuning', 'Ikan Ekor Kuning', 'Yellowtail Snapper', 4, 8, 0, 1),
('tongkol', 'Ikan Tongkol', 'Skipjack Tuna', 8, 16, 0, 1),
('kakap_merah', 'Ikan Kakap Merah', 'Red Snapper', 16, 32, 0, 1),
('kerapu', 'Ikan Kerapu', 'Grouper', 32, 50, 0, 1),
('barakuda', 'Ikan Barakuda', 'Barracuda', 50, 100, 0, 1),
('gt', 'Ikan GT', 'Giant Trevally', 100, 170, 0, 1),
('tuna', 'Ikan Tuna', 'Yellowfin Tuna', 170, 300, 0, 1),
('marlin_biru', 'Ikan Marlin Biru', 'Blue Marlin', 300, 700, 0, 1)
ON DUPLICATE KEY UPDATE
  `display_name` = VALUES(`display_name`),
  `english_name` = VALUES(`english_name`),
  `min_weight` = VALUES(`min_weight`),
  `max_weight` = VALUES(`max_weight`);

CREATE TABLE IF NOT EXISTS `fish_player_stock` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `player_id` INT NOT NULL,
  `species_key` VARCHAR(32) NOT NULL,
  `quantity` INT UNSIGNED NOT NULL DEFAULT 0,
  `total_weight` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_player_species` (`player_id`, `species_key`),
  KEY `idx_fish_player` (`player_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `fish_player_junk` (
  `player_id` INT NOT NULL,
  `junk_key` VARCHAR(24) NOT NULL,
  `quantity` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`player_id`, `junk_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `fish_centers` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `maxplayer` INT UNSIGNED NOT NULL DEFAULT 1,
  `capacity_kg` INT UNSIGNED NOT NULL,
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

CREATE TABLE IF NOT EXISTS `fish_center_deposits` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `center_id` INT UNSIGNED NOT NULL,
  `player_id` INT NOT NULL,
  `player_name` VARCHAR(24) NOT NULL,
  `total_weight` INT UNSIGNED NOT NULL,
  `deposited_at` INT UNSIGNED NOT NULL,
  `expires_at` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_fc_expiry` (`expires_at`),
  KEY `idx_fc_owner` (`center_id`, `player_id`),
  KEY `idx_fc_center` (`center_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `fish_center_deposit_items` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `deposit_id` BIGINT UNSIGNED NOT NULL,
  `species_key` VARCHAR(32) NOT NULL,
  `quantity` INT UNSIGNED NOT NULL,
  `total_weight` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_fc_deposit` (`deposit_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `fish_vehicle_cargo` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `vehicle_db_id` INT UNSIGNED NOT NULL,
  `vehicle_kind` ENUM('personal','rental','boat') NOT NULL,
  `species_key` VARCHAR(32) NOT NULL,
  `quantity` INT UNSIGNED NOT NULL DEFAULT 0,
  `total_weight` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_vehicle_species` (`vehicle_db_id`, `species_key`),
  KEY `idx_vehicle_cargo` (`vehicle_db_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Trash is count-only; it intentionally has no weight column.
CREATE TABLE IF NOT EXISTS `fish_vehicle_junk` (
  `vehicle_db_id` INT UNSIGNED NOT NULL,
  `vehicle_kind` ENUM('personal','rental','boat') NOT NULL,
  `junk_key` VARCHAR(24) NOT NULL,
  `quantity` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`vehicle_db_id`, `junk_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
