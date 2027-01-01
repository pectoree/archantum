CREATE TABLE IF NOT EXISTS arch_faction_inbox (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  owner_id INT NOT NULL,
  owner_name VARCHAR(48) NOT NULL,
  phone_number BIGINT NOT NULL,
  faction_id INT NOT NULL,
  kind ENUM('report','ask') NOT NULL,
  body VARCHAR(300) NOT NULL,
  status TINYINT NOT NULL DEFAULT 0,
  reply VARCHAR(300) NULL,
  replied_by VARCHAR(48) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  replied_at TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id),
  KEY idx_faction_status (faction_id,status,created_at),
  KEY idx_owner (owner_id,created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
