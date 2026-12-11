//----------[ Faction Management Locker + Bank ]----------
// One Management Locker Point per faction. Item stock is shared by all members.
// Items are free: price is always zero and no faction balance is charged.

#define DIALOG_FM_MAIN             31400
#define DIALOG_FM_ITEMS            31401
#define DIALOG_FM_MANAGE           31402
#define DIALOG_FM_ITEM_ADD         31403
#define DIALOG_FM_ITEM_DETAIL      31404
#define DIALOG_FM_ITEM_EDIT        31405
#define DIALOG_FM_ITEM_TAKE        31406
#define DIALOG_FM_ITEM_DELETE      31407
#define DIALOG_FM_BANK             31408
#define DIALOG_FM_BANK_AMOUNT      31409
#define DIALOG_FM_BANK_HISTORY     31410
#define MAX_FM_ITEMS               100

new gFMPointID[MAX_FACTION_ID + 1];
new Float:gFMPointX[MAX_FACTION_ID + 1], Float:gFMPointY[MAX_FACTION_ID + 1], Float:gFMPointZ[MAX_FACTION_ID + 1];
new gFMPointVW[MAX_FACTION_ID + 1], gFMPointInterior[MAX_FACTION_ID + 1], gFMPointMinRank[MAX_FACTION_ID + 1];
new bool:gFMPointLoaded;
new bool:gFMTakeEnabled[MAX_FACTION_ID + 1];
new bool:gFMTakePending[MAX_PLAYERS];
new gFMItemID[MAX_PLAYERS][MAX_FM_ITEMS], gFMItemModel[MAX_PLAYERS][MAX_FM_ITEMS];
new gFMItemStock[MAX_PLAYERS][MAX_FM_ITEMS], gFMItemMinRank[MAX_PLAYERS][MAX_FM_ITEMS];
new gFMItemEnabled[MAX_PLAYERS][MAX_FM_ITEMS];
new gFMItemName[MAX_PLAYERS][MAX_FM_ITEMS][33];
new gFMItemCount[MAX_PLAYERS];

stock FactionManagement_Init()
{
    gFMPointLoaded = false;
    for (new f = 0; f <= MAX_FACTION_ID; f++)
    {
        gFMPointID[f] = 0;
        gFMTakeEnabled[f] = true;
    }
    mysql_tquery(g_SQL,
        "SELECT p.point_id, p.faction_id, p.pos_x, p.pos_y, p.pos_z, p.virtual_world, p.interior, p.min_rank, COALESCE(s.take_enabled, 1) AS take_enabled FROM faction_points p LEFT JOIN faction_locker_settings s ON s.point_id = p.point_id WHERE p.point_type = 'LOCKER_MANAGEMENT' AND p.enabled = 1 ORDER BY p.point_id ASC",
        "FactionManagement_PointsLoaded");
    return 1;
}

function FactionManagement_PointsLoaded()
{
    for (new row; row < cache_num_rows(); row++)
    {
        new factionid, pointid, world, interior, takeEnabled;
        cache_get_value_name_int(row, "faction_id", factionid);
        cache_get_value_name_int(row, "point_id", pointid);
        cache_get_value_name_int(row, "virtual_world", world);
        cache_get_value_name_int(row, "interior", interior);
        cache_get_value_name_int(row, "take_enabled", takeEnabled);
        if (factionid < 1 || factionid > MAX_FACTION_ID || gFMPointID[factionid] != 0) continue;
        cache_get_value_name_int(row, "min_rank", gFMPointMinRank[factionid]);
        gFMPointID[factionid] = pointid;
        cache_get_value_name_float(row, "pos_x", gFMPointX[factionid]);
        cache_get_value_name_float(row, "pos_y", gFMPointY[factionid]);
        cache_get_value_name_float(row, "pos_z", gFMPointZ[factionid]);
        gFMPointVW[factionid] = world;
        gFMPointInterior[factionid] = interior;
        gFMTakeEnabled[factionid] = (takeEnabled != 0);
    }
    gFMPointLoaded = true;
    printf("[Faction Management] Loaded Management Locker Points.");
    return 1;
}

stock FactionManagement_TryOpen(playerid)
{
    if (!gFMPointLoaded) return 0;
    for (new factionid = 1; factionid <= MAX_FACTION_ID; factionid++)
    {
        if (!gFMPointID[factionid]) continue;
        if (GetPlayerVirtualWorld(playerid) != gFMPointVW[factionid] ||
            GetPlayerInterior(playerid) != gFMPointInterior[factionid] ||
            !IsPlayerInRangeOfPoint(playerid, 2.5, gFMPointX[factionid], gFMPointY[factionid], gFMPointZ[factionid]))
            continue;
        if (pData[playerid][pFaction] != factionid || !FactionCore_IsEnabled(factionid))
            return Error(playerid, "Management Locker ini hanya untuk anggota faction pemilik.");
        if (gFMPointMinRank[factionid] > 0)
        {
            new requiredOrder = FactionRank_GetOrder(factionid, gFMPointMinRank[factionid]);
            new playerOrder = FactionRank_GetOrder(factionid, pData[playerid][pFactionRank]);
            if (requiredOrder < 0 || playerOrder < requiredOrder)
                return Error(playerid, "Rank Anda belum memenuhi minimum rank Management Locker.");
        }
        return FactionManagement_ShowMain(playerid, factionid);
    }
    return 0;
}

stock FactionManagement_ShowMain(playerid, factionid)
{
    if (!FactionCore_IsEnabled(factionid) || pData[playerid][pFaction] != factionid)
        return Error(playerid, "Anda bukan anggota faction ini.");
    if (gFMPointMinRank[factionid] > 0)
    {
        new requiredOrder = FactionRank_GetOrder(factionid, gFMPointMinRank[factionid]);
        new playerOrder = FactionRank_GetOrder(factionid, pData[playerid][pFactionRank]);
        if (requiredOrder < 0 || playerOrder < requiredOrder)
            return Error(playerid, "Rank Anda belum memenuhi minimum rank Management Locker.");
    }
    SetPVarInt(playerid, "FM_Faction", factionid);
    ShowPlayerDialog(playerid, DIALOG_FM_MAIN, DIALOG_STYLE_LIST,
        "Faction Management Locker",
        "Item Locker\nBank\nPaycheck Management\nManage Items / Stock\nToggle Item Taking",
        "Open", "Close");
    return 1;
}

stock FactionManagement_ShowItems(playerid, bool:management = false)
{
    new factionid = GetPVarInt(playerid, "FM_Faction"), query[256];
    if (!FactionCore_IsEnabled(factionid) || pData[playerid][pFaction] != factionid)
        return Error(playerid, "Anda bukan anggota faction ini.");
    if (!management && !FactionRank_HasPermission(playerid, "locker.take"))
        return Error(playerid, "Rank Anda tidak memiliki izin mengambil item.");
    if (management && !FactionRank_HasPermission(playerid, "locker.manage"))
        return Error(playerid, "Rank Anda tidak memiliki izin mengelola item.");
    SetPVarInt(playerid, "FM_ItemMode", management);
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT item_id, item_name, item_model, quantity, min_rank, enabled FROM faction_point_items WHERE point_id = %d ORDER BY item_name ASC LIMIT %d",
        gFMPointID[factionid], MAX_FM_ITEMS);
    mysql_tquery(g_SQL, query, "FactionManagement_ItemsLoaded", "ii", playerid, factionid);
    return 1;
}

function FactionManagement_ItemsLoaded(playerid, factionid)
{
    if (!IsPlayerConnected(playerid) || pData[playerid][pFaction] != factionid ||
        GetPVarInt(playerid, "FM_Faction") != factionid) return 1;
    new list[4096], line[160], rankName[MAX_FACTION_RANK_NAME];
    gFMItemCount[playerid] = 0;
    format(list, sizeof(list), "Item\tStock\tMinimum Rank\tStatus\n");
    for (new row; row < cache_num_rows() && row < MAX_FM_ITEMS; row++)
    {
        new index = gFMItemCount[playerid]++;
        cache_get_value_name_int(row, "item_id", gFMItemID[playerid][index]);
        cache_get_value_name_int(row, "item_model", gFMItemModel[playerid][index]);
        cache_get_value_name_int(row, "quantity", gFMItemStock[playerid][index]);
        cache_get_value_name_int(row, "min_rank", gFMItemMinRank[playerid][index]);
        cache_get_value_name_int(row, "enabled", gFMItemEnabled[playerid][index]);
        cache_get_value_name(row, "item_name", gFMItemName[playerid][index], 33);
        if (gFMItemMinRank[playerid][index] == 0)
            format(rankName, sizeof(rankName), "All");
        else
            FactionRank_GetName(factionid, gFMItemMinRank[playerid][index], rankName, sizeof(rankName));
        format(line, sizeof(line), "%s\t%d\t%s\t%s\n",
            gFMItemName[playerid][index], gFMItemStock[playerid][index], rankName,
            gFMItemEnabled[playerid][index] ? ("ON") : ("OFF"));
        strcat(list, line, sizeof(list));
    }
    if (!gFMItemCount[playerid]) strcat(list, "-\t0\t-\t-", sizeof(list));
    ShowPlayerDialog(playerid, DIALOG_FM_ITEMS, DIALOG_STYLE_TABLIST_HEADERS,
        GetPVarInt(playerid, "FM_ItemMode") ? ("Manage Shared Items") : ("Faction Item Locker"),
        list, GetPVarInt(playerid, "FM_ItemMode") ? ("Manage") : ("Select"), "Back");
    return 1;
}

stock FactionManagement_ShowManage(playerid)
{
    if (!FactionRank_HasPermission(playerid, "locker.manage"))
        return Error(playerid, "Rank Anda tidak memiliki izin mengelola Management Locker.");
    ShowPlayerDialog(playerid, DIALOG_FM_MANAGE, DIALOG_STYLE_LIST,
        "Management Locker - Item Control",
        "Add Item\nEdit / Delete Item", "Select", "Back");
    return 1;
}

stock FactionManagement_ShowBank(playerid)
{
    if (!FactionRank_HasPermission(playerid, "bank.view"))
        return Error(playerid, "Rank Anda tidak memiliki izin melihat Bank faction.");
    ShowPlayerDialog(playerid, DIALOG_FM_BANK, DIALOG_STYLE_LIST,
        "Faction Bank", "Information\nDeposit\nWithdraw\nTransaction History",
        "Select", "Back");
    return 1;
}

stock FactionManagement_FormatBigMoney(const amount[], output[], size)
{
    output[0] = EOS;
    new length = strlen(amount);
    if (!length)
    {
        format(output, size, "0");
        return 1;
    }
    for (new i; i < length; i++)
    {
        if (amount[i] < '0' || amount[i] > '9')
        {
            format(output, size, "0");
            return 0;
        }
        if (i > 0 && (length - i) % 3 == 0)
            strcat(output, ".", size);
        new digit[2];
        digit[0] = amount[i];
        digit[1] = EOS;
        strcat(output, digit, size);
    }
    return 1;
}

function FactionManagement_BankInfoLoaded(playerid, factionid)
{
    if (!IsPlayerConnected(playerid) || pData[playerid][pFaction] != factionid) return 1;
    new balance[32], formattedBalance[48];
    if (cache_num_rows())
        cache_get_value_name(0, "balance", balance, sizeof(balance));
    else
        format(balance, sizeof(balance), "0");
    FactionManagement_FormatBigMoney(balance, formattedBalance, sizeof(formattedBalance));
    ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Faction Bank Information",
        sprintf("Faction: %s\nBalance: $%s", gFactionName[factionid], formattedBalance),
        "Close", "");
    return 1;
}

stock FactionManagement_ShowBankHistory(playerid, factionid)
{
    if (!FactionRank_HasPermission(playerid, "bank.history"))
        return Error(playerid, "Rank Anda tidak memiliki izin melihat riwayat Bank.");
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT transaction_type, CAST(amount AS CHAR) AS amount, description, created_at FROM faction_transactions WHERE faction_id = %d ORDER BY transaction_id DESC LIMIT 20",
        factionid);
    mysql_tquery(g_SQL, query, "FactionManagement_BankHistoryLoaded", "ii", playerid, factionid);
    return 1;
}

function FactionManagement_BankHistoryLoaded(playerid, factionid)
{
    if (!IsPlayerConnected(playerid) || pData[playerid][pFaction] != factionid) return 1;
    new list[4096], line[192], type[33], description[96], created[32], amount[32], formattedAmount[48];
    format(list, sizeof(list), "Type\tAmount\tDescription\tDate\n");
    for (new row; row < cache_num_rows(); row++)
    {
        cache_get_value_name(row, "transaction_type", type, sizeof(type));
        cache_get_value_name(row, "description", description, sizeof(description));
        cache_get_value_name(row, "created_at", created, sizeof(created));
        cache_get_value_name(row, "amount", amount, sizeof(amount));
        FactionManagement_FormatBigMoney(amount, formattedAmount, sizeof(formattedAmount));
        format(line, sizeof(line), "%s\t$%s\t%s\t%s\n", type, formattedAmount, description, created);
        strcat(list, line, sizeof(list));
    }
    if (cache_num_rows() == 0) strcat(list, "-\t0\tBelum ada transaksi\t-", sizeof(list));
    ShowPlayerDialog(playerid, DIALOG_FM_BANK_HISTORY, DIALOG_STYLE_TABLIST_HEADERS,
        "Faction Bank - Transaction History", list, "Close", "Back");
    return 1;
}

stock FactionManagement_BeginBankTransfer(playerid, bool:deposit)
{
    new factionid = GetPVarInt(playerid, "FM_Faction");
    if (deposit && !FactionRank_HasPermission(playerid, "bank.deposit"))
        return Error(playerid, "Rank Anda tidak memiliki izin deposit.");
    if (!deposit && !FactionRank_HasPermission(playerid, "bank.withdraw"))
        return Error(playerid, "Rank Anda tidak memiliki izin withdraw.");
    SetPVarInt(playerid, "FM_BankDeposit", deposit);
    ShowPlayerDialog(playerid, DIALOG_FM_BANK_AMOUNT, DIALOG_STYLE_INPUT,
        deposit ? ("Deposit Faction Bank") : ("Withdraw Faction Bank"),
        "Masukkan jumlah uang (minimal 1):", "Continue", "Back");
    return 1;
}

stock FactionManagement_BankTransfer(playerid, amount)
{
    new factionid = GetPVarInt(playerid, "FM_Faction"), regid = pData[playerid][pID], query[512];
    if (amount < 1 || amount > 2000000000) return Error(playerid, "Jumlah harus 1-2000000000.");
    if (!FactionCore_IsEnabled(factionid) || pData[playerid][pFaction] != factionid || regid < 1)
        return Error(playerid, "Data faction atau akun tidak valid.");
    new bool:deposit = bool:GetPVarInt(playerid, "FM_BankDeposit");
    if (deposit && !FactionRank_HasPermission(playerid, "bank.deposit"))
        return Error(playerid, "Permission deposit tidak tersedia.");
    if (!deposit && !FactionRank_HasPermission(playerid, "bank.withdraw"))
        return Error(playerid, "Permission withdraw tidak tersedia.");
    mysql_format(g_SQL, query, sizeof(query),
        "CALL FactionBankTransfer(%d, %d, %d, %d)",
        regid, factionid, amount, deposit);
    mysql_tquery(g_SQL, query, "FactionManagement_BankTransferDone", "iiii",
        playerid, regid, factionid, deposit);
    return 1;
}

function FactionManagement_BankTransferDone(playerid, regid, factionid, deposit)
{
    new success, playerMoney, resultCount = cache_num_results();
    new fieldName[64], factionBalance[32], formattedBalance[48];
    new bool:hasSuccessField, bool:hasPlayerMoneyField, bool:hasFactionBalanceField;
    new bool:hasTransferResult;

    // CALL can expose several result sets. Accept only the result set that
    // contains all three columns returned by FactionBankTransfer.
    for (new resultIndex; resultIndex < resultCount; resultIndex++)
    {
        cache_set_result(resultIndex);
        if (!cache_num_rows()) continue;

        hasSuccessField = false;
        hasPlayerMoneyField = false;
        hasFactionBalanceField = false;

        for (new fieldIndex; fieldIndex < cache_num_fields(); fieldIndex++)
        {
            cache_get_field_name(fieldIndex, fieldName, sizeof(fieldName));
            if (!strcmp(fieldName, "success", true))
                hasSuccessField = true;
            else if (!strcmp(fieldName, "player_money", true))
                hasPlayerMoneyField = true;
            else if (!strcmp(fieldName, "faction_balance", true))
                hasFactionBalanceField = true;
        }

        if (hasSuccessField && hasPlayerMoneyField && hasFactionBalanceField)
        {
            hasTransferResult = true;
            break;
        }
    }

    if (hasTransferResult)
    {
        cache_get_value_name_int(0, "success", success);
        cache_get_value_name_int(0, "player_money", playerMoney);
        cache_get_value_name(0, "faction_balance", factionBalance, sizeof(factionBalance));
    }

    if (!hasTransferResult || !success || !strlen(factionBalance))
    {
        if (IsPlayerConnected(playerid) && pData[playerid][pID] == regid)
            Error(playerid, "Transaksi gagal: saldo tidak cukup atau data Bank tidak tersedia.");
        return 1;
    }

    if (!IsPlayerConnected(playerid) || pData[playerid][pID] != regid ||
        pData[playerid][pFaction] != factionid) return 1;

    // The procedure confirmed the transfer, so synchronize the wallet even
    // if the returned display string is malformed.
    pData[playerid][pMoney] = playerMoney;
    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, playerMoney);

    if (!FactionManagement_FormatBigMoney(factionBalance, formattedBalance, sizeof(formattedBalance)))
    {
        Error(playerid, "Transaksi tercatat, tetapi saldo Bank gagal dibaca. Hubungi administrator.");
        return 1;
    }

    Servers(playerid, "Transaksi Bank faction berhasil diproses. Saldo faction: $%s.", formattedBalance);
    return 1;
}

stock FactionManagement_IsSafeItemName(const itemName[])
{
    if (!strlen(itemName) || strlen(itemName) > 31) return 0;
    for (new i; itemName[i] != EOS; i++)
    {
        new c = itemName[i];
        if (!((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') ||
            (c >= '0' && c <= '9') || c == ' ' || c == '_' || c == '-'))
            return 0;
    }
    return 1;
}

stock FactionManagement_AddItem(playerid, const input[])
{
    new itemName[32], model, stock, minRank, factionid = GetPVarInt(playerid, "FM_Faction"), query[512];
    if (!FactionRank_HasPermission(playerid, "locker.manage"))
        return Error(playerid, "Rank Anda tidak memiliki izin mengelola item.");
    if (sscanf(input, "p<|>s[32]iii", itemName, model, stock, minRank))
        return Usage(playerid, "Format: Nama Item|Model ID|Stock|Minimum Rank ID");
    if (!FactionManagement_IsSafeItemName(itemName) || model < 1 || model > 20000 ||
        stock < 0 || stock > 1000000 || minRank < 0 || FactionRank_FindIndex(factionid, minRank) == -1 && minRank != 0)
        return Error(playerid, "Data item tidak valid. Nama maksimal 31 karakter; model 1-20000; stock 0-1000000.");
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO faction_point_items (point_id, item_type, item_name, item_model, quantity, price, min_rank, enabled) SELECT %d, 'ITEM', '%e', %d, %d, 0, %d, 1 WHERE NOT EXISTS (SELECT 1 FROM faction_point_items WHERE point_id = %d AND item_name = '%e')",
        gFMPointID[factionid], itemName, model, stock, minRank, gFMPointID[factionid], itemName);
    mysql_tquery(g_SQL, query, "FactionManagement_AddItemDone", "ii", playerid, factionid);
    return 1;
}

stock FactionManagement_TakeItem(playerid, amount)
{
    new factionid = GetPVarInt(playerid, "FM_Faction");
    new itemid = GetPVarInt(playerid, "FM_SelectedItem");
    new index = -1;
    for (new i; i < gFMItemCount[playerid]; i++)
        if (gFMItemID[playerid][i] == itemid) { index = i; break; }
    if (index == -1) return Error(playerid, "Item tidak ditemukan.");
    if (!FactionRank_HasPermission(playerid, "locker.take"))
        return Error(playerid, "Rank Anda tidak memiliki izin mengambil item.");
    if (!gFMTakeEnabled[factionid])
        return Error(playerid, "Pengambilan item sedang dinonaktifkan oleh High Rank.");
    if (!gFMItemEnabled[playerid][index] || gFMItemStock[playerid][index] < amount)
        return Error(playerid, "Item tidak aktif atau stock tidak mencukupi.");
    if (amount < 1 || amount > 1000) return Error(playerid, "Jumlah pengambilan harus 1-1000.");
    new minRank = gFMItemMinRank[playerid][index];
    if (minRank > 0)
    {
        new requiredOrder = FactionRank_GetOrder(factionid, minRank);
        new playerOrder = FactionRank_GetOrder(factionid, pData[playerid][pFactionRank]);
        if (requiredOrder < 0 || playerOrder < requiredOrder)
            return Error(playerid, "Rank Anda belum memenuhi akses item ini.");
    }
    if (Inventory_GetItemID(playerid, gFMItemName[playerid][index]) == -1 &&
        Inventory_GetFreeID(playerid) == -1)
        return Error(playerid, "Inventory penuh.");
    if (gFMTakePending[playerid]) return Error(playerid, "Pengambilan item sebelumnya masih diproses.");
    gFMTakePending[playerid] = true;
    new query[512];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE faction_point_items i LEFT JOIN faction_locker_settings s ON s.point_id = i.point_id SET i.quantity = i.quantity - %d WHERE i.item_id = %d AND i.point_id = %d AND i.enabled = 1 AND i.quantity >= %d AND i.price = 0 AND COALESCE(s.take_enabled, 1) = 1",
        amount, itemid, gFMPointID[factionid], amount);
    mysql_tquery(g_SQL, query, "FactionManagement_ItemStockTaken", "iiiiiiis",
        playerid, pData[playerid][pID], factionid, gFMPointID[factionid], itemid,
        amount, gFMItemModel[playerid][index], gFMItemName[playerid][index]);
    return 1;
}

function FactionManagement_ItemStockTaken(playerid, regid, factionid, pointid, itemid, amount, model, const itemName[])
{
    gFMTakePending[playerid] = false;
    if (cache_affected_rows() < 1)
    {
        if (IsPlayerConnected(playerid)) Error(playerid, "Stock item berubah atau tidak mencukupi. Buka ulang daftar item.");
        return 1;
    }
    if (!IsPlayerConnected(playerid) || pData[playerid][pID] != regid ||
        pData[playerid][pFaction] != factionid || !gFMTakeEnabled[factionid])
    {
        new refund[192];
        mysql_format(g_SQL, refund, sizeof(refund),
            "UPDATE faction_point_items SET quantity = quantity + %d WHERE item_id = %d AND point_id = %d",
            amount, itemid, pointid);
        mysql_tquery(g_SQL, refund);
        return 1;
    }
    new safeItemName[32];
    format(safeItemName, sizeof(safeItemName), "%s", itemName);
    if (Inventory_Add(playerid, safeItemName, model, amount) == -1)
    {
        new refund[192];
        mysql_format(g_SQL, refund, sizeof(refund),
            "UPDATE faction_point_items SET quantity = quantity + %d WHERE item_id = %d AND point_id = %d",
            amount, itemid, pointid);
        mysql_tquery(g_SQL, refund);
        return Error(playerid, "Inventory penuh; stock dikembalikan.");
    }
    Servers(playerid, "Berhasil mengambil %s x%d dari Management Locker.", itemName, amount);
    FactionManagement_ShowItems(playerid);
    return 1;
}

function FactionManagement_AddItemDone(playerid, factionid)
{
    if (cache_affected_rows() < 1)
    {
        if (IsPlayerConnected(playerid)) Error(playerid, "Item dengan nama tersebut sudah terdaftar atau gagal disimpan.");
        return 1;
    }
    return FactionManagement_ItemChanged(playerid, factionid);
}

function FactionManagement_ItemChanged(playerid, factionid)
{
    if (IsPlayerConnected(playerid))
    {
        Servers(playerid, "Daftar item Management Locker berhasil diperbarui.");
        FactionManagement_ShowItems(playerid, true);
    }
    return 1;
}

function FactionManagement_ToggleDone(playerid, factionid)
{
    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT COALESCE(take_enabled, 1) AS take_enabled FROM faction_locker_settings WHERE point_id = %d LIMIT 1",
        gFMPointID[factionid]);
    mysql_tquery(g_SQL, query, "FactionManagement_ToggleLoaded", "ii", playerid, factionid);
    return 1;
}

function FactionManagement_ToggleLoaded(playerid, factionid)
{
    if (cache_num_rows())
    {
        new enabled;
        cache_get_value_name_int(0, "take_enabled", enabled);
        gFMTakeEnabled[factionid] = (enabled != 0);
    }
    if (IsPlayerConnected(playerid))
    {
        Servers(playerid, "Pengambilan item sekarang %s.", gFMTakeEnabled[factionid] ? ("AKTIF") : ("DINONAKTIFKAN"));
        FactionManagement_ShowMain(playerid, factionid);
    }
    return 1;
}

stock FactionManagement_DialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (dialogid < DIALOG_FM_MAIN || dialogid > DIALOG_FM_BANK_HISTORY) return 0;
    new factionid = GetPVarInt(playerid, "FM_Faction"), query[512];
    if (!IsPlayerConnected(playerid) || factionid < 1 || factionid > MAX_FACTION_ID ||
        pData[playerid][pFaction] != factionid || !FactionCore_IsEnabled(factionid)) return 1;
    if (gFMPointMinRank[factionid] > 0)
    {
        new requiredOrder = FactionRank_GetOrder(factionid, gFMPointMinRank[factionid]);
        new playerOrder = FactionRank_GetOrder(factionid, pData[playerid][pFactionRank]);
        if (requiredOrder < 0 || playerOrder < requiredOrder)
            return Error(playerid, "Rank Anda tidak lagi memenuhi minimum rank Management Locker.");
    }

    if (dialogid == DIALOG_FM_MAIN)
    {
        if (!response) return 1;
        switch (listitem)
        {
            case 0: return FactionManagement_ShowItems(playerid);
            case 1: return FactionManagement_ShowBank(playerid);
            case 2:
            {
                if (!FactionRank_HasPermission(playerid, "payroll.manage"))
                    return Error(playerid, "Rank Anda tidak memiliki izin mengatur paycheck.");
                return FactionPayroll_Show(playerid, factionid);
            }
            case 3: return FactionManagement_ShowManage(playerid);
            case 4:
            {
                if (!FactionRank_HasPermission(playerid, "locker.toggle"))
                    return Error(playerid, "Rank Anda tidak memiliki izin mengubah status pengambilan item.");
                mysql_format(g_SQL, query, sizeof(query),
                    "INSERT INTO faction_locker_settings (point_id, take_enabled) VALUES (%d, %d) ON DUPLICATE KEY UPDATE take_enabled = IF(take_enabled = 1, 0, 1)",
                    gFMPointID[factionid], gFMTakeEnabled[factionid] ? 0 : 1);
                mysql_tquery(g_SQL, query, "FactionManagement_ToggleDone", "ii", playerid, factionid);
                return 1;
            }
        }
        return 1;
    }
    if (dialogid == DIALOG_FM_ITEMS)
    {
        if (!response) return FactionManagement_ShowMain(playerid, factionid);
        if (listitem < 0 || listitem >= gFMItemCount[playerid]) return 1;
        if (GetPVarInt(playerid, "FM_ItemMode"))
        {
            if (!FactionRank_HasPermission(playerid, "locker.manage")) return 1;
            SetPVarInt(playerid, "FM_SelectedItem", gFMItemID[playerid][listitem]);
            return ShowPlayerDialog(playerid, DIALOG_FM_ITEM_DETAIL, DIALOG_STYLE_LIST,
                gFMItemName[playerid][listitem], "Edit Stock / Rank / Model\nDelete Item", "Select", "Back");
        }
        if (!gFMItemEnabled[playerid][listitem] || !gFMTakeEnabled[factionid])
            return Error(playerid, "Pengambilan item sedang nonaktif.");
        SetPVarInt(playerid, "FM_SelectedItem", gFMItemID[playerid][listitem]);
        SetPVarInt(playerid, "FM_SelectedModel", gFMItemModel[playerid][listitem]);
        SetPVarInt(playerid, "FM_SelectedMinRank", gFMItemMinRank[playerid][listitem]);
        SetPVarInt(playerid, "FM_SelectedStock", gFMItemStock[playerid][listitem]);
        SetPVarString(playerid, "FM_SelectedName", gFMItemName[playerid][listitem]);
        return ShowPlayerDialog(playerid, DIALOG_FM_ITEM_TAKE, DIALOG_STYLE_INPUT,
            gFMItemName[playerid][listitem], "Masukkan jumlah yang ingin diambil:", "Take", "Back");
    }
    if (dialogid == DIALOG_FM_MANAGE)
    {
        if (!response) return FactionManagement_ShowMain(playerid, factionid);
        if (!FactionRank_HasPermission(playerid, "locker.manage")) return 1;
        if (listitem == 0)
            return ShowPlayerDialog(playerid, DIALOG_FM_ITEM_ADD, DIALOG_STYLE_INPUT,
                "Add Management Locker Item",
                "Format: Nama Item|Model ID|Stock|Minimum Rank ID\nContoh: Medkit|1580|20|1\nHarga tidak digunakan; item gratis.",
                "Add", "Back");
        if (listitem == 1) return FactionManagement_ShowItems(playerid, true);
        return 1;
    }
    if (dialogid == DIALOG_FM_ITEM_ADD)
    {
        if (!response) return FactionManagement_ShowManage(playerid);
        return FactionManagement_AddItem(playerid, inputtext);
    }
    if (dialogid == DIALOG_FM_ITEM_DETAIL)
    {
        if (!response) return FactionManagement_ShowItems(playerid, true);
        if (listitem == 0)
            return ShowPlayerDialog(playerid, DIALOG_FM_ITEM_EDIT, DIALOG_STYLE_INPUT,
                "Edit Item",
                "Format: Stock|Model ID|Minimum Rank ID|Enabled (0/1)\nContoh: 50|1580|1|1",
                "Save", "Back");
        if (listitem == 1)
            return ShowPlayerDialog(playerid, DIALOG_FM_ITEM_DELETE, DIALOG_STYLE_MSGBOX,
                "Delete Item", "Hapus item ini dari Management Locker?", "Delete", "Cancel");
        return 1;
    }
    if (dialogid == DIALOG_FM_ITEM_EDIT)
    {
        if (!response) return FactionManagement_ShowItems(playerid, true);
        new stock, model, minRank, enabled, itemid = GetPVarInt(playerid, "FM_SelectedItem");
        if (sscanf(inputtext, "p<|>iiii", stock, model, minRank, enabled) ||
            stock < 0 || stock > 1000000 || model < 1 || model > 20000 ||
            enabled < 0 || enabled > 1 ||
            (minRank != 0 && FactionRank_FindIndex(factionid, minRank) == -1))
            return Error(playerid, "Data tidak valid. Periksa stock, model, rank, dan status.");
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE faction_point_items SET quantity = %d, item_model = %d, min_rank = %d, enabled = %d, price = 0 WHERE item_id = %d AND point_id = %d",
            stock, model, minRank, enabled, itemid, gFMPointID[factionid]);
        mysql_tquery(g_SQL, query, "FactionManagement_ItemChanged", "ii", playerid, factionid);
        return 1;
    }
    if (dialogid == DIALOG_FM_ITEM_DELETE)
    {
        if (!response) return FactionManagement_ShowItems(playerid, true);
        mysql_format(g_SQL, query, sizeof(query),
            "DELETE FROM faction_point_items WHERE item_id = %d AND point_id = %d",
            GetPVarInt(playerid, "FM_SelectedItem"), gFMPointID[factionid]);
        mysql_tquery(g_SQL, query, "FactionManagement_ItemChanged", "ii", playerid, factionid);
        return 1;
    }
    if (dialogid == DIALOG_FM_ITEM_TAKE)
    {
        if (!response) return FactionManagement_ShowItems(playerid);
        new amount;
        if (sscanf(inputtext, "d", amount) || amount < 1 || amount > 1000)
            return Error(playerid, "Jumlah harus 1-1000.");
        return FactionManagement_TakeItem(playerid, amount);
    }
    if (dialogid == DIALOG_FM_BANK)
    {
        if (!response) return FactionManagement_ShowMain(playerid, factionid);
        switch (listitem)
        {
            case 0:
            {
                if (!FactionRank_HasPermission(playerid, "bank.view")) return Error(playerid, "Permission Bank tidak tersedia.");
                mysql_format(g_SQL, query, sizeof(query),
                    "SELECT CAST(balance AS CHAR) AS balance FROM faction_finances WHERE faction_id = %d LIMIT 1", factionid);
                mysql_tquery(g_SQL, query, "FactionManagement_BankInfoLoaded", "ii", playerid, factionid);
            }
            case 1: return FactionManagement_BeginBankTransfer(playerid, true);
            case 2: return FactionManagement_BeginBankTransfer(playerid, false);
            case 3: return FactionManagement_ShowBankHistory(playerid, factionid);
        }
        return 1;
    }
    if (dialogid == DIALOG_FM_BANK_AMOUNT)
    {
        if (!response) return FactionManagement_ShowBank(playerid);
        new amount;
        if (sscanf(inputtext, "d", amount)) return Error(playerid, "Masukkan jumlah berupa angka.");
        return FactionManagement_BankTransfer(playerid, amount);
    }
    if (dialogid == DIALOG_FM_BANK_HISTORY)
    {
        if (!response) return FactionManagement_ShowBank(playerid);
        return 1;
    }
    return 1;
}
