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
    fvVeh
}
new fvData[MAX_FACTIONVEH][E_FACTIONVEH], Iterator:FactionVeh<MAX_FACTIONVEH>;
new gFactionVehicleMenuIndex[MAX_PLAYERS][MAX_FACTIONVEH];
new gFactionVehicleMenuCount[MAX_PLAYERS];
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
        "SELECT vehicle_id, faction_id, vehicle_name, model_id, color1, color2, pos_x, pos_y, pos_z, pos_a, virtual_world, interior, enabled FROM faction_vehicles ORDER BY vehicle_id ASC",
        "FactionVehicle_OnLoaded");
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
        if (fvData[fvid][fvFaction] != factionid || !fvData[fvid][fvEnabled] || fvData[fvid][fvVeh] != 0) continue;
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
    if (fvData[fvid][fvVeh] != 0) return Error(playerid, "Kendaraan sedang digunakan anggota lain.");
    new vehicleid = CreateVehicle(fvData[fvid][fvModel], fvData[fvid][fvPosX], fvData[fvid][fvPosY],
        fvData[fvid][fvPosZ], fvData[fvid][fvPosA], fvData[fvid][fvColor1], fvData[fvid][fvColor2], -1);
    if (vehicleid == INVALID_VEHICLE_ID)
        return Error(playerid, "Kendaraan gagal di-spawn. Periksa kapasitas kendaraan server.");
    SetVehicleVirtualWorld(vehicleid, fvData[fvid][fvWorld]);
    LinkVehicleToInterior(vehicleid, fvData[fvid][fvInterior]);
    fvData[fvid][fvVeh] = vehicleid;
    PutPlayerInVehicle(playerid, vehicleid, 0);
    Info(playerid, "Kendaraan %s berhasil dikeluarkan dari Garage.", fvData[fvid][fvName]);
    return 1;
}
public FactionVehicle_DialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (dialogid != DIALOG_FACTION_VEHICLE_LIST) return 0;
    if (!response) return 1;
    if (listitem < 0 || listitem >= gFactionVehicleMenuCount[playerid]) return 1;
    if (!FactionCore_IsEnabled(pData[playerid][pFaction])) return Error(playerid, "Faction Anda tidak aktif.");
    return FactionVehicle_Spawn(playerid, gFactionVehicleMenuIndex[playerid][listitem]);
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
    Info(playerid, "Kendaraan %s berhasil dikembalikan ke Garage dan sekarang AVAILABLE.", vehicleName);
    return 1;
}
