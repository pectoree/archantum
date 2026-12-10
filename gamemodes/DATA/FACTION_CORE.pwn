//----------[ Faction Core ]----------
// Dynamic faction identity and membership foundation.
// This module intentionally does not migrate or control legacy lockers,
// payroll, vehicles, radio, or organization-specific features.

#define MAX_FACTION_NAME 65
#define FACTION_INVITE_SECONDS 120

new bool:gFactionCoreLoaded;
new bool:gFactionExists[MAX_FACTION_ID + 1];
new bool:gFactionEnabled[MAX_FACTION_ID + 1];
new gFactionName[MAX_FACTION_ID + 1][MAX_FACTION_NAME];
new gFactionType[MAX_FACTION_ID + 1][17];
new bool:gFactionCreatePending;

stock FactionCore_IsKnown(factionid)
{
    return (factionid > 0 && factionid <= MAX_FACTION_ID && gFactionExists[factionid]);
}

stock FactionCore_IsEnabled(factionid)
{
    return (FactionCore_IsKnown(factionid) && gFactionEnabled[factionid]);
}

stock FactionCore_GetName(factionid, output[], size)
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

stock FactionCore_GetType(factionid, output[], size)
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

stock FactionCore_PlayerIsType(playerid, const factionType[])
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
    new factionid = pData[playerid][pFaction];
    if (!FactionCore_IsEnabled(factionid)) return 0;
    if (pData[playerid][pFactionRank] < 5 || pData[playerid][pFactionRank] > 6) return 0;
    if (pData[playerid][pFactionRank] == 6 && pData[playerid][pFactionLead] != factionid) return 0;
    return 1;
}

stock FactionCore_CanManageMembers(playerid)
{
    if (!FactionCore_CanManageRanks(playerid)) return 0;
    return (pData[playerid][pOnDuty] != 0);
}

stock FactionCore_IsFactionLeader(playerid)
{
    new factionid = pData[playerid][pFaction];
    return (FactionCore_IsEnabled(factionid) &&
        pData[playerid][pFactionLead] == factionid &&
        pData[playerid][pFactionRank] == 6);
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

    pData[playerid][pFaction] = factionid;
    pData[playerid][pFactionRank] = 1;
    pData[playerid][pFactionLead] = 0;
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

function FactionCore_CreateCheck(playerid, const factionType[], const factionName[])
{
    if (!IsPlayerConnected(playerid) || !pData[playerid][IsLoggedIn])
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
        Servers(playerid, "Faction ID %d sekarang menggunakan type %s. Akses command dan point mengikuti type baru.", factionid, factionType);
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

function FactionCore_EditDone(playerid, factionid, const factionName[])
{
    if (!IsPlayerConnected(playerid)) return 1;
    if (cache_affected_rows() < 1)
    {
        Error(playerid, "Faction tidak ditemukan atau nama tidak berubah.");
        return 1;
    }
    FactionCore_Load();
    Servers(playerid, "Nama faction ID %d diubah menjadi %s.", factionid, factionName);
    return 1;
}

stock FactionCore_HexDigit(value)
{
    if (value >= '0' && value <= '9') return value - '0';
    if (value >= 'a' && value <= 'f') return value - 'a' + 10;
    if (value >= 'A' && value <= 'F') return value - 'A' + 10;
    return -1;
}

stock FactionCore_ParseColor(const colorText[], &color)
{
    if (strlen(colorText) != 8 || colorText[0] != '{' || colorText[7] != '}')
        return 0;

    color = 0;
    for (new i = 1; i <= 6; i++)
    {
        new digit = FactionCore_HexDigit(colorText[i]);
        if (digit == -1) return 0;
        color = (color << 4) | digit;
    }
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

    gFactionColor[factionid] = color;
    foreach (new targetid : Player)
    {
        if (pData[targetid][pFaction] == factionid)
            SetFactionColor(targetid);
    }

    if (IsPlayerConnected(playerid))
        Servers(playerid, "Warna faction ID %d berhasil diubah menjadi {%06x}.", factionid, color);
    return 1;
}

stock FactionCore_EditColor(playerid, factionid, const colorText[])
{
    if (!FactionCore_RequireLoaded(playerid)) return 1;
    if (!FactionCore_IsKnown(factionid))
        return Error(playerid, "Faction ID tidak ditemukan.");

    new color;
    if (!FactionCore_ParseColor(colorText, color))
        return Error(playerid, "Format warna salah. Gunakan format {RRGGBB}, contoh {ffffff}.");

    if (gFactionColor[factionid] == color)
        return Error(playerid, "Warna faction sudah sesuai.");

    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE `factions` SET `faction_color` = %d WHERE `faction_id` = %d",
        color, factionid);
    mysql_tquery(g_SQL, query, "FactionCore_EditColorDone", "iii", playerid, factionid, color);
    return 1;
}

function FactionCore_EditNameCheck(playerid, factionid, const factionName[])
{
    if (!IsPlayerConnected(playerid) || !pData[playerid][IsLoggedIn]) return 1;
    if (pData[playerid][pAdmin] < 4) return 1;

    if (cache_num_rows() > 0)
        return Error(playerid, "Nama faction tersebut sudah digunakan.");

    new query[512];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE `factions` SET `faction_name` = '%e' WHERE `faction_id` = %d",
        factionName, factionid);
    mysql_tquery(g_SQL, query, "FactionCore_EditDone", "iis", playerid, factionid, factionName);
    return 1;
}

stock FactionCore_EditName(playerid, factionid, const factionName[])
{
    if (!FactionCore_RequireLoaded(playerid)) return 1;
    if (!FactionCore_IsKnown(factionid))
        return Error(playerid, "Faction ID tidak ditemukan.");
    if (isnull(factionName) || strlen(factionName) > 64)
        return Error(playerid, "Nama faction harus berisi 1-64 karakter.");
    if (!strcmp(gFactionName[factionid], factionName, false))
        return Error(playerid, "Nama faction sudah sesuai.");

    new query[512];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT `faction_id` FROM `factions` WHERE `faction_name` = '%e' AND `faction_id` <> %d LIMIT 1",
        factionName, factionid);
    mysql_tquery(g_SQL, query, "FactionCore_EditNameCheck", "iis", playerid, factionid, factionName);
    return 1;
}

function FactionCore_ToggleDone(playerid, factionid, enabled)
{
    if (!IsPlayerConnected(playerid)) return 1;
    if (cache_affected_rows() < 1)
    {
        Error(playerid, "Faction tidak ditemukan atau statusnya sudah sesuai.");
        return 1;
    }
    FactionCore_Load();
    if (enabled)
        Servers(playerid, "Faction ID %d diaktifkan kembali.", factionid);
    else
        Servers(playerid, "Faction ID %d dinonaktifkan. Data anggota tetap dipertahankan.", factionid);
    return 1;
}

stock FactionCore_ShowTypes(playerid)
{
    SendClientMessage(playerid, 0xB58CFFFF, "========== FACTION TYPE TERSEDIA ==========");
    SendClientMessage(playerid, -1, "SAPD (alias PD) - San Andreas Police Department");
    SendClientMessage(playerid, -1, "SAGS - San Andreas Government Services");
    SendClientMessage(playerid, -1, "SAMD (alias MD) - San Andreas Medical Department");
    SendClientMessage(playerid, -1, "SANA - San Andreas News Agency");
    SendClientMessage(playerid, -1, "SACF - San Andreas Cafe Food");
    SendClientMessage(playerid, -1, "NONE - Faction umum tanpa fitur organisasi khusus");
    SendClientMessage(playerid, 0xB58CFFFF, "==========================================");
    SendClientMessage(playerid, -1, "Gunakan: /createfaction [type] [nama faction]");
    return 1;
}

CMD:createfaction(playerid, params[])
{
    if (pData[playerid][pAdmin] < 4)
        return PermissionError(playerid);
    if (!FactionCore_RequireLoaded(playerid)) return 1;
    if (gFactionCreatePending)
        return Error(playerid, "Sedang ada proses pembuatan faction lain.");

    new factionType[17], factionName[MAX_FACTION_NAME];
    if (sscanf(params, "s[16]S()[65]", factionType, factionName))
        return FactionCore_ShowTypes(playerid);

    if (isnull(factionName) || strlen(factionName) > 64)
        return Error(playerid, "Nama faction harus berisi 1-64 karakter.");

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
    {
        Error(playerid, "Type faction tidak dikenal.");
        return FactionCore_ShowTypes(playerid);
    }

    gFactionCreatePending = true;
    mysql_tquery(g_SQL,
        "SELECT COALESCE(MAX(`faction_id`), 0) + 1 AS `next_id` FROM `factions`",
        "FactionCore_CreateCheck", "iss", playerid, factionType, factionName);
    return 1;
}

CMD:editfaction(playerid, params[])
{
    if (pData[playerid][pAdmin] < 4)
        return PermissionError(playerid);
    if (!FactionCore_RequireLoaded(playerid)) return 1;

    new factionid, editType[17], next[65];
    if (sscanf(params, "ds[16]S()[65]", factionid, editType, next))
        return Usage(playerid, "/editfaction [idf] [type] [next]");
    if (!FactionCore_IsKnown(factionid))
        return Error(playerid, "Faction ID tidak ditemukan.");

    if (!strcmp(editType, "name", true))
        return FactionCore_EditName(playerid, factionid, next);
    if (!strcmp(editType, "color", true))
        return FactionCore_EditColor(playerid, factionid, next);
    if (!strcmp(editType, "type", true))
        return FactionCore_EditType(playerid, factionid, next);

    return Error(playerid, "Type belum tersedia. Untuk tahap ini gunakan: name, color, type.");
}

function FactionCore_DeleteDone(playerid, factionid)
{
    if (!IsPlayerConnected(playerid)) return 1;
    if (cache_affected_rows() < 1)
        return Error(playerid, "Faction tidak ditemukan atau masih memiliki anggota.");
    FactionCore_Load();
    Servers(playerid, "Faction ID %d berhasil dihapus permanen.", factionid);
    return 1;
}

CMD:deletefaction(playerid, params[])
{
    if (pData[playerid][pAdmin] < 4)
        return PermissionError(playerid);
    if (!FactionCore_RequireLoaded(playerid)) return 1;

    new factionid, query[256];
    if (sscanf(params, "d", factionid))
        return Usage(playerid, "/deletefaction [factionid]");
    if (!FactionCore_IsKnown(factionid))
        return Error(playerid, "Faction ID tidak ditemukan.");
    if (factionid <= 5)
        return Error(playerid, "Faction legacy ID 1-5 tidak dapat dihapus karena masih terikat fitur organisasi lama.");

    mysql_format(g_SQL, query, sizeof(query),
        "DELETE FROM `factions` WHERE `faction_id` = %d AND NOT EXISTS (SELECT 1 FROM `players` WHERE `faction` = %d)",
        factionid, factionid);
    mysql_tquery(g_SQL, query, "FactionCore_DeleteDone", "ii", playerid, factionid);
    return 1;
}

CMD:disablefaction(playerid, params[])
{
    if (pData[playerid][pAdmin] < 4)
        return PermissionError(playerid);
    if (!FactionCore_RequireLoaded(playerid)) return 1;

    new factionid, query[160];
    if (sscanf(params, "d", factionid))
        return Usage(playerid, "/disablefaction [factionid]");
    if (!FactionCore_IsKnown(factionid))
        return Error(playerid, "Faction ID tidak ditemukan.");
    if (factionid <= 5)
        return Error(playerid, "Faction legacy ID 1-5 tidak dapat dinonaktifkan karena masih dipakai fitur organisasi lama.");

    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE `factions` SET `enabled` = 0 WHERE `faction_id` = %d AND `enabled` = 1",
        factionid);
    mysql_tquery(g_SQL, query, "FactionCore_ToggleDone", "iii", playerid, factionid, 0);
    return 1;
}

CMD:enablefaction(playerid, params[])
{
    if (pData[playerid][pAdmin] < 4)
        return PermissionError(playerid);
    if (!FactionCore_RequireLoaded(playerid)) return 1;

    new factionid, query[160];
    if (sscanf(params, "d", factionid))
        return Usage(playerid, "/enablefaction [factionid]");
    if (!FactionCore_IsKnown(factionid))
        return Error(playerid, "Faction ID tidak ditemukan.");

    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE `factions` SET `enabled` = 1 WHERE `faction_id` = %d AND `enabled` = 0",
        factionid);
    mysql_tquery(g_SQL, query, "FactionCore_ToggleDone", "iii", playerid, factionid, 1);
    return 1;
}

CMD:desablefaction(playerid, params[])
{
    return callcmd::disablefaction(playerid, params);
}

CMD:factionlist(playerid, params[])
{
    if (pData[playerid][pAdmin] < 4)
        return PermissionError(playerid);
    if (!FactionCore_RequireLoaded(playerid)) return 1;

    new list[4096], line[160], status[16], count;
    format(list, sizeof(list), "ID\tType\tFaction\tStatus\n");
    for (new factionid = 1; factionid <= MAX_FACTION_ID; factionid++)
    {
        if (!FactionCore_IsKnown(factionid)) continue;
        if (gFactionEnabled[factionid])
            format(status, sizeof(status), "Enabled");
        else
            format(status, sizeof(status), "Disabled");
        format(line, sizeof(line), "%d\t%s\t%s\t%s\n", factionid,
            gFactionType[factionid], gFactionName[factionid], status);
        strcat(list, line, sizeof(list));
        count++;
    }
    if (!count)
        return Error(playerid, "Belum ada faction yang terdaftar.");
    ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS,
        "Faction Core - Registered Factions", list, "Close", "");
    return 1;
}
