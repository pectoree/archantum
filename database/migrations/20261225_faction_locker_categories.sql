-- Ensure every active faction has configurable Locker take categories.
-- Existing category toggles are preserved; only missing rows are initialized.
INSERT IGNORE INTO faction_locker_access (faction_id, category_key, enabled)
SELECT f.id, c.category_key,
       CASE
           WHEN c.category_key = 'ITEMS' THEN 1
           WHEN c.category_key IN ('WEAPONS', 'ARMOR') AND f.type = 'PD' THEN 1
           WHEN c.category_key = 'MEDICAL' AND f.type = 'MD' THEN 1
           ELSE 0
       END
FROM factions f
CROSS JOIN (
    SELECT 'ITEMS' AS category_key
    UNION ALL SELECT 'WEAPONS'
    UNION ALL SELECT 'ARMOR'
    UNION ALL SELECT 'MEDICAL'
) c
WHERE f.is_active = 1;

-- Verify category availability by faction.
SELECT f.id AS faction_id, f.type, a.category_key, a.enabled
FROM factions f
JOIN faction_locker_access a ON a.faction_id = f.id
WHERE f.is_active = 1
ORDER BY f.id, FIELD(a.category_key, 'ITEMS', 'WEAPONS', 'ARMOR', 'MEDICAL');
