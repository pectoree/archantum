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
```

At startup, `OnGameModeInit` reads these values using `GetServerVarAsString`. If any value is missing, the gamemode requests a server shutdown instead of attempting a connection with empty credentials.

Both the primary `g_SQL` handle and the dedicated `g_FishSQL` handle use these runtime values. No credential value is printed to logs.

Do not merge or deploy this branch until the password has been rotated and all four keys are present in the live `server.cfg`.
