//----------[ Faction Point Manager ]----------
// Canonical administration layer for faction_points.
// Legacy Locker/Garage rows are kept linked through legacy_table/legacy_id.
// Gameplay adapters are integrated separately; this module does not delete legacy data.

#define DIALOG_FACTION_POINT_MAIN       31200
#define DIALOG_FACTION_POINT_TYPE       31201
#define DIALOG_FACTION_POINT_NAME       31202
#define DIALOG_FACTION_POINT_DETAIL     31203
#define DIALOG_FACTION_POINT_RENAME     31204
#define DIALOG_FACTION_POINT_RANK       31205
#define DIALOG_FACTION_POINT_DELETE     31206
#define MAX_FACTION_POINT_LIST           100

new gFactionPointListID[MAX_PLAYERS][MAX_FACTION_POINT_LIST];
new gFactionPointListCount[MAX_PLAYERS];

stock FactionPoint_ShowList(playerid, factionid)
{
    if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
    if (!FactionCore_RequireLoaded(playerid)) return 1;
    if (!FactionCore_IsKnown(factionid)) return Error(playerid, "Faction tidak ditemukan.");

    SetPVarInt(playerid, "FactionPointFaction", factionid);
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT point_id, point_type, point_name, enabled FROM faction_points WHERE faction_id = %d ORDER BY point_id ASC LIMIT %d",
        factionid, MAX_FACTION_POINT_LIST);
    mysql_tquery(g_SQL, query, "FactionPoint_ListLoaded", "ii", playerid, factionid);
    return 1;
}

function FactionPoint_ListLoaded(playerid, factionid)
{
    if (!IsPlayerConnected(playerid) || pData[playerid][pAdmin] < 4 ||
        GetPVarInt(playerid, "FactionPointFaction") != factionid) return 1;

    new rows = cache_num_rows();
    new list[4096], line[192], factionName[MAX_FACTION_NAME];
    gFactionPointListCount[playerid] = 0;
    FactionCore_GetName(factionid, factionName, sizeof(factionName));
    format(list, sizeof(list), "Point Name\tType\tStatus\tID\n");

    for (new row; row < rows && row < MAX_FACTION_POINT_LIST; row++)
    {
        new pointid, enabled, pointType[33], pointName[81];
        cache_get_value_name_int(row, "point_id", pointid);
        cache_get_value_name_int(row, "enabled", enabled);
        cache_get_value_name(row, "point_type", pointType, sizeof(pointType));
        cache_get_value_name(row, "point_name", pointName, sizeof(pointName));
        gFactionPointListID[playerid][gFactionPointListCount[playerid]++] = pointid;
        format(line, sizeof(line), "%s\t%s\t%s\t%llu\n",
            pointName, pointType, enabled ? ("ON") : ("OFF"), pointid);
        strcat(list, line, sizeof(list));
    }
    strcat(list, "Create New Point\t-\t-\t-", sizeof(list));

    new title[96];
    format(title, sizeof(title), "%s - Point Manager", factionName);
    ShowPlayerDialog(playerid, DIALOG_FACTION_POINT_MAIN, DIALOG_STYLE_TABLIST_HEADERS,
        title, list, "Select", "Close");
    return 1;
}

stock FactionPoint_ShowTypeMenu(playerid)
{
    ShowPlayerDialog(playerid, DIALOG_FACTION_POINT_TYPE, DIALOG_STYLE_LIST,
        "Create Faction Point",
        "Locker\nLocker Management\nGudang Component\nGarage / Vehicle Take\nMDC\nLicence Truck dan Lumber\nGudang Medic\nIklan\nTake Job\nTake Menu Government\nBank / Management\nBroke Unit\nOther",
        "Next", "Back");
    return 1;
}

stock FactionPoint_BeginCreate(playerid, pointType[])
{
    new Float:x, Float:y, Float:z, Float:a;
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);
    SetPVarFloat(playerid, "FactionPointX", x);
    SetPVarFloat(playerid, "FactionPointY", y);
    SetPVarFloat(playerid, "FactionPointZ", z);
    SetPVarFloat(playerid, "FactionPointA", a);
    SetPVarInt(playerid, "FactionPointVW", GetPlayerVirtualWorld(playerid));
    SetPVarInt(playerid, "FactionPointInterior", GetPlayerInterior(playerid));
    SetPVarString(playerid, "FactionPointType", pointType);
    ShowPlayerDialog(playerid, DIALOG_FACTION_POINT_NAME, DIALOG_STYLE_INPUT,
        "Point Name", "Masukkan nama Point (maksimal 80 karakter):", "Create", "Cancel");
    return 1;
}

function FactionPoint_CreateDone(playerid, factionid, const pointType[], const pointName[])
{
    if (cache_affected_rows() < 1)
    {
        if (IsPlayerConnected(playerid)) Error(playerid, "Point gagal dibuat. Periksa log MySQL.");
        return 1;
    }
    new pointid = cache_insert_id();
    if (IsPlayerConnected(playerid))
        Servers(playerid, "Point %s (%s) berhasil dibuat untuk faction %s [ID %d].",
            pointName, pointType, gFactionName[factionid], pointid);
    if (IsPlayerConnected(playerid)) FactionPoint_ShowList(playerid, factionid);
    return 1;
}

stock FactionPoint_Create(playerid, const pointName[])
{
    new factionid = GetPVarInt(playerid, "FactionPointFaction");
    if (pData[playerid][pAdmin] < 4 || !FactionCore_IsKnown(factionid))
        return PermissionError(playerid);
    if (!strlen(pointName) || strlen(pointName) > 80)
        return Error(playerid, "Nama Point harus 1-80 karakter.");

    new pointType[33], query[768];
    GetPVarString(playerid, "FactionPointType", pointType, sizeof(pointType));
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO faction_points (faction_id, point_type, point_name, pos_x, pos_y, pos_z, pos_a, virtual_world, interior, min_rank, enabled) VALUES (%d, '%e', '%e', %f, %f, %f, %f, %d, %d, 0, 1)",
        factionid, pointType, pointName,
        GetPVarFloat(playerid, "FactionPointX"),
        GetPVarFloat(playerid, "FactionPointY"),
        GetPVarFloat(playerid, "FactionPointZ"),
        GetPVarFloat(playerid, "FactionPointA"),
        GetPVarInt(playerid, "FactionPointVW"),
        GetPVarInt(playerid, "FactionPointInterior"));
    mysql_tquery(g_SQL, query, "FactionPoint_CreateDone", "i ss", playerid, factionid, pointType, pointName);
    return 1;
}

stock FactionPoint_ShowDetail(playerid, pointid)
{
    new factionid = GetPVarInt(playerid, "FactionPointFaction");
    if (!FactionCore_IsKnown(factionid)) return 1;
    SetPVarInt(playerid, "FactionPointSelected", pointid);
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT point_id, point_type, point_name, min_rank, enabled, legacy_table FROM faction_points WHERE point_id = %d AND faction_id = %d LIMIT 1",
        pointid, factionid);
    mysql_tquery(g_SQL, query, "FactionPoint_DetailLoaded", "iii", playerid, factionid, pointid);
    return 1;
}

function FactionPoint_DetailLoaded(playerid, factionid, pointid)
{
    if (!IsPlayerConnected(playerid) || pData[playerid][pAdmin] < 4 ||
        GetPVarInt(playerid, "FactionPointFaction") != factionid ||
        GetPVarInt(playerid, "FactionPointSelected") != pointid) return 1;
    if (!cache_num_rows()) return Error(playerid, "Point tidak ditemukan atau bukan milik faction ini.");

    new pointType[33], pointName[81], legacyTable[33], rankid, enabled;
    cache_get_value_name(0, "point_type", pointType, sizeof(pointType));
    cache_get_value_name(0, "point_name", pointName, sizeof(pointName));
    cache_get_value_name(0, "legacy_table", legacyTable, sizeof(legacyTable));
    cache_get_value_name_int(0, "min_rank", rankid);
    cache_get_value_name_int(0, "enabled", enabled);

    new body[512], title[128];
    format(title, sizeof(title), "%s", pointName);
    format(body, sizeof(body),
        "Type: %s\nStatus: %s\nMinimum Rank ID: %d\nLegacy Link: %s\n\nRename\nSet Location\nSet Minimum Rank\nEnable / Disable\nDelete",
        pointType, enabled ? ("Enabled") : ("Disabled"), rankid,
        legacyTable[0] ? legacyTable : ("None"));
    ShowPlayerDialog(playerid, DIALOG_FACTION_POINT_DETAIL, DIALOG_STYLE_LIST,
        title, "Rename\nSet Location\nSet Minimum Rank\nEnable / Disable\nDelete", "Select", "Back");
    return 1;
}

function FactionPoint_EditDone(playerid, factionid, pointid, const action[])
{
    if (cache_affected_rows() < 1)
    {
        if (IsPlayerConnected(playerid)) Error(playerid, "Perubahan Point gagal atau tidak ada perubahan.");
        return 1;
    }
    if (IsPlayerConnected(playerid))
    {
        Servers(playerid, "Point ID %d berhasil diperbarui (%s).", pointid, action);
        FactionPoint_ShowDetail(playerid, pointid);
    }
    return 1;
}

function FactionPoint_DeleteItemsDone(playerid, factionid, pointid)
{
    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "DELETE FROM faction_points WHERE point_id = %d AND faction_id = %d AND legacy_table IS NULL",
        pointid, factionid);
    mysql_tquery(g_SQL, query, "FactionPoint_DeleteDone", "iii", playerid, factionid, pointid);
    return 1;
}

function FactionPoint_DeleteDone(playerid, factionid, pointid)
{
    if (cache_affected_rows() < 1)
    {
        if (IsPlayerConnected(playerid))
            Error(playerid, "Point tidak dihapus. Point legacy Locker/Garage harus diputus dari adapter terlebih dahulu.");
        return 1;
    }
    if (IsPlayerConnected(playerid))
    {
        Servers(playerid, "Point ID %d berhasil dihapus.", pointid);
        FactionPoint_ShowList(playerid, factionid);
    }
    return 1;
}

stock FactionPoint_DialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (dialogid < DIALOG_FACTION_POINT_MAIN || dialogid > DIALOG_FACTION_POINT_DELETE) return 0;
    new factionid = GetPVarInt(playerid, "FactionPointFaction");
    new pointid = GetPVarInt(playerid, "FactionPointSelected");
    if (pData[playerid][pAdmin] < 4 || !FactionCore_IsKnown(factionid)) return 1;

    if (dialogid == DIALOG_FACTION_POINT_MAIN)
    {
        if (!response) return 1;
        if (listitem == gFactionPointListCount[playerid]) return FactionPoint_ShowTypeMenu(playerid);
        if (listitem < 0 || listitem >= gFactionPointListCount[playerid]) return 1;
        return FactionPoint_ShowDetail(playerid, gFactionPointListID[playerid][listitem]);
    }
    if (dialogid == DIALOG_FACTION_POINT_TYPE)
    {
        if (!response) return FactionPoint_ShowList(playerid, factionid);
        new pointType[33];
        switch (listitem)
        {
            case 0: format(pointType, sizeof(pointType), "LOCKER");
            case 1: format(pointType, sizeof(pointType), "LOCKER_MANAGEMENT");
            case 2: format(pointType, sizeof(pointType), "COMPONENT");
            case 3: format(pointType, sizeof(pointType), "GARAGE");
            case 4: format(pointType, sizeof(pointType), "MDC");
            case 5: format(pointType, sizeof(pointType), "TRUCK_LUMBER");
            case 6: format(pointType, sizeof(pointType), "MEDIC_STORAGE");
            case 7: format(pointType, sizeof(pointType), "ADS");
            case 8: format(pointType, sizeof(pointType), "JOB");
            case 9: format(pointType, sizeof(pointType), "GOV_MENU");
            case 10: format(pointType, sizeof(pointType), "BANK_MANAGEMENT");
            case 11: format(pointType, sizeof(pointType), "BROKE_UNIT");
            case 12: format(pointType, sizeof(pointType), "OTHER");
            default: return 1;
        }
        return FactionPoint_BeginCreate(playerid, pointType);
    }
    if (dialogid == DIALOG_FACTION_POINT_NAME)
    {
        if (!response) return FactionPoint_ShowList(playerid, factionid);
        return FactionPoint_Create(playerid, inputtext);
    }
    if (dialogid == DIALOG_FACTION_POINT_DETAIL)
    {
        if (!response) return FactionPoint_ShowList(playerid, factionid);
        switch (listitem)
        {
            case 0: return ShowPlayerDialog(playerid, DIALOG_FACTION_POINT_RENAME, DIALOG_STYLE_INPUT,
                "Rename Point", "Masukkan nama baru:", "Save", "Cancel");
            case 1:
            {
                new Float:x, Float:y, Float:z, Float:a, query[512];
                GetPlayerPos(playerid, x, y, z);
                GetPlayerFacingAngle(playerid, a);
                mysql_format(g_SQL, query, sizeof(query),
                    "UPDATE faction_points SET pos_x = %f, pos_y = %f, pos_z = %f, pos_a = %f, virtual_world = %d, interior = %d WHERE point_id = %d AND faction_id = %d",
                    x, y, z, a, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid), pointid, factionid);
                mysql_tquery(g_SQL, query, "FactionPoint_EditDone", "iiis", playerid, factionid, pointid, "location");
                return 1;
            }
            case 2: return ShowPlayerDialog(playerid, DIALOG_FACTION_POINT_RANK, DIALOG_STYLE_INPUT,
                "Minimum Rank", "Masukkan minimum rank ID (0 = semua rank):", "Save", "Cancel");
            case 3:
            {
                new query[192];
                mysql_format(g_SQL, query, sizeof(query),
                    "UPDATE faction_points SET enabled = IF(enabled = 1, 0, 1) WHERE point_id = %d AND faction_id = %d",
                    pointid, factionid);
                mysql_tquery(g_SQL, query, "FactionPoint_EditDone", "iiis", playerid, factionid, pointid, "status");
                return 1;
            }
            case 4:
                return ShowPlayerDialog(playerid, DIALOG_FACTION_POINT_DELETE, DIALOG_STYLE_MSGBOX,
                    "Delete Point", "Yakin menghapus Point ini? Data isi Point juga akan dihapus. Legacy Point tidak dapat dihapus dari menu ini.", "Delete", "Cancel");
        }
        return 1;
    }
    if (dialogid == DIALOG_FACTION_POINT_RENAME)
    {
        if (!response) return FactionPoint_ShowDetail(playerid, pointid);
        if (!strlen(inputtext) || strlen(inputtext) > 80) return Error(playerid, "Nama Point harus 1-80 karakter.");
        new query[256];
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE faction_points SET point_name = '%e' WHERE point_id = %d AND faction_id = %d",
            inputtext, pointid, factionid);
        mysql_tquery(g_SQL, query, "FactionPoint_EditDone", "iiis", playerid, factionid, pointid, "rename");
        return 1;
    }
    if (dialogid == DIALOG_FACTION_POINT_RANK)
    {
        if (!response) return FactionPoint_ShowDetail(playerid, pointid);
        new rankid = strval(inputtext);
        if (rankid < 0 || rankid > 255) return Error(playerid, "Minimum Rank harus berada di antara 0-255.");
        new query[192];
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE faction_points SET min_rank = %d WHERE point_id = %d AND faction_id = %d",
            rankid, pointid, factionid);
        mysql_tquery(g_SQL, query, "FactionPoint_EditDone", "iiis", playerid, factionid, pointid, "minimum rank");
        return 1;
    }
    if (dialogid == DIALOG_FACTION_POINT_DELETE)
    {
        if (!response) return FactionPoint_ShowDetail(playerid, pointid);
        new query[192];
        mysql_format(g_SQL, query, sizeof(query),
            "DELETE FROM faction_point_items WHERE point_id = %d AND EXISTS (SELECT 1 FROM faction_points WHERE point_id = %d AND faction_id = %d AND legacy_table IS NULL)",
            pointid, pointid, factionid);
        mysql_tquery(g_SQL, query, "FactionPoint_DeleteItemsDone", "iii", playerid, factionid, pointid);
        return 1;
    }
    return 1;
}
