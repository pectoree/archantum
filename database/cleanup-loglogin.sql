-- One-time cleanup for legacy plaintext login history.
-- Run this against the live Archantum database after deploying the password-redaction build.
UPDATE `loglogin`
SET `password` = 'REDACTED'
WHERE `password` <> 'REDACTED';
