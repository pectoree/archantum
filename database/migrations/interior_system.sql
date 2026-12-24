-- Archantum Interior Instance System
-- Run once against s9_vedusa before deploying the matching gamemode build.

CREATE TABLE IF NOT EXISTS interior_instances (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    cid SMALLINT UNSIGNED NOT NULL,
    world INT UNSIGNED NOT NULL DEFAULT 0,
    created_by VARCHAR(24) NOT NULL DEFAULT '',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_interior_world (world),
    KEY idx_interior_cid (cid)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
