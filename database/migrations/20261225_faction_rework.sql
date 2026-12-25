-- Faction system rework migration
-- MariaDB 10.11+. Apply once after backing up the database.
-- Keeps legacy tables/columns intact for rollback compatibility.

CREATE TABLE IF NOT EXISTS faction_permission_tiers (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    faction_id INT UNSIGNED NOT NULL,
    tier_name VARCHAR(32) NOT NULL,
    sort_order SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_faction_tier_name (faction_id, tier_name),
    KEY idx_faction_tier_order (faction_id, sort_order, id),
    CONSTRAINT fk_faction_permission_tier_faction
        FOREIGN KEY (faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE faction_ranks
    ADD COLUMN IF NOT EXISTS permission_tier_id BIGINT UNSIGNED NULL AFTER access_tier;

-- Preserve each existing rank's effective permissions in a separate initial tier.
INSERT IGNORE INTO faction_permission_tiers (faction_id, tier_name, sort_order)
SELECT faction_id, CONCAT('Rank ', rank_level), rank_level
FROM faction_ranks;

UPDATE faction_ranks r
JOIN faction_permission_tiers t
  ON t.faction_id = r.faction_id
 AND t.tier_name = CONCAT('Rank ', r.rank_level)
SET r.permission_tier_id = t.id
WHERE r.permission_tier_id IS NULL;

CREATE TABLE IF NOT EXISTS faction_tier_permissions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    tier_id BIGINT UNSIGNED NOT NULL,
    permission_key VARCHAR(48) NOT NULL,
    permission_state TINYINT NOT NULL DEFAULT -1 COMMENT '-1 deny, 0 conditional, 1 allow',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_faction_tier_permission (tier_id, permission_key),
    CONSTRAINT fk_faction_tier_permission_tier
        FOREIGN KEY (tier_id) REFERENCES faction_permission_tiers(id) ON DELETE CASCADE,
    CONSTRAINT chk_faction_permission_state CHECK (permission_state IN (-1, 0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT IGNORE INTO faction_tier_permissions (tier_id, permission_key, permission_state)
SELECT r.permission_tier_id, p.permission_key,
       CASE WHEN p.allowed = 1 THEN 1 ELSE -1 END
FROM faction_permissions p
JOIN faction_ranks r
  ON r.faction_id = p.faction_id
 AND r.rank_level = p.rank_level
WHERE r.permission_tier_id IS NOT NULL;

CREATE TABLE IF NOT EXISTS faction_permission_presence (
    player_id INT UNSIGNED NOT NULL,
    faction_id INT UNSIGNED NOT NULL,
    rank_level SMALLINT UNSIGNED NOT NULL,
    tier_id BIGINT UNSIGNED NULL,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (player_id),
    KEY idx_faction_permission_presence (faction_id, tier_id),
    CONSTRAINT fk_faction_permission_presence_tier
        FOREIGN KEY (tier_id) REFERENCES faction_permission_tiers(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Split the old shared service point into two explicit point types.
-- Existing locations are copied, not moved, so both flows keep the same location.
INSERT IGNORE INTO faction_points
    (faction_id, point_type, point_code, posx, posy, posz, posa, world, interior, created_at)
SELECT faction_id, 'public_service', point_code, posx, posy, posz, posa, world, interior, created_at
FROM faction_points
WHERE point_type IN ('service', 'services');

INSERT IGNORE INTO faction_points
    (faction_id, point_type, point_code, posx, posy, posz, posa, world, interior, created_at)
SELECT faction_id, 'faction_service', point_code, posx, posy, posz, posa, world, interior, created_at
FROM faction_points
WHERE point_type IN ('service', 'services');

CREATE TABLE IF NOT EXISTS faction_locker_access (
    faction_id INT UNSIGNED NOT NULL,
    category_key VARCHAR(16) NOT NULL,
    enabled TINYINT UNSIGNED NOT NULL DEFAULT 0,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (faction_id, category_key),
    CONSTRAINT fk_faction_locker_access_faction
        FOREIGN KEY (faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT IGNORE INTO faction_locker_access (faction_id, category_key, enabled)
SELECT id, 'ITEMS', 1 FROM factions WHERE is_active = 1;
INSERT IGNORE INTO faction_locker_access (faction_id, category_key, enabled)
SELECT id, 'WEAPONS', IF(type = 'PD', 1, 0) FROM factions WHERE is_active = 1;
INSERT IGNORE INTO faction_locker_access (faction_id, category_key, enabled)
SELECT id, 'ARMOR', IF(type = 'PD', 1, 0) FROM factions WHERE is_active = 1;
INSERT IGNORE INTO faction_locker_access (faction_id, category_key, enabled)
SELECT id, 'MEDICAL', IF(type = 'MD', 1, 0) FROM factions WHERE is_active = 1;

CREATE TABLE IF NOT EXISTS faction_storage_catalog (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    faction_id INT UNSIGNED NOT NULL,
    item_type VARCHAR(32) NOT NULL,
    item_key VARCHAR(48) NOT NULL,
    item_model INT NOT NULL DEFAULT 0,
    display_name VARCHAR(48) NOT NULL DEFAULT '',
    enabled TINYINT UNSIGNED NOT NULL DEFAULT 1,
    source_table VARCHAR(16) NOT NULL DEFAULT 'MANUAL',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_faction_storage_catalog (faction_id, item_type, item_key),
    CONSTRAINT fk_faction_storage_catalog_faction
        FOREIGN KEY (faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT IGNORE INTO faction_storage_catalog
    (faction_id, item_type, item_key, item_model, display_name, enabled, source_table)
SELECT faction_id, item_type, item_key, 0, item_key, 1, 'LEGACY'
FROM faction_storage
WHERE quantity > 0;

CREATE TABLE IF NOT EXISTS faction_weapon_settings (
    faction_id INT UNSIGNED NOT NULL,
    weapon_id SMALLINT UNSIGNED NOT NULL,
    ammo_per_take SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    enabled TINYINT UNSIGNED NOT NULL DEFAULT 1,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (faction_id, weapon_id),
    CONSTRAINT fk_faction_weapon_settings_faction
        FOREIGN KEY (faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT IGNORE INTO faction_weapon_settings (faction_id, weapon_id, ammo_per_take, enabled)
SELECT f.id, w.weapon_id, w.ammo, 1
FROM factions f
CROSS JOIN (
    SELECT 3 AS weapon_id, 0 AS ammo UNION ALL
    SELECT 24, 100 UNION ALL SELECT 22, 100 UNION ALL
    SELECT 29, 120 UNION ALL SELECT 31, 120 UNION ALL SELECT 34, 30
) w
WHERE f.type = 'PD' AND f.is_active = 1;

-- The armor pool is a value balance, not an inventory slot.
-- Existing armor stock is copied as the current available value; legacy rows are retained.
INSERT INTO faction_storage (faction_id, item_type, item_key, quantity, unit_weight, updated_at)
SELECT faction_id, 'ARMOR', 'ARMOR', quantity, 0, NOW()
FROM faction_armor_stock
ON DUPLICATE KEY UPDATE
    quantity = GREATEST(faction_storage.quantity, VALUES(quantity)),
    unit_weight = 0,
    updated_at = NOW();

CREATE TABLE IF NOT EXISTS faction_craft_recipes (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    faction_id INT UNSIGNED NOT NULL,
    table_type VARCHAR(16) NOT NULL COMMENT 'GUN, DRUG, FOOD',
    output_kind VARCHAR(12) NOT NULL COMMENT 'ITEM, WEAPON, ARMOR',
    storage_type VARCHAR(32) NOT NULL DEFAULT '',
    output_key VARCHAR(48) NOT NULL DEFAULT '',
    output_quantity INT UNSIGNED NOT NULL DEFAULT 1,
    output_model INT NOT NULL DEFAULT 0,
    output_weight DECIMAL(12,3) NOT NULL DEFAULT 0,
    ammo_quantity SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    cooldown_seconds INT UNSIGNED NOT NULL DEFAULT 0,
    enabled TINYINT UNSIGNED NOT NULL DEFAULT 1,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_faction_craft_table (faction_id, table_type, enabled),
    CONSTRAINT fk_faction_craft_recipe_faction
        FOREIGN KEY (faction_id) REFERENCES factions(id) ON DELETE CASCADE,
    CONSTRAINT chk_faction_craft_output_kind CHECK (output_kind IN ('ITEM', 'WEAPON', 'ARMOR'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS faction_craft_ingredients (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    recipe_id BIGINT UNSIGNED NOT NULL,
    item_type VARCHAR(32) NOT NULL,
    item_key VARCHAR(48) NOT NULL,
    quantity BIGINT UNSIGNED NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    UNIQUE KEY uq_faction_recipe_ingredient (recipe_id, item_type, item_key),
    CONSTRAINT fk_faction_craft_ingredient_recipe
        FOREIGN KEY (recipe_id) REFERENCES faction_craft_recipes(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DELIMITER $$
DROP FUNCTION IF EXISTS Faction_HasPermission$$
CREATE FUNCTION Faction_HasPermission(
    p_faction INT UNSIGNED,
    p_rank SMALLINT UNSIGNED,
    p_permission VARCHAR(48)
) RETURNS TINYINT
READS SQL DATA
BEGIN
    DECLARE v_tier BIGINT UNSIGNED DEFAULT NULL;
    DECLARE v_state TINYINT DEFAULT NULL;

    SELECT permission_tier_id INTO v_tier
    FROM faction_ranks
    WHERE faction_id = p_faction AND rank_level = p_rank
    LIMIT 1;

    IF v_tier IS NULL THEN
        RETURN IF(EXISTS(
            SELECT 1 FROM faction_permissions
            WHERE faction_id = p_faction AND rank_level = p_rank
              AND permission_key = p_permission AND allowed = 1
        ), 1, 0);
    END IF;

    SELECT permission_state INTO v_state
    FROM faction_tier_permissions
    WHERE tier_id = v_tier AND permission_key = p_permission
    LIMIT 1;

    IF v_state IS NULL THEN
        RETURN IF(EXISTS(
            SELECT 1 FROM faction_permissions
            WHERE faction_id = p_faction AND rank_level = p_rank
              AND permission_key = p_permission AND allowed = 1
        ), 1, 0);
    END IF;

    IF v_state = 1 THEN
        RETURN 1;
    ELSEIF v_state = -1 THEN
        RETURN 0;
    END IF;

    -- Conditional (0): available only while no online faction member has ✓.
    IF EXISTS (
        SELECT 1
        FROM faction_permission_presence presence
        JOIN faction_tier_permissions granted
          ON granted.tier_id = presence.tier_id
         AND granted.permission_key = p_permission
         AND granted.permission_state = 1
        WHERE presence.faction_id = p_faction
    ) THEN
        RETURN 0;
    END IF;
    RETURN 1;
END$$
DELIMITER ;

-- Post-migration checks
SELECT COUNT(*) AS ranks_without_permission_tier
FROM faction_ranks
WHERE permission_tier_id IS NULL;

SELECT COUNT(*) AS old_service_points
FROM faction_points
WHERE point_type IN ('service', 'services');

SELECT category_key, COUNT(*) AS faction_count
FROM faction_locker_access
GROUP BY category_key
ORDER BY category_key;
