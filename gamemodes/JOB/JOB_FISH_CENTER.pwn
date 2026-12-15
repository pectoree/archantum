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
new FishCenterPendingId[MAX_PLAYERS];
new FishCenterPendingCenterId[MAX_PLAYERS];
new FishCenterPendingWeight[MAX_PLAYERS];
new FishCenterPendingName[MAX_PLAYERS][MAX_PLAYER_NAME];
new FishCenterPageIds[MAX_PLAYERS][10];
new FishCenterPage[MAX_PLAYERS];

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
    // Delete parent and child rows in one statement to avoid a race between
    // asynchronous queries. UNIX_TIMESTAMP advances while owners are offline.
    mysql_tquery(g_SQL,
        "DELETE d, i FROM fish_center_deposits AS d LEFT JOIN fish_center_deposit_items AS i ON i.deposit_id = d.id WHERE d.expires_at <= UNIX_TIMESTAMP()");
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
    new centerid, action[16], amount, query[384];
    if(sscanf(params, "ds[16]D(0)", centerid, action, amount))
        return Usage(playerid, "/editfc [id] [location/capacity] [amount]");
    if(centerid < 1) return Error(playerid, "ID Fish Center tidak valid.");

    if(!strcmp(action, "location", true))
    {
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE fish_centers SET pos_x=%f, pos_y=%f, pos_z=%f, interior=%d, virtual_world=%d, updated_at=UNIX_TIMESTAMP() WHERE id=%d",
            x, y, z, GetPlayerInterior(playerid), GetPlayerVirtualWorld(playerid), centerid);
        mysql_tquery(g_SQL, query, "FishCenter_OnEdited", "dd", playerid, centerid);
    }
    else if(!strcmp(action, "capacity", true))
    {
        if(amount < 1) return Error(playerid, "Kapasitas minimal 1 kg.");
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE fish_centers SET capacity_kg=%d, updated_at=UNIX_TIMESTAMP() WHERE id=%d", amount, centerid);
        mysql_tquery(g_SQL, query, "FishCenter_OnEdited", "dd", playerid, centerid);
    }
    else return Usage(playerid, "/editfc [id] [location/capacity] [amount]");
    return 1;
}

forward FishCenter_OnEdited(playerid, centerid);
public FishCenter_OnEdited(playerid, centerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(cache_affected_rows() < 1) return Error(playerid, "Fish Center tidak ditemukan atau tidak ada perubahan.");
    Info(playerid, "Data Fish Center #%d berhasil diperbarui.", centerid);
    FishCenter_Reload();
    return 1;
}

CMD:deletefc(playerid, params[])
{
    if(pData[playerid][pAdmin] < 6) return PermissionError(playerid);
    new centerid, query[256];
    if(sscanf(params, "d", centerid)) return Usage(playerid, "/deletefc [id]");
    if(centerid < 1) return Error(playerid, "ID Fish Center tidak valid.");
    mysql_format(g_SQL, query, sizeof(query),
        "DELETE c, d, i FROM fish_centers AS c LEFT JOIN fish_center_deposits AS d ON d.center_id=c.id LEFT JOIN fish_center_deposit_items AS i ON i.deposit_id=d.id WHERE c.id=%d",
        centerid);
    mysql_tquery(g_SQL, query, "FishCenter_OnDeleted", "dd", playerid, centerid);
    return 1;
}

forward FishCenter_OnDeleted(playerid, centerid);
public FishCenter_OnDeleted(playerid, centerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(cache_affected_rows() < 1) return Error(playerid, "Fish Center tidak ditemukan.");
    Info(playerid, "Fish Center #%d dan data depositnya dihapus.", centerid);
    FishCenter_Reload();
    return 1;
}

// Deposit all currently carried fish into a Fish Center. Each deposit expires after 24 hours.
CMD:fcdeposit(playerid, params[])
{
    if(!FishPlayerStockLoaded[playerid])
        return Error(playerid, "Data ikan masih dimuat.");
    if(FishCenterPlayerBusy[playerid])
        return Error(playerid, "Transaksi Fish Center sebelumnya masih diproses.");
    if(pData[playerid][pInFish] != 0)
        return Error(playerid, "Selesaikan aktivitas memancing sebelum menyetorkan ikan.");

    new centerid;
    if(sscanf(params, "d", centerid)) return Usage(playerid, "/fcdeposit [fishcenter_id]");
    if(centerid < 1) return Error(playerid, "ID Fish Center tidak valid.");

    new weight = FishCenter_GetPlayerWeight(playerid);
    if(weight < 1) return Error(playerid, "Anda tidak memiliki ikan untuk disetorkan.");

    FishCenterPlayerBusy[playerid] = true;
    FishCenterPendingId[playerid] = centerid;
    FishCenterPendingCenterId[playerid] = centerid;
    FishCenterPendingWeight[playerid] = weight;
    format(FishCenterPendingName[playerid], MAX_PLAYER_NAME, "%s", pData[playerid][pName]);

    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT capacity_kg, pos_x, pos_y, pos_z, interior, virtual_world, COALESCE((SELECT SUM(total_weight) FROM fish_center_deposits WHERE center_id=%d AND expires_at>UNIX_TIMESTAMP()),0) AS used_kg FROM fish_centers WHERE id=%d",
        centerid, centerid);
    mysql_tquery(g_SQL, query, "FishCenter_OnDepositCapacity", "d", playerid);
    return 1;
}

forward FishCenter_OnDepositCapacity(playerid);
public FishCenter_OnDepositCapacity(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(!cache_num_rows())
    {
        FishCenterPlayerBusy[playerid] = false;
        return Error(playerid, "Fish Center tidak ditemukan di database.");
    }
    new capacity, used, interior, world;
    new Float:x, Float:y, Float:z;
    cache_get_value_name_int(0, "capacity_kg", capacity);
    cache_get_value_name_int(0, "used_kg", used);
    cache_get_value_name_int(0, "interior", interior);
    cache_get_value_name_int(0, "virtual_world", world);
    cache_get_value_name_float(0, "pos_x", x);
    cache_get_value_name_float(0, "pos_y", y);
    cache_get_value_name_float(0, "pos_z", z);
    if(GetPlayerInterior(playerid) != interior || GetPlayerVirtualWorld(playerid) != world ||
       !IsPlayerInRangeOfPoint(playerid, 5.0, x, y, z))
    {
        FishCenterPlayerBusy[playerid] = false;
        return Error(playerid, "Anda harus berada di dekat Fish Center tersebut.");
    }
    new weight = FishCenterPendingWeight[playerid];
    if(used + weight > capacity)
    {
        FishCenterPlayerBusy[playerid] = false;
        return Error(playerid, "Kapasitas Fish Center tidak mencukupi. Sisa kapasitas: %d kg.", capacity - used);
    }

    new query[512];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO fish_center_deposits (center_id, player_id, player_name, total_weight, deposited_at, expires_at) VALUES (%d, %d, '%e', %d, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()+86400)",
        FishCenterPendingId[playerid], pData[playerid][pID], FishCenterPendingName[playerid], weight);
    mysql_tquery(g_SQL, query, "FishCenter_OnDepositCreated", "d", playerid);
    return 1;
}

forward FishCenter_OnDepositCreated(playerid);
public FishCenter_OnDepositCreated(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    new depositid = cache_insert_id();
    if(depositid < 1)
    {
        FishCenterPlayerBusy[playerid] = false;
        return Error(playerid, "Gagal membuat data deposit ikan.");
    }
    FishCenterPendingId[playerid] = depositid;
    new query[512];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO fish_center_deposit_items (deposit_id, species_key, quantity, total_weight) SELECT %d, species_key, quantity, total_weight FROM fish_player_stock WHERE player_id=%d",
        depositid, pData[playerid][pID]);
    mysql_tquery(g_SQL, query, "FishCenter_OnDepositItemsSaved", "d", playerid);
    return 1;
}

forward FishCenter_OnDepositItemsSaved(playerid);
public FishCenter_OnDepositItemsSaved(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(cache_affected_rows() < 1)
    {
        new cleanup[128];
        mysql_format(g_SQL, cleanup, sizeof(cleanup), "DELETE FROM fish_center_deposits WHERE id=%d AND player_id=%d",
            FishCenterPendingId[playerid], pData[playerid][pID]);
        mysql_tquery(g_SQL, cleanup);
        FishCenterPlayerBusy[playerid] = false;
        return Error(playerid, "Tidak ada data ikan yang berhasil dipindahkan. Stok pemain tetap disimpan.");
    }
    new query[160];
    mysql_format(g_SQL, query, sizeof(query), "DELETE FROM fish_player_stock WHERE player_id=%d", pData[playerid][pID]);
    mysql_tquery(g_SQL, query, "FishCenter_OnDepositStockRemoved", "d", playerid);
    return 1;
}

forward FishCenter_OnDepositStockRemoved(playerid);
public FishCenter_OnDepositStockRemoved(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    for(new i = 0; i < 10; i++)
    {
        FishPlayerQuantity[playerid][i] = 0;
        FishPlayerWeight[playerid][i] = 0;
    }
    FishCenterPlayerBusy[playerid] = false;
    Info(playerid, "Berhasil menyetorkan %d kg ikan ke Fish Center #%d. Berlaku 24 jam.",
        FishCenterPendingWeight[playerid], FishCenterPendingCenterId[playerid]);
    return 1;
}

// Withdraw only a deposit owned by the requesting character.
CMD:fcwithdraw(playerid, params[])
{
    if(FishCenterPlayerBusy[playerid]) return Error(playerid, "Transaksi Fish Center sebelumnya masih diproses.");
    new depositid;
    if(sscanf(params, "d", depositid)) return Usage(playerid, "/fcwithdraw [deposit_id]");
    FishCenterPlayerBusy[playerid] = true;
    FishCenterPendingId[playerid] = depositid;

    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT id FROM fish_center_deposits WHERE id=%d AND player_id=%d AND expires_at>UNIX_TIMESTAMP()",
        depositid, pData[playerid][pID]);
    mysql_tquery(g_SQL, query, "FishCenter_OnWithdrawCheck", "d", playerid);
    return 1;
}

forward FishCenter_OnWithdrawCheck(playerid);
public FishCenter_OnWithdrawCheck(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(!cache_num_rows())
    {
        FishCenterPlayerBusy[playerid] = false;
        return Error(playerid, "Deposit tidak ditemukan, sudah kedaluwarsa, atau bukan milik Anda.");
    }
    new query[512];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO fish_player_stock (player_id, species_key, quantity, total_weight) SELECT %d, species_key, quantity, total_weight FROM fish_center_deposit_items WHERE deposit_id=%d ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity), total_weight=total_weight+VALUES(total_weight)",
        pData[playerid][pID], FishCenterPendingId[playerid]);
    mysql_tquery(g_SQL, query, "FishCenter_OnWithdrawStockAdded", "d", playerid);
    return 1;
}

forward FishCenter_OnWithdrawStockAdded(playerid);
public FishCenter_OnWithdrawStockAdded(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "DELETE d, i FROM fish_center_deposits AS d LEFT JOIN fish_center_deposit_items AS i ON i.deposit_id=d.id WHERE d.id=%d AND d.player_id=%d",
        FishCenterPendingId[playerid], pData[playerid][pID]);
    mysql_tquery(g_SQL, query, "FishCenter_OnWithdrawFinished", "d", playerid);
    return 1;
}

forward FishCenter_OnWithdrawFinished(playerid);
public FishCenter_OnWithdrawFinished(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    FishCenterPlayerBusy[playerid] = false;
    Fish_LoadPlayerStock(playerid);
    Info(playerid, "Deposit Fish Center berhasil ditarik. Stok ikan sedang diperbarui.");
    return 1;
}

CMD:fcinfo(playerid, params[])
{
    new centerid, query[256];
    if(sscanf(params, "d", centerid)) return Usage(playerid, "/fcinfo [fishcenter_id]");
    if(centerid < 1) return Error(playerid, "ID Fish Center tidak valid.");
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT c.capacity_kg, COALESCE(SUM(d.total_weight),0) AS used_kg, COUNT(DISTINCT d.player_id) AS player_count, COUNT(d.id) AS deposit_count, MIN(d.expires_at - UNIX_TIMESTAMP()) AS next_expiry_seconds FROM fish_centers c LEFT JOIN fish_center_deposits d ON d.center_id=c.id AND d.expires_at>UNIX_TIMESTAMP() WHERE c.id=%d GROUP BY c.id",
        centerid);
    mysql_tquery(g_SQL, query, "FishCenter_OnInfo", "dd", playerid, centerid);
    return 1;
}

forward FishCenter_OnInfo(playerid, centerid);
public FishCenter_OnInfo(playerid, centerid)
{
    if(!IsPlayerConnected(playerid) || !cache_num_rows()) return 1;
    new capacity, used, players, deposits, expirySeconds;
    cache_get_value_name_int(0, "capacity_kg", capacity);
    cache_get_value_name_int(0, "used_kg", used);
    cache_get_value_name_int(0, "player_count", players);
    cache_get_value_name_int(0, "deposit_count", deposits);
    cache_get_value_name_int(0, "next_expiry_seconds", expirySeconds);
    Info(playerid, "Fish Center #%d | Stok %d/%d kg | Sisa %d kg | Pemilik deposit: %d | Deposit aktif: %d",
        centerid, used, capacity, capacity-used, players, deposits);
    if(expirySeconds > 0) Info(playerid, "Deposit terdekat kedaluwarsa dalam %d menit.", expirySeconds/60);
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT player_name, total_weight, (expires_at - UNIX_TIMESTAMP()) AS remaining_seconds FROM fish_center_deposits WHERE center_id=%d AND expires_at>UNIX_TIMESTAMP() ORDER BY expires_at ASC",
        centerid);
    mysql_tquery(g_SQL, query, "FishCenter_OnInfoDeposits", "d", playerid);
    return 1;
}

forward FishCenter_OnInfoDeposits(playerid);
public FishCenter_OnInfoDeposits(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(!cache_num_rows()) return Info(playerid, "Belum ada pemain yang menitipkan ikan di Fish Center ini.");
    new name[MAX_PLAYER_NAME], weight, remainingSeconds;
    for(new row = 0; row < cache_num_rows(); row++)
    {
        cache_get_value_name(row, "player_name", name);
        cache_get_value_name_int(row, "total_weight", weight);
        cache_get_value_name_int(row, "remaining_seconds", remainingSeconds);
        Info(playerid, "%s | %d kg | tersisa %d menit", name, weight, remainingSeconds/60);
    }
    return 1;
}

CMD:fishcenter(playerid, params[])
{
    new page = 1;
    if(!isnull(params) && sscanf(params, "d", page))
        return Usage(playerid, "/fishcenter [halaman]");
    if(page < 1) page = 1;
    FishCenterPage[playerid] = page;

    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT id, capacity_kg, pos_x, pos_y, pos_z FROM fish_centers ORDER BY id ASC LIMIT 10 OFFSET %d",
        (page - 1) * 10);
    mysql_tquery(g_SQL, query, "FishCenter_OnGPSPage", "dd", playerid, page);
    return 1;
}

forward FishCenter_OnGPSPage(playerid, page);
public FishCenter_OnGPSPage(playerid, page)
{
    if(!IsPlayerConnected(playerid)) return 1;
    new rows = cache_num_rows();
    if(!rows) return Error(playerid, "Tidak ada Fish Center pada halaman ini.");
    new text[1024], line[128], centerid, capacity;
    for(new i = 0; i < 10; i++) FishCenterPageIds[playerid][i] = 0;
    for(new row = 0; row < rows && row < 10; row++)
    {
        cache_get_value_name_int(row, "id", centerid);
        cache_get_value_name_int(row, "capacity_kg", capacity);
        FishCenterPageIds[playerid][row] = centerid;
        format(line, sizeof(line), "#%d | Kapasitas %d kg\n", centerid, capacity);
        strcat(text, line);
    }
    format(line, sizeof(line), "\nHalaman %d. Gunakan /fishcenter %d untuk halaman berikutnya.", page, page + 1);
    strcat(text, line);
    ShowPlayerDialog(playerid, 0x7F31, DIALOG_STYLE_LIST, "Fish Center - Pilih GPS", text, "Arahkan", "Tutup");
    return 1;
}

forward FishCenter_OnGPSSelected(playerid, centerid);
public FishCenter_OnGPSSelected(playerid, centerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(!cache_num_rows()) return Error(playerid, "Lokasi Fish Center tidak ditemukan.");
    new Float:x, Float:y, Float:z;
    cache_get_value_name_float(0, "pos_x", x);
    cache_get_value_name_float(0, "pos_y", y);
    cache_get_value_name_float(0, "pos_z", z);
    SetPlayerCheckpoint(playerid, x, y, z, 4.0);
    Info(playerid, "GPS diarahkan ke Fish Center #%d.", centerid);
    return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid != 0x7F31) return 0;
    if(!response) return 1;
    if(listitem < 0 || listitem >= 10) return 1;
    new centerid = FishCenterPageIds[playerid][listitem];
    if(centerid < 1) return Error(playerid, "Fish Center tidak tersedia pada halaman ini.");
    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT pos_x, pos_y, pos_z FROM fish_centers WHERE id=%d", centerid);
    mysql_tquery(g_SQL, query, "FishCenter_OnGPSSelected", "dd", playerid, centerid);
    return 1;
}
