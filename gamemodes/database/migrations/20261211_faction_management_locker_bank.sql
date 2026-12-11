-- Archantum Faction Management Locker + Bank
-- Additive migration. Review and back up before running manually.
-- This file has NOT been executed against a live database.

USE `s9_vedusa`;

CREATE TABLE IF NOT EXISTS `faction_locker_settings` (
    `point_id` BIGINT UNSIGNED NOT NULL,
    `take_enabled` TINYINT(1) NOT NULL DEFAULT 1,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`point_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- The old Bank / Management Point is now the same physical Point as
-- Management Locker. No point rows or item rows are deleted.
UPDATE `faction_points`
SET `point_type` = 'LOCKER_MANAGEMENT'
WHERE `point_type` = 'BANK_MANAGEMENT';

-- Keep the oldest canonical Locker Point enabled when legacy data contains
-- duplicates. Extra rows are retained but disabled for administrator review.
UPDATE `faction_points` AS p
INNER JOIN (
    SELECT `faction_id`, `point_type`, MIN(`point_id`) AS `keep_point_id`
    FROM `faction_points`
    WHERE `point_type` IN ('LOCKER', 'LOCKER_MANAGEMENT')
    GROUP BY `faction_id`, `point_type`
    HAVING COUNT(*) > 1
) AS duplicates
    ON duplicates.`faction_id` = p.`faction_id`
   AND duplicates.`point_type` = p.`point_type`
SET p.`enabled` = 0
WHERE p.`point_id` <> duplicates.`keep_point_id`;

-- Enforce at most one enabled Locker of each type per faction at the database
-- level, including when two administrators create a Point concurrently.
ALTER TABLE `faction_points`
    ADD COLUMN `active_locker_key` VARCHAR(64)
        GENERATED ALWAYS AS (
            CASE
                WHEN `enabled` = 1 AND `point_type` IN ('LOCKER', 'LOCKER_MANAGEMENT')
                THEN CONCAT(`faction_id`, ':', `point_type`)
                ELSE NULL
            END
        ) STORED,
    ADD UNIQUE KEY `uq_faction_active_locker_point` (`active_locker_key`);

INSERT IGNORE INTO `faction_locker_settings` (`point_id`, `take_enabled`)
SELECT `point_id`, 1
FROM `faction_points`
WHERE `point_type` = 'LOCKER_MANAGEMENT';

-- Management Locker items are free. Keep the legacy price column for schema
-- compatibility, but normalize all rows attached to this Point type to zero.
UPDATE `faction_point_items` AS i
INNER JOIN `faction_points` AS p ON p.`point_id` = i.`point_id`
SET i.`price` = 0
WHERE p.`point_type` = 'LOCKER_MANAGEMENT';

-- Verification
SELECT `faction_id`, `point_type`, COUNT(*) AS `point_rows`,
       SUM(`enabled` = 1) AS `enabled_points`
FROM `faction_points`
WHERE `point_type` IN ('LOCKER', 'LOCKER_MANAGEMENT')
GROUP BY `faction_id`, `point_type`
ORDER BY `faction_id`, `point_type`;

SELECT p.`faction_id`, p.`point_id`, s.`take_enabled`
FROM `faction_points` AS p
LEFT JOIN `faction_locker_settings` AS s ON s.`point_id` = p.`point_id`
WHERE p.`point_type` = 'LOCKER_MANAGEMENT'
ORDER BY p.`faction_id`;
