-- Support multiple selectable uniforms per faction rank.
-- Existing single-skin settings are copied for backward compatibility.
CREATE TABLE IF NOT EXISTS faction_uniform_options (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    faction_id INT UNSIGNED NOT NULL,
    rank_level SMALLINT UNSIGNED NOT NULL,
    skin_id SMALLINT UNSIGNED NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_faction_uniform_option (faction_id, rank_level, skin_id),
    KEY idx_faction_uniform_rank (faction_id, rank_level, id),
    CONSTRAINT fk_faction_uniform_option_faction
        FOREIGN KEY (faction_id) REFERENCES factions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT IGNORE INTO faction_uniform_options (faction_id, rank_level, skin_id)
SELECT faction_id, rank_level, skin_id
FROM faction_uniforms
WHERE skin_id BETWEEN 0 AND 311;

SELECT faction_id, rank_level, COUNT(*) AS skin_options
FROM faction_uniform_options
GROUP BY faction_id, rank_level
ORDER BY faction_id, rank_level;
