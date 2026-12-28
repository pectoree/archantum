# Database credentials (server.cfg)

The gamemode no longer keeps database credentials in Pawn source.

Before merging this branch or compiling it for production:

1. Rotate the database user's password in the database panel. Treat the previously committed password as compromised.
2. Add the following keys to the real hosting `server.cfg`. Replace every placeholder locally; never commit the real values.
3. Keep `server.cfg` out of Git and out of source-mirror exports.

```ini
rp_mysql_host CHANGE_ME
rp_mysql_user CHANGE_ME
rp_mysql_password CHANGE_ME
rp_mysql_database CHANGE_ME
rp_mysql_port 3306
```

The `rp_mysql_port` key is optional. When omitted or empty, the gamemode uses port `3306`; set another numeric port only when the database provider specifies one. The port is validated in the range 1–65535 and applied to both MySQL connections through the plugin's `SERVER_PORT` option.

At startup, `OnGameModeInit` reads these values using `GetServerVarAsString`. If any value is missing, the gamemode requests a server shutdown instead of attempting a connection with empty credentials.

Both the primary `g_SQL` handle and the dedicated `g_FishSQL` handle use these runtime values. No credential value is printed to logs.

## Login credential log cleanup

The login flow must never print or persist a submitted password. Successful login records now store the fixed marker `REDACTED` in the legacy `loglogin.password` column. The SQL dump has the same historical values redacted. After deploying this code, run the following once against the live database to remove previously stored plaintext values:

```sql
UPDATE `loglogin` SET `password` = 'REDACTED' WHERE `password` <> 'REDACTED';
```

Also rotate affected UCP passwords. The same one-time statement is provided in `database/cleanup-loglogin.sql` for phpMyAdmin or another SQL client. This cleans the live log table only; review and securely remove old database exports and backups that may contain the prior values.

Do not merge or deploy this branch until the password has been rotated and all four keys are present in the live `server.cfg`.
