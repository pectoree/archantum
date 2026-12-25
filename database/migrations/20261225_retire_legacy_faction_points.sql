-- Retire old faction locker and vehicle spawn-point data.
-- Preserve VIP Locker (type=6). Back up legacy faction-only data first.
-- MariaDB 10.11 compatible. Apply with the server stopped after taking a full backup.

CREATE TABLE IF NOT EXISTS lockers_faction_legacy_backup LIKE lockers;
CREATE TABLE IF NOT EXISTS faction_vehpoint_legacy_backup LIKE faction_vehpoint;

START TRANSACTION;

INSERT IGNORE INTO lockers_faction_legacy_backup
SELECT * FROM lockers WHERE type BETWEEN 1 AND 5;

INSERT IGNORE INTO faction_vehpoint_legacy_backup
SELECT * FROM faction_vehpoint;

DELETE FROM lockers WHERE type BETWEEN 1 AND 5;
DELETE FROM faction_vehpoint;

COMMIT;

-- Post-checks:
SELECT type, COUNT(*) AS total FROM lockers GROUP BY type;
SELECT COUNT(*) AS old_faction_vehicle_points FROM faction_vehpoint;
SELECT COUNT(*) AS backed_up_legacy_lockers FROM lockers_faction_legacy_backup;
SELECT COUNT(*) AS backed_up_legacy_vehicle_points FROM faction_vehpoint_legacy_backup;
