-- Faction Component Supply & Flatbed Cargo (System 3)
-- Additive migration. Run manually after reviewing the target database.
-- Does not alter or delete existing faction, vehicle, bank, or component-stock data.

CREATE TABLE IF NOT EXISTS faction_component_boxes (
    box_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    faction_id TINYINT UNSIGNED NOT NULL,
    buyer_id INT UNSIGNED NOT NULL,
    amount INT UNSIGNED NOT NULL,
    status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0=CARRIED, 1=LOADED, 2=DELIVERING, 3=DELIVERED, 4=PENDING_PAYMENT',
    vehicle_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'faction_vehicles.vehicle_id while loaded',
    delivery_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (box_id),
    KEY idx_faction_box_buyer_status (buyer_id, faction_id, status),
    KEY idx_faction_box_vehicle_status (vehicle_id, status),
    KEY idx_faction_box_delivery (delivery_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS faction_component_deliveries (
    delivery_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    faction_id TINYINT UNSIGNED NOT NULL,
    vehicle_id BIGINT UNSIGNED NOT NULL,
    amount INT UNSIGNED NOT NULL,
    applied TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (delivery_id),
    KEY idx_faction_delivery_pending (applied, faction_id),
    KEY idx_faction_delivery_vehicle (vehicle_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
