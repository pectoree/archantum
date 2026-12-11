-- =============================================================================
-- Archantum Roleplay - Faction Locker Uniforms
-- Draft additive migration. NOT executed against any live database.
-- Run after the Faction Core schema migration has created factions.faction_id.
-- =============================================================================

USE `s9_vedusa`;

CREATE TABLE IF NOT EXISTS `faction_uniforms` (
    `uniform_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `faction_id` TINYINT UNSIGNED NOT NULL,
    `skin_id` SMALLINT UNSIGNED NOT NULL,
    `label` VARCHAR(32) NOT NULL DEFAULT '',
    `sort_order` SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`uniform_id`),
    UNIQUE KEY `uq_faction_uniform_skin` (`faction_id`, `skin_id`),
    KEY `idx_faction_uniform_order` (`faction_id`, `sort_order`, `uniform_id`),
    CONSTRAINT `fk_faction_uniforms_faction`
        FOREIGN KEY (`faction_id`) REFERENCES `factions` (`faction_id`)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Verification
SELECT `faction_id`, COUNT(*) AS `uniform_count`
FROM `faction_uniforms`
GROUP BY `faction_id`
ORDER BY `faction_id`;
