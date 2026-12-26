-- Persistent player certificates issued by administrators.
-- Apply before using /givecert and /mycert.
CREATE TABLE IF NOT EXISTS player_certificates
(
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    player_id INT UNSIGNED NOT NULL,
    certificate_code VARCHAR(32) NOT NULL,
    expires_at INT UNSIGNED NOT NULL DEFAULT 0,
    issued_by INT UNSIGNED NOT NULL DEFAULT 0,
    issued_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_player_certificate (player_id, certificate_code),
    KEY idx_player_certificate_expiry (player_id, expires_at),
    KEY idx_certificate_issuer (issued_by)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Verification
SHOW TABLES LIKE 'player_certificates';
