-- Archantum Faction Management - migration tahap 1
-- Target: database s9_vedusa yang SUDAH ADA.
-- Additive migration: tidak menghapus/mengubah tabel lama.
-- Backup database sebelum menjalankan file ini.
-- VIP (lockers.type = 6) sengaja TIDAK dimigrasikan.
-- Jalankan sekali; INSERT IGNORE / NOT EXISTS membuat seed aman diulang.

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS `factions` (
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `faction_name` VARCHAR(64) NOT NULL,
    `enabled` TINYINT(1) NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`faction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `faction_finances` (
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `balance` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`faction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `faction_points` (
    `point_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `point_type` VARCHAR(32) NOT NULL,
    `point_name` VARCHAR(80) NOT NULL DEFAULT '',
    `pos_x` DOUBLE NOT NULL DEFAULT 0,
    `pos_y` DOUBLE NOT NULL DEFAULT 0,
    `pos_z` DOUBLE NOT NULL DEFAULT 0,
    `pos_a` DOUBLE NOT NULL DEFAULT 0,
    `virtual_world` INT NOT NULL DEFAULT 0,
    `interior` INT NOT NULL DEFAULT 0,
    `min_rank` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `enabled` TINYINT(1) NOT NULL DEFAULT 1,
    `config` LONGTEXT NULL,
    `legacy_table` VARCHAR(32) NULL,
    `legacy_id` INT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`point_id`),
    UNIQUE KEY `uq_faction_point_legacy` (`legacy_table`, `legacy_id`),
    KEY `idx_faction_point_owner_type` (`faction_id`, `point_type`, `enabled`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `faction_point_items` (
    `item_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `point_id` BIGINT UNSIGNED NOT NULL,
    `item_type` VARCHAR(32) NOT NULL DEFAULT 'ITEM',
    `item_name` VARCHAR(80) NOT NULL,
    `item_model` INT NOT NULL DEFAULT 0,
    `quantity` INT UNSIGNED NOT NULL DEFAULT 0,
    `price` INT UNSIGNED NOT NULL DEFAULT 0,
    `min_rank` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `enabled` TINYINT(1) NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`item_id`),
    KEY `idx_faction_point_items_point` (`point_id`, `enabled`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `faction_transactions` (
    `transaction_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `actor_reg_id` INT UNSIGNED NULL,
    `recipient_reg_id` INT UNSIGNED NULL,
    `transaction_type` VARCHAR(32) NOT NULL,
    `amount` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `balance_before` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `balance_after` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `description` VARCHAR(255) NOT NULL DEFAULT '',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`transaction_id`),
    KEY `idx_faction_transactions_faction_date` (`faction_id`, `created_at`),
    KEY `idx_faction_transactions_recipient` (`recipient_reg_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Konfigurasi payroll per faction.
-- salary_amount sengaja 0 dan enabled 0: nominal gaji belum ditentukan,
-- sehingga tidak ada pembayaran otomatis sebelum admin mengaturnya.
CREATE TABLE IF NOT EXISTS `faction_payroll_config` (
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `salary_amount` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `interval_seconds` INT UNSIGNED NOT NULL DEFAULT 3600,
    `enabled` TINYINT(1) NOT NULL DEFAULT 0,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`faction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Catatan pembayaran terakhir per akun. Tidak menggantikan kolom paycheck lama.
CREATE TABLE IF NOT EXISTS `faction_payroll_state` (
    `player_reg_id` INT UNSIGNED NOT NULL,
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `last_paid_at` DATETIME NULL,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`player_reg_id`),
    KEY `idx_faction_payroll_state_faction` (`faction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT IGNORE INTO `factions` (`faction_id`, `faction_name`) VALUES
(1, 'SAPD'),
(2, 'SAGS'),
(3, 'SAMD'),
(4, 'SANA'),
(5, 'SACF');

INSERT IGNORE INTO `faction_finances` (`faction_id`, `balance`) VALUES
(1, 0), (2, 0), (3, 0), (4, 0), (5, 0);

INSERT IGNORE INTO `faction_payroll_config`
    (`faction_id`, `salary_amount`, `interval_seconds`, `enabled`)
VALUES
(1, 0, 3600, 0),
(2, 0, 3600, 0),
(3, 0, 3600, 0),
(4, 0, 3600, 0),
(5, 0, 3600, 0);

-- Migrasi Locker faction lama. Type 6 (VIP) dikecualikan.
INSERT INTO `faction_points`
    (`faction_id`, `point_type`, `point_name`,
     `pos_x`, `pos_y`, `pos_z`, `pos_a`,
     `virtual_world`, `interior`, `legacy_table`, `legacy_id`)
SELECT
    `type`,
    'LOCKER',
    CONCAT('Faction Locker #', `id`),
    `posx`, `posy`, `posz`, 0,
    0, `interior`, 'lockers', `id`
FROM `lockers` AS old_locker
WHERE `type` BETWEEN 1 AND 5
  AND NOT EXISTS (
      SELECT 1 FROM `faction_points` AS new_point
      WHERE new_point.`legacy_table` = 'lockers'
        AND new_point.`legacy_id` = old_locker.`id`
  );

-- Migrasi Garage faction lama. Owner lama tidak dipakai sebagai faction_id;
-- faction_id dipetakan dari kolom type (1..5), sesuai kode Pawn yang diaudit.
INSERT INTO `faction_points`
    (`faction_id`, `point_type`, `point_name`,
     `pos_x`, `pos_y`, `pos_z`, `pos_a`,
     `virtual_world`, `interior`, `legacy_table`, `legacy_id`)
SELECT
    `type`,
    'GARAGE',
    CONCAT('Faction Garage #', `id`),
    `posx`, `posy`, `posz`, `posa`,
    `world`, `interior`, 'faction_vehpoint', `id`
FROM `faction_vehpoint` AS old_garage
WHERE `type` BETWEEN 1 AND 5
  AND NOT EXISTS (
      SELECT 1 FROM `faction_points` AS new_point
      WHERE new_point.`legacy_table` = 'faction_vehpoint'
        AND new_point.`legacy_id` = old_garage.`id`
  );

-- Gudang SACF tetap memakai tabel pedagang sebagai penyimpanan stok.
-- Point baru hanya mereferensikan baris pedagang lama; stok tidak disalin/dihapus.
INSERT INTO `faction_points`
    (`faction_id`, `point_type`, `point_name`,
     `pos_x`, `pos_y`, `pos_z`, `pos_a`,
     `virtual_world`, `interior`, `legacy_table`, `legacy_id`)
SELECT
    5,
    'GUDANG',
    CONCAT('Gudang SACF #', `id`),
    `posx`, `posy`, `posz`, 0,
    0, `interior`, 'pedagang', `id`
FROM `pedagang` AS old_gudang
WHERE NOT EXISTS (
    SELECT 1 FROM `faction_points` AS new_point
    WHERE new_point.`legacy_table` = 'pedagang'
      AND new_point.`legacy_id` = old_gudang.`id`
);

-- Verifikasi setelah import:
-- SELECT faction_id, point_type, COUNT(*) AS total
-- FROM faction_points GROUP BY faction_id, point_type ORDER BY faction_id, point_type;
-- SELECT * FROM faction_points ORDER BY point_id;
-- Harapan data yang diketahui: 6 LOCKER, 9 GARAGE, 1 GUDANG.
