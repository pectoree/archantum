// General Add Item storage for Family, House, and Private Farm.
// All item transfers are executed on the dedicated MySQL connection inside a
// transaction. Runtime inventory memory is changed only after COMMIT succeeds.

#define ITEM_STORAGE_FAMILY (1)
#define ITEM_STORAGE_HOUSE (2)
#define ITEM_STORAGE_FARM (3)
#define ITEM_STORAGE_BACKPACK (4)
#define ITEM_STORAGE_FACTION (5)
#define ITEM_STORAGE_DEPOSIT (1)
#define ITEM_STORAGE_WITHDRAW (2)
#define ITEM_STORAGE_MAX_SLOTS (30)
#define ITEM_STORAGE_BACKPACK_SLOTS (5)
#define ITEM_STORAGE_FARM_SLOTS (4)
#define ITEM_STORAGE_FARM_CAPACITY (60000)

new ItemStorageContextType[MAX_PLAYERS];
new ItemStorageContextOwner[MAX_PLAYERS];
new bool:ItemStorageContextReadOnly[MAX_PLAYERS];
new ItemStorageSelectedSlot[MAX_PLAYERS];
new ItemStorageDisplaySlotCount[MAX_PLAYERS];
new ItemStorageDirection[MAX_PLAYERS];
new ItemStoragePendingItem[MAX_PLAYERS][32];
new ItemStoragePendingModel[MAX_PLAYERS];
new ItemStorageInventorySelection[MAX_PLAYERS][MAX_INVENTORY];
new ItemStorageSlotItem[MAX_PLAYERS][ITEM_STORAGE_MAX_SLOTS][32];
new ItemStorageSlotModel[MAX_PLAYERS][ITEM_STORAGE_MAX_SLOTS];
new ItemStorageSlotQuantity[MAX_PLAYERS][ITEM_STORAGE_MAX_SLOTS];
new ItemStorageFactionOwner[MAX_PLAYERS], ItemStorageFactionSlots[MAX_PLAYERS];
new ItemStorageFactionCapacity[MAX_PLAYERS];
new Float:ItemStorageFactionX[MAX_PLAYERS], Float:ItemStorageFactionY[MAX_PLAYERS], Float:ItemStorageFactionZ[MAX_PLAYERS];
new ItemStorageFactionWorld[MAX_PLAYERS], ItemStorageFactionInterior[MAX_PLAYERS];
new bool:ItemStorageFactionPointValid[MAX_PLAYERS];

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

stock ItemStorage_ClearFactionPoint(playerid)
{
    if(playerid<0||playerid>=MAX_PLAYERS) return 0;
    ItemStorageFactionPointValid[playerid]=false;
    ItemStorageFactionOwner[playerid]=0;
    ItemStorageFactionSlots[playerid]=0;
    ItemStorageFactionCapacity[playerid]=0;
    return 1;
}

stock ItemStorage_SetFactionPoint(playerid,factionid,Float:x,Float:y,Float:z,world,interior,slots,capacity)
{
    if(playerid<0||playerid>=MAX_PLAYERS||factionid<1||slots<1||capacity<1) return 0;
    ItemStorageFactionOwner[playerid]=factionid;
    ItemStorageFactionX[playerid]=x;
    ItemStorageFactionY[playerid]=y;
    ItemStorageFactionZ[playerid]=z;
    ItemStorageFactionWorld[playerid]=world;
    ItemStorageFactionInterior[playerid]=interior;
    ItemStorageFactionSlots[playerid]=slots>ITEM_STORAGE_MAX_SLOTS?ITEM_STORAGE_MAX_SLOTS:slots;
    ItemStorageFactionCapacity[playerid]=capacity;
    ItemStorageFactionPointValid[playerid]=true;
    return 1;
}

stock bool:ItemStorage_IsFarmAllowedItem(const itemName[])
{
    return !strcmp(itemName, "Seed", true) ||
        !strcmp(itemName, "Potato", true) ||
        !strcmp(itemName, "Orange", true) ||
        !strcmp(itemName, "Wheat", true);
}

stock ItemStorage_GetSlotCount(playerid, type, ownerid)
{
    if(type == ITEM_STORAGE_FAMILY)
    {
        if(ownerid < 0 || ownerid >= MAX_FAMILY) return 0;
        if(fData[ownerid][fStorageSlots] < 1) return 10;
        if(fData[ownerid][fStorageSlots] > ITEM_STORAGE_MAX_SLOTS) return ITEM_STORAGE_MAX_SLOTS;
        return fData[ownerid][fStorageSlots];
    }
    if(type == ITEM_STORAGE_HOUSE)
        return House_GetItemSlotCount(ownerid);
    if(type == ITEM_STORAGE_FARM)
        return ITEM_STORAGE_FARM_SLOTS;
    if(type == ITEM_STORAGE_BACKPACK)
        return ITEM_STORAGE_BACKPACK_SLOTS;
    if(type == ITEM_STORAGE_FACTION)
    {
        if(playerid<0||playerid>=MAX_PLAYERS||ItemStorageFactionOwner[playerid]!=ownerid) return 0;
        return ItemStorageFactionSlots[playerid];
    }
    return 0;
}

stock ItemStorage_GetCapacity(playerid, type, ownerid)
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
    if(type == ITEM_STORAGE_FACTION)
    {
        if(playerid<0||playerid>=MAX_PLAYERS||ItemStorageFactionOwner[playerid]!=ownerid) return 0;
        return ItemStorageFactionCapacity[playerid];
    }
    return 0;
}

stock ItemStorage_GetOwnerColumn(type, column[], size)
{
    if(type == ITEM_STORAGE_FAMILY) format(column, size, "family_id");
    else if(type == ITEM_STORAGE_HOUSE) format(column, size, "house_id");
    else if(type == ITEM_STORAGE_FARM) format(column, size, "farm_id");
    else if(type == ITEM_STORAGE_BACKPACK) format(column, size, "backpack_id");
    else if(type == ITEM_STORAGE_FACTION) format(column, size, "faction_id");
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
    else if(type == ITEM_STORAGE_FACTION)
        format(table, size, "faction_storage_items");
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
        if(ownerid < 0 || ownerid >= MAX_HOUSES || !Iter_Contains(Houses, ownerid)) return 0;
        if(!Player_OwnsHouse2(playerid, ownerid)) return 0;
        if(pData[playerid][pInHouse] == ownerid) return 1;
        if(hData[ownerid][hStorageX] == 0.0 && hData[ownerid][hStorageY] == 0.0 &&
            hData[ownerid][hStorageZ] == 0.0) return 0;
        if(GetPlayerVirtualWorld(playerid) != hData[ownerid][hStorageVW] ||
            GetPlayerInterior(playerid) != hData[ownerid][hStorageInt]) return 0;
        return IsPlayerInRangeOfPoint(playerid, 4.0,
            hData[ownerid][hStorageX], hData[ownerid][hStorageY], hData[ownerid][hStorageZ]);
    }
    if(type == ITEM_STORAGE_FARM)
        return Pfarm_IsStorageAuthorized(playerid, ownerid);
    if(type == ITEM_STORAGE_BACKPACK)
        return Backpack_IsStorageAuthorized(playerid, ownerid);
    if(type == ITEM_STORAGE_FACTION)
    {
        if(ownerid<1||pData[playerid][pFaction]!=ownerid||
           !ItemStorageFactionPointValid[playerid]||ItemStorageFactionOwner[playerid]!=ownerid)
            return 0;
        if(GetPlayerVirtualWorld(playerid)!=ItemStorageFactionWorld[playerid]||
           GetPlayerInterior(playerid)!=ItemStorageFactionInterior[playerid]) return 0;
        return IsPlayerInRangeOfPoint(playerid,4.0,
            ItemStorageFactionX[playerid],ItemStorageFactionY[playerid],ItemStorageFactionZ[playerid]);
    }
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

    new totalWeight, unitWeight, itemTotalWeight, rows = cache_num_rows();
    for(new row = 0; row < rows; row++)
    {
        new slot, name[32], model, quantity;
        cache_get_value_name_int(row, "slot_id", slot);
        cache_get_value_name(row, "item_name", name);
        cache_get_value_name_int(row, "item_model", model);
        cache_get_value_name_int(row, "quantity", quantity);
        if(slot < 0 || slot >= ITEM_STORAGE_MAX_SLOTS) continue;
        if(!Inventory_IsKnownItem(name))
            return Error(playerid, "Storage berisi item yang belum terdaftar. Hubungi administrator.");
        format(ItemStorageSlotItem[playerid][slot], 32, "%s", name);
        ItemStorageSlotModel[playerid][slot] = model;
        ItemStorageSlotQuantity[playerid][slot] = quantity;
        unitWeight = Inventory_GetItemWeight(name);
        itemTotalWeight = unitWeight * quantity;
        totalWeight += itemTotalWeight;
    }

    new slots = ItemStorage_GetSlotCount(playerid, type, ownerid);
    new displaySlots = slots;
    for(new i = slots; i < ITEM_STORAGE_MAX_SLOTS; i++)
        if(ItemStorageSlotQuantity[playerid][i] > 0 && i + 1 > displaySlots)
            displaySlots = i + 1;
    if(type == ITEM_STORAGE_FARM)
        for(new i = 0; i < slots; i++)
            if(ItemStorageSlotQuantity[playerid][i] > 0 &&
                !ItemStorage_IsFarmAllowedItem(ItemStorageSlotItem[playerid][i]) && i + 1 > displaySlots)
                displaySlots = i + 1;
    ItemStorageDisplaySlotCount[playerid] = displaySlots;
    if(type==ITEM_STORAGE_BACKPACK && InventoryUI_OnBackpackLoaded(playerid,ownerid))
        return 1;
    new capacity = ItemStorage_GetCapacity(playerid, type, ownerid);
    new dialog[4096], line[160], title[96];
    if(type == ITEM_STORAGE_FARM)
        format(title, sizeof(title), "Private Farm Storage - %d.%03d / 60.000 kg", totalWeight / 1000, totalWeight % 1000);
    else if(type == ITEM_STORAGE_BACKPACK)
        format(title, sizeof(title), "Backpack - %d.%03d / 50.000 kg%s", totalWeight / 1000, totalWeight % 1000, ItemStorageContextReadOnly[playerid] ? " (Read only)" : "");
    else
        format(title, sizeof(title), "Item Storage - %d.%03d / %d.%03d kg",
            totalWeight / 1000, totalWeight % 1000, capacity / 1000, capacity % 1000);
    format(dialog, sizeof(dialog), "Slot\tItem\tJumlah\tBerat/unit\tTotal gram\n");

    for(new i = 0; i < displaySlots; i++)
    {
        new bool:legacy = (i >= slots);
        if(ItemStorageSlotQuantity[playerid][i] > 0)
        {
            if(type == ITEM_STORAGE_FARM &&
                !ItemStorage_IsFarmAllowedItem(ItemStorageSlotItem[playerid][i]))
                legacy = true;
            unitWeight = Inventory_GetItemWeight(ItemStorageSlotItem[playerid][i]);
            itemTotalWeight = unitWeight * ItemStorageSlotQuantity[playerid][i];
            format(line, sizeof(line), "%d\t%s%s\t%d\t%d g\t%d g\n", i + 1,
                legacy ? "{F0B85A}Legacy (ambil saja): " : "",
                ItemStorageSlotItem[playerid][i], ItemStorageSlotQuantity[playerid][i],
                unitWeight, itemTotalWeight);
        }
        else
            format(line, sizeof(line), "%d\t{AFAFAF}Add Item\t-\t-\t-\n", i + 1);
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
        if(ItemStorageContextType[playerid] == ITEM_STORAGE_FARM &&
            !ItemStorage_IsFarmAllowedItem(name)) continue;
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
    if(ItemStorage_GetSlotCount(playerid, ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]) < 1 ||
        ItemStorage_GetCapacity(playerid, ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]) < 1)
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
        if(ItemStorageSelectedSlot[playerid] < 0 ||
            ItemStorageSelectedSlot[playerid] >= ItemStorage_GetSlotCount(playerid, ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]))
            return Error(playerid, "Slot tambahan item tidak tersedia untuk tipe storage ini.");
        if(ItemStorageContextType[playerid] == ITEM_STORAGE_FARM &&
            !ItemStorage_IsFarmAllowedItem(ItemStorageTxnItem))
            return Error(playerid, "Private Farm hanya menerima Seed, Potato, Orange, dan Wheat.");
        new itemid = Inventory_GetItemID(playerid, ItemStorageTxnItem);
        if(itemid == -1 || InventoryData[playerid][itemid][invQuantity] < quantity)
            return Error(playerid, "Jumlah item di inventory tidak mencukupi.");
        ItemStorageTxnModel = InventoryData[playerid][itemid][invModel];
    }
    else
    {
        if(ItemStorageSelectedSlot[playerid] < 0 ||
            ItemStorageSelectedSlot[playerid] >= ITEM_STORAGE_MAX_SLOTS ||
            ItemStorageSlotQuantity[playerid][ItemStorageSelectedSlot[playerid]] < quantity)
            return Error(playerid, "Slot storage tidak valid atau jumlah tidak mencukupi.");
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
    FishStorageTransactionOwner = FISH_TXN_ITEM;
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
    ItemStorageTxnCapacity = ItemStorage_GetCapacity(playerid, ItemStorageTxnType, ItemStorageTxnOwner);
    ItemStorageTxnNewInventoryId = 0;
    ItemStorageTxnInventoryExists = false;
    ItemStorageTxnError[playerid][0] = EOS;

    if(!mysql_tquery(g_FishSQL, "START TRANSACTION", "ItemStorage_OnStarted", "d", playerid))
    {
        ItemStorageTxnPlayerBusy[playerid] = false;
        InventoryTransferBusy[playerid] = false;
        FishStorageTransaction_End(FISH_TXN_ITEM);
        ItemStorageTxnPlayer = INVALID_PLAYER_ID;
        return Error(playerid, "Transaksi storage tidak dapat dimulai.");
    }
    return 1;
}

stock ItemStorage_TxnCurrent(playerid)
{
    return FishStorageTransaction_IsOwner(FISH_TXN_ITEM) && ItemStorageTxnPlayer == playerid &&
        playerid >= 0 && playerid < MAX_PLAYERS && ItemStorageTxnPlayerBusy[playerid];
}

stock ItemStorage_ReleaseTransaction(playerid)
{
    if(!ItemStorage_TxnCurrent(playerid)) return 0;
    FishStorageTransaction_End(FISH_TXN_ITEM);
    ItemStorageRollbackPending = false;
    ItemStorageCommitVerifyBusy = false;
    ItemStorageTxnPlayer = INVALID_PLAYER_ID;
    ItemStorageTxnPlayerBusy[playerid] = false;
    InventoryTransferBusy[playerid] = false;
    return 1;
}

stock ItemStorage_AbortTransaction(playerid, const message[])
{
    if(!ItemStorage_TxnCurrent(playerid)) return 0;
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

forward ItemStorage_OnStarted(playerid);
public ItemStorage_OnStarted(playerid)
{
    if(!ItemStorage_TxnCurrent(playerid)) return 1;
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
    if(!ItemStorage_TxnCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0)
        return ItemStorage_AbortTransaction(playerid, "Gagal membaca storage. Transaksi dibatalkan.");

    new totalWeight, slots = ItemStorage_GetSlotCount(playerid, ItemStorageTxnType, ItemStorageTxnOwner);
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
        if(slot < 0 || slot >= ITEM_STORAGE_MAX_SLOTS) continue;
        if(!Inventory_IsKnownItem(name))
            return ItemStorage_AbortTransaction(playerid, "Storage berisi item yang tidak terdaftar. Hubungi administrator.");
        format(ItemStorageSlotItem[playerid][slot], 32, "%s", name);
        ItemStorageSlotModel[playerid][slot] = model;
        ItemStorageSlotQuantity[playerid][slot] = quantity;
        totalWeight += Inventory_GetItemWeight(name) * quantity;
    }

    if(ItemStorageTxnSlot < 0 || ItemStorageTxnSlot >= ITEM_STORAGE_MAX_SLOTS)
        return ItemStorage_AbortTransaction(playerid, "Slot storage tidak valid.");
    if(ItemStorageTxnDirection == ITEM_STORAGE_DEPOSIT)
    {
        if(ItemStorageTxnSlot >= slots)
            return ItemStorage_AbortTransaction(playerid, "Slot item sudah melewati batas storage.");
        if(ItemStorageTxnType == ITEM_STORAGE_FARM &&
            !ItemStorage_IsFarmAllowedItem(ItemStorageTxnItem))
            return ItemStorage_AbortTransaction(playerid, "Private Farm hanya menerima Seed dan hasil panen.");
    }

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
    if(!mysql_tquery(g_FishSQL, query, "ItemStorage_OnInventoryLocked", "d", playerid))
        return ItemStorage_AbortTransaction(playerid, "Query penguncian inventory gagal dimulai. Transaksi dibatalkan.");
    return 1;
}

forward ItemStorage_OnInventoryLocked(playerid);
public ItemStorage_OnInventoryLocked(playerid)
{
    if(!ItemStorage_TxnCurrent(playerid)) return 1;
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
    if(!ItemStorage_TxnCurrent(playerid)) return 1;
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
    if(!ItemStorage_TxnCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() < 1)
        return ItemStorage_AbortTransaction(playerid, "Penyimpanan item gagal diperbarui. Transaksi dibatalkan.");
    if(!mysql_tquery(g_FishSQL, "COMMIT", "ItemStorage_OnCommitted", "d", playerid))
        return ItemStorage_AbortTransaction(playerid, "Commit transaksi storage gagal dimulai.");
    return 1;
}

forward ItemStorage_OnStorageDebited(playerid);
public ItemStorage_OnStorageDebited(playerid)
{
    if(!ItemStorage_TxnCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() < 1)
        return ItemStorage_AbortTransaction(playerid, "Pengurangan storage gagal. Transaksi dibatalkan.");
    ItemStorage_CreditInventory(playerid);
    return 1;
}

stock ItemStorage_CreditInventory(playerid)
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
    if(!ItemStorage_TxnCurrent(playerid)) return 1;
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
    if(!ItemStorage_TxnCurrent(playerid)) return 0;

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
    if(!ItemStorage_TxnCurrent(playerid) || ItemStorageCommitVerifyBusy)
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
    if(!ItemStorage_TxnCurrent(playerid)) return 1;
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
    if(!ItemStorage_TxnCurrent(playerid)) return 1;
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
    if(!ItemStorage_TxnCurrent(playerid)) return 1;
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
        new slots = ItemStorage_GetSlotCount(playerid, ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]);
        new displaySlots = ItemStorageDisplaySlotCount[playerid];
        if(listitem < 0 || listitem >= displaySlots) return 1;
        ItemStorageSelectedSlot[playerid] = listitem;
        if(ItemStorageSlotQuantity[playerid][listitem] > 0)
        {
            new title[96], body[96];
            new bool:legacy = (listitem >= slots);
            if(ItemStorageContextType[playerid] == ITEM_STORAGE_FARM &&
                !ItemStorage_IsFarmAllowedItem(ItemStorageSlotItem[playerid][listitem]))
                legacy = true;
            format(title, sizeof(title), "%s", ItemStorageSlotItem[playerid][listitem]);
            if(ItemStorageContextReadOnly[playerid] || legacy)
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
        if(slot < 0 || slot >= ITEM_STORAGE_MAX_SLOTS ||
            ItemStorageSlotQuantity[playerid][slot] < 1)
            return Error(playerid, "Slot storage tidak valid.");
        if(listitem == 1 && (slot >= ItemStorage_GetSlotCount(playerid, ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]) ||
            (ItemStorageContextType[playerid] == ITEM_STORAGE_FARM &&
                !ItemStorage_IsFarmAllowedItem(ItemStorageSlotItem[playerid][slot]))))
            return Error(playerid, "Slot legacy hanya dapat dikosongkan dengan mengambil item.");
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
            if(ItemStorageSelectedSlot[playerid] < 0 ||
                ItemStorageSelectedSlot[playerid] >= ItemStorage_GetSlotCount(playerid, ItemStorageContextType[playerid], ItemStorageContextOwner[playerid]))
                return Error(playerid, "Slot item tidak tersedia untuk penyimpanan baru.");
            if(ItemStorageContextType[playerid] == ITEM_STORAGE_FARM &&
                !ItemStorage_IsFarmAllowedItem(ItemStoragePendingItem[playerid]))
                return Error(playerid, "Private Farm hanya menerima Seed, Potato, Orange, dan Wheat.");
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


// -----------------------------------------------------------------------------
// Vehicle trunk item transactions.
// Uses the same serialized transaction connection as Family, House, Farm and
// Backpack. Runtime state is changed only after the database COMMIT is known.
// -----------------------------------------------------------------------------

new VehicleStorageTxnPlayer = INVALID_PLAYER_ID;
new VehicleStorageTxnPlayerDbId;
new VehicleStorageTxnVehicleIndex = -1;
new VehicleStorageTxnVehicleDbId;
new VehicleStorageTxnSlot = -1;
new VehicleStorageTxnDirection;
new VehicleStorageTxnInventorySlot = -1;
new VehicleStorageTxnInventoryId;
new VehTxnInvQty;
new VehicleStorageTxnStorageId;
new VehTxnTrunkQty;
new VehicleStorageTxnQuantity;
new VehicleStorageTxnModel;
new VehicleStorageTxnNewInventoryId;
new VehicleStorageTxnNewStorageId;
new VehicleStorageTxnItem[32];
new bool:VehTxnHasInv;
new bool:VehicleStorageTxnVerifyBusy;
new bool:VehTxnRollbackPending;
new VehicleStorageTxnError[128];

stock VehTxn_IsCurrent(playerid)
{
    return FishStorageTransaction_IsOwner(FISH_TXN_TRUNK) &&
        VehicleStorageTxnPlayer == playerid &&
        playerid >= 0 && playerid < MAX_PLAYERS;
}

stock VehicleStorage_Release(playerid)
{
    if(VehicleStorageTxnPlayer != playerid) return 0;
    FishStorageTransaction_End(FISH_TXN_TRUNK);
    VehicleStorageTxnVerifyBusy = false;
    VehTxnRollbackPending = false;
    if(playerid >= 0 && playerid < MAX_PLAYERS)
        InventoryTransferBusy[playerid] = false;

    VehicleStorageTxnPlayer = INVALID_PLAYER_ID;
    VehicleStorageTxnPlayerDbId = 0;
    VehicleStorageTxnVehicleIndex = -1;
    VehicleStorageTxnVehicleDbId = 0;
    VehicleStorageTxnSlot = -1;
    VehicleStorageTxnDirection = 0;
    VehicleStorageTxnInventorySlot = -1;
    VehicleStorageTxnInventoryId = 0;
    VehTxnInvQty = 0;
    VehicleStorageTxnStorageId = 0;
    VehTxnTrunkQty = 0;
    VehicleStorageTxnQuantity = 0;
    VehicleStorageTxnModel = 0;
    VehicleStorageTxnNewInventoryId = 0;
    VehicleStorageTxnNewStorageId = 0;
    VehicleStorageTxnItem[0] = EOS;
    VehTxnHasInv = false;
    return 1;
}

stock VehicleStorage_Abort(playerid, const message[])
{
    if(!VehTxn_IsCurrent(playerid)) return 0;
    if(VehTxnRollbackPending) return 1;

    format(VehicleStorageTxnError, sizeof(VehicleStorageTxnError), "%s", message);
    VehTxnRollbackPending = true;
    if(!mysql_tquery(g_FishSQL, "ROLLBACK", "VehicleStorage_OnRollback", "d", playerid))
    {
        print("[TRUNK] ROLLBACK could not be queued; transaction lock retained.");
        return 0;
    }
    return 1;
}

stock VehicleStorage_IsValidContext(playerid, index, slot)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] < 1 ||
        index < 0 || index >= MAX_PRIVATE_VEHICLE ||
        !Iter_Contains(PVehicles, index) ||
        slot < 0 || slot >= MAX_VEHICLE_STORAGE)
        return 0;

    if(!Vehicle_IsOwner(playerid, index) ||
        pvData[index][cID] < 1 ||
        pvData[index][cVeh] == INVALID_VEHICLE_ID ||
        Vehicle_Nearest(playerid) != index)
        return 0;
    return 1;
}

stock VehicleStorage_Begin(playerid, index, slot, direction)
{
    if(FishStorageTransactionBusy || FishCargoTransactionBusy ||
        FishCenterTransactionBusy || FishSellTransactionBusy ||
        InventoryTransferBusy[playerid])
    {
        Error(playerid, "Transaksi storage lain sedang diproses.");
        return 0;
    }

    if(g_FishSQL == MYSQL_INVALID_HANDLE)
    {
        Error(playerid, "Koneksi database bagasi belum tersedia.");
        return 0;
    }

    if(!VehicleStorage_IsValidContext(playerid, index, slot))
    {
        Error(playerid, "Akses bagasi tidak valid. Dekati kembali kendaraan milikmu.");
        return 0;
    }

    if(direction != VEHICLE_STORAGE_WITHDRAW && slot >= 5)
    {
        Error(playerid, "Bagasi baru hanya menyediakan 5 slot item. Slot lama hanya untuk pengambilan.");
        return 0;
    }

    if(direction == VEHICLE_STORAGE_DEPOSIT &&
        pvData[index][vehTrunkType][slot] != e_TRUNK_NOTHING)
    {
        Error(playerid, "Slot bagasi sudah terisi.");
        return 0;
    }

    if(direction == VEHICLE_STORAGE_MERGE &&
        pvData[index][vehTrunkType][slot] != e_TRUNK_INVENTORY)
    {
        Error(playerid, "Slot item untuk penggabungan tidak valid.");
        return 0;
    }

    if(direction == VEHICLE_STORAGE_WITHDRAW &&
        (pvData[index][vehTrunkType][slot] != e_TRUNK_INVENTORY ||
        VehicleStorageData[index][slot][vehInvIndex] < 1 ||
        VehicleStorageData[index][slot][vehInvQuantity] < 1))
    {
        Error(playerid, "Item bagasi sudah berubah. Buka kembali bagasi.");
        return 0;
    }

    VehicleStorageTxnPlayer = playerid;
    VehicleStorageTxnPlayerDbId = pData[playerid][pID];
    VehicleStorageTxnVehicleIndex = index;
    VehicleStorageTxnVehicleDbId = pvData[index][cID];
    VehicleStorageTxnSlot = slot;
    VehicleStorageTxnDirection = direction;
    VehicleStorageTxnInventorySlot = -1;
    VehicleStorageTxnInventoryId = 0;
    VehTxnInvQty = 0;
    VehicleStorageTxnStorageId = 0;
    VehTxnTrunkQty = 0;
    VehicleStorageTxnQuantity = 0;
    VehicleStorageTxnModel = 0;
    VehicleStorageTxnNewInventoryId = 0;
    VehicleStorageTxnNewStorageId = 0;
    VehicleStorageTxnItem[0] = EOS;
    VehTxnHasInv = false;
    VehicleStorageTxnError[0] = EOS;
    VehicleStorageTxnVerifyBusy = false;
    VehTxnRollbackPending = false;

    InventoryTransferBusy[playerid] = true;
    FishStorageTransactionOwner = FISH_TXN_TRUNK;
    FishStorageTransactionBusy = true;

    if(!mysql_tquery(g_FishSQL, "START TRANSACTION", "VehicleStorage_OnStarted", "d", playerid))
    {
        VehicleStorage_Release(playerid);
        return Error(playerid, "Transaksi bagasi tidak dapat dimulai.");
    }
    return 1;
}

public ItemStorage_VehDeposit(playerid, index, slot, itemName[], model, quantity)
{
    if(quantity < 1 || isnull(itemName) ||
        !Inventory_IsKnownItem(itemName) ||
        !strcmp(itemName, "Backpack", true) ||
        !strcmp(itemName, "Tas", true))
        return Error(playerid, "Item atau jumlah untuk bagasi tidak valid.");

    new inventorySlot = Inventory_GetItemID(playerid, itemName);
    if(inventorySlot < 0 || inventorySlot >= MAX_INVENTORY ||
        !InventoryData[playerid][inventorySlot][invExists] ||
        InventoryData[playerid][inventorySlot][invQuantity] < quantity)
        return Error(playerid, "Jumlah item di inventory tidak mencukupi.");

    new direction = VEHICLE_STORAGE_DEPOSIT;
    if(pvData[index][vehTrunkType][slot] == e_TRUNK_INVENTORY)
    {
        new existingName[32];
        strunpack(existingName, VehicleStorageData[index][slot][vehInvName]);
        if(strcmp(existingName, itemName, true))
            return Error(playerid, "Satu slot hanya boleh menyimpan satu jenis item.");
        if(slot >= 5)
            return Error(playerid, "Item lama harus diambil dulu sebelum disimpan ulang.");
        direction = VEHICLE_STORAGE_MERGE;
    }
    else if(pvData[index][vehTrunkType][slot] != e_TRUNK_NOTHING)
        return Error(playerid, "Slot bagasi tidak valid.");

    if(Vehicle_GetStoredItemWeight(index) +
        Inventory_GetItemWeight(itemName) * quantity > Vehicle_GetStorageCapacity(index))
        return Error(playerid, "Kapasitas bagasi tidak mencukupi.");

    if(VehicleStorage_Begin(playerid, index, slot, direction))
    {
        VehicleStorageTxnInventorySlot = inventorySlot;
        VehicleStorageTxnInventoryId = InventoryData[playerid][inventorySlot][invID];
        VehTxnInvQty = InventoryData[playerid][inventorySlot][invQuantity];
        VehicleStorageTxnQuantity = quantity;
        VehicleStorageTxnModel = model;
        format(VehicleStorageTxnItem, sizeof(VehicleStorageTxnItem), "%s", itemName);
        if(direction == VEHICLE_STORAGE_MERGE)
        {
            VehicleStorageTxnStorageId = VehicleStorageData[index][slot][vehInvIndex];
            VehTxnTrunkQty = VehicleStorageData[index][slot][vehInvQuantity];
        }
        VehTxnHasInv = true;
        return 1;
    }
    return 0;
}

public ItemStorage_VehWithdraw(playerid, index, slot)
{
    if(!VehicleStorage_IsValidContext(playerid, index, slot))
        return Error(playerid, "Akses bagasi tidak valid.");

    new itemName[32];
    format(itemName, sizeof(itemName), "%s", VehicleStorageData[index][slot][vehInvName]);
    new quantity = VehicleStorageData[index][slot][vehInvQuantity];
    new model = VehicleStorageData[index][slot][vehInvModel];
    if(quantity < 1 || !Inventory_IsKnownItem(itemName))
        return Error(playerid, "Data item bagasi tidak valid.");

    if(Inventory_GetWeight(playerid) +
        Inventory_GetItemWeight(itemName) * quantity > 50000)
        return Error(playerid, "Inventory akan melebihi kapasitas 50 kg.");

    new inventorySlot = Inventory_GetItemID(playerid, itemName);
    if(inventorySlot == -1 && Inventory_GetFreeID(playerid) == -1)
        return Error(playerid, "Slot inventory penuh.");

    if(VehicleStorage_Begin(playerid, index, slot, VEHICLE_STORAGE_WITHDRAW))
    {
        VehicleStorageTxnStorageId = VehicleStorageData[index][slot][vehInvIndex];
        VehTxnTrunkQty = quantity;
        VehicleStorageTxnQuantity = quantity;
        VehicleStorageTxnModel = model;
        VehicleStorageTxnInventorySlot = inventorySlot;
        format(VehicleStorageTxnItem, sizeof(VehicleStorageTxnItem), "%s", itemName);
        if(inventorySlot != -1)
        {
            VehTxnHasInv = true;
            VehicleStorageTxnInventoryId = InventoryData[playerid][inventorySlot][invID];
            VehTxnInvQty = InventoryData[playerid][inventorySlot][invQuantity];
            if(InventoryData[playerid][inventorySlot][invModel] != model)
                return VehicleStorage_Abort(playerid, "Model item inventory tidak cocok dengan data bagasi.");
        }
        return 1;
    }
    return 0;
}

forward VehicleStorage_OnStarted(playerid);
public VehicleStorage_OnStarted(playerid)
{
    if(!VehTxn_IsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0 || !IsPlayerConnected(playerid) ||
        pData[playerid][pID] != VehicleStorageTxnPlayerDbId ||
        !VehicleStorage_IsValidContext(playerid,
            VehicleStorageTxnVehicleIndex, VehicleStorageTxnSlot) ||
        pvData[VehicleStorageTxnVehicleIndex][cID] != VehicleStorageTxnVehicleDbId)
        return VehicleStorage_Abort(playerid, "Sesi, kendaraan, atau akses bagasi berubah.");

    new query[512];
    if(VehicleStorageTxnDirection == VEHICLE_STORAGE_DEPOSIT)
    {
        mysql_format(g_FishSQL, query, sizeof(query),
            "SELECT itemID FROM carstorage WHERE itemVehicle=%d FOR UPDATE",
            VehicleStorageTxnVehicleDbId);
        if(!mysql_tquery(g_FishSQL, query, "VehTxn_OnTrunkRows", "d", playerid))
            return VehicleStorage_Abort(playerid, "Gagal mengunci data bagasi kendaraan.");
    }
    else
    {
        mysql_format(g_FishSQL, query, sizeof(query),
            "SELECT itemID, itemName, itemModel, itemQuantity FROM carstorage WHERE itemVehicle=%d AND itemID=%d FOR UPDATE",
            VehicleStorageTxnVehicleDbId, VehicleStorageTxnStorageId);
        if(!mysql_tquery(g_FishSQL, query, "VehicleStorage_OnTrunkRowLocked", "d", playerid))
            return VehicleStorage_Abort(playerid, "Gagal membaca item dari bagasi.");
    }
    return 1;
}

forward VehTxn_OnTrunkRows(playerid);
public VehTxn_OnTrunkRows(playerid)
{
    if(!VehTxn_IsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0)
        return VehicleStorage_Abort(playerid, "Gagal membaca kapasitas bagasi dari database.");
    if(cache_num_rows() >= MAX_VEHICLE_STORAGE)
        return VehicleStorage_Abort(playerid, "Bagasi kendaraan sudah penuh.");

    new query[384];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT invID, invQuantity, invModel FROM inventory WHERE ID=%d AND invID=%d AND invItem='%e' FOR UPDATE",
        VehicleStorageTxnPlayerDbId, VehicleStorageTxnInventoryId, VehicleStorageTxnItem);
    if(!mysql_tquery(g_FishSQL, query, "VehTxn_OnInvLocked", "d", playerid))
        return VehicleStorage_Abort(playerid, "Gagal mengunci item inventory.");
    return 1;
}

forward VehicleStorage_OnTrunkRowLocked(playerid);
public VehicleStorage_OnTrunkRowLocked(playerid)
{
    if(!VehTxn_IsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_num_rows() != 1)
        return VehicleStorage_Abort(playerid, "Item bagasi tidak ditemukan di database.");

    new storedName[32], storedModel, storedQuantity, storedId;
    cache_get_value_name_int(0, "itemID", storedId);
    cache_get_value_name(0, "itemName", storedName);
    cache_get_value_name_int(0, "itemModel", storedModel);
    cache_get_value_name_int(0, "itemQuantity", storedQuantity);
    if(storedId != VehicleStorageTxnStorageId ||
        strcmp(storedName, VehicleStorageTxnItem, true) ||
        storedModel != VehicleStorageTxnModel ||
        storedQuantity != VehTxnTrunkQty)
        return VehicleStorage_Abort(playerid, "Isi bagasi berubah. Tutup dan buka kembali bagasi.");

    new query[384];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT invID, invQuantity, invModel FROM inventory WHERE ID=%d AND invItem='%e' ORDER BY invID ASC LIMIT 1 FOR UPDATE",
        VehicleStorageTxnPlayerDbId, VehicleStorageTxnItem);
    if(!mysql_tquery(g_FishSQL, query, "VehTxn_OnInvLocked", "d", playerid))
        return VehicleStorage_Abort(playerid, "Gagal mengunci slot inventory untuk pengambilan.");
    return 1;
}


forward VehTxn_OnInvLocked(playerid);
public VehTxn_OnInvLocked(playerid)
{
    if(!VehTxn_IsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0)
        return VehicleStorage_Abort(playerid, "Gagal mengunci data inventory.");

    if(VehicleStorageTxnDirection == VEHICLE_STORAGE_DEPOSIT ||
        VehicleStorageTxnDirection == VEHICLE_STORAGE_MERGE)
    {
        if(cache_num_rows() != 1)
            return VehicleStorage_Abort(playerid, "Item tidak ditemukan di inventory database.");

        new dbId, dbQuantity, dbModel;
        cache_get_value_name_int(0, "invID", dbId);
        cache_get_value_name_int(0, "invQuantity", dbQuantity);
        cache_get_value_name_int(0, "invModel", dbModel);
        if(dbId != VehicleStorageTxnInventoryId ||
            dbQuantity != VehTxnInvQty ||
            dbModel != VehicleStorageTxnModel ||
            dbQuantity < VehicleStorageTxnQuantity)
            return VehicleStorage_Abort(playerid, "Data inventory berubah. Buka kembali inventory.");

        new query[256];
        if(dbQuantity == VehicleStorageTxnQuantity)
            mysql_format(g_FishSQL, query, sizeof(query),
                "DELETE FROM inventory WHERE ID=%d AND invID=%d AND invQuantity>=%d",
                VehicleStorageTxnPlayerDbId, VehicleStorageTxnInventoryId, VehicleStorageTxnQuantity);
        else
            mysql_format(g_FishSQL, query, sizeof(query),
                "UPDATE inventory SET invQuantity=invQuantity-%d WHERE ID=%d AND invID=%d AND invQuantity>=%d",
                VehicleStorageTxnQuantity, VehicleStorageTxnPlayerDbId,
                VehicleStorageTxnInventoryId, VehicleStorageTxnQuantity);

        if(VehicleStorageTxnDirection == VEHICLE_STORAGE_MERGE)
        {
            if(!mysql_tquery(g_FishSQL, query, "VehTxn_OnMergeInvDebited", "d", playerid))
                return VehicleStorage_Abort(playerid, "Gagal mengurangi item untuk penggabungan bagasi.");
        }
        else if(!mysql_tquery(g_FishSQL, query, "VehTxn_OnInvDebited", "d", playerid))
            return VehicleStorage_Abort(playerid, "Gagal mengurangi item dari inventory.");
        return 1;
    }

    if(VehTxnHasInv)
    {
        if(cache_num_rows() != 1)
            return VehicleStorage_Abort(playerid, "Inventory berubah. Buka kembali bagasi.");

        new dbId, dbQuantity, dbModel;
        cache_get_value_name_int(0, "invID", dbId);
        cache_get_value_name_int(0, "invQuantity", dbQuantity);
        cache_get_value_name_int(0, "invModel", dbModel);
        if(VehicleStorageTxnInventorySlot < 0 ||
            VehicleStorageTxnInventorySlot >= MAX_INVENTORY ||
            dbId != VehicleStorageTxnInventoryId ||
            dbQuantity != VehTxnInvQty ||
            dbModel != VehicleStorageTxnModel ||
            !InventoryData[playerid][VehicleStorageTxnInventorySlot][invExists] ||
            InventoryData[playerid][VehicleStorageTxnInventorySlot][invID] != dbId ||
            InventoryData[playerid][VehicleStorageTxnInventorySlot][invQuantity] != dbQuantity)
            return VehicleStorage_Abort(playerid, "Data inventory tidak cocok dengan database.");
    }
    else
    {
        if(cache_num_rows() != 0)
            return VehicleStorage_Abort(playerid, "Inventory berubah. Buka kembali inventory.");
        VehicleStorageTxnInventoryId = 0;
        VehTxnInvQty = 0;
        VehicleStorageTxnInventorySlot = Inventory_GetFreeID(playerid);
        if(VehicleStorageTxnInventorySlot == -1)
            return VehicleStorage_Abort(playerid, "Slot inventory sudah penuh.");
    }

    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "DELETE FROM carstorage WHERE itemVehicle=%d AND itemID=%d AND itemQuantity=%d",
        VehicleStorageTxnVehicleDbId, VehicleStorageTxnStorageId, VehTxnTrunkQty);
    if(!mysql_tquery(g_FishSQL, query, "VehicleStorage_OnTrunkDebited", "d", playerid))
        return VehicleStorage_Abort(playerid, "Gagal mengeluarkan item dari bagasi.");
    return 1;
}

forward VehTxn_OnMergeInvDebited(playerid);
public VehTxn_OnMergeInvDebited(playerid)
{
    if(!VehTxn_IsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() != 1)
        return VehicleStorage_Abort(playerid, "Item inventory gagal dikurangi untuk penggabungan.");

    new query[320];
    mysql_format(g_FishSQL, query, sizeof(query),
        "UPDATE carstorage SET itemQuantity=itemQuantity+%d WHERE itemVehicle=%d AND itemID=%d AND itemQuantity=%d",
        VehicleStorageTxnQuantity, VehicleStorageTxnVehicleDbId,
        VehicleStorageTxnStorageId, VehTxnTrunkQty);
    if(!mysql_tquery(g_FishSQL, query, "VehTxn_OnMergeTrunkCredited", "d", playerid))
        return VehicleStorage_Abort(playerid, "Gagal menambahkan jumlah ke item bagasi.");
    return 1;
}

forward VehTxn_OnMergeTrunkCredited(playerid);
public VehTxn_OnMergeTrunkCredited(playerid)
{
    if(!VehTxn_IsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() != 1)
        return VehicleStorage_Abort(playerid, "Penggabungan jumlah item bagasi gagal.");
    if(!mysql_tquery(g_FishSQL, "COMMIT", "VehicleStorage_OnCommitted", "d", playerid))
        return VehicleStorage_Abort(playerid, "Commit penggabungan item gagal dimulai.");
    return 1;
}

forward VehTxn_OnInvDebited(playerid);
public VehTxn_OnInvDebited(playerid)
{
    if(!VehTxn_IsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() != 1)
        return VehicleStorage_Abort(playerid, "Item gagal dikeluarkan dari inventory. Transaksi dibatalkan.");

    new query[384];
    mysql_format(g_FishSQL, query, sizeof(query),
        "INSERT INTO carstorage (itemVehicle, itemName, itemModel, itemQuantity) VALUES (%d,'%e',%d,%d)",
        VehicleStorageTxnVehicleDbId, VehicleStorageTxnItem,
        VehicleStorageTxnModel, VehicleStorageTxnQuantity);
    if(!mysql_tquery(g_FishSQL, query, "VehicleStorage_OnTrunkCredited", "d", playerid))
        return VehicleStorage_Abort(playerid, "Gagal menyimpan item ke bagasi kendaraan.");
    return 1;
}

forward VehicleStorage_OnTrunkCredited(playerid);
public VehicleStorage_OnTrunkCredited(playerid)
{
    if(!VehTxn_IsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() != 1)
        return VehicleStorage_Abort(playerid, "Penambahan item bagasi gagal. Transaksi dibatalkan.");

    VehicleStorageTxnNewStorageId = cache_insert_id();
    if(VehicleStorageTxnNewStorageId < 1)
        return VehicleStorage_Abort(playerid, "Database tidak mengembalikan ID item bagasi.");
    if(!mysql_tquery(g_FishSQL, "COMMIT", "VehicleStorage_OnCommitted", "d", playerid))
        return VehicleStorage_Abort(playerid, "Commit transaksi bagasi gagal dimulai.");
    return 1;
}

forward VehicleStorage_OnTrunkDebited(playerid);
public VehicleStorage_OnTrunkDebited(playerid)
{
    if(!VehTxn_IsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() != 1)
        return VehicleStorage_Abort(playerid, "Item bagasi gagal dikeluarkan. Transaksi dibatalkan.");

    new query[384];
    if(VehTxnHasInv)
        mysql_format(g_FishSQL, query, sizeof(query),
            "UPDATE inventory SET invQuantity=invQuantity+%d WHERE ID=%d AND invID=%d",
            VehicleStorageTxnQuantity, VehicleStorageTxnPlayerDbId, VehicleStorageTxnInventoryId);
    else
        mysql_format(g_FishSQL, query, sizeof(query),
            "INSERT INTO inventory (ID, invItem, invModel, invQuantity) VALUES (%d,'%e',%d,%d)",
            VehicleStorageTxnPlayerDbId, VehicleStorageTxnItem,
            VehicleStorageTxnModel, VehicleStorageTxnQuantity);

    if(!mysql_tquery(g_FishSQL, query, "VehTxn_OnInvCredited", "d", playerid))
        return VehicleStorage_Abort(playerid, "Gagal menambahkan item ke inventory.");
    return 1;
}

forward VehTxn_OnInvCredited(playerid);
public VehTxn_OnInvCredited(playerid)
{
    if(!VehTxn_IsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0 || cache_affected_rows() < 1)
        return VehicleStorage_Abort(playerid, "Penambahan item ke inventory gagal. Transaksi dibatalkan.");

    if(!VehTxnHasInv)
    {
        VehicleStorageTxnNewInventoryId = cache_insert_id();
        if(VehicleStorageTxnNewInventoryId < 1)
            return VehicleStorage_Abort(playerid, "Database tidak mengembalikan ID inventory baru.");
    }
    if(!mysql_tquery(g_FishSQL, "COMMIT", "VehicleStorage_OnCommitted", "d", playerid))
        return VehicleStorage_Abort(playerid, "Commit transaksi bagasi gagal dimulai.");
    return 1;
}

stock VehicleStorage_Finalize(playerid)
{
    if(!VehTxn_IsCurrent(playerid)) return 0;

    new index = VehicleStorageTxnVehicleIndex;
    new slot = VehicleStorageTxnSlot;
    new bool:isDeposit = (VehicleStorageTxnDirection == VEHICLE_STORAGE_DEPOSIT ||
        VehicleStorageTxnDirection == VEHICLE_STORAGE_MERGE);
    new inventorySlot = VehicleStorageTxnInventorySlot;
    new itemName[32], quantity = VehicleStorageTxnQuantity;
    new model = VehicleStorageTxnModel;
    new vehicleid = (index >= 0 && index < MAX_PRIVATE_VEHICLE) ? pvData[index][cVeh] : INVALID_VEHICLE_ID;
    format(itemName, sizeof(itemName), "%s", VehicleStorageTxnItem);

    if(IsPlayerConnected(playerid) &&
        pData[playerid][pID] == VehicleStorageTxnPlayerDbId &&
        inventorySlot >= 0 && inventorySlot < MAX_INVENTORY)
    {
        if(isDeposit)
        {
            if(InventoryData[playerid][inventorySlot][invExists] &&
                InventoryData[playerid][inventorySlot][invID] == VehicleStorageTxnInventoryId)
            {
                InventoryData[playerid][inventorySlot][invQuantity] -= quantity;
                if(InventoryData[playerid][inventorySlot][invQuantity] < 1)
                {
                    InventoryData[playerid][inventorySlot][invExists] = false;
                    InventoryData[playerid][inventorySlot][invModel] = 0;
                    InventoryData[playerid][inventorySlot][invQuantity] = 0;
                    InventoryData[playerid][inventorySlot][invID] = 0;
                    strpack(InventoryData[playerid][inventorySlot][invItem], "", 32 char);
                }
            }
        }
        else if(VehTxnHasInv)
        {
            if(InventoryData[playerid][inventorySlot][invExists] &&
                InventoryData[playerid][inventorySlot][invID] == VehicleStorageTxnInventoryId)
                InventoryData[playerid][inventorySlot][invQuantity] += quantity;
        }
        else
        {
            InventoryData[playerid][inventorySlot][invExists] = true;
            InventoryData[playerid][inventorySlot][invID] = VehicleStorageTxnNewInventoryId;
            InventoryData[playerid][inventorySlot][invModel] = model;
            InventoryData[playerid][inventorySlot][invQuantity] = quantity;
            strpack(InventoryData[playerid][inventorySlot][invItem], itemName, 32 char);
        }
    }

    if(index >= 0 && index < MAX_PRIVATE_VEHICLE &&
        Iter_Contains(PVehicles, index) && pvData[index][cID] == VehicleStorageTxnVehicleDbId &&
        slot >= 0 && slot < MAX_VEHICLE_STORAGE)
    {
        if(isDeposit)
        {
            if(VehicleStorageTxnDirection == VEHICLE_STORAGE_MERGE)
                VehicleStorageData[index][slot][vehInvQuantity] += quantity;
            else
            {
                pvData[index][vehTrunkType][slot] = e_TRUNK_INVENTORY;
                format(VehicleStorageData[index][slot][vehInvName], 32, "%s", itemName);
                VehicleStorageData[index][slot][vehInvIndex] = VehicleStorageTxnNewStorageId;
                VehicleStorageData[index][slot][vehInvModel] = model;
                VehicleStorageData[index][slot][vehInvQuantity] = quantity;
            }
        }
        else
        {
            pvData[index][vehTrunkType][slot] = e_TRUNK_NOTHING;
            VehicleStorageData[index][slot][vehInvName][0] = EOS;
            VehicleStorageData[index][slot][vehInvIndex] = 0;
            VehicleStorageData[index][slot][vehInvModel] = 0;
            VehicleStorageData[index][slot][vehInvQuantity] = 0;
        }
    }

    VehicleStorage_Release(playerid);
    if(IsPlayerConnected(playerid))
    {
        if(isDeposit)
            Servers(playerid, "Sukses menyimpan %s (%d) ke bagasi.", itemName, quantity);
        else
            Servers(playerid, "Sukses mengambil %s (%d) dari bagasi.", itemName, quantity);
        if(vehicleid != INVALID_VEHICLE_ID)
            SetTrunkStatus(vehicleid, false);
    }
    return 1;
}


stock VehicleStorage_VerifyCommit(playerid)
{
    if(!VehTxn_IsCurrent(playerid) || VehicleStorageTxnVerifyBusy)
        return 0;

    VehicleStorageTxnVerifyBusy = true;
    new query[768], inventoryId;
    if(VehicleStorageTxnDirection == VEHICLE_STORAGE_DEPOSIT ||
        VehicleStorageTxnDirection == VEHICLE_STORAGE_MERGE)
    {
        new trunkId = (VehicleStorageTxnDirection == VEHICLE_STORAGE_MERGE) ?
            VehicleStorageTxnStorageId : VehicleStorageTxnNewStorageId;
        mysql_format(g_SQL, query, sizeof(query),
            "SELECT COALESCE((SELECT invQuantity FROM inventory WHERE ID=%d AND invID=%d LIMIT 1),0) AS inventory_quantity, COALESCE((SELECT itemQuantity FROM carstorage WHERE itemVehicle=%d AND itemID=%d LIMIT 1),0) AS trunk_quantity",
            VehicleStorageTxnPlayerDbId, VehicleStorageTxnInventoryId,
            VehicleStorageTxnVehicleDbId, trunkId);
    }
    else
    {
        inventoryId = VehTxnHasInv ?
            VehicleStorageTxnInventoryId : VehicleStorageTxnNewInventoryId;
        mysql_format(g_SQL, query, sizeof(query),
            "SELECT COALESCE((SELECT invQuantity FROM inventory WHERE ID=%d AND invID=%d LIMIT 1),0) AS inventory_quantity, COALESCE((SELECT itemQuantity FROM carstorage WHERE itemVehicle=%d AND itemID=%d LIMIT 1),0) AS trunk_quantity",
            VehicleStorageTxnPlayerDbId, inventoryId,
            VehicleStorageTxnVehicleDbId, VehicleStorageTxnStorageId);
    }

    if(!mysql_tquery(g_SQL, query, "VehTxn_OnCommitVerified", "d", playerid))
    {
        VehicleStorageTxnVerifyBusy = false;
        print("[TRUNK] COMMIT reconciliation could not be queued; transaction lock retained.");
        return 0;
    }
    return 1;
}

forward VehTxn_OnCommitVerified(playerid);
public VehTxn_OnCommitVerified(playerid)
{
    if(!VehTxn_IsCurrent(playerid)) return 1;
    VehicleStorageTxnVerifyBusy = false;
    if(mysql_errno(g_SQL) != 0 || cache_num_rows() != 1)
    {
        print("[TRUNK] COMMIT reconciliation query failed; transaction quarantined.");
        return 1;
    }

    new inventoryQuantity, trunkQuantity;
    cache_get_value_name_int(0, "inventory_quantity", inventoryQuantity);
    cache_get_value_name_int(0, "trunk_quantity", trunkQuantity);

    if(VehicleStorageTxnDirection == VEHICLE_STORAGE_DEPOSIT ||
        VehicleStorageTxnDirection == VEHICLE_STORAGE_MERGE)
    {
        new expectedInventory = VehTxnInvQty - VehicleStorageTxnQuantity;
        new expectedTrunk = (VehicleStorageTxnDirection == VEHICLE_STORAGE_MERGE) ?
            VehTxnTrunkQty + VehicleStorageTxnQuantity : VehicleStorageTxnQuantity;
        if(inventoryQuantity == expectedInventory && trunkQuantity == expectedTrunk)
        {
            print("[TRUNK] Deposit/Merge COMMIT verified from primary database.");
            return VehicleStorage_Finalize(playerid);
        }
        if(inventoryQuantity == VehTxnInvQty &&
            trunkQuantity == ((VehicleStorageTxnDirection == VEHICLE_STORAGE_MERGE) ? VehTxnTrunkQty : 0))
            return VehicleStorage_Abort(playerid, "Transaksi bagasi tidak tersimpan. Item tetap di inventory.");
    }
    else
    {
        new expectedInventory = VehTxnInvQty + VehicleStorageTxnQuantity;
        if(inventoryQuantity == expectedInventory && trunkQuantity == 0)
        {
            print("[TRUNK] Withdraw COMMIT verified from primary database.");
            return VehicleStorage_Finalize(playerid);
        }
        if(inventoryQuantity == VehTxnInvQty &&
            trunkQuantity == VehTxnTrunkQty)
            return VehicleStorage_Abort(playerid, "Transaksi bagasi tidak tersimpan. Item tetap di bagasi.");
    }

    printf("[TRUNK] COMMIT has mixed persisted state (inventory=%d trunk=%d); owner lock retained.",
        inventoryQuantity, trunkQuantity);
    return 1;
}

forward VehicleStorage_OnCommitted(playerid);
public VehicleStorage_OnCommitted(playerid)
{
    if(!VehTxn_IsCurrent(playerid)) return 1;
    if(mysql_errno(g_FishSQL) != 0)
    {
        print("[TRUNK] COMMIT status uncertain; verifying inventory and trunk rows.");
        return VehicleStorage_VerifyCommit(playerid);
    }
    return VehicleStorage_Finalize(playerid);
}

forward VehicleStorage_OnRollback(playerid);
public VehicleStorage_OnRollback(playerid)
{
    if(VehicleStorageTxnPlayer != playerid) return 1;
    new message[128];
    format(message, sizeof(message), "%s", VehicleStorageTxnError);
    VehicleStorage_Release(playerid);
    if(IsPlayerConnected(playerid))
        Error(playerid, "%s", message);
    return 1;
}
