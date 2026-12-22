// General Add Item storage for Family, House, and Private Farm.
// All item transfers are executed on the dedicated MySQL connection inside a
// transaction. Runtime inventory memory is changed only after COMMIT succeeds.

#define ITEM_STORAGE_FAMILY (1)
#define ITEM_STORAGE_HOUSE (2)
#define ITEM_STORAGE_FARM (3)
#define ITEM_STORAGE_BACKPACK (4)
#define ITEM_STORAGE_DEPOSIT (1)
#define ITEM_STORAGE_WITHDRAW (2)
#define ITEM_STORAGE_MAX_SLOTS (30)
#define ITEM_STORAGE_HOUSE_SLOTS (10)
#define ITEM_STORAGE_BACKPACK_SLOTS (25)
#define ITEM_STORAGE_FARM_CAPACITY (60000)

// Serialized database transaction owners share g_FishSQL. OnQueryError routes
// failures to the subsystem that actually opened the transaction.
#define FISH_STORAGE_OWNER_NONE (0)
#define FISH_STORAGE_OWNER_ITEM_STORAGE (1)
#define FISH_STORAGE_OWNER_BACKPACK_DROP (2)
#define FISH_STORAGE_OWNER_BACKPACK_CLEANUP (3)
#define FISH_STORAGE_OWNER_BACKPACK_WEAPON (4)
#define FISH_STORAGE_OWNER_BOXITEM_CLAIM (5)
#define FISH_STORAGE_OWNER_BOXITEM_INSURANCE (6)
#define FISH_STORAGE_OWNER_BOXITEM_RENTAL (7)
#define FISH_STORAGE_OWNER_VEHICLE_TRUNK (8)

new FishStorageTransactionOwner = FISH_STORAGE_OWNER_NONE;

stock FishStorageTransaction_End(owner)
{
    if(FishStorageTransactionOwner != owner)
    {
        printf("[STORAGE TXN] Refused to release mismatched owner=%d active=%d.",
            owner, FishStorageTransactionOwner);
        return 0;
    }
    FishStorageTransactionOwner = FISH_STORAGE_OWNER_NONE;
    FishStorageTransactionBusy = false;
    return 1;
}

stock FishStorageTransaction_IsOwner(owner)
{
    return FishStorageTransactionBusy && FishStorageTransactionOwner == owner;
}

new ItemStorageContextType[MAX_PLAYERS];
new ItemStorageContextOwner[MAX_PLAYERS];
new bool:ItemStorageContextReadOnly[MAX_PLAYERS];
new ItemStorageSelectedSlot[MAX_PLAYERS];
new ItemStorageDirection[MAX_PLAYERS];
new ItemStoragePendingItem[MAX_PLAYERS][32];
new ItemStoragePendingModel[MAX_PLAYERS];
new ItemStorageInventorySelection[MAX_PLAYERS][MAX_INVENTORY];
new ItemStorageSlotItem[MAX_PLAYERS][ITEM_STORAGE_MAX_SLOTS][32];
new ItemStorageSlotModel[MAX_PLAYERS][ITEM_STORAGE_MAX_SLOTS];
new ItemStorageSlotQuantity[MAX_PLAYERS][ITEM_STORAGE_MAX_SLOTS];

new bool:ItemStorageTxnPlayerBusy[MAX_PLAYERS];
new ItemStorageTxnPlayer = INVALID_PLAYER_ID;
new ItemStorageTxnType;
new ItemStorageTxnOwner;
new ItemStorageTxnSlot;
new ItemStorageTxnDirection;
new ItemStorageTxnDbId;
new ItemStorageTxnQuantity;
new ItemStorageTxnModel;
new ItemStorageTxnInventoryId;
new ItemStorageTxnInventoryQuantity;
new ItemStorageTxnStorageQuantity;
new ItemStorageTxnCapacity;
new ItemStorageTxnNewInventoryId;
new bool:ItemStorageTxnInventoryExists;
new bool:ItemStorageCommitVerifyBusy;
new bool:ItemStorageRollbackPending;
new ItemStorageTxnItem[32];
new ItemStorageTxnError[MAX_PLAYERS][128];

stock ItemStorage_GetSlotCount(type, ownerid)
{
    if(type == ITEM_STORAGE_FAMILY)
    {
        if(ownerid < 0 || ownerid >= MAX_FAMILY) return 0;
        if(fData[ownerid][fStorageSlots] < 1) return 10;
        if(fData[ownerid][fStorageSlots] > ITEM_STORAGE_MAX_SLOTS) return ITEM_STORAGE_MAX_SLOTS;
        return fData[ownerid][fStorageSlots];
    }
    if(type == ITEM_STORAGE_HOUSE)
        return ITEM_STORAGE_HOUSE_SLOTS;
    if(type == ITEM_STORAGE_FARM)
        return ITEM_STORAGE_MAX_SLOTS;
    if(type == ITEM_STORAGE_BACKPACK)
        return ITEM_STORAGE_BACKPACK_SLOTS;
    return 0;
}

stock ItemStorage_GetCapacity(type, ownerid)
{
    if(type == ITEM_STORAGE_FAMILY)
    {
        if(ownerid < 0 || ownerid >= MAX_FAMILY) return 0;
        return fData[ownerid][fStorageMax];
    }
    if(type == ITEM_STORAGE_HOUSE)
        return House_GetStorageCapacity(ownerid);
    // Every Private Farm has its own independent 60 kg item-storage limit.
    if(type == ITEM_STORAGE_FARM)
        return ITEM_STORAGE_FARM_CAPACITY;
    if(type == ITEM_STORAGE_BACKPACK)
        return 50000;
    return 0;
}

stock ItemStorage_GetOwnerColumn(type, column[], size)
{
    if(type == ITEM_STORAGE_FAMILY) format(column, size, "family_id");
    else if(type == ITEM_STORAGE_HOUSE) format(column, size, "house_id");
    else if(type == ITEM_STORAGE_FARM) format(column, size, "farm_id");
    else if(type == ITEM_STORAGE_BACKPACK) format(column, size, "backpack_id");
    else return 0;
    return 1;
}

stock ItemStorage_GetTable(type, table[], size)
{
    if(type == ITEM_STORAGE_FAMILY)
        format(table, size, "family_storage_items");
    else if(type == ITEM_STORAGE_HOUSE)
        format(table, size, "house_storage_items");
    else if(type == ITEM_STORAGE_FARM)
        format(table, size, "privatefarm_storage_items");
    else if(type == ITEM_STORAGE_BACKPACK)
        format(table, size, "backpack_storage_items");
    else
        return 0;
    return 1;
}

stock ItemStorage_IsAuthorized(playerid, type, ownerid)
{
    if(!IsPlayerConnected(playerid) || !pData[playerid][IsLoggedIn]) return 0;
    if(type == ITEM_STORAGE_FAMILY)
    {
        if(ownerid < 0 || ownerid >= MAX_FAMILY) return 0;
        if(pData[playerid][pFamily] != ownerid || !Iter_Contains(FAMILYS, ownerid)) return 0;
        if(!IsPlayerInRangeOfPoint(playerid, 4.0, fData[ownerid][fSafeposX],
            fData[ownerid][fSafeposY], fData[ownerid][fSafeposZ])) return 0;
        return 1;
    }
    if(type == ITEM_STORAGE_HOUSE)
    {
        if(ownerid < 0 || ownerid >= MAX_HOUSES) return 0;
        if(pData[playerid][pInHouse] != ownerid || !Iter_Contains(Houses, ownerid)) return 0;
        if(!Player_OwnsHouse2(playerid, ownerid)) return 0;
        return 1;
    }
    if(type == ITEM_STORAGE_FARM)
        return Pfarm_IsStorageAuthorized(playerid, ownerid);
    if(type == ITEM_STORAGE_BACKPACK)
        return Backpack_IsStorageAuthorized(playerid, ownerid);
    return 0;
}

stock ItemStorage_Open(playerid, type, ownerid, bool:readOnly = false)
{
    if(!ItemStorage_IsAuthorized(playerid, type, ownerid))
        return Error(playerid, "Kamu tidak memiliki akses ke penyimpanan ini.");
    if(g_FishSQL == MYSQL_INVALID_HANDLE)
        return Error(playerid, "Koneksi database storage belum tersedia.");
    if(ItemStorageTxnPlayerBusy[playerid] || FishStorageTransactionBusy ||
        FishCargoTransactionBusy || FishCenterTransactionBusy || FishSellTransactionBusy)
        return Error(playerid, "Storage sedang diproses oleh transaksi lain.");

    ItemStorageContextType[playerid] = type;
    ItemStorageContextOwner[playerid] = ownerid;
    ItemStorageContextReadOnly[playerid] = readOnly;

    new query[256], table[32], ownerColumn[16];
    ItemStorage_GetTable(type, table, sizeof(table));
    ItemStorage_GetOwnerColumn(type, ownerColumn, sizeof(ownerColumn));
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT slot_id, item_name, item_model, quantity FROM %s WHERE %s=%d ORDER BY slot_id",
        table, ownerColumn, ownerid);

    if(!mysql_tquery(g_FishSQL, query, "ItemStorage_OnSlotsLoaded", "ddd", playerid, type, ownerid))
        return Error(playerid, "Gagal membuka penyimpanan item.");
    return 1;
}

forward ItemStorage_OnSlotsLoaded(playerid, type, ownerid);
public ItemStorage_OnSlotsLoaded(playerid, type, ownerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0)
        return Error(playerid, "Gagal memuat daftar penyimpanan item.");
    if(ItemStorageContextType[playerid] != type || ItemStorageContextOwner[playerid] != ownerid) return 1;
    if(!ItemStorage_IsAuthorized(playerid, type, ownerid))
        return Error(playerid, "Akses penyimpanan sudah tidak berlaku.");

    for(new i = 0; i < ITEM_STORAGE_MAX_SLOTS; i++)
    {
        ItemStorageSlotItem[playerid][i][0] = EOS;
        ItemStorageSlotModel[playerid][i] = 0;
        ItemStorageSlotQuantity[playerid][i] = 0;
    }

    new totalWeight, rows = cache_num_rows();
    for(new row = 0; row < rows; row++)
    {
        new slot, name[32], model, quantity;
        cache_get_value_name_int(row, "slot_id", slot);
        cache_get_value_name(row, "item_name", name);
        cache_get_value_name_int(row, "item_model", model);
        cache_get_value_name_int(row, "quantity", quantity);
        if(slot < 0 || slot >= ItemStorage_GetSlotCount(type, ownerid)) continue;
        if(!Inventory_IsKnownItem(name))
            return Error(playerid, "Storage berisi item yang belum terdaftar. Hubungi administrator.");
        format(ItemStorageSlotItem[playerid][slot], 32, "%s", name);
        ItemStorageSlotModel[playerid][slot] = model;
        ItemStorageSlotQuantity[playerid][slot] = quantity;
        totalWeight += Inventory_GetItemWeight(name) * quantity;
    }

    new slots = ItemStorage_GetSlotCount(type, ownerid);
    new capacity = ItemStorage_GetCapacity(type, ownerid);
    new dialog[4096], line[112], title[96];
    if(type == ITEM_STORAGE_FARM)
        format(title, sizeof(title), "Private Farm Storage - %d.%03d / 60.000 kg", totalWeight / 1000, totalWeight % 1000);
    else if(type == ITEM_STORAGE_BACKPACK)
        format(title, sizeof(title), "Backpack - %d.%03d / 50.000 kg%s", totalWeight / 1000, totalWeight % 1000, ItemStorageContextReadOnly[playerid] ? " (Read only)" : "");
    else
        format(title, sizeof(title), "Item Storage - %d.%03d / %d.%03d kg",
            totalWeight / 1000, totalWeight % 1000, capacity / 1000, capacity % 1000);
    format(dialog, sizeof(dialog), "Slot\tItem\tJumlah\n");

    for(new i = 0; i < slots; i++)
    {
        if(ItemStorageSlotQuantity[playerid][i] > 0)
            format(line, sizeof(line), "%d\t%s\t%d\n", i + 1,
                ItemStorageSlotItem[playerid][i], ItemStorageSlotQuantity[playerid][i]);
        else
            format(line, sizeof(line), "%d\t{AFAFAF}Add Item\t-\n", i + 1);
        strcat(dialog, line);
    }
    ShowPlayerDialog(playerid, DIALOG_STORAGE_SLOTS, DIALOG_STYLE_TABLIST_HEADERS,
        title, dialog, "Pilih", "Kembali");
    return 1;
}

stock ItemStorage_ShowInventoryItems(playerid)
{
    new dialog[3072], line[96], count;
    format(dialog, sizeof(dialog), "Item\tJumlah\n");
    for(new i = 0; i < MAX_INVENTORY; i++)
    {
        if(!InventoryData[playerid][i][invExists]) continue;
        new name[32];
        strunpack(name, InventoryData[playerid][i][invItem]);
        if(!Inventory_IsKnownItem(name)) continue;
        ItemStorageInventorySelection[playerid][count] = i;
        format(line, sizeof(line), "%s\t%d\n", name, InventoryData[playerid][i][invQuantity]);
        strcat(dialog, line);
        count++;
        if(count >= MAX_INVENTORY) break;
    }
    if(!count)
        return Error(playerid, "Tidak ada item inventory yang dapat disimpan.");
    ShowPlayerDialog(playerid, DIALOG_STORAGE_INVENTORY, DIALOG_STYLE_TABLIST_HEADERS,
        "Pilih Item untuk Disimpan", dialog, "Pilih", "Kembali");
    return 1;
}

stock ItemStorage_ShowAmount(playerid)
{
    new prompt[160];
    if(ItemStorageDirection[playerid] == ITEM_STORAGE_DEPOSIT)
        format(prompt, sizeof(prompt), "Masukkan jumlah %s yang ingin disimpan:", ItemStoragePendingItem[playerid]);
    else
        format(prompt, sizeof(prompt), "Masukkan jumlah %s yang ingin diambil:", ItemStoragePendingItem[playerid]);
    ShowPlayerDialog(playerid, DIALOG_STORAGE_AMOUNT, DIALOG_STYLE_INPUT,
        "Jumlah Item", prompt, "Lanjut", "Batal");
    return 1;
}

stock ItemStorage_StartTransaction(playerid, quantity)
{
    if(quantity < 1) return Error(playerid, "Jumlah item harus lebih dari 0.");
    if(ItemStorageContextReadOnly[playerid] && ItemStorageDirection[playerid] == ITEM_STORAGE_DEPOSIT)
        return Error(playerid, "Pemain lain hanya dapat mengambil isi Backpack, bukan menyimpan item.");
    if(!ItemStorage_IsAuthorized(playerid, ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]))
        return Error(playerid, "Akses penyimpanan sudah tidak berlaku.");
    if(ItemStorageTxnPlayerBusy[playerid] || FishStorageTransactionBusy ||
        FishCargoTransactionBusy || FishCenterTransactionBusy || FishSellTransactionBusy)
        return Error(playerid, "Transaksi storage lain sedang diproses.");
    if(ItemStorage_GetSlotCount(ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]) < 1 ||
        ItemStorage_GetCapacity(ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]) < 1)
        return Error(playerid, "Konfigurasi kapasitas storage tidak valid.");
    if(g_FishSQL == MYSQL_INVALID_HANDLE)
        return Error(playerid, "Koneksi database storage belum tersedia.");

    format(ItemStorageTxnItem, sizeof(ItemStorageTxnItem), "%s", ItemStoragePendingItem[playerid]);
    ItemStorageTxnModel = ItemStoragePendingModel[playerid];
    // Backpack rows carry a stable invID linked to backpack_bags and their
    // contents. Generic storage rows cannot preserve that identity.
    if(!strcmp(ItemStorageTxnItem, "Backpack", true) ||
        !strcmp(ItemStorageTxnItem, "Tas", true))
        return Error(playerid, "Backpack tidak dapat disimpan sebagai item biasa. Gunakan Backpack langsung.");
    if(!Inventory_IsKnownItem(ItemStorageTxnItem))
        return Error(playerid, "Item tidak terdaftar dalam inventory.");

    if(ItemStorageDirection[playerid] == ITEM_STORAGE_DEPOSIT)
    {
        new itemid = Inventory_GetItemID(playerid, ItemStorageTxnItem);
        if(itemid == -1 || InventoryData[playerid][itemid][invQuantity] < quantity)
            return Error(playerid, "Jumlah item di inventory tidak mencukupi.");
        ItemStorageTxnModel = InventoryData[playerid][itemid][invModel];
    }
    else
    {
        if(ItemStorageSelectedSlot[playerid] < 0 ||
            ItemStorageSelectedSlot[playerid] >= ItemStorage_GetSlotCount(ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]))
            return Error(playerid, "Slot storage tidak valid.");
        if(ItemStorageSlotQuantity[playerid][ItemStorageSelectedSlot[playerid]] < quantity)
            return Error(playerid, "Jumlah item di storage tidak mencukupi.");
        if(Inventory_GetWeight(playerid) + Inventory_GetItemWeight(ItemStorageTxnItem) * quantity > 50000)
            return Error(playerid, "Inventory akan melebihi kapasitas 50 kg.");
        if(Inventory_GetItemID(playerid, ItemStorageTxnItem) == -1 && Inventory_GetFreeID(playerid) == -1)
            return Error(playerid, "Slot inventory penuh.");
        ItemStorageTxnModel = ItemStorageSlotModel[playerid][ItemStorageSelectedSlot[playerid]];
    }

    ItemStorageTxnPlayerBusy[playerid] = true;
    InventoryTransferBusy[playerid] = true;
    FishStorageTransactionOwner = FISH_STORAGE_OWNER_ITEM_STORAGE;
    FishStorageTransactionBusy = true;
    ItemStorageTxnPlayer = playerid;
    ItemStorageTxnType = ItemStorageContextType[playerid];
    ItemStorageTxnOwner = ItemStorageContextOwner[playerid];
    ItemStorageTxnSlot = ItemStorageSelectedSlot[playerid];
    ItemStorageTxnDirection = ItemStorageDirection[playerid];
    ItemStorageTxnDbId = pData[playerid][pID];
    ItemStorageTxnQuantity = quantity;
    ItemStorageTxnInventoryId = 0;
    ItemStorageTxnInventoryQuantity = 0;
    ItemStorageTxnStorageQuantity = 0;
    ItemStorageTxnCapacity = ItemStorage_GetCapacity(ItemStorageTxnType, ItemStorageTxnOwner);
    ItemStorageTxnNewInventoryId = 0;
    ItemStorageTxnInventoryExists = false;
    ItemStorageTxnError[playerid][0] = EOS;

    if(!mysql_tquery(g_FishSQL, "START TRANSACTION", "ItemStorage_OnTransactionStarted", "d", playerid))
    {
        ItemStorageTxnPlayerBusy[playerid] = false;
        InventoryTransferBusy[playerid] = false;
        FishStorageTransaction_End(FISH_STORAGE_OWNER_ITEM_STORAGE);
        ItemStorageTxnPlayer = INVALID_PLAYER_ID;
        return Error(playerid, "Transaksi storage tidak dapat dimulai.");
    }
    return 1;
}

stock ItemStorage_TransactionIsCurrent(playerid)
{
    return FishStorageTransaction_IsOwner(FISH_STORAGE_OWNER_ITEM_STORAGE) && ItemStorageTxnPlayer == playerid &&
        playerid >= 0 && playerid < MAX_PLAYERS && ItemStorageTxnPlayerBusy[playerid];
}

stock ItemStorage_ReleaseTransaction(playerid)
{
    if(!ItemStorage_TransactionIsCurrent(playerid)) return 0;
    FishStorageTransaction_End(FISH_STORAGE_OWNER_ITEM_STORAGE);
    ItemStorageRollbackPending = false;
    ItemStorageCommitVerifyBusy = false;
    ItemStorageTxnPlayer = INVALID_PLAYER_ID;
    ItemStorageTxnPlayerBusy[playerid] = false;
    InventoryTransferBusy[playerid] = false;
    return 1;
}

stock ItemStorage_AbortTransaction(playerid, const message[])
{
    if(!ItemStorage_TransactionIsCurrent(playerid)) return 0;
    if(ItemStorageRollbackPending) return 1;
    format(ItemStorageTxnError[playerid], 128, "%s", message);
    ItemStorageRollbackPending = true;
    if(!mysql_tquery(g_FishSQL, "ROLLBACK", "ItemStorage_OnRollback", "d", playerid))
    {
        print("[ITEM STORAGE] ROLLBACK could not be queued; transaction lock remains held.");
        return 0;
    }
    return 1;
}

forward ItemStorage_OnTransactionStarted(playerid);
public ItemStorage_OnTransactionStarted(playerid)
{
    if(!ItemStorage_TransactionIsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0 || !IsPlayerConnected(playerid) ||
        pData[playerid][pID] != ItemStorageTxnDbId ||
        !ItemStorage_IsAuthorized(playerid, ItemStorageTxnType, ItemStorageTxnOwner))
        return ItemStorage_AbortTransaction(playerid, "Transaksi dibatalkan karena sesi atau akses berubah.");

    new query[256], table[32], ownerColumn[16];
    ItemStorage_GetTable(ItemStorageTxnType, table, sizeof(table));
    ItemStorage_GetOwnerColumn(ItemStorageTxnType, ownerColumn, sizeof(ownerColumn));
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT slot_id, item_name, item_model, quantity FROM %s WHERE %s=%d ORDER BY slot_id FOR UPDATE",
        table, ownerColumn, ItemStorageTxnOwner);
    if(!mysql_tquery(g_FishSQL, query, "ItemStorage_OnStorageLocked", "d", playerid))
        return ItemStorage_AbortTransaction(playerid, "Query pembacaan storage gagal dimulai.");
    return 1;
}

forward ItemStorage_OnStorageLocked(playerid);
public ItemStorage_OnStorageLocked(playerid)
{
    if(!ItemStorage_TransactionIsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0)
        return ItemStorage_AbortTransaction(playerid, "Gagal membaca storage. Transaksi dibatalkan.");

    new totalWeight, slots = ItemStorage_GetSlotCount(ItemStorageTxnType, ItemStorageTxnOwner);
    for(new i = 0; i < ITEM_STORAGE_MAX_SLOTS; i++)
    {
        ItemStorageSlotItem[playerid][i][0] = EOS;
        ItemStorageSlotModel[playerid][i] = 0;
        ItemStorageSlotQuantity[playerid][i] = 0;
    }

    for(new row = 0; row < cache_num_rows(); row++)
    {
        new slot, name[32], model, quantity;
        cache_get_value_name_int(row, "slot_id", slot);
        cache_get_value_name(row, "item_name", name);
        cache_get_value_name_int(row, "item_model", model);
        cache_get_value_name_int(row, "quantity", quantity);
        if(slot < 0 || slot >= slots) continue;
        if(!Inventory_IsKnownItem(name))
            return ItemStorage_AbortTransaction(playerid, "Storage berisi item yang tidak terdaftar. Hubungi administrator.");
        format(ItemStorageSlotItem[playerid][slot], 32, "%s", name);
        ItemStorageSlotModel[playerid][slot] = model;
        ItemStorageSlotQuantity[playerid][slot] = quantity;
        totalWeight += Inventory_GetItemWeight(name) * quantity;
    }

    if(ItemStorageTxnSlot < 0 || ItemStorageTxnSlot >= slots)
        return ItemStorage_AbortTransaction(playerid, "Slot storage tidak valid.");

    ItemStorageTxnStorageQuantity = ItemStorageSlotQuantity[playerid][ItemStorageTxnSlot];
    if(ItemStorageTxnDirection == ITEM_STORAGE_DEPOSIT)
    {
        if(ItemStorageTxnStorageQuantity > 0 &&
            strcmp(ItemStorageSlotItem[playerid][ItemStorageTxnSlot], ItemStorageTxnItem, true))
            return ItemStorage_AbortTransaction(playerid, "Slot sudah berisi jenis item lain.");
        if(ItemStorageTxnCapacity > 0 &&
            totalWeight + Inventory_GetItemWeight(ItemStorageTxnItem) * ItemStorageTxnQuantity > ItemStorageTxnCapacity)
            return ItemStorage_AbortTransaction(playerid, "Kapasitas berat storage tidak mencukupi.");
    }
    else
    {
        if(ItemStorageTxnStorageQuantity < ItemStorageTxnQuantity ||
            strcmp(ItemStorageSlotItem[playerid][ItemStorageTxnSlot], ItemStorageTxnItem, true))
            return ItemStorage_AbortTransaction(playerid, "Isi slot berubah. Buka kembali storage.");
        if(Inventory_GetWeight(playerid) + Inventory_GetItemWeight(ItemStorageTxnItem) * ItemStorageTxnQuantity > 50000)
            return ItemStorage_AbortTransaction(playerid, "Inventory akan melebihi kapasitas 50 kg.");
        if(Inventory_GetItemID(playerid, ItemStorageTxnItem) == -1 && Inventory_GetFreeID(playerid) == -1)
            return ItemStorage_AbortTransaction(playerid, "Slot inventory penuh.");
    }

    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT invID, invQuantity, invModel FROM inventory WHERE ID=%d AND invItem='%e' ORDER BY invID ASC LIMIT 1 FOR UPDATE",
        ItemStorageTxnDbId, ItemStorageTxnItem);
    mysql_tquery(g_FishSQL, query, "ItemStorage_OnInventoryLocked", "d", playerid);
    return 1;
}

forward ItemStorage_OnInventoryLocked(playerid);
public ItemStorage_OnInventoryLocked(playerid)
{
    if(!ItemStorage_TransactionIsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0)
        return ItemStorage_AbortTransaction(playerid, "Gagal mengunci data inventory.");

    ItemStorageTxnInventoryExists = (cache_num_rows() > 0);
    if(ItemStorageTxnInventoryExists)
    {
        cache_get_value_name_int(0, "invID", ItemStorageTxnInventoryId);
        cache_get_value_name_int(0, "invQuantity", ItemStorageTxnInventoryQuantity);
        cache_get_value_name_int(0, "invModel", ItemStorageTxnModel);
        ItemStorageTxnNewInventoryId = ItemStorageTxnInventoryId;
    }

    if(ItemStorageTxnDirection == ITEM_STORAGE_DEPOSIT)
    {
        if(!ItemStorageTxnInventoryExists || ItemStorageTxnInventoryQuantity < ItemStorageTxnQuantity)
            return ItemStorage_AbortTransaction(playerid, "Jumlah item di database inventory tidak mencukupi.");
        new query[256];
        if(ItemStorageTxnInventoryQuantity == ItemStorageTxnQuantity)
            mysql_format(g_FishSQL, query, sizeof(query),
                "DELETE FROM inventory WHERE ID=%d AND invID=%d AND invQuantity>=%d",
                ItemStorageTxnDbId, ItemStorageTxnInventoryId, ItemStorageTxnQuantity);
        else
            mysql_format(g_FishSQL, query, sizeof(query),
                "UPDATE inventory SET invQuantity=invQuantity-%d WHERE ID=%d AND invID=%d AND invQuantity>=%d",
                ItemStorageTxnQuantity, ItemStorageTxnDbId, ItemStorageTxnInventoryId, ItemStorageTxnQuantity);
        if(!mysql_tquery(g_FishSQL, query, "ItemStorage_OnInventoryDebited", "d", playerid))
            return ItemStorage_AbortTransaction(playerid, "Query pengurangan inventory gagal dimulai.");
    }
    else
    {
        ItemStorage_ApplyStorageDebit(playerid);
    }
    return 1;
}

stock ItemStorage_ApplyStorageDebit(playerid)
{
    new query[320], table[32], ownerColumn[16];
    ItemStorage_GetTable(ItemStorageTxnType, table, sizeof(table));
    ItemStorage_GetOwnerColumn(ItemStorageTxnType, ownerColumn, sizeof(ownerColumn));
    if(ItemStorageTxnStorageQuantity == ItemStorageTxnQuantity)
        mysql_format(g_FishSQL, query, sizeof(query),
            "DELETE FROM %s WHERE %s=%d AND slot_id=%d AND quantity>=%d",
            table, ownerColumn, ItemStorageTxnOwner, ItemStorageTxnSlot, ItemStorageTxnQuantity);
    else
        mysql_format(g_FishSQL, query, sizeof(query),
            "UPDATE %s SET quantity=quantity-%d WHERE %s=%d AND slot_id=%d AND quantity>=%d",
            table, ItemStorageTxnQuantity, ownerColumn, ItemStorageTxnOwner, ItemStorageTxnSlot, ItemStorageTxnQuantity);
    if(!mysql_tquery(g_FishSQL, query, "ItemStorage_OnStorageDebited", "d", playerid))
        return ItemStorage_AbortTransaction(playerid, "Query pengurangan storage gagal dimulai.");
    return 1;
}

forward ItemStorage_OnInventoryDebited(playerid);
public ItemStorage_OnInventoryDebited(playerid)
{
    if(!ItemStorage_TransactionIsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() < 1)
        return ItemStorage_AbortTransaction(playerid, "Pengurangan inventory gagal. Transaksi dibatalkan.");
    ItemStorage_ApplyStorageCredit(playerid);
    return 1;
}

stock ItemStorage_ApplyStorageCredit(playerid)
{
    new query[384], table[32], ownerColumn[16];
    ItemStorage_GetTable(ItemStorageTxnType, table, sizeof(table));
    ItemStorage_GetOwnerColumn(ItemStorageTxnType, ownerColumn, sizeof(ownerColumn));
    if(ItemStorageTxnStorageQuantity > 0)
        mysql_format(g_FishSQL, query, sizeof(query),
            "UPDATE %s SET quantity=quantity+%d WHERE %s=%d AND slot_id=%d AND item_name='%e'",
            table, ItemStorageTxnQuantity, ownerColumn, ItemStorageTxnOwner, ItemStorageTxnSlot, ItemStorageTxnItem);
    else
        mysql_format(g_FishSQL, query, sizeof(query),
            "INSERT INTO %s (%s, slot_id, item_name, item_model, quantity) VALUES (%d,%d,'%e',%d,%d)",
            table, ownerColumn, ItemStorageTxnOwner, ItemStorageTxnSlot, ItemStorageTxnItem, ItemStorageTxnModel, ItemStorageTxnQuantity);
    if(!mysql_tquery(g_FishSQL, query, "ItemStorage_OnStorageCredited", "d", playerid))
        return ItemStorage_AbortTransaction(playerid, "Query penambahan storage gagal dimulai.");
    return 1;
}

forward ItemStorage_OnStorageCredited(playerid);
public ItemStorage_OnStorageCredited(playerid)
{
    if(!ItemStorage_TransactionIsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() < 1)
        return ItemStorage_AbortTransaction(playerid, "Penyimpanan item gagal diperbarui. Transaksi dibatalkan.");
    if(!mysql_tquery(g_FishSQL, "COMMIT", "ItemStorage_OnCommitted", "d", playerid))
        return ItemStorage_AbortTransaction(playerid, "Commit transaksi storage gagal dimulai.");
    return 1;
}

forward ItemStorage_OnStorageDebited(playerid);
public ItemStorage_OnStorageDebited(playerid)
{
    if(!ItemStorage_TransactionIsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() < 1)
        return ItemStorage_AbortTransaction(playerid, "Pengurangan storage gagal. Transaksi dibatalkan.");
    ItemStorage_ApplyInventoryCredit(playerid);
    return 1;
}

stock ItemStorage_ApplyInventoryCredit(playerid)
{
    new query[384];
    if(ItemStorageTxnInventoryExists)
        mysql_format(g_FishSQL, query, sizeof(query),
            "UPDATE inventory SET invQuantity=invQuantity+%d WHERE ID=%d AND invID=%d",
            ItemStorageTxnQuantity, ItemStorageTxnDbId, ItemStorageTxnInventoryId);
    else
        mysql_format(g_FishSQL, query, sizeof(query),
            "INSERT INTO inventory (ID, invItem, invModel, invQuantity) VALUES (%d,'%e',%d,%d)",
            ItemStorageTxnDbId, ItemStorageTxnItem, ItemStorageTxnModel, ItemStorageTxnQuantity);
    if(!mysql_tquery(g_FishSQL, query, "ItemStorage_OnInventoryCredited", "d", playerid))
        return ItemStorage_AbortTransaction(playerid, "Query penambahan inventory gagal dimulai.");
    return 1;
}

forward ItemStorage_OnInventoryCredited(playerid);
public ItemStorage_OnInventoryCredited(playerid)
{
    if(!ItemStorage_TransactionIsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() < 1)
        return ItemStorage_AbortTransaction(playerid, "Penambahan inventory gagal. Transaksi dibatalkan.");
    if(!ItemStorageTxnInventoryExists)
        ItemStorageTxnNewInventoryId = cache_insert_id();
    if(!mysql_tquery(g_FishSQL, "COMMIT", "ItemStorage_OnCommitted", "d", playerid))
        return ItemStorage_AbortTransaction(playerid, "Commit transaksi storage gagal dimulai.");
    return 1;
}

stock ItemStorage_FinalizeCommitted(playerid)
{
    if(!ItemStorage_TransactionIsCurrent(playerid)) return 0;

    if(IsPlayerConnected(playerid) && pData[playerid][pID] == ItemStorageTxnDbId)
    {
        new itemid = Inventory_GetItemID(playerid, ItemStorageTxnItem);
        if(ItemStorageTxnDirection == ITEM_STORAGE_DEPOSIT)
        {
            if(itemid != -1)
            {
                InventoryData[playerid][itemid][invQuantity] -= ItemStorageTxnQuantity;
                if(InventoryData[playerid][itemid][invQuantity] < 1)
                {
                    InventoryData[playerid][itemid][invExists] = false;
                    InventoryData[playerid][itemid][invModel] = 0;
                    InventoryData[playerid][itemid][invQuantity] = 0;
                    InventoryData[playerid][itemid][invID] = 0;
                    strpack(InventoryData[playerid][itemid][invItem], "", 32 char);
                }
            }
        }
        else
        {
            if(itemid == -1)
            {
                itemid = Inventory_GetFreeID(playerid);
                if(itemid != -1)
                {
                    InventoryData[playerid][itemid][invExists] = true;
                    InventoryData[playerid][itemid][invID] = ItemStorageTxnNewInventoryId;
                    InventoryData[playerid][itemid][invModel] = ItemStorageTxnModel;
                    InventoryData[playerid][itemid][invQuantity] = ItemStorageTxnQuantity;
                    strpack(InventoryData[playerid][itemid][invItem], ItemStorageTxnItem, 32 char);
                }
            }
            else
                InventoryData[playerid][itemid][invQuantity] += ItemStorageTxnQuantity;
        }
    }

    new bool:wasReadOnly = ItemStorageContextReadOnly[playerid];
    new storageType = ItemStorageTxnType;
    new storageOwner = ItemStorageTxnOwner;
    new quantity = ItemStorageTxnQuantity;
    new itemName[32];
    format(itemName, sizeof(itemName), "%s", ItemStorageTxnItem);

    if(storageType == ITEM_STORAGE_BACKPACK)
        Backpack_CheckEmpty(storageOwner);

    ItemStorage_ReleaseTransaction(playerid);
    if(IsPlayerConnected(playerid))
    {
        if(ItemStorageTxnDirection == ITEM_STORAGE_DEPOSIT)
            Info(playerid, "Berhasil menyimpan %d %s ke storage.", quantity, itemName);
        else
            Info(playerid, "Berhasil mengambil %d %s dari storage.", quantity, itemName);
        ItemStorage_Open(playerid, storageType, storageOwner, wasReadOnly);
    }
    return 1;
}

stock ItemStorage_VerifyCommit(playerid)
{
    if(!ItemStorage_TransactionIsCurrent(playerid) || ItemStorageCommitVerifyBusy)
        return 0;

    ItemStorageCommitVerifyBusy = true;
    new table[32], ownerColumn[16], query[768];
    ItemStorage_GetTable(ItemStorageTxnType, table, sizeof(table));
    ItemStorage_GetOwnerColumn(ItemStorageTxnType, ownerColumn, sizeof(ownerColumn));
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT COALESCE((SELECT quantity FROM %s WHERE %s=%d AND slot_id=%d AND item_name='%e' LIMIT 1),0) AS storage_quantity, COALESCE((SELECT SUM(invQuantity) FROM inventory WHERE ID=%d AND invItem='%e'),0) AS inventory_quantity",
        table, ownerColumn, ItemStorageTxnOwner, ItemStorageTxnSlot,
        ItemStorageTxnItem, ItemStorageTxnDbId, ItemStorageTxnItem);
    if(!mysql_tquery(g_SQL, query, "ItemStorage_OnCommitVerified", "d", playerid))
    {
        ItemStorageCommitVerifyBusy = false;
        print("[ITEM STORAGE] Could not queue COMMIT reconciliation; transaction remains locked.");
        return 0;
    }
    return 1;
}

forward ItemStorage_OnCommitVerified(playerid);
public ItemStorage_OnCommitVerified(playerid)
{
    if(!ItemStorage_TransactionIsCurrent(playerid)) return 1;
    ItemStorageCommitVerifyBusy = false;
    if(mysql_errno(g_SQL) != 0 || cache_num_rows() != 1)
    {
        print("[ITEM STORAGE] COMMIT reconciliation query failed; transaction remains quarantined.");
        return 1;
    }

    new storageQuantity, inventoryQuantity;
    cache_get_value_name_int(0, "storage_quantity", storageQuantity);
    cache_get_value_name_int(0, "inventory_quantity", inventoryQuantity);

    new expectedStorage = ItemStorageTxnStorageQuantity;
    new expectedInventory = ItemStorageTxnInventoryQuantity;
    if(ItemStorageTxnDirection == ITEM_STORAGE_DEPOSIT)
    {
        expectedStorage += ItemStorageTxnQuantity;
        expectedInventory -= ItemStorageTxnQuantity;
    }
    else
    {
        expectedStorage -= ItemStorageTxnQuantity;
        expectedInventory += ItemStorageTxnQuantity;
    }

    if(storageQuantity == expectedStorage && inventoryQuantity == expectedInventory)
    {
        print("[ITEM STORAGE] COMMIT verified from primary database state.");
        return ItemStorage_FinalizeCommitted(playerid);
    }

    if(storageQuantity == ItemStorageTxnStorageQuantity &&
        inventoryQuantity == ItemStorageTxnInventoryQuantity)
    {
        print("[ITEM STORAGE] COMMIT not applied; issuing rollback and releasing after confirmation.");
        return ItemStorage_AbortTransaction(playerid,
            "Transaksi storage tidak tersimpan. Tidak ada item yang dipindahkan.");
    }

    printf("[ITEM STORAGE] COMMIT state is mixed (storage=%d inventory=%d); lock retained for manual reconciliation.",
        storageQuantity, inventoryQuantity);
    return 1;
}

forward ItemStorage_OnCommitted(playerid);
public ItemStorage_OnCommitted(playerid)
{
    if(!ItemStorage_TransactionIsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0)
    {
        print("[ITEM STORAGE] COMMIT status uncertain; verifying persisted quantities.");
        return ItemStorage_VerifyCommit(playerid);
    }
    return ItemStorage_FinalizeCommitted(playerid);
}

forward ItemStorage_OnRollback(playerid);
public ItemStorage_OnRollback(playerid)
{
    if(!ItemStorage_TransactionIsCurrent(playerid)) return 1;
    new message[128];
    format(message, sizeof(message), "%s", ItemStorageTxnError[playerid]);
    ItemStorage_ReleaseTransaction(playerid);
    if(IsPlayerConnected(playerid))
        Error(playerid, "%s", message);
    return 1;
}


stock ItemStorage_HandleDialog(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == DIALOG_STORAGE_SLOTS)
    {
        if(!response) return 1;
        if(!ItemStorage_IsAuthorized(playerid, ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]))
            return Error(playerid, "Kamu tidak lagi memiliki akses ke storage ini.");
        new slots = ItemStorage_GetSlotCount(ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]);
        if(listitem < 0 || listitem >= slots) return 1;
        ItemStorageSelectedSlot[playerid] = listitem;
        if(ItemStorageSlotQuantity[playerid][listitem] > 0)
        {
            new title[96], body[96];
            format(title, sizeof(title), "%s", ItemStorageSlotItem[playerid][listitem]);
            if(ItemStorageContextReadOnly[playerid])
                format(body, sizeof(body), "Ambil Item");
            else
                format(body, sizeof(body), "Ambil Item\nTambah Item");
            ShowPlayerDialog(playerid, DIALOG_STORAGE_ACTION, DIALOG_STYLE_LIST,
                title, body, "Pilih", "Kembali");
        }
        else
        {
            if(ItemStorageContextReadOnly[playerid])
                return Error(playerid, "Backpack tersebut kosong pada slot ini.");
            ItemStorage_ShowInventoryItems(playerid);
        }
        return 1;
    }
    if(dialogid == DIALOG_STORAGE_ACTION)
    {
        if(!response) return ItemStorage_Open(playerid, ItemStorageContextType[playerid], ItemStorageContextOwner[playerid], ItemStorageContextReadOnly[playerid]);
        if(!ItemStorage_IsAuthorized(playerid, ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]))
            return Error(playerid, "Kamu tidak lagi memiliki akses ke storage ini.");
        if(listitem < 0 || listitem > (ItemStorageContextReadOnly[playerid] ? 0 : 1)) return 1;
        new slot = ItemStorageSelectedSlot[playerid];
        if(slot < 0 || slot >= ItemStorage_GetSlotCount(ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]))
            return Error(playerid, "Slot storage tidak valid.");
        format(ItemStoragePendingItem[playerid], 32, "%s", ItemStorageSlotItem[playerid][slot]);
        ItemStoragePendingModel[playerid] = ItemStorageSlotModel[playerid][slot];
        if(listitem == 0)
            ItemStorageDirection[playerid] = ITEM_STORAGE_WITHDRAW;
        else
            ItemStorageDirection[playerid] = ITEM_STORAGE_DEPOSIT;
        if(ItemStorageContextReadOnly[playerid] && ItemStorageDirection[playerid] != ITEM_STORAGE_WITHDRAW)
            return Error(playerid, "Pemain lain hanya dapat mengambil isi Backpack.");
        ItemStorage_ShowAmount(playerid);
        return 1;
    }
    if(dialogid == DIALOG_STORAGE_INVENTORY)
    {
        if(!response) return ItemStorage_Open(playerid, ItemStorageContextType[playerid], ItemStorageContextOwner[playerid], ItemStorageContextReadOnly[playerid]);
        if(!ItemStorage_IsAuthorized(playerid, ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]))
            return Error(playerid, "Kamu tidak lagi memiliki akses ke storage ini.");
        if(listitem < 0 || listitem >= MAX_INVENTORY) return 1;
        new invslot = ItemStorageInventorySelection[playerid][listitem];
        if(invslot < 0 || invslot >= MAX_INVENTORY || !InventoryData[playerid][invslot][invExists])
            return Error(playerid, "Item inventory sudah berubah. Buka kembali storage.");
        strunpack(ItemStoragePendingItem[playerid], InventoryData[playerid][invslot][invItem]);
        ItemStoragePendingModel[playerid] = InventoryData[playerid][invslot][invModel];
        ItemStorageDirection[playerid] = ITEM_STORAGE_DEPOSIT;
        ItemStorage_ShowAmount(playerid);
        return 1;
    }
    if(dialogid == DIALOG_STORAGE_AMOUNT)
    {
        if(!response) return ItemStorage_Open(playerid, ItemStorageContextType[playerid], ItemStorageContextOwner[playerid], ItemStorageContextReadOnly[playerid]);
        if(!ItemStorage_IsAuthorized(playerid, ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]))
            return Error(playerid, "Kamu tidak lagi memiliki akses ke storage ini.");
        new quantity;
        if(sscanf(inputtext, "d", quantity) || quantity < 1)
            return Error(playerid, "Masukkan jumlah berupa angka lebih dari 0.");
        if(ItemStorageContextReadOnly[playerid] && ItemStorageDirection[playerid] == ITEM_STORAGE_DEPOSIT)
            return Error(playerid, "Pemain lain hanya dapat mengambil isi Backpack.");
        if(ItemStorageDirection[playerid] == ITEM_STORAGE_DEPOSIT)
        {
            new invslot = Inventory_GetItemID(playerid, ItemStoragePendingItem[playerid]);
            if(invslot == -1 || InventoryData[playerid][invslot][invQuantity] < quantity)
                return Error(playerid, "Jumlah item di inventory tidak mencukupi.");
        }
        else if(ItemStorageSlotQuantity[playerid][ItemStorageSelectedSlot[playerid]] < quantity)
            return Error(playerid, "Jumlah item di storage tidak mencukupi.");
        return ItemStorage_StartTransaction(playerid, quantity);
    }
    return 0;
}
