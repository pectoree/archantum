// Archantum Fish Center - multiple persistent public locations.
#define FISH_CENTER_PLAYER_CAPACITY (5000)
#define MAX_FISH_CENTERS 500

new FishCenterPendingId[MAX_PLAYERS];
new FishCenterPendingCenterId[MAX_PLAYERS];
new FishCenterPendingWeight[MAX_PLAYERS];
new FishCenterPendingName[MAX_PLAYERS][MAX_PLAYER_NAME];
new FishCenterPendingPlayerDbId[MAX_PLAYERS];
new FishCenterPageIds[MAX_PLAYERS][10];
new FishCenterPage[MAX_PLAYERS];
new PlayerText:FishCenterAdminTD[MAX_PLAYERS][10];
new bool:FishCenterAdminTDActive[MAX_PLAYERS][10];
new FishCenterAdminCenterId[MAX_PLAYERS][6];
new FishCenterAdminPage[MAX_PLAYERS];
new FishCenterAdminRowCount[MAX_PLAYERS];
new FishCenterAdminSelectedId[MAX_PLAYERS];
new bool:FishCenterAdminDetailView[MAX_PLAYERS];
new FishCenterAdminRequestToken[MAX_PLAYERS];
new FishCenterWithdrawRequestToken[MAX_PLAYERS];
new FishCenterWithdrawDialogToken[MAX_PLAYERS];
new FishCenterWithdrawDialogDbId[MAX_PLAYERS];
new FishCenterWithdrawDlgCenter[MAX_PLAYERS];
new FishCenterInfoRequestToken[MAX_PLAYERS];
new FishCenterGPSRequestToken[MAX_PLAYERS];
new FishCenterGPSDialogToken[MAX_PLAYERS];
new FishCenterGPSDialogDbId[MAX_PLAYERS];
new FishCenterGPSPageCount[MAX_PLAYERS];
new bool:FishCenterGPSHasNext[MAX_PLAYERS];
new FishCenterAdminMutationToken[MAX_PLAYERS];

new FishCenterMenuCenterId[MAX_PLAYERS];
new FishCenterCreateMaxPlayers[MAX_PLAYERS];
new Float:FishCenterCreateX[MAX_PLAYERS];
new Float:FishCenterCreateY[MAX_PLAYERS];
new Float:FishCenterCreateZ[MAX_PLAYERS];
new FishCenterCreateInterior[MAX_PLAYERS];
new FishCenterCreateWorld[MAX_PLAYERS];
new bool:FishCenterCreateBusy;
new FishCenterCreatePlayer = INVALID_PLAYER_ID;
new FishCenterCreatePlayerDbId;
new FishCenterWithdrawIds[MAX_PLAYERS][20];
new FishCenterWithdrawSpecies[MAX_PLAYERS][20][32];
new FishCenterWithdrawQuantity[MAX_PLAYERS][20];
new FishCenterWithdrawWeight[MAX_PLAYERS][20];
new FishCenterWithdrawPage[MAX_PLAYERS];
new FishCenterWithdrawRowType[MAX_PLAYERS][20];
new FishCenterPendingSpecies[MAX_PLAYERS][32];
new FishCenterPendingQuantity[MAX_PLAYERS];
new FishCenterPendingTakeQuantity[MAX_PLAYERS];
new FishCenterPendingTakeWeight[MAX_PLAYERS];
new FishCenterPendingPlayerWeight[MAX_PLAYERS];
new Float:FishCenterPosX[MAX_FISH_CENTERS];
new Float:FishCenterPosY[MAX_FISH_CENTERS];
new Float:FishCenterPosZ[MAX_FISH_CENTERS];
new FishCenterInterior[MAX_FISH_CENTERS];
new FishCenterWorld[MAX_FISH_CENTERS];

new FishCenterIds[MAX_FISH_CENTERS];
new FishCenterMaxPlayers[MAX_FISH_CENTERS];
new STREAMER_TAG_PICKUP:FishCenterPickup[MAX_FISH_CENTERS];
new STREAMER_TAG_3D_TEXT_LABEL:FishCenterLabel[MAX_FISH_CENTERS];
new FishCenterLoadedCount;

stock FishCenter_LoadPoint()
{
    if(!mysql_tquery(g_SQL, "SELECT id, maxplayer, capacity_kg, pos_x, pos_y, pos_z, interior, virtual_world FROM fish_centers ORDER BY id ASC", "FishCenter_OnPointLoaded"))
    {
        printf("[FISH CENTER] Failed to enqueue location reload.");
        return 0;
    }
    return 1;
}

forward FishCenter_OnPointLoaded();
public FishCenter_OnPointLoaded()
{
    if(mysql_errno(g_SQL) != 0)
    {
        printf("[FISH CENTER] Location reload failed: mysql_errno=%d. Existing pickups retained.", mysql_errno(g_SQL));
        return 1;
    }
    for(new i = 0; i < FishCenterLoadedCount; i++)
    {
        if(IsValidDynamicPickup(FishCenterPickup[i]))
            DestroyDynamicPickup(FishCenterPickup[i]);
        if(IsValidDynamic3DTextLabel(FishCenterLabel[i]))
            DestroyDynamic3DTextLabel(FishCenterLabel[i]);
        FishCenterPickup[i] = STREAMER_TAG_PICKUP:INVALID_STREAMER_ID;
        FishCenterLabel[i] = STREAMER_TAG_3D_TEXT_LABEL:INVALID_STREAMER_ID;
        FishCenterIds[i] = 0;
    }
    FishCenterLoadedCount = 0;

    new rows = cache_num_rows();
    for(new row = 0; row < rows && FishCenterLoadedCount < MAX_FISH_CENTERS; row++)
    {
        new slot = FishCenterLoadedCount;
        new capacity, interior, world;
        new Float:x, Float:y, Float:z;
        cache_get_value_name_int(row, "id", FishCenterIds[slot]);
        cache_get_value_name_int(row, "maxplayer", FishCenterMaxPlayers[slot]);
        cache_get_value_name_int(row, "capacity_kg", capacity);
        cache_get_value_name_float(row, "pos_x", x);
        cache_get_value_name_float(row, "pos_y", y);
        cache_get_value_name_float(row, "pos_z", z);
        cache_get_value_name_int(row, "interior", interior);
        cache_get_value_name_int(row, "virtual_world", world);
        FishCenterPosX[slot] = x;
        FishCenterPosY[slot] = y;
        FishCenterPosZ[slot] = z;
        FishCenterInterior[slot] = interior;
        FishCenterWorld[slot] = world;

        FishCenterPickup[slot] = CreateDynamicPickup(1239, 23, x, y, z, world, interior);
        new label[192];
        format(label, sizeof(label), "[FISH CENTER #%d]\\n{FFFFFF}Slot: {00FF00}%d pemain\\n{FFFFFF}Kapasitas: {00FF00}%d kg\\n{FFFFFF}Gunakan /fishcenter", FishCenterIds[slot], FishCenterMaxPlayers[slot], capacity);
        FishCenterLabel[slot] = CreateDynamic3DTextLabel(label, COLOR_YELLOW, x, y, z + 0.35, 12.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1, world, interior);
        FishCenterLoadedCount++;
    }
    if(rows > MAX_FISH_CENTERS)
        printf("[FISH CENTER] Warning: %d locations found; only first %d pickups loaded.", rows, MAX_FISH_CENTERS);
    return 1;
}

stock FishCenter_GetNearest(playerid)
{
    new nearest = -1;
    new Float:bestDistance = 3.0;
    for(new i = 0; i < FishCenterLoadedCount; i++)
    {
        if(FishCenterWorld[i] != GetPlayerVirtualWorld(playerid) ||
            FishCenterInterior[i] != GetPlayerInterior(playerid)) continue;
        new Float:distance = GetPlayerDistanceFromPoint(playerid,
            FishCenterPosX[i], FishCenterPosY[i], FishCenterPosZ[i]);
        if(distance <= bestDistance)
        {
            bestDistance = distance;
            nearest = i;
        }
    }
    return nearest;
}

stock FishCenter_IsAt(playerid, centerid)
{
    new slot = FishCenter_GetNearest(playerid);
    return (slot >= 0 && FishCenterIds[slot] == centerid);
}

stock FishCenter_ShowInfo(playerid, centerid)
{
    new playerdbid = pData[playerid][pID];
    if(playerdbid < 1 || centerid < 1) return Error(playerid, "Data pemain atau Fish Center tidak valid.");
    FishCenterInfoRequestToken[playerid]++;
    new requestToken = FishCenterInfoRequestToken[playerid];
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT c.capacity_kg, c.maxplayer, COALESCE(SUM(d.total_weight),0) AS used_kg, COUNT(DISTINCT d.player_id) AS player_count, COUNT(d.id) AS deposit_count, MIN(d.expires_at - UNIX_TIMESTAMP()) AS next_expiry_seconds FROM fish_centers c LEFT JOIN fish_center_deposits d ON d.center_id=c.id AND d.expires_at>UNIX_TIMESTAMP() WHERE c.id=%d GROUP BY c.id",
        centerid);
    if(!mysql_tquery(g_SQL, query, "FishCenter_OnInfo", "dddd", playerid, centerid, playerdbid, requestToken))
        return Error(playerid, "Gagal memuat informasi Fish Center. Coba kembali.");
    return 1;
}

stock FishCenter_ShowWithdrawList(playerid, centerid, page)
{
    if(!FishCenter_IsAt(playerid, centerid))
        return Error(playerid, "Kamu harus tetap berada di titik Fish Center yang sama untuk membuka Withdraw.");
    if(page < 0) page = 0;
    new playerdbid = pData[playerid][pID];
    if(playerdbid < 1) return Error(playerid, "Data karakter tidak valid.");
    FishCenterWithdrawRequestToken[playerid]++;
    new requestToken = FishCenterWithdrawRequestToken[playerid];
    for(new i = 0; i < 20; i++)
    {
        FishCenterWithdrawIds[playerid][i] = 0;
        FishCenterWithdrawSpecies[playerid][i][0] = EOS;
        FishCenterWithdrawQuantity[playerid][i] = 0;
        FishCenterWithdrawWeight[playerid][i] = 0;
    }
    FishCenterWithdrawDialogToken[playerid] = 0;
    FishCenterWithdrawDialogDbId[playerid] = 0;
    FishCenterWithdrawDlgCenter[playerid] = 0;
    FishCenterWithdrawPage[playerid] = page;
    for(new i = 0; i < 20; i++) FishCenterWithdrawRowType[playerid][i] = 0;
    new query[448];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT d.id, i.species_key, i.quantity, i.total_weight, (d.expires_at-UNIX_TIMESTAMP()) AS remaining_seconds FROM fish_center_deposits d INNER JOIN fish_center_deposit_items i ON i.deposit_id=d.id WHERE d.center_id=%d AND d.player_id=%d AND d.expires_at>UNIX_TIMESTAMP() ORDER BY d.expires_at ASC, i.species_key ASC LIMIT 19 OFFSET %d",
        centerid, playerdbid, page * 18);
    if(!mysql_tquery(g_SQL, query, "FishCenter_OnWithdrawList", "ddddd", playerid, centerid, playerdbid, requestToken, page))
    {
        FishCenterWithdrawRequestToken[playerid]++;
        return Error(playerid, "Gagal memuat daftar deposit Fish Center. Coba kembali.");
    }
    return 1;
}

forward FishCenter_OnWithdrawList(playerid, centerid, playerdbid, requestToken, page);
public FishCenter_OnWithdrawList(playerid, centerid, playerdbid, requestToken, page)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid ||
        requestToken != FishCenterWithdrawRequestToken[playerid]) return 1;
    if(mysql_errno(g_SQL) != 0)
    {
        printf("[FISH CENTER] Withdraw list query failed: player=%d mysql_errno=%d.", playerid, mysql_errno(g_SQL));
        return Error(playerid, "Gagal membaca daftar deposit Fish Center.");
    }
    new rows = cache_num_rows(), text[1600], line[160];
    if(!rows)
    {
        if(page > 0) return FishCenter_ShowWithdrawList(playerid, centerid, page - 1);
        return Error(playerid, "Tidak ada deposit aktif milikmu di Fish Center ini.");
    }
    strcat(text, "Fish Name\tQuantity\tWeight\tTime Left\n");
    new displayRow = 0;
    if(page > 0)
    {
        strcat(text, "< Halaman sebelumnya\t\t\t\n");
        FishCenterWithdrawRowType[playerid][displayRow++] = 1;
    }
    new itemRows = rows < 18 ? rows : 18;
    for(new row = 0; row < itemRows; row++)
    {
        new depositid, quantity, weight, seconds;
        cache_get_value_name_int(row, "id", depositid);
        cache_get_value_name(row, "species_key", FishCenterWithdrawSpecies[playerid][displayRow]);
        cache_get_value_name_int(row, "quantity", quantity);
        cache_get_value_name_int(row, "total_weight", weight);
        cache_get_value_name_int(row, "remaining_seconds", seconds);
        FishCenterWithdrawIds[playerid][displayRow] = depositid;
        FishCenterWithdrawQuantity[playerid][displayRow] = quantity;
        FishCenterWithdrawWeight[playerid][displayRow] = weight;
        FishCenterWithdrawRowType[playerid][displayRow] = 2;
        new displaySpecies[24];
        Fish_GetSpeciesDisplayName(FishCenterWithdrawSpecies[playerid][displayRow], displaySpecies, sizeof(displaySpecies));
        format(line, sizeof(line), "%s\t%d fish\t%d kg\t%d h %d m\n",
            displaySpecies, quantity, weight, seconds/3600, (seconds%3600)/60);
        strcat(text, line);
        displayRow++;
    }
    if(rows > 18)
    {
        strcat(text, "> Halaman berikutnya\t\t\t\n");
        FishCenterWithdrawRowType[playerid][displayRow] = 3;
    }
    FishCenterWithdrawDialogToken[playerid] = requestToken;
    FishCenterWithdrawDialogDbId[playerid] = playerdbid;
    FishCenterWithdrawDlgCenter[playerid] = centerid;
    ShowPlayerDialog(playerid, 0x7F36, DIALOG_STYLE_TABLIST_HEADERS,
        "Fish Center - Pilih Ikan", text, "Ambil", "Kembali");
    return 1;
}

stock FishCenter_PlayerHasStock(playerid)
{
    for(new i = 0; i < 10; i++)
        if(FishPlayerQuantity[playerid][i] > 0 && FishPlayerWeight[playerid][i] > 0) return 1;
    return 0;
}

stock FishCenter_GetPlayerWeight(playerid)
{
    new total;
    for(new i = 0; i < 10; i++) total += FishPlayerWeight[playerid][i];
    return total;
}

forward FishCenter_CleanupExpired();
public FishCenter_CleanupExpired()
{
    // Delete parent and child rows in one statement to avoid a race between
    // asynchronous queries. UNIX_TIMESTAMP advances while owners are offline.
    if(!mysql_tquery(g_SQL,
        "DELETE d, i FROM fish_center_deposits AS d LEFT JOIN fish_center_deposit_items AS i ON i.deposit_id = d.id WHERE d.expires_at <= UNIX_TIMESTAMP()",
        "FishCenter_OnCleanupExpired"))
    {
        print("[FISH CENTER] Failed to enqueue expired deposit cleanup.");
    }
    return 1;
}

forward FishCenter_OnCleanupExpired();
public FishCenter_OnCleanupExpired()
{
    if(mysql_errno(g_SQL) != 0)
        printf("[FISH CENTER] Expired deposit cleanup failed: mysql_errno=%d.", mysql_errno(g_SQL));
    return 1;
}

hook OnGameModeInit()
{
    FishRadar_ResetBlocks();
    SetTimer("FishRadar_Update", 1000, true);
    SetTimer("FishRadar_AppBroadcast", 1800000, true);
    SetTimer("FishCenter_CleanupExpired", 60000, true);
    return 1;
}

CMD:createfc(playerid, params[])
{
    if(pData[playerid][pAdmin] < 5) return PermissionError(playerid);
    new maxplayer, Float:x, Float:y, Float:z;
    if(sscanf(params, "d", maxplayer)) return Usage(playerid, "/createfc [maxplayer]");
    if(maxplayer < 1 || maxplayer > 1000)
        return Error(playerid, "Maxplayer harus antara 1 sampai 1000.");

    if(FishCenterCreateBusy) return Error(playerid, "Pembuatan Fish Center lain sedang diproses.");
    FishCenterCreateBusy = true;
    FishCenterCreatePlayer = playerid;
    FishCenterCreatePlayerDbId = pData[playerid][pID];
    FishCenterCreateMaxPlayers[playerid] = maxplayer;
    GetPlayerPos(playerid, x, y, z);
    FishCenterCreateX[playerid] = x;
    FishCenterCreateY[playerid] = y;
    FishCenterCreateZ[playerid] = z;
    FishCenterCreateInterior[playerid] = GetPlayerInterior(playerid);
    FishCenterCreateWorld[playerid] = GetPlayerVirtualWorld(playerid);
    if(!mysql_tquery(g_SQL, "SELECT id FROM fish_centers ORDER BY id ASC", "FishCenter_OnCreateIdScan", "dd", playerid, FishCenterCreatePlayerDbId))
    {
        FishCenterCreateBusy = false;
        FishCenterCreatePlayer = INVALID_PLAYER_ID;
        FishCenterCreatePlayerDbId = 0;
        return Error(playerid, "Gagal memulai pembuatan Fish Center. Coba kembali.");
    }
    return 1;
}

forward FishCenter_OnCreateIdScan(playerid, playerdbid);
public FishCenter_OnCreateIdScan(playerid, playerdbid)
{
    if(!FishCenterCreateBusy || FishCenterCreatePlayer != playerid ||
        FishCenterCreatePlayerDbId != playerdbid) return 1;
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid)
    {
        FishCenterCreateBusy = false;
        FishCenterCreatePlayer = INVALID_PLAYER_ID;
        FishCenterCreatePlayerDbId = 0;
        return 1;
    }
    if(mysql_errno(g_SQL) != 0)
    {
        printf("[FISH CENTER] ID scan failed: player=%d mysql_errno=%d.", playerid, mysql_errno(g_SQL));
        FishCenterCreateBusy = false;
        FishCenterCreatePlayer = INVALID_PLAYER_ID;
        FishCenterCreatePlayerDbId = 0;
        return Error(playerid, "Gagal membaca ID Fish Center dari database.");
    }
    new nextid = 1, existing;
    for(new row = 0; row < cache_num_rows(); row++)
    {
        cache_get_value_name_int(row, "id", existing);
        if(existing == nextid) nextid++;
        else if(existing > nextid) break;
    }
    new maxplayer = FishCenterCreateMaxPlayers[playerid];
    new capacity = maxplayer * FISH_CENTER_PLAYER_CAPACITY;
    new query[512];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO fish_centers (id, maxplayer, capacity_kg, pos_x, pos_y, pos_z, interior, virtual_world, created_by, created_at, updated_at) VALUES (%d, %d, %d, %f, %f, %f, %d, %d, '%e', UNIX_TIMESTAMP(), UNIX_TIMESTAMP())",
        nextid, maxplayer, capacity, FishCenterCreateX[playerid], FishCenterCreateY[playerid],
        FishCenterCreateZ[playerid], FishCenterCreateInterior[playerid], FishCenterCreateWorld[playerid], pData[playerid][pName]);
    if(!mysql_tquery(g_SQL, query, "FishCenter_OnCreated", "ddddd", playerid, playerdbid, maxplayer, capacity, nextid))
    {
        FishCenterCreateBusy = false;
        FishCenterCreatePlayer = INVALID_PLAYER_ID;
        FishCenterCreatePlayerDbId = 0;
        return Error(playerid, "Gagal mengantre pembuatan Fish Center. Tidak ada perubahan database.");
    }
    return 1;
}

forward FishCenter_OnCreated(playerid, playerdbid, maxplayer, capacity, centerid);
public FishCenter_OnCreated(playerid, playerdbid, maxplayer, capacity, centerid)
{
    if(!FishCenterCreateBusy || FishCenterCreatePlayer != playerid ||
        FishCenterCreatePlayerDbId != playerdbid) return 1;
    FishCenterCreateBusy = false;
    FishCenterCreatePlayer = INVALID_PLAYER_ID;
    FishCenterCreatePlayerDbId = 0;
    if(mysql_errno(g_SQL) != 0)
    {
        printf("[FISH CENTER] Create failed: player=%d center=%d mysql_errno=%d.", playerid, centerid, mysql_errno(g_SQL));
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
            Error(playerid, "Pembuatan Fish Center gagal karena database mengalami error.");
        return 1;
    }
    if(cache_affected_rows() < 1)
    {
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
            Error(playerid, "Fish Center gagal dibuat. ID %d mungkin sedang digunakan.", centerid);
        return 1;
    }
    FishCenter_LoadPoint();
    if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
        SendClientMessageEx(playerid, COLOR_GREEN, "Fish Center #%d dibuat: %d slot pemain, kapasitas %d kg (%d kg per pemain).", centerid, maxplayer, capacity, FISH_CENTER_PLAYER_CAPACITY);
    return 1;
}

CMD:editfc(playerid, params[])
{
    if(pData[playerid][pAdmin] < 5) return PermissionError(playerid);
    new centerid, action[16], amount, query[384];
    if(sscanf(params, "ds[16]D(0)", centerid, action, amount))
        return Usage(playerid, "/editfc [id] [location|maxplayer] [jumlah]");
    if(centerid < 1) return Error(playerid, "ID Fish Center tidak valid.");

    if(!strcmp(action, "location", true))
    {
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE fish_centers SET pos_x=%f, pos_y=%f, pos_z=%f, interior=%d, virtual_world=%d, updated_at=UNIX_TIMESTAMP() WHERE id=%d",
            x, y, z, GetPlayerInterior(playerid), GetPlayerVirtualWorld(playerid), centerid);
        FishCenterAdminMutationToken[playerid]++;
        if(!mysql_tquery(g_SQL, query, "FishCenter_OnEdited", "dddd", playerid, centerid, pData[playerid][pID], FishCenterAdminMutationToken[playerid]))
            return Error(playerid, "Gagal mengantre perubahan Fish Center.");
    }
    else if(!strcmp(action, "maxplayer", true))
    {
        if(amount < 1 || amount > 1000)
            return Error(playerid, "Maxplayer harus antara 1 sampai 1000.");
        new capacity = amount * FISH_CENTER_PLAYER_CAPACITY;
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE fish_centers SET maxplayer=%d, capacity_kg=%d, updated_at=UNIX_TIMESTAMP() WHERE id=%d AND (SELECT COUNT(DISTINCT player_id) FROM fish_center_deposits WHERE center_id=%d AND expires_at>UNIX_TIMESTAMP())<=%d AND (SELECT COALESCE(SUM(total_weight),0) FROM fish_center_deposits WHERE center_id=%d AND expires_at>UNIX_TIMESTAMP())<=%d",
            amount, capacity, centerid, centerid, amount, centerid, capacity);
        FishCenterAdminMutationToken[playerid]++;
        if(!mysql_tquery(g_SQL, query, "FishCenter_OnEdited", "dddd", playerid, centerid, pData[playerid][pID], FishCenterAdminMutationToken[playerid]))
            return Error(playerid, "Gagal mengantre perubahan Fish Center.");
    }
    else return Usage(playerid, "/editfc [id] [location|maxplayer] [jumlah]");
    return 1;
}

forward FishCenter_OnEdited(playerid, centerid, playerdbid, requestToken);
public FishCenter_OnEdited(playerid, centerid, playerdbid, requestToken)
{
    new bool:notify = IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid &&
        pData[playerid][pAdmin] >= 5 && FishCenterAdminMutationToken[playerid] == requestToken;
    if(mysql_errno(g_SQL) != 0)
    {
        printf("[FISH CENTER] Edit failed: center=%d playerdbid=%d mysql_errno=%d.", centerid, playerdbid, mysql_errno(g_SQL));
        if(notify) Error(playerid, "Perubahan Fish Center gagal karena database mengalami error.");
        return 1;
    }
    if(cache_affected_rows() < 1)
    {
        if(notify) Error(playerid, "Fish Center tidak ditemukan atau tidak ada perubahan.");
        return 1;
    }
    FishCenter_LoadPoint();
    if(notify) SendClientMessageEx(playerid, COLOR_GREEN, "Data Fish Center #%d berhasil diperbarui.", centerid);
    return 1;
}

CMD:deletefc(playerid, params[])
{
    if(pData[playerid][pAdmin] < 5) return PermissionError(playerid);
    new centerid, query[256];
    if(sscanf(params, "d", centerid)) return Usage(playerid, "/deletefc [id]");
    if(centerid < 1) return Error(playerid, "ID Fish Center tidak valid.");
    mysql_format(g_SQL, query, sizeof(query),
        "DELETE FROM fish_centers WHERE id=%d AND NOT EXISTS (SELECT 1 FROM fish_center_deposits WHERE center_id=%d AND expires_at>UNIX_TIMESTAMP())",
        centerid, centerid);
    FishCenterAdminMutationToken[playerid]++;
    if(!mysql_tquery(g_SQL, query, "FishCenter_OnDeleted", "dddd", playerid, centerid, pData[playerid][pID], FishCenterAdminMutationToken[playerid]))
        return Error(playerid, "Gagal mengantre penghapusan Fish Center.");
    return 1;
}

forward FishCenter_OnDeleted(playerid, centerid, playerdbid, requestToken);
public FishCenter_OnDeleted(playerid, centerid, playerdbid, requestToken)
{
    new bool:notify = IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid &&
        pData[playerid][pAdmin] >= 5 && FishCenterAdminMutationToken[playerid] == requestToken;
    if(mysql_errno(g_SQL) != 0)
    {
        printf("[FISH CENTER] Delete failed: center=%d playerdbid=%d mysql_errno=%d.", centerid, playerdbid, mysql_errno(g_SQL));
        if(notify) Error(playerid, "Penghapusan Fish Center gagal karena database mengalami error.");
        return 1;
    }
    if(cache_affected_rows() < 1)
    {
        if(notify) Error(playerid, "Fish Center tidak ditemukan atau masih memiliki deposit aktif.");
        return 1;
    }
    FishCenter_LoadPoint();
    if(notify) SendClientMessageEx(playerid, COLOR_GREEN, "Lokasi Fish Center #%d dihapus. Riwayat deposit lama tetap disimpan.", centerid);
    return 1;
}

// Fish Center transactions use a dedicated mysql_tquery connection and one SQL statement per step.
// This keeps transaction statements ordered and lets OnQueryError safely enqueue ROLLBACK.
new FishCenterTransactionPlayer = INVALID_PLAYER_ID;
new FishCenterTransactionDbId;
new FishCenterTransactionError;
new FishCenterTransactionLedgerId;
new bool:FishCenterRecoveryCheckBusy;

#define FC_TX_ERROR_NONE       (0)
#define FC_TX_ERROR_DEPOSIT    (1)
#define FC_TX_ERROR_WITHDRAW   (2)
#define FC_TX_ERROR_DATABASE   (3)

stock FishCenter_HasActiveFishing()
{
    if(FishStockPendingWrites > 0) return 1;
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(IsPlayerConnected(i) && pData[i][pInFish] == 1) return 1;
    }
    return 0;
}

stock FishCenter_QueueStep(playerid, playerdbid, const query[], const callback[])
{
    if(mysql_tquery(g_FishSQL, query, callback, "dd", playerid, playerdbid))
        return 1;
    printf("[FISH CENTER] Failed to enqueue SQL step: %s | callback=%s", query, callback);
    FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DATABASE);
    return 0;
}

stock FishCenter_TransactionStart(playerid, playerdbid, errorcode)
{
    if(!FishTransactionRecoveryReady)
    {
        Error(playerid, "Pemulihan transaksi Fishing belum selesai. Fish Center sementara dinonaktifkan.");
        return 0;
    }
    if(FishCenterTransactionBusy || FishCargoTransactionBusy || FishStorageTransactionBusy || FishSellTransactionBusy || FishCenter_HasActiveFishing()) return 0;
    FishCenterTransactionBusy = true;
    FishCenterTransactionPlayer = playerid;
    FishCenterTransactionDbId = playerdbid;
    FishCenterTransactionError = errorcode;
    FishCenterPlayerBusy[playerid] = true;
    FishCenterPendingPlayerDbId[playerid] = playerdbid;
    if(!mysql_tquery(g_FishSQL, "START TRANSACTION", "FishCenter_OnTransactionStarted", "dd", playerid, playerdbid))
    {
        FishCenter_TransactionRelease(playerid, playerdbid);
        return 0;
    }
    return 1;
}

stock FishCenter_TransactionAbort(playerid, playerdbid, errorcode)
{
    FishCenterTransactionError = errorcode;
    if(!mysql_tquery(g_FishSQL, "ROLLBACK", "FishCenter_OnRollback", "dd", playerid, playerdbid))
        print("[FISH CENTER] Failed to enqueue ROLLBACK; transaction lock remains held for safety.");
    return 1;
}

stock FishCenter_TransactionIsCurrent(playerid, playerdbid)
{
    return FishCenterTransactionBusy &&
        FishCenterTransactionPlayer == playerid &&
        FishCenterTransactionDbId == playerdbid;
}

stock FishCenter_TransactionRelease(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 0;
    FishCenterTransactionBusy = false;
    FishCenterTransactionPlayer = INVALID_PLAYER_ID;
    FishCenterTransactionDbId = 0;
    FishCenterTransactionLedgerId = 0;
    FishCenterRecoveryCheckBusy = false;
    if(playerid >= 0 && playerid < MAX_PLAYERS)
        FishCenterPlayerBusy[playerid] = false;
    return 1;
}

forward FishCenter_OnTransactionStarted(playerid, playerdbid);
public FishCenter_OnTransactionStarted(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL))
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DATABASE);
    new entityid = FishCenterTransactionError == FC_TX_ERROR_DEPOSIT ?
        FishCenterPendingCenterId[playerid] : FishCenterPendingId[playerid];
    new direction = FishCenterTransactionError == FC_TX_ERROR_DEPOSIT ? 1 : 2;
    new query[320];
    mysql_format(g_FishSQL, query, sizeof(query),
        "INSERT INTO fish_transaction_ledger (transaction_type, state, player_id, entity_id, direction, created_at, updated_at) VALUES ('FISH_CENTER', 'PREPARED', %d, %d, %d, UNIX_TIMESTAMP(), UNIX_TIMESTAMP())",
        playerdbid, entityid, direction);
    FishCenter_QueueStep(playerid, playerdbid, query, "FishCenter_OnLedgerCreated");
    return 1;
}

forward FishCenter_OnLedgerCreated(playerid, playerdbid);
public FishCenter_OnLedgerCreated(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL))
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DATABASE);
    FishCenterTransactionLedgerId = cache_insert_id();
    if(FishCenterTransactionLedgerId < 1)
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DATABASE);
    if(FishCenterTransactionError == FC_TX_ERROR_DEPOSIT)
    {
        new query[160];
        mysql_format(g_FishSQL, query, sizeof(query),
            "SELECT id FROM fish_centers WHERE id=%d FOR UPDATE",
            FishCenterPendingCenterId[playerid]);
        FishCenter_QueueStep(playerid, playerdbid, query, "FishCenter_OnDepositLocked");
    }
    else
    {
        new query[256];
        mysql_format(g_FishSQL, query, sizeof(query),
            "SELECT id FROM fish_center_deposits WHERE id=%d AND player_id=%d AND expires_at>UNIX_TIMESTAMP() FOR UPDATE",
            FishCenterPendingId[playerid], playerdbid);
        FishCenter_QueueStep(playerid, playerdbid, query, "FC_OnWithdrawLock");
    }
    return 1;
}

forward FishCenter_OnDepositLocked(playerid, playerdbid);
public FishCenter_OnDepositLocked(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(!cache_num_rows())
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DEPOSIT);

    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT species_key, quantity, total_weight FROM fish_player_stock WHERE player_id=%d FOR UPDATE",
        playerdbid);
    FishCenter_QueueStep(playerid, playerdbid, query, "FC_OnDepositPlayerStockLocked");
    return 1;
}

forward FC_OnDepositPlayerStockLocked(playerid, playerdbid);
public FC_OnDepositPlayerStockLocked(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL) != 0)
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DATABASE);

    new totalWeight;
    new rows = cache_num_rows();
    if(rows < 1)
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DEPOSIT);

    for(new row = 0; row < rows; row++)
    {
        new quantity, rowWeight;
        cache_get_value_name_int(row, "quantity", quantity);
        cache_get_value_name_int(row, "total_weight", rowWeight);
        if(quantity < 1 || rowWeight < 1 || rowWeight > 500 - totalWeight)
            return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DEPOSIT);
        totalWeight += rowWeight;
    }
    if(totalWeight < 1 || totalWeight > 500)
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DEPOSIT);

    // Use the locked database total, not the potentially stale in-memory cache.
    FishCenterPendingWeight[playerid] = totalWeight;
    return FishCenter_InsertDepositHeader(playerid, playerdbid);
}

stock FishCenter_InsertDepositHeader(playerid, playerdbid)
{
    new query[1400];
    // Capacity and slot checks stay inside the INSERT while the center row and
    // source fish_player_stock rows are locked by this transaction.
    mysql_format(g_FishSQL, query, sizeof(query),
        "INSERT INTO fish_center_deposits (center_id, player_id, player_name, total_weight, deposited_at, expires_at) SELECT c.id, %d, '%e', stock.total_weight, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()+86400 FROM fish_centers c INNER JOIN (SELECT COALESCE(SUM(total_weight),0) AS total_weight FROM fish_player_stock WHERE player_id=%d) AS stock ON stock.total_weight>0 WHERE c.id=%d AND (SELECT COUNT(DISTINCT d2.player_id) FROM fish_center_deposits d2 WHERE d2.center_id=c.id AND d2.expires_at>UNIX_TIMESTAMP()) + IF(EXISTS(SELECT 1 FROM fish_center_deposits d3 WHERE d3.center_id=c.id AND d3.player_id=%d AND d3.expires_at>UNIX_TIMESTAMP()),0,1)<=c.maxplayer AND COALESCE((SELECT SUM(d4.total_weight) FROM fish_center_deposits d4 WHERE d4.center_id=c.id AND d4.player_id=%d AND d4.expires_at>UNIX_TIMESTAMP()),0)+stock.total_weight<=5000 AND COALESCE((SELECT SUM(d.total_weight) FROM fish_center_deposits d WHERE d.center_id=c.id AND d.expires_at>UNIX_TIMESTAMP()),0)+stock.total_weight<=c.capacity_kg",
        playerdbid, FishCenterPendingName[playerid], playerdbid, FishCenterPendingCenterId[playerid], playerdbid, playerdbid);
    FishCenter_QueueStep(playerid, playerdbid, query, "FC_OnDepositHeader");
    return 1;
}

forward FC_OnDepositHeader(playerid, playerdbid);
public FC_OnDepositHeader(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(cache_affected_rows() < 1)
    {
        printf("[FISH CENTER] Deposit header insert returned zero rows: player=%d center=%d weight=%d. Check stock rows, maxplayer, per-player 5000kg and center capacity.",
            playerdbid, FishCenterPendingCenterId[playerid], FishCenterPendingWeight[playerid]);
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DEPOSIT);
    }
    FishCenterPendingId[playerid] = cache_insert_id();
    if(FishCenterPendingId[playerid] < 1)
    {
        // INSERT ... SELECT can report an empty insert-id through some MySQL
        // plugin builds. LAST_INSERT_ID() is read on the same dedicated
        // connection before any other statement is queued.
        return FishCenter_QueueStep(playerid, playerdbid,
            "SELECT LAST_INSERT_ID() AS deposit_id", "FC_OnDepositIdRecovered");
    }
    return FishCenter_InsertDepositItems(playerid, playerdbid);
}

stock FishCenter_InsertDepositItems(playerid, playerdbid)
{
    new query[512];
    mysql_format(g_FishSQL, query, sizeof(query),
        "INSERT INTO fish_center_deposit_items (deposit_id, species_key, quantity, total_weight) SELECT %d, species_key, quantity, total_weight FROM fish_player_stock WHERE player_id=%d",
        FishCenterPendingId[playerid], playerdbid);
    return FishCenter_QueueStep(playerid, playerdbid, query, "FC_OnDepositItems");
}

forward FC_OnDepositIdRecovered(playerid, playerdbid);
public FC_OnDepositIdRecovered(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(!cache_num_rows())
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DATABASE);
    cache_get_value_name_int(0, "deposit_id", FishCenterPendingId[playerid]);
    if(FishCenterPendingId[playerid] < 1)
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DATABASE);
    return FishCenter_InsertDepositItems(playerid, playerdbid);
}

forward FC_OnDepositItems(playerid, playerdbid);
public FC_OnDepositItems(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(cache_affected_rows() < 1)
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DEPOSIT);

    new query[192];
    mysql_format(g_FishSQL, query, sizeof(query),
        "DELETE FROM fish_player_stock WHERE player_id=%d", playerdbid);
    FishCenter_QueueStep(playerid, playerdbid, query, "FC_OnDepositStock");
    return 1;
}

forward FC_OnDepositStock(playerid, playerdbid);
public FC_OnDepositStock(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(cache_affected_rows() < 1)
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DEPOSIT);
    return FishCenter_Commit(playerid, playerdbid, "FishCenter_OnDepositCommitted");
}

stock FishCenter_Commit(playerid, playerdbid, const callback[])
{
    if(FishCenterTransactionLedgerId < 1)
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DATABASE);
    new query[192];
    mysql_format(g_FishSQL, query, sizeof(query),
        "UPDATE fish_transaction_ledger SET state='COMMITTED', updated_at=UNIX_TIMESTAMP() WHERE id=%d AND transaction_type='FISH_CENTER' AND state='PREPARED'",
        FishCenterTransactionLedgerId);
    if(!mysql_tquery(g_FishSQL, query, "FishCenter_OnLedgerCommitted", "dds",
        playerid, playerdbid, callback))
        FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DATABASE);
    return 1;
}

forward FishCenter_OnLedgerCommitted(playerid, playerdbid, const callback[]);
public FishCenter_OnLedgerCommitted(playerid, playerdbid, const callback[])
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL) || cache_affected_rows() != 1)
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_DATABASE);
    FishCenter_QueueStep(playerid, playerdbid, "COMMIT", callback);
    return 1;
}

stock FishCenter_CheckCommitLedger(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid) ||
        FishCenterTransactionLedgerId < 1 || FishCenterRecoveryCheckBusy) return 0;
    FishCenterRecoveryCheckBusy = true;
    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT id, state FROM fish_transaction_ledger WHERE id=%d AND transaction_type='FISH_CENTER' FOR UPDATE",
        FishCenterTransactionLedgerId);
    if(!mysql_tquery(g_SQL, query, "FishCenter_OnLedgerReconciled", "dd", playerid, playerdbid))
    {
        FishCenterRecoveryCheckBusy = false;
        print("[FISH CENTER] Could not enqueue locking ledger read; transaction remains quarantined.");
        return 0;
    }
    return 1;
}

forward FishCenter_OnLedgerReconciled(playerid, playerdbid);
public FishCenter_OnLedgerReconciled(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    FishCenterRecoveryCheckBusy = false;
    if(mysql_errno(g_SQL))
    {
        print("[FISH CENTER] Locking ledger read failed; transaction remains quarantined.");
        return 1;
    }
    if(!cache_num_rows())
    {
        printf("[FISH CENTER] Ledger=%d absent after locking read; transaction rolled back.",
            FishCenterTransactionLedgerId);
        new errorcode = FishCenterTransactionError;
        FishCenter_TransactionRelease(playerid, playerdbid);
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
        {
            if(errorcode == FC_TX_ERROR_DEPOSIT)
                Error(playerid, "Setoran Fish Center dibatalkan database. Stok tetap aman.");
            else
                Error(playerid, "Penarikan Fish Center dibatalkan database. Deposit tetap aman.");
        }
        return 1;
    }
    new ledgerState[24];
    cache_get_value_name(0, "state", ledgerState, sizeof(ledgerState));
    if(strcmp(ledgerState, "COMMITTED", true))
    {
        printf("[FISH CENTER] Ledger=%d unexpected state=%s; keep transaction locked.",
            FishCenterTransactionLedgerId, ledgerState);
        return 1;
    }
    if(FishCenterTransactionError == FC_TX_ERROR_DEPOSIT)
        return FishCenter_CompleteDeposit(playerid, playerdbid);
    return FishCenter_CompleteWithdraw(playerid, playerdbid);
}

forward FishCenter_OnDepositCommitted(playerid, playerdbid);
public FishCenter_OnDepositCommitted(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL) != 0)
    {
        printf("[FISH CENTER] Deposit COMMIT status uncertain; checking ledger=%d.", FishCenterTransactionLedgerId);
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
            Error(playerid, "Status commit Fish Center sedang diverifikasi. Jangan ulangi transaksi.");
        FishCenter_CheckCommitLedger(playerid, playerdbid);
        return 1;
    }
    return FishCenter_CompleteDeposit(playerid, playerdbid);
}

stock FishCenter_CompleteDeposit(playerid, playerdbid)
{
    new depositedWeight = FishCenterPendingWeight[playerid];
    new centerid = FishCenterPendingCenterId[playerid];
    if(!FishCenter_TransactionRelease(playerid, playerdbid)) return 1;
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid) return 1;
    for(new i = 0; i < 10; i++)
    {
        FishPlayerQuantity[playerid][i] = 0;
        FishPlayerWeight[playerid][i] = 0;
    }
    SendClientMessageEx(playerid, COLOR_GREEN, "Berhasil menyetorkan %d kg ikan ke Fish Center #%d. Berlaku 24 jam.",
        depositedWeight, centerid);
    return 1;
}

forward FC_OnWithdrawLock(playerid, playerdbid);
public FC_OnWithdrawLock(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(!cache_num_rows())
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_WITHDRAW);

    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT total_weight FROM fish_player_stock WHERE player_id=%d FOR UPDATE", playerdbid);
    FishCenter_QueueStep(playerid, playerdbid, query, "FC_OnWithdrawPlayerStockLocked");
    return 1;
}

forward FC_OnWithdrawPlayerStockLocked(playerid, playerdbid);
public FC_OnWithdrawPlayerStockLocked(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    FishCenterPendingPlayerWeight[playerid] = 0;
    for(new row = 0; row < cache_num_rows(); row++)
    {
        new rowWeight;
        cache_get_value_name_int(row, "total_weight", rowWeight);
        if(rowWeight > 0) FishCenterPendingPlayerWeight[playerid] += rowWeight;
    }
    if(FishCenterPendingPlayerWeight[playerid] > 500)
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_WITHDRAW);

    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT quantity, total_weight FROM fish_center_deposit_items WHERE deposit_id=%d AND species_key='%e' FOR UPDATE",
        FishCenterPendingId[playerid], FishCenterPendingSpecies[playerid]);
    FishCenter_QueueStep(playerid, playerdbid, query, "FC_OnWithdrawItemLocked");
    return 1;
}

forward FC_OnWithdrawItemLocked(playerid, playerdbid);
public FC_OnWithdrawItemLocked(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(!cache_num_rows())
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_WITHDRAW);
    new quantity, weight;
    cache_get_value_name_int(0, "quantity", quantity);
    cache_get_value_name_int(0, "total_weight", weight);
    new freeWeight = 500 - FishCenterPendingPlayerWeight[playerid];
    if(freeWeight <= 0 || quantity < 1 || weight < 1)
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_WITHDRAW);

    if(weight <= freeWeight)
    {
        FishCenterPendingTakeQuantity[playerid] = quantity;
        FishCenterPendingTakeWeight[playerid] = weight;
    }
    else
    {
        // Keep quantity and weight proportional. Never force one fish into
        // inventory when its proportional weight would exceed free capacity.
        FishCenterPendingTakeQuantity[playerid] =
            Fish_MulDivFloor(quantity, freeWeight, weight);
        if(FishCenterPendingTakeQuantity[playerid] < 0)
            return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_WITHDRAW);
        if(FishCenterPendingTakeQuantity[playerid] < 1)
            return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_WITHDRAW);
        if(FishCenterPendingTakeQuantity[playerid] > quantity)
            FishCenterPendingTakeQuantity[playerid] = quantity;
        FishCenterPendingTakeWeight[playerid] =
            Fish_MulDivFloor(weight, FishCenterPendingTakeQuantity[playerid], quantity);
        if(FishCenterPendingTakeWeight[playerid] < 0)
            return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_WITHDRAW);
        if(FishCenterPendingTakeWeight[playerid] < 1 ||
            FishCenterPendingTakeWeight[playerid] > freeWeight)
            return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_WITHDRAW);
    }
    FishCenterPendingQuantity[playerid] = quantity;
    FishCenterPendingWeight[playerid] = weight;
    new query[512];
    mysql_format(g_FishSQL, query, sizeof(query),
        "INSERT INTO fish_player_stock (player_id, species_key, quantity, total_weight) VALUES (%d, '%e', %d, %d) ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity), total_weight=total_weight+VALUES(total_weight)",
        playerdbid, FishCenterPendingSpecies[playerid], FishCenterPendingTakeQuantity[playerid], FishCenterPendingTakeWeight[playerid]);
    FishCenter_QueueStep(playerid, playerdbid, query, "FC_OnWithdrawStock");
    return 1;
}

forward FC_OnWithdrawStock(playerid, playerdbid);
public FC_OnWithdrawStock(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(cache_affected_rows() < 1)
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_WITHDRAW);

    new query[512];
    if(FishCenterPendingTakeQuantity[playerid] >= FishCenterPendingQuantity[playerid] ||
        FishCenterPendingTakeWeight[playerid] >= FishCenterPendingWeight[playerid])
        mysql_format(g_FishSQL, query, sizeof(query),
            "DELETE FROM fish_center_deposit_items WHERE deposit_id=%d AND species_key='%e'",
            FishCenterPendingId[playerid], FishCenterPendingSpecies[playerid]);
    else
        mysql_format(g_FishSQL, query, sizeof(query),
            "UPDATE fish_center_deposit_items SET quantity=quantity-%d, total_weight=total_weight-%d WHERE deposit_id=%d AND species_key='%e' AND quantity>=%d AND total_weight>=%d",
            FishCenterPendingTakeQuantity[playerid], FishCenterPendingTakeWeight[playerid],
            FishCenterPendingId[playerid], FishCenterPendingSpecies[playerid],
            FishCenterPendingTakeQuantity[playerid], FishCenterPendingTakeWeight[playerid]);
    FishCenter_QueueStep(playerid, playerdbid, query, "FC_OnWithdrawItemRemoved");
    return 1;
}

forward FC_OnWithdrawItemRemoved(playerid, playerdbid);
public FC_OnWithdrawItemRemoved(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(cache_affected_rows() < 1)
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_WITHDRAW);
    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "UPDATE fish_center_deposits SET total_weight=total_weight-%d WHERE id=%d AND player_id=%d AND total_weight>=%d",
        FishCenterPendingTakeWeight[playerid], FishCenterPendingId[playerid], playerdbid, FishCenterPendingTakeWeight[playerid]);
    FishCenter_QueueStep(playerid, playerdbid, query, "FC_OnWithdrawDepositUpdated");
    return 1;
}

forward FC_OnWithdrawDepositUpdated(playerid, playerdbid);
public FC_OnWithdrawDepositUpdated(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(cache_affected_rows() < 1)
        return FishCenter_TransactionAbort(playerid, playerdbid, FC_TX_ERROR_WITHDRAW);
    new query[192];
    mysql_format(g_FishSQL, query, sizeof(query),
        "DELETE FROM fish_center_deposits WHERE id=%d AND player_id=%d AND total_weight<=0",
        FishCenterPendingId[playerid], playerdbid);
    FishCenter_QueueStep(playerid, playerdbid, query, "FC_OnWithdrawHeaderCleaned");
    return 1;
}

forward FC_OnWithdrawHeaderCleaned(playerid, playerdbid);
public FC_OnWithdrawHeaderCleaned(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    return FishCenter_Commit(playerid, playerdbid, "FishCenter_OnWithdrawCommitted");
}

forward FishCenter_OnWithdrawCommitted(playerid, playerdbid);
public FishCenter_OnWithdrawCommitted(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL) != 0)
    {
        printf("[FISH CENTER] Withdraw COMMIT status uncertain; checking ledger=%d.", FishCenterTransactionLedgerId);
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
            Error(playerid, "Status commit penarikan Fish Center sedang diverifikasi. Jangan ulangi transaksi.");
        FishCenter_CheckCommitLedger(playerid, playerdbid);
        return 1;
    }
    return FishCenter_CompleteWithdraw(playerid, playerdbid);
}

stock FishCenter_CompleteWithdraw(playerid, playerdbid)
{
    new takeQuantity = FishCenterPendingTakeQuantity[playerid];
    new takeWeight = FishCenterPendingTakeWeight[playerid];
    new species[32];
    format(species, sizeof(species), "%s", FishCenterPendingSpecies[playerid]);
    if(!FishCenter_TransactionRelease(playerid, playerdbid)) return 1;
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid) return 1;
    Fish_LoadPlayerStock(playerid);
    new displaySpecies[24];
    Fish_GetSpeciesDisplayName(species, displaySpecies, sizeof(displaySpecies));
    SendClientMessageEx(playerid, COLOR_GREEN, "Successfully withdrew %s: %d fish (%d kg). Your stock is updating.", displaySpecies, takeQuantity, takeWeight);
    return 1;
}

forward FishCenter_OnRollback(playerid, playerdbid);
public FishCenter_OnRollback(playerid, playerdbid)
{
    if(!FishCenter_TransactionIsCurrent(playerid, playerdbid)) return 1;
    new error = mysql_errno(g_FishSQL);
    if(error != 0)
    {
        printf("[FISH CENTER] ROLLBACK status uncertain; checking ledger=%d.", FishCenterTransactionLedgerId);
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
            Error(playerid, "Status rollback Fish Center sedang diverifikasi. Transaksi tetap dikunci.");
        FishCenter_CheckCommitLedger(playerid, playerdbid);
        return 1;
    }
    new transactionError = FishCenterTransactionError;
    if(!FishCenter_TransactionRelease(playerid, playerdbid)) return 1;
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid) return 1;
    if(transactionError == FC_TX_ERROR_DEPOSIT)
        return Error(playerid, "Setoran dibatalkan: Fish Center tidak ditemukan, kapasitas penuh, atau stok berubah.");
    if(transactionError == FC_TX_ERROR_WITHDRAW)
        return Error(playerid, "Penarikan dibatalkan: deposit tidak ditemukan, kedaluwarsa, atau stok berubah.");
    return Error(playerid, "Transaksi Fish Center gagal dan telah dibatalkan.");
}

stock FishCenter_StartWithdraw(playerid, depositid, const species[])
{
    if(!FishCenter_IsAt(playerid, FishCenterWithdrawDlgCenter[playerid]))
        return Error(playerid, "Kamu harus berada di titik Fish Center yang sama untuk menarik ikan.");
    if(!FishPlayerStockLoaded[playerid]) return Error(playerid, "Data ikan masih dimuat.");
    if(g_FishSQL == MYSQL_INVALID_HANDLE) return Error(playerid, "Koneksi transaksi Fish Center belum tersedia.");
    if(FishCenterPlayerBusy[playerid] || FishCenterTransactionBusy || FishSellTransactionBusy) return Error(playerid, "Transaksi Fish Center sedang diproses.");
    if(depositid < 1 || isnull(species)) return Error(playerid, "Data penarikan tidak valid.");
    FishCenterPendingId[playerid] = depositid;
    format(FishCenterPendingSpecies[playerid], 32, "%s", species);
    if(!FishCenter_TransactionStart(playerid, pData[playerid][pID], FC_TX_ERROR_WITHDRAW))
        return Error(playerid, "Transaksi penarikan tidak dapat dimulai.");
    return 1;
}
stock FishCenter_StartDeposit(playerid, centerid)
{
    if(!FishCenter_IsAt(playerid, centerid))
        return Error(playerid, "Kamu harus berada di titik Fish Center untuk menyetorkan ikan.");
    if(!FishPlayerStockLoaded[playerid])
        return Error(playerid, "Data ikan masih dimuat.");
    if(g_FishSQL == MYSQL_INVALID_HANDLE)
        return Error(playerid, "Koneksi transaksi Fish Center belum tersedia.");
    if(FishCenterPlayerBusy[playerid] || FishCenterTransactionBusy || FishSellTransactionBusy)
        return Error(playerid, "Transaksi Fish Center sedang diproses.");
    if(FishCenter_HasActiveFishing())
        return Error(playerid, "Tunggu semua aktivitas memancing dan penyimpanan tangkapan selesai sebelum transaksi Fish Center.");

    if(centerid < 1) return Error(playerid, "ID Fish Center tidak valid.");

    new weight = FishCenter_GetPlayerWeight(playerid);
    if(weight < 1 || !FishCenter_PlayerHasStock(playerid))
        return Error(playerid, "Anda tidak memiliki ikan untuk disetorkan.");

    FishCenterPendingCenterId[playerid] = centerid;
    FishCenterPendingWeight[playerid] = weight;
    format(FishCenterPendingName[playerid], MAX_PLAYER_NAME, "%s", pData[playerid][pName]);
    if(!FishCenter_TransactionStart(playerid, pData[playerid][pID], FC_TX_ERROR_DEPOSIT))
        return Error(playerid, "Transaksi tidak dapat dimulai. Coba kembali.");
    return 1;
}

CMD:fcinfo(playerid, params[])
{
    if(!isnull(params)) return Usage(playerid, "/fcinfo");
    new slot = FishCenter_GetNearest(playerid);
    if(slot == -1) return Error(playerid, "Kamu harus berada di dekat titik Fish Center.");
    return FishCenter_ShowInfo(playerid, FishCenterIds[slot]);
}

forward FishCenter_OnInfo(playerid, centerid, playerdbid, requestToken);
public FishCenter_OnInfo(playerid, centerid, playerdbid, requestToken)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid ||
        requestToken != FishCenterInfoRequestToken[playerid]) return 1;
    if(mysql_errno(g_SQL) != 0)
    {
        printf("[FISH CENTER] Info query failed: center=%d playerdbid=%d mysql_errno=%d.", centerid, playerdbid, mysql_errno(g_SQL));
        return Error(playerid, "Gagal membaca informasi Fish Center.");
    }
    if(!cache_num_rows()) return Error(playerid, "Fish Center tidak ditemukan.");
    new capacity, maxplayer, used, players, deposits, expirySeconds;
    cache_get_value_name_int(0, "capacity_kg", capacity);
    cache_get_value_name_int(0, "maxplayer", maxplayer);
    cache_get_value_name_int(0, "used_kg", used);
    cache_get_value_name_int(0, "player_count", players);
    cache_get_value_name_int(0, "deposit_count", deposits);
    cache_get_value_name_int(0, "next_expiry_seconds", expirySeconds);
    SendClientMessageEx(playerid, COLOR_GREEN, "Fish Center #%d | Slot %d/%d pemain | Stok %d/%d kg | Sisa %d kg | Deposit aktif: %d",
        centerid, players, maxplayer, used, capacity, capacity-used, deposits);
    if(expirySeconds > 0) SendClientMessageEx(playerid, COLOR_GREEN, "Deposit terdekat kedaluwarsa dalam %d menit.", expirySeconds/60);
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT player_name, total_weight, (expires_at - UNIX_TIMESTAMP()) AS remaining_seconds FROM fish_center_deposits WHERE center_id=%d AND expires_at>UNIX_TIMESTAMP() ORDER BY expires_at ASC",
        centerid);
    if(!mysql_tquery(g_SQL, query, "FishCenter_OnInfoDeposits", "dddd", playerid, centerid, playerdbid, requestToken))
        return Error(playerid, "Gagal memuat daftar deposit Fish Center.");
    return 1;
}

forward FishCenter_OnInfoDeposits(playerid, centerid, playerdbid, requestToken);
public FishCenter_OnInfoDeposits(playerid, centerid, playerdbid, requestToken)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid ||
        requestToken != FishCenterInfoRequestToken[playerid]) return 1;
    if(mysql_errno(g_SQL) != 0)
        return Error(playerid, "Gagal membaca daftar pemain yang menitipkan ikan.");
    if(!cache_num_rows()) return SendClientMessageEx(playerid, COLOR_GREEN, "Belum ada pemain yang menitipkan ikan di Fish Center ini.");
    new name[MAX_PLAYER_NAME], weight, remainingSeconds;
    for(new row = 0; row < cache_num_rows(); row++)
    {
        cache_get_value_name(row, "player_name", name);
        cache_get_value_name_int(row, "total_weight", weight);
        cache_get_value_name_int(row, "remaining_seconds", remainingSeconds);
        SendClientMessageEx(playerid, COLOR_GREEN, "%s | %d kg | tersisa %d menit", name, weight, remainingSeconds/60);
    }
    return 1;
}

stock FishCenter_AdminHide(playerid)
{
    FishCenterAdminRequestToken[playerid]++;
    for(new i = 0; i < 10; i++)
    {
        if(FishCenterAdminTDActive[playerid][i])
        {
            PlayerTextDrawHide(playerid, FishCenterAdminTD[playerid][i]);
            PlayerTextDrawDestroy(playerid, FishCenterAdminTD[playerid][i]);
            FishCenterAdminTDActive[playerid][i] = false;
        }
    }
    for(new i = 0; i < 6; i++) FishCenterAdminCenterId[playerid][i] = 0;
    CancelSelectTextDraw(playerid);
    return 1;
}

stock FishCenter_AdminCreateText(playerid, slot, Float:x, Float:y, value[], bool:selectable = false)
{
    FishCenterAdminTD[playerid][slot] = CreatePlayerTextDraw(playerid, x, y, value);
    FishCenterAdminTDActive[playerid][slot] = true;
    PlayerTextDrawFont(playerid, FishCenterAdminTD[playerid][slot], (slot == 0) ? 2 : 1);
    PlayerTextDrawLetterSize(playerid, FishCenterAdminTD[playerid][slot], (slot == 0) ? 0.22 : 0.18, 0.90);
    PlayerTextDrawTextSize(playerid, FishCenterAdminTD[playerid][slot],
        (slot >= 7) ? 86.0 : 440.0, 19.0);
    PlayerTextDrawAlignment(playerid, FishCenterAdminTD[playerid][slot], 1);
    PlayerTextDrawColor(playerid, FishCenterAdminTD[playerid][slot], 0xEAF6FFFF);
    PlayerTextDrawUseBox(playerid, FishCenterAdminTD[playerid][slot], 1);
    PlayerTextDrawBoxColor(playerid, FishCenterAdminTD[playerid][slot],
        (slot == 0) ? 0x087F86EE : ((slot >= 7) ? 0x145B68EE : 0x122331E8));
    PlayerTextDrawSetShadow(playerid, FishCenterAdminTD[playerid][slot], 0);
    PlayerTextDrawSetOutline(playerid, FishCenterAdminTD[playerid][slot], 0);
    PlayerTextDrawBackgroundColor(playerid, FishCenterAdminTD[playerid][slot], 0x00000000);
    PlayerTextDrawSetProportional(playerid, FishCenterAdminTD[playerid][slot], 1);
    PlayerTextDrawSetSelectable(playerid, FishCenterAdminTD[playerid][slot], selectable);
    PlayerTextDrawShow(playerid, FishCenterAdminTD[playerid][slot]);
    return 1;
}

stock FishCenter_AdminShow(playerid, page)
{
    if(pData[playerid][pAdmin] < 5 || pData[playerid][pID] < 1)
        return PermissionError(playerid);
    if(page < 1) page = 1;
    if(page > 84) page = 84;
    FishCenter_AdminHide(playerid);
    FishCenterAdminPage[playerid] = page;
    FishCenterAdminDetailView[playerid] = false;
    FishCenterAdminSelectedId[playerid] = 0;
    new query[512];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT c.id, c.maxplayer, c.capacity_kg, c.pos_x, c.pos_y, COALESCE(SUM(d.total_weight),0) AS used_kg, COUNT(DISTINCT d.player_id) AS player_count FROM fish_centers c LEFT JOIN fish_center_deposits d ON d.center_id=c.id AND d.expires_at>UNIX_TIMESTAMP() GROUP BY c.id ORDER BY c.id ASC LIMIT 6 OFFSET %d",
        (page - 1) * 6);
    if(!mysql_tquery(g_SQL, query, "FishCenter_OnAdminList", "dddd", playerid, page, pData[playerid][pID], FishCenterAdminRequestToken[playerid]))
        return Error(playerid, "Gagal memuat direktori Fish Center.");
    return 1;
}

CMD:checkfc(playerid, params[])
{
    if(pData[playerid][pAdmin] < 5) return PermissionError(playerid);
    new page = 1;
    if(!isnull(params) && sscanf(params, "d", page))
        return Usage(playerid, "/checkfc [halaman]");
    return FishCenter_AdminShow(playerid, page);
}

forward FishCenter_OnAdminList(playerid, page, playerdbid, requestToken);
public FishCenter_OnAdminList(playerid, page, playerdbid, requestToken)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid ||
        pData[playerid][pAdmin] < 5 || requestToken != FishCenterAdminRequestToken[playerid] ||
        page != FishCenterAdminPage[playerid]) return 1;
    if(mysql_errno(g_SQL) != 0)
        return Error(playerid, "Gagal membaca direktori Fish Center dari database.");
    new rows = cache_num_rows();
    if(!rows)
    {
        if(page > 1) return FishCenter_AdminShow(playerid, page - 1);
        return Error(playerid, "Belum ada Fish Center pada halaman ini.");
    }

    new dialog[2048], line[256], zone[MAX_ZONE_NAME];
    dialog = "ID\tAREA\tPLAYER\tLOAD\n";
    FishCenterAdminRowCount[playerid] = rows < 6 ? rows : 6;
    for(new row = 0; row < FishCenterAdminRowCount[playerid]; row++)
    {
        new id, maxplayer, capacity, used, players;
        new Float:x, Float:y;
        cache_get_value_name_int(row, "id", id);
        cache_get_value_name_int(row, "maxplayer", maxplayer);
        cache_get_value_name_int(row, "capacity_kg", capacity);
        cache_get_value_name_int(row, "used_kg", used);
        cache_get_value_name_int(row, "player_count", players);
        cache_get_value_name_float(row, "pos_x", x);
        cache_get_value_name_float(row, "pos_y", y);
        if(!Get2DPosZone(x, y, zone, sizeof(zone))) format(zone, sizeof(zone), "Unknown Area");
        FishCenterAdminCenterId[playerid][row] = id;
        format(line, sizeof(line), "%d\t%s\t%d/%d\t%d/%d kg\n", id, zone, players, maxplayer, used, capacity);
        strcat(dialog, line);
    }
    strcat(dialog, "‹ Sebelumnya\t\t\nBerikutnya ›\t\t");
    // Do not call FishCenter_AdminHide here: it clears the center IDs just populated above.
    ShowPlayerDialog(playerid, 0x7F38, DIALOG_STYLE_TABLIST_HEADERS,
        "Fish Center | Directory", dialog, "Pilih", "Tutup");
    return 1;
}

forward FishCenter_OnAdminPlayers(playerid, centerid, playerdbid, requestToken);
public FishCenter_OnAdminPlayers(playerid, centerid, playerdbid, requestToken)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid ||
        pData[playerid][pAdmin] < 5 || requestToken != FishCenterAdminRequestToken[playerid]) return 1;
    if(mysql_errno(g_SQL) != 0)
    {
        FishCenterAdminDetailView[playerid] = false;
        return Error(playerid, "Gagal membaca daftar pemain Fish Center.");
    }

    new dialog[1800], line[128], name[MAX_PLAYER_NAME];
    format(dialog, sizeof(dialog), "PLAYER\tSTORED\n");
    new rows = cache_num_rows();
    for(new row = 0; row < rows && row < 20; row++)
    {
        new weight;
        cache_get_value_name(row, "player_name", name);
        cache_get_value_name_int(row, "stored_kg", weight);
        format(line, sizeof(line), "%s\t%d kg\n", name, weight);
        strcat(dialog, line);
    }
    if(!rows) strcat(dialog, "Belum ada deposit aktif\t0 kg\n");
    FishCenter_AdminHide(playerid);
    FishCenterAdminDetailView[playerid] = true;
    ShowPlayerDialog(playerid, 0x7F39, DIALOG_STYLE_TABLIST_HEADERS,
        "Fish Center | Active Deposits", dialog, "Kembali", "Tutup");
    return 1;
}

forward FishCenter_HandleAdminClick(playerid, PlayerText:playertextid);
public FishCenter_HandleAdminClick(playerid, PlayerText:playertextid)
{
    for(new row = 0; row < 6; row++)
    {
        if(!FishCenterAdminDetailView[playerid] && playertextid == FishCenterAdminTD[playerid][row + 1])
        {
            new centerid = FishCenterAdminCenterId[playerid][row];
            FishCenterAdminSelectedId[playerid] = centerid;
            FishCenter_AdminHide(playerid);
            if(centerid < 1) return 1;
            FishCenterAdminDetailView[playerid] = true;
            FishCenterAdminRequestToken[playerid]++;
            new query[384];
            mysql_format(g_SQL, query, sizeof(query),
                "SELECT player_name, SUM(total_weight) AS stored_kg FROM fish_center_deposits WHERE center_id=%d AND expires_at>UNIX_TIMESTAMP() GROUP BY player_id, player_name ORDER BY player_name ASC LIMIT 6",
                centerid);
            if(!mysql_tquery(g_SQL, query, "FishCenter_OnAdminPlayers", "dddd", playerid, centerid, pData[playerid][pID], FishCenterAdminRequestToken[playerid]))
            {
                FishCenterAdminDetailView[playerid] = false;
                return Error(playerid, "Gagal memuat daftar pemain Fish Center.");
            }
            return 1;
        }
    }
    if(playertextid == FishCenterAdminTD[playerid][7])
    {
        if(FishCenterAdminDetailView[playerid])
        {
            FishCenter_AdminHide(playerid);
            return FishCenter_AdminShow(playerid, FishCenterAdminPage[playerid]);
        }
        FishCenter_AdminHide(playerid);
        return FishCenter_AdminShow(playerid, FishCenterAdminPage[playerid] - 1);
    }
    if(playertextid == FishCenterAdminTD[playerid][8])
    {
        FishCenter_AdminHide(playerid);
        return FishCenter_AdminShow(playerid, FishCenterAdminPage[playerid] + 1);
    }
    if(playertextid == FishCenterAdminTD[playerid][9])
    {
        FishCenter_AdminHide(playerid);
        FishCenterAdminDetailView[playerid] = false;
        FishCenterAdminSelectedId[playerid] = 0;
        return 1;
    }
    return 1;
}

stock FishCenter_ShowGPS(playerid, page)
{
    if(pData[playerid][pID] < 1) return Error(playerid, "Data karakter tidak valid.");
    if(page < 1) page = 1;
    FishCenterGPSRequestToken[playerid]++;
    FishCenterGPSDialogToken[playerid] = 0;
    FishCenterGPSDialogDbId[playerid] = 0;
    FishCenterPage[playerid] = page;
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT id, capacity_kg FROM fish_centers ORDER BY id ASC LIMIT 11 OFFSET %d",
        (page - 1) * 10);
    if(!mysql_tquery(g_SQL, query, "FishCenter_OnGPSPage", "dddd", playerid, page, pData[playerid][pID], FishCenterGPSRequestToken[playerid]))
        return Error(playerid, "Gagal memuat daftar GPS Fish Center.");
    return 1;
}

CMD:fishcenter(playerid, params[])
{
    if(!isnull(params)) return Usage(playerid, "/fishcenter");
    new slot = FishCenter_GetNearest(playerid);
    if(slot == -1) return Error(playerid, "Kamu harus berada di dekat titik Fish Center.");
    FishCenterMenuCenterId[playerid] = FishCenterIds[slot];
    return ShowPlayerDialog(playerid, 0x7F35, DIALOG_STYLE_LIST,
        "Fish Center", "Deposit Ikan\nWithdraw Ikan\nInformation", "Pilih", "Tutup");
}

forward FishCenter_OnGPSPage(playerid, page, playerdbid, requestToken);
public FishCenter_OnGPSPage(playerid, page, playerdbid, requestToken)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid ||
        requestToken != FishCenterGPSRequestToken[playerid] || page != FishCenterPage[playerid]) return 1;
    if(mysql_errno(g_SQL) != 0)
        return Error(playerid, "Gagal membaca daftar GPS Fish Center.");
    new rows = cache_num_rows();
    if(!rows)
    {
        FishCenterGPSPageCount[playerid] = 0;
        FishCenterGPSHasNext[playerid] = false;
        if(page > 1) return FishCenter_ShowGPS(playerid, page - 1);
        return Error(playerid, "Tidak ada Fish Center yang tersedia.");
    }
    FishCenterGPSHasNext[playerid] = (rows > 10);
    if(rows > 10) rows = 10;
    FishCenterGPSPageCount[playerid] = rows;
    new text[1024], line[128], centerid, capacity;
    for(new i = 0; i < 10; i++) FishCenterPageIds[playerid][i] = 0;
    for(new row = 0; row < rows; row++)
    {
        cache_get_value_name_int(row, "id", centerid);
        cache_get_value_name_int(row, "capacity_kg", capacity);
        FishCenterPageIds[playerid][row] = centerid;
        format(line, sizeof(line), "#%d | Kapasitas %d kg\n", centerid, capacity);
        strcat(text, line);
    }
    if(FishCenterGPSHasNext[playerid])
    {
        format(line, sizeof(line), ">> Halaman berikutnya (%d)\n", page + 1);
        strcat(text, line);
    }
    if(page > 1)
    {
        format(line, sizeof(line), "<< Halaman sebelumnya (%d)\n", page - 1);
        strcat(text, line);
    }
    FishCenterGPSDialogToken[playerid] = requestToken;
    FishCenterGPSDialogDbId[playerid] = playerdbid;
    ShowPlayerDialog(playerid, 0x7F31, DIALOG_STYLE_LIST, "Fish Center - Pilih GPS", text, "Arahkan", "Tutup");
    return 1;
}

forward FishCenter_OnGPSSelected(playerid, centerid, playerdbid, requestToken);
public FishCenter_OnGPSSelected(playerid, centerid, playerdbid, requestToken)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid ||
        requestToken != FishCenterGPSRequestToken[playerid]) return 1;
    if(mysql_errno(g_SQL) != 0)
        return Error(playerid, "Gagal membaca koordinat Fish Center.");
    if(!cache_num_rows())
    {
        SendClientMessageEx(playerid, COLOR_YELLOW, "Fish Center tersebut sudah dihapus. Daftar GPS diperbarui.");
        return FishCenter_ShowGPS(playerid, FishCenterPage[playerid]);
    }
    new Float:x, Float:y, Float:z;
    cache_get_value_name_float(0, "pos_x", x);
    cache_get_value_name_float(0, "pos_y", y);
    cache_get_value_name_float(0, "pos_z", z);
    SetPlayerCheckpoint(playerid, x, y, z, 4.0);
    SendClientMessageEx(playerid, COLOR_GREEN, "GPS diarahkan ke Fish Center #%d.", centerid);
    return 1;
}


hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == 0x7F52)
    {
        if(!response) return 1;
        switch(listitem)
        {
            case 0: return Fish_ShowInventoryDialog(playerid);
            case 1:
            {
                if(!FishMyFishBoxAvailable[playerid])
                    return Error(playerid, "Fish from Box Item tidak tersedia.");
                return BoxItem_ShowMyFish(playerid);
            }
        }
        return 1;
    }
    if(dialogid == 0x7F38)
    {
        if(!response)
        {
            FishCenterAdminRequestToken[playerid]++;
            FishCenterAdminDetailView[playerid] = false;
            FishCenterAdminSelectedId[playerid] = 0;
            return 1;
        }
        if(listitem >= 0 && listitem < FishCenterAdminRowCount[playerid])
        {
            new centerid = FishCenterAdminCenterId[playerid][listitem];
            if(centerid < 1) return Error(playerid, "Data Fish Center tidak valid.");
            FishCenterAdminSelectedId[playerid] = centerid;
            FishCenterAdminDetailView[playerid] = true;
            FishCenterAdminRequestToken[playerid]++;
            new query[384];
            mysql_format(g_SQL, query, sizeof(query),
                "SELECT player_name, SUM(total_weight) AS stored_kg FROM fish_center_deposits WHERE center_id=%d AND expires_at>UNIX_TIMESTAMP() GROUP BY player_id, player_name ORDER BY player_name ASC LIMIT 20",
                centerid);
            if(!mysql_tquery(g_SQL, query, "FishCenter_OnAdminPlayers", "dddd",
                playerid, centerid, pData[playerid][pID], FishCenterAdminRequestToken[playerid]))
            {
                FishCenterAdminDetailView[playerid] = false;
                return Error(playerid, "Gagal memuat daftar pemain Fish Center.");
            }
            return 1;
        }
        if(listitem == FishCenterAdminRowCount[playerid])
            return FishCenter_AdminShow(playerid, FishCenterAdminPage[playerid] - 1);
        if(listitem == FishCenterAdminRowCount[playerid] + 1)
            return FishCenter_AdminShow(playerid, FishCenterAdminPage[playerid] + 1);
        return 1;
    }
    if(dialogid == 0x7F39)
    {
        if(response) return FishCenter_AdminShow(playerid, FishCenterAdminPage[playerid]);
        FishCenterAdminDetailView[playerid] = false;
        FishCenterAdminSelectedId[playerid] = 0;
        FishCenterAdminRequestToken[playerid]++;
        return 1;
    }
    if(dialogid == 0x7F35)
    {
        if(!response) return 1;
        new centerid = FishCenterMenuCenterId[playerid];
        if(centerid < 1) return Error(playerid, "Fish Center tidak valid.");
        switch(listitem)
        {
            case 0: return FishCenter_StartDeposit(playerid, centerid);
            case 1: return FishCenter_ShowWithdrawList(playerid, centerid, 0);
            case 2: return FishCenter_ShowInfo(playerid, centerid);
        }
        return 1;
    }
    if(dialogid == 0x7F36)
    {
        if(!response)
        {
            FishCenterWithdrawRequestToken[playerid]++;
            FishCenterWithdrawDialogToken[playerid] = 0;
            FishCenterWithdrawDialogDbId[playerid] = 0;
            FishCenterWithdrawDlgCenter[playerid] = 0;
            return 1;
        }
        if(FishCenterWithdrawDialogToken[playerid] < 1 ||
            FishCenterWithdrawDialogToken[playerid] != FishCenterWithdrawRequestToken[playerid] ||
            FishCenterWithdrawDialogDbId[playerid] != pData[playerid][pID] ||
            FishCenterWithdrawDlgCenter[playerid] < 1)
            return Error(playerid, "Daftar deposit sudah kedaluwarsa. Buka kembali menu Withdraw.");
        if(listitem < 0 || listitem >= 20 || FishCenterWithdrawRowType[playerid][listitem] == 0)
            return Error(playerid, "Pilihan deposit tidak valid.");
        if(FishCenterWithdrawRowType[playerid][listitem] == 1)
            return FishCenter_ShowWithdrawList(playerid, FishCenterWithdrawDlgCenter[playerid], FishCenterWithdrawPage[playerid] - 1);
        if(FishCenterWithdrawRowType[playerid][listitem] == 3)
            return FishCenter_ShowWithdrawList(playerid, FishCenterWithdrawDlgCenter[playerid], FishCenterWithdrawPage[playerid] + 1);
        new depositid = FishCenterWithdrawIds[playerid][listitem];
        new species[32];
        format(species, sizeof(species), "%s", FishCenterWithdrawSpecies[playerid][listitem]);
        if(depositid < 1 || isnull(species))
            return Error(playerid, "Data deposit tidak valid.");
        FishCenterWithdrawRequestToken[playerid]++;
        FishCenterWithdrawDialogToken[playerid] = 0;
        return FishCenter_StartWithdraw(playerid, depositid, species);
    }
    if(dialogid == 0x7F31)
    {
        if(!response)
        {
            FishCenterGPSRequestToken[playerid]++;
            FishCenterGPSDialogToken[playerid] = 0;
            FishCenterGPSDialogDbId[playerid] = 0;
            return 1;
        }
        if(FishCenterGPSDialogToken[playerid] < 1 ||
            FishCenterGPSDialogToken[playerid] != FishCenterGPSRequestToken[playerid] ||
            FishCenterGPSDialogDbId[playerid] != pData[playerid][pID])
            return Error(playerid, "Daftar GPS sudah kedaluwarsa. Buka kembali daftar GPS.");
        if(listitem < 0) return 1;
        new rows = FishCenterGPSPageCount[playerid];
        new centerid;
        if(listitem < rows)
        {
            centerid = FishCenterPageIds[playerid][listitem];
            if(centerid < 1) return Error(playerid, "Pilihan GPS Fish Center tidak valid.");
        }
        else if(FishCenterGPSHasNext[playerid] && listitem == rows)
            return FishCenter_ShowGPS(playerid, FishCenterPage[playerid] + 1);
        else if(FishCenterPage[playerid] > 1 &&
            listitem == rows + (FishCenterGPSHasNext[playerid] ? 1 : 0))
            return FishCenter_ShowGPS(playerid, FishCenterPage[playerid] - 1);
        else return 1;

        FishCenterGPSRequestToken[playerid]++;
        FishCenterGPSDialogToken[playerid] = 0;
        new requestToken = FishCenterGPSRequestToken[playerid];
        new query[256];
        mysql_format(g_SQL, query, sizeof(query),
            "SELECT pos_x, pos_y, pos_z FROM fish_centers WHERE id=%d LIMIT 1", centerid);
        if(!mysql_tquery(g_SQL, query, "FishCenter_OnGPSSelected", "dddd", playerid, centerid, pData[playerid][pID], requestToken))
            return Error(playerid, "Gagal memuat koordinat Fish Center.");
        return 1;
    }
    return 1;
}

stock FishCenter_ResetPlayerState(playerid)
{
    FishCenterAdminRequestToken[playerid]++;
    FishCenterWithdrawRequestToken[playerid]++;
    FishCenterInfoRequestToken[playerid]++;
    FishCenterGPSRequestToken[playerid]++;
    FishCenterGPSDialogToken[playerid] = 0;
    FishCenterGPSDialogDbId[playerid] = 0;
    FishCenterGPSPageCount[playerid] = 0;
    FishCenterGPSHasNext[playerid] = false;
    FishCenterAdminMutationToken[playerid]++;
    FishCenterWithdrawDialogToken[playerid] = 0;
    FishCenterWithdrawDialogDbId[playerid] = 0;
    FishCenterWithdrawDlgCenter[playerid] = 0;
    FishCenterWithdrawPage[playerid] = 0;
    FishCenterMenuCenterId[playerid] = 0;
    for(new i = 0; i < 20; i++)
    {
        FishCenterWithdrawIds[playerid][i] = 0;
        FishCenterWithdrawSpecies[playerid][i][0] = EOS;
        FishCenterWithdrawQuantity[playerid][i] = 0;
        FishCenterWithdrawWeight[playerid][i] = 0;
        FishCenterWithdrawRowType[playerid][i] = 0;
    }
    for(new i = 0; i < 10; i++)
    {
        FishCenterAdminTDActive[playerid][i] = false;
        FishCenterPageIds[playerid][i] = 0;
    }
    for(new i = 0; i < 6; i++) FishCenterAdminCenterId[playerid][i] = 0;
    return 1;
}
