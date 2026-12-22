// Persistent Backpack ownership with ephemeral world-drop objects.
// The bag remains owned by the player whose inventory row created its ID.
// Other players can only withdraw contents after the owner accepts access.

#define MAX_BACKPACK_DROPS (100)
#define BACKPACK_DROP_MODEL (3026)

enum E_BACKPACK_DROP
{
    bool:backpackDropExists,
    bool:backpackDropReady,
    backpackDropBagId,
    backpackDropOwnerId,
    backpackDropWorld,
    backpackDropInterior,
    Float:backpackDropX,
    Float:backpackDropY,
    Float:backpackDropZ,
    STREAMER_TAG_OBJECT:backpackDropObject,
    STREAMER_TAG_3D_TEXT_LABEL:backpackDropLabel,
    backpackDropOwnerName[MAX_PLAYER_NAME]
};
new BackpackDropData[MAX_BACKPACK_DROPS][E_BACKPACK_DROP];

new BackpackPendingRequester[MAX_PLAYERS];
new BackpackPendingBag[MAX_PLAYERS];
new BackpackGrantedBag[MAX_PLAYERS];
new BackpackGrantedOwner[MAX_PLAYERS];
new BackpackDropTxnPlayer = INVALID_PLAYER_ID;
new BackpackDropTxnOwnerId;
new BackpackDropTxnBagId;
new BackpackDropTxnInventorySlot;
new BackpackDropTxnDropSlot;
new BackpackDropTxnError[128];

stock Backpack_FindDropByBag(bagid)
{
    for(new i = 0; i < MAX_BACKPACK_DROPS; i++)
    {
        if(BackpackDropData[i][backpackDropExists] &&
            BackpackDropData[i][backpackDropReady] &&
            BackpackDropData[i][backpackDropBagId] == bagid)
            return i;
    }
    return -1;
}

stock Backpack_FindFreeDropSlot()
{
    for(new i = 0; i < MAX_BACKPACK_DROPS; i++)
    {
        if(!BackpackDropData[i][backpackDropExists])
            return i;
    }
    return -1;
}

stock Backpack_FindNearestDrop(playerid, Float:range = 3.0)
{
    new nearest = -1;
    new Float:bestDistance = range;

    for(new i = 0; i < MAX_BACKPACK_DROPS; i++)
    {
        if(!BackpackDropData[i][backpackDropExists] ||
            !BackpackDropData[i][backpackDropReady] ||
            BackpackDropData[i][backpackDropWorld] != GetPlayerVirtualWorld(playerid) ||
            BackpackDropData[i][backpackDropInterior] != GetPlayerInterior(playerid))
            continue;

        new Float:distance = GetPlayerDistanceFromPoint(
            playerid,
            BackpackDropData[i][backpackDropX],
            BackpackDropData[i][backpackDropY],
            BackpackDropData[i][backpackDropZ]
        );
        if(distance <= bestDistance)
        {
            bestDistance = distance;
            nearest = i;
        }
    }
    return nearest;
}

stock Backpack_DestroyDrop(dropid)
{
    if(dropid < 0 || dropid >= MAX_BACKPACK_DROPS ||
        !BackpackDropData[dropid][backpackDropExists])
        return 0;

    if(IsValidDynamicObject(BackpackDropData[dropid][backpackDropObject]))
        DestroyDynamicObject(BackpackDropData[dropid][backpackDropObject]);
    if(IsValidDynamic3DTextLabel(BackpackDropData[dropid][backpackDropLabel]))
        DestroyDynamic3DTextLabel(BackpackDropData[dropid][backpackDropLabel]);

    new bagid = BackpackDropData[dropid][backpackDropBagId];
    for(new playerid = 0; playerid < MAX_PLAYERS; playerid++)
    {
        if(BackpackGrantedBag[playerid] == bagid)
        {
            BackpackGrantedBag[playerid] = 0;
            BackpackGrantedOwner[playerid] = 0;
        }
        if(BackpackPendingBag[playerid] == bagid)
        {
            BackpackPendingBag[playerid] = 0;
            BackpackPendingRequester[playerid] = INVALID_PLAYER_ID;
        }
    }

    BackpackDropData[dropid][backpackDropExists] = false;
    BackpackDropData[dropid][backpackDropReady] = false;
    BackpackDropData[dropid][backpackDropBagId] = 0;
    BackpackDropData[dropid][backpackDropOwnerId] = 0;
    BackpackDropData[dropid][backpackDropOwnerName][0] = EOS;
    BackpackDropData[dropid][backpackDropObject] = STREAMER_TAG_OBJECT:INVALID_STREAMER_ID;
    BackpackDropData[dropid][backpackDropLabel] = STREAMER_TAG_3D_TEXT_LABEL:INVALID_STREAMER_ID;
    return 1;
}

stock Backpack_CreateDropObject(playerid, bagid, dropSlot)
{
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    z -= 0.96;

    new world = GetPlayerVirtualWorld(playerid);
    new interior = GetPlayerInterior(playerid);
    new STREAMER_TAG_OBJECT:objectid = CreateDynamicObject(
        BACKPACK_DROP_MODEL, x, y, z, 0.0, 0.0, 0.0, world, interior
    );
    if(objectid == STREAMER_TAG_OBJECT:INVALID_STREAMER_ID)
        return 0;

    new ownerName[MAX_PLAYER_NAME], label[128];
    GetPlayerName(playerid, ownerName, sizeof(ownerName));
    format(label, sizeof(label), "Backpack milik %s\nMenunggu izin pemilik", ownerName);
    new STREAMER_TAG_3D_TEXT_LABEL:labelid = CreateDynamic3DTextLabel(
        label, COLOR_YELLOW, x, y, z + 0.35, 8.0,
        INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1, world, interior
    );

    BackpackDropData[dropSlot][backpackDropExists] = true;
    BackpackDropData[dropSlot][backpackDropReady] = false;
    BackpackDropData[dropSlot][backpackDropBagId] = bagid;
    BackpackDropData[dropSlot][backpackDropOwnerId] = pData[playerid][pID];
    BackpackDropData[dropSlot][backpackDropWorld] = world;
    BackpackDropData[dropSlot][backpackDropInterior] = interior;
    BackpackDropData[dropSlot][backpackDropX] = x;
    BackpackDropData[dropSlot][backpackDropY] = y;
    BackpackDropData[dropSlot][backpackDropZ] = z;
    BackpackDropData[dropSlot][backpackDropObject] = objectid;
    BackpackDropData[dropSlot][backpackDropLabel] = labelid;
    format(BackpackDropData[dropSlot][backpackDropOwnerName], MAX_PLAYER_NAME, "%s", ownerName);
    return 1;
}

stock Backpack_ReleaseDropTransaction(playerid)
{
    FishStorageTransactionBusy = false;
    if(playerid >= 0 && playerid < MAX_PLAYERS)
        InventoryTransferBusy[playerid] = false;
    BackpackDropTxnPlayer = INVALID_PLAYER_ID;
    BackpackDropTxnOwnerId = 0;
    BackpackDropTxnBagId = 0;
    BackpackDropTxnInventorySlot = -1;
    BackpackDropTxnDropSlot = -1;
    return 1;
}

stock Backpack_AbortDropTransaction(playerid, const message[])
{
    format(BackpackDropTxnError, sizeof(BackpackDropTxnError), "%s", message);
    if(!mysql_tquery(g_FishSQL, "ROLLBACK", "Backpack_OnDropRollback", "d", playerid))
    {
        print("[BACKPACK] Could not queue rollback. The storage lock is retained.");
        return 0;
    }
    return 1;
}

stock Backpack_DropCarriedBag(playerid)
{
    if(!IsPlayerConnected(playerid)) return 0;
    if(g_FishSQL == MYSQL_INVALID_HANDLE)
        return Error(playerid, "Koneksi database Backpack belum tersedia.");
    if(FishStorageTransactionBusy || InventoryTransferBusy[playerid])
        return Error(playerid, "Inventory sedang memproses transaksi lain.");

    new slot = Inventory_GetItemID(playerid, "Backpack");
    if(slot == -1) slot = Inventory_GetItemID(playerid, "Tas");
    if(slot == -1)
        return Error(playerid, "Kamu tidak membawa Backpack.");
    if(InventoryData[playerid][slot][invQuantity] != 1 ||
        InventoryData[playerid][slot][invID] < 1)
        return Error(playerid, "Data Backpack tidak valid. Hubungi administrator.");

    new dropSlot = Backpack_FindFreeDropSlot();
    if(dropSlot == -1)
        return Error(playerid, "Jumlah Backpack yang jatuh di dunia sudah mencapai batas.");

    new bagid = InventoryData[playerid][slot][invID];
    if(!Backpack_CreateDropObject(playerid, bagid, dropSlot))
        return Error(playerid, "Objek Backpack gagal dibuat.");

    BackpackDropTxnPlayer = playerid;
    BackpackDropTxnOwnerId = pData[playerid][pID];
    BackpackDropTxnBagId = bagid;
    BackpackDropTxnInventorySlot = slot;
    BackpackDropTxnDropSlot = dropSlot;
    InventoryTransferBusy[playerid] = true;
    FishStorageTransactionBusy = true;

    if(!mysql_tquery(g_FishSQL, "START TRANSACTION", "Backpack_OnDropStarted", "d", playerid))
    {
        Backpack_DestroyDrop(dropSlot);
        Backpack_ReleaseDropTransaction(playerid);
        return Error(playerid, "Transaksi menjatuhkan Backpack tidak dapat dimulai.");
    }
    return 1;
}

forward Backpack_OnDropStarted(playerid);
public Backpack_OnDropStarted(playerid)
{
    if(BackpackDropTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0)
        return Backpack_AbortDropTransaction(playerid, "Gagal memulai transaksi Backpack.");

    new query[512];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT b.owner_id, b.state, i.invQuantity FROM backpack_bags b INNER JOIN inventory i ON i.invID=b.id AND i.ID=b.owner_id WHERE b.id=%d AND (i.invItem='Backpack' OR i.invItem='Tas') FOR UPDATE",
        BackpackDropTxnBagId);
    if(!mysql_tquery(g_FishSQL, query, "Backpack_OnDropBagLocked", "d", playerid))
        return Backpack_AbortDropTransaction(playerid, "Gagal mengunci data Backpack.");
    return 1;
}

forward Backpack_OnDropBagLocked(playerid);
public Backpack_OnDropBagLocked(playerid)
{
    if(BackpackDropTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_num_rows() != 1)
        return Backpack_AbortDropTransaction(playerid, "Backpack tidak ditemukan atau sudah berubah.");

    new ownerid, bagState, quantity;
    cache_get_value_name_int(0, "owner_id", ownerid);
    cache_get_value_name_int(0, "state", bagState);
    cache_get_value_name_int(0, "invQuantity", quantity);
    if(ownerid != BackpackDropTxnOwnerId || bagState != 0 || quantity != 1)
        return Backpack_AbortDropTransaction(playerid, "Kepemilikan atau kondisi Backpack tidak valid.");

    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "DELETE FROM inventory WHERE ID=%d AND invID=%d AND invQuantity=1 AND (invItem='Backpack' OR invItem='Tas')",
        BackpackDropTxnOwnerId, BackpackDropTxnBagId);
    if(!mysql_tquery(g_FishSQL, query, "Backpack_OnDropInventoryDeleted", "d", playerid))
        return Backpack_AbortDropTransaction(playerid, "Gagal mengeluarkan Backpack dari inventory.");
    return 1;
}

forward Backpack_OnDropInventoryDeleted(playerid);
public Backpack_OnDropInventoryDeleted(playerid)
{
    if(BackpackDropTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() != 1)
        return Backpack_AbortDropTransaction(playerid, "Backpack gagal dikeluarkan dari inventory.");

    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "UPDATE backpack_bags SET state=1 WHERE id=%d AND owner_id=%d AND state=0",
        BackpackDropTxnBagId, BackpackDropTxnOwnerId);
    if(!mysql_tquery(g_FishSQL, query, "Backpack_OnDropStateUpdated", "d", playerid))
        return Backpack_AbortDropTransaction(playerid, "Gagal memperbarui status Backpack.");
    return 1;
}

forward Backpack_OnDropStateUpdated(playerid);
public Backpack_OnDropStateUpdated(playerid)
{
    if(BackpackDropTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() != 1)
        return Backpack_AbortDropTransaction(playerid, "Status Backpack gagal diperbarui.");

    if(!mysql_tquery(g_FishSQL, "COMMIT", "Backpack_OnDropCommitted", "d", playerid))
        return Backpack_AbortDropTransaction(playerid, "Commit Backpack gagal dimulai.");
    return 1;
}

forward Backpack_OnDropCommitted(playerid);
public Backpack_OnDropCommitted(playerid)
{
    if(BackpackDropTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0)
    {
        print("[BACKPACK] Commit result uncertain; storage lock retained.");
        return 1;
    }

    if(IsPlayerConnected(playerid) &&
        pData[playerid][pID] == BackpackDropTxnOwnerId)
    {
        new slot = BackpackDropTxnInventorySlot;
        if(slot >= 0 && slot < MAX_INVENTORY &&
            InventoryData[playerid][slot][invExists] &&
            InventoryData[playerid][slot][invID] == BackpackDropTxnBagId)
        {
            InventoryData[playerid][slot][invExists] = false;
            InventoryData[playerid][slot][invModel] = 0;
            InventoryData[playerid][slot][invQuantity] = 0;
            InventoryData[playerid][slot][invID] = 0;
            strpack(InventoryData[playerid][slot][invItem], "", 32 char);
        }
    }

    new dropSlot = BackpackDropTxnDropSlot;
    if(dropSlot >= 0 && dropSlot < MAX_BACKPACK_DROPS)
    {
        BackpackDropData[dropSlot][backpackDropReady] = true;
        new label[128];
        format(label, sizeof(label), "Backpack milik %s\nGunakan tombol interaksi untuk meminta akses",
            BackpackDropData[dropSlot][backpackDropOwnerName]);
        UpdateDynamic3DTextLabelText(
            BackpackDropData[dropSlot][backpackDropLabel], COLOR_YELLOW, label
        );
    }

    Backpack_ReleaseDropTransaction(playerid);
    if(IsPlayerConnected(playerid))
        SendClientMessageEx(playerid, COLOR_GREEN, "Backpack berhasil dijatuhkan. Isinya tetap menjadi milikmu.");
    return 1;
}

forward Backpack_OnDropRollback(playerid);
public Backpack_OnDropRollback(playerid)
{
    if(BackpackDropTxnPlayer != playerid) return 1;
    new message[128];
    format(message, sizeof(message), "%s", BackpackDropTxnError);
    new dropSlot = BackpackDropTxnDropSlot;
    if(dropSlot >= 0 && dropSlot < MAX_BACKPACK_DROPS)
        Backpack_DestroyDrop(dropSlot);
    Backpack_ReleaseDropTransaction(playerid);
    if(IsPlayerConnected(playerid))
        Error(playerid, "%s", message);
    return 1;
}

stock Backpack_OnInventoryCreated(playerid, itemid)
{
    if(!IsPlayerConnected(playerid) || g_FishSQL == MYSQL_INVALID_HANDLE ||
        pData[playerid][pID] < 1 || itemid < 0 || itemid >= MAX_INVENTORY)
        return 0;

    new name[32];
    strunpack(name, InventoryData[playerid][itemid][invItem]);
    if(strcmp(name, "Backpack", true) && strcmp(name, "Tas", true))
        return 0;

    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "INSERT INTO backpack_bags (id, owner_id, state, created_at) VALUES (%d, %d, 0, UNIX_TIMESTAMP()) ON DUPLICATE KEY UPDATE owner_id=VALUES(owner_id)",
        InventoryData[playerid][itemid][invID], pData[playerid][pID]);
    return mysql_tquery(g_FishSQL, query);
}

stock Backpack_IsStorageAuthorized(playerid, bagid)
{
    if(!IsPlayerConnected(playerid) || !pData[playerid][IsLoggedIn] ||
        pData[playerid][pInjured] != 0 || bagid < 1)
        return 0;

    new slot = Inventory_GetItemID(playerid, "Backpack");
    if(slot == -1) slot = Inventory_GetItemID(playerid, "Tas");
    if(slot != -1 && InventoryData[playerid][slot][invID] == bagid)
        return 1;

    new dropSlot = Backpack_FindDropByBag(bagid);
    if(dropSlot == -1 ||
        !IsPlayerInRangeOfPoint(playerid, 4.0,
            BackpackDropData[dropSlot][backpackDropX],
            BackpackDropData[dropSlot][backpackDropY],
            BackpackDropData[dropSlot][backpackDropZ]) ||
        GetPlayerVirtualWorld(playerid) != BackpackDropData[dropSlot][backpackDropWorld] ||
        GetPlayerInterior(playerid) != BackpackDropData[dropSlot][backpackDropInterior])
        return 0;

    if(pData[playerid][pID] == BackpackDropData[dropSlot][backpackDropOwnerId])
        return 1;

    return (BackpackGrantedBag[playerid] == bagid &&
        BackpackGrantedOwner[playerid] == BackpackDropData[dropSlot][backpackDropOwnerId]);
}

stock Backpack_TryInteractDropped(playerid)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pInjured] != 0)
        return 0;

    new dropSlot = Backpack_FindNearestDrop(playerid, 2.5);
    if(dropSlot == -1) return 0;

    new bagid = BackpackDropData[dropSlot][backpackDropBagId];
    new ownerDbId = BackpackDropData[dropSlot][backpackDropOwnerId];
    if(pData[playerid][pID] == ownerDbId)
        return ItemStorage_Open(playerid, ITEM_STORAGE_BACKPACK, bagid, false);

    new ownerPlayer = INVALID_PLAYER_ID;
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(IsPlayerConnected(i) && pData[i][pID] == ownerDbId)
        {
            ownerPlayer = i;
            break;
        }
    }
    if(ownerPlayer == INVALID_PLAYER_ID)
        return Error(playerid, "Pemilik Backpack sedang tidak online.");

    if(BackpackPendingRequester[ownerPlayer] != INVALID_PLAYER_ID &&
        IsPlayerConnected(BackpackPendingRequester[ownerPlayer]))
        return Error(playerid, "Permintaan akses Backpack sudah dikirim ke pemiliknya.");

    BackpackPendingRequester[ownerPlayer] = playerid;
    BackpackPendingBag[ownerPlayer] = bagid;

    SendClientMessageEx(ownerPlayer, COLOR_YELLOW, "%s meminta izin melihat isi Backpack milikmu. Gunakan /accept backpack untuk mengizinkan atau /deny backpack untuk menolak.", ReturnName(playerid));
    SendClientMessageEx(playerid, COLOR_YELLOW, "Permintaan akses sudah dikirim kepada pemilik Backpack. Kamu hanya dapat mengambil isi setelah disetujui.");
    return 1;
}

stock Backpack_AcceptAccess(playerid)
{
    new requester = BackpackPendingRequester[playerid];
    new bagid = BackpackPendingBag[playerid];
    if(requester == INVALID_PLAYER_ID || !IsPlayerConnected(requester) || bagid < 1)
        return Error(playerid, "Tidak ada permintaan akses Backpack.");

    if(pData[playerid][pInjured] != 0)
        return Error(playerid, "Kamu harus sadar kembali sebelum menyetujui permintaan Backpack.");

    new dropSlot = Backpack_FindDropByBag(bagid);
    if(dropSlot == -1 ||
        BackpackDropData[dropSlot][backpackDropOwnerId] != pData[playerid][pID] ||
        !IsPlayerInRangeOfPoint(requester, 4.0,
            BackpackDropData[dropSlot][backpackDropX],
            BackpackDropData[dropSlot][backpackDropY],
            BackpackDropData[dropSlot][backpackDropZ]) ||
        GetPlayerVirtualWorld(requester) != BackpackDropData[dropSlot][backpackDropWorld] ||
        GetPlayerInterior(requester) != BackpackDropData[dropSlot][backpackDropInterior])
        return Error(playerid, "Permintaan sudah kedaluwarsa atau Backpack tidak lagi berada di dekat peminta.");

    if(pData[requester][pInjured] != 0)
        return Error(playerid, "Peminta harus sadar untuk mengakses Backpack.");

    BackpackGrantedBag[requester] = bagid;
    BackpackGrantedOwner[requester] = pData[playerid][pID];
    BackpackPendingRequester[playerid] = INVALID_PLAYER_ID;
    BackpackPendingBag[playerid] = 0;

    SendClientMessageEx(playerid, COLOR_GREEN, "Kamu menyetujui akses isi Backpack untuk %s. Tas tetap menjadi milikmu.", ReturnName(requester));
    SendClientMessageEx(requester, COLOR_GREEN, "Pemilik menyetujui akses. Kamu hanya dapat mengambil isi Backpack, bukan membawa tasnya.");
    return ItemStorage_Open(requester, ITEM_STORAGE_BACKPACK, bagid, true);
}

stock Backpack_DenyAccess(playerid)
{
    new requester = BackpackPendingRequester[playerid];
    if(requester == INVALID_PLAYER_ID || !IsPlayerConnected(requester))
        return Error(playerid, "Tidak ada permintaan akses Backpack.");

    BackpackPendingRequester[playerid] = INVALID_PLAYER_ID;
    BackpackPendingBag[playerid] = 0;
    SendClientMessageEx(playerid, COLOR_GREY, "Kamu menolak permintaan akses Backpack.");
    SendClientMessageEx(requester, COLOR_GREY, "Pemilik Backpack menolak permintaan akses.");
    return 1;
}

stock Backpack_Open(playerid)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pInjured] != 0)
        return Error(playerid, "Kamu harus sadar untuk membuka Backpack.");

    new slot = Inventory_GetItemID(playerid, "Backpack");
    if(slot == -1) slot = Inventory_GetItemID(playerid, "Tas");
    if(slot != -1)
        return ItemStorage_Open(playerid, ITEM_STORAGE_BACKPACK,
            InventoryData[playerid][slot][invID], false);

    if(BackpackGrantedBag[playerid] > 0 &&
        Backpack_IsStorageAuthorized(playerid, BackpackGrantedBag[playerid]))
        return ItemStorage_Open(playerid, ITEM_STORAGE_BACKPACK,
            BackpackGrantedBag[playerid], true);

    return Backpack_TryInteractDropped(playerid);
}

stock Backpack_UpdateDraggedDrop(playerid)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] < 1) return 0;
    for(new i = 0; i < MAX_BACKPACK_DROPS; i++)
    {
        if(!BackpackDropData[i][backpackDropExists] ||
            !BackpackDropData[i][backpackDropReady] ||
            BackpackDropData[i][backpackDropOwnerId] != pData[playerid][pID])
            continue;

        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);
        z -= 0.96;
        BackpackDropData[i][backpackDropX] = x;
        BackpackDropData[i][backpackDropY] = y;
        BackpackDropData[i][backpackDropZ] = z;
        BackpackDropData[i][backpackDropWorld] = GetPlayerVirtualWorld(playerid);
        BackpackDropData[i][backpackDropInterior] = GetPlayerInterior(playerid);

        SetDynamicObjectPos(BackpackDropData[i][backpackDropObject], x, y, z);
        DestroyDynamic3DTextLabel(BackpackDropData[i][backpackDropLabel]);
        new label[128];
        format(label, sizeof(label), "Backpack milik %s\nGunakan tombol interaksi untuk meminta akses",
            BackpackDropData[i][backpackDropOwnerName]);
        BackpackDropData[i][backpackDropLabel] = CreateDynamic3DTextLabel(
            label, COLOR_YELLOW, x, y, z + 0.35, 8.0,
            INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1,
            BackpackDropData[i][backpackDropWorld],
            BackpackDropData[i][backpackDropInterior]
        );
    }
    return 1;
}

stock Backpack_CheckEmpty(bagid)
{
    if(Backpack_FindDropByBag(bagid) == -1) return 0;
    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT (SELECT COUNT(*) FROM backpack_storage_items WHERE backpack_id=%d) AS item_count, (SELECT COUNT(*) FROM backpack_weapons WHERE backpack_id=%d) AS weapon_count",
        bagid, bagid);
    return mysql_tquery(g_FishSQL, query, "Backpack_OnEmptyChecked", "d", bagid);
}

forward Backpack_OnEmptyChecked(bagid);
public Backpack_OnEmptyChecked(bagid)
{
    if(mysql_errno(g_FishSQL) != 0 || cache_num_rows() != 1) return 0;
    new items, weapons;
    cache_get_value_name_int(0, "item_count", items);
    cache_get_value_name_int(0, "weapon_count", weapons);
    if(items > 0 || weapons > 0) return 1;

    new query[160];
    mysql_format(g_FishSQL, query, sizeof(query),
        "UPDATE backpack_bags SET state=2 WHERE id=%d AND state=1", bagid);
    mysql_tquery(g_FishSQL, query, "Backpack_OnEmptyMarked", "d", bagid);
    return 1;
}

forward Backpack_OnEmptyMarked(bagid);
public Backpack_OnEmptyMarked(bagid)
{
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() < 1) return 0;
    new dropSlot = Backpack_FindDropByBag(bagid);
    if(dropSlot != -1)
        Backpack_DestroyDrop(dropSlot);
    return 1;
}

forward Backpack_CleanupDropped();
public Backpack_CleanupDropped()
{
    if(g_FishSQL == MYSQL_INVALID_HANDLE) return 0;
    // Dropped bags are deliberately temporary. Their contents are removed
    // on restart even when the object was not emptied before shutdown.
    mysql_tquery(g_FishSQL,
        "DELETE FROM backpack_storage_items WHERE backpack_id IN (SELECT id FROM backpack_bags WHERE state IN (1,2))");
    mysql_tquery(g_FishSQL,
        "DELETE FROM backpack_weapons WHERE backpack_id IN (SELECT id FROM backpack_bags WHERE state IN (1,2))");
    mysql_tquery(g_FishSQL, "DELETE FROM backpack_bags WHERE state IN (1,2)");
    return 1;
}

hook OnGameModeInit()
{
    SetTimer("Backpack_CleanupDropped", 5000, false);
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        BackpackPendingRequester[i] = INVALID_PLAYER_ID;
        BackpackPendingBag[i] = 0;
        BackpackGrantedBag[i] = 0;
        BackpackGrantedOwner[i] = 0;
    }
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    #pragma unused reason
    BackpackPendingRequester[playerid] = INVALID_PLAYER_ID;
    BackpackPendingBag[playerid] = 0;
    BackpackGrantedBag[playerid] = 0;
    BackpackGrantedOwner[playerid] = 0;
    for(new i = 0; i < MAX_PLAYERS; i++)
    {
        if(BackpackPendingRequester[i] == playerid)
        {
            BackpackPendingRequester[i] = INVALID_PLAYER_ID;
            BackpackPendingBag[i] = 0;
        }
        if(BackpackGrantedOwner[i] == pData[playerid][pID])
        {
            BackpackGrantedBag[i] = 0;
            BackpackGrantedOwner[i] = 0;
        }
    }
    return 1;
}

CMD:backpack(playerid, params[])
{
    if(!isnull(params)) return Usage(playerid, "/backpack");
    return Backpack_Open(playerid);
}

CMD:inv(playerid, params[])
{
    if(isnull(params))
        return callcmd::inventory(playerid, "");

    if(!strcmp(params, "backpack", true) || !strcmp(params, "tas", true))
        return Backpack_Open(playerid);

    return Usage(playerid, "/inv [backpack]");
}

