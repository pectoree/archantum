//----------[ Faction Point Manager ]----------
forward FactionManagement_Init();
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
new bool:gFactionPointCreatePending[MAX_PLAYERS];
new gFactionPointPendingFaction[MAX_PLAYERS], gFactionPointPendingLegacyID[MAX_PLAYERS], gFactionPointPendingLegacyType[MAX_PLAYERS];
new Float:gFactionPointPendingX[MAX_PLAYERS], Float:gFactionPointPendingY[MAX_PLAYERS], Float:gFactionPointPendingZ[MAX_PLAYERS], Float:gFactionPointPendingA[MAX_PLAYERS];
new gFactionPointPendingVW[MAX_PLAYERS], gFactionPointPendingInterior[MAX_PLAYERS];
new gFactionPointPendingType[MAX_PLAYERS][33], gFactionPointPendingName[MAX_PLAYERS][81];


stock FactionPoint_ShowList(playerid, factionid)
{
    if (pData[playerid][pAdmin] < 5) return PermissionError(playerid);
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
    if (!IsPlayerConnected(playerid) || pData[playerid][pAdmin] < 5 ||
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
        format(line, sizeof(line), "%s\t%s\t%s\t%d\n",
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
        "Locker\nLocker Management\nGudang Component\nGarage / Vehicle Take\nMDC\nLicence Truck dan Lumber\nGudang Medic\nIklan\nTake Job\nTake Menu Government\nBroke Unit\nOther",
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
        gFactionPointCreatePending[playerid] = false;
        if (IsPlayerConnected(playerid))
        {
            if (!strcmp(pointType, "LOCKER", true) || !strcmp(pointType, "LOCKER_MANAGEMENT", true))
                Error(playerid, "Faction ini sudah memiliki Point Locker dengan tipe tersebut. Maksimal satu per faction.");
            else
                Error(playerid, "Point gagal dibuat. Periksa log MySQL.");
        }
        return 1;
    }
    new pointid = cache_insert_id(), legacyid = -1, query[768];
    if (!strcmp(pointType, "LOCKER", true))
    {
        if (gFactionPointPendingVW[playerid] != 0)
        {
            mysql_format(g_SQL, query, sizeof(query), "DELETE FROM faction_points WHERE point_id = %d", pointid);
            mysql_tquery(g_SQL, query);
            gFactionPointCreatePending[playerid] = false;
            if (IsPlayerConnected(playerid)) Error(playerid, "Locker legacy hanya mendukung Virtual World 0. Pilih lokasi dengan VW 0.");
            return 1;
        }
        legacyid = Iter_Free(Lockers);
        if (legacyid == -1)
        {
            mysql_format(g_SQL, query, sizeof(query), "DELETE FROM faction_points WHERE point_id = %d", pointid);
            mysql_tquery(g_SQL, query);
            gFactionPointCreatePending[playerid] = false;
            if (IsPlayerConnected(playerid)) Error(playerid, "Slot Locker legacy penuh (maksimal 10).");
            return 1;
        }
        gFactionPointPendingLegacyType[playerid] = 1;
    }
    else if (!strcmp(pointType, "GARAGE", true))
    {
        legacyid = Iter_Free(SVPoint);
        if (legacyid == -1 || legacyid >= MAX_SVPOINT)
        {
            mysql_format(g_SQL, query, sizeof(query), "DELETE FROM faction_points WHERE point_id = %d", pointid);
            mysql_tquery(g_SQL, query);
            gFactionPointCreatePending[playerid] = false;
            if (IsPlayerConnected(playerid)) Error(playerid, "Slot Garage legacy penuh.");
            return 1;
        }
        gFactionPointPendingLegacyType[playerid] = 2;
    }
    else
    {
        gFactionPointCreatePending[playerid] = false;
        FactionManagement_Init();
        if (IsPlayerConnected(playerid))
        {
            new message[192];
            format(message, sizeof(message), "Point %s (%s) berhasil dibuat untuk faction %s [ID %d].",
                pointName, pointType, gFactionName[factionid], pointid);
            SendClientMessageEx(playerid, COLOR_WHITE, ""GREY_E"<Server>: "WHITE_E"%s", message);
            FactionPoint_ShowList(playerid, factionid);
        }
        return 1;
    }
    gFactionPointPendingLegacyID[playerid] = legacyid;
    new legacyType = gFactionPointPendingLegacyType[playerid];
    if (legacyType == 1)
    {
        mysql_format(g_SQL, query, sizeof(query),
            "INSERT INTO lockers (id, type, posx, posy, posz, interior) VALUES (%d, %d, %f, %f, %f, %d)",
            legacyid, factionid, gFactionPointPendingX[playerid], gFactionPointPendingY[playerid],
            gFactionPointPendingZ[playerid], gFactionPointPendingInterior[playerid]);
    }
    else
    {
        mysql_format(g_SQL, query, sizeof(query),
            "INSERT INTO faction_vehpoint (id, owner, type, posx, posy, posz, posa, world, interior) VALUES (%d, 0, %d, %f, %f, %f, %f, %d, %d)",
            legacyid, factionid, gFactionPointPendingX[playerid], gFactionPointPendingY[playerid],
            gFactionPointPendingZ[playerid], gFactionPointPendingA[playerid],
            gFactionPointPendingVW[playerid], gFactionPointPendingInterior[playerid]);
    }
    mysql_tquery(g_SQL, query, "FactionPoint_LegacyCreated", "iiiii", playerid, factionid, pointid, legacyid, legacyType);
    return 1;
}

function FactionPoint_LegacyCreated(playerid, factionid, pointid, legacyid, legacyType)
{
    new query[256];
    if (cache_affected_rows() < 1)
    {
        mysql_format(g_SQL, query, sizeof(query), "DELETE FROM faction_points WHERE point_id = %d", pointid);
        mysql_tquery(g_SQL, query);
        gFactionPointCreatePending[playerid] = false;
        if (IsPlayerConnected(playerid)) Error(playerid, "Pembuatan record legacy gagal; Point dibatalkan.");
        return 1;
    }
    if (legacyType == 1)
    {
        lData[legacyid][lType] = factionid;
        lData[legacyid][lPosX] = gFactionPointPendingX[playerid];
        lData[legacyid][lPosY] = gFactionPointPendingY[playerid];
        lData[legacyid][lPosZ] = gFactionPointPendingZ[playerid];
        lData[legacyid][lInt] = gFactionPointPendingInterior[playerid];
        Iter_Add(Lockers, legacyid);
        Locker_Refresh(legacyid);
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE faction_points SET legacy_table = 'lockers', legacy_id = %d WHERE point_id = %d", legacyid, pointid);
    }
    else
    {
        svData[legacyid][svType] = factionid;
        svData[legacyid][svPosX] = gFactionPointPendingX[playerid];
        svData[legacyid][svPosY] = gFactionPointPendingY[playerid];
        svData[legacyid][svPosZ] = gFactionPointPendingZ[playerid];
        svData[legacyid][svPosA] = gFactionPointPendingA[playerid];
        svData[legacyid][svVw] = gFactionPointPendingVW[playerid];
        svData[legacyid][svInt] = gFactionPointPendingInterior[playerid];
        Iter_Add(SVPoint, legacyid);
        Svpoint_Refresh(legacyid);
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE faction_points SET legacy_table = 'faction_vehpoint', legacy_id = %d WHERE point_id = %d", legacyid, pointid);
    }
    mysql_tquery(g_SQL, query, "FactionPoint_LegacyMapped", "iiii", playerid, factionid, pointid, legacyid);
    return 1;
}

function FactionPoint_LegacyMapped(playerid, factionid, pointid, legacyid)
{
    gFactionPointCreatePending[playerid] = false;
    if (cache_affected_rows() < 1)
    {
        new query[192];
        if (gFactionPointPendingLegacyType[playerid] == 1)
        {
            if (Iter_Contains(Lockers, legacyid)) Iter_Remove(Lockers, legacyid);
            if (IsValidDynamic3DTextLabel(lData[legacyid][lLabel])) DestroyDynamic3DTextLabel(lData[legacyid][lLabel]);
            if (IsValidDynamicPickup(lData[legacyid][lPickup])) DestroyDynamicPickup(lData[legacyid][lPickup]);
            mysql_format(g_SQL, query, sizeof(query), "DELETE FROM lockers WHERE id = %d", legacyid);
        }
        else
        {
            if (Iter_Contains(SVPoint, legacyid)) Iter_Remove(SVPoint, legacyid);
            if (IsValidDynamic3DTextLabel(svData[legacyid][svLabel])) DestroyDynamic3DTextLabel(svData[legacyid][svLabel]);
            if (IsValidDynamicPickup(svData[legacyid][svPickup])) DestroyDynamicPickup(svData[legacyid][svPickup]);
            mysql_format(g_SQL, query, sizeof(query), "DELETE FROM faction_vehpoint WHERE id = %d", legacyid);
        }
        mysql_tquery(g_SQL, query);
        mysql_format(g_SQL, query, sizeof(query), "DELETE FROM faction_points WHERE point_id = %d", pointid);
        mysql_tquery(g_SQL, query);
        if (IsPlayerConnected(playerid)) Error(playerid, "Mapping Point gagal disimpan; record legacy dan Point dibatalkan.");
        return 1;
    }
    if (IsPlayerConnected(playerid))
    {
        SendClientMessageEx(playerid, COLOR_WHITE, ""GREY_E"<Server>: "WHITE_E"Point ID %d berhasil dibuat dan terhubung ke legacy ID %d.", pointid, legacyid);
        FactionPoint_ShowList(playerid, factionid);
    }
    return 1;
}

stock FactionPoint_Create(playerid, const pointName[])
{
    new factionid = GetPVarInt(playerid, "FactionPointFaction");
    if (pData[playerid][pAdmin] < 5 || !FactionCore_IsKnown(factionid))
        return PermissionError(playerid);
    if (!strlen(pointName) || strlen(pointName) > 80)
        return Error(playerid, "Nama Point harus 1-80 karakter.");

    new pointType[33], query[768];
    if (gFactionPointCreatePending[playerid]) return Error(playerid, "Pembuatan Point sebelumnya masih diproses.");
    GetPVarString(playerid, "FactionPointType", pointType, sizeof(pointType));
    if (!strcmp(pointType, "LOCKER", true))
    {
        foreach (new existingLocker : Lockers)
            if (lData[existingLocker][lType] == factionid)
                return Error(playerid, "Faction ini sudah memiliki Locker biasa pada sistem legacy.");
    }
    gFactionPointCreatePending[playerid] = true;
    gFactionPointPendingFaction[playerid] = factionid;
    gFactionPointPendingX[playerid] = GetPVarFloat(playerid, "FactionPointX");
    gFactionPointPendingY[playerid] = GetPVarFloat(playerid, "FactionPointY");
    gFactionPointPendingZ[playerid] = GetPVarFloat(playerid, "FactionPointZ");
    gFactionPointPendingA[playerid] = GetPVarFloat(playerid, "FactionPointA");
    gFactionPointPendingVW[playerid] = GetPVarInt(playerid, "FactionPointVW");
    gFactionPointPendingInterior[playerid] = GetPVarInt(playerid, "FactionPointInterior");
    format(gFactionPointPendingType[playerid], 33, "%s", pointType);
    format(gFactionPointPendingName[playerid], 81, "%s", pointName);
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO faction_points (faction_id, point_type, point_name, pos_x, pos_y, pos_z, pos_a, virtual_world, interior, min_rank, enabled) SELECT %d, '%e', '%e', %f, %f, %f, %f, %d, %d, 0, 1 WHERE NOT EXISTS (SELECT 1 FROM faction_points WHERE faction_id = %d AND point_type = '%e')",
        factionid, pointType, pointName,
        GetPVarFloat(playerid, "FactionPointX"),
        GetPVarFloat(playerid, "FactionPointY"),
        GetPVarFloat(playerid, "FactionPointZ"),
        GetPVarFloat(playerid, "FactionPointA"),
        GetPVarInt(playerid, "FactionPointVW"),
        GetPVarInt(playerid, "FactionPointInterior"),
        factionid, pointType);
    mysql_tquery(g_SQL, query, "FactionPoint_CreateDone", "iiss", playerid, factionid, pointType, pointName);
    return 1;
}

stock FactionPoint_ShowDetail(playerid, pointid)
{
    new factionid = GetPVarInt(playerid, "FactionPointFaction");
    if (!FactionCore_IsKnown(factionid)) return 1;
    SetPVarInt(playerid, "FactionPointSelected", pointid);
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT point_id, point_type, point_name, min_rank, enabled, legacy_table, legacy_id FROM faction_points WHERE point_id = %d AND faction_id = %d LIMIT 1",
        pointid, factionid);
    mysql_tquery(g_SQL, query, "FactionPoint_DetailLoaded", "iii", playerid, factionid, pointid);
    return 1;
}

function FactionPoint_DetailLoaded(playerid, factionid, pointid)
{
    if (!IsPlayerConnected(playerid) || pData[playerid][pAdmin] < 5 ||
        GetPVarInt(playerid, "FactionPointFaction") != factionid ||
        GetPVarInt(playerid, "FactionPointSelected") != pointid) return 1;
    if (!cache_num_rows()) return Error(playerid, "Point tidak ditemukan atau bukan milik faction ini.");

    new pointType[33], pointName[81], legacyTable[33], rankid, enabled;
    cache_get_value_name(0, "point_type", pointType, sizeof(pointType));
    cache_get_value_name(0, "point_name", pointName, sizeof(pointName));
    cache_get_value_name(0, "legacy_table", legacyTable, sizeof(legacyTable));
    new legacyID = -1;
    cache_get_value_name_int(0, "legacy_id", legacyID);
    SetPVarString(playerid, "FactionPointLegacyTable", legacyTable);
    SetPVarInt(playerid, "FactionPointLegacyID", legacyID);
    cache_get_value_name_int(0, "min_rank", rankid);
    cache_get_value_name_int(0, "enabled", enabled);

    new title[128];
    format(title, sizeof(title), "%s | %s | %s | Rank:%d%s", pointName, pointType, enabled ? ("ON") : ("OFF"), rankid, legacyTable[0] ? (" | LEGACY") : (""));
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
    FactionManagement_Init();
    if (IsPlayerConnected(playerid))
    {
        SendClientMessageEx(playerid, COLOR_WHITE, ""GREY_E"<Server>: "WHITE_E"Point ID %d berhasil diperbarui (%s).", pointid, action);
        FactionPoint_ShowDetail(playerid, pointid);
    }
    return 1;
}

function FactionPoint_LegacyDeleted(playerid, factionid, pointid, legacyid, legacyType)
{
    if (cache_affected_rows() < 1)
    {
        if (IsPlayerConnected(playerid)) Error(playerid, "Record legacy tidak ditemukan; penghapusan Point dibatalkan.");
        return 1;
    }
    new query[256];
    if (legacyType == 1)
    {
        if (Iter_Contains(Lockers, legacyid)) Iter_Remove(Lockers, legacyid);
        if (IsValidDynamic3DTextLabel(lData[legacyid][lLabel])) DestroyDynamic3DTextLabel(lData[legacyid][lLabel]);
        if (IsValidDynamicPickup(lData[legacyid][lPickup])) DestroyDynamicPickup(lData[legacyid][lPickup]);
        lData[legacyid][lPosX] = 0.0;
        lData[legacyid][lPosY] = 0.0;
        lData[legacyid][lPosZ] = 0.0;
        lData[legacyid][lLabel] = Text3D:INVALID_3DTEXT_ID;
        lData[legacyid][lPickup] = -1;
    }
    else
    {
        if (Iter_Contains(SVPoint, legacyid)) Iter_Remove(SVPoint, legacyid);
        if (IsValidDynamic3DTextLabel(svData[legacyid][svLabel])) DestroyDynamic3DTextLabel(svData[legacyid][svLabel]);
        if (IsValidDynamicPickup(svData[legacyid][svPickup])) DestroyDynamicPickup(svData[legacyid][svPickup]);
        svData[legacyid][svPosX] = 0.0;
        svData[legacyid][svPosY] = 0.0;
        svData[legacyid][svPosZ] = 0.0;
        svData[legacyid][svPosA] = 0.0;
        svData[legacyid][svLabel] = Text3D:INVALID_3DTEXT_ID;
        svData[legacyid][svPickup] = -1;
    }
    mysql_format(g_SQL, query, sizeof(query),
        "DELETE FROM faction_point_items WHERE point_id = %d", pointid);
    mysql_tquery(g_SQL, query, "FactionPoint_DeleteItemsDone", "iii", playerid, factionid, pointid);
    return 1;
}

function FactionPoint_DeleteItemsDone(playerid, factionid, pointid)
{
    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "DELETE FROM faction_locker_settings WHERE point_id = %d", pointid);
    mysql_tquery(g_SQL, query, "FactionPoint_DeleteSettingsDone", "iii", playerid, factionid, pointid);
    return 1;
}

function FactionPoint_DeleteSettingsDone(playerid, factionid, pointid)
{
    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "DELETE FROM faction_points WHERE point_id = %d AND faction_id = %d",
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
    FactionManagement_Init();
    if (IsPlayerConnected(playerid))
    {
        SendClientMessageEx(playerid, COLOR_WHITE, ""GREY_E"<Server>: "WHITE_E"Point ID %d berhasil dihapus.", pointid);
        FactionPoint_ShowList(playerid, factionid);
    }
    return 1;
}

stock FactionPoint_DialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (dialogid < DIALOG_FACTION_POINT_MAIN || dialogid > DIALOG_FACTION_POINT_DELETE) return 0;
    new factionid = GetPVarInt(playerid, "FactionPointFaction");
    new pointid = GetPVarInt(playerid, "FactionPointSelected");
    if (pData[playerid][pAdmin] < 5 || !FactionCore_IsKnown(factionid)) return 1;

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
            case 10: format(pointType, sizeof(pointType), "BROKE_UNIT");
            case 11: format(pointType, sizeof(pointType), "OTHER");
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
                new legacyTable[33], legacyID = GetPVarInt(playerid, "FactionPointLegacyID");
                GetPVarString(playerid, "FactionPointLegacyTable", legacyTable, sizeof(legacyTable));
                if (!strcmp(legacyTable, "lockers", true))
                {
                    if (GetPlayerVirtualWorld(playerid) != 0)
                        return Error(playerid, "Locker legacy hanya mendukung Virtual World 0.");
                    if (legacyID >= 0 && legacyID < MAX_LOCKERS && Iter_Contains(Lockers, legacyID))
                    {
                        lData[legacyID][lPosX] = x;
                        lData[legacyID][lPosY] = y;
                        lData[legacyID][lPosZ] = z;
                        lData[legacyID][lInt] = GetPlayerInterior(playerid);
                        Locker_Refresh(legacyID);
                    }
                    mysql_format(g_SQL, query, sizeof(query),
                        "UPDATE faction_points p INNER JOIN lockers l ON l.id = p.legacy_id SET p.pos_x = %f, p.pos_y = %f, p.pos_z = %f, p.pos_a = %f, p.virtual_world = 0, p.interior = %d, l.posx = %f, l.posy = %f, l.posz = %f, l.interior = %d WHERE p.point_id = %d AND p.faction_id = %d AND p.legacy_table = 'lockers'",
                        x, y, z, a, GetPlayerInterior(playerid), x, y, z, GetPlayerInterior(playerid), pointid, factionid);
                }
                else if (!strcmp(legacyTable, "faction_vehpoint", true))
                {
                    if (legacyID >= 0 && legacyID < MAX_SVPOINT && Iter_Contains(SVPoint, legacyID))
                    {
                        svData[legacyID][svPosX] = x;
                        svData[legacyID][svPosY] = y;
                        svData[legacyID][svPosZ] = z;
                        svData[legacyID][svPosA] = a;
                        svData[legacyID][svVw] = GetPlayerVirtualWorld(playerid);
                        svData[legacyID][svInt] = GetPlayerInterior(playerid);
                        Svpoint_Refresh(legacyID);
                    }
                    mysql_format(g_SQL, query, sizeof(query),
                        "UPDATE faction_points p INNER JOIN faction_vehpoint g ON g.id = p.legacy_id SET p.pos_x = %f, p.pos_y = %f, p.pos_z = %f, p.pos_a = %f, p.virtual_world = %d, p.interior = %d, g.posx = %f, g.posy = %f, g.posz = %f, g.posa = %f, g.world = %d, g.interior = %d WHERE p.point_id = %d AND p.faction_id = %d AND p.legacy_table = 'faction_vehpoint'",
                        x, y, z, a, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid),
                        x, y, z, a, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid), pointid, factionid);
                }
                else
                {
                    mysql_format(g_SQL, query, sizeof(query),
                        "UPDATE faction_points SET pos_x = %f, pos_y = %f, pos_z = %f, pos_a = %f, virtual_world = %d, interior = %d WHERE point_id = %d AND faction_id = %d AND legacy_table IS NULL",
                        x, y, z, a, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid), pointid, factionid);
                }
                mysql_tquery(g_SQL, query, "FactionPoint_EditDone", "iiis", playerid, factionid, pointid, "location");
                return 1;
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
                    "Delete Point", "Yakin menghapus Point ini? Data isi Point dan record Locker/Garage yang terhubung juga akan dihapus.", "Delete", "Cancel");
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
        if (rankid != 0 && FactionRank_FindIndex(factionid, rankid) == -1)
            return Error(playerid, "Rank ID tersebut tidak terdaftar pada faction ini.");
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
        new query[256], legacyTable[33], legacyID = GetPVarInt(playerid, "FactionPointLegacyID");
        GetPVarString(playerid, "FactionPointLegacyTable", legacyTable, sizeof(legacyTable));
        if (!strcmp(legacyTable, "lockers", true) && legacyID >= 0)
        {
            mysql_format(g_SQL, query, sizeof(query), "DELETE FROM lockers WHERE id = %d", legacyID);
            mysql_tquery(g_SQL, query, "FactionPoint_LegacyDeleted", "iiiii", playerid, factionid, pointid, legacyID, 1);
            return 1;
        }
        if (!strcmp(legacyTable, "faction_vehpoint", true) && legacyID >= 0)
        {
            mysql_format(g_SQL, query, sizeof(query), "DELETE FROM faction_vehpoint WHERE id = %d", legacyID);
            mysql_tquery(g_SQL, query, "FactionPoint_LegacyDeleted", "iiiii", playerid, factionid, pointid, legacyID, 2);
            return 1;
        }
        mysql_format(g_SQL, query, sizeof(query),
            "DELETE FROM faction_point_items WHERE point_id = %d AND EXISTS (SELECT 1 FROM faction_points WHERE point_id = %d AND faction_id = %d AND legacy_table IS NULL)",
            pointid, pointid, factionid);
        mysql_tquery(g_SQL, query, "FactionPoint_DeleteItemsDone", "iii", playerid, factionid, pointid);
        return 1;
    }
    return 1;
}
