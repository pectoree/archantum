-- Archantum Faction Vehicle System 2: BROKEN & Broke Unit
-- Additive migration. Run once on the target database before deploying this code.
-- This file is committed for deployment; it is NOT executed automatically.

ALTER TABLE faction_vehicles
    ADD COLUMN IF NOT EXISTS status TINYINT(3) UNSIGNED NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS last_driver VARCHAR(25) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS engine_cost INT(10) UNSIGNED NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS body_cost INT(10) UNSIGNED NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS engine_fixed TINYINT(1) NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS body_fixed TINYINT(1) NOT NULL DEFAULT 0;

CREATE TABLE IF NOT EXISTS faction_component_stock (
    faction_id TINYINT(3) UNSIGNED NOT NULL,
    component_stock INT(10) UNSIGNED NOT NULL DEFAULT 0,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (faction_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT IGNORE INTO faction_component_stock (faction_id, component_stock)
SELECT faction_id, 0 FROM factions;
