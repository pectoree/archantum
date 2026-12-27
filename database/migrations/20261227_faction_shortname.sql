-- Faction-specific short label used by /gov, /d, and /m.
ALTER TABLE factions
    ADD COLUMN IF NOT EXISTS shortname VARCHAR(16) NOT NULL DEFAULT '' AFTER name;

UPDATE factions
SET shortname = CASE id
    WHEN 1 THEN 'SAPD'
    WHEN 2 THEN 'SAGS'
    WHEN 3 THEN 'SAMD'
    WHEN 4 THEN 'SANA'
    WHEN 5 THEN 'SACF'
    ELSE shortname
END
WHERE shortname = '';

SHOW COLUMNS FROM factions LIKE 'shortname';
