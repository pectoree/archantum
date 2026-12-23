-- Faction Locker Item Storage.
-- Apply after 20261223_faction_invoice_bank.sql.
-- Defaults: 10 slots / 100 kg, configurable per faction with /editfaction [id] storage [slots] [kg].
ALTER TABLE factions
 ADD COLUMN IF NOT EXISTS storage_slots TINYINT UNSIGNED NOT NULL DEFAULT 10,
 ADD COLUMN IF NOT EXISTS storage_max INT UNSIGNED NOT NULL DEFAULT 100000;

CREATE TABLE IF NOT EXISTS faction_storage_items(
 id INT UNSIGNED NOT NULL AUTO_INCREMENT,
 faction_id INT UNSIGNED NOT NULL,
 slot_id TINYINT UNSIGNED NOT NULL,
 item_name VARCHAR(32) NOT NULL,
 item_model INT NOT NULL DEFAULT 0,
 quantity INT UNSIGNED NOT NULL DEFAULT 0,
 PRIMARY KEY(id),
 UNIQUE KEY uq_faction_storage_slot(faction_id,slot_id),
 KEY idx_faction_storage_item(faction_id,item_name),
 CONSTRAINT fk_faction_storage_items
  FOREIGN KEY(faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO faction_permissions(faction_id,rank_level,permission_key,allowed)
SELECT r.faction_id,r.rank_level,'locker.items',1 FROM faction_ranks r;
