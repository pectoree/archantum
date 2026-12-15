// Archantum Fish Center - persistent multi-location system with transactional deposits and withdrawals.
#define FISH_CENTER_DEFAULT_CAPACITY (GetMaxPlayers() * 5000)

new FishCenterPendingId[MAX_PLAYERS];
new FishCenterPendingCenterId[MAX_PLAYERS];
new FishCenterPendingWeight[MAX_PLAYERS];
new FishCenterPendingName[MAX_PLAYERS][MAX_PLAYER_NAME];
new FishCenterPendingPlayerDbId[MAX_PLAYERS];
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

    return 1;
}

// Deposit all carried fish in one transactional multi-statement query.
// The Fish Center row is locked before checking capacity, serializing deposits per center.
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
    if(weight < 1 || !FishCenter_PlayerHasStock(playerid))
        return Error(playerid, "Anda tidak memiliki ikan untuk disetorkan.");

    FishCenterPlayerBusy[playerid] = true;
    FishCenterPendingId[playerid] = centerid;
    FishCenterPendingCenterId[playerid] = centerid;
    FishCenterPendingWeight[playerid] = weight;
    FishCenterPendingPlayerDbId[playerid] = pData[playerid][pID];
    format(FishCenterPendingName[playerid], MAX_PLAYER_NAME, "%s", pData[playerid][pName]);

    new query[2048];
    mysql_format(g_SQL, query, sizeof(query),
        "START TRANSACTION; "
        "SELECT id FROM fish_centers WHERE id=%d FOR UPDATE; "
        "SET @fc_deposit_id=0; "
        "INSERT INTO fish_center_deposits (center_id, player_id, player_name, total_weight, deposited_at, expires_at) "
        "SELECT c.id, %d, '%e', SUM(s.total_weight), UNIX_TIMESTAMP(), UNIX_TIMESTAMP()+86400 "
        "FROM fish_centers c INNER JOIN fish_player_stock s ON s.player_id=%d "
        "WHERE c.id=%d AND "
        "COALESCE((SELECT SUM(d.total_weight) FROM fish_center_deposits d "
        "WHERE d.center_id=c.id AND d.expires_at>UNIX_TIMESTAMP()),0) + "
        "COALESCE(SUM(s.total_weight),0) <= c.capacity_kg GROUP BY c.id; "
        "SET @fc_inserted=ROW_COUNT(); "
        "SET @fc_deposit_id=IF(@fc_inserted>0,LAST_INSERT_ID(),0); "
        "INSERT INTO fish_center_deposit_items (deposit_id, species_key, quantity, total_weight) "
        "SELECT @fc_deposit_id, species_key, quantity, total_weight FROM fish_player_stock "
        "WHERE player_id=%d AND @fc_deposit_id>0; "
        "SET @fc_item_count=ROW_COUNT(); "
        "DELETE FROM fish_player_stock WHERE player_id=%d AND @fc_deposit_id>0 AND @fc_item_count>0; "
        "SET @fc_stock_removed=ROW_COUNT(); "
        "DELETE FROM fish_center_deposits WHERE id=@fc_deposit_id AND @fc_item_count=0; "
        "COMMIT; "
        "SELECT @fc_deposit_id AS deposit_id, @fc_item_count AS item_count, "
        "@fc_stock_removed AS stock_removed;",
        centerid, pData[playerid][pID], FishCenterPendingName[playerid],
        pData[playerid][pID], centerid, pData[playerid][pID], pData[playerid][pID]);
    mysql_tquery(g_SQL, query, "FishCenter_OnDepositTransaction", "dd",
        playerid, pData[playerid][pID]);
    return 1;
}

forward FishCenter_OnDepositTransaction(playerid, playerdbid);
public FishCenter_OnDepositTransaction(playerid, playerdbid)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid ||
       FishCenterPendingPlayerDbId[playerid] != playerdbid) return 1;

    new depositid, itemcount, stockremoved;
    if(cache_num_rows())
    {
        cache_get_value_name_int(0, "deposit_id", depositid);
        cache_get_value_name_int(0, "item_count", itemcount);
        cache_get_value_name_int(0, "stock_removed", stockremoved);
    }
    FishCenterPlayerBusy[playerid] = false;

    if(depositid < 1 || itemcount < 1 || stockremoved < 1)
        return Error(playerid, "Setoran dibatalkan: Fish Center tidak ditemukan, kapasitas penuh, atau stok berubah.");

    for(new i = 0; i < 10; i++)
    {
        FishPlayerQuantity[playerid][i] = 0;
        FishPlayerWeight[playerid][i] = 0;
    }
    Info(playerid, "Berhasil menyetorkan %d kg ikan ke Fish Center #%d. Berlaku 24 jam.",
        FishCenterPendingWeight[playerid], FishCenterPendingCenterId[playerid]);
    return 1;
}

// Withdraw only an unexpired deposit owned by the requesting character.
// The deposit row is locked so two simultaneous withdrawals cannot duplicate stock.
CMD:fcwithdraw(playerid, params[])
{
    if(!FishPlayerStockLoaded[playerid])
        return Error(playerid, "Data ikan masih dimuat.");
    if(FishCenterPlayerBusy[playerid])
        return Error(playerid, "Transaksi Fish Center sebelumnya masih diproses.");

    new depositid;
    if(sscanf(params, "d", depositid)) return Usage(playerid, "/fcwithdraw [deposit_id]");
    if(depositid < 1) return Error(playerid, "ID deposit tidak valid.");

    FishCenterPlayerBusy[playerid] = true;
    FishCenterPendingId[playerid] = depositid;
    FishCenterPendingPlayerDbId[playerid] = pData[playerid][pID];

    new query[1536];
    mysql_format(g_SQL, query, sizeof(query),
        "START TRANSACTION; "
        "SET @fc_deposit_id=0; "
        "SELECT id INTO @fc_deposit_id FROM fish_center_deposits "
        "WHERE id=%d AND player_id=%d AND expires_at>UNIX_TIMESTAMP() FOR UPDATE; "
        "INSERT INTO fish_player_stock (player_id, species_key, quantity, total_weight) "
        "SELECT %d, species_key, quantity, total_weight FROM fish_center_deposit_items "
        "WHERE deposit_id=@fc_deposit_id AND @fc_deposit_id>0 "
        "ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity), "
        "total_weight=total_weight+VALUES(total_weight); "
        "SET @fc_restored=ROW_COUNT(); "
        "DELETE d, i FROM fish_center_deposits d "
        "LEFT JOIN fish_center_deposit_items i ON i.deposit_id=d.id "
        "WHERE d.id=@fc_deposit_id AND d.player_id=%d AND @fc_restored>0; "
        "SET @fc_deleted=ROW_COUNT(); "
        "COMMIT; "
        "SELECT @fc_deposit_id AS deposit_id, @fc_restored AS restored_rows, "
        "@fc_deleted AS deleted_rows;",
        depositid, pData[playerid][pID], pData[playerid][pID], pData[playerid][pID]);
    mysql_tquery(g_SQL, query, "FishCenter_OnWithdrawTransaction", "dd",
        playerid, pData[playerid][pID]);
    return 1;
}

forward FishCenter_OnWithdrawTransaction(playerid, playerdbid);
public FishCenter_OnWithdrawTransaction(playerid, playerdbid)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid ||
       FishCenterPendingPlayerDbId[playerid] != playerdbid) return 1;

    new depositid, restoredrows, deletedrows;
    if(cache_num_rows())
    {
        cache_get_value_name_int(0, "deposit_id", depositid);
        cache_get_value_name_int(0, "restored_rows", restoredrows);
        cache_get_value_name_int(0, "deleted_rows", deletedrows);
    }
    FishCenterPlayerBusy[playerid] = false;

    if(depositid < 1 || restoredrows < 1 || deletedrows < 1)
        return Error(playerid, "Penarikan gagal: deposit tidak ditemukan, kedaluwarsa, atau bukan milik Anda.");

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
    if(!IsPlayerConnected(playerid)) return 1;
    if(!cache_num_rows()) return Error(playerid, "Fish Center tidak ditemukan.");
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
