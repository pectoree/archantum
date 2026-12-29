-- Remove the legacy plaintext password field from login audit records.
-- Apply this after deploying the gamemode change that no longer inserts passwords.
ALTER TABLE `loglogin`
    DROP COLUMN `password`;
