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
new bool:BackpackAutoDropPending[MAX_PLAYERS];
new BackpackAutoDropAttempts[MAX_PLAYERS];
new BackpackUiBag[MAX_PLAYERS];
new bool:BackpackUiReadOnly[MAX_PLAYERS];
new BackpackWeaponBagId[MAX_PLAYERS];
new bool:BackpackWeaponReadOnly[MAX_PLAYERS];
new BackpackWeaponSelectedSlot[MAX_PLAYERS];
new BackpackWeaponCache[MAX_PLAYERS][3][2];
new bool:BackpackWeaponBusy[MAX_PLAYERS];
new BackpackWeaponTxnPlayer = INVALID_PLAYER_ID;
new BackpackWeaponTxnBagId;
new BackpackWeaponTxnPlayerDbId;
new BackpackWeaponTxnSlot;
new BackpackWeaponTxnDirection;
new BackpackWeaponTxnWeaponId;
new BackpackWeaponTxnAmmo;
new bool:BackpackWeaponTxnOccupied;
new bool:BackpackWeaponTxnReadOnly;
#define BACKPACK_WEAPON_STORE (1)
#define BACKPACK_WEAPON_WITHDRAW (2)
#define FISH_TXN_BP_MONEY (9)
#define BACKPACK_MONEY_DEPOSIT (1)
#define BACKPACK_MONEY_WITHDRAW (2)

new BackpackMoneyBagId[MAX_PLAYERS];
new BackpackMoneyBalance[MAX_PLAYERS];
new bool:BackpackMoneyBusy[MAX_PLAYERS];
new BackpackMoneyTxnPlayer = INVALID_PLAYER_ID;
new BackpackMoneyTxnBagId;
new BackpackMoneyTxnPlayerDbId;
new BackpackMoneyTxnAmount;
new BackpackMoneyTxnDirection;
new BackpackMoneyTxnOldBag;
new BackpackMoneyTxnNewBag;
new BackpackMoneyTxnNewPlayer;
new BackpackMoneyTxnError[128];
new bool:BackpackMoneyRollbackPending;


new BackpackDropTxnPlayer = INVALID_PLAYER_ID;
new BackpackDropTxnOwnerId;
new BackpackDropTxnBagId;
new BackpackDropTxnInventorySlot;
new BackpackDropTxnDropSlot;
new BackpackDropTxnError[128];
new bool:BackpackCleanupBusy;
new bool:BackpackCleanupVerifyBusy;
new bool:BackpackCleanupRollbackPending;
new bool:BackpackDropVerifyBusy;
new bool:BackpackDropRollbackPending;
new bool:BackpackWeaponVerifyBusy;
new bool:BackpackWeaponRollbackPending;
new BackpackCleanupError[128];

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
    FishStorageTransaction_End(FISH_TXN_BP_DROP);
    BackpackDropVerifyBusy = false;
    BackpackDropRollbackPending = false;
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
    if(BackpackDropRollbackPending) return 1;
    format(BackpackDropTxnError, sizeof(BackpackDropTxnError), "%s", message);
    BackpackDropRollbackPending = true;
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
    if(FishStorageTransactionBusy || FishCargoTransactionBusy || FishCenterTransactionBusy || FishSellTransactionBusy || InventoryTransferBusy[playerid])
        return Error(playerid, "Inventory sedang memproses transaksi lain.");

    new slot = Inventory_GetItemID(playerid, "Backpack");
    if(slot == -1) slot = Inventory_GetItemID(playerid, "Tas");
    if(slot == -1)
        return Error(playerid, "Kamu tidak membawa Backpack.");
    if(InventoryData[playerid][slot][invQuantity] != 1 ||
        InventoryData[playerid][slot][invID] < 1)
        return Error(playerid, "Data Backpack tidak valid. Hubungi administrator.");
    if(Inventory_BackpackExtraSlotsUsed(playerid))
        return Error(playerid,"Kosongkan slot 31-35 sebelum menjatuhkan Backpack.");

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
    FishStorageTransactionOwner = FISH_TXN_BP_DROP;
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

stock Backpack_CompleteDropTx(playerid)
{
    if(BackpackDropTxnPlayer != playerid) return 0;
    if(IsPlayerConnected(playerid) && pData[playerid][pID] == BackpackDropTxnOwnerId)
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
    BackpackAutoDropPending[playerid] = false;
    BackpackAutoDropAttempts[playerid] = 0;
    if(IsPlayerConnected(playerid))
        SendClientMessageEx(playerid, COLOR_GREEN, "Backpack berhasil dijatuhkan. Isinya tetap menjadi milikmu.");
    return 1;
}

stock Backpack_VerifyDropCommit(playerid)
{
    if(BackpackDropTxnPlayer != playerid || BackpackDropVerifyBusy ||
        !FishStorageTransaction_IsOwner(FISH_TXN_BP_DROP))
        return 0;

    BackpackDropVerifyBusy = true;
    new query[512];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT (SELECT COUNT(*) FROM inventory WHERE ID=%d AND invID=%d AND (invItem='Backpack' OR invItem='Tas')) AS inventory_rows, COALESCE((SELECT state FROM backpack_bags WHERE id=%d AND owner_id=%d LIMIT 1),-1) AS bag_state",
        BackpackDropTxnOwnerId, BackpackDropTxnBagId,
        BackpackDropTxnBagId, BackpackDropTxnOwnerId);
    if(!mysql_tquery(g_SQL, query, "Backpack_OnDropCommitVerified", "d", playerid))
    {
        BackpackDropVerifyBusy = false;
        print("[BACKPACK] Drop commit verification could not be queued; transaction remains locked.");
        return 0;
    }
    return 1;
}

forward Backpack_OnDropCommitVerified(playerid);
public Backpack_OnDropCommitVerified(playerid)
{
    if(BackpackDropTxnPlayer != playerid) return 1;
    BackpackDropVerifyBusy = false;
    if(mysql_errno(g_SQL) != 0 || cache_num_rows() != 1)
    {
        print("[BACKPACK] Drop commit verification failed; transaction remains quarantined.");
        return 1;
    }

    new inventoryRows, bagState;
    cache_get_value_name_int(0, "inventory_rows", inventoryRows);
    cache_get_value_name_int(0, "bag_state", bagState);
    if(inventoryRows == 0 && bagState == 1)
    {
        print("[BACKPACK] Drop COMMIT verified from primary database.");
        return Backpack_CompleteDropTx(playerid);
    }
    if(inventoryRows == 1 && bagState == 0)
    {
        print("[BACKPACK] Drop COMMIT was not applied; rolling back pending world object.");
        return Backpack_AbortDropTransaction(playerid,
            "Transaksi Backpack tidak tersimpan. Backpack tetap berada di inventory.");
    }

    printf("[BACKPACK] Drop commit has mixed DB state (inventory rows=%d, bag state=%d); lock retained.",
        inventoryRows, bagState);
    return 1;
}

forward Backpack_OnDropCommitted(playerid);
public Backpack_OnDropCommitted(playerid)
{
    if(BackpackDropTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0)
    {
        print("[BACKPACK] Drop COMMIT status uncertain; verifying persisted bag ownership.");
        return Backpack_VerifyDropCommit(playerid);
    }
    return Backpack_CompleteDropTx(playerid);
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
    {
        Error(playerid, "%s", message);
        Backpack_AutoDropRetrySchedule(playerid);
    }
    return 1;
}

stock Backpack_RequestAutoDrop(playerid)
{
    if(!IsPlayerConnected(playerid)) return 0;
    if(Inventory_GetItemID(playerid, "Backpack") == -1 &&
        Inventory_GetItemID(playerid, "Tas") == -1)
        return 0;

    BackpackAutoDropPending[playerid] = true;
    BackpackAutoDropAttempts[playerid] = 0;
    SetTimerEx("Backpack_AutoDropRetry", 500, false, "d", playerid);
    return 1;
}

stock Backpack_AutoDropRetrySchedule(playerid)
{
    if(playerid < 0 || playerid >= MAX_PLAYERS ||
        !BackpackAutoDropPending[playerid] || !IsPlayerConnected(playerid))
        return 0;
    BackpackAutoDropAttempts[playerid]++;
    if(BackpackAutoDropAttempts[playerid] >= 30)
    {
        BackpackAutoDropPending[playerid] = false;
        printf("[BACKPACK] Could not auto-drop backpack for player %d after retries.", playerid);
        Error(playerid, "Backpack gagal dijatuhkan otomatis. Hubungi administrator.");
        return 0;
    }
    SetTimerEx("Backpack_AutoDropRetry", 500, false, "d", playerid);
    return 1;
}

forward Backpack_AutoDropRetry(playerid);
public Backpack_AutoDropRetry(playerid)
{
    if(playerid < 0 || playerid >= MAX_PLAYERS ||
        !BackpackAutoDropPending[playerid])
        return 0;
    if(!IsPlayerConnected(playerid))
    {
        BackpackAutoDropPending[playerid] = false;
        BackpackAutoDropAttempts[playerid] = 0;
        return 0;
    }
    if(Inventory_GetItemID(playerid, "Backpack") == -1 &&
        Inventory_GetItemID(playerid, "Tas") == -1)
    {
        BackpackAutoDropPending[playerid] = false;
        BackpackAutoDropAttempts[playerid] = 0;
        return 1;
    }

    if(g_FishSQL != MYSQL_INVALID_HANDLE &&
        !FishStorageTransactionBusy && !InventoryTransferBusy[playerid])
    {
        if(Backpack_DropCarriedBag(playerid))
            return 1; // Completion or rollback callback clears/retries the pending request.
    }

    return Backpack_AutoDropRetrySchedule(playerid);
}

stock Backpack_OnInventoryCreated(playerid, itemid)
{
    if(!IsPlayerConnected(playerid) || g_SQL == MYSQL_INVALID_HANDLE ||
        pData[playerid][pID] < 1 || itemid < 0 || itemid >= MAX_INVENTORY)
        return 0;

    new name[32];
    strunpack(name, InventoryData[playerid][itemid][invItem]);
    if(strcmp(name, "Backpack", true) && strcmp(name, "Tas", true))
        return 0;

    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO backpack_bags (id, owner_id, state, created_at) VALUES (%d, %d, 0, UNIX_TIMESTAMP()) ON DUPLICATE KEY UPDATE owner_id=VALUES(owner_id)",
        InventoryData[playerid][itemid][invID], pData[playerid][pID]);
    return mysql_tquery(g_SQL, query);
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
        return Backpack_OpenBagMenu(playerid, bagid);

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
    return Backpack_OpenBagMenu(requester, bagid);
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
        return Backpack_OpenBagMenu(playerid, InventoryData[playerid][slot][invID]);

    if(BackpackGrantedBag[playerid] > 0 &&
        Backpack_IsStorageAuthorized(playerid, BackpackGrantedBag[playerid]))
        return Backpack_OpenBagMenu(playerid, BackpackGrantedBag[playerid]);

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
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT (SELECT COUNT(*) FROM backpack_storage_items WHERE backpack_id=%d) AS item_count, (SELECT COUNT(*) FROM backpack_weapons WHERE backpack_id=%d) AS weapon_count, (SELECT money FROM backpack_bags WHERE id=%d LIMIT 1) AS money_balance",
        bagid, bagid, bagid);
    return mysql_tquery(g_SQL, query, "Backpack_OnEmptyChecked", "d", bagid);
}

forward Backpack_OnEmptyChecked(bagid);
public Backpack_OnEmptyChecked(bagid)
{
    if(mysql_errno(g_SQL) != 0 || cache_num_rows() != 1) return 0;
    new items, weapons, money;
    cache_get_value_name_int(0, "item_count", items);
    cache_get_value_name_int(0, "weapon_count", weapons);
    cache_get_value_name_int(0, "money_balance", money);
    if(items > 0 || weapons > 0 || money > 0) return 1;

    new query[160];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE backpack_bags SET state=2 WHERE id=%d AND state=1", bagid);
    mysql_tquery(g_SQL, query, "Backpack_OnEmptyMarked", "d", bagid);
    return 1;
}

forward Backpack_OnEmptyMarked(bagid);
public Backpack_OnEmptyMarked(bagid)
{
    if(mysql_errno(g_SQL) != 0 || cache_affected_rows() < 1) return 0;
    new dropSlot = Backpack_FindDropByBag(bagid);
    if(dropSlot != -1)
        Backpack_DestroyDrop(dropSlot);
    return 1;
}

stock Backpack_CleanupRelease()
{
    BackpackCleanupBusy = false;
    BackpackCleanupVerifyBusy = false;
    BackpackCleanupRollbackPending = false;
    FishStorageTransaction_End(FISH_TXN_BP_CLEAN);
    return 1;
}

stock Backpack_CleanupAbort(const message[])
{
    if(BackpackCleanupRollbackPending) return 1;
    format(BackpackCleanupError, sizeof(BackpackCleanupError), "%s", message);
    BackpackCleanupRollbackPending = true;
    if(!mysql_tquery(g_FishSQL, "ROLLBACK", "Backpack_OnCleanupRollback"))
    {
        print("[BACKPACK] Cleanup rollback could not be queued; storage lock retained.");
        return 0;
    }
    return 1;
}

forward Backpack_CleanupDropped();
public Backpack_CleanupDropped()
{
    if(g_FishSQL == MYSQL_INVALID_HANDLE || BackpackCleanupBusy) return 0;
    if(FishStorageTransactionBusy || FishCargoTransactionBusy ||
        FishCenterTransactionBusy || FishSellTransactionBusy)
    {
        SetTimer("Backpack_CleanupDropped", 1000, false);
        return 0;
    }
    BackpackCleanupBusy = true;
    FishStorageTransactionOwner = FISH_TXN_BP_CLEAN;
    FishStorageTransactionBusy = true;
    if(!mysql_tquery(g_FishSQL, "START TRANSACTION", "Backpack_OnCleanupStarted"))
    {
        Backpack_CleanupRelease();
        SetTimer("Backpack_CleanupDropped", 5000, false);
        return 0;
    }
    return 1;
}

forward Backpack_OnCleanupStarted();
public Backpack_OnCleanupStarted()
{
    if(mysql_errno(g_FishSQL) != 0)
        return Backpack_CleanupAbort("Gagal memulai cleanup Backpack dropped.");

    if(!mysql_tquery(g_FishSQL,
        "DELETE FROM backpack_storage_items WHERE backpack_id IN (SELECT id FROM backpack_bags WHERE state IN (1,2) AND money=0)",
        "Backpack_OnCleanupItemsDeleted"))
        return Backpack_CleanupAbort("Gagal menghapus item pada Backpack dropped.");
    return 1;
}

forward Backpack_OnCleanupItemsDeleted();
public Backpack_OnCleanupItemsDeleted()
{
    if(mysql_errno(g_FishSQL) != 0)
        return Backpack_CleanupAbort("Penghapusan item Backpack dropped gagal.");

    if(!mysql_tquery(g_FishSQL,
        "DELETE FROM backpack_weapons WHERE backpack_id IN (SELECT id FROM backpack_bags WHERE state IN (1,2) AND money=0)",
        "BP_OnCleanupWpnDeleted"))
        return Backpack_CleanupAbort("Gagal menghapus senjata pada Backpack dropped.");
    return 1;
}

forward BP_OnCleanupWpnDeleted();
public BP_OnCleanupWpnDeleted()
{
    if(mysql_errno(g_FishSQL) != 0)
        return Backpack_CleanupAbort("Penghapusan senjata Backpack dropped gagal.");

    if(!mysql_tquery(g_FishSQL,
        "DELETE FROM backpack_bags WHERE state IN (1,2) AND money=0",
        "Backpack_OnCleanupBagsDeleted"))
        return Backpack_CleanupAbort("Gagal menghapus data Backpack dropped.");
    return 1;
}

forward Backpack_OnCleanupBagsDeleted();
public Backpack_OnCleanupBagsDeleted()
{
    if(mysql_errno(g_FishSQL) != 0)
        return Backpack_CleanupAbort("Penghapusan daftar Backpack dropped gagal.");
    if(!mysql_tquery(g_FishSQL, "COMMIT", "Backpack_OnCleanupCommitted"))
        return Backpack_CleanupAbort("Commit cleanup Backpack dropped gagal dimulai.");
    return 1;
}

stock Backpack_CompleteCleanupTx()
{
    if(!BackpackCleanupBusy) return 0;
    Backpack_CleanupRelease();
    print("[BACKPACK] Previous-session dropped bags and their contents were removed.");
    return 1;
}

stock Backpack_VerifyCleanupCommit()
{
    if(!BackpackCleanupBusy || BackpackCleanupVerifyBusy ||
        !FishStorageTransaction_IsOwner(FISH_TXN_BP_CLEAN))
        return 0;
    BackpackCleanupVerifyBusy = true;
    if(!mysql_tquery(g_SQL,
        "SELECT COUNT(*) AS remaining_bags FROM backpack_bags WHERE state IN (1,2)",
        "BP_OnCleanupVerified"))
    {
        BackpackCleanupVerifyBusy = false;
        print("[BACKPACK] Cleanup commit verification could not be queued; transaction remains locked.");
        return 0;
    }
    return 1;
}

forward BP_OnCleanupVerified();
public BP_OnCleanupVerified()
{
    if(!BackpackCleanupBusy) return 1;
    BackpackCleanupVerifyBusy = false;
    if(mysql_errno(g_SQL) != 0 || cache_num_rows() != 1)
    {
        print("[BACKPACK] Cleanup commit verification failed; transaction remains quarantined.");
        return 1;
    }

    new remaining;
    cache_get_value_name_int(0, "remaining_bags", remaining);
    if(remaining == 0)
    {
        print("[BACKPACK] Cleanup COMMIT verified from primary database.");
        return Backpack_CompleteCleanupTx();
    }

    print("[BACKPACK] Cleanup COMMIT was not applied; rolling back before retry.");
    return Backpack_CleanupAbort("Cleanup belum tersimpan; akan dicoba kembali.");
}

forward Backpack_OnCleanupCommitted();
public Backpack_OnCleanupCommitted()
{
    if(mysql_errno(g_FishSQL) != 0)
    {
        print("[BACKPACK] Cleanup COMMIT status uncertain; verifying dropped-bag records.");
        return Backpack_VerifyCleanupCommit();
    }
    return Backpack_CompleteCleanupTx();
}

forward Backpack_OnCleanupRollback();
public Backpack_OnCleanupRollback()
{
    new message[128];
    format(message, sizeof(message), "%s", BackpackCleanupError);
    Backpack_CleanupRelease();
    printf("[BACKPACK] Cleanup rolled back: %s", message);
    SetTimer("Backpack_CleanupDropped", 10000, false);
    return 1;
}

stock bool:Backpack_IsReadOnlyForPlayer(playerid, bagid)
{
    if(!IsPlayerConnected(playerid) || bagid < 1)
        return true;
    new slot = Inventory_GetItemID(playerid, "Backpack");
    if(slot == -1) slot = Inventory_GetItemID(playerid, "Tas");
    if(slot != -1 && InventoryData[playerid][slot][invID] == bagid)
        return false;

    new dropSlot = Backpack_FindDropByBag(bagid);
    if(dropSlot != -1 &&
        BackpackDropData[dropSlot][backpackDropOwnerId] == pData[playerid][pID])
        return false;

    return true;
}

stock Backpack_OpenBagMenu(playerid, bagid)
{
    if(!Backpack_IsStorageAuthorized(playerid, bagid))
        return Error(playerid, "Kamu tidak memiliki akses ke Backpack ini.");
    BackpackUiBag[playerid] = bagid;
    BackpackUiReadOnly[playerid] = Backpack_IsReadOnlyForPlayer(playerid, bagid);
    ShowPlayerDialog(playerid, DIALOG_BACKPACK_MAIN, DIALOG_STYLE_LIST,
        "Backpack", "Item Storage\nWeapon Storage\nMoney Storage", "Buka", "Tutup");
    return 1;
}

stock Backpack_OpenWeaponStorage(playerid, bagid)
{
    if(!Backpack_IsStorageAuthorized(playerid, bagid))
        return Error(playerid, "Kamu tidak memiliki akses ke Backpack ini.");
    BackpackWeaponBagId[playerid] = bagid;
    BackpackWeaponReadOnly[playerid] = Backpack_IsReadOnlyForPlayer(playerid, bagid);
    if(g_FishSQL == MYSQL_INVALID_HANDLE)
        return Error(playerid, "Koneksi database Backpack tidak tersedia.");
    new query[192];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT slot_id, weapon_id, ammo FROM backpack_weapons WHERE backpack_id=%d ORDER BY slot_id",
        bagid);
    if(!mysql_tquery(g_FishSQL, query, "Backpack_OnWeaponsLoaded", "dd", playerid, bagid))
        return Error(playerid, "Gagal memuat Weapon Storage Backpack.");
    return 1;
}

forward Backpack_OnWeaponsLoaded(playerid, bagid);
public Backpack_OnWeaponsLoaded(playerid, bagid)
{
    if(!IsPlayerConnected(playerid) || BackpackWeaponBagId[playerid] != bagid)
        return 1;
    if(mysql_errno(g_FishSQL) != 0)
        return Error(playerid, "Gagal membaca Weapon Storage Backpack.");
    if(!Backpack_IsStorageAuthorized(playerid, bagid))
        return Error(playerid, "Akses Backpack sudah tidak berlaku.");

    for(new i = 0; i < 3; i++)
    {
        BackpackWeaponCache[playerid][i][0] = 0;
        BackpackWeaponCache[playerid][i][1] = 0;
    }
    for(new row = 0; row < cache_num_rows(); row++)
    {
        new slot, weaponid, ammo;
        cache_get_value_name_int(row, "slot_id", slot);
        cache_get_value_name_int(row, "weapon_id", weaponid);
        cache_get_value_name_int(row, "ammo", ammo);
        if(slot < 0 || slot >= 3 || weaponid < 1 || weaponid > 46)
            continue;
        BackpackWeaponCache[playerid][slot][0] = weaponid;
        BackpackWeaponCache[playerid][slot][1] = ammo;
    }

    new dialog[640], line[160], weaponid, ammo;
    format(dialog, sizeof(dialog), "Slot\tSenjata\tAmmo\n");
    for(new i = 0; i < 3; i++)
    {
        weaponid = BackpackWeaponCache[playerid][i][0];
        ammo = BackpackWeaponCache[playerid][i][1];
        if(weaponid > 0)
            format(line, sizeof(line), "%s\t%s\t%d\n",
                i == 0 ? "Melee" : (i == 1 ? "Firearm 1" : "Firearm 2"),
                ReturnWeaponName(weaponid), ammo);
        else
            format(line, sizeof(line), "%s\t{AFAFAF}Kosong\t-\n",
                i == 0 ? "Melee" : (i == 1 ? "Firearm 1" : "Firearm 2"));
        strcat(dialog, line);
    }
    ShowPlayerDialog(playerid, DIALOG_BACKPACK_WEAPONS, DIALOG_STYLE_TABLIST_HEADERS,
        BackpackWeaponReadOnly[playerid] ? "Weapon Storage (Read only)" : "Weapon Storage",
        dialog, "Pilih", "Kembali");
    return 1;
}

stock Backpack_IsMeleeWeapon(weaponid)
{
    return (weaponid >= 1 && weaponid <= 15);
}

stock Backpack_IsFirearmWeapon(weaponid)
{
    return (weaponid >= 22 && weaponid <= 38);
}

stock Backpack_WeaponRelease(playerid)
{
    if(BackpackWeaponTxnPlayer != playerid) return 0;
    BackpackWeaponBusy[playerid] = false;
    InventoryTransferBusy[playerid] = false;
    FishStorageTransaction_End(FISH_TXN_BP_WEAPON);
    BackpackWeaponVerifyBusy = false;
    BackpackWeaponRollbackPending = false;
    BackpackWeaponTxnPlayer = INVALID_PLAYER_ID;
    BackpackWeaponTxnBagId = 0;
    BackpackWeaponTxnPlayerDbId = 0;
    BackpackWeaponTxnSlot = -1;
    BackpackWeaponTxnDirection = 0;
    BackpackWeaponTxnWeaponId = 0;
    BackpackWeaponTxnAmmo = 0;
    BackpackWeaponTxnOccupied = false;
    BackpackWeaponTxnReadOnly = false;
    return 1;
}

stock Backpack_WeaponAbort(playerid, const message[])
{
    if(BackpackWeaponTxnPlayer != playerid) return 0;
    if(BackpackWeaponRollbackPending) return 1;
    format(BackpackDropTxnError, sizeof(BackpackDropTxnError), "%s", message);
    BackpackWeaponRollbackPending = true;
    if(!mysql_tquery(g_FishSQL, "ROLLBACK", "Backpack_OnWeaponRollback", "d", playerid))
    {
        print("[BACKPACK] Weapon transaction rollback failed to queue; lock retained.");
        return 0;
    }
    return 1;
}

stock Backpack_StartWeaponTransaction(playerid, slot, direction)
{
    if(!IsPlayerConnected(playerid) || slot < 0 || slot >= 3)
        return Error(playerid, "Slot senjata Backpack tidak valid.");
    new bagid = BackpackWeaponBagId[playerid];
    if(!Backpack_IsStorageAuthorized(playerid, bagid))
        return Error(playerid, "Akses Backpack sudah tidak berlaku.");
    if(BackpackWeaponBusy[playerid] || FishStorageTransactionBusy ||
        FishCargoTransactionBusy || FishCenterTransactionBusy || FishSellTransactionBusy ||
        InventoryTransferBusy[playerid])
        return Error(playerid, "Transaksi storage lain sedang diproses.");
    if(BackpackWeaponReadOnly[playerid] && direction == BACKPACK_WEAPON_STORE)
        return Error(playerid, "Pemain lain hanya dapat mengambil senjata dari Backpack.");

    new weaponid, ammo;
    if(direction == BACKPACK_WEAPON_STORE)
    {
        weaponid = GetPlayerWeaponEx(playerid);
        ammo = GetPlayerAmmoEx(playerid);
        if(weaponid < 1)
            return Error(playerid, "Pilih senjata yang sedang dipegang untuk disimpan.");
        if(slot == 0 && !Backpack_IsMeleeWeapon(weaponid))
            return Error(playerid, "Slot Melee hanya menerima senjata melee.");
        if(slot > 0 && !Backpack_IsFirearmWeapon(weaponid))
            return Error(playerid, "Slot Firearm hanya menerima senjata api.");
    }
    else if(direction == BACKPACK_WEAPON_WITHDRAW)
    {
        weaponid = BackpackWeaponCache[playerid][slot][0];
        ammo = BackpackWeaponCache[playerid][slot][1];
        if(weaponid < 1)
            return Error(playerid, "Slot senjata Backpack kosong.");
        if(PlayerHasWeapon(playerid, weaponid))
            return Error(playerid, "Kamu sudah memiliki senjata tersebut.");
    }
    else return 0;

    BackpackWeaponBusy[playerid] = true;
    InventoryTransferBusy[playerid] = true;
    FishStorageTransactionOwner = FISH_TXN_BP_WEAPON;
    FishStorageTransactionBusy = true;
    BackpackWeaponTxnPlayer = playerid;
    BackpackWeaponTxnBagId = bagid;
    BackpackWeaponTxnPlayerDbId = pData[playerid][pID];
    BackpackWeaponTxnSlot = slot;
    BackpackWeaponTxnDirection = direction;
    BackpackWeaponTxnWeaponId = weaponid;
    BackpackWeaponTxnAmmo = ammo;
    BackpackWeaponTxnOccupied = false;
    BackpackWeaponTxnReadOnly = BackpackWeaponReadOnly[playerid];

    if(!mysql_tquery(g_FishSQL, "START TRANSACTION", "Backpack_OnWeaponStarted", "d", playerid))
    {
        Backpack_WeaponRelease(playerid);
        return Error(playerid, "Transaksi Weapon Storage tidak dapat dimulai.");
    }
    return 1;
}

forward Backpack_OnWeaponStarted(playerid);
public Backpack_OnWeaponStarted(playerid)
{
    if(BackpackWeaponTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0 || !IsPlayerConnected(playerid) ||
        pData[playerid][pID] != BackpackWeaponTxnPlayerDbId ||
        !Backpack_IsStorageAuthorized(playerid, BackpackWeaponTxnBagId))
        return Backpack_WeaponAbort(playerid, "Sesi atau akses Backpack berubah. Transaksi dibatalkan.");

    new query[192];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT owner_id, state FROM backpack_bags WHERE id=%d FOR UPDATE",
        BackpackWeaponTxnBagId);
    if(!mysql_tquery(g_FishSQL, query, "Backpack_OnWeaponBagLocked", "d", playerid))
        return Backpack_WeaponAbort(playerid, "Gagal mengunci kepemilikan Backpack.");
    return 1;
}

forward Backpack_OnWeaponBagLocked(playerid);
public Backpack_OnWeaponBagLocked(playerid)
{
    if(BackpackWeaponTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_num_rows() != 1)
        return Backpack_WeaponAbort(playerid, "Backpack tidak ditemukan di database.");

    new ownerid, bagState;
    cache_get_value_name_int(0, "owner_id", ownerid);
    cache_get_value_name_int(0, "state", bagState);
    if(ownerid < 1 || (bagState != 0 && bagState != 1))
        return Backpack_WeaponAbort(playerid, "Status atau pemilik Backpack tidak valid.");
    if(BackpackWeaponTxnDirection == BACKPACK_WEAPON_STORE &&
        (ownerid != BackpackWeaponTxnPlayerDbId || BackpackWeaponTxnReadOnly))
        return Backpack_WeaponAbort(playerid, "Hanya pemilik Backpack yang dapat menyimpan senjata.");

    new query[192];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT weapon_id, ammo FROM backpack_weapons WHERE backpack_id=%d AND slot_id=%d FOR UPDATE",
        BackpackWeaponTxnBagId, BackpackWeaponTxnSlot);
    if(!mysql_tquery(g_FishSQL, query, "Backpack_OnWeaponSlotLocked", "d", playerid))
        return Backpack_WeaponAbort(playerid, "Gagal mengunci slot senjata Backpack.");
    return 1;
}

forward Backpack_OnWeaponSlotLocked(playerid);
public Backpack_OnWeaponSlotLocked(playerid)
{
    if(BackpackWeaponTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0)
        return Backpack_WeaponAbort(playerid, "Gagal membaca slot senjata Backpack.");

    BackpackWeaponTxnOccupied = (cache_num_rows() > 0);
    if(BackpackWeaponTxnOccupied)
    {
        new storedWeapon, storedAmmo;
        cache_get_value_name_int(0, "weapon_id", storedWeapon);
        cache_get_value_name_int(0, "ammo", storedAmmo);
        if(BackpackWeaponTxnDirection == BACKPACK_WEAPON_STORE)
            return Backpack_WeaponAbort(playerid, "Slot senjata sudah terisi.");
        if(storedWeapon != BackpackWeaponTxnWeaponId || storedAmmo != BackpackWeaponTxnAmmo)
            return Backpack_WeaponAbort(playerid, "Isi slot senjata berubah. Buka kembali Backpack.");
    }
    else if(BackpackWeaponTxnDirection == BACKPACK_WEAPON_WITHDRAW)
        return Backpack_WeaponAbort(playerid, "Slot senjata Backpack sudah kosong.");

    new query[256];
    if(BackpackWeaponTxnDirection == BACKPACK_WEAPON_STORE)
        mysql_format(g_FishSQL, query, sizeof(query),
            "INSERT INTO backpack_weapons (backpack_id, slot_id, weapon_id, ammo) VALUES (%d,%d,%d,%d)",
            BackpackWeaponTxnBagId, BackpackWeaponTxnSlot,
            BackpackWeaponTxnWeaponId, BackpackWeaponTxnAmmo);
    else
        mysql_format(g_FishSQL, query, sizeof(query),
            "DELETE FROM backpack_weapons WHERE backpack_id=%d AND slot_id=%d AND weapon_id=%d",
            BackpackWeaponTxnBagId, BackpackWeaponTxnSlot, BackpackWeaponTxnWeaponId);

    if(!mysql_tquery(g_FishSQL, query, "Backpack_OnWeaponChanged", "d", playerid))
        return Backpack_WeaponAbort(playerid, "Query perubahan senjata Backpack gagal dimulai.");
    return 1;
}

forward Backpack_OnWeaponChanged(playerid);
public Backpack_OnWeaponChanged(playerid)
{
    if(BackpackWeaponTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() != 1)
        return Backpack_WeaponAbort(playerid, "Perubahan Weapon Storage gagal. Transaksi dibatalkan.");
    if(!mysql_tquery(g_FishSQL, "COMMIT", "Backpack_OnWeaponCommitted", "d", playerid))
        return Backpack_WeaponAbort(playerid, "Commit Weapon Storage gagal dimulai.");
    return 1;
}

stock Backpack_CompleteWeaponTx(playerid)
{
    if(BackpackWeaponTxnPlayer != playerid) return 0;
    if(IsPlayerConnected(playerid) && pData[playerid][pID] == BackpackWeaponTxnPlayerDbId)
    {
        if(BackpackWeaponTxnDirection == BACKPACK_WEAPON_STORE)
            ResetWeapon(playerid, BackpackWeaponTxnWeaponId);
        else
            GivePlayerWeaponEx(playerid, BackpackWeaponTxnWeaponId, BackpackWeaponTxnAmmo);
    }
    new bagid = BackpackWeaponTxnBagId;
    new direction = BackpackWeaponTxnDirection;
    Backpack_WeaponRelease(playerid);
    if(Backpack_FindDropByBag(bagid) != -1)
        Backpack_CheckEmpty(bagid);
    if(IsPlayerConnected(playerid))
    {
        SendClientMessageEx(playerid, COLOR_GREEN,
            direction == BACKPACK_WEAPON_STORE ?
            "Senjata berhasil disimpan di Backpack." : "Senjata berhasil diambil dari Backpack.");
        Backpack_OpenWeaponStorage(playerid, bagid);
    }
    return 1;
}

stock Backpack_VerifyWeaponCommit(playerid)
{
    if(BackpackWeaponTxnPlayer != playerid || BackpackWeaponVerifyBusy ||
        !FishStorageTransaction_IsOwner(FISH_TXN_BP_WEAPON))
        return 0;

    BackpackWeaponVerifyBusy = true;
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT weapon_id, ammo FROM backpack_weapons WHERE backpack_id=%d AND slot_id=%d LIMIT 1",
        BackpackWeaponTxnBagId, BackpackWeaponTxnSlot);
    if(!mysql_tquery(g_SQL, query, "Backpack_OnWeaponCommitVerified", "d", playerid))
    {
        BackpackWeaponVerifyBusy = false;
        print("[BACKPACK] Weapon commit verification could not be queued; transaction remains locked.");
        return 0;
    }
    return 1;
}

forward Backpack_OnWeaponCommitVerified(playerid);
public Backpack_OnWeaponCommitVerified(playerid)
{
    if(BackpackWeaponTxnPlayer != playerid) return 1;
    BackpackWeaponVerifyBusy = false;
    if(mysql_errno(g_SQL) != 0)
    {
        print("[BACKPACK] Weapon commit verification failed; transaction remains quarantined.");
        return 1;
    }

    new bool:hasRow = (cache_num_rows() > 0);
    new storedWeapon, storedAmmo;
    if(hasRow)
    {
        cache_get_value_name_int(0, "weapon_id", storedWeapon);
        cache_get_value_name_int(0, "ammo", storedAmmo);
    }

    if(BackpackWeaponTxnDirection == BACKPACK_WEAPON_STORE)
    {
        if(hasRow && storedWeapon == BackpackWeaponTxnWeaponId &&
            storedAmmo == BackpackWeaponTxnAmmo)
        {
            print("[BACKPACK] Weapon store COMMIT verified from primary database.");
            return Backpack_CompleteWeaponTx(playerid);
        }
        if(!hasRow)
            return Backpack_WeaponAbort(playerid, "Penyimpanan senjata tidak tersimpan. Senjata tetap di tanganmu.");
    }
    else
    {
        if(!hasRow)
        {
            print("[BACKPACK] Weapon withdraw COMMIT verified from primary database.");
            return Backpack_CompleteWeaponTx(playerid);
        }
        if(storedWeapon == BackpackWeaponTxnWeaponId &&
            storedAmmo == BackpackWeaponTxnAmmo)
            return Backpack_WeaponAbort(playerid, "Pengambilan senjata tidak tersimpan. Senjata tetap berada di Backpack.");
    }

    printf("[BACKPACK] Weapon commit has unexpected DB state (row=%d weapon=%d ammo=%d); lock retained.",
        _:hasRow, storedWeapon, storedAmmo);
    return 1;
}

forward Backpack_OnWeaponCommitted(playerid);
public Backpack_OnWeaponCommitted(playerid)
{
    if(BackpackWeaponTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0)
    {
        print("[BACKPACK] Weapon COMMIT status uncertain; verifying the weapon slot.");
        return Backpack_VerifyWeaponCommit(playerid);
    }
    return Backpack_CompleteWeaponTx(playerid);
}

forward Backpack_OnWeaponRollback(playerid);
public Backpack_OnWeaponRollback(playerid)
{
    if(BackpackWeaponTxnPlayer != playerid) return 1;
    new message[128];
    format(message, sizeof(message), "%s", BackpackDropTxnError);
    Backpack_WeaponRelease(playerid);
    if(IsPlayerConnected(playerid))
        Error(playerid, "%s", message);
    return 1;
}

stock Backpack_OpenMoneyStorage(playerid, bagid)
{
    if(!Backpack_IsStorageAuthorized(playerid, bagid))
        return Error(playerid, "Akses Backpack sudah tidak berlaku.");
    if(Backpack_IsReadOnlyForPlayer(playerid, bagid))
        return Error(playerid, "Money Storage hanya dapat digunakan pemilik Backpack.");
    if(g_FishSQL == MYSQL_INVALID_HANDLE)
        return Error(playerid, "Koneksi database Backpack tidak tersedia.");
    BackpackMoneyBagId[playerid] = bagid;
    new query[192];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT money FROM backpack_bags WHERE id=%d AND owner_id=%d AND state IN (0,1) LIMIT 1",
        bagid, pData[playerid][pID]);
    if(!mysql_tquery(g_FishSQL, query, "Backpack_OnMoneyLoaded", "dd", playerid, bagid))
        return Error(playerid, "Gagal memuat Money Storage Backpack.");
    return 1;
}

forward Backpack_OnMoneyLoaded(playerid, bagid);
public Backpack_OnMoneyLoaded(playerid, bagid)
{
    if(!IsPlayerConnected(playerid) || BackpackMoneyBagId[playerid] != bagid)
        return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_num_rows() != 1)
        return Error(playerid, "Money Storage Backpack tidak ditemukan.");
    cache_get_value_name_int(0, "money", BackpackMoneyBalance[playerid]);
    new body[128];
    format(body, sizeof(body), "Deposit Money\nWithdraw Money\nBalance: %s",
        FormatMoney(BackpackMoneyBalance[playerid]));
    ShowPlayerDialog(playerid, DIALOG_BACKPACK_MONEY, DIALOG_STYLE_LIST,
        "Backpack Money Storage", body, "Pilih", "Kembali");
    return 1;
}

stock Backpack_ShowMoneyInput(playerid, direction)
{
    new prompt[160];
    if(direction == BACKPACK_MONEY_DEPOSIT)
        format(prompt, sizeof(prompt), "Saldo Backpack: %s\nUang kamu: %s\nMasukkan jumlah yang ingin disimpan:",
            FormatMoney(BackpackMoneyBalance[playerid]), FormatMoney(pData[playerid][pMoney]));
    else
        format(prompt, sizeof(prompt), "Saldo Backpack: %s\nMasukkan jumlah yang ingin diambil:",
            FormatMoney(BackpackMoneyBalance[playerid]));
    ShowPlayerDialog(playerid,
        direction == BACKPACK_MONEY_DEPOSIT ? DIALOG_BACKPACK_MONEY_DEPOSIT : DIALOG_BACKPACK_MONEY_WITHDRAW,
        DIALOG_STYLE_INPUT, "Backpack Money Storage", prompt, "Lanjut", "Kembali");
    return 1;
}

stock Backpack_MoneyRelease(playerid)
{
    if(BackpackMoneyTxnPlayer != playerid) return 0;
    BackpackMoneyBusy[playerid] = false;
    BackpackMoneyRollbackPending = false;
    InventoryTransferBusy[playerid] = false;
    FishStorageTransaction_End(FISH_TXN_BP_MONEY);
    BackpackMoneyTxnPlayer = INVALID_PLAYER_ID;
    return 1;
}

stock Backpack_MoneyAbort(playerid, const message[])
{
    if(BackpackMoneyTxnPlayer != playerid) return 0;
    if(BackpackMoneyRollbackPending) return 1;
    format(BackpackMoneyTxnError, sizeof(BackpackMoneyTxnError), "%s", message);
    BackpackMoneyRollbackPending = true;
    if(!mysql_tquery(g_FishSQL, "ROLLBACK", "Backpack_OnMoneyRollback", "d", playerid))
    {
        print("[BACKPACK] Money rollback could not be queued; transaction lock retained.");
        return 0;
    }
    return 1;
}

stock Backpack_StartMoneyTransaction(playerid, amount, direction)
{
    new bagid = BackpackMoneyBagId[playerid];
    if(amount < 1 || bagid < 1)
        return Error(playerid, "Jumlah uang atau Backpack tidak valid.");
    if(!Backpack_IsStorageAuthorized(playerid, bagid) ||
        Backpack_IsReadOnlyForPlayer(playerid, bagid))
        return Error(playerid, "Hanya pemilik Backpack dapat mengubah Money Storage.");
    if(BackpackMoneyBusy[playerid] || FishStorageTransactionBusy ||
        FishCargoTransactionBusy || FishCenterTransactionBusy || FishSellTransactionBusy ||
        InventoryTransferBusy[playerid])
        return Error(playerid, "Transaksi storage lain sedang diproses.");
    if(direction == BACKPACK_MONEY_DEPOSIT && amount > pData[playerid][pMoney])
        return Error(playerid, "Uang kamu tidak mencukupi.");
    if(direction == BACKPACK_MONEY_WITHDRAW &&
        pData[playerid][pMoney] > 2147483647 - amount)
        return Error(playerid, "Saldo uang melebihi batas aman.");
    BackpackMoneyBusy[playerid] = true;
    InventoryTransferBusy[playerid] = true;
    FishStorageTransactionOwner = FISH_TXN_BP_MONEY;
    FishStorageTransactionBusy = true;
    BackpackMoneyTxnPlayer = playerid;
    BackpackMoneyTxnBagId = bagid;
    BackpackMoneyTxnPlayerDbId = pData[playerid][pID];
    BackpackMoneyTxnAmount = amount;
    BackpackMoneyTxnDirection = direction;
    BackpackMoneyTxnError[0] = EOS;
    BackpackMoneyRollbackPending = false;
    if(!mysql_tquery(g_FishSQL, "START TRANSACTION", "Backpack_OnMoneyStarted", "d", playerid))
    {
        Backpack_MoneyRelease(playerid);
        return Error(playerid, "Transaksi Money Storage gagal dimulai.");
    }
    return 1;
}

forward Backpack_OnMoneyStarted(playerid);
public Backpack_OnMoneyStarted(playerid)
{
    if(BackpackMoneyTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0 || !IsPlayerConnected(playerid) ||
        pData[playerid][pID] != BackpackMoneyTxnPlayerDbId ||
        !Backpack_IsStorageAuthorized(playerid, BackpackMoneyTxnBagId))
        return Backpack_MoneyAbort(playerid, "Sesi atau akses Backpack berubah.");
    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT owner_id, state, money FROM backpack_bags WHERE id=%d FOR UPDATE",
        BackpackMoneyTxnBagId);
    if(!mysql_tquery(g_FishSQL, query, "Backpack_OnMoneyBagLocked", "d", playerid))
        return Backpack_MoneyAbort(playerid, "Gagal mengunci Money Storage.");
    return 1;
}

forward Backpack_OnMoneyBagLocked(playerid);
public Backpack_OnMoneyBagLocked(playerid)
{
    if(BackpackMoneyTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_num_rows() != 1)
        return Backpack_MoneyAbort(playerid, "Backpack tidak ditemukan di database.");
    new ownerid, bagState, balance;
    cache_get_value_name_int(0, "owner_id", ownerid);
    cache_get_value_name_int(0, "state", bagState);
    cache_get_value_name_int(0, "money", balance);
    if(ownerid != BackpackMoneyTxnPlayerDbId || (bagState != 0 && bagState != 1))
        return Backpack_MoneyAbort(playerid, "Pemilik atau status Backpack tidak valid.");
    if(BackpackMoneyTxnDirection == BACKPACK_MONEY_DEPOSIT)
    {
        if(BackpackMoneyTxnAmount > pData[playerid][pMoney] ||
            balance > 2147483647 - BackpackMoneyTxnAmount)
            return Backpack_MoneyAbort(playerid, "Saldo berubah atau kapasitas uang tidak cukup.");
        BackpackMoneyTxnNewBag = balance + BackpackMoneyTxnAmount;
        BackpackMoneyTxnNewPlayer = pData[playerid][pMoney] - BackpackMoneyTxnAmount;
    }
    else
    {
        if(BackpackMoneyTxnAmount > balance ||
            pData[playerid][pMoney] > 2147483647 - BackpackMoneyTxnAmount)
            return Backpack_MoneyAbort(playerid, "Saldo Money Storage tidak mencukupi.");
        BackpackMoneyTxnNewBag = balance - BackpackMoneyTxnAmount;
        BackpackMoneyTxnNewPlayer = pData[playerid][pMoney] + BackpackMoneyTxnAmount;
    }
    BackpackMoneyTxnOldBag = balance;
    new query[320];
    mysql_format(g_FishSQL, query, sizeof(query),
        "UPDATE backpack_bags SET money=%d WHERE id=%d AND owner_id=%d AND money=%d",
        BackpackMoneyTxnNewBag, BackpackMoneyTxnBagId,
        BackpackMoneyTxnPlayerDbId, BackpackMoneyTxnOldBag);
    if(!mysql_tquery(g_FishSQL, query, "Backpack_OnMoneyBagChanged", "d", playerid))
        return Backpack_MoneyAbort(playerid, "Gagal memperbarui saldo Backpack.");
    return 1;
}

forward Backpack_OnMoneyBagChanged(playerid);
public Backpack_OnMoneyBagChanged(playerid)
{
    if(BackpackMoneyTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() != 1)
        return Backpack_MoneyAbort(playerid, "Saldo Backpack berubah. Transaksi dibatalkan.");
    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "UPDATE players SET money=%d WHERE ID=%d",
        BackpackMoneyTxnNewPlayer, BackpackMoneyTxnPlayerDbId);
    if(!mysql_tquery(g_FishSQL, query, "Backpack_OnMoneyPlayerChanged", "d", playerid))
        return Backpack_MoneyAbort(playerid, "Gagal menyimpan saldo pemain.");
    return 1;
}

forward Backpack_OnMoneyPlayerChanged(playerid);
public Backpack_OnMoneyPlayerChanged(playerid)
{
    if(BackpackMoneyTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() != 1)
        return Backpack_MoneyAbort(playerid, "Saldo pemain gagal diperbarui.");
    if(!mysql_tquery(g_FishSQL, "COMMIT", "Backpack_OnMoneyCommitted", "d", playerid))
        return Backpack_MoneyAbort(playerid, "Commit Money Storage gagal dimulai.");
    return 1;
}

forward Backpack_OnMoneyCommitted(playerid);
public Backpack_OnMoneyCommitted(playerid)
{
    if(BackpackMoneyTxnPlayer != playerid) return 1;
    if(mysql_errno(g_FishSQL) != 0)
    {
        new query[320];
        mysql_format(g_SQL, query, sizeof(query),
            "SELECT money FROM backpack_bags WHERE id=%d LIMIT 1", BackpackMoneyTxnBagId);
        if(!mysql_tquery(g_SQL, query, "Backpack_OnMoneyVerified", "d", playerid))
            return 1;
        return 1;
    }
    return Backpack_CompleteMoneyTxn(playerid);
}

stock Backpack_CompleteMoneyTxn(playerid)
{
    if(BackpackMoneyTxnPlayer != playerid) return 0;
    new bagid = BackpackMoneyTxnBagId;
    new direction = BackpackMoneyTxnDirection;
    new amount = BackpackMoneyTxnAmount;
    if(IsPlayerConnected(playerid) && pData[playerid][pID] == BackpackMoneyTxnPlayerDbId)
        GivePlayerMoneyEx(playerid, direction == BACKPACK_MONEY_DEPOSIT ? -amount : amount);
    BackpackMoneyBalance[playerid] = BackpackMoneyTxnNewBag;
    Backpack_MoneyRelease(playerid);
    if(IsPlayerConnected(playerid))
    {
        new message[96];
        if(direction == BACKPACK_MONEY_DEPOSIT)
            format(message, sizeof(message), "Berhasil menyimpan uang ke Backpack.");
        else
            format(message, sizeof(message), "Berhasil mengambil uang dari Backpack.");
        SendClientMessage(playerid, -1, message);
        Backpack_OpenMoneyStorage(playerid, bagid);
    }
    return 1;
}

forward Backpack_OnMoneyVerified(playerid);
public Backpack_OnMoneyVerified(playerid)
{
    if(BackpackMoneyTxnPlayer != playerid) return 1;
    if(mysql_errno(g_SQL) != 0 || cache_num_rows() != 1)
        return 1;
    new balance;
    cache_get_value_name_int(0, "money", balance);
    if(balance == BackpackMoneyTxnNewBag)
        return Backpack_CompleteMoneyTxn(playerid);
    return Backpack_MoneyAbort(playerid, "Transaksi uang tidak tersimpan. Saldo tetap dipertahankan.");
}

forward Backpack_OnMoneyRollback(playerid);
public Backpack_OnMoneyRollback(playerid)
{
    if(BackpackMoneyTxnPlayer != playerid) return 1;
    new message[128];
    format(message, sizeof(message), "%s", BackpackMoneyTxnError);
    Backpack_MoneyRelease(playerid);
    if(IsPlayerConnected(playerid))
        Error(playerid, "%s", message);
    return 1;
}

stock Backpack_HandleDialog(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == DIALOG_BACKPACK_MAIN)
    {
        if(!response) return 1;
        new bagid = BackpackUiBag[playerid];
        if(!Backpack_IsStorageAuthorized(playerid, bagid))
            return Error(playerid, "Akses Backpack sudah tidak berlaku.");
        if(listitem == 0)
            return ItemStorage_Open(playerid, ITEM_STORAGE_BACKPACK, bagid, BackpackUiReadOnly[playerid]);
        if(listitem == 1)
            return Backpack_OpenWeaponStorage(playerid, bagid);
        if(listitem == 2)
            return Backpack_OpenMoneyStorage(playerid, bagid);
        return 1;
    }
    if(dialogid == DIALOG_BACKPACK_MONEY)
    {
        if(!response) return Backpack_OpenBagMenu(playerid, BackpackMoneyBagId[playerid]);
        if(listitem == 0) return Backpack_ShowMoneyInput(playerid, BACKPACK_MONEY_DEPOSIT);
        if(listitem == 1) return Backpack_ShowMoneyInput(playerid, BACKPACK_MONEY_WITHDRAW);
        return 1;
    }
    if(dialogid == DIALOG_BACKPACK_MONEY_DEPOSIT ||
        dialogid == DIALOG_BACKPACK_MONEY_WITHDRAW)
    {
        new direction = (dialogid == DIALOG_BACKPACK_MONEY_DEPOSIT) ?
            BACKPACK_MONEY_DEPOSIT : BACKPACK_MONEY_WITHDRAW;
        if(!response) return Backpack_OpenMoneyStorage(playerid, BackpackMoneyBagId[playerid]);
        new amount;
        if(sscanf(inputtext, "d", amount) || amount < 1)
            return Error(playerid, "Masukkan jumlah uang yang valid.");
        return Backpack_StartMoneyTransaction(playerid, amount, direction);
    }
    if(dialogid == DIALOG_BACKPACK_WEAPONS)
    {
        if(!response)
            return Backpack_OpenBagMenu(playerid, BackpackWeaponBagId[playerid]);
        if(listitem < 0 || listitem >= 3)
            return Error(playerid, "Slot senjata Backpack tidak valid.");
        BackpackWeaponSelectedSlot[playerid] = listitem;
        if(BackpackWeaponCache[playerid][listitem][0] > 0)
            return Backpack_StartWeaponTransaction(playerid, listitem, BACKPACK_WEAPON_WITHDRAW);
        if(BackpackWeaponReadOnly[playerid])
            return Error(playerid, "Pemain lain hanya dapat mengambil senjata yang sudah tersimpan.");
        return Backpack_StartWeaponTransaction(playerid, listitem, BACKPACK_WEAPON_STORE);
    }
    return 0;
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
        BackpackAutoDropPending[i] = false;
        BackpackAutoDropAttempts[i] = 0;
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
    BackpackAutoDropPending[playerid] = false;
    BackpackAutoDropAttempts[playerid] = 0;
    BackpackMoneyBagId[playerid] = 0;
    BackpackMoneyBalance[playerid] = 0;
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

