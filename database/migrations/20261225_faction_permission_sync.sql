-- Keep new faction/rank records compatible with custom permission tiers.
-- Run after 20261225_faction_rework.sql.
DELIMITER $$
DROP PROCEDURE IF EXISTS Faction_SyncRankTiers$$
CREATE PROCEDURE Faction_SyncRankTiers(
    IN p_faction INT UNSIGNED,
    IN p_rank SMALLINT UNSIGNED
)
BEGIN
    INSERT IGNORE INTO faction_permission_tiers(faction_id,tier_name,sort_order)
    SELECT faction_id,CONCAT('Rank ',rank_level),rank_level
    FROM faction_ranks
    WHERE faction_id=p_faction AND (p_rank=0 OR rank_level=p_rank);

    UPDATE faction_ranks r
    JOIN faction_permission_tiers t
      ON t.faction_id=r.faction_id
     AND t.tier_name=CONCAT('Rank ',r.rank_level)
    SET r.permission_tier_id=t.id
    WHERE r.faction_id=p_faction
      AND (p_rank=0 OR r.rank_level=p_rank)
      AND r.permission_tier_id IS NULL;

    INSERT IGNORE INTO faction_tier_permissions(tier_id,permission_key,permission_state)
    SELECT r.permission_tier_id,p.permission_key,IF(p.allowed=1,1,-1)
    FROM faction_ranks r
    JOIN faction_permissions p
      ON p.faction_id=r.faction_id AND p.rank_level=r.rank_level
    WHERE r.faction_id=p_faction
      AND (p_rank=0 OR r.rank_level=p_rank)
      AND r.permission_tier_id IS NOT NULL;
END$$
DELIMITER ;

-- Verify all faction ranks have a tier.
SELECT faction_id,COUNT(*) AS ranks_without_tier
FROM faction_ranks
WHERE permission_tier_id IS NULL
GROUP BY faction_id;
