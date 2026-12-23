// Archantum Public Box Item recovery system.
#include <YSI_Coding\y_hooks>

#define MAX_BOX_ITEM_LOCATIONS 500
#define BOX_ITEM_GPS_DIALOG (0x7F32)

new BoxItemIds[MAX_BOX_ITEM_LOCATIONS];
new Float:BoxItemPosX[MAX_BOX_ITEM_LOCATIONS];
new Float:BoxItemPosY[MAX_BOX_ITEM_LOCATIONS];
new Float:BoxItemPosZ[MAX_BOX_ITEM_LOCATIONS];
new BoxItemInterior[MAX_BOX_ITEM_LOCATIONS];
new BoxItemWorld[MAX_BOX_ITEM_LOCATIONS];
new STREAMER_TAG_PICKUP:BoxItemPickups[MAX_BOX_ITEM_LOCATIONS];
new STREAMER_TAG_3D_TEXT_LABEL:BoxItemLabels[MAX_BOX_ITEM_LOCATIONS];
new BoxItemLoadedCount;
new BoxItemRentalQuery[256];
new BoxItemListIds[MAX_PLAYERS][12];
new bool:BoxItemRentalPending[MAX_PRIVATE_VEHICLE];
new BoxItemRentalDbId[MAX_PRIVATE_VEHICLE];
new BoxItemRentalInventoryCount[MAX_PRIVATE_VEHICLE];
new BoxItemRentalFishCount[MAX_PRIVATE_VEHICLE];
new BoxItemRentalJunkCount[MAX_PRIVATE_VEHICLE];
new Float:BoxItemRentalX[MAX_PRIVATE_VEHICLE];
new Float:BoxItemRentalY[MAX_PRIVATE_VEHICLE];
new Float:BoxItemRentalZ[MAX_PRIVATE_VEHICLE];
new BoxItemRentalError[MAX_PRIVATE_VEHICLE][128];
new BoxItemRentalRetryAfter[MAX_PRIVATE_VEHICLE];
new bool:BoxItemRentalVerifyBusy[MAX_PRIVATE_VEHICLE];
new bool:BoxItemRentalRollbackPending[MAX_PRIVATE_VEHICLE];
new BoxItemRentalStartAt[MAX_PRIVATE_VEHICLE];

new BoxItemRentalOwner[MAX_PRIVATE_VEHICLE], BoxItemRentalModel[MAX_PRIVATE_VEHICLE], BoxItemRentalItems[MAX_PRIVATE_VEHICLE];
new bool:BoxItemRentalNoticeLoading[MAX_PLAYERS];
new bool:BoxItemInsurancePending[MAX_PRIVATE_VEHICLE];
new BoxItemInsurancePlayer[MAX_PRIVATE_VEHICLE];
new BoxItemInsuranceDbId[MAX_PRIVATE_VEHICLE];
new BoxItemInsuranceOwner[MAX_PRIVATE_VEHICLE];
new BoxItemInsuranceExpected[MAX_PRIVATE_VEHICLE];
new BoxItemInsuranceInventoryCount[MAX_PRIVATE_VEHICLE];
new BoxItemInsuranceFishCount[MAX_PRIVATE_VEHICLE];
new BoxItemInsuranceJunkCount[MAX_PRIVATE_VEHICLE];
new BoxItemInsuranceDeleteStage[MAX_PRIVATE_VEHICLE];
new BoxItemInsuranceError[MAX_PRIVATE_VEHICLE][128];
new bool:BoxItemInsuranceVerifyBusy[MAX_PRIVATE_VEHICLE];
new bool:BoxItemInsuranceRollbackPending[MAX_PRIVATE_VEHICLE];
new BoxItemInsuranceStartAt[MAX_PRIVATE_VEHICLE];


new bool:BoxItemClaimBusy[MAX_PLAYERS];
new bool:BoxItemClaimVerifyBusy[MAX_PLAYERS];
new bool:BoxItemClaimRollbackPending[MAX_PLAYERS];
new BoxItemClaimPlayer = INVALID_PLAYER_ID;
new bool:BoxItemClaimInventoryAdded[MAX_PLAYERS];
new BoxItemClaimError[MAX_PLAYERS][128];
new BoxItemClaimId[MAX_PLAYERS];
new BoxItemClaimOwnerId[MAX_PLAYERS];
new BoxItemClaimFee[MAX_PLAYERS];
new BoxItemClaimQuantity[MAX_PLAYERS];
new BoxItemClaimModel[MAX_PLAYERS];
new BoxItemClaimWeight[MAX_PLAYERS];
new BoxItemClaimTakeWeight[MAX_PLAYERS];
new BoxItemClaimTakeQuantity[MAX_PLAYERS];
new BoxItemClaimName[MAX_PLAYERS][32];
new BoxItemClaimSpecies[MAX_PLAYERS][32];
new BoxItemClaimJunk[MAX_PLAYERS][24];
new BoxItemGpsIds[MAX_PLAYERS][20];
new BoxItemGpsPage[MAX_PLAYERS];

stock BoxItem_GetNearestLocation(playerid)
{
    new nearest = -1;
    new Float:bestDistance = 999999.0;
    for(new i = 0; i < BoxItemLoadedCount; i++)
    {
        if(BoxItemWorld[i] != GetPlayerVirtualWorld(playerid) ||
            BoxItemInterior[i] != GetPlayerInterior(playerid)) continue;
        new Float:distance = GetPlayerDistanceFromPoint(playerid,
            BoxItemPosX[i], BoxItemPosY[i], BoxItemPosZ[i]);
        if(distance < bestDistance)
        {
            bestDistance = distance;
            nearest = i;
        }
    }
    return nearest;
}

stock BoxItem_ShowNearestGPS(playerid)
{
    new slot = BoxItem_GetNearestLocation(playerid);
    if(slot == -1) return Error(playerid, "Belum ada titik Box Item pada lokasi ini.");
    DisablePlayerRaceCheckpoint(playerid);
    SetPlayerRaceCheckpoint(playerid, 1, BoxItemPosX[slot], BoxItemPosY[slot],
        BoxItemPosZ[slot], 0.0, 0.0, 0.0, 3.5);
    SendClientMessageEx(playerid, COLOR_GREEN, "GPS diarahkan ke Box Item #%d (%s).",
        BoxItemIds[slot], GetLocation(BoxItemPosX[slot], BoxItemPosY[slot], BoxItemPosZ[slot]));
    return 1;
}

stock BoxItem_LoadLocations()
{
    mysql_tquery(g_SQL, "SELECT id, box_name, retrieval_fee, pos_x, pos_y, pos_z, interior, virtual_world FROM box_item_locations ORDER BY id ASC", "BoxItem_OnLocationsLoaded");
    return 1;
}

forward BoxItem_OnLocationsLoaded();
public BoxItem_OnLocationsLoaded()
{
    for(new i = 0; i < BoxItemLoadedCount; i++)
    {
        if(IsValidDynamicPickup(BoxItemPickups[i])) DestroyDynamicPickup(BoxItemPickups[i]);
        if(IsValidDynamic3DTextLabel(BoxItemLabels[i])) DestroyDynamic3DTextLabel(BoxItemLabels[i]);
        BoxItemPickups[i] = STREAMER_TAG_PICKUP:INVALID_STREAMER_ID;
        BoxItemLabels[i] = STREAMER_TAG_3D_TEXT_LABEL:INVALID_STREAMER_ID;
        BoxItemIds[i] = 0;
    }
    BoxItemLoadedCount = 0;

    new rows = cache_num_rows();
    for(new row = 0; row < rows && BoxItemLoadedCount < MAX_BOX_ITEM_LOCATIONS; row++)
    {
        new slot = BoxItemLoadedCount;
        new name[48], fee, interior, world;
        new Float:x, Float:y, Float:z;
        cache_get_value_name_int(row, "id", BoxItemIds[slot]);
        cache_get_value_name(row, "box_name", name);
        cache_get_value_name_int(row, "retrieval_fee", fee);
        cache_get_value_name_float(row, "pos_x", x);
        cache_get_value_name_float(row, "pos_y", y);
        cache_get_value_name_float(row, "pos_z", z);
        cache_get_value_name_int(row, "interior", interior);
        cache_get_value_name_int(row, "virtual_world", world);
        BoxItemPosX[slot] = x;
        BoxItemPosY[slot] = y;
        BoxItemPosZ[slot] = z;
        BoxItemInterior[slot] = interior;
        BoxItemWorld[slot] = world;
        BoxItemPickups[slot] = CreateDynamicPickup(1271, 23, x, y, z, world, interior);
        new label[160];
        format(label, sizeof(label), "[%s #%d]\\n{FFFFFF}Biaya pengambilan: {00FF00}$%s\\n{FFFFFF}Gunakan /boxitem", name, BoxItemIds[slot], FormatMoney(fee));
        BoxItemLabels[slot] = CreateDynamic3DTextLabel(label, COLOR_YELLOW, x, y, z + 0.35, 12.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1, world, interior);
        BoxItemLoadedCount++;
    }
    if(rows > MAX_BOX_ITEM_LOCATIONS)
        printf("[BOX ITEM] Warning: only first %d locations are loaded.", MAX_BOX_ITEM_LOCATIONS);
    return 1;
}

forward BoxItem_CleanupExpired();
public BoxItem_CleanupExpired()
{
    mysql_tquery(g_SQL, "DELETE FROM box_item_items WHERE expires_at<=UNIX_TIMESTAMP()");
    return 1;
}

hook OnPlayerConnect(playerid)
{
    BoxItemClaimBusy[playerid] = false;
    BoxItemRentalNoticeLoading[playerid] = false;
    for(new i = 0; i < 12; i++) BoxItemListIds[playerid][i] = 0;
    return 1;
}

hook OnGameModeInit()
{
    SetTimer("BoxItem_CleanupExpired", 60000, true);
    return 1;
}

public OnPlayerPickUpDynamicPickup(playerid, STREAMER_TAG_PICKUP:pickupid)
{
    return 1;
}

CMD:createboxitem(playerid, params[])
{
    if(pData[playerid][pAdmin] < 6) return PermissionError(playerid);
    new fee, name[48], query[512];
    if(sscanf(params, "dS()[48]", fee, name))
        return Usage(playerid, "/createboxitem [biaya] [nama box]");
    if(fee < 0 || fee > 100000000) return Error(playerid, "Biaya tidak valid.");
    if(isnull(name)) format(name, sizeof(name), "Public Box Item");
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO box_item_locations (box_name, retrieval_fee, pos_x, pos_y, pos_z, interior, virtual_world, created_by, created_at, updated_at) VALUES ('%e', %d, %f, %f, %f, %d, %d, '%e', UNIX_TIMESTAMP(), UNIX_TIMESTAMP())",
        name, fee, x, y, z, GetPlayerInterior(playerid), GetPlayerVirtualWorld(playerid), pData[playerid][pName]);
    mysql_tquery(g_SQL, query, "BoxItem_OnCreated", "d", playerid);
    return 1;
}

forward BoxItem_OnCreated(playerid);
public BoxItem_OnCreated(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(cache_affected_rows() < 1) return Error(playerid, "Box Item gagal dibuat.");
    new id = cache_insert_id();
    BoxItem_LoadLocations();
    SendClientMessageEx(playerid, COLOR_GREEN, "Box Item #%d berhasil dibuat. GPS publik otomatis diperbarui.", id);
    return 1;
}

CMD:editboxitem(playerid, params[])
{
    if(pData[playerid][pAdmin] < 6) return PermissionError(playerid);
    new id, action[16], value[128], query[512];
    if(sscanf(params, "ds[16]S()[128]", id, action, value))
        return Usage(playerid, "/editboxitem [id] [location/fee/name] [value]");
    if(id < 1) return Error(playerid, "ID Box Item tidak valid.");
    if(!strcmp(action, "location", true))
    {
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE box_item_locations SET pos_x=%f, pos_y=%f, pos_z=%f, interior=%d, virtual_world=%d, updated_at=UNIX_TIMESTAMP() WHERE id=%d",
            x, y, z, GetPlayerInterior(playerid), GetPlayerVirtualWorld(playerid), id);
    }
    else if(!strcmp(action, "fee", true))
    {
        new fee = strval(value);
        if(fee < 0 || fee > 100000000) return Error(playerid, "Biaya tidak valid.");
        mysql_format(g_SQL, query, sizeof(query), "UPDATE box_item_locations SET retrieval_fee=%d, updated_at=UNIX_TIMESTAMP() WHERE id=%d", fee, id);
    }
    else if(!strcmp(action, "name", true))
    {
        if(isnull(value)) return Error(playerid, "Nama Box Item tidak boleh kosong.");
        mysql_format(g_SQL, query, sizeof(query), "UPDATE box_item_locations SET box_name='%e', updated_at=UNIX_TIMESTAMP() WHERE id=%d", value, id);
    }
    else return Usage(playerid, "/editboxitem [id] [location/fee/name] [value]");
    mysql_tquery(g_SQL, query, "BoxItem_OnEdited", "dd", playerid, id);
    return 1;
}

forward BoxItem_OnEdited(playerid, id);
public BoxItem_OnEdited(playerid, id)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(cache_affected_rows() < 1) return Error(playerid, "Box Item tidak ditemukan atau tidak ada perubahan.");
    BoxItem_LoadLocations();
    SendClientMessageEx(playerid, COLOR_GREEN, "Box Item #%d berhasil diperbarui.", id);
    return 1;
}

CMD:deleteboxitem(playerid, params[])
{
    if(pData[playerid][pAdmin] < 6) return PermissionError(playerid);
    new id, query[256];
    if(sscanf(params, "d", id)) return Usage(playerid, "/deleteboxitem [id]");
    if(id < 1) return Error(playerid, "ID Box Item tidak valid.");
    mysql_format(g_SQL, query, sizeof(query),
        "DELETE FROM box_item_locations WHERE id=%d AND NOT EXISTS (SELECT 1 FROM box_item_items WHERE box_id=%d)",
        id, id);
    mysql_tquery(g_SQL, query, "BoxItem_OnDeleted", "dd", playerid, id);
    return 1;
}

forward BoxItem_OnDeleted(playerid, id);
public BoxItem_OnDeleted(playerid, id)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(cache_affected_rows() < 1) return Error(playerid, "Lokasi tidak ditemukan atau masih menyimpan barang pemain.");
    BoxItem_LoadLocations();
    SendClientMessageEx(playerid, COLOR_GREEN, "Box Item #%d berhasil dihapus.", id);
    return 1;
}

stock BoxItem_ShowGPS(playerid, page = 1)
{
    if(page < 1) page = 1;
    BoxItemGpsPage[playerid] = page;
    new query[256];
    mysql_format(g_SQL, query, sizeof(query), "SELECT id, box_name, pos_x, pos_y, pos_z FROM box_item_locations ORDER BY id ASC LIMIT 19 OFFSET %d", (page - 1) * 19);
    mysql_tquery(g_SQL, query, "BoxItem_OnGPSLoaded", "dd", playerid, page);
    return 1;
}

forward BoxItem_OnGPSLoaded(playerid, page);
public BoxItem_OnGPSLoaded(playerid, page)
{
    if(!IsPlayerConnected(playerid)) return 1;
    new rows = cache_num_rows(), text[1200], line[128], name[48], id;
    if(!rows)
    {
        if(page > 1) return Error(playerid, "Tidak ada halaman Box Item berikutnya.");
        return Error(playerid, "Belum ada lokasi Box Item.");
    }
    for(new i = 0; i < 20; i++) BoxItemGpsIds[playerid][i] = 0;
    for(new row = 0; row < rows && row < 19; row++)
    {
        cache_get_value_name_int(row, "id", id);
        cache_get_value_name(row, "box_name", name);
        BoxItemGpsIds[playerid][row] = id;
        format(line, sizeof(line), "#%d | %s\n", id, name);
        strcat(text, line);
    }
    BoxItemGpsIds[playerid][19] = -1;
    strcat(text, "Halaman berikutnya...\n");
    ShowPlayerDialog(playerid, BOX_ITEM_GPS_DIALOG, DIALOG_STYLE_LIST, "GPS PUBLIC - BOX ITEM", text, "Arahkan", "Tutup");
    return 1;
}

forward BoxItem_OnGPSSelected(playerid, id);
public BoxItem_OnGPSSelected(playerid, id)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(!cache_num_rows()) return Error(playerid, "Lokasi Box Item tidak ditemukan.");
    new Float:x, Float:y, Float:z;
    cache_get_value_name_float(0, "pos_x", x);
    cache_get_value_name_float(0, "pos_y", y);
    cache_get_value_name_float(0, "pos_z", z);
    SetPlayerCheckpoint(playerid, x, y, z, 4.0);
    SendClientMessageEx(playerid, COLOR_GREEN, "GPS diarahkan ke Box Item #%d.", id);
    return 1;
}


stock BoxItem_ShowMyFish(playerid)
{
    new query[320];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT i.id, i.species_key, i.item_quantity, i.total_weight, i.expires_at, l.id AS box_id, l.retrieval_fee FROM box_item_items i INNER JOIN box_item_locations l ON l.id=i.box_id WHERE i.owner_id=%d AND i.item_type='fish' AND i.source_type IN ('rental','insurance') AND i.expires_at>UNIX_TIMESTAMP() ORDER BY i.id ASC LIMIT 12",
        pData[playerid][pID]);
    return mysql_tquery(g_SQL, query, "BoxItem_OnMyFishItems", "d", playerid);
}

forward BoxItem_OnMyFishItems(playerid);
public BoxItem_OnMyFishItems(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    new rows = cache_num_rows(), itemid, boxid, quantity, weight, fee, expiry, species[32], line[160], text[1800], totalWeight;
    if(!rows) return Error(playerid, "Tidak ada Fish from Box Item yang tersedia. Barang mungkin sudah diambil atau kedaluwarsa.");
    format(text, sizeof(text), "Jenis Ikan\tBox ID\tJumlah\tBerat\tBiaya\n");
    for(new row = 0; row < rows; row++)
    {
        cache_get_value_name_int(row, "id", itemid);
        cache_get_value_name_int(row, "box_id", boxid);
        BoxItemListIds[playerid][row] = itemid;
        cache_get_value_name(row, "species_key", species);
        cache_get_value_name_int(row, "item_quantity", quantity);
        cache_get_value_name_int(row, "total_weight", weight);
        cache_get_value_name_int(row, "retrieval_fee", fee);
        cache_get_value_name_int(row, "expires_at", expiry);
        totalWeight += weight;
        format(line, sizeof(line), "%s\t#%d\t%d ekor\t%d kg\t$%s\n", species, boxid, quantity, weight, FormatMoney(fee));
        strcat(text, line);
    }
    format(line, sizeof(line), "TOTAL IKAN\t-\t-\t%d kg\t-\n", totalWeight);
    strcat(text, line);
    return ShowPlayerDialog(playerid, 0x7F33, DIALOG_STYLE_TABLIST_HEADERS, "Fish from Box Item", text, "Ambil", "Tutup");
}

CMD:boxitem(playerid, params[])
{
    if(!isnull(params)) return Usage(playerid, "/boxitem");
    new slot = BoxItem_GetNearestLocation(playerid);
    if(slot == -1) return Error(playerid, "Tidak ada titik Box Item yang tersedia.");
    new id = BoxItemIds[slot], query[384];
    if(GetPlayerDistanceFromPoint(playerid, BoxItemPosX[slot], BoxItemPosY[slot], BoxItemPosZ[slot]) > 5.0)
        return Error(playerid, "Kamu harus berada di dekat titik Box Item.");
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT i.id, i.item_type, i.item_name, i.item_quantity, i.species_key, i.total_weight, i.expires_at, l.retrieval_fee FROM box_item_items i INNER JOIN box_item_locations l ON l.id=i.box_id WHERE i.box_id=%d AND i.owner_id=%d AND i.expires_at>UNIX_TIMESTAMP() ORDER BY i.id ASC LIMIT 12",
        id, pData[playerid][pID]);
    mysql_tquery(g_SQL, query, "BoxItem_OnPlayerItems", "dd", playerid, id);
    return 1;
}

forward BoxItem_OnPlayerItems(playerid, id);
public BoxItem_OnPlayerItems(playerid, id)
{
    if(!IsPlayerConnected(playerid)) return 1;
    new rows = cache_num_rows(), itemid, quantity, weight, expiry, fee, totalFishWeight, type[16], name[32], species[32], line[160], text[1500];
    if(!rows) return Error(playerid, "Tidak ada barang milikmu di Box Item #%d.", id);
    format(text, sizeof(text), "Jenis\tJumlah\tBerat\tBiaya\n");
    for(new row = 0; row < rows; row++)
    {
        cache_get_value_name_int(row, "id", itemid);
        BoxItemListIds[playerid][row] = itemid;
        cache_get_value_name(row, "item_type", type);
        cache_get_value_name(row, "item_name", name);
        cache_get_value_name(row, "species_key", species);
        cache_get_value_name_int(row, "item_quantity", quantity);
        cache_get_value_name_int(row, "total_weight", weight);
        cache_get_value_name_int(row, "expires_at", expiry);
        cache_get_value_name_int(row, "retrieval_fee", fee);
        if(!strcmp(type, "fish", true))
        {
            totalFishWeight += weight;
            format(line, sizeof(line), "%s\t%d ekor\t%d kg\t$%s\n", species, quantity, weight, FormatMoney(fee));
        }
        else format(line, sizeof(line), "%s\t%d\t%d g\t$%s\n", name, quantity, weight, FormatMoney(fee));
        strcat(text, line);
    }
    format(line, sizeof(line), "TOTAL IKAN\t-\t%d kg\t-\n", totalFishWeight);
    strcat(text, line);
    ShowPlayerDialog(playerid, 0x7F33, DIALOG_STYLE_TABLIST_HEADERS, "Box Item - Pilih Barang", text, "Ambil", "Tutup");
    return 1;
}

stock BoxItem_StartClaim(playerid, id)
{
    if(id < 1) return Error(playerid, "ID barang tidak valid.");
    if(BoxItemClaimBusy[playerid]) return Error(playerid, "Pengambilan barang sedang diproses.");
    if(g_FishSQL == MYSQL_INVALID_HANDLE) return Error(playerid, "Koneksi penyimpanan ikan belum tersedia.");
    if(FishStorageTransactionBusy || FishCargoTransactionBusy || FishCenterTransactionBusy || FishSellTransactionBusy)
        return Error(playerid, "Transaksi penyimpanan ikan lain sedang diproses.");
    BoxItemClaimBusy[playerid] = true;
    BoxItemClaimPlayer = playerid;
    FishStorageTransactionOwner = FISH_TXN_BOX_CLAIM;
    FishStorageTransactionBusy = true;
    BoxItemClaimId[playerid] = id;
    BoxItemClaimOwnerId[playerid] = pData[playerid][pID];
    BoxItemClaimTakeWeight[playerid] = 0;
    BoxItemClaimTakeQuantity[playerid] = 0;
    BoxItemClaimInventoryAdded[playerid] = false;
    BoxItemClaimError[playerid][0] = EOS;
    if(!mysql_tquery(g_FishSQL, "START TRANSACTION", "BoxItem_OnClaimTxnStart", "d", playerid))
    {
        BoxItemClaimBusy[playerid] = false;
        BoxItemClaimPlayer = INVALID_PLAYER_ID;
        FishStorageTransaction_End(FISH_TXN_BOX_CLAIM);
        return Error(playerid, "Transaksi Box Item tidak dapat dimulai.");
    }
    return 1;
}

CMD:takeboxitem(playerid, params[])
{
    if(!isnull(params)) return Usage(playerid, "/takeboxitem");
    return callcmd::boxitem(playerid, "");
}

forward BoxItem_OnClaimTxnStart(playerid);
public BoxItem_OnClaimTxnStart(playerid)
{
    if(!IsPlayerConnected(playerid))
    {
        mysql_tquery(g_FishSQL, "ROLLBACK", "BoxItem_OnClaimRollback", "d", playerid);
        return 1;
    }
    new query[512];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT i.id, i.item_type, i.item_name, i.item_model, i.item_quantity, i.species_key, i.total_weight, i.junk_key, l.retrieval_fee FROM box_item_items i INNER JOIN box_item_locations l ON l.id=i.box_id WHERE i.id=%d AND i.owner_id=%d AND i.expires_at>UNIX_TIMESTAMP() FOR UPDATE",
        BoxItemClaimId[playerid], pData[playerid][pID]);
    mysql_tquery(g_FishSQL, query, "BoxItem_OnClaimLoaded", "dd", playerid, BoxItemClaimId[playerid]);
    return 1;
}

stock BoxItem_AbortClaim(playerid, const message[])
{
    if(BoxItemClaimRollbackPending[playerid]) return 1;
    format(BoxItemClaimError[playerid], 128, "%s", message);
    BoxItemClaimRollbackPending[playerid] = true;
    mysql_tquery(g_FishSQL, "ROLLBACK", "BoxItem_OnClaimRollback", "d", playerid);
    return 1;
}

forward BoxItem_OnClaimRollback(playerid);
public BoxItem_OnClaimRollback(playerid)
{
    FishStorageTransaction_End(FISH_TXN_BOX_CLAIM);
    if(playerid >= 0 && playerid < MAX_PLAYERS)
    {
        BoxItemClaimVerifyBusy[playerid] = false;
        BoxItemClaimRollbackPending[playerid] = false;
    }
    if(playerid >= 0 && playerid < MAX_PLAYERS)
    {
        if(IsPlayerConnected(playerid) && BoxItemClaimInventoryAdded[playerid])
            Inventory_Remove(playerid, BoxItemClaimName[playerid], BoxItemClaimQuantity[playerid]);
        BoxItemClaimInventoryAdded[playerid] = false;
        BoxItemClaimBusy[playerid] = false;
    }
    if(BoxItemClaimPlayer == playerid) BoxItemClaimPlayer = INVALID_PLAYER_ID;
    if(!IsPlayerConnected(playerid)) return 1;
    return Error(playerid, "%s", BoxItemClaimError[playerid]);
}

forward BoxItem_OnClaimLoaded(playerid, id);
public BoxItem_OnClaimLoaded(playerid, id)
{
    if(!IsPlayerConnected(playerid))
    {
        mysql_tquery(g_FishSQL, "ROLLBACK", "BoxItem_OnClaimRollback", "d", playerid);
        return 1;
    }
    if(!cache_num_rows())
    {
        return BoxItem_AbortClaim(playerid, "Barang tidak ditemukan, bukan milikmu, atau sudah kedaluwarsa.");
    }
    new type[16];
    cache_get_value_name(0, "item_type", type);
    cache_get_value_name(0, "item_name", BoxItemClaimName[playerid]);
    cache_get_value_name(0, "species_key", BoxItemClaimSpecies[playerid]);
    cache_get_value_name(0, "junk_key", BoxItemClaimJunk[playerid]);
    cache_get_value_name_int(0, "item_model", BoxItemClaimModel[playerid]);
    cache_get_value_name_int(0, "item_quantity", BoxItemClaimQuantity[playerid]);
    cache_get_value_name_int(0, "total_weight", BoxItemClaimWeight[playerid]);
    cache_get_value_name_int(0, "retrieval_fee", BoxItemClaimFee[playerid]);
    BoxItemClaimId[playerid] = id;
    if(GetPlayerMoney(playerid) < BoxItemClaimFee[playerid])
    {
        return BoxItem_AbortClaim(playerid, "Uang tunai tidak cukup untuk membayar biaya pengambilan.");
    }
    if(!strcmp(type, "fish", true))
    {
        new freeWeight = 500 - Fish_GetPlayerWeight(playerid);
        if(freeWeight <= 0)
        {
            return BoxItem_AbortClaim(playerid, "Kapasitas ikan 500 kg sudah penuh.");
        }
        BoxItemClaimTakeWeight[playerid] = (BoxItemClaimWeight[playerid] < freeWeight) ?
            BoxItemClaimWeight[playerid] : freeWeight;
        if(BoxItemClaimTakeWeight[playerid] >= BoxItemClaimWeight[playerid])
            BoxItemClaimTakeQuantity[playerid] = BoxItemClaimQuantity[playerid];
        else
        {
            BoxItemClaimTakeQuantity[playerid] =
                (BoxItemClaimQuantity[playerid] * BoxItemClaimTakeWeight[playerid]) / BoxItemClaimWeight[playerid];
            if(BoxItemClaimTakeQuantity[playerid] < 1) BoxItemClaimTakeQuantity[playerid] = 1;
            if(BoxItemClaimTakeQuantity[playerid] > BoxItemClaimQuantity[playerid])
                BoxItemClaimTakeQuantity[playerid] = BoxItemClaimQuantity[playerid];
        }
    }
    if(!strcmp(type, "inventory", true))
    {
        if(Inventory_Add(playerid, BoxItemClaimName[playerid], BoxItemClaimModel[playerid], BoxItemClaimQuantity[playerid]) == -1)
        {
            return BoxItem_AbortClaim(playerid, "Inventory penuh. Kosongkan slot terlebih dahulu.");
        }
        BoxItemClaimInventoryAdded[playerid] = true;
        BoxItem_ClaimDelete(playerid);
    }
    else if(!strcmp(type, "fish", true))
    {
        new query[512];
        mysql_format(g_FishSQL, query, sizeof(query),
            "INSERT INTO fish_player_stock (player_id, species_key, quantity, total_weight) VALUES (%d, '%e', %d, %d) ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity), total_weight=total_weight+VALUES(total_weight)",
            pData[playerid][pID], BoxItemClaimSpecies[playerid], BoxItemClaimTakeQuantity[playerid], BoxItemClaimTakeWeight[playerid]);
        mysql_tquery(g_FishSQL, query, "BoxItem_OnClaimStored", "d", playerid);
    }
    else if(!strcmp(type, "junk", true))
    {
        new query[384];
        mysql_format(g_FishSQL, query, sizeof(query),
            "INSERT INTO fish_player_junk (player_id, junk_key, quantity) VALUES (%d, '%e', %d) ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity)",
            pData[playerid][pID], BoxItemClaimJunk[playerid], BoxItemClaimQuantity[playerid]);
        mysql_tquery(g_FishSQL, query, "BoxItem_OnClaimStored", "d", playerid);
    }
    else
    {
        return BoxItem_AbortClaim(playerid, "Tipe barang tidak dikenal.");
    }
    return 1;
}

forward BoxItem_OnClaimStored(playerid);
public BoxItem_OnClaimStored(playerid)
{
    if(!IsPlayerConnected(playerid))
    {
        mysql_tquery(g_FishSQL, "ROLLBACK", "BoxItem_OnClaimRollback", "d", playerid);
        return 1;
    }
    if(cache_affected_rows() < 1)
    {
        return BoxItem_AbortClaim(playerid, "Gagal memindahkan barang ke inventory.");
    }
    BoxItem_ClaimDelete(playerid);
    return 1;
}

stock BoxItem_ClaimDelete(playerid)
{
    new query[384];
    if(BoxItemClaimTakeWeight[playerid] < BoxItemClaimWeight[playerid] &&
        BoxItemClaimTakeWeight[playerid] > 0)
    {
        mysql_format(g_FishSQL, query, sizeof(query),
            "UPDATE box_item_items SET item_quantity=item_quantity-%d, total_weight=total_weight-%d WHERE id=%d AND owner_id=%d AND expires_at>UNIX_TIMESTAMP() AND item_quantity>=%d AND total_weight>=%d",
            BoxItemClaimTakeQuantity[playerid], BoxItemClaimTakeWeight[playerid],
            BoxItemClaimId[playerid], pData[playerid][pID],
            BoxItemClaimTakeQuantity[playerid], BoxItemClaimTakeWeight[playerid]);
    }
    else
    {
        mysql_format(g_FishSQL, query, sizeof(query),
            "DELETE FROM box_item_items WHERE id=%d AND owner_id=%d AND expires_at>UNIX_TIMESTAMP()",
            BoxItemClaimId[playerid], pData[playerid][pID]);
    }
    mysql_tquery(g_FishSQL, query, "BoxItem_OnClaimDeleted", "d", playerid);
    return 1;
}

forward BoxItem_OnClaimDeleted(playerid);
public BoxItem_OnClaimDeleted(playerid)
{
    if(!IsPlayerConnected(playerid))
    {
        mysql_tquery(g_FishSQL, "ROLLBACK", "BoxItem_OnClaimRollback", "d", playerid);
        return 1;
    }
    if(cache_affected_rows() < 1)
        return BoxItem_AbortClaim(playerid, "Barang gagal diambil dari Box Item. Transaksi dibatalkan.");
    mysql_tquery(g_FishSQL, "COMMIT", "BoxItem_OnClaimCommitted", "d", playerid);
    return 1;
}

stock BoxItem_CompleteClaim(playerid)
{
    FishStorageTransaction_End(FISH_TXN_BOX_CLAIM);
    if(playerid >= 0 && playerid < MAX_PLAYERS)
    {
        BoxItemClaimBusy[playerid] = false;
        BoxItemClaimInventoryAdded[playerid] = false;
        BoxItemClaimVerifyBusy[playerid] = false;
        BoxItemClaimRollbackPending[playerid] = false;
    }
    if(BoxItemClaimPlayer == playerid) BoxItemClaimPlayer = INVALID_PLAYER_ID;
    if(!IsPlayerConnected(playerid)) return 1;
    GivePlayerMoneyEx(playerid, -BoxItemClaimFee[playerid]);
    new govQuery[256];
    mysql_format(g_SQL,govQuery,sizeof(govQuery),"CALL Faction_CreditGovTreasury(%d,%d,'BOX_ITEM_RETRIEVAL')",
        BoxItemClaimFee[playerid],pData[playerid][pID]);
    mysql_tquery(g_SQL,govQuery);
    Fish_LoadPlayerStock(playerid);
    SendClientMessageEx(playerid, COLOR_GREEN, "Barang berhasil diambil. Biaya $%s telah dibayarkan ke server.", FormatMoney(BoxItemClaimFee[playerid]));
    return 1;
}

stock BoxItem_VerifyClaimCommit(playerid)
{
    if(playerid < 0 || playerid >= MAX_PLAYERS ||
        !BoxItemClaimBusy[playerid] || BoxItemClaimVerifyBusy[playerid] ||
        !FishStorageTransaction_IsOwner(FISH_TXN_BOX_CLAIM))
        return 0;

    BoxItemClaimVerifyBusy[playerid] = true;
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT item_quantity, total_weight FROM box_item_items WHERE id=%d AND owner_id=%d LIMIT 1",
        BoxItemClaimId[playerid], BoxItemClaimOwnerId[playerid]);
    if(!mysql_tquery(g_SQL, query, "BoxItem_OnClaimCommitVerified", "d", playerid))
    {
        BoxItemClaimVerifyBusy[playerid] = false;
        print("[BOX ITEM] Claim commit verification could not be queued; transaction remains locked.");
        return 0;
    }
    return 1;
}

forward BoxItem_OnClaimCommitVerified(playerid);
public BoxItem_OnClaimCommitVerified(playerid)
{
    if(playerid < 0 || playerid >= MAX_PLAYERS || !BoxItemClaimBusy[playerid])
        return 1;
    BoxItemClaimVerifyBusy[playerid] = false;
    if(mysql_errno(g_SQL) != 0)
    {
        print("[BOX ITEM] Claim commit verification failed; transaction remains quarantined.");
        return 1;
    }

    new bool:partial = (BoxItemClaimTakeWeight[playerid] > 0 &&
        BoxItemClaimTakeWeight[playerid] < BoxItemClaimWeight[playerid]);
    new expectedQuantity = BoxItemClaimQuantity[playerid] - BoxItemClaimTakeQuantity[playerid];
    new expectedWeight = BoxItemClaimWeight[playerid] - BoxItemClaimTakeWeight[playerid];

    if(!partial && cache_num_rows() == 0)
    {
        print("[BOX ITEM] Claim COMMIT verified: source row was removed.");
        return BoxItem_CompleteClaim(playerid);
    }

    if(partial && cache_num_rows() == 1)
    {
        new currentQuantity, currentWeight;
        cache_get_value_name_int(0, "item_quantity", currentQuantity);
        cache_get_value_name_int(0, "total_weight", currentWeight);
        if(currentQuantity == expectedQuantity && currentWeight == expectedWeight)
        {
            print("[BOX ITEM] Partial claim COMMIT verified from primary database.");
            return BoxItem_CompleteClaim(playerid);
        }
        if(currentQuantity == BoxItemClaimQuantity[playerid] &&
            currentWeight == BoxItemClaimWeight[playerid])
        {
            return BoxItem_AbortClaim(playerid,
                "Transaksi Box Item tidak tersimpan. Barang tetap berada di Box Item.");
        }
    }
    else if(!partial && cache_num_rows() == 1)
    {
        new currentQuantity, currentWeight;
        cache_get_value_name_int(0, "item_quantity", currentQuantity);
        cache_get_value_name_int(0, "total_weight", currentWeight);
        if(currentQuantity == BoxItemClaimQuantity[playerid] &&
            currentWeight == BoxItemClaimWeight[playerid])
        {
            return BoxItem_AbortClaim(playerid,
                "Transaksi Box Item tidak tersimpan. Barang tetap berada di Box Item.");
        }
    }

    printf("[BOX ITEM] Claim commit has unexpected source state; owner lock retained for reconciliation (expected remaining=%d/%d).",
        expectedQuantity, expectedWeight);
    return 1;
}

forward BoxItem_OnClaimCommitted(playerid);
public BoxItem_OnClaimCommitted(playerid)
{
    if(mysql_errno(g_FishSQL) != 0)
    {
        print("[BOX ITEM] Claim COMMIT status uncertain; verifying the source item.");
        return BoxItem_VerifyClaimCommit(playerid);
    }
    return BoxItem_CompleteClaim(playerid);
}

// Rental expiry transfer: preserve legacy trunk items, fish cargo, and fishing junk.
hook OnPlayerSpawn(playerid)
{
    if(pData[playerid][pID] < 1 || BoxItemRentalNoticeLoading[playerid]) return 1;
    BoxItemRentalNoticeLoading[playerid] = true;
    new query[192];
    mysql_format(g_SQL, query, sizeof(query), "SELECT vehicle_model, transferred_items FROM rental_expiry_notices WHERE owner_id=%d AND delivered_at=0 ORDER BY id ASC", pData[playerid][pID]);
    if(!mysql_tquery(g_SQL, query, "BoxItem_OnRentalNoticesLoaded", "dd", playerid, pData[playerid][pID])) BoxItemRentalNoticeLoading[playerid] = false;
    return 1;
}
forward BoxItem_OnRentalNoticesLoaded(playerid, ownerid);
public BoxItem_OnRentalNoticesLoaded(playerid, ownerid)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != ownerid) return 1;
    BoxItemRentalNoticeLoading[playerid] = false;
    if(mysql_errno(g_SQL) != 0) return 1;
    new rows = cache_num_rows(), model, items, query[160];
    for(new row = 0; row < rows; row++)
    {
        cache_get_value_name_int(row, "vehicle_model", model);
        cache_get_value_name_int(row, "transferred_items", items);
        SendClientMessageEx(playerid, COLOR_YELLOW, "[RENTAL] Masa sewa %s telah habis saat kamu offline. %d barang/kargo kendaraan telah dipindahkan ke Box Item.", GetVehicleModelName(model), items);
    }
    if(rows > 0)
    {
        mysql_format(g_SQL, query, sizeof(query), "UPDATE rental_expiry_notices SET delivered_at=UNIX_TIMESTAMP() WHERE owner_id=%d AND delivered_at=0", ownerid);
        mysql_tquery(g_SQL, query);
    }
    return 1;
}
stock BoxItem_NotifyRentalOwner(ownerid, model, items, noticeid)
{
    foreach(new playerid : Player)
    {
        if(!IsPlayerConnected(playerid) || pData[playerid][pID] != ownerid || !pData[playerid][IsLoggedIn]) continue;
        SendClientMessageEx(playerid, COLOR_YELLOW, "[RENTAL] Masa sewa %s telah habis. %d barang/kargo kendaraan telah dipindahkan ke Box Item.", GetVehicleModelName(model), items);
        new query[160];
        mysql_format(g_SQL, query, sizeof(query), "UPDATE rental_expiry_notices SET delivered_at=UNIX_TIMESTAMP() WHERE id=%d AND owner_id=%d AND delivered_at=0", noticeid, ownerid);
        mysql_tquery(g_SQL, query);
        return 1;
    }
    return 0;
}
forward BoxItem_OnRentalNoticeCreated(ownerid, model, items);
public BoxItem_OnRentalNoticeCreated(ownerid, model, items)
{
    if(mysql_errno(g_SQL) != 0 || cache_affected_rows() < 1)
    {
        printf("[BOX ITEM] Failed to persist rental expiry notice for owner=%d model=%d.", ownerid, model);
        return 1;
    }
    new noticeid = cache_insert_id();
    if(noticeid > 0) BoxItem_NotifyRentalOwner(ownerid, model, items, noticeid);
    return 1;
}


// If no Box Item location exists, the rental vehicle is kept until an admin creates one.

stock BoxItem_InsuranceRelease(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE) return 0;
    BoxItemInsurancePending[index] = false;
    BoxItemInsurancePlayer[index] = INVALID_PLAYER_ID;
    BoxItemInsuranceDbId[index] = 0;
    BoxItemInsuranceDeleteStage[index] = 0;
    BoxItemInsuranceVerifyBusy[index] = false;
    BoxItemInsuranceRollbackPending[index] = false;
    FishStorageTransaction_End(FISH_TXN_BOX_INSURE);
    return 1;
}

stock BoxItem_InsuranceAbort(index, const message[])
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemInsurancePending[index]) return 0;
    if(BoxItemInsuranceRollbackPending[index]) return 1;
    format(BoxItemInsuranceError[index], 128, "%s", message);
    BoxItemInsuranceRollbackPending[index] = true;
    if(!mysql_tquery(g_FishSQL, "ROLLBACK", "BoxItem_OnInsuranceRollback", "d", index))
    {
        BoxItemInsuranceRollbackPending[index] = false;
        print("[BOX ITEM] Insurance transfer rollback could not be queued; storage lock retained.");
        return 0;
    }
    return 1;
}

stock BoxItem_CompleteInsuranceClaim(playerid, index, dbid)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        pvData[index][cID] != dbid || pvData[index][cClaim] != 1)
        return 0;

    pvData[index][cClaim] = 0;
    pvData[index][cParkid] = -1;
    OnPlayerVehicleRespawn(index);
    pvData[index][cPosX] = 1527.21;
    pvData[index][cPosY] = -2165.95;
    pvData[index][cPosZ] = 13.54;
    pvData[index][cPosA] = 265.04;
    SetValidVehicleHealth(pvData[index][cVeh], 2500);
    SetVehiclePos(pvData[index][cVeh], 1527.21, -2165.95, 13.54);
    SetVehicleZAngle(pvData[index][cVeh], 265.04);
    SetVehicleFuel(pvData[index][cVeh], 100);

    if(IsPlayerConnected(playerid))
        SendClientMessageEx(playerid, COLOR_GREEN,
            "Kendaraan berhasil diklaim. Seluruh isi bagasi telah dipindahkan ke Box Item.");
    return 1;
}

stock BoxItem_StartInsuranceClaim(playerid, index)
{
    if(!IsPlayerConnected(playerid) || index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !Iter_Contains(PVehicles, index))
        return Error(playerid, "Data kendaraan asuransi tidak valid.");
    if(pvData[index][cOwner] != pData[playerid][pID] ||
        pvData[index][cClaim] != 1 || pvData[index][cVeh] != 0)
        return Error(playerid, "Kendaraan ini bukan kendaraan asuransi milikmu.");
    if(BoxItemInsurancePending[index])
        return Error(playerid, "Pemindahan isi bagasi kendaraan ini sedang diproses.");
    if(g_FishSQL == MYSQL_INVALID_HANDLE)
        return Error(playerid, "Koneksi database Box Item tidak tersedia.");
    if(FishStorageTransactionBusy || FishCargoTransactionBusy || FishCenterTransactionBusy)
        return Error(playerid, "Transaksi storage lain sedang berjalan. Coba klaim kembali.");

    BoxItemInsurancePending[index] = true;
    BoxItemInsurancePlayer[index] = playerid;
    BoxItemInsuranceDbId[index] = pvData[index][cID];
    BoxItemInsuranceOwner[index] = pvData[index][cOwner];
    BoxItemInsuranceExpected[index] = 0;
    BoxItemInsuranceInventoryCount[index] = 0;
    BoxItemInsuranceFishCount[index] = 0;
    BoxItemInsuranceJunkCount[index] = 0;
    BoxItemInsuranceDeleteStage[index] = 0;
    BoxItemInsuranceVerifyBusy[index] = false;
    BoxItemInsuranceRollbackPending[index] = false;
    BoxItemInsuranceStartAt[index] = gettime() - 1;
    FishStorageTransactionOwner = FISH_TXN_BOX_INSURE;
    FishStorageTransactionBusy = true;

    if(!mysql_tquery(g_FishSQL, "START TRANSACTION", "BoxItem_OnInsuranceStarted", "d", index))
    {
        BoxItem_InsuranceRelease(index);
        return Error(playerid, "Transaksi klaim kendaraan tidak dapat dimulai.");
    }
    return 1;
}

forward BoxItem_OnInsuranceStarted(index);
public BoxItem_OnInsuranceStarted(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemInsurancePending[index]) return 1;
    if(mysql_errno(g_FishSQL) != 0)
        return BoxItem_InsuranceAbort(index, "Transaksi klaim kendaraan gagal dimulai.");

    new query[768];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT v.owner AS owner_id, (SELECT COUNT(*) FROM carstorage WHERE itemVehicle=v.id) AS inventory_count, (SELECT COUNT(*) FROM fish_vehicle_cargo WHERE vehicle_db_id=v.id) AS fish_count, (SELECT COUNT(*) FROM fish_vehicle_junk WHERE vehicle_db_id=v.id) AS junk_count FROM vehicle v WHERE v.id=%d FOR UPDATE",
        BoxItemInsuranceDbId[index]);
    if(!mysql_tquery(g_FishSQL, query, "BoxItem_OnInsVehLocked", "d", index))
        return BoxItem_InsuranceAbort(index, "Gagal mengunci data kendaraan asuransi.");
    return 1;
}

forward BoxItem_OnInsVehLocked(index);
public BoxItem_OnInsVehLocked(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemInsurancePending[index]) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_num_rows() != 1)
        return BoxItem_InsuranceAbort(index, "Data kendaraan tidak ditemukan. Isi bagasi tidak diubah.");

    new ownerid, inventoryCount, fishCount, junkCount;
    cache_get_value_name_int(0, "owner_id", ownerid);
    cache_get_value_name_int(0, "inventory_count", inventoryCount);
    cache_get_value_name_int(0, "fish_count", fishCount);
    cache_get_value_name_int(0, "junk_count", junkCount);

    if(ownerid != BoxItemInsuranceOwner[index] ||
        pvData[index][cID] != BoxItemInsuranceDbId[index] ||
        pvData[index][cClaim] != 1)
        return BoxItem_InsuranceAbort(index, "Kepemilikan atau status asuransi kendaraan berubah.");

    BoxItemInsuranceInventoryCount[index] = inventoryCount;
    BoxItemInsuranceFishCount[index] = fishCount;
    BoxItemInsuranceJunkCount[index] = junkCount;
    BoxItemInsuranceExpected[index] = inventoryCount + fishCount + junkCount;

    if(BoxItemInsuranceExpected[index] == 0)
    {
        if(!mysql_tquery(g_FishSQL, "COMMIT", "BoxItem_OnInsuranceCommitted", "d", index))
            return BoxItem_InsuranceAbort(index, "Commit klaim kendaraan gagal dimulai.");
        return 1;
    }

    new query[4096], temp[4096];
    mysql_format(g_FishSQL, query, sizeof(query),
        "INSERT INTO box_item_items (box_id, owner_id, item_type, source_type, item_name, item_model, item_quantity, species_key, total_weight, junk_key, created_at, expires_at) SELECT (SELECT id FROM box_item_locations ORDER BY POW(pos_x-%f,2)+POW(pos_y-%f,2)+POW(pos_z-%f,2) LIMIT 1), v.owner, 'inventory', 'insurance', s.itemName, s.itemModel, s.itemQuantity, '', (CASE s.itemName WHEN 'Backpack' THEN 1200 WHEN 'Tas' THEN 1200 WHEN 'GPS' THEN 250 WHEN 'Phone' THEN 180 WHEN 'Medkit' THEN 1000 WHEN 'Portable Radio' THEN 350 WHEN 'Mask' THEN 150 WHEN 'Snack' THEN 150 WHEN 'Water' THEN 600 WHEN 'Sprunk' THEN 600 WHEN 'Rolling Paper' THEN 5 WHEN 'Rolled Weed' THEN 10 WHEN 'Weed' THEN 1 WHEN 'Component' THEN 100 WHEN 'Weed Seed' THEN 2 WHEN '9mm Luger' THEN 12 WHEN '12 Gauge' THEN 45 WHEN '9mm Silenced Schematic' THEN 50 WHEN 'Shotgun Schematic' THEN 50 WHEN '9mm Silenced Material' THEN 250 WHEN 'Shotgun Material' THEN 250 WHEN 'Fuel Can' THEN 1200 WHEN 'Fish Rod' THEN 1800 WHEN 'Bait' THEN 20 WHEN 'Fried Chicken' THEN 350 WHEN 'Pizza Stack' THEN 500 WHEN 'Patty Burger' THEN 300 WHEN 'Boombox' THEN 2500 WHEN 'Medicine' THEN 20 WHEN 'Antidepressant' THEN 20 WHEN 'Marijuana' THEN 1 WHEN 'Cocaine' THEN 1 WHEN 'Muriatic' THEN 1 WHEN 'Ephedrine' THEN 1 WHEN 'Meth' THEN 1 WHEN 'Daging' THEN 500 WHEN 'Daging Sapi Mentah' THEN 500 WHEN 'Susu' THEN 1000 WHEN 'Milk' THEN 1000 WHEN 'Susu Olah' THEN 500 WHEN 'Ikan' THEN 1000 WHEN 'Potongan Daging Sapi' THEN 250 WHEN 'Kemasan Daging Sapi' THEN 600 WHEN 'Big Burger' THEN 400 WHEN 'Steak' THEN 450 WHEN 'Roti' THEN 250 WHEN 'Bandage' THEN 50 WHEN 'Clip Pistol' THEN 180 WHEN 'Clip Rifle' THEN 450 WHEN 'Bomb' THEN 1500 WHEN 'Seed' THEN 2 WHEN 'Potato' THEN 1000 WHEN 'Orange' THEN 1000 WHEN 'Wheat' THEN 1000 ELSE 1 END) * s.itemQuantity, '', UNIX_TIMESTAMP(), UNIX_TIMESTAMP()+172800 FROM carstorage s INNER JOIN vehicle v ON v.id=s.itemVehicle WHERE s.itemVehicle=%d AND EXISTS (SELECT 1 FROM box_item_locations)",
        pvData[index][cPosX], pvData[index][cPosY], pvData[index][cPosZ],
        BoxItemInsuranceDbId[index]);
    mysql_format(g_FishSQL, temp, sizeof(temp),
        "%s UNION ALL SELECT (SELECT id FROM box_item_locations ORDER BY POW(pos_x-%f,2)+POW(pos_y-%f,2)+POW(pos_z-%f,2) LIMIT 1), v.owner, 'fish', 'insurance', 'Fish Cargo', 0, s.quantity, s.species_key, s.total_weight, '', UNIX_TIMESTAMP(), UNIX_TIMESTAMP()+172800 FROM fish_vehicle_cargo s INNER JOIN vehicle v ON v.id=s.vehicle_db_id WHERE s.vehicle_db_id=%d AND EXISTS (SELECT 1 FROM box_item_locations)",
        query, pvData[index][cPosX], pvData[index][cPosY], pvData[index][cPosZ],
        BoxItemInsuranceDbId[index]);
    format(query, sizeof(query), "%s", temp);
    mysql_format(g_FishSQL, temp, sizeof(temp),
        "%s UNION ALL SELECT (SELECT id FROM box_item_locations ORDER BY POW(pos_x-%f,2)+POW(pos_y-%f,2)+POW(pos_z-%f,2) LIMIT 1), v.owner, 'junk', 'insurance', 'Fishing Junk', 0, s.quantity, '', 0, s.junk_key, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()+172800 FROM fish_vehicle_junk s INNER JOIN vehicle v ON v.id=s.vehicle_db_id WHERE s.vehicle_db_id=%d AND EXISTS (SELECT 1 FROM box_item_locations)",
        query, pvData[index][cPosX], pvData[index][cPosY], pvData[index][cPosZ],
        BoxItemInsuranceDbId[index]);
    format(query, sizeof(query), "%s", temp);

    if(!mysql_tquery(g_FishSQL, query, "BoxItem_OnInsItemsInserted", "d", index))
        return BoxItem_InsuranceAbort(index, "Gagal memindahkan item bagasi ke Box Item.");
    return 1;
}

forward BoxItem_OnInsItemsInserted(index);
public BoxItem_OnInsItemsInserted(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemInsurancePending[index]) return 1;
    if(mysql_errno(g_FishSQL) != 0 ||
        cache_affected_rows() != BoxItemInsuranceExpected[index])
        return BoxItem_InsuranceAbort(index, "Tidak semua isi bagasi berhasil dipindahkan. Klaim dibatalkan.");

    if(BoxItemInsuranceInventoryCount[index] > 0)
    {
        new query[192];
        mysql_format(g_FishSQL, query, sizeof(query),
            "DELETE FROM carstorage WHERE itemVehicle=%d", BoxItemInsuranceDbId[index]);
        if(!mysql_tquery(g_FishSQL, query, "BoxItem_OnInsInvDeleted", "d", index))
            return BoxItem_InsuranceAbort(index, "Gagal menghapus salinan item bagasi kendaraan.");
        return 1;
    }
    return BoxItem_InsuranceDeleteFish(index);
}

stock BoxItem_InsuranceDeleteFish(index)
{
    if(BoxItemInsuranceFishCount[index] > 0)
    {
        new query[192];
        mysql_format(g_FishSQL, query, sizeof(query),
            "DELETE FROM fish_vehicle_cargo WHERE vehicle_db_id=%d",
            BoxItemInsuranceDbId[index]);
        if(!mysql_tquery(g_FishSQL, query, "BoxItem_OnInsuranceFishDeleted", "d", index))
            return BoxItem_InsuranceAbort(index, "Gagal menghapus salinan muatan ikan.");
        return 1;
    }
    return BoxItem_InsuranceDeleteJunk(index);
}

forward BoxItem_OnInsInvDeleted(index);
public BoxItem_OnInsInvDeleted(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemInsurancePending[index]) return 1;
    if(mysql_errno(g_FishSQL) != 0 ||
        cache_affected_rows() != BoxItemInsuranceInventoryCount[index])
        return BoxItem_InsuranceAbort(index, "Penghapusan item kendaraan gagal. Transaksi dibatalkan.");
    return BoxItem_InsuranceDeleteFish(index);
}

forward BoxItem_OnInsuranceFishDeleted(index);
public BoxItem_OnInsuranceFishDeleted(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemInsurancePending[index]) return 1;
    if(mysql_errno(g_FishSQL) != 0 ||
        cache_affected_rows() != BoxItemInsuranceFishCount[index])
        return BoxItem_InsuranceAbort(index, "Penghapusan muatan ikan gagal. Transaksi dibatalkan.");
    return BoxItem_InsuranceDeleteJunk(index);
}

stock BoxItem_InsuranceDeleteJunk(index)
{
    if(BoxItemInsuranceJunkCount[index] > 0)
    {
        new query[192];
        mysql_format(g_FishSQL, query, sizeof(query),
            "DELETE FROM fish_vehicle_junk WHERE vehicle_db_id=%d",
            BoxItemInsuranceDbId[index]);
        if(!mysql_tquery(g_FishSQL, query, "BoxItem_OnInsuranceJunkDeleted", "d", index))
            return BoxItem_InsuranceAbort(index, "Gagal menghapus salinan fishing junk.");
        return 1;
    }
    if(!mysql_tquery(g_FishSQL, "COMMIT", "BoxItem_OnInsuranceCommitted", "d", index))
        return BoxItem_InsuranceAbort(index, "Commit klaim kendaraan gagal dimulai.");
    return 1;
}

forward BoxItem_OnInsuranceJunkDeleted(index);
public BoxItem_OnInsuranceJunkDeleted(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemInsurancePending[index]) return 1;
    if(mysql_errno(g_FishSQL) != 0 ||
        cache_affected_rows() != BoxItemInsuranceJunkCount[index])
        return BoxItem_InsuranceAbort(index, "Penghapusan fishing junk gagal. Transaksi dibatalkan.");
    if(!mysql_tquery(g_FishSQL, "COMMIT", "BoxItem_OnInsuranceCommitted", "d", index))
        return BoxItem_InsuranceAbort(index, "Commit klaim kendaraan gagal dimulai.");
    return 1;
}

stock BoxItem_CompleteInsuranceTx(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemInsurancePending[index]) return 0;
    new playerid = BoxItemInsurancePlayer[index];
    new dbid = BoxItemInsuranceDbId[index];
    BoxItem_InsuranceRelease(index);
    BoxItem_CompleteInsuranceClaim(playerid, index, dbid);
    return 1;
}

stock BoxItem_VerifyInsCommit(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemInsurancePending[index] || BoxItemInsuranceVerifyBusy[index] ||
        !FishStorageTransaction_IsOwner(FISH_TXN_BOX_INSURE))
        return 0;

    BoxItemInsuranceVerifyBusy[index] = true;
    new query[768];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT (SELECT COUNT(*) FROM carstorage WHERE itemVehicle=%d) AS inv_left, (SELECT COUNT(*) FROM fish_vehicle_cargo WHERE vehicle_db_id=%d) AS fish_left, (SELECT COUNT(*) FROM fish_vehicle_junk WHERE vehicle_db_id=%d) AS junk_left, (SELECT COUNT(*) FROM box_item_items WHERE owner_id=%d AND source_type='insurance' AND created_at >= %d) AS copied_count",
        BoxItemInsuranceDbId[index], BoxItemInsuranceDbId[index],
        BoxItemInsuranceDbId[index], BoxItemInsuranceOwner[index],
        BoxItemInsuranceStartAt[index]);
    if(!mysql_tquery(g_SQL, query, "BoxItem_OnInsCommitVerified", "d", index))
    {
        BoxItemInsuranceVerifyBusy[index] = false;
        print("[BOX ITEM] Insurance COMMIT verification could not be queued; lock retained.");
        return 0;
    }
    return 1;
}

forward BoxItem_OnInsCommitVerified(index);
public BoxItem_OnInsCommitVerified(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemInsurancePending[index]) return 1;
    BoxItemInsuranceVerifyBusy[index] = false;
    if(mysql_errno(g_SQL) != 0 || cache_num_rows() != 1)
    {
        print("[BOX ITEM] Insurance verification query failed; lock retained.");
        return 1;
    }

    new invLeft, fishLeft, junkLeft, copied;
    cache_get_value_name_int(0, "inv_left", invLeft);
    cache_get_value_name_int(0, "fish_left", fishLeft);
    cache_get_value_name_int(0, "junk_left", junkLeft);
    cache_get_value_name_int(0, "copied_count", copied);

    if(invLeft == 0 && fishLeft == 0 && junkLeft == 0 &&
        copied >= BoxItemInsuranceExpected[index])
    {
        print("[BOX ITEM] Insurance COMMIT verified from primary database.");
        return BoxItem_CompleteInsuranceTx(index);
    }

    if(invLeft == BoxItemInsuranceInventoryCount[index] &&
        fishLeft == BoxItemInsuranceFishCount[index] &&
        junkLeft == BoxItemInsuranceJunkCount[index] && copied == 0)
    {
        print("[BOX ITEM] Insurance COMMIT was not applied; rolling back transaction.");
        return BoxItem_InsuranceAbort(index,
            "Klaim asuransi tidak tersimpan. Kendaraan dan isi bagasi tetap dipertahankan.");
    }

    printf("[BOX ITEM] Insurance COMMIT has mixed DB state (source=%d/%d/%d copied=%d); lock retained.",
        invLeft, fishLeft, junkLeft, copied);
    return 1;
}

forward BoxItem_OnInsuranceCommitted(index);
public BoxItem_OnInsuranceCommitted(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemInsurancePending[index]) return 1;
    if(mysql_errno(g_FishSQL) != 0)
    {
        print("[BOX ITEM] Insurance COMMIT result uncertain; verifying source and Box Item rows.");
        return BoxItem_VerifyInsCommit(index);
    }
    return BoxItem_CompleteInsuranceTx(index);
}

forward BoxItem_OnInsuranceRollback(index);
public BoxItem_OnInsuranceRollback(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemInsurancePending[index]) return 1;
    new playerid = BoxItemInsurancePlayer[index];
    new message[128];
    format(message, sizeof(message), "%s", BoxItemInsuranceError[index]);
    BoxItem_InsuranceRelease(index);
    if(IsPlayerConnected(playerid))
        Error(playerid, "%s Kendaraan tetap di asuransi dan seluruh isi bagasi dipertahankan.", message);
    return 1;
}

stock BoxItem_RentalRelease(index, bool:clearPending = true)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE) return 0;
    if(clearPending) BoxItemRentalPending[index] = false;
    BoxItemRentalVerifyBusy[index] = false;
    BoxItemRentalRollbackPending[index] = false;
    FishStorageTransaction_End(FISH_TXN_BOX_RENT);
    return 1;
}

stock BoxItem_RentalAbort(index, const message[])
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemRentalPending[index]) return 0;
    if(BoxItemRentalRollbackPending[index]) return 1;
    format(BoxItemRentalError[index], 128, "%s", message);
    BoxItemRentalRollbackPending[index] = true;
    if(!mysql_tquery(g_FishSQL, "ROLLBACK", "BoxItem_OnRentalRollback", "d", index))
    {
        BoxItemRentalRollbackPending[index] = false;
        print("[BOX ITEM] Rental rollback could not be queued; storage lock retained.");
        return 0;
    }
    return 1;
}

stock BoxItem_TransferRental(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE || BoxItemRentalPending[index])
        return 0;
    if(gettime() < BoxItemRentalRetryAfter[index])
        return 0;
    if(FishStorageTransactionBusy || FishCargoTransactionBusy ||
        FishCenterTransactionBusy || FishSellTransactionBusy)
        return 0;

    new dbid = pvData[index][cID];
    if(dbid < 1 || g_FishSQL == MYSQL_INVALID_HANDLE) return 0;

    BoxItemRentalX[index] = pvData[index][cPosX];
    BoxItemRentalY[index] = pvData[index][cPosY];
    BoxItemRentalZ[index] = pvData[index][cPosZ];
    if(IsValidVehicle(pvData[index][cVeh]))
        GetVehiclePos(pvData[index][cVeh],
            BoxItemRentalX[index], BoxItemRentalY[index], BoxItemRentalZ[index]);

    BoxItemRentalPending[index] = true;
    BoxItemRentalRetryAfter[index] = 0;
    BoxItemRentalDbId[index] = dbid;
    BoxItemRentalInventoryCount[index] = 0;
    BoxItemRentalFishCount[index] = 0;
    BoxItemRentalJunkCount[index] = 0;
    BoxItemRentalItems[index] = 0;
    BoxItemRentalOwner[index] = 0;
    BoxItemRentalModel[index] = 0;
    BoxItemRentalVerifyBusy[index] = false;
    BoxItemRentalRollbackPending[index] = false;
    BoxItemRentalStartAt[index] = gettime() - 1;
    FishStorageTransactionOwner = FISH_TXN_BOX_RENT;
    FishStorageTransactionBusy = true;

    if(!mysql_tquery(g_FishSQL, "START TRANSACTION",
        "BoxItem_OnRentalTxnStarted", "d", index))
    {
        BoxItem_RentalRelease(index);
        return 0;
    }
    return 1;
}

forward BoxItem_OnRentalTxnStarted(index);
public BoxItem_OnRentalTxnStarted(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemRentalPending[index]) return 1;
    if(mysql_errno(g_FishSQL) != 0)
        return BoxItem_RentalAbort(index, "Transaksi rental expiry gagal dimulai.");

    new query[768];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT v.owner AS owner_id, v.model AS vehicle_model, (SELECT COUNT(*) FROM carstorage WHERE itemVehicle=v.id) AS inventory_count, (SELECT COUNT(*) FROM fish_vehicle_cargo WHERE vehicle_db_id=v.id) AS fish_count, (SELECT COUNT(*) FROM fish_vehicle_junk WHERE vehicle_db_id=v.id) AS junk_count FROM vehicle v WHERE v.id=%d",
        BoxItemRentalDbId[index]);
    if(!mysql_tquery(g_FishSQL, query, "BoxItem_OnRentalCount", "d", index))
        return BoxItem_RentalAbort(index, "Gagal membaca data rental vehicle.");
    return 1;
}

forward BoxItem_OnRentalCount(index);
public BoxItem_OnRentalCount(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemRentalPending[index]) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_num_rows() != 1)
        return BoxItem_RentalAbort(index, "Data rental vehicle tidak ditemukan. Barang tetap dipertahankan.");

    new ownerid, model, inventoryCount, fishCount, junkCount;
    cache_get_value_name_int(0, "owner_id", ownerid);
    cache_get_value_name_int(0, "vehicle_model", model);
    cache_get_value_name_int(0, "inventory_count", inventoryCount);
    cache_get_value_name_int(0, "fish_count", fishCount);
    cache_get_value_name_int(0, "junk_count", junkCount);

    if(pvData[index][cID] != BoxItemRentalDbId[index] ||
        ownerid != pvData[index][cOwner] || ownerid < 1)
        return BoxItem_RentalAbort(index, "Pemilik atau ID rental vehicle berubah saat proses transfer.");

    BoxItemRentalOwner[index] = ownerid;
    BoxItemRentalModel[index] = model;
    BoxItemRentalInventoryCount[index] = inventoryCount;
    BoxItemRentalFishCount[index] = fishCount;
    BoxItemRentalJunkCount[index] = junkCount;
    BoxItemRentalItems[index] = inventoryCount + fishCount + junkCount;

    if(BoxItemRentalItems[index] == 0)
    {
        if(!mysql_tquery(g_FishSQL, "COMMIT", "BoxItem_OnRentalCommitted", "d", index))
            return BoxItem_RentalAbort(index, "Commit rental kosong gagal dimulai.");
        return 1;
    }

    new query[4096], temp[4096];
    mysql_format(g_FishSQL, query, sizeof(query),
        "INSERT INTO box_item_items (box_id, owner_id, item_type, source_type, item_name, item_model, item_quantity, species_key, total_weight, junk_key, created_at, expires_at) SELECT (SELECT id FROM box_item_locations ORDER BY POW(pos_x-%f,2)+POW(pos_y-%f,2)+POW(pos_z-%f,2) LIMIT 1), v.owner, 'inventory', 'rental', s.itemName, s.itemModel, s.itemQuantity, '', (CASE s.itemName WHEN 'Backpack' THEN 1200 WHEN 'Tas' THEN 1200 WHEN 'GPS' THEN 250 WHEN 'Phone' THEN 180 WHEN 'Medkit' THEN 1000 WHEN 'Portable Radio' THEN 350 WHEN 'Mask' THEN 150 WHEN 'Snack' THEN 150 WHEN 'Water' THEN 600 WHEN 'Sprunk' THEN 600 WHEN 'Rolling Paper' THEN 5 WHEN 'Rolled Weed' THEN 10 WHEN 'Weed' THEN 1 WHEN 'Component' THEN 100 WHEN 'Weed Seed' THEN 2 WHEN '9mm Luger' THEN 12 WHEN '12 Gauge' THEN 45 WHEN '9mm Silenced Schematic' THEN 50 WHEN 'Shotgun Schematic' THEN 50 WHEN '9mm Silenced Material' THEN 250 WHEN 'Shotgun Material' THEN 250 WHEN 'Fuel Can' THEN 1200 WHEN 'Fish Rod' THEN 1800 WHEN 'Bait' THEN 20 WHEN 'Fried Chicken' THEN 350 WHEN 'Pizza Stack' THEN 500 WHEN 'Patty Burger' THEN 300 WHEN 'Boombox' THEN 2500 WHEN 'Medicine' THEN 20 WHEN 'Antidepressant' THEN 20 WHEN 'Marijuana' THEN 1 WHEN 'Cocaine' THEN 1 WHEN 'Muriatic' THEN 1 WHEN 'Ephedrine' THEN 1 WHEN 'Meth' THEN 1 WHEN 'Daging' THEN 500 WHEN 'Daging Sapi Mentah' THEN 500 WHEN 'Susu' THEN 1000 WHEN 'Milk' THEN 1000 WHEN 'Susu Olah' THEN 500 WHEN 'Ikan' THEN 1000 WHEN 'Potongan Daging Sapi' THEN 250 WHEN 'Kemasan Daging Sapi' THEN 600 WHEN 'Big Burger' THEN 400 WHEN 'Steak' THEN 450 WHEN 'Roti' THEN 250 WHEN 'Bandage' THEN 50 WHEN 'Clip Pistol' THEN 180 WHEN 'Clip Rifle' THEN 450 WHEN 'Bomb' THEN 1500 WHEN 'Seed' THEN 2 WHEN 'Potato' THEN 1000 WHEN 'Orange' THEN 1000 WHEN 'Wheat' THEN 1000 ELSE 1 END) * s.itemQuantity, '', UNIX_TIMESTAMP(), UNIX_TIMESTAMP()+172800 FROM carstorage s INNER JOIN vehicle v ON v.id=s.itemVehicle WHERE s.itemVehicle=%d AND EXISTS (SELECT 1 FROM box_item_locations)",
        BoxItemRentalX[index], BoxItemRentalY[index], BoxItemRentalZ[index], BoxItemRentalDbId[index]);
    mysql_format(g_FishSQL, temp, sizeof(temp),
        "%s UNION ALL SELECT (SELECT id FROM box_item_locations ORDER BY POW(pos_x-%f,2)+POW(pos_y-%f,2)+POW(pos_z-%f,2) LIMIT 1), v.owner, 'fish', 'rental', 'Fish Cargo', 0, s.quantity, s.species_key, s.total_weight, '', UNIX_TIMESTAMP(), UNIX_TIMESTAMP()+172800 FROM fish_vehicle_cargo s INNER JOIN vehicle v ON v.id=s.vehicle_db_id WHERE s.vehicle_db_id=%d AND EXISTS (SELECT 1 FROM box_item_locations)",
        query, BoxItemRentalX[index], BoxItemRentalY[index], BoxItemRentalZ[index], BoxItemRentalDbId[index]);
    format(query, sizeof(query), "%s", temp);
    mysql_format(g_FishSQL, temp, sizeof(temp),
        "%s UNION ALL SELECT (SELECT id FROM box_item_locations ORDER BY POW(pos_x-%f,2)+POW(pos_y-%f,2)+POW(pos_z-%f,2) LIMIT 1), v.owner, 'junk', 'rental', 'Fishing Junk', 0, s.quantity, '', 0, s.junk_key, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()+172800 FROM fish_vehicle_junk s INNER JOIN vehicle v ON v.id=s.vehicle_db_id WHERE s.vehicle_db_id=%d AND EXISTS (SELECT 1 FROM box_item_locations)",
        query, BoxItemRentalX[index], BoxItemRentalY[index], BoxItemRentalZ[index], BoxItemRentalDbId[index]);
    format(query, sizeof(query), "%s", temp);

    if(!mysql_tquery(g_FishSQL, query, "BoxItem_OnRentalItemsMoved", "d", index))
        return BoxItem_RentalAbort(index, "Gagal memindahkan barang rental ke Box Item.");
    return 1;
}

forward BoxItem_OnRentalItemsMoved(index);
public BoxItem_OnRentalItemsMoved(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemRentalPending[index]) return 1;
    if(mysql_errno(g_FishSQL) != 0 ||
        cache_affected_rows() != BoxItemRentalItems[index])
        return BoxItem_RentalAbort(index, "Transfer rental ke Box Item tidak lengkap. Sumber tidak dihapus.");

    if(BoxItemRentalInventoryCount[index] > 0)
    {
        new query[192];
        mysql_format(g_FishSQL, query, sizeof(query),
            "DELETE FROM carstorage WHERE itemVehicle=%d", BoxItemRentalDbId[index]);
        if(!mysql_tquery(g_FishSQL, query, "BoxItem_OnRentalInvDeleted", "d", index))
            return BoxItem_RentalAbort(index, "Gagal menghapus salinan item bagasi rental.");
        return 1;
    }
    return BoxItem_RentalDeleteFish(index);
}

stock BoxItem_RentalDeleteFish(index)
{
    if(BoxItemRentalFishCount[index] > 0)
    {
        new query[192];
        mysql_format(g_FishSQL, query, sizeof(query),
            "DELETE FROM fish_vehicle_cargo WHERE vehicle_db_id=%d",
            BoxItemRentalDbId[index]);
        if(!mysql_tquery(g_FishSQL, query, "BoxItem_OnRentalFishDeleted", "d", index))
            return BoxItem_RentalAbort(index, "Gagal menghapus salinan muatan ikan rental.");
        return 1;
    }
    return BoxItem_RentalDeleteJunk(index);
}

forward BoxItem_OnRentalInvDeleted(index);
public BoxItem_OnRentalInvDeleted(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemRentalPending[index]) return 1;
    if(mysql_errno(g_FishSQL) != 0 ||
        cache_affected_rows() != BoxItemRentalInventoryCount[index])
        return BoxItem_RentalAbort(index, "Penghapusan item bagasi rental gagal. Transaksi dibatalkan.");
    return BoxItem_RentalDeleteFish(index);
}

forward BoxItem_OnRentalFishDeleted(index);
public BoxItem_OnRentalFishDeleted(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemRentalPending[index]) return 1;
    if(mysql_errno(g_FishSQL) != 0 ||
        cache_affected_rows() != BoxItemRentalFishCount[index])
        return BoxItem_RentalAbort(index, "Penghapusan muatan ikan rental gagal. Transaksi dibatalkan.");
    return BoxItem_RentalDeleteJunk(index);
}

stock BoxItem_RentalDeleteJunk(index)
{
    if(BoxItemRentalJunkCount[index] > 0)
    {
        new query[192];
        mysql_format(g_FishSQL, query, sizeof(query),
            "DELETE FROM fish_vehicle_junk WHERE vehicle_db_id=%d",
            BoxItemRentalDbId[index]);
        if(!mysql_tquery(g_FishSQL, query, "BoxItem_OnRentalJunkDeleted", "d", index))
            return BoxItem_RentalAbort(index, "Gagal menghapus salinan fishing junk rental.");
        return 1;
    }
    if(!mysql_tquery(g_FishSQL, "COMMIT", "BoxItem_OnRentalCommitted", "d", index))
        return BoxItem_RentalAbort(index, "Commit rental ke Box Item gagal dimulai.");
    return 1;
}

forward BoxItem_OnRentalJunkDeleted(index);
public BoxItem_OnRentalJunkDeleted(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemRentalPending[index]) return 1;
    if(mysql_errno(g_FishSQL) != 0 ||
        cache_affected_rows() != BoxItemRentalJunkCount[index])
        return BoxItem_RentalAbort(index, "Penghapusan fishing junk rental gagal. Transaksi dibatalkan.");
    if(!mysql_tquery(g_FishSQL, "COMMIT", "BoxItem_OnRentalCommitted", "d", index))
        return BoxItem_RentalAbort(index, "Commit rental ke Box Item gagal dimulai.");
    return 1;
}

stock BoxItem_CompleteRentalTx(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemRentalPending[index]) return 0;
    FishStorageTransaction_End(FISH_TXN_BOX_RENT);
    new dbid = BoxItemRentalDbId[index];
    mysql_format(g_SQL, BoxItemRentalQuery, sizeof(BoxItemRentalQuery),
        "DELETE FROM vehicle WHERE id=%d", dbid);
    if(!mysql_tquery(g_SQL, BoxItemRentalQuery, "BoxItem_OnRentalDeleted", "dd", index, dbid))
    {
        BoxItemRentalPending[index] = false;
        BoxItemRentalRetryAfter[index] = gettime() + 30;
        printf("[BOX ITEM] Rental vehicle dbid=%d: source transfer committed but vehicle-delete query could not be queued. Retry after 30 seconds.", dbid);
        return 0;
    }
    return 1;
}

stock BoxItem_VerifyRentCommit(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemRentalPending[index] || BoxItemRentalVerifyBusy[index] ||
        !FishStorageTransaction_IsOwner(FISH_TXN_BOX_RENT))
        return 0;

    BoxItemRentalVerifyBusy[index] = true;
    new query[768];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT (SELECT COUNT(*) FROM carstorage WHERE itemVehicle=%d) AS inv_left, (SELECT COUNT(*) FROM fish_vehicle_cargo WHERE vehicle_db_id=%d) AS fish_left, (SELECT COUNT(*) FROM fish_vehicle_junk WHERE vehicle_db_id=%d) AS junk_left, (SELECT COUNT(*) FROM box_item_items WHERE owner_id=%d AND source_type='rental' AND created_at >= %d) AS copied_count",
        BoxItemRentalDbId[index], BoxItemRentalDbId[index],
        BoxItemRentalDbId[index], BoxItemRentalOwner[index],
        BoxItemRentalStartAt[index]);
    if(!mysql_tquery(g_SQL, query, "BoxItem_OnRentCommitVerified", "d", index))
    {
        BoxItemRentalVerifyBusy[index] = false;
        print("[BOX ITEM] Rental COMMIT verification could not be queued; lock retained.");
        return 0;
    }
    return 1;
}

forward BoxItem_OnRentCommitVerified(index);
public BoxItem_OnRentCommitVerified(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemRentalPending[index]) return 1;
    BoxItemRentalVerifyBusy[index] = false;
    if(mysql_errno(g_SQL) != 0 || cache_num_rows() != 1)
    {
        print("[BOX ITEM] Rental verification query failed; lock retained.");
        return 1;
    }

    new invLeft, fishLeft, junkLeft, copied;
    cache_get_value_name_int(0, "inv_left", invLeft);
    cache_get_value_name_int(0, "fish_left", fishLeft);
    cache_get_value_name_int(0, "junk_left", junkLeft);
    cache_get_value_name_int(0, "copied_count", copied);

    if(invLeft == 0 && fishLeft == 0 && junkLeft == 0 &&
        copied >= BoxItemRentalItems[index])
    {
        print("[BOX ITEM] Rental COMMIT verified from primary database.");
        return BoxItem_CompleteRentalTx(index);
    }

    if(invLeft == BoxItemRentalInventoryCount[index] &&
        fishLeft == BoxItemRentalFishCount[index] &&
        junkLeft == BoxItemRentalJunkCount[index] && copied == 0)
    {
        print("[BOX ITEM] Rental COMMIT was not applied; rolling back transaction.");
        return BoxItem_RentalAbort(index,
            "Transfer rental tidak tersimpan. Seluruh isi kendaraan tetap dipertahankan.");
    }

    printf("[BOX ITEM] Rental COMMIT has mixed DB state (source=%d/%d/%d copied=%d); lock retained.",
        invLeft, fishLeft, junkLeft, copied);
    return 1;
}

forward BoxItem_OnRentalCommitted(index);
public BoxItem_OnRentalCommitted(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemRentalPending[index]) return 1;
    if(mysql_errno(g_FishSQL) != 0)
    {
        print("[BOX ITEM] Rental COMMIT result uncertain; verifying source and Box Item rows.");
        return BoxItem_VerifyRentCommit(index);
    }
    return BoxItem_CompleteRentalTx(index);
}

forward BoxItem_OnRentalRollback(index);
public BoxItem_OnRentalRollback(index)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !BoxItemRentalPending[index]) return 1;
    new dbid = BoxItemRentalDbId[index];
    new errorText[128];
    format(errorText, sizeof(errorText), "%s", BoxItemRentalError[index]);
    BoxItem_RentalRelease(index);
    BoxItemRentalRetryAfter[index] = gettime() + 30;
    printf("[BOX ITEM] Rental transfer rolled back for dbid=%d: %s Retry after 30 seconds.", dbid, errorText);
    return 1;
}

forward BoxItem_OnRentalDeleted(index, dbid);
public BoxItem_OnRentalDeleted(index, dbid)
{
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        pvData[index][cID] != dbid) return 1;
    if(mysql_errno(g_SQL) != 0)
    {
        BoxItemRentalPending[index] = false;
        BoxItemRentalRetryAfter[index] = gettime() + 30;
        printf("[BOX ITEM] Rental vehicle dbid=%d could not be deleted after source transaction committed. Retry after 30 seconds.", dbid);
        return 1;
    }
    if(IsValidVehicle(pvData[index][cVeh])) DestroyVehicle(pvData[index][cVeh]);
    MySQL_ResetVehicleToys(index);
    pvData[index][cVeh] = 0;
    pvData[index][cRent] = 0;
    BoxItemRentalPending[index] = false;
    BoxItemRentalRetryAfter[index] = 0;
    if(BoxItemRentalOwner[index] > 0 && BoxItemRentalModel[index] > 0)
    {
        new query[192];
        mysql_format(g_SQL, query, sizeof(query), "INSERT INTO rental_expiry_notices (owner_id, vehicle_model, transferred_items, created_at, delivered_at) VALUES (%d,%d,%d,UNIX_TIMESTAMP(),0)", BoxItemRentalOwner[index], BoxItemRentalModel[index], BoxItemRentalItems[index]);
        mysql_tquery(g_SQL, query, "BoxItem_OnRentalNoticeCreated", "ddd", BoxItemRentalOwner[index], BoxItemRentalModel[index], BoxItemRentalItems[index]);
    }
    Iter_SafeRemove(PVehicles, index, index);
    return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == 0x7F31)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= 10) return 1;
        new centerid = FishCenterPageIds[playerid][listitem];
        if(centerid < 1) return Error(playerid, "Fish Center tidak tersedia pada halaman ini.");
        new query[192];
        mysql_format(g_SQL, query, sizeof(query), "SELECT pos_x, pos_y, pos_z FROM fish_centers WHERE id=%d", centerid);
        mysql_tquery(g_SQL, query, "FishCenter_OnGPSSelected", "dd", playerid, centerid);
        return 1;
    }
    if(dialogid == BOX_ITEM_GPS_DIALOG)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= 20) return 1;
        if(BoxItemGpsIds[playerid][listitem] == -1)
            return BoxItem_ShowGPS(playerid, BoxItemGpsPage[playerid] + 1);
        new id = BoxItemGpsIds[playerid][listitem], query[192];
        if(id < 1) return 1;
        mysql_format(g_SQL, query, sizeof(query), "SELECT pos_x, pos_y, pos_z FROM box_item_locations WHERE id=%d", id);
        mysql_tquery(g_SQL, query, "BoxItem_OnGPSSelected", "dd", playerid, id);
        return 1;
    }
    if(dialogid == 0x7F33)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= 12) return 1;
        new itemid = BoxItemListIds[playerid][listitem];
        if(itemid < 1) return 1;
        BoxItem_StartClaim(playerid, itemid);
        return 1;
    }
    if(dialogid == 0x7F37)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= 20) return 1;
        if(isnull(FishCargoDialogSpecies[playerid][listitem]))
            return Error(playerid, "Jenis ikan tidak tersedia pada pilihan ini.");
        return FishCargo_StartSpecies(playerid, FishCargoDialogSpecies[playerid][listitem]);
    }
    if(dialogid == 0x7F35)
    {
        if(!response) return 1;
        new centerid = FishCenterMenuCenterId[playerid];
        if(centerid < 1) return 1;
        switch(listitem)
        {
            case 0:
            {
                return FishCenter_StartDeposit(playerid, centerid);
            }
            case 1:
                return FishCenter_ShowWithdrawList(playerid, centerid, 0);
            case 2:
                return FishCenter_ShowInfo(playerid, centerid);
        }
        return 1;
    }
    if(dialogid == 0x7F36)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= 20) return 1;
        new depositid = FishCenterWithdrawIds[playerid][listitem];
        if(depositid < 1 || isnull(FishCenterWithdrawSpecies[playerid][listitem])) return 1;
        if(FishCenterPlayerBusy[playerid] || FishCenterTransactionBusy)
            return Error(playerid, "Transaksi Fish Center sedang diproses.");
        FishCenterPendingId[playerid] = depositid;
        format(FishCenterPendingSpecies[playerid], 32, "%s", FishCenterWithdrawSpecies[playerid][listitem]);
        FishCenterPendingQuantity[playerid] = FishCenterWithdrawQuantity[playerid][listitem];
        FishCenterPendingWeight[playerid] = FishCenterWithdrawWeight[playerid][listitem];
        if(!FishCenter_TransactionStart(playerid, pData[playerid][pID], FC_TX_ERROR_WITHDRAW))
            return Error(playerid, "Transaksi tidak dapat dimulai. Coba kembali.");
        return 1;
    }
    return 0;
}
