#define MAX_SVPOINT 500

enum E_SVPOINT
{
	svType,
	Float:svPosX,
	Float:svPosY,
	Float:svPosZ,
	Float:svPosA,
	svVw,
	svInt,
	//Temp
	svPickup,
	Text3D:svLabel
}

new svData[MAX_SVPOINT][E_SVPOINT],
Iterator:SVPoint<MAX_SVPOINT>;

Svpoint_Save(svid)
{
	new cQuery[1024];
	format(cQuery, sizeof(cQuery), "UPDATE faction_vehpoint SET type = '%d', posx = '%f', posy = '%f', posz = '%f', posa = '%f', world = '%d', interior = '%d' WHERE id = '%d'",
	svData[svid][svType],
	svData[svid][svPosX],
	svData[svid][svPosY],
	svData[svid][svPosZ],
	svData[svid][svPosA],
	svData[svid][svVw],
	svData[svid][svInt],
	svid
	);
	return mysql_tquery(g_SQL, cQuery);
}

Svpoint_Refresh(svid)
{
	if(svid != -1)
	{
		if(IsValidDynamicPickup(svData[svid][svPickup]))
			DestroyDynamicPickup(svData[svid][svPickup]);

		if(IsValidDynamic3DTextLabel(svData[svid][svLabel]))
			DestroyDynamic3DTextLabel(svData[svid][svLabel]);

        new str[512], type[128];
        FactionCore_GetName(svData[svid][svType], type, sizeof(type));

		svData[svid][svPickup] = CreateDynamicPickup(1239, 23, svData[svid][svPosX], svData[svid][svPosY], svData[svid][svPosZ], svData[svid][svVw], svData[svid][svInt], _, 30.0);
		format(str, sizeof(str), "[FACTION VEHICLE ID: %d]\n"WHITE_E"Faction: "GREEN_LIGHT"%s\n"WHITE_E"Location: "GREEN_LIGHT"%s\n"WHITE_E"/fspawnveh - to spawn faction vehicle\n"WHITE_E"/fdespawnveh - to despawn faction vehicle", svid, type, GetLocation(svData[svid][svPosX], svData[svid][svPosY], svData[svid][svPosZ]));
		svData[svid][svLabel] = CreateDynamic3DTextLabel(str, COLOR_YELLOW, svData[svid][svPosX], svData[svid][svPosY], svData[svid][svPosZ], 5.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1, svData[svid][svVw], svData[svid][svInt]);
		return 1;
	}
	return 0;
}

function LoadSvpoint(playerid)
{
	static svid;

	new rows = cache_num_rows();
	if(rows)
	{
		for(new i = 0; i < rows; i++)
		{
			cache_get_value_name_int(i, "id", svid);
			cache_get_value_name_int(i, "type", svData[svid][svType]);
			cache_get_value_name_float(i, "posx", svData[svid][svPosX]);
			cache_get_value_name_float(i, "posy", svData[svid][svPosY]);
			cache_get_value_name_float(i, "posz", svData[svid][svPosZ]);
			cache_get_value_name_float(i, "posa", svData[svid][svPosA]);
			cache_get_value_name_int(i, "world", svData[svid][svVw]);
			cache_get_value_name_int(i, "interior", svData[svid][svInt]);

			Svpoint_Refresh(svid);
			Iter_Add(SVPoint, svid);
		}
		printf("[Faction Vehicle Point] Number of Loaded: %d.", rows);
	}
}

CMD:createsvpoint(playerid, params[])
{
    if(pData[playerid][pAdmin] < 5)
        return PermissionError(playerid);

	new svid = Iter_Free(SVPoint), type;
    if(sscanf(params, "d", type))
    {
        Usage(playerid, "/createvpoint [factionid]");
        Usage(playerid, "Gunakan ID faction terdaftar; tipe kendaraan mengikuti faction_type.");
        return 1;
    }
    if(!FactionCore_IsEnabled(type))
        return Error(playerid, "Faction ID tidak ditemukan atau sedang nonaktif.");
	if(svid >= MAX_SVPOINT)
		return Error(playerid, "Jumlah svpoint dikota sudah terlalu penuh!");

	new Float:x, Float:y, Float:z, Float:a;
	GetPlayerPos(playerid, x, y, z);
	GetPlayerFacingAngle(playerid, a);

	svData[svid][svType] = type;

	svData[svid][svPosX] = x;
	svData[svid][svPosY] = y;
	svData[svid][svPosZ] = z;
	svData[svid][svPosA] = a;

	svData[svid][svVw] = GetPlayerVirtualWorld(playerid);
	svData[svid][svInt] = GetPlayerInterior(playerid);

	Svpoint_Refresh(svid);
	Iter_Add(SVPoint, svid);

	new query[512];
	mysql_format(g_SQL, query, sizeof(query), "INSERT INTO faction_vehpoint SET id = '%d', type = '%d'", svid, svData[svid][svType]);
	mysql_tquery(g_SQL, query, "OnSvpointCreated", "d", svid);

    SendStaffMessage(COLOR_RED, "Staff %s has created faction spawnveh point id : %d", pData[playerid][pAdminname], svid);
	return 1;
}

function OnSvpointCreated(svid)
{
	Svpoint_Save(svid);
	return 1;
}

CMD:deletesvpoint(playerid, params[])
{
    if(pData[playerid][pAdmin] < 5)
        return PermissionError(playerid);

	new svid;
	if(sscanf(params, "d", svid))
		return Usage(playerid, "/deletesvpoint [svid]");

	if(!Iter_Contains(SVPoint, svid))
		return Error(playerid, "Invalid spawn vehicle point ID!");

	if(IsValidDynamicPickup(svData[svid][svPickup]))
			DestroyDynamicPickup(svData[svid][svPickup]);

	if(IsValidDynamic3DTextLabel(svData[svid][svLabel]))
		DestroyDynamic3DTextLabel(svData[svid][svLabel]);

	svData[svid][svPosX] = 0.0;
	svData[svid][svPosY] = 0.0;
	svData[svid][svPosZ] = 0.0;
	svData[svid][svPosA] = 0.0;

	Iter_Remove(SVPoint, svid);

	new query[512];
	mysql_format(g_SQL, query, sizeof(query), "DELETE FROM faction_vehpoint WHERE id = '%d'", svid);
	mysql_tquery(g_SQL, query);

    SendStaffMessage(COLOR_RED, "Staff %s has deleted faction spawnveh point id : %d", pData[playerid][pAdminname], svid);
	return 1;
}

CMD:gotosvpoint(playerid, params[])
{
    if(pData[playerid][pAdmin] < 3)
        return PermissionError(playerid);

    new svid;
    if(sscanf(params, "d", svid))
        return Usage(playerid, "/gotosvpoint [svid]");

    if(!Iter_Contains(SVPoint, svid))
        return Error(playerid, "Invalid Sv Point ID!");

    SetPlayerPos(playerid, svData[svid][svPosX], svData[svid][svPosY], svData[svid][svPosZ]);
    SetPlayerVirtualWorld(playerid, svData[svid][svVw]);
    SetPlayerInterior(playerid, svData[svid][svInt]);

    Info(playerid, "Kamu telah diteleport menuju Sv Point ID: %d", svid);
    return 1;
}


#define MAX_FACTIONVEH 500
#define DIALOG_FACTION_VEHICLE_LIST 31300
#define DIALOG_FACTION_BROKE_LIST 31301
#define DIALOG_FACTION_BROKE_ACTION 31302
#define FACTION_VEHICLE_AVAILABLE 0
#define FACTION_VEHICLE_IN_USE 1
#define FACTION_VEHICLE_BROKEN 2

enum E_FACTIONVEH
{
    fvDBID,
    fvFaction,
    fvName[81],
    fvModel,
    fvColor1,
    fvColor2,
    Float:fvPosX,
    Float:fvPosY,
    Float:fvPosZ,
    Float:fvPosA,
    fvWorld,
    fvInterior,
    fvEnabled,
    fvVeh,
    fvStatus,
    fvLastDriver[25],
    fvEngineCost,
    fvBodyCost,
    bool:fvEngineFixed,
    bool:fvBodyFixed,
    bool:fvEnginePending,
    bool:fvBodyPending
}
new fvData[MAX_FACTIONVEH][E_FACTIONVEH], Iterator:FactionVeh<MAX_FACTIONVEH>;
new gFactionVehicleMenuIndex[MAX_PLAYERS][MAX_FACTIONVEH];
new gFactionVehicleMenuCount[MAX_PLAYERS];
new gFactionBrokeMenuIndex[MAX_PLAYERS][MAX_FACTIONVEH];
new gFactionBrokeMenuCount[MAX_PLAYERS];
new gFactionBrokeSelected[MAX_PLAYERS];
new gFactionComponentStock[MAX_FACTION_ID + 1];
forward FactionRank_HasPermission(playerid, const permissionKey[]);
new bool:gFactionVehicleCreatePending;
new gFactionVehiclePendingPlayer, gFactionVehiclePendingVehicle, gFactionVehiclePendingFaction;
new gFactionVehiclePendingModel, gFactionVehiclePendingColor1, gFactionVehiclePendingColor2;
new Float:gFactionVehiclePendingX, Float:gFactionVehiclePendingY, Float:gFactionVehiclePendingZ, Float:gFactionVehiclePendingA;
new gFactionVehiclePendingWorld, gFactionVehiclePendingInterior;
new gFactionVehiclePendingName[81];
forward FactionVehicle_DialogResponse(playerid, dialogid, response, listitem, inputtext[]);

IsSAPDCar(carid)
{
    foreach (new fvid : FactionVeh)
        if (fvData[fvid][fvVeh] == carid && FactionCore_IsType(fvData[fvid][fvFaction], "SAPD")) return 1;
    return 0;
}
IsSAGSCar(carid)
{
    foreach (new fvid : FactionVeh)
        if (fvData[fvid][fvVeh] == carid && FactionCore_IsType(fvData[fvid][fvFaction], "SAGS")) return 1;
    return 0;
}
IsSAMDCar(carid)
{
    foreach (new fvid : FactionVeh)
        if (fvData[fvid][fvVeh] == carid && FactionCore_IsType(fvData[fvid][fvFaction], "SAMD")) return 1;
    return 0;
}
IsSANACar(carid)
{
    foreach (new fvid : FactionVeh)
        if (fvData[fvid][fvVeh] == carid && FactionCore_IsType(fvData[fvid][fvFaction], "SANA")) return 1;
    return 0;
}

stock FactionVeh_RefreshType(factionid)
{
    foreach (new svid : SVPoint)
        if (svData[svid][svType] == factionid) Svpoint_Refresh(svid);
    return 1;
}
stock FactionVeh_RefreshAll()
{
    foreach (new svid : SVPoint) Svpoint_Refresh(svid);
    return 1;
}

stock FactionVehicle_Load()
{
    mysql_tquery(g_SQL,
        "SELECT vehicle_id, faction_id, vehicle_name, model_id, color1, color2, pos_x, pos_y, pos_z, pos_a, virtual_world, interior, enabled, status, last_driver, engine_cost, body_cost, engine_fixed, body_fixed FROM faction_vehicles ORDER BY vehicle_id ASC",
        "FactionVehicle_OnLoaded");
    mysql_tquery(g_SQL,
        "INSERT IGNORE INTO faction_component_stock (faction_id, component_stock) SELECT faction_id, 0 FROM factions",
        "FactionVehicle_OnStockRowsCreated");
    return 1;
}
function FactionVehicle_OnStockRowsCreated()
{
    mysql_tquery(g_SQL, "SELECT faction_id, component_stock FROM faction_component_stock", "FactionVehicle_OnStockLoaded");
    return 1;
}
function FactionVehicle_OnStockLoaded()
{
    for (new factionid = 0; factionid <= MAX_FACTION_ID; factionid++) gFactionComponentStock[factionid] = 0;
    new rows = cache_num_rows();
    for (new row = 0; row < rows; row++)
    {
        new factionid, amount;
        cache_get_value_name_int(row, "faction_id", factionid);
        cache_get_value_name_int(row, "component_stock", amount);
        if (factionid > 0 && factionid <= MAX_FACTION_ID) gFactionComponentStock[factionid] = amount;
    }
    printf("[Faction Vehicle] Loaded faction Component stock.");
    return 1;
}
function FactionVehicle_OnLoaded()
{
    foreach (new fvid : FactionVeh) Iter_Remove(FactionVeh, fvid);
    new rows = cache_num_rows();
    for (new row = 0; row < rows; row++)
    {
        new fvid = Iter_Free(FactionVeh);
        if (fvid >= MAX_FACTIONVEH)
        {
            print("[Faction Vehicle] Registry capacity reached; remaining records were not loaded.");
            break;
        }
        cache_get_value_name_int(row, "vehicle_id", fvData[fvid][fvDBID]);
        cache_get_value_name_int(row, "faction_id", fvData[fvid][fvFaction]);
        cache_get_value_name(row, "vehicle_name", fvData[fvid][fvName], 81);
        cache_get_value_name_int(row, "model_id", fvData[fvid][fvModel]);
        cache_get_value_name_int(row, "color1", fvData[fvid][fvColor1]);
        cache_get_value_name_int(row, "color2", fvData[fvid][fvColor2]);
        cache_get_value_name_float(row, "pos_x", fvData[fvid][fvPosX]);
        cache_get_value_name_float(row, "pos_y", fvData[fvid][fvPosY]);
        cache_get_value_name_float(row, "pos_z", fvData[fvid][fvPosZ]);
        cache_get_value_name_float(row, "pos_a", fvData[fvid][fvPosA]);
        cache_get_value_name_int(row, "virtual_world", fvData[fvid][fvWorld]);
        cache_get_value_name_int(row, "interior", fvData[fvid][fvInterior]);
        cache_get_value_name_int(row, "enabled", fvData[fvid][fvEnabled]);
        cache_get_value_name_int(row, "status", fvData[fvid][fvStatus]);
        cache_get_value_name(row, "last_driver", fvData[fvid][fvLastDriver], 25);
        cache_get_value_name_int(row, "engine_cost", fvData[fvid][fvEngineCost]);
        cache_get_value_name_int(row, "body_cost", fvData[fvid][fvBodyCost]);
        new engineFixed, bodyFixed;
        cache_get_value_name_int(row, "engine_fixed", engineFixed);
        cache_get_value_name_int(row, "body_fixed", bodyFixed);
        fvData[fvid][fvEngineFixed] = (engineFixed != 0);
        fvData[fvid][fvBodyFixed] = (bodyFixed != 0);
        if (fvData[fvid][fvStatus] == FACTION_VEHICLE_IN_USE)
        {
            fvData[fvid][fvStatus] = FACTION_VEHICLE_AVAILABLE;
            new resetQuery[128];
            mysql_format(g_SQL, resetQuery, sizeof(resetQuery),
                "UPDATE faction_vehicles SET status = %d WHERE vehicle_id = %d",
                FACTION_VEHICLE_AVAILABLE, fvData[fvid][fvDBID]);
            mysql_tquery(g_SQL, resetQuery);
        }
        fvData[fvid][fvVeh] = 0;
        Iter_Add(FactionVeh, fvid);
    }
    printf("[Faction Vehicle] Loaded %d registered vehicles.", Iter_Count(FactionVeh));
    return 1;
}
stock FactionVehicle_FindByVehicle(targetVehicleID)
{
    foreach (new fvid : FactionVeh)
        if (targetVehicleID != 0 && fvData[fvid][fvVeh] == targetVehicleID) return fvid;
    return -1;
}
stock FactionVehicle_ShowList(playerid, factionid)
{
    new list[8192], line[160], count;
    format(list, sizeof(list), "Vehicle\tModel\tStatus\n");
    gFactionVehicleMenuCount[playerid] = 0;
    foreach (new fvid : FactionVeh)
    {
        if (fvData[fvid][fvFaction] != factionid || !fvData[fvid][fvEnabled] || fvData[fvid][fvVeh] != 0 || fvData[fvid][fvStatus] != FACTION_VEHICLE_AVAILABLE) continue;
        new modelName[48];
        format(modelName, sizeof(modelName), "%s", GetVehicleModelName(fvData[fvid][fvModel]));
        format(line, sizeof(line), "%s\t%s\tAVAILABLE\n", fvData[fvid][fvName], modelName);
        if (strlen(list) + strlen(line) >= sizeof(list) - 1) break;
        strcat(list, line, sizeof(list));
        gFactionVehicleMenuIndex[playerid][count++] = fvid;
    }
    gFactionVehicleMenuCount[playerid] = count;
    if (!count) return Error(playerid, "Tidak ada kendaraan faction yang tersedia di Garage.");
    return ShowPlayerDialog(playerid, DIALOG_FACTION_VEHICLE_LIST, DIALOG_STYLE_TABLIST_HEADERS, "Faction Garage", list, "Spawn", "Tutup");
}
stock FactionVehicle_Spawn(playerid, fvid)
{
    if (!Iter_Contains(FactionVeh, fvid) || fvData[fvid][fvFaction] != pData[playerid][pFaction] ||
        !FactionCore_IsEnabled(fvData[fvid][fvFaction]) || !fvData[fvid][fvEnabled])
        return Error(playerid, "Data kendaraan tidak valid atau bukan milik faction Anda.");
    if (fvData[fvid][fvStatus] != FACTION_VEHICLE_AVAILABLE) return Error(playerid, "Kendaraan tidak berstatus AVAILABLE.");
    if (fvData[fvid][fvVeh] != 0) return Error(playerid, "Kendaraan sedang digunakan anggota lain.");
    new vehicleid = CreateVehicle(fvData[fvid][fvModel], fvData[fvid][fvPosX], fvData[fvid][fvPosY],
        fvData[fvid][fvPosZ], fvData[fvid][fvPosA], fvData[fvid][fvColor1], fvData[fvid][fvColor2], -1);
    if (vehicleid == INVALID_VEHICLE_ID)
        return Error(playerid, "Kendaraan gagal di-spawn. Periksa kapasitas kendaraan server.");
    SetVehicleVirtualWorld(vehicleid, fvData[fvid][fvWorld]);
    LinkVehicleToInterior(vehicleid, fvData[fvid][fvInterior]);
    fvData[fvid][fvVeh] = vehicleid;
    fvData[fvid][fvStatus] = FACTION_VEHICLE_IN_USE;
    new statusQuery[128];
    mysql_format(g_SQL, statusQuery, sizeof(statusQuery),
        "UPDATE faction_vehicles SET status = %d WHERE vehicle_id = %d",
        FACTION_VEHICLE_IN_USE, fvData[fvid][fvDBID]);
    mysql_tquery(g_SQL, statusQuery);
    PutPlayerInVehicle(playerid, vehicleid, 0);
    Info(playerid, "Kendaraan %s berhasil dikeluarkan dari Garage.", fvData[fvid][fvName]);
    return 1;
}
public FactionVehicle_DialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (dialogid == DIALOG_FACTION_VEHICLE_LIST)
    {
        if (!response) return 1;
        if (listitem < 0 || listitem >= gFactionVehicleMenuCount[playerid]) return 1;
        if (!FactionCore_IsEnabled(pData[playerid][pFaction])) return Error(playerid, "Faction Anda tidak aktif.");
        return FactionVehicle_Spawn(playerid, gFactionVehicleMenuIndex[playerid][listitem]);
    }
    if (dialogid == DIALOG_FACTION_BROKE_LIST)
    {
        if (!response) return 1;
        if (listitem < 0 || listitem >= gFactionBrokeMenuCount[playerid]) return 1;
        gFactionBrokeSelected[playerid] = gFactionBrokeMenuIndex[playerid][listitem];
        return FactionVehicle_ShowBrokeActions(playerid, gFactionBrokeSelected[playerid]);
    }
    if (dialogid == DIALOG_FACTION_BROKE_ACTION)
    {
        if (!response) return FactionVehicle_ShowBrokeList(playerid, pData[playerid][pFaction]);
        new fvid = gFactionBrokeSelected[playerid];
        if (!Iter_Contains(FactionVeh, fvid) || fvData[fvid][fvFaction] != pData[playerid][pFaction] || fvData[fvid][fvStatus] != FACTION_VEHICLE_BROKEN)
            return Error(playerid, "Data kendaraan BROKEN tidak valid.");
        if (listitem == 0)
        {
            if (fvData[fvid][fvEngineFixed]) return Error(playerid, "Engine kendaraan ini sudah diperbaiki.");
            return FactionVehicle_Repair(playerid, fvid, 0, fvData[fvid][fvEngineCost]);
        }
        if (listitem == 1)
        {
            if (fvData[fvid][fvBodyFixed]) return Error(playerid, "Body kendaraan ini sudah diperbaiki.");
            return FactionVehicle_Repair(playerid, fvid, 1, fvData[fvid][fvBodyCost]);
        }
        return 1;
    }
    return 0;
}

CMD:createfactionveh(playerid, params[])
{
    if (pData[playerid][pAdmin] < 5) return PermissionError(playerid);
    new factionid, vehicleName[81];
    if (sscanf(params, "dS()[80]", factionid, vehicleName))
        return Usage(playerid, "/createfactionveh [factionid] [nama kendaraan]");
    if (!FactionCore_IsEnabled(factionid)) return Error(playerid, "Faction ID tidak ditemukan atau sedang nonaktif.");
    if (GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
        return Error(playerid, "Anda harus menjadi pengemudi kendaraan yang akan didaftarkan.");
    if (isnull(vehicleName)) return Error(playerid, "Nama kendaraan wajib diisi.");
    if (gFactionVehicleCreatePending) return Error(playerid, "Pendaftaran kendaraan lain sedang diproses. Coba lagi sebentar.");
    if (Iter_Free(FactionVeh) >= MAX_FACTIONVEH) return Error(playerid, "Registry kendaraan faction sudah mencapai kapasitas 500.");
    new registeredVehicleID = GetPlayerVehicleID(playerid);
    if (!IsValidVehicle(registeredVehicleID)) return Error(playerid, "Kendaraan tidak valid.");
    if (FactionVehicle_FindByVehicle(registeredVehicleID) != -1) return Error(playerid, "Kendaraan ini sudah terdaftar sebagai kendaraan faction.");

    gFactionVehiclePendingPlayer = playerid;
    gFactionVehiclePendingVehicle = registeredVehicleID;
    gFactionVehiclePendingFaction = factionid;
    gFactionVehiclePendingModel = GetVehicleModel(registeredVehicleID);
    GetVehicleColor(registeredVehicleID, gFactionVehiclePendingColor1, gFactionVehiclePendingColor2);
    GetVehiclePos(registeredVehicleID, gFactionVehiclePendingX, gFactionVehiclePendingY, gFactionVehiclePendingZ);
    GetVehicleZAngle(registeredVehicleID, gFactionVehiclePendingA);
    gFactionVehiclePendingWorld = GetVehicleVirtualWorld(registeredVehicleID);
    gFactionVehiclePendingInterior = GetPlayerInterior(playerid);
    format(gFactionVehiclePendingName, sizeof(gFactionVehiclePendingName), "%s", vehicleName);
    gFactionVehicleCreatePending = true;

    new query[768];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO faction_vehicles (faction_id, vehicle_name, model_id, color1, color2, pos_x, pos_y, pos_z, pos_a, virtual_world, interior, respawn_delay, enabled) VALUES (%d, '%e', %d, %d, %d, %f, %f, %f, %f, %d, %d, 0, 1)",
        factionid, vehicleName, gFactionVehiclePendingModel, gFactionVehiclePendingColor1, gFactionVehiclePendingColor2,
        gFactionVehiclePendingX, gFactionVehiclePendingY, gFactionVehiclePendingZ, gFactionVehiclePendingA,
        gFactionVehiclePendingWorld, gFactionVehiclePendingInterior);
    mysql_tquery(g_SQL, query, "FactionVehicle_OnCreated");
    Info(playerid, "Pendaftaran kendaraan sedang disimpan. Kendaraan belum dihapus sampai database mengonfirmasi.");
    return 1;
}
function FactionVehicle_OnCreated()
{
    if (!gFactionVehicleCreatePending) return 1;
    new registeringPlayerID = gFactionVehiclePendingPlayer;
    if (cache_affected_rows() < 1)
    {
        if (IsPlayerConnected(registeringPlayerID)) Error(registeringPlayerID, "Kendaraan gagal didaftarkan ke database. Kendaraan Anda tetap utuh.");
        gFactionVehicleCreatePending = false;
        return 1;
    }
    new fvid = Iter_Free(FactionVeh);
    if (fvid >= MAX_FACTIONVEH)
    {
        print("[Faction Vehicle] Insert succeeded but runtime registry is full.");
        gFactionVehicleCreatePending = false;
        return 1;
    }
    fvData[fvid][fvDBID] = cache_insert_id();
    fvData[fvid][fvFaction] = gFactionVehiclePendingFaction;
    format(fvData[fvid][fvName], 81, "%s", gFactionVehiclePendingName);
    fvData[fvid][fvModel] = gFactionVehiclePendingModel;
    fvData[fvid][fvColor1] = gFactionVehiclePendingColor1;
    fvData[fvid][fvColor2] = gFactionVehiclePendingColor2;
    fvData[fvid][fvPosX] = gFactionVehiclePendingX;
    fvData[fvid][fvPosY] = gFactionVehiclePendingY;
    fvData[fvid][fvPosZ] = gFactionVehiclePendingZ;
    fvData[fvid][fvPosA] = gFactionVehiclePendingA;
    fvData[fvid][fvWorld] = gFactionVehiclePendingWorld;
    fvData[fvid][fvInterior] = gFactionVehiclePendingInterior;
    fvData[fvid][fvEnabled] = 1;
    fvData[fvid][fvVeh] = 0;
    Iter_Add(FactionVeh, fvid);
    if (IsValidVehicle(gFactionVehiclePendingVehicle))
    {
        if (IsPlayerConnected(registeringPlayerID) && GetPlayerVehicleID(registeringPlayerID) == gFactionVehiclePendingVehicle)
            RemovePlayerFromVehicle(registeringPlayerID);
        DestroyVehicle(gFactionVehiclePendingVehicle);
    }
    if (IsPlayerConnected(registeringPlayerID))
        Servers(registeringPlayerID, "Kendaraan %s berhasil didaftarkan untuk faction ID %d. Lokasi parkir tersimpan.", gFactionVehiclePendingName, gFactionVehiclePendingFaction);
    gFactionVehicleCreatePending = false;
    return 1;
}

stock FactionVehicle_IsAtGarage(playerid, factionid)
{
    foreach (new svid : SVPoint)
        if (svData[svid][svType] == factionid && IsPlayerInRangeOfPoint(playerid, 3.5, svData[svid][svPosX], svData[svid][svPosY], svData[svid][svPosZ]))
            return 1;
    return 0;
}
stock FactionVehicle_ShowBrokeList(playerid, factionid)
{
    new list[8192], line[192], count;
    format(list, sizeof(list), "Vehicle\tLast Driver\tStatus\n");
    gFactionBrokeMenuCount[playerid] = 0;
    foreach (new fvid : FactionVeh)
    {
        if (fvData[fvid][fvFaction] != factionid || fvData[fvid][fvStatus] != FACTION_VEHICLE_BROKEN) continue;
        new driverName[25];
        if (strlen(fvData[fvid][fvLastDriver])) format(driverName, sizeof(driverName), "%s", fvData[fvid][fvLastDriver]);
        else format(driverName, sizeof(driverName), "Unknown");
        format(line, sizeof(line), "%s\t%s\tBROKEN\n", fvData[fvid][fvName], driverName);
        if (strlen(list) + strlen(line) >= sizeof(list) - 1) break;
        strcat(list, line, sizeof(list));
        gFactionBrokeMenuIndex[playerid][count++] = fvid;
    }
    gFactionBrokeMenuCount[playerid] = count;
    if (!count) return Error(playerid, "Tidak ada kendaraan BROKEN milik faction Anda.");
    return ShowPlayerDialog(playerid, DIALOG_FACTION_BROKE_LIST, DIALOG_STYLE_TABLIST_HEADERS, "Broke Unit - Vehicle Recovery", list, "Pilih", "Tutup");
}
stock FactionVehicle_ShowBrokeActions(playerid, fvid)
{
    if (!Iter_Contains(FactionVeh, fvid)) return 0;
    new list[256], line[128], title[96];
    format(list, sizeof(list), "Repair Service\tComponent\tStatus\n");
    new engineStatus[16], bodyStatus[16];
    if (fvData[fvid][fvEngineFixed]) format(engineStatus, sizeof(engineStatus), "DONE");
    else format(engineStatus, sizeof(engineStatus), "NEED REPAIR");
    if (fvData[fvid][fvBodyFixed]) format(bodyStatus, sizeof(bodyStatus), "DONE");
    else format(bodyStatus, sizeof(bodyStatus), "NEED REPAIR");
    format(line, sizeof(line), "Engine Fix\t%d\t%s\n", fvData[fvid][fvEngineCost], engineStatus);
    strcat(list, line, sizeof(list));
    format(line, sizeof(line), "Body Fix\t%d\t%s", fvData[fvid][fvBodyCost], bodyStatus);
    strcat(list, line, sizeof(list));
    format(title, sizeof(title), "Broke Unit | Stock: %d Component", gFactionComponentStock[pData[playerid][pFaction]]);
    return ShowPlayerDialog(playerid, DIALOG_FACTION_BROKE_ACTION, DIALOG_STYLE_TABLIST_HEADERS, title, list, "Repair", "Kembali");
}
stock FactionVehicle_Repair(playerid, fvid, repairType, amount)
{
    new factionid = pData[playerid][pFaction];
    if (!FactionRank_HasPermission(playerid, "vehicle.brokeunit")) return Error(playerid, "Rank Anda tidak memiliki permission Broke Unit.");
    if (!FactionVehicle_IsAtGarage(playerid, factionid)) return Error(playerid, "Broke Unit hanya dapat digunakan di Garage faction Anda.");
    if (amount < 1) return Error(playerid, "Biaya Component tidak valid.");
    if ((repairType == 0 && (fvData[fvid][fvEngineFixed] || fvData[fvid][fvEnginePending])) ||
        (repairType == 1 && (fvData[fvid][fvBodyFixed] || fvData[fvid][fvBodyPending])))
        return Error(playerid, "Service ini sudah selesai atau sedang diproses.");
    if (gFactionComponentStock[factionid] < amount) return Error(playerid, "Stok Component faction tidak mencukupi.");
    if (repairType == 0) fvData[fvid][fvEnginePending] = true;
    else fvData[fvid][fvBodyPending] = true;
    new query[256];
    mysql_format(g_SQL, query, sizeof(query), "UPDATE faction_component_stock SET component_stock = component_stock - %d WHERE faction_id = %d AND component_stock >= %d", amount, factionid, amount);
    mysql_tquery(g_SQL, query, "FactionVehicle_OnRepairStockPaid", "dddd", playerid, fvid, repairType, amount);
    return 1;
}
function FactionVehicle_OnRepairStockPaid(playerid, fvid, repairType, amount)
{
    if (!Iter_Contains(FactionVeh, fvid)) return 1;
    if (repairType == 0) fvData[fvid][fvEnginePending] = false;
    else fvData[fvid][fvBodyPending] = false;
    if (cache_affected_rows() < 1)
    {
        if (IsPlayerConnected(playerid)) Error(playerid, "Stok Component berubah atau tidak mencukupi. Repair dibatalkan.");
        return 1;
    }
    if (fvData[fvid][fvStatus] != FACTION_VEHICLE_BROKEN) return 1;
    new factionid = fvData[fvid][fvFaction];
    if (repairType == 0) fvData[fvid][fvEngineFixed] = true;
    else fvData[fvid][fvBodyFixed] = true;
    gFactionComponentStock[factionid] -= amount;
    new newStatus = (fvData[fvid][fvEngineFixed] && fvData[fvid][fvBodyFixed]) ? FACTION_VEHICLE_AVAILABLE : FACTION_VEHICLE_BROKEN;
    fvData[fvid][fvStatus] = newStatus;
    new updateQuery[384];
    mysql_format(g_SQL, updateQuery, sizeof(updateQuery), "UPDATE faction_vehicles SET engine_fixed = %d, body_fixed = %d, status = %d WHERE vehicle_id = %d",
        fvData[fvid][fvEngineFixed], fvData[fvid][fvBodyFixed], newStatus, fvData[fvid][fvDBID]);
    mysql_tquery(g_SQL, updateQuery);
    if (IsPlayerConnected(playerid))
    {
        if (newStatus == FACTION_VEHICLE_AVAILABLE) Info(playerid, "Engine dan Body selesai diperbaiki. Kendaraan kembali AVAILABLE di Garage.");
        else Info(playerid, "Repair berhasil. Selesaikan satu service lagi agar kendaraan kembali AVAILABLE.");
        FactionVehicle_ShowBrokeList(playerid, factionid);
    }
    return 1;
}
stock FactionVehicle_OnDeath(vehicleid, killerid)
{
    #pragma unused killerid
    new fvid = FactionVehicle_FindByVehicle(vehicleid);
    if (fvid == -1) return 0;
    new Float:health;
    GetVehicleHealth(vehicleid, health);
    if (health > 2000.0) health = 2000.0;
    if (health > 0.0) health *= -1.0;
    new engineCost = floatround(health, floatround_round) / 10 + 100;
    new panels, doors, lights, tires;
    GetVehicleDamageStatus(vehicleid, panels, doors, lights, tires);
    new bodyCost = (panels / 1000000) + (lights / 2) + ((doors != 0) ? (5) : (0)) + 20;
    fvData[fvid][fvVeh] = 0;
    fvData[fvid][fvStatus] = FACTION_VEHICLE_BROKEN;
    fvData[fvid][fvEngineCost] = engineCost;
    fvData[fvid][fvBodyCost] = bodyCost;
    fvData[fvid][fvEngineFixed] = false;
    fvData[fvid][fvBodyFixed] = false;
    new query[512];
    mysql_format(g_SQL, query, sizeof(query), "UPDATE faction_vehicles SET status = %d, engine_cost = %d, body_cost = %d, engine_fixed = 0, body_fixed = 0 WHERE vehicle_id = %d",
        FACTION_VEHICLE_BROKEN, engineCost, bodyCost, fvData[fvid][fvDBID]);
    mysql_tquery(g_SQL, query);
    DestroyVehicle(vehicleid);
    return 1;
}
stock FactionVehicle_OnPlayerStateChange(playerid, newstate, oldstate)
{
    #pragma unused oldstate
    if (newstate != PLAYER_STATE_DRIVER) return 1;
    new vehicleid = GetPlayerVehicleID(playerid), fvid = FactionVehicle_FindByVehicle(vehicleid);
    if (fvid == -1) return 1;
    format(fvData[fvid][fvLastDriver], 25, "%s", pData[playerid][pName]);
    new query[192];
    mysql_format(g_SQL, query, sizeof(query), "UPDATE faction_vehicles SET last_driver = '%e' WHERE vehicle_id = %d", fvData[fvid][fvLastDriver], fvData[fvid][fvDBID]);
    mysql_tquery(g_SQL, query);
    return 1;
}
CMD:fbrokeunit(playerid, params[])
{
    #pragma unused params
    new factionid = pData[playerid][pFaction];
    if (!FactionCore_IsEnabled(factionid)) return Error(playerid, "Anda bukan anggota faction aktif.");
    if (!FactionRank_HasPermission(playerid, "vehicle.brokeunit")) return Error(playerid, "Rank Anda tidak memiliki permission Broke Unit.");
    if (!FactionVehicle_IsAtGarage(playerid, factionid)) return Error(playerid, "Anda harus berada di Garage faction Anda untuk membuka Broke Unit.");
    return FactionVehicle_ShowBrokeList(playerid, factionid);
}

CMD:fspawnveh(playerid, params[])
{
    new factionid = pData[playerid][pFaction];
    if (!FactionCore_IsEnabled(factionid)) return Error(playerid, "Anda bukan anggota faction aktif.");
    foreach (new svid : SVPoint)
    {
        if (svData[svid][svType] == factionid &&
            IsPlayerInRangeOfPoint(playerid, 3.5, svData[svid][svPosX], svData[svid][svPosY], svData[svid][svPosZ]))
            return FactionVehicle_ShowList(playerid, factionid);
    }
    return Error(playerid, "Anda harus berada di titik Garage milik faction Anda.");
}
CMD:fdespawnveh(playerid, params[])
{
    if (GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
        return Error(playerid, "Anda harus menjadi pengemudi kendaraan faction.");
    new factionid = pData[playerid][pFaction];
    if (!FactionCore_IsEnabled(factionid)) return Error(playerid, "Anda bukan anggota faction aktif.");
    new atGarage;
    foreach (new svid : SVPoint)
    {
        if (svData[svid][svType] == factionid &&
            IsPlayerInRangeOfPoint(playerid, 3.5, svData[svid][svPosX], svData[svid][svPosY], svData[svid][svPosZ]))
        {
            atGarage = 1;
            break;
        }
    }
    if (!atGarage) return Error(playerid, "Kembalikan kendaraan di Garage milik faction Anda.");
    new returnedVehicleID = GetPlayerVehicleID(playerid);
    new fvid = FactionVehicle_FindByVehicle(returnedVehicleID);
    if (fvid == -1 || fvData[fvid][fvFaction] != factionid)
        return Error(playerid, "Kendaraan ini bukan kendaraan terdaftar milik faction Anda.");
    new vehicleName[81];
    format(vehicleName, sizeof(vehicleName), "%s", fvData[fvid][fvName]);
    RemovePlayerFromVehicle(playerid);
    DestroyVehicle(returnedVehicleID);
    fvData[fvid][fvVeh] = 0;
    fvData[fvid][fvStatus] = FACTION_VEHICLE_AVAILABLE;
    new statusQuery[128];
    mysql_format(g_SQL, statusQuery, sizeof(statusQuery),
        "UPDATE faction_vehicles SET status = %d WHERE vehicle_id = %d",
        FACTION_VEHICLE_AVAILABLE, fvData[fvid][fvDBID]);
    mysql_tquery(g_SQL, statusQuery);
    Info(playerid, "Kendaraan %s berhasil dikembalikan ke Garage dan sekarang AVAILABLE.", vehicleName);
    return 1;
}
