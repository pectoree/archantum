-- Clean two invalid legacy faction points confirmed by live DB audit.
-- Target: MariaDB 10.11+
-- Safe scope: faction_id=1 only; preserve faction_logs and all valid points.
-- Review the preflight SELECT before applying this migration.

SELECT id, faction_id, point_type, point_code,
       posx, posy, posz, posa, world, interior
FROM faction_points
WHERE id IN (8, 13)
ORDER BY id;

START TRANSACTION;

-- ID 8: obsolete "type" point at the former SFPD truck-license location.
-- FactionCore_LoadPoints() does not load point_type='type'.
DELETE FROM faction_points
WHERE id = 8
  AND faction_id = 1
  AND point_type = 'type'
  AND point_code = 0
  AND ABS(posx - 247.114) < 0.01
  AND ABS(posy - 118.536) < 0.01
  AND ABS(posz - 1003.24) < 0.01
  AND world = 1500000001
  AND interior = 10
LIMIT 1;
SET @removed_legacy_type_point = ROW_COUNT();

-- ID 13: misspelled duplicate of the valid management point ID 10.
-- The valid management point is retained; this row is not loaded by the point loader.
DELETE FROM faction_points
WHERE id = 13
  AND faction_id = 1
  AND point_type = 'managemen'
  AND point_code = 0
  AND ABS(posx - 222.779) < 0.01
  AND ABS(posy - 109.18) < 0.01
  AND ABS(posz - 1003.22) < 0.01
  AND world = 1500000001
  AND interior = 10
LIMIT 1;
SET @removed_misspelled_management_point = ROW_COUNT();

-- Expected result when the live rows still match the audit:
-- removed_legacy_type_point = 1
-- removed_misspelled_management_point = 1
-- If either value is 0, its row did not match the audited record and was left untouched.
SELECT
    @removed_legacy_type_point AS removed_id_8,
    @removed_misspelled_management_point AS removed_id_13;

-- Historical faction_logs entries are intentionally preserved.
COMMIT;

-- Post-check: only valid point types should remain for these IDs.
SELECT id, faction_id, point_type, point_code, world, interior
FROM faction_points
WHERE id IN (8, 10, 13, 15)
ORDER BY id;
