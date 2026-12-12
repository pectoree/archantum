//----------[ Faction Core ]----------
// Dynamic faction identity and membership foundation.
// This module intentionally does not migrate or control legacy lockers,
// payroll, vehicles, radio, or organization-specific features.

#define DIALOG_FACTION_RANK_MAIN 31000
#define DIALOG_FACTION_RANK_DETAIL 31001
#define DIALOG_FACTION_RANK_CREATE 31002
#define DIALOG_FACTION_RANK_RENAME 31003
#define DIALOG_FACTION_RANK_ORDER 31004
#define DIALOG_FACTION_RANK_PERMISSIONS 31005
#define DIALOG_FACTION_RANK_DELETE 31006

#define MAX_FACTION_NAME 65
#define FACTION_INVITE_SECONDS 120


new bool:gFactionCoreLoaded;
new bool:gFactionExists[MAX_FACTION_ID + 1];
new bool:gFactionEnabled[MAX_FACTION_ID + 1];
new gFactionName[MAX_FACTION_ID + 1][MAX_FACTION_NAME];
new gFactionType[MAX_FACTION_ID + 1][17];

new bool:gFactionCreatePending;

#define MAX_FACTION_RANKS 32
#define MAX_FACTION_RANK_NAME 33
#define MAX_FACTION_PERMISSION_COUNT 28

// Public entry points used by CallLocalFunction from legacy modules.
forward FactionRank_GetName(factionid, rankid, output[], size);
forward FactionCore_IsKnown(factionid);
forward FactionCore_IsEnabled(factionid);
forward FactionCore_GetName(factionid, output[], size);
forward FactionCore_GetType(factionid, output[], size);
forward FactionCore_PlayerIsType(playerid, const factionType[]);

new bool:gFactionRanksLoaded;
new gFactionRankCount[MAX_FACTION_ID + 1];
new gFactionRankID[MAX_FACTION_ID + 1][MAX_FACTION_RANKS];
new gFactionRankOrder[MAX_FACTION_ID + 1][MAX_FACTION_RANKS];
new gFactionRankName[MAX_FACTION_ID + 1][MAX_FACTION_RANKS][MAX_FACTION_RANK_NAME];
new bool:gFactionRankPermissions[MAX_FACTION_ID + 1][MAX_FACTION_RANKS][MAX_FACTION_PERMISSION_COUNT];
new bool:gFactionRankPermSet[MAX_FACTION_ID + 1][MAX_FACTION_RANKS][MAX_FACTION_PERMISSION_COUNT];

new const gFactionPermissionKeys[MAX_FACTION_PERMISSION_COUNT][40] =
{
    "member.invite",
    "member.uninvite",
    "member.setrank",
    "equipment.weapon",
    "equipment.weapon.tier2",
    "equipment.weapon.tier3",
    "equipment.weapon.tier4",
    "equipment.armor",
    "service.seal",
    "vehicle.impound",
    "service.weapon_license.issue",
    "service.weapon_license.revoke",
    "vehicle.plate.create",
    "service.gov",
    "service.roadblock",
    "service.radio",
    "service.megaphone",
    "equipment.skin.tier3",
    "service.license.revoke",
    "vehicle.brokeunit",
    "locker.take",
    "locker.manage",
    "locker.toggle",
    "payroll.manage",
    "bank.view",
    "bank.deposit",
    "bank.withdraw",
    "bank.history"
};

stock FactionRank_FindIndex(factionid, rankid)
{
    if (factionid < 1 || factionid > MAX_FACTION_ID || rankid < 1) return -1;
    for (new i = 0; i < gFactionRankCount[factionid]; i++)
        if (gFactionRankID[factionid][i] == rankid) return i;
    return -1;
}

stock FactionRank_GetOrder(factionid, rankid)
{
    new index = FactionRank_FindIndex(factionid, rankid);
    if (index == -1) return -1;
    return gFactionRankOrder[factionid][index];
}

stock FactionRank_GetTopID(factionid)
{
    new bestIndex = -1, bestOrder = -2147483647;
    if (factionid < 1 || factionid > MAX_FACTION_ID) return 0;
    for (new i = 0; i < gFactionRankCount[factionid]; i++)
    {
        if (gFactionRankOrder[factionid][i] > bestOrder)
        {
            bestOrder = gFactionRankOrder[factionid][i];
            bestIndex = i;
        }
    }
    if (bestIndex == -1) return 0;
    return gFactionRankID[factionid][bestIndex];
}

stock FactionRank_GetLowestID(factionid)
{
    new bestIndex = -1, bestOrder = 2147483647;
    if (factionid < 1 || factionid > MAX_FACTION_ID) return 0;
    for (new i = 0; i < gFactionRankCount[factionid]; i++)
    {
        if (gFactionRankOrder[factionid][i] < bestOrder)
        {
            bestOrder = gFactionRankOrder[factionid][i];
            bestIndex = i;
        }
    }
    if (bestIndex == -1) return 0;
    return gFactionRankID[factionid][bestIndex];
}

public FactionRank_GetName(factionid, rankid, output[], size)
{
    new index = FactionRank_FindIndex(factionid, rankid);
    if (index == -1)
        format(output, size, "Unknown Rank");
    else
        format(output, size, "%s", gFactionRankName[factionid][index]);
    return 1;
}

stock FactionRank_GetTier(factionid, rankIndex)
{
    new count = gFactionRankCount[factionid];
    if (count <= 0 || rankIndex < 0 || rankIndex >= count) return 0;

    // Integer approximation of 50% Low / 30% Medium / 20% High.
    // The highest tier always contains at least one rank.
    new highCount = (count * 20 + 50) / 100;
    new mediumCount = (count * 30 + 50) / 100;
    if (highCount < 1) highCount = 1;
    if (mediumCount + highCount > count)
        mediumCount = count - highCount;

    if (rankIndex >= count - highCount) return 2;
    if (rankIndex >= count - highCount - mediumCount) return 1;
    return 0;
}

stock FactionRank_DefaultPermission(factionid, rankIndex, permissionIndex)
{
    // /setrank is reserved for the single highest-order rank, not every High-tier rank.
    if (permissionIndex == 2)
        return (rankIndex == gFactionRankCount[factionid] - 1);

    new requiredTier = 0;
    switch (permissionIndex)
    {
        // Low: everyday faction equipment and communication.
        case 3, 7, 15, 16: requiredTier = 0;
        // Medium: specialist equipment and operational services.
        case 4, 5, 8, 9, 10, 12, 14, 17: requiredTier = 1;
        // High: member management, senior equipment and sensitive services.
        case 0, 1, 6, 11, 13, 18: requiredTier = 2;
        // Management Locker: all ranks may take items; High ranks manage it.
        case 20, 24, 25: requiredTier = 0;
        case 21, 22, 23, 26, 27: requiredTier = 2;
        default: return 0;
    }
    return (FactionRank_GetTier(factionid, rankIndex) >= requiredTier);
}

stock FactionRank_HasPermission(playerid, const permissionKey[])
{
    if (!gFactionRanksLoaded) return 0;
    new factionid = pData[playerid][pFaction];
    if (!FactionCore_IsEnabled(factionid)) return 0;
    new rankIndex = FactionRank_FindIndex(factionid, pData[playerid][pFactionRank]);
    if (rankIndex == -1) return 0;

    for (new permissionIndex = 0; permissionIndex < MAX_FACTION_PERMISSION_COUNT; permissionIndex++)
    {
        if (!strcmp(gFactionPermissionKeys[permissionIndex], permissionKey, true))
        {
            if (gFactionRankPermSet[factionid][rankIndex][permissionIndex])
                return gFactionRankPermissions[factionid][rankIndex][permissionIndex];
            return FactionRank_DefaultPermission(factionid, rankIndex, permissionIndex);
        }
    }
    return 0;
}

stock FactionRank_IsSuperior(playerid, targetid)
{
    if (pData[playerid][pFaction] != pData[targetid][pFaction]) return 0;
    new actorOrder = FactionRank_GetOrder(pData[playerid][pFaction], pData[playerid][pFactionRank]);
    new targetOrder = FactionRank_GetOrder(pData[targetid][pFaction], pData[targetid][pFactionRank]);
    return (actorOrder >= 0 && targetOrder >= 0 && actorOrder > targetOrder);
}

stock FactionRank_IsLeader(playerid)
{
    new factionid = pData[playerid][pFaction];
    if (!FactionCore_IsEnabled(factionid)) return 0;
    new topRankID = FactionRank_GetTopID(factionid);
    return (topRankID > 0 && pData[playerid][pFactionRank] == topRankID);
}

stock FactionRank_RequireLoaded(playerid)
{
    if (!gFactionRanksLoaded)
    {
        Error(playerid, "Data rank faction belum selesai dimuat.");
        return 0;
    }
    return 1;
}

stock FactionCore_EnsureFinanceRows()
{
    mysql_tquery(g_SQL,
        "INSERT INTO faction_finances (faction_id, balance) SELECT f.faction_id, 0 FROM factions f LEFT JOIN faction_finances b ON b.faction_id = f.faction_id WHERE b.faction_id IS NULL");
    return 1;
}

stock FactionCore_SeedPayrollRows()
{
    mysql_tquery(g_SQL,
        "INSERT INTO faction_rank_payroll_config (faction_id, rank_id, salary_amount, interval_seconds, enabled) SELECT r.faction_id, r.rank_id, 0, 3600, 0 FROM faction_ranks r LEFT JOIN faction_rank_payroll_config p ON p.faction_id = r.faction_id AND p.rank_id = r.rank_id WHERE p.faction_id IS NULL");
    return 1;
}

stock FactionRank_CreateDefaults(factionid)
{
    new query[1024];
    format(query, sizeof(query),
        "INSERT INTO faction_ranks (faction_id, rank_id, rank_name, rank_order) VALUES (%d,1,'Member',1),(%d,2,'Senior Member',2),(%d,3,'Supervisor',3),(%d,4,'Manager',4),(%d,5,'Director',5),(%d,6,'Leader',6)",
        factionid, factionid, factionid, factionid, factionid, factionid);
    mysql_tquery(g_SQL, query, "FactionRank_DefaultsCreated", "i", factionid);
    // Permissions without explicit DB overrides use the dynamic 50/30/20 tier defaults.
    return 1;
}

function FactionRank_DefaultsCreated(factionid)
{
    if (cache_affected_rows() < 1)
        printf("[Faction Rank] Default rank creation returned no inserted rows for faction %d.", factionid);
    FactionCore_EnsureFinanceRows();
    FactionCore_SeedPayrollRows();
    FactionRank_Load();
    return 1;
}

stock FactionRank_Load()
{
    gFactionRanksLoaded = false;
    for (new factionid = 0; factionid <= MAX_FACTION_ID; factionid++)
    {
        gFactionRankCount[factionid] = 0;
        for (new i = 0; i < MAX_FACTION_RANKS; i++)
        {
            gFactionRankID[factionid][i] = 0;
            gFactionRankOrder[factionid][i] = 0;
            gFactionRankName[factionid][i][0] = EOS;
            for (new permissionIndex = 0; permissionIndex < MAX_FACTION_PERMISSION_COUNT; permissionIndex++)
            {
                gFactionRankPermissions[factionid][i][permissionIndex] = false;
                gFactionRankPermSet[factionid][i][permissionIndex] = false;
            }
        }
    }
    mysql_tquery(g_SQL,
        "SELECT faction_id, rank_id, rank_name, rank_order FROM faction_ranks ORDER BY faction_id, rank_order",
        "FactionRank_OnLoaded");
    return 1;
}

function FactionRank_OnLoaded()
{
    new rows = cache_num_rows();
    for (new row = 0; row < rows; row++)
    {
        new factionid, rankid, rankOrder, rankName[MAX_FACTION_RANK_NAME];
        cache_get_value_name_int(row, "faction_id", factionid);
        cache_get_value_name_int(row, "rank_id", rankid);
        cache_get_value_name_int(row, "rank_order", rankOrder);
        cache_get_value_name(row, "rank_name", rankName, sizeof(rankName));
        if (factionid < 1 || factionid > MAX_FACTION_ID || rankid < 1 || rankid > 255) continue;
        if (gFactionRankCount[factionid] >= MAX_FACTION_RANKS) continue;
        new index = gFactionRankCount[factionid]++;
        gFactionRankID[factionid][index] = rankid;
        gFactionRankOrder[factionid][index] = rankOrder;
        format(gFactionRankName[factionid][index], MAX_FACTION_RANK_NAME, "%s", rankName);
    }
    mysql_tquery(g_SQL,
        "SELECT faction_id, rank_id, permission_key, allowed FROM faction_rank_permissions",
        "FactionRank_OnPermissionsLoaded");
    return 1;
}

function FactionRank_OnPermissionsLoaded()
{
    new rows = cache_num_rows();
    for (new row = 0; row < rows; row++)
    {
        new factionid, rankid, allowed, permissionKey[40], rankIndex;
        cache_get_value_name_int(row, "faction_id", factionid);
        cache_get_value_name_int(row, "rank_id", rankid);
        cache_get_value_name_int(row, "allowed", allowed);
        cache_get_value_name(row, "permission_key", permissionKey, sizeof(permissionKey));
        if (factionid < 1 || factionid > MAX_FACTION_ID) continue;
        rankIndex = FactionRank_FindIndex(factionid, rankid);
        if (rankIndex == -1) continue;
        for (new permissionIndex = 0; permissionIndex < MAX_FACTION_PERMISSION_COUNT; permissionIndex++)
        {
            if (!strcmp(gFactionPermissionKeys[permissionIndex], permissionKey, true))
            {
                gFactionRankPermissions[factionid][rankIndex][permissionIndex] = (allowed != 0);
                gFactionRankPermSet[factionid][rankIndex][permissionIndex] = true;
                break;
            }
        }
    }
    gFactionRanksLoaded = true;
    FactionCore_EnsureFinanceRows();
    FactionCore_SeedPayrollRows();
    printf("[Faction Rank] Loaded rank configuration.");
    for (new playerid = 0; playerid < MAX_PLAYERS; playerid++)
    {
        if (IsPlayerConnected(playerid) && pData[playerid][pAdmin] >= 5 &&
            GetPVarInt(playerid, "FactionRankMenuFaction") > 0)
            FactionRank_ShowMenu(playerid, GetPVarInt(playerid, "FactionRankMenuFaction"));
    }
    return 1;
}

function FactionRank_EditDone(playerid, factionid, const action[])
{
    new affected = cache_affected_rows();
    if (affected < 1 && strcmp(action, "permission", true))
    {
        if (IsPlayerConnected(playerid))
            Error(playerid, "Perubahan rank gagal: rank mungkin sedang digunakan, tidak berubah, atau query ditolak.");
        return 1;
    }
    FactionRank_Load();
    if (IsPlayerConnected(playerid))
    {
        new factionName[MAX_FACTION_NAME];
        FactionCore_GetName(factionid, factionName, sizeof(factionName));
        Servers(playerid, "Konfigurasi rank faction %s: %s berhasil disimpan.", factionName, action);
    }
    return 1;
}

stock FactionRank_ShowMenu(playerid, factionid)
{
    if (!FactionRank_RequireLoaded(playerid)) return 1;
    if (!FactionCore_IsKnown(factionid)) return Error(playerid, "Faction ID tidak ditemukan.");
    SetPVarInt(playerid, "FactionRankMenuFaction", factionid);
    new list[2048], line[96], count = gFactionRankCount[factionid], factionName[MAX_FACTION_NAME], title[96];
    FactionCore_GetName(factionid, factionName, sizeof(factionName));
    format(title, sizeof(title), "%s - Rank Management", factionName);
    format(list, sizeof(list), "Rank Name\tID\tTier\n");
    for (new i = 0; i < count; i++)
    {
        new tierName[9];
        switch (FactionRank_GetTier(factionid, i))
        {
            case 0: format(tierName, sizeof(tierName), "LOW");
            case 1: format(tierName, sizeof(tierName), "MEDIUM");
            case 2: format(tierName, sizeof(tierName), "HIGH");
        }
        format(line, sizeof(line), "%s\t%d\t%s\n", gFactionRankName[factionid][i], gFactionRankID[factionid][i], tierName);
        strcat(list, line, sizeof(list));
    }
    strcat(list, "Buat Rank Baru\t-\t-", sizeof(list));
    ShowPlayerDialog(playerid, DIALOG_FACTION_RANK_MAIN, DIALOG_STYLE_TABLIST_HEADERS,
        title, list, "Pilih", "Tutup");
    return 1;
}

stock FactionRank_ShowDetail(playerid, factionid, rankid)
{
    new index = FactionRank_FindIndex(factionid, rankid);
    if (index == -1) return FactionRank_ShowMenu(playerid, factionid);
    SetPVarInt(playerid, "FactionRankMenuRank", rankid);
    new title[128], factionName[MAX_FACTION_NAME];
    FactionCore_GetName(factionid, factionName, sizeof(factionName));
    format(title, sizeof(title), "%s - %s (ID %d)", factionName, gFactionRankName[factionid][index], rankid);
    ShowPlayerDialog(playerid, DIALOG_FACTION_RANK_DETAIL, DIALOG_STYLE_LIST,
        title, "Ubah Nama\nAtur Urutan\nAtur Permission\nHapus Rank", "Pilih", "Kembali");
    return 1;
}

stock FactionRank_ShowPermissions(playerid, factionid, rankid)
{
    new index = FactionRank_FindIndex(factionid, rankid);
    if (index == -1) return FactionRank_ShowMenu(playerid, factionid);
    SetPVarInt(playerid, "FactionRankMenuRank", rankid);
    new list[3072], line[128];
    format(list, sizeof(list), "Permission\tAkses\tMode\n");
    for (new i = 0; i < MAX_FACTION_PERMISSION_COUNT; i++)
    {
        new bool:enabled = gFactionRankPermSet[factionid][index][i] ? gFactionRankPermissions[factionid][index][i] : bool:FactionRank_DefaultPermission(factionid, index, i);
        format(line, sizeof(line), "%s\t%s\t%s\n", gFactionPermissionKeys[i], enabled ? ("ON") : ("OFF"),
            gFactionRankPermSet[factionid][index][i] ? ("MANUAL") : ("DEFAULT"));
        strcat(list, line, sizeof(list));
    }
    strcat(list, "RESET SEMUA KE DEFAULT\t-\t-", sizeof(list));
    new factionName[MAX_FACTION_NAME], title[128];
    FactionCore_GetName(factionid, factionName, sizeof(factionName));
    format(title, sizeof(title), "%s - %s Permissions", factionName, gFactionRankName[factionid][index]);
    ShowPlayerDialog(playerid, DIALOG_FACTION_RANK_PERMISSIONS, DIALOG_STYLE_TABLIST_HEADERS,
        title, list, "Ubah", "Kembali");
    return 1;
}

stock FactionRank_DialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (dialogid < DIALOG_FACTION_RANK_MAIN || dialogid > DIALOG_FACTION_RANK_DELETE) return 0;
    new factionid = GetPVarInt(playerid, "FactionRankMenuFaction");
    new rankid = GetPVarInt(playerid, "FactionRankMenuRank");
    if (pData[playerid][pAdmin] < 5 || !FactionCore_IsKnown(factionid) || !FactionRank_RequireLoaded(playerid))
        return 1;

    if (dialogid == DIALOG_FACTION_RANK_MAIN)
    {
        if (!response) return 1;
        if (listitem == gFactionRankCount[factionid])
            return ShowPlayerDialog(playerid, DIALOG_FACTION_RANK_CREATE, DIALOG_STYLE_INPUT,
                "Buat Rank", "Masukkan nama rank baru (1-32 karakter):", "Buat", "Kembali");
        if (listitem < 0 || listitem >= gFactionRankCount[factionid]) return 1;
        return FactionRank_ShowDetail(playerid, factionid, gFactionRankID[factionid][listitem]);
    }
    if (dialogid == DIALOG_FACTION_RANK_DETAIL)
    {
        if (!response) return FactionRank_ShowMenu(playerid, factionid);
        switch (listitem)
        {
            case 0: return ShowPlayerDialog(playerid, DIALOG_FACTION_RANK_RENAME, DIALOG_STYLE_INPUT,
                "Ubah Nama Rank", "Masukkan nama rank baru:", "Simpan", "Kembali");
            case 1: return ShowPlayerDialog(playerid, DIALOG_FACTION_RANK_ORDER, DIALOG_STYLE_INPUT,
                "Atur Urutan Rank", "Masukkan urutan rank (1-1000):", "Simpan", "Kembali");
            case 2: return FactionRank_ShowPermissions(playerid, factionid, rankid);
            case 3: return ShowPlayerDialog(playerid, DIALOG_FACTION_RANK_DELETE, DIALOG_STYLE_MSGBOX,
                "Hapus Rank", "Yakin ingin menghapus rank ini? Rank yang masih dipakai anggota tidak dapat dihapus.", "Hapus", "Batal");
        }
        return 1;
    }
    if (dialogid == DIALOG_FACTION_RANK_CREATE)
    {
        if (!response) return FactionRank_ShowMenu(playerid, factionid);
        new args[96];
        format(args, sizeof(args), "create %s", inputtext);
        FactionRank_Edit(playerid, factionid, args);
        return 1;
    }
    if (dialogid == DIALOG_FACTION_RANK_RENAME)
    {
        if (!response) return FactionRank_ShowDetail(playerid, factionid, rankid);
        new args[96];
        format(args, sizeof(args), "rename %d %s", rankid, inputtext);
        FactionRank_Edit(playerid, factionid, args);
        return 1;
    }
    if (dialogid == DIALOG_FACTION_RANK_ORDER)
    {
        if (!response) return FactionRank_ShowDetail(playerid, factionid, rankid);
        new order = strval(inputtext), args[64];
        format(args, sizeof(args), "order %d %d", rankid, order);
        FactionRank_Edit(playerid, factionid, args);
        return 1;
    }
    if (dialogid == DIALOG_FACTION_RANK_PERMISSIONS)
    {
        if (!response) return FactionRank_ShowDetail(playerid, factionid, rankid);
        if (listitem == MAX_FACTION_PERMISSION_COUNT)
        {
            new resetQuery[192];
            mysql_format(g_SQL, resetQuery, sizeof(resetQuery),
                "DELETE FROM faction_rank_permissions WHERE faction_id = %d AND rank_id = %d", factionid, rankid);
            mysql_tquery(g_SQL, resetQuery, "FactionRank_EditDone", "iis", playerid, factionid, "permission");
            return 1;
        }
        if (listitem < 0 || listitem >= MAX_FACTION_PERMISSION_COUNT) return 1;
        new index = FactionRank_FindIndex(factionid, rankid);
        if (index == -1) return FactionRank_ShowMenu(playerid, factionid);
        new bool:current = gFactionRankPermSet[factionid][index][listitem] ? gFactionRankPermissions[factionid][index][listitem] : bool:FactionRank_DefaultPermission(factionid, index, listitem);
        new query[384];
        mysql_format(g_SQL, query, sizeof(query),
            "INSERT INTO faction_rank_permissions (faction_id, rank_id, permission_key, allowed) VALUES (%d, %d, '%e', %d) ON DUPLICATE KEY UPDATE allowed = VALUES(allowed)",
            factionid, rankid, gFactionPermissionKeys[listitem], current ? 0 : 1);
        mysql_tquery(g_SQL, query, "FactionRank_EditDone", "iis", playerid, factionid, "permission");
        return 1;
    }
    if (dialogid == DIALOG_FACTION_RANK_DELETE)
    {
        if (!response) return FactionRank_ShowDetail(playerid, factionid, rankid);
        new args[48];
        format(args, sizeof(args), "delete %d", rankid);
        FactionRank_Edit(playerid, factionid, args);
        return 1;
    }
    return 1;
}

stock FactionRank_Show(playerid, factionid)
{
    new line[160], tierName[9], count = gFactionRankCount[factionid];
    SendClientMessage(playerid, 0xB58CFFFF, "========== FACTION RANK ==========");
    for (new i = 0; i < count; i++)
    {
        switch (FactionRank_GetTier(factionid, i))
        {
            case 0: format(tierName, sizeof(tierName), "LOW");
            case 1: format(tierName, sizeof(tierName), "MEDIUM");
            case 2: format(tierName, sizeof(tierName), "HIGH");
        }
        format(line, sizeof(line), "ID %d | Order %d | %s | %s%s",
            gFactionRankID[factionid][i],
            gFactionRankOrder[factionid][i],
            gFactionRankName[factionid][i],
            tierName,
            (gFactionRankID[factionid][i] == FactionRank_GetTopID(factionid)) ? (" | LEADER") : (""));
        SendClientMessage(playerid, -1, line);
    }
    SendClientMessage(playerid, 0xB58CFFFF, "Default access: 50% LOW / 30% MEDIUM / 20% HIGH.");
    SendClientMessage(playerid, -1, "Permission yang diubah manual akan meng-override akses default.");
    SendClientMessage(playerid, 0xB58CFFFF, "==================================");
    SendClientMessage(playerid, -1, "/editfaction [id] rank create [nama]");
    SendClientMessage(playerid, -1, "/editfaction [id] rank rename [rankid] [nama]");
    SendClientMessage(playerid, -1, "/editfaction [id] rank order [rankid] [urutan]");
    SendClientMessage(playerid, -1, "/editfaction [id] rank delete [rankid]");
    SendClientMessage(playerid, -1, "/editfaction [id] rank permission [rankid] [key] [0/1]");
    SendClientMessage(playerid, -1, "Keys: member.invite, member.uninvite, member.setrank");
    SendClientMessage(playerid, -1, "equipment.weapon, equipment.weapon.tier2/tier3/tier4, equipment.armor, equipment.skin.tier3");
    SendClientMessage(playerid, -1, "service.seal, service.gov, service.roadblock, service.radio, service.megaphone");
    SendClientMessage(playerid, -1, "vehicle.impound, vehicle.plate.create, vehicle.brokeunit");
    SendClientMessage(playerid, -1, "service.weapon_license.issue/revoke, service.license.revoke");
    return 1;
}

stock FactionRank_Edit(playerid, factionid, const arguments[])
{
    if (!FactionRank_RequireLoaded(playerid)) return 1;
    new action[17], rankid, order, allowed, permissionKey[40], rankName[MAX_FACTION_RANK_NAME];
    if (isnull(arguments)) return FactionRank_ShowMenu(playerid, factionid);
    if (sscanf(arguments, "s[16]", action)) return FactionRank_ShowMenu(playerid, factionid);

    if (!strcmp(action, "create", true))
    {
        if (sscanf(arguments, "s[16]S()[33]", action, rankName))
            return Usage(playerid, "/editfaction [id] rank create [nama]");
        if (isnull(rankName) || strlen(rankName) >= MAX_FACTION_RANK_NAME)
            return Error(playerid, "Nama rank harus 1-32 karakter.");
        if (gFactionRankCount[factionid] >= MAX_FACTION_RANKS)
            return Error(playerid, "Faction sudah mencapai batas 32 rank.");
        new maxID, maxOrder;
        for (new i = 0; i < gFactionRankCount[factionid]; i++)
        {
            if (gFactionRankID[factionid][i] > maxID) maxID = gFactionRankID[factionid][i];
            if (gFactionRankOrder[factionid][i] > maxOrder) maxOrder = gFactionRankOrder[factionid][i];
        }
        if (maxID >= 255) return Error(playerid, "Batas rank ID (255) tercapai.");
        new query[256];
        mysql_format(g_SQL, query, sizeof(query),
            "INSERT INTO faction_ranks (faction_id, rank_id, rank_name, rank_order) VALUES (%d, %d, '%e', %d)",
            factionid, maxID + 1, rankName, maxOrder + 1);
        mysql_tquery(g_SQL, query, "FactionRank_EditDone", "iis", playerid, factionid, "create");
        return 1;
    }

    if (!strcmp(action, "rename", true))
    {
        if (sscanf(arguments, "s[16]dS()[33]", action, rankid, rankName))
            return Usage(playerid, "/editfaction [id] rank rename [rankid] [nama]");
        if (FactionRank_FindIndex(factionid, rankid) == -1)
            return Error(playerid, "Rank ID tidak ditemukan.");
        if (isnull(rankName) || strlen(rankName) >= MAX_FACTION_RANK_NAME)
            return Error(playerid, "Nama rank harus 1-32 karakter.");
        new query[256];
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE faction_ranks SET rank_name = '%e' WHERE faction_id = %d AND rank_id = %d",
            rankName, factionid, rankid);
        mysql_tquery(g_SQL, query, "FactionRank_EditDone", "iis", playerid, factionid, "rename");
        return 1;
    }

    if (!strcmp(action, "order", true))
    {
        if (sscanf(arguments, "s[16]dd", action, rankid, order))
            return Usage(playerid, "/editfaction [id] rank order [rankid] [urutan]");
        if (FactionRank_FindIndex(factionid, rankid) == -1)
            return Error(playerid, "Rank ID tidak ditemukan.");
        if (order < 1 || order > 1000)
            return Error(playerid, "Urutan rank harus 1-1000.");
        for (new i = 0; i < gFactionRankCount[factionid]; i++)
        {
            if (gFactionRankID[factionid][i] != rankid && gFactionRankOrder[factionid][i] == order)
                return Error(playerid, "Urutan tersebut sudah digunakan rank lain.");
        }
        new query[256];
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE faction_ranks SET rank_order = %d WHERE faction_id = %d AND rank_id = %d",
            order, factionid, rankid);
        mysql_tquery(g_SQL, query, "FactionRank_EditDone", "iis", playerid, factionid, "order");
        return 1;
    }

    if (!strcmp(action, "delete", true))
    {
        if (sscanf(arguments, "s[16]d", action, rankid))
            return Usage(playerid, "/editfaction [id] rank delete [rankid]");
        if (FactionRank_FindIndex(factionid, rankid) == -1)
            return Error(playerid, "Rank ID tidak ditemukan.");
        if (gFactionRankCount[factionid] <= 1)
            return Error(playerid, "Faction wajib memiliki minimal satu rank.");
        new query[384];
        mysql_format(g_SQL, query, sizeof(query),
            "DELETE FROM faction_ranks WHERE faction_id = %d AND rank_id = %d AND NOT EXISTS (SELECT 1 FROM players WHERE faction = %d AND factionrank = %d)",
            factionid, rankid, factionid, rankid);
        mysql_tquery(g_SQL, query, "FactionRank_EditDone", "iis", playerid, factionid, "delete");
        return 1;
    }

    if (!strcmp(action, "permission", true))
    {
        if (sscanf(arguments, "s[16]ds[40]d", action, rankid, permissionKey, allowed))
            return Usage(playerid, "/editfaction [id] rank permission [rankid] [key] [0/1]");
        if (FactionRank_FindIndex(factionid, rankid) == -1)
            return Error(playerid, "Rank ID tidak ditemukan.");
        if (allowed < 0 || allowed > 1)
            return Error(playerid, "Nilai permission hanya 0 atau 1.");
        new knownPermission;
        for (new i = 0; i < MAX_FACTION_PERMISSION_COUNT; i++)
            if (!strcmp(gFactionPermissionKeys[i], permissionKey, true)) knownPermission = 1;
        if (!knownPermission)
            return Error(playerid, "Permission tidak dikenal. Gunakan /editfaction [id] rank untuk melihat daftar key.");
        new query[384];
        mysql_format(g_SQL, query, sizeof(query),
            "INSERT INTO faction_rank_permissions (faction_id, rank_id, permission_key, allowed) VALUES (%d, %d, '%e', %d) ON DUPLICATE KEY UPDATE allowed = VALUES(allowed)",
            factionid, rankid, permissionKey, allowed);
        mysql_tquery(g_SQL, query, "FactionRank_EditDone", "iis", playerid, factionid, "permission");
        return 1;
    }

    return FactionRank_ShowMenu(playerid, factionid);
}

public FactionCore_IsKnown(factionid)
{
    return (factionid > 0 && factionid <= MAX_FACTION_ID && gFactionExists[factionid]);
}

public FactionCore_IsEnabled(factionid)
{
    return (FactionCore_IsKnown(factionid) && gFactionEnabled[factionid]);
}

public FactionCore_GetName(factionid, output[], size)
{
    if (FactionCore_IsKnown(factionid))
        format(output, size, "%s", gFactionName[factionid]);
    else
        format(output, size, "Unknown Faction");
    return 1;
}

stock FactionCore_IsType(factionid, const factionType[])
{
    if (!FactionCore_IsKnown(factionid)) return 0;
    return (!strcmp(gFactionType[factionid], factionType, true));
}

public FactionCore_GetType(factionid, output[], size)
{
    if (FactionCore_IsKnown(factionid))
        format(output, size, "%s", gFactionType[factionid]);
    else
        output[0] = EOS;
    return 1;
}

stock FactionCore_CanShareType(factionid, ownerFactionid)
{
    if (!FactionCore_IsEnabled(factionid) || !FactionCore_IsEnabled(ownerFactionid))
        return 0;
    if (factionid == ownerFactionid)
        return 1;
    if (FactionCore_IsType(factionid, "NONE") || FactionCore_IsType(ownerFactionid, "NONE"))
        return 0;
    return (!strcmp(gFactionType[factionid], gFactionType[ownerFactionid], true));
}

public FactionCore_PlayerIsType(playerid, const factionType[])
{
    return (FactionCore_IsEnabled(pData[playerid][pFaction]) && FactionCore_IsType(pData[playerid][pFaction], factionType));
}

stock FactionCore_ClearInvite(playerid)
{
    pData[playerid][pFacInvite] = -1;
    pData[playerid][pFacOffer] = -1;
    pData[playerid][pFacOfferRegID] = 0;
    pData[playerid][pFacInviteExpire] = 0;
    return 1;
}

stock FactionCore_ClearOffersByPlayer(playerid)
{
    new inviterRegID = pData[playerid][pID];
    foreach (new targetid : Player)
    {
        if (targetid == playerid) continue;
        if (pData[targetid][pFacOffer] == playerid &&
            pData[targetid][pFacOfferRegID] == inviterRegID)
        {
            FactionCore_ClearInvite(targetid);
            Error(targetid, "Undangan faction dibatalkan karena pengundang terputus.");
        }
    }
    return 1;
}

stock FactionCore_Load()
{
    gFactionCoreLoaded = false;
    mysql_tquery(g_SQL,
        "SELECT `faction_id`, `faction_name`, `faction_type`, `faction_color`, `enabled` FROM `factions` ORDER BY `faction_id` ASC",
        "FactionCore_OnLoaded");
    return 1;
}

function FactionCore_OnLoaded()
{
    new rows = cache_num_rows();
    for (new factionid = 0; factionid <= MAX_FACTION_ID; factionid++)
    {
        gFactionExists[factionid] = false;
        gFactionEnabled[factionid] = false;
        gFactionName[factionid][0] = EOS;
        gFactionType[factionid][0] = EOS;
        gFactionColor[factionid] = 0xFFFFFF;
    }

    for (new row = 0; row < rows; row++)
    {
        new factionid, enabled, factionColor, factionName[MAX_FACTION_NAME], factionType[17];
        cache_get_value_name_int(row, "faction_id", factionid);
        cache_get_value_name_int(row, "enabled", enabled);
        cache_get_value_name_int(row, "faction_color", factionColor);
        cache_get_value_name(row, "faction_name", factionName, sizeof(factionName));

        if (factionid < 1 || factionid > MAX_FACTION_ID)
            continue;

        
        cache_get_value_name(row, "faction_type", factionType, sizeof(factionType));
        gFactionExists[factionid] = true;
        gFactionEnabled[factionid] = (enabled != 0);
        format(gFactionName[factionid], MAX_FACTION_NAME, "%s", factionName);
        format(gFactionType[factionid], 17, "%s", factionType);
        gFactionColor[factionid] = factionColor & 0xFFFFFF;
    }

    if (!rows)
        print("[Faction Core] WARNING: table factions is empty; admins can create the first faction.");

    gFactionCoreLoaded = true;
    for (new playerid = 0; playerid < MAX_PLAYERS; playerid++)
    {
        if (IsPlayerConnected(playerid) && pData[playerid][IsLoggedIn])
            SetFactionColor(playerid);
    }
    FactionRank_Load();
    foreach (new lid : Lockers)
        Locker_Refresh(lid);
    FactionVeh_RefreshAll();
    printf("[Faction Core] Loaded %d faction identities.", rows);
    return 1;
}

stock FactionCore_RequireLoaded(playerid)
{
    if (!gFactionCoreLoaded)
    {
        Error(playerid, "Faction Core belum selesai memuat data atau tabel factions kosong.");
        return 0;
    }
    return 1;
}

stock FactionCore_CanManageRanks(playerid)
{
    return FactionRank_HasPermission(playerid, "member.setrank");
}

stock FactionCore_CanManageMembers(playerid)
{
    return (pData[playerid][pOnDuty] != 0 &&
        FactionRank_HasPermission(playerid, "member.invite"));
}

stock FactionCore_IsFactionLeader(playerid)
{
    return FactionRank_IsLeader(playerid);
}

stock FactionCore_AcceptInvite(playerid)
{
    if (!FactionCore_RequireLoaded(playerid)) return 1;

    new inviterid = pData[playerid][pFacOffer];
    new factionid = pData[playerid][pFacInvite];

    if (inviterid < 0 || inviterid >= MAX_PLAYERS ||
        !IsPlayerConnected(inviterid) ||
        pData[playerid][pFacOfferRegID] == 0 ||
        pData[inviterid][pID] != pData[playerid][pFacOfferRegID] ||
        factionid <= 0 ||
        pData[playerid][pFacInviteExpire] <= gettime() ||
        pData[playerid][pFaction] != 0 ||
        pData[playerid][pFamily] != -1 ||
        pData[inviterid][pFaction] != factionid ||
        !FactionCore_CanManageMembers(inviterid) ||
        !FactionCore_IsEnabled(factionid))
    {
        FactionCore_ClearInvite(playerid);
        Error(playerid, "Undangan faction tidak valid, kedaluwarsa, atau pengundang tidak lagi berwenang.");
        return 1;
    }

    new initialRankID = FactionRank_GetLowestID(factionid);
    if (initialRankID <= 0)
    {
        FactionCore_ClearInvite(playerid);
        Error(playerid, "Faction belum memiliki konfigurasi rank. Hubungi administrator.");
        return 1;
    }

    pData[playerid][pFaction] = factionid;
    pData[playerid][pFactionRank] = initialRankID;
    pData[playerid][pOnDuty] = 0;

    new inviterName[MAX_PLAYER_NAME];
    format(inviterName, sizeof(inviterName), "%s", pData[inviterid][pName]);
    FactionCore_ClearInvite(playerid);

    UpdatePlayerData(playerid);
    SetFactionColor(playerid);
    Info(playerid, "Anda menerima undangan faction dari %s.", inviterName);
    Info(inviterid, "%s menerima undangan faction Anda.", pData[playerid][pName]);
    return 1;
}

stock FactionCore_DenyInvite(playerid)
{
    new inviterid = pData[playerid][pFacOffer];
    if (inviterid >= 0 && inviterid < MAX_PLAYERS &&
        IsPlayerConnected(inviterid) &&
        pData[playerid][pFacOfferRegID] != 0 &&
        pData[inviterid][pID] == pData[playerid][pFacOfferRegID] &&
        pData[playerid][pFacInvite] > 0 &&
        pData[playerid][pFacInviteExpire] > gettime())
    {
        Info(inviterid, "%s menolak undangan faction Anda.", pData[playerid][pName]);
        Info(playerid, "Anda menolak undangan faction.");
    }
    else
    {
        Error(playerid, "Tidak ada undangan faction yang valid.");
    }
    FactionCore_ClearInvite(playerid);
    return 1;
}

stock FactionCore_IsValidCreateType(const factionType[])
{
    return (!strcmp(factionType, "PD", true) ||
        !strcmp(factionType, "MD", true) ||
        !strcmp(factionType, "SAGS", true) ||
        !strcmp(factionType, "SANA", true) ||
        !strcmp(factionType, "SACF", true) ||
        !strcmp(factionType, "SAPD", true) ||
        !strcmp(factionType, "SAMD", true) ||
        !strcmp(factionType, "NONE", true));
}

CMD:createfaction(playerid, params[])
{
    if (pData[playerid][pAdmin] < 5)
        return PermissionError(playerid);
    if (!FactionCore_RequireLoaded(playerid))
        return 1;
    if (gFactionCreatePending)
        return Error(playerid, "Sedang ada proses pembuatan faction. Tunggu sampai selesai.");

    new firstToken[17], remainder[MAX_FACTION_NAME], factionType[17], factionName[MAX_FACTION_NAME];
    if (sscanf(params, "s[17]S()[65]", firstToken, remainder))
        return Usage(playerid, "/createfaction [type] [nama] atau /createfaction [nama] (type kosong = NONE)");

    if (FactionCore_IsValidCreateType(firstToken))
    {
        if (!strlen(remainder))
            return Usage(playerid, "/createfaction [type] [nama]");
        format(factionType, sizeof(factionType), "%s", firstToken);
        format(factionName, sizeof(factionName), "%s", remainder);
    }
    else
    {
        format(factionType, sizeof(factionType), "NONE");
        format(factionName, sizeof(factionName), "%s", params);
    }

    if (strlen(factionName) < 1 || strlen(factionName) > 64)
        return Error(playerid, "Nama faction wajib diisi dan maksimal 64 karakter.");

    for (new i = 0; factionType[i]; i++)
        factionType[i] = toupper(factionType[i]);
    if (!strcmp(factionType, "PD", true))
        format(factionType, sizeof(factionType), "SAPD");
    else if (!strcmp(factionType, "MD", true))
        format(factionType, sizeof(factionType), "SAMD");

    gFactionCreatePending = true;
    mysql_tquery(g_SQL,
        "SELECT COALESCE(MAX(faction_id), 0) + 1 AS next_id FROM factions",
        "FactionCore_CreateCheck", "iss", playerid, factionType, factionName);
    return 1;
}

function FactionCore_CreateCheck(playerid, const factionType[], const factionName[])
{
    if (!IsPlayerConnected(playerid) || !pData[playerid][IsLoggedIn] ||
        pData[playerid][pAdmin] < 5)
    {
        gFactionCreatePending = false;
        return 1;
    }

    new factionid;
    if (!cache_num_rows())
    {
        gFactionCreatePending = false;
        Error(playerid, "Gagal menentukan ID faction baru.");
        return 1;
    }
    cache_get_value_name_int(0, "next_id", factionid);
    if (factionid < 1 || factionid > MAX_FACTION_ID)
    {
        gFactionCreatePending = false;
        Error(playerid, "Batas ID faction tercapai (1-255).");
        return 1;
    }

    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO `factions` (`faction_id`, `faction_name`, `faction_type`, `enabled`) VALUES (%d, '%e', '%e', 1)",
        factionid, factionName, factionType);
    mysql_tquery(g_SQL, query, "FactionCore_CreateDone", "iiss", playerid, factionid, factionType, factionName);
    return 1;
}

function FactionCore_CreateDone(playerid, factionid, const factionType[], const factionName[])
{
    gFactionCreatePending = false;
    if (!IsPlayerConnected(playerid)) return 1;
    if (cache_affected_rows() < 1)
    {
        Error(playerid, "Faction gagal dibuat. Periksa log MySQL.");
        return 1;
    }
    FactionRank_CreateDefaults(factionid);
    FactionCore_Load();
    Servers(playerid, "Faction %s (type %s) berhasil dibuat dengan ID %d.", factionName, factionType, factionid);
    return 1;
}

function FactionCore_EditTypeDone(playerid, factionid, const factionType[])
{
    if (cache_affected_rows() < 1)
    {
        if (IsPlayerConnected(playerid))
            Error(playerid, "Type faction gagal disimpan atau tidak berubah. Periksa database.");
        return 1;
    }
    format(gFactionType[factionid], 17, "%s", factionType);
    for (new lid = 0; lid < MAX_LOCKERS; lid++)
    {
        if (Iter_Contains(Lockers, lid) && lData[lid][lType] == factionid)
            Locker_Refresh(lid);
    }
    FactionVeh_RefreshType(factionid);
    if (IsPlayerConnected(playerid))
        Servers(playerid, "Faction %s sekarang menggunakan type %s. Akses command dan point mengikuti type baru.", gFactionName[factionid], factionType);
    return 1;
}

stock FactionCore_EditType(playerid, factionid, const requestedType[])
{
    if (!FactionCore_RequireLoaded(playerid)) return 1;
    if (!FactionCore_IsKnown(factionid))
        return Error(playerid, "Faction ID tidak ditemukan.");

    new factionType[17];
    format(factionType, sizeof(factionType), "%s", requestedType);
    for (new i = 0; factionType[i]; i++)
        factionType[i] = toupper(factionType[i]);

    if (!strcmp(factionType, "PD", true))
        format(factionType, sizeof(factionType), "SAPD");
    else if (!strcmp(factionType, "MD", true))
        format(factionType, sizeof(factionType), "SAMD");

    if (strcmp(factionType, "SAPD", true) &&
        strcmp(factionType, "SAGS", true) &&
        strcmp(factionType, "SAMD", true) &&
        strcmp(factionType, "SANA", true) &&
        strcmp(factionType, "SACF", true) &&
        strcmp(factionType, "NONE", true))
        return Error(playerid, "Type tidak dikenal. Gunakan SAPD, SAGS, SAMD, SANA, SACF, atau NONE.");

    if (!strcmp(gFactionType[factionid], factionType, true))
        return Error(playerid, "Faction sudah menggunakan type tersebut.");

    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE factions SET faction_type = '%e' WHERE faction_id = %d",
        factionType, factionid);
    mysql_tquery(g_SQL, query, "FactionCore_EditTypeDone", "iis", playerid, factionid, factionType);
    return 1;
}

stock FactionCore_EditName(playerid, factionid, const requestedName[])
{
    if (!FactionCore_RequireLoaded(playerid)) return 1;
    if (!FactionCore_IsKnown(factionid))
        return Error(playerid, "Faction ID tidak ditemukan.");

    new nameLength = strlen(requestedName);
    if (nameLength < 1)
        return Error(playerid, "Nama faction tidak boleh kosong.");
    if (nameLength > 64)
        return Error(playerid, "Nama faction maksimal 64 karakter.");

    new hasVisibleCharacter = 0;
    for (new i = 0; i < nameLength; i++)
    {
        if (requestedName[i] != ' ')
        {
            hasVisibleCharacter = 1;
            break;
        }
    }
    if (!hasVisibleCharacter)
        return Error(playerid, "Nama faction tidak boleh hanya berisi spasi.");

    if (!strcmp(gFactionName[factionid], requestedName, false))
        return Error(playerid, "Faction sudah menggunakan nama tersebut.");

    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE factions SET faction_name = '%e' WHERE faction_id = %d",
        requestedName, factionid);
    mysql_tquery(g_SQL, query, "FactionCore_EditDone", "iis", playerid, factionid, requestedName);
    return 1;
}

function FactionCore_EditDone(playerid, factionid, const factionName[])
{
    if (cache_affected_rows() < 1)
    {
        if (IsPlayerConnected(playerid))
            Error(playerid, "Nama faction gagal disimpan. Periksa database dan log MySQL.");
        return 1;
    }

    if (factionid < 1 || factionid > MAX_FACTION_ID || !gFactionExists[factionid])
        return 1;

    format(gFactionName[factionid], MAX_FACTION_NAME, "%s", factionName);
    if (IsPlayerConnected(playerid))
        Servers(playerid, "Nama faction berhasil diubah menjadi %s.", factionName);
    return 1;
}

stock FactionCore_HexDigit(value)
{
    if (value >= '0' && value <= '9') return value - '0';
    if (value >= 'a' && value <= 'f') return value - 'a' + 10;
    if (value >= 'A' && value <= 'F') return value - 'A' + 10;
    return -1;
}

stock FactionCore_ParseColor(const requestedColor[], &color)
{
    if (strlen(requestedColor) != 8 ||
        requestedColor[0] != '{' || requestedColor[7] != '}')
        return 0;

    new parsedColor = 0;
    for (new i = 1; i <= 6; i++)
    {
        new digit = FactionCore_HexDigit(requestedColor[i]);
        if (digit < 0) return 0;
        parsedColor = (parsedColor << 4) | digit;
    }

    color = parsedColor;
    return 1;
}

function FactionCore_EditColorDone(playerid, factionid, color)
{
    if (cache_affected_rows() < 1)
    {
        if (IsPlayerConnected(playerid))
            Error(playerid, "Warna faction gagal disimpan atau tidak berubah. Periksa database.");
        return 1;
    }

    if (factionid < 1 || factionid > MAX_FACTION_ID || !gFactionExists[factionid])
        return 1;

    gFactionColor[factionid] = color & 0xFFFFFF;

    for (new targetid = 0; targetid < MAX_PLAYERS; targetid++)
    {
        if (IsPlayerConnected(targetid) && pData[targetid][pFaction] == factionid)
            SetFactionColor(targetid);
    }

    if (IsPlayerConnected(playerid))
        Servers(playerid, "Warna faction %s berhasil diubah menjadi {%06x}.", gFactionName[factionid], gFactionColor[factionid]);
    return 1;
}

stock FactionCore_EditColor(playerid, factionid, const requestedColor[])
{
    if (!FactionCore_RequireLoaded(playerid)) return 1;
    if (!FactionCore_IsKnown(factionid))
        return Error(playerid, "Faction ID tidak ditemukan.");

    new color;
    if (!FactionCore_ParseColor(requestedColor, color))
        return Error(playerid, "Format warna harus tepat {RRGGBB}, contoh {ffffff}.");

    if (gFactionColor[factionid] == color)
        return Error(playerid, "Faction sudah menggunakan warna tersebut.");

    new query[160];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE factions SET faction_color = %d WHERE faction_id = %d",
        color, factionid);
    mysql_tquery(g_SQL, query, "FactionCore_EditColorDone", "iii", playerid, factionid, color);
    return 1;
}