-- Faction TYPE point access migration.
-- Legacy locker type 6 represented VIP; -1 is now the dedicated VIP sentinel.
-- This frees faction ID 6 and all later dynamic faction IDs for locker ownership.
USE s9_vedusa;
UPDATE lockers SET type = -1 WHERE type = 6;
