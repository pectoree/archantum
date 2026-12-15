// Archantum Fish Center - persistent multi-location foundation.
// Runtime fish deposit/withdraw is integrated in the next Fishing layer.
#define MAX_FISH_CENTERS 128
#define FISH_CENTER_DEFAULT_CAPACITY (GetMaxPlayers() * 5000)

enum E_FISH_CENTER
{
    fcId,
    fcCapacity,
    fcInterior,
    fcWorld,
    Float:fcX,
    Float:fcY,
    Float:fcZ,
    fcPickup
};
new FishCenterData[MAX_FISH_CENTERS][E_FISH_CENTER];
new FishCenterCount;

stock FishCenter_FindSlot()
{
    for(new i = 0; i < MAX_FISH_CENTERS; i++)
        if(FishCenterData[i][fcId] == 0) return i;
    return -1;
}

stock FishCenter_FindById(centerid)
{
    for(new i = 0; i < MAX_FISH_CENTERS; i++)
        if(FishCenterData[i][fcId] == centerid) return i;
    return -1;
}

stock FishCenter_RefreshGPS()
{
    // The GPS command reads this same persisted location cache.
    // Streamed markers are intentionally omitted; no arbitrary map icon is created.
    return 1;
}

forward FishCenter_Load();
public FishCenter_Load()
{
    new rows = cache_num_rows();
    FishCenterCount = 0;
    for(new i = 0; i < MAX_FISH_CENTERS; i++)
    {
        FishCenterData[i][fcId] = 0;
        FishCenterData[i][fcPickup] = -1;
    }
    for(new row = 0; row < rows && row < MAX_FISH_CENTERS; row++)
    {
        new slot = FishCenter_FindSlot();
        if(slot == -1) break;
        cache_get_value_name_int(row, "id", FishCenterData[slot][fcId]);
        cache_get_value_name_int(row, "capacity_kg", FishCenterData[slot][fcCapacity]);
        cache_get_value_name_int(row, "interior", FishCenterData[slot][fcInterior]);
        cache_get_value_name_int(row, "virtual_world", FishCenterData[slot][fcWorld]);
        cache_get_value_name_float(row, "pos_x", FishCenterData[slot][fcX]);
        cache_get_value_name_float(row, "pos_y", FishCenterData[slot][fcY]);
        cache_get_value_name_float(row, "pos_z", FishCenterData[slot][fcZ]);
        FishCenterCount++;
    }
    FishCenter_RefreshGPS();
    return 1;
}

stock FishCenter_Reload()
{
    mysql_tquery(g_SQL, "SELECT id, capacity_kg, pos_x, pos_y, pos_z, interior, virtual_world FROM fish_centers ORDER BY id ASC", "FishCenter_Load");
    return 1;
}

forward FishCenter_CleanupExpired();
public FishCenter_CleanupExpired()
{
    // Run child cleanup first; the deposit header is removed only after its items.
    // UNIX_TIMESTAMP keeps the deadline advancing while players are offline.
    mysql_tquery(g_SQL,
        "DELETE i FROM fish_center_deposit_items i INNER JOIN fish_center_deposits d ON d.id = i.deposit_id WHERE d.expires_at <= UNIX_TIMESTAMP()");
    mysql_tquery(g_SQL, "DELETE FROM fish_center_deposits WHERE expires_at <= UNIX_TIMESTAMP()");
    return 1;
}

hook OnGameModeInit()
{
    FishCenter_Reload();
    FishCenter_CleanupExpired();
    SetTimer("FishCenter_CleanupExpired", 60000, true);
    return 1;
}

CMD:createfc(playerid, params[])
{
    if(pData[playerid][pAdmin] < 6) return PermissionError(playerid);
    new capacity;
    if(isnull(params)) capacity = FISH_CENTER_DEFAULT_CAPACITY;
    else if(sscanf(params, "d", capacity)) return Usage(playerid, "/createfc [capacity_kg]");
    if(capacity < 1) return Error(playerid, "Kapasitas Fish Center minimal 1 kg.");

    new Float:x, Float:y, Float:z, query[512];
    GetPlayerPos(playerid, x, y, z);
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO fish_centers (capacity_kg, pos_x, pos_y, pos_z, interior, virtual_world, created_by, created_at, updated_at) VALUES (%d, %f, %f, %f, %d, %d, '%e', UNIX_TIMESTAMP(), UNIX_TIMESTAMP())",
        capacity, x, y, z, GetPlayerInterior(playerid), GetPlayerVirtualWorld(playerid), pData[playerid][pName]);
    mysql_tquery(g_SQL, query, "FishCenter_OnCreated", "dd", playerid, capacity);
    return 1;
}

forward FishCenter_OnCreated(playerid, capacity);
public FishCenter_OnCreated(playerid, capacity)
{
    if(IsPlayerConnected(playerid))
        Info(playerid, "Fish Center berhasil dibuat dengan kapasitas %d kg. Data lokasi tersimpan di database.", capacity);
    FishCenter_Reload();
    return 1;
}

CMD:editfc(playerid, params[])
{
    if(pData[playerid][pAdmin] < 6) return PermissionError(playerid);
    new centerid, action[16], amount, slot, query[384];
    if(sscanf(params, "ds[16]D(0)", centerid, action, amount))
        return Usage(playerid, "/editfc [id] [location/capacity] [amount]");
    slot = FishCenter_FindById(centerid);
    if(slot == -1) return Error(playerid, "Fish Center ID tidak ditemukan.");

    if(!strcmp(action, "location", true))
    {
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE fish_centers SET pos_x=%f, pos_y=%f, pos_z=%f, interior=%d, virtual_world=%d, updated_at=UNIX_TIMESTAMP() WHERE id=%d",
            x, y, z, GetPlayerInterior(playerid), GetPlayerVirtualWorld(playerid), centerid);
        mysql_tquery(g_SQL, query);
        Info(playerid, "Lokasi Fish Center #%d diperbarui.", centerid);
    }
    else if(!strcmp(action, "capacity", true))
    {
        if(amount < 1) return Error(playerid, "Kapasitas minimal 1 kg.");
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE fish_centers SET capacity_kg=%d, updated_at=UNIX_TIMESTAMP() WHERE id=%d", amount, centerid);
        mysql_tquery(g_SQL, query);
        Info(playerid, "Kapasitas Fish Center #%d diperbarui menjadi %d kg.", centerid, amount);
    }
    else return Usage(playerid, "/editfc [id] [location/capacity] [amount]");
    FishCenter_Reload();
    return 1;
}

CMD:deletefc(playerid, params[])
{
    if(pData[playerid][pAdmin] < 6) return PermissionError(playerid);
    new centerid, query[256];
    if(sscanf(params, "d", centerid)) return Usage(playerid, "/deletefc [id]");
    if(FishCenter_FindById(centerid) == -1) return Error(playerid, "Fish Center ID tidak ditemukan.");
    mysql_format(g_SQL, query, sizeof(query),
        "DELETE i, d FROM fish_center_deposits d LEFT JOIN fish_center_deposit_items i ON i.deposit_id=d.id WHERE d.center_id=%d",
        centerid);
    mysql_tquery(g_SQL, query);
    mysql_format(g_SQL, query, sizeof(query), "DELETE FROM fish_centers WHERE id=%d", centerid);
    mysql_tquery(g_SQL, query);
    Info(playerid, "Fish Center #%d dan data depositnya dihapus.", centerid);
    FishCenter_Reload();
    return 1;
}

CMD:fishcenter(playerid, params[])
{
    new text[2048], line[160], Float:distance, Float:nearest = 999999.0, nearestid = -1;
    for(new i = 0; i < MAX_FISH_CENTERS; i++)
    {
        if(FishCenterData[i][fcId] == 0) continue;
        format(line, sizeof(line), "#%d | Kapasitas %d kg | X: %.1f Y: %.1f Z: %.1f\n",
            FishCenterData[i][fcId], FishCenterData[i][fcCapacity],
            FishCenterData[i][fcX], FishCenterData[i][fcY], FishCenterData[i][fcZ]);
        strcat(text, line);
        distance = GetPlayerDistanceFromPoint(playerid, FishCenterData[i][fcX], FishCenterData[i][fcY], FishCenterData[i][fcZ]);
        if(FishCenterData[i][fcInterior] == GetPlayerInterior(playerid) &&
           FishCenterData[i][fcWorld] == GetPlayerVirtualWorld(playerid) && distance < nearest)
        {
            nearest = distance;
            nearestid = i;
        }
    }
    if(!FishCenterCount) return Error(playerid, "Belum ada Fish Center yang tersedia.");
    ShowPlayerDialog(playerid, 0x7F31, DIALOG_STYLE_LIST, "Fish Center - GPS", text, "GPS Terdekat", "Tutup");
    SetPVarInt(playerid, "FishCenterNearestSlot", nearestid);
    return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid != 0x7F31) return 0;
    if(!response) return 1;
    new slot = GetPVarInt(playerid, "FishCenterNearestSlot");
    if(slot < 0 || slot >= MAX_FISH_CENTERS || FishCenterData[slot][fcId] == 0)
        return Error(playerid, "Lokasi Fish Center tidak tersedia.");
    SetPlayerCheckpoint(playerid, FishCenterData[slot][fcX], FishCenterData[slot][fcY], FishCenterData[slot][fcZ], 4.0);
    Info(playerid, "GPS diarahkan ke Fish Center #%d.", FishCenterData[slot][fcId]);
    return 1;
}
