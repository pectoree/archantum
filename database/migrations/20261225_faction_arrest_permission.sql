-- Faction Arrest Point permission.
-- Run after 20261225_faction_rework.sql and 20261225_faction_permission_sync.sql.
-- Keeps existing SAPD arrest access while making it configurable in Permission Tiers.

INSERT IGNORE INTO faction_permissions (faction_id, rank_level, permission_key, allowed)
SELECT r.faction_id, r.rank_level, 'arrest.use', 1
FROM faction_ranks r
JOIN factions f ON f.id = r.faction_id
WHERE f.is_active = 1 AND f.type = 'PD';

INSERT IGNORE INTO faction_tier_permissions (tier_id, permission_key, permission_state)
SELECT DISTINCT r.permission_tier_id, 'arrest.use', 1
FROM faction_ranks r
JOIN factions f ON f.id = r.faction_id
WHERE f.is_active = 1
  AND f.type = 'PD'
  AND r.permission_tier_id IS NOT NULL;

-- Verification: all active PD ranks should resolve to allowed=1 unless later customized.
SELECT r.faction_id, r.rank_level, r.permission_tier_id,
       Faction_HasPermission(r.faction_id, r.rank_level, 'arrest.use') AS arrest_allowed
FROM faction_ranks r
JOIN factions f ON f.id = r.faction_id
WHERE f.is_active = 1 AND f.type = 'PD'
ORDER BY r.faction_id, r.rank_level;
