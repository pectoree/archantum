-- Backfill faction permissions for ranks created before the dynamic faction system.
-- MariaDB 10.11 compatible. Existing explicit permissions are preserved.
-- Take a full database backup before running.

INSERT IGNORE INTO faction_permissions
    (faction_id, rank_level, permission_key, allowed)
SELECT
    r.faction_id,
    r.rank_level,
    p.permission_key,
    CASE
        WHEN p.permission_key IN (
            'service.staff',
            'locker.access',
            'locker.duty',
            'locker.weapon',
            'locker.uniform',
            'locker.armor',
            'locker.medical',
            'locker.items',
            'vehicle.access',
            'vehicle.repair'
        ) THEN 1
        WHEN r.rank_level >= 10 THEN 1
        ELSE 0
    END AS allowed
FROM faction_ranks r
JOIN factions f ON f.id = r.faction_id AND f.is_active = 1
CROSS JOIN (
    SELECT 'management.access' AS permission_key
    UNION ALL SELECT 'member.manage'
    UNION ALL SELECT 'finance.manage'
    UNION ALL SELECT 'rank.manage'
    UNION ALL SELECT 'logs.view'
    UNION ALL SELECT 'service.manage'
    UNION ALL SELECT 'service.staff'
    UNION ALL SELECT 'locker.manage'
    UNION ALL SELECT 'locker.access'
    UNION ALL SELECT 'locker.duty'
    UNION ALL SELECT 'locker.weapon'
    UNION ALL SELECT 'locker.uniform'
    UNION ALL SELECT 'locker.armor'
    UNION ALL SELECT 'locker.medical'
    UNION ALL SELECT 'locker.items'
    UNION ALL SELECT 'vehicle.manage'
    UNION ALL SELECT 'vehicle.access'
    UNION ALL SELECT 'vehicle.repair'
) p;

-- Check that every active rank now has the expected permission rows.
SELECT r.faction_id, r.rank_level, COUNT(p.id) AS permission_count
FROM faction_ranks r
JOIN factions f ON f.id = r.faction_id AND f.is_active = 1
LEFT JOIN faction_permissions p
    ON p.faction_id = r.faction_id
   AND p.rank_level = r.rank_level
GROUP BY r.faction_id, r.rank_level
ORDER BY r.faction_id, r.rank_level;
