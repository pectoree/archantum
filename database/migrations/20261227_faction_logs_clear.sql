-- Add logs.clear without changing existing explicit rank permissions.
INSERT IGNORE INTO faction_permissions
    (faction_id, rank_level, permission_key, allowed)
SELECT
    r.faction_id,
    r.rank_level,
    'logs.clear',
    CASE
        WHEN r.rank_level = (
            SELECT MAX(r2.rank_level)
            FROM faction_ranks r2
            WHERE r2.faction_id = r.faction_id
        ) THEN 1
        ELSE 0
    END
FROM faction_ranks r
JOIN factions f ON f.id = r.faction_id AND f.is_active = 1;

SELECT r.faction_id, r.rank_level, p.allowed
FROM faction_ranks r
JOIN factions f ON f.id = r.faction_id AND f.is_active = 1
LEFT JOIN faction_permissions p
    ON p.faction_id = r.faction_id
   AND p.rank_level = r.rank_level
   AND p.permission_key = 'logs.clear'
ORDER BY r.faction_id, r.rank_level;
