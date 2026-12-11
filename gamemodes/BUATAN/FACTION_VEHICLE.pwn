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
#define DIALOG_FACTION_VEHICLE_ADMIN_LIST 31303
#define DIALOG_FACTION_VEHICLE_ADMIN_DETAIL 31304
#define DIALOG_FACTION_VEHICLE_ADMIN_RENAME 31305
#define DIALOG_FACTION_VEHICLE_ADMIN_MODEL 31306
#define DIALOG_FACTION_VEHICLE_ADMIN_COLOR 31307
#define DIALOG_FACTION_VEHICLE_ADMIN_DELETE 31308
#define DIALOG_FACTION_VEHICLE_ADMIN_MODSHOP 31309
#define DIALOG_FACTION_VEHICLE_ADMIN_MODSET 31310
#define DIALOG_FACTION_VEHICLE_ADMIN_PAINTJOB 31311
#define DIALOG_FACTION_VEHICLE_ADMIN_MODIF 31312
#define DIALOG_FACTION_VEHICLE_ADMIN_ATTACH_MODEL 31313
#define MAX_FACTION_VEHICLE_ATTACHMENTS 4
#define FACTION_VEHICLE_AVAILABLE 0
#define FACTION_VEHICLE_IN_USE 1
#define FACTION_VEHICLE_BROKEN 2
#define MAX_FACTION_VEHICLE_MOD_SLOTS 17

enum E_FACTIONVEH
{
    fvDBID,
    fvFaction,
    fvName[81],
    fvModel,
    fvColor1,
    fvColor2,
    fvPaintjob,
    Float:fvPosX,
    Float:fvPosY,
    Float:fvPosZ,
    Float:fvPosA,
    fvWorld,
    fvInterior,
    fvEnabled,
    fvVeh,
    Text3D:fvLabel,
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
new gFactionVehicleAdminIndex[MAX_PLAYERS][MAX_FACTIONVEH];
new gFactionVehicleAdminCount[MAX_PLAYERS];
new gFactionVehicleAdminFaction[MAX_PLAYERS];
new gFactionVehicleAdminSelected[MAX_PLAYERS];
new gFVAdminSlot[MAX_PLAYERS];
new gFactionVehicleMods[MAX_FACTIONVEH][MAX_FACTION_VEHICLE_MOD_SLOTS];
new bool:gFactionVehicleModsLoaded;
new bool:gFVAttachLoaded;
new bool:gFactionVehicleLoaded;
enum E_FACTION_VEHICLE_ATTACHMENT
{
    fvaModel,
    Float:fvaX,
    Float:fvaY,
    Float:fvaZ,
    Float:fvaRX,
    Float:fvaRY,
    Float:fvaRZ,
    STREAMER_TAG_OBJECT:fvaObject
}
new gFactionVehicleAttachments[MAX_FACTIONVEH][MAX_FACTION_VEHICLE_ATTACHMENTS][E_FACTION_VEHICLE_ATTACHMENT];
new gFVEditorPreview[MAX_PLAYERS];
new gFVEditorFVID[MAX_PLAYERS];
new gFVEditorSlot[MAX_PLAYERS];
new gFVEditorModel[MAX_PLAYERS];
new bool:gFVEditorActive[MAX_PLAYERS];
new STREAMER_TAG_OBJECT:gFVEditorObject[MAX_PLAYERS];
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

#define MAX_FACTION_BOXES 1000
#define FACTION_BOX_CARRIED 0
#define FACTION_BOX_LOADED 1
#define FACTION_BOX_DELIVERING 2
#define FACTION_BOX_DELIVERED 3
#define FACTION_BOX_PENDING 4
#define FACTION_BOX_OBJECT 1271
#define FACTION_FLATBED_MODEL 455
new Iterator:FactionBoxIter<MAX_FACTION_BOXES>;

enum E_FACTION_BOX
{
    fbDBID,
    fbFaction,
    fbBuyer,
    fbAmount,
    fbStatus,
    fbVehicleDBID,
    fbDeliveryID,
    bool:fbPending
}
new fbData[MAX_FACTION_BOXES][E_FACTION_BOX];
new STREAMER_TAG_OBJECT:fbVisual[MAX_FACTION_BOXES];
new bool:gFactionBuyPending[MAX_PLAYERS];
new gFactionBoxAttachSlot[MAX_PLAYERS];
new gFactionBuySlot[MAX_PLAYERS], gFactionBuyFaction[MAX_PLAYERS];
new gFactionBuyAmount[MAX_PLAYERS], gFactionBuyCost[MAX_PLAYERS], gFactionBuyBuyer[MAX_PLAYERS];
new gFactionDeliveryPlayer, gFactionDeliveryBuyer, gFactionDeliveryFaction, gFactionDeliveryAmount;
new gFactionDeliveryPending;
new bool:gFactionCargoPending[MAX_FACTIONVEH];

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
        if (FactionCore_CanShareType(factionid, svData[svid][svType])) Svpoint_Refresh(svid);
    return 1;
}
stock FactionVeh_RefreshAll()
{
    foreach (new svid : SVPoint) Svpoint_Refresh(svid);
    return 1;
}

stock FactionVehicle_Load()
{
    gFactionVehicleLoaded = false;
    gFactionVehicleModsLoaded = false;
    gFVAttachLoaded = false;
    mysql_tquery(g_SQL,
        "SELECT vehicle_id, faction_id, vehicle_name, model_id, color1, color2, paintjob, pos_x, pos_y, pos_z, pos_a, virtual_world, interior, enabled, status, last_driver, engine_cost, body_cost, engine_fixed, body_fixed FROM faction_vehicles ORDER BY vehicle_id ASC",
        "FactionVehicle_OnLoaded");
    mysql_tquery(g_SQL,
        "INSERT IGNORE INTO faction_component_stock (faction_id, component_stock) SELECT faction_id, 0 FROM factions",
        "FactionVeh_OnStockCreated");
    return 1;
}
function FactionVeh_OnStockCreated()
{
    FactionSupply_Load();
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
        cache_get_value_name_int(row, "paintjob", fvData[fvid][fvPaintjob]);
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
    gFactionVehicleLoaded = true;
    FactionVehicle_LoadMods();
    printf("[Faction Vehicle] Loaded %d registered vehicles.", Iter_Count(FactionVeh));
    return 1;
}

stock FactionVehicle_ShowAdminList(playerid, factionid)
{
    if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
    if (!FactionCore_IsKnown(factionid)) return Error(playerid, "Faction ID tidak ditemukan.");
    if (!gFactionVehicleLoaded) return Error(playerid, "Data kendaraan faction masih dimuat. Coba lagi sebentar.");

    gFactionVehicleAdminFaction[playerid] = factionid;
    gFactionVehicleAdminCount[playerid] = 0;
    new list[8192], line[192], title[96];
    format(list, sizeof(list), "Vehicle\tModel\tStatus\tEnabled\tID\n");
    foreach (new fvid : FactionVeh)
    {
        if (fvData[fvid][fvFaction] != factionid) continue;
        new statusName[16], modelName[48];
        switch (fvData[fvid][fvStatus])
        {
            case FACTION_VEHICLE_AVAILABLE: format(statusName, sizeof(statusName), "AVAILABLE");
            case FACTION_VEHICLE_IN_USE: format(statusName, sizeof(statusName), "IN_USE");
            case FACTION_VEHICLE_BROKEN: format(statusName, sizeof(statusName), "BROKEN");
            default: format(statusName, sizeof(statusName), "UNKNOWN");
        }
        format(modelName, sizeof(modelName), "%s", GetVehicleModelName(fvData[fvid][fvModel]));
        format(line, sizeof(line), "%s\t%s\t%s\t%s\t%d\n",
            fvData[fvid][fvName], modelName, statusName,
            fvData[fvid][fvEnabled] ? ("ON") : ("OFF"), fvData[fvid][fvDBID]);
        if (strlen(list) + strlen(line) >= sizeof(list) - 1) break;
        strcat(list, line, sizeof(list));
        gFactionVehicleAdminIndex[playerid][gFactionVehicleAdminCount[playerid]++] = fvid;
    }
    if (!gFactionVehicleAdminCount[playerid])
        return Error(playerid, "Belum ada kendaraan terdaftar untuk faction ini.");
    FactionCore_GetName(factionid, title, sizeof(title));
    new dialogTitle[128];
    format(dialogTitle, sizeof(dialogTitle), "%s - Vehicle Editor", title);
    return ShowPlayerDialog(playerid, DIALOG_FACTION_VEHICLE_ADMIN_LIST,
        DIALOG_STYLE_TABLIST_HEADERS, dialogTitle, list, "Edit", "Close");
}

stock FactionVehicle_ShowAdminDetail(playerid, fvid)
{
    if (!Iter_Contains(FactionVeh, fvid)) return Error(playerid, "Data kendaraan tidak ditemukan.");
    if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
    gFactionVehicleAdminSelected[playerid] = fvid;
    new list[512], title[128];
    format(title, sizeof(title), "%s | Vehicle ID %d", fvData[fvid][fvName], fvData[fvid][fvDBID]);
    format(list, sizeof(list),
        "Rename Vehicle\nChange Model\nChange Colors\nSet Spawn Location\nEnable / Disable\nDelete Vehicle\nModshop\nModif");
    return ShowPlayerDialog(playerid, DIALOG_FACTION_VEHICLE_ADMIN_DETAIL,
        DIALOG_STYLE_LIST, title, list, "Select", "Back");
}

function FactionVehicle_AdminRenameDone(playerid, fvid, const vehicleName[])
{
    if (!Iter_Contains(FactionVeh, fvid)) return 1;
    format(fvData[fvid][fvName], 81, "%s", vehicleName);
    if (IsPlayerConnected(playerid))
    {
        Info(playerid, "Nama kendaraan berhasil diperbarui.");
        FactionVehicle_ShowAdminDetail(playerid, fvid);
    }
    return 1;
}

function FactionVehicle_AdminModelDone(playerid, fvid, modelid)
{
    if (!Iter_Contains(FactionVeh, fvid)) return 1;
    fvData[fvid][fvModel] = modelid;
    if (IsPlayerConnected(playerid))
    {
        Info(playerid, "Model kendaraan berhasil diperbarui.");
        FactionVehicle_ShowAdminDetail(playerid, fvid);
    }
    return 1;
}

function FactionVehicle_AdminColorDone(playerid, fvid, color1, color2)
{
    if (!Iter_Contains(FactionVeh, fvid)) return 1;
    fvData[fvid][fvColor1] = color1;
    fvData[fvid][fvColor2] = color2;
    if (IsPlayerConnected(playerid))
    {
        Info(playerid, "Warna kendaraan berhasil diperbarui.");
        FactionVehicle_ShowAdminDetail(playerid, fvid);
    }
    return 1;
}

function FactionVehicle_AdminSpawnDone(playerid, fvid, Float:x, Float:y, Float:z, Float:a, world, interior)
{
    if (!Iter_Contains(FactionVeh, fvid)) return 1;
    fvData[fvid][fvPosX] = x;
    fvData[fvid][fvPosY] = y;
    fvData[fvid][fvPosZ] = z;
    fvData[fvid][fvPosA] = a;
    fvData[fvid][fvWorld] = world;
    fvData[fvid][fvInterior] = interior;
    if (IsPlayerConnected(playerid))
    {
        Info(playerid, "Lokasi spawn kendaraan berhasil disimpan.");
        FactionVehicle_ShowAdminDetail(playerid, fvid);
    }
    return 1;
}

function FactionVehicle_AdminEnabledDone(playerid, fvid, enabled)
{
    if (!Iter_Contains(FactionVeh, fvid)) return 1;
    fvData[fvid][fvEnabled] = enabled;
    if (IsPlayerConnected(playerid))
    {
        Info(playerid, "Status kendaraan berhasil diperbarui.");
        FactionVehicle_ShowAdminDetail(playerid, fvid);
    }
    return 1;
}

function FactionVehicle_AdminDeleteDone(playerid, fvid)
{
    if (!Iter_Contains(FactionVeh, fvid)) return 1;
    if (cache_affected_rows() < 1)
    {
        if (IsPlayerConnected(playerid)) Error(playerid, "Kendaraan tidak dapat dihapus dari database.");
        return 1;
    }
    if (fvData[fvid][fvVeh] != 0 && IsValidVehicle(fvData[fvid][fvVeh]))
        DestroyVehicle(fvData[fvid][fvVeh]);
    fvData[fvid][fvVeh] = 0;
    fvData[fvid][fvDBID] = 0;
    Iter_Remove(FactionVeh, fvid);
    if (IsPlayerConnected(playerid))
    {
        Info(playerid, "Kendaraan berhasil dihapus dari Garage faction.");
        FactionVehicle_ShowAdminList(playerid, gFactionVehicleAdminFaction[playerid]);
    }
    return 1;
}


stock FactionVehicle_FindByDBID(vehicleDBID)
{
    foreach (new fvid : FactionVeh)
        if (fvData[fvid][fvDBID] == vehicleDBID) return fvid;
    return -1;
}

stock FactionVehicle_LoadMods()
{
    for (new fvid = 0; fvid < MAX_FACTIONVEH; fvid++)
        for (new slot = 0; slot < MAX_FACTION_VEHICLE_MOD_SLOTS; slot++)
            gFactionVehicleMods[fvid][slot] = 0;
    mysql_tquery(g_SQL,
        "SELECT vehicle_id, slot_id, component_id FROM faction_vehicle_mods ORDER BY vehicle_id, slot_id",
        "FactionVehicle_ModsLoaded");
    return 1;
}

function FactionVehicle_ModsLoaded()
{
    new rows = cache_num_rows();
    for (new row; row < rows; row++)
    {
        new vehicleDBID, slot, component;
        cache_get_value_name_int(row, "vehicle_id", vehicleDBID);
        cache_get_value_name_int(row, "slot_id", slot);
        cache_get_value_name_int(row, "component_id", component);
        new fvid = FactionVehicle_FindByDBID(vehicleDBID);
        if (fvid == -1 || slot < 0 || slot >= MAX_FACTION_VEHICLE_MOD_SLOTS) continue;
        gFactionVehicleMods[fvid][slot] = component;
    }
    gFactionVehicleModsLoaded = true;
    FactionVehicle_LoadAttachments();
    printf("[Faction Vehicle] Loaded persistent Modshop data.");
    return 1;
}

stock FactionVehicle_ApplyMods(vehicleid, fvid)
{
    if (!IsValidVehicle(vehicleid) || !Iter_Contains(FactionVeh, fvid)) return 0;
    ChangeVehicleColor(vehicleid, fvData[fvid][fvColor1], fvData[fvid][fvColor2]);
    if (fvData[fvid][fvPaintjob] >= 0 && fvData[fvid][fvPaintjob] <= 2)
        ChangeVehiclePaintjob(vehicleid, fvData[fvid][fvPaintjob]);
    for (new slot; slot < MAX_FACTION_VEHICLE_MOD_SLOTS; slot++)
        if (gFactionVehicleMods[fvid][slot] > 0)
            AddVehicleComponent(vehicleid, gFactionVehicleMods[fvid][slot]);
    return 1;
}

stock FactionVehicle_ShowModshop(playerid, fvid)
{
    if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
    if (!Iter_Contains(FactionVeh, fvid)) return Error(playerid, "Data kendaraan tidak ditemukan.");
    if (!gFactionVehicleModsLoaded) return Error(playerid, "Data Modshop masih dimuat atau migration belum tersedia.");
    if (fvData[fvid][fvVeh] != 0 || fvData[fvid][fvStatus] != FACTION_VEHICLE_AVAILABLE)
        return Error(playerid, "Kendaraan harus AVAILABLE sebelum konfigurasi Modshop diubah.");

    new list[2048], line[96], title[96], slotName[24];
    format(list, sizeof(list), "Paintjob\t%d\n", fvData[fvid][fvPaintjob]);
    for (new slot; slot < MAX_FACTION_VEHICLE_MOD_SLOTS; slot++)
    {
        switch (slot)
        {
            case 0: format(slotName, sizeof(slotName), "Spoiler");
            case 1: format(slotName, sizeof(slotName), "Hood");
            case 2: format(slotName, sizeof(slotName), "Roof");
            case 3: format(slotName, sizeof(slotName), "Side Skirt");
            case 4: format(slotName, sizeof(slotName), "Lamps");
            case 5: format(slotName, sizeof(slotName), "Nitro");
            case 6: format(slotName, sizeof(slotName), "Exhaust");
            case 7: format(slotName, sizeof(slotName), "Wheels");
            case 8: format(slotName, sizeof(slotName), "Stereo");
            case 9: format(slotName, sizeof(slotName), "Hydraulics");
            case 10: format(slotName, sizeof(slotName), "Front Bumper");
            case 11: format(slotName, sizeof(slotName), "Rear Bumper");
            case 12: format(slotName, sizeof(slotName), "Vent Right");
            case 13: format(slotName, sizeof(slotName), "Vent Left");
            case 14: format(slotName, sizeof(slotName), "Slot 14");
            case 15: format(slotName, sizeof(slotName), "Slot 15");
            case 16: format(slotName, sizeof(slotName), "Slot 16");
        }
        format(line, sizeof(line), "%s\t%d\n", slotName, gFactionVehicleMods[fvid][slot]);
        strcat(list, line, sizeof(list));
    }
    format(title, sizeof(title), "%s - Modshop", fvData[fvid][fvName]);
    return ShowPlayerDialog(playerid, DIALOG_FACTION_VEHICLE_ADMIN_MODSHOP,
        DIALOG_STYLE_TABLIST_HEADERS, title, list, "Edit", "Back");
}

function FactionVehicle_ModSaved(playerid, fvid, slot, component)
{
    if (mysql_errno(g_SQL) != 0)
    {
        if (IsPlayerConnected(playerid))
        {
            Error(playerid, "Database gagal menyimpan perubahan Modshop.");
            if (Iter_Contains(FactionVeh, fvid)) FactionVehicle_ShowModshop(playerid, fvid);
        }
        return 1;
    }
    if (Iter_Contains(FactionVeh, fvid) && slot >= 0 && slot < MAX_FACTION_VEHICLE_MOD_SLOTS)
        gFactionVehicleMods[fvid][slot] = component;
    if (IsPlayerConnected(playerid))
    {
        if (component) Info(playerid, "Komponen Modshop berhasil disimpan.");
        else Info(playerid, "Komponen Modshop berhasil dihapus.");
        FactionVehicle_ShowModshop(playerid, fvid);
    }
    return 1;
}

function FactionVehicle_PaintjobSaved(playerid, fvid, paintjob)
{
    if (mysql_errno(g_SQL) != 0)
    {
        if (IsPlayerConnected(playerid))
        {
            Error(playerid, "Database gagal menyimpan perubahan Paintjob.");
            if (Iter_Contains(FactionVeh, fvid)) FactionVehicle_ShowModshop(playerid, fvid);
        }
        return 1;
    }
    if (Iter_Contains(FactionVeh, fvid))
        fvData[fvid][fvPaintjob] = paintjob;
    if (IsPlayerConnected(playerid))
    {
        Info(playerid, "Paintjob kendaraan berhasil disimpan.");
        FactionVehicle_ShowModshop(playerid, fvid);
    }
    return 1;
}


stock FactionVehicle_LoadAttachments()
{
    for (new fvid; fvid < MAX_FACTIONVEH; fvid++)
    {
        for (new slot; slot < MAX_FACTION_VEHICLE_ATTACHMENTS; slot++)
        {
            gFactionVehicleAttachments[fvid][slot][fvaModel] = 0;
            gFactionVehicleAttachments[fvid][slot][fvaX] = 0.0;
            gFactionVehicleAttachments[fvid][slot][fvaY] = 0.0;
            gFactionVehicleAttachments[fvid][slot][fvaZ] = 0.0;
            gFactionVehicleAttachments[fvid][slot][fvaRX] = 0.0;
            gFactionVehicleAttachments[fvid][slot][fvaRY] = 0.0;
            gFactionVehicleAttachments[fvid][slot][fvaRZ] = 0.0;
            gFactionVehicleAttachments[fvid][slot][fvaObject] = STREAMER_TAG_OBJECT:INVALID_STREAMER_ID;
        }
    }
    mysql_tquery(g_SQL,
        "SELECT vehicle_id, slot_id, model_id, offset_x, offset_y, offset_z, rotation_x, rotation_y, rotation_z FROM faction_vehicle_attachments ORDER BY vehicle_id, slot_id",
        "FactionVeh_AttachmentsLoaded");
    return 1;
}

function FactionVeh_AttachmentsLoaded()
{
    new rows = cache_num_rows();
    for (new row; row < rows; row++)
    {
        new vehicleDBID, slot, modelid;
        cache_get_value_name_int(row, "vehicle_id", vehicleDBID);
        cache_get_value_name_int(row, "slot_id", slot);
        cache_get_value_name_int(row, "model_id", modelid);
        new fvid = FactionVehicle_FindByDBID(vehicleDBID);
        if (fvid == -1 || slot < 0 || slot >= MAX_FACTION_VEHICLE_ATTACHMENTS) continue;
        gFactionVehicleAttachments[fvid][slot][fvaModel] = modelid;
        cache_get_value_name_float(row, "offset_x", gFactionVehicleAttachments[fvid][slot][fvaX]);
        cache_get_value_name_float(row, "offset_y", gFactionVehicleAttachments[fvid][slot][fvaY]);
        cache_get_value_name_float(row, "offset_z", gFactionVehicleAttachments[fvid][slot][fvaZ]);
        cache_get_value_name_float(row, "rotation_x", gFactionVehicleAttachments[fvid][slot][fvaRX]);
        cache_get_value_name_float(row, "rotation_y", gFactionVehicleAttachments[fvid][slot][fvaRY]);
        cache_get_value_name_float(row, "rotation_z", gFactionVehicleAttachments[fvid][slot][fvaRZ]);
    }
    gFVAttachLoaded = true;
    printf("[Faction Vehicle] Loaded persistent vehicle attachments.");
    return 1;
}

stock FactionVehicle_ClearAttachments(fvid)
{
    if (fvid < 0 || fvid >= MAX_FACTIONVEH) return 0;
    for (new slot; slot < MAX_FACTION_VEHICLE_ATTACHMENTS; slot++)
    {
        if (IsValidDynamicObject(gFactionVehicleAttachments[fvid][slot][fvaObject]))
            DestroyDynamicObject(gFactionVehicleAttachments[fvid][slot][fvaObject]);
        gFactionVehicleAttachments[fvid][slot][fvaObject] = STREAMER_TAG_OBJECT:INVALID_STREAMER_ID;
    }
    return 1;
}

stock FactionVehicle_ApplyAttachments(vehicleid, fvid)
{
    if (!IsValidVehicle(vehicleid)) return 0;
    if (fvid < 0 || fvid >= MAX_FACTIONVEH || !Iter_Contains(FactionVeh, fvid)) return 0;
    FactionVehicle_ClearAttachments(fvid);
    for (new slot; slot < MAX_FACTION_VEHICLE_ATTACHMENTS; slot++)
    {
        new modelid = gFactionVehicleAttachments[fvid][slot][fvaModel];
        if (modelid <= 0) continue;
        gFactionVehicleAttachments[fvid][slot][fvaObject] =
            CreateDynamicObject(modelid, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
        if (IsValidDynamicObject(gFactionVehicleAttachments[fvid][slot][fvaObject]))
        {
            AttachDynamicObjectToVehicle(
                gFactionVehicleAttachments[fvid][slot][fvaObject], vehicleid,
                gFactionVehicleAttachments[fvid][slot][fvaX],
                gFactionVehicleAttachments[fvid][slot][fvaY],
                gFactionVehicleAttachments[fvid][slot][fvaZ],
                gFactionVehicleAttachments[fvid][slot][fvaRX],
                gFactionVehicleAttachments[fvid][slot][fvaRY],
                gFactionVehicleAttachments[fvid][slot][fvaRZ]);
        }
    }
    return 1;
}

stock FactionVehicle_ClearEditor(playerid)
{
    if (gFVEditorActive[playerid] && IsValidDynamicObject(gFVEditorObject[playerid]))
        DestroyDynamicObject(gFVEditorObject[playerid]);
    gFVEditorObject[playerid] = STREAMER_TAG_OBJECT:INVALID_STREAMER_ID;
    if (gFVEditorPreview[playerid] != 0 && IsValidVehicle(gFVEditorPreview[playerid]))
        DestroyVehicle(gFVEditorPreview[playerid]);
    gFVEditorPreview[playerid] = 0;
    gFVEditorFVID[playerid] = -1;
    gFVEditorSlot[playerid] = -1;
    gFVEditorModel[playerid] = 0;
    gFVEditorActive[playerid] = false;
    return 1;
}

stock FactionVehicle_ShowModif(playerid, fvid)
{
    if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
    if (!Iter_Contains(FactionVeh, fvid)) return Error(playerid, "Data kendaraan tidak ditemukan.");
    if (!gFVAttachLoaded) return Error(playerid, "Data Modif masih dimuat atau migration belum tersedia.");
    new list[512], line[96], title[96];
    format(list, sizeof(list), "Slot\tObject Model\n");
    for (new slot; slot < MAX_FACTION_VEHICLE_ATTACHMENTS; slot++)
    {
        format(line, sizeof(line), "Attachment %d\t%d\n", slot + 1,
            gFactionVehicleAttachments[fvid][slot][fvaModel]);
        strcat(list, line, sizeof(list));
    }
    format(title, sizeof(title), "%s - Modif", fvData[fvid][fvName]);
    return ShowPlayerDialog(playerid, DIALOG_FACTION_VEHICLE_ADMIN_MODIF,
        DIALOG_STYLE_TABLIST_HEADERS, title, list, "Edit", "Back");
}

stock FactionVeh_BeginAttachEdit(playerid, fvid, slot, modelid)
{
    if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
    if (!Iter_Contains(FactionVeh, fvid)) return Error(playerid, "Data kendaraan tidak ditemukan.");
    if (fvData[fvid][fvVeh] != 0 || fvData[fvid][fvStatus] != FACTION_VEHICLE_AVAILABLE)
        return Error(playerid, "Kendaraan harus AVAILABLE sebelum Modif diubah.");
    if (!FactionVehicle_IsAtGarage(playerid, fvData[fvid][fvFaction]))
        return Error(playerid, "Modif kendaraan hanya dapat diedit di Garage faction yang sesuai.");
    if (GetPlayerState(playerid) != PLAYER_STATE_ONFOOT)
        return Error(playerid, "Turun dari kendaraan sebelum membuka editor Modif.");
    if (gFVEditorActive[playerid])
        return Error(playerid, "Editor Modif lain masih aktif.");
    if (slot < 0 || slot >= MAX_FACTION_VEHICLE_ATTACHMENTS || modelid < 1 || modelid > 20000)
        return Error(playerid, "Slot atau model object tidak valid.");

    new Float:x, Float:y, Float:z;
    new world = GetPlayerVirtualWorld(playerid), interior = GetPlayerInterior(playerid);
    GetPlayerPos(playerid, x, y, z);
    x += 5.0;
    new preview = CreateVehicle(fvData[fvid][fvModel], x, y, z, 0.0,
        fvData[fvid][fvColor1], fvData[fvid][fvColor2], -1);
    if (preview == INVALID_VEHICLE_ID) return Error(playerid, "Preview kendaraan gagal dibuat.");
    SetVehicleVirtualWorld(preview, world);
    LinkVehicleToInterior(preview, interior);

    new Float:objectX = x + gFactionVehicleAttachments[fvid][slot][fvaX];
    new Float:objectY = y + gFactionVehicleAttachments[fvid][slot][fvaY];
    new Float:objectZ = z + gFactionVehicleAttachments[fvid][slot][fvaZ];
    new STREAMER_TAG_OBJECT:objectid = CreateDynamicObject(modelid, objectX, objectY, objectZ,
        gFactionVehicleAttachments[fvid][slot][fvaRX],
        gFactionVehicleAttachments[fvid][slot][fvaRY],
        gFactionVehicleAttachments[fvid][slot][fvaRZ], world, interior);
    if (!IsValidDynamicObject(objectid))
    {
        DestroyVehicle(preview);
        return Error(playerid, "Object preview gagal dibuat.");
    }

    gFVEditorPreview[playerid] = preview;
    gFVEditorFVID[playerid] = fvid;
    gFVEditorSlot[playerid] = slot;
    gFVEditorModel[playerid] = modelid;
    gFVEditorObject[playerid] = objectid;
    gFVEditorActive[playerid] = true;
    if (!EditDynamicObject(playerid, objectid))
    {
        FactionVehicle_ClearEditor(playerid);
        return Error(playerid, "Editor object tidak dapat dibuka.");
    }
    Info(playerid, "Atur posisi dan rotasi object. Simpan dengan memilih tombol Save.");
    return 1;
}

function FactionVehicle_AttachmentSaved(playerid, fvid, slot, modelid, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz)
{
    if (mysql_errno(g_SQL) != 0)
    {
        if (IsPlayerConnected(playerid))
        {
            Error(playerid, "Database gagal menyimpan perubahan Attachment kendaraan.");
            if (Iter_Contains(FactionVeh, fvid)) FactionVehicle_ShowModif(playerid, fvid);
        }
        return 1;
    }
    if (fvid < 0 || fvid >= MAX_FACTIONVEH) return 1;
    if (slot < 0 || slot >= MAX_FACTION_VEHICLE_ATTACHMENTS) return 1;
    if (!Iter_Contains(FactionVeh, fvid)) return 1;
    {
        gFactionVehicleAttachments[fvid][slot][fvaModel] = modelid;
        gFactionVehicleAttachments[fvid][slot][fvaX] = x;
        gFactionVehicleAttachments[fvid][slot][fvaY] = y;
        gFactionVehicleAttachments[fvid][slot][fvaZ] = z;
        gFactionVehicleAttachments[fvid][slot][fvaRX] = rx;
        gFactionVehicleAttachments[fvid][slot][fvaRY] = ry;
        gFactionVehicleAttachments[fvid][slot][fvaRZ] = rz;
        gFactionVehicleAttachments[fvid][slot][fvaObject] = STREAMER_TAG_OBJECT:INVALID_STREAMER_ID;
    }
    if (IsPlayerConnected(playerid))
    {
        Info(playerid, "Modif kendaraan berhasil disimpan.");
        FactionVehicle_ShowModif(playerid, fvid);
    }
    return 1;
}

function FactionVeh_AttachRemoved(playerid, fvid, slot)
{
    if (mysql_errno(g_SQL) != 0)
    {
        if (IsPlayerConnected(playerid))
        {
            Error(playerid, "Database gagal menghapus Attachment kendaraan.");
            if (Iter_Contains(FactionVeh, fvid)) FactionVehicle_ShowModif(playerid, fvid);
        }
        return 1;
    }
    if (fvid < 0 || fvid >= MAX_FACTIONVEH) return 1;
    if (slot < 0 || slot >= MAX_FACTION_VEHICLE_ATTACHMENTS) return 1;
    if (!Iter_Contains(FactionVeh, fvid)) return 1;
    {
        gFactionVehicleAttachments[fvid][slot][fvaModel] = 0;
        gFactionVehicleAttachments[fvid][slot][fvaX] = 0.0;
        gFactionVehicleAttachments[fvid][slot][fvaY] = 0.0;
        gFactionVehicleAttachments[fvid][slot][fvaZ] = 0.0;
        gFactionVehicleAttachments[fvid][slot][fvaRX] = 0.0;
        gFactionVehicleAttachments[fvid][slot][fvaRY] = 0.0;
        gFactionVehicleAttachments[fvid][slot][fvaRZ] = 0.0;
        gFactionVehicleAttachments[fvid][slot][fvaObject] = STREAMER_TAG_OBJECT:INVALID_STREAMER_ID;
    }
    if (IsPlayerConnected(playerid))
    {
        Info(playerid, "Attachment kendaraan berhasil dihapus.");
        FactionVehicle_ShowModif(playerid, fvid);
    }
    return 1;
}

stock FactionVeh_HandleEditObject(playerid, STREAMER_TAG_OBJECT:objectid, response, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz)
{
    if (!gFVEditorActive[playerid] || objectid != gFVEditorObject[playerid]) return 0;
    if (response != EDIT_RESPONSE_FINAL && response != EDIT_RESPONSE_CANCEL) return 1;

    new fvid = gFVEditorFVID[playerid], slot = gFVEditorSlot[playerid], modelid = gFVEditorModel[playerid];
    new preview = gFVEditorPreview[playerid];
    new Float:vx, Float:vy, Float:vz, Float:angle;
    GetVehiclePos(preview, vx, vy, vz);
    GetVehicleZAngle(preview, angle);
    FactionVehicle_ClearEditor(playerid);

    if (response == EDIT_RESPONSE_CANCEL)
    {
        if (IsPlayerConnected(playerid)) FactionVehicle_ShowModif(playerid, fvid);
        return 1;
    }

    new Float:relativeAngle = rz - angle;
    new Float:dx = x - vx, Float:dy = y - vy, Float:dz = z - vz;
    new Float:offsetX = (dx * floatcos(relativeAngle, degrees)) + (dy * floatsin(relativeAngle, degrees));
    new Float:offsetY = (dy * floatcos(relativeAngle, degrees)) - (dx * floatsin(relativeAngle, degrees));
    new query[512];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO faction_vehicle_attachments (vehicle_id, slot_id, model_id, offset_x, offset_y, offset_z, rotation_x, rotation_y, rotation_z) VALUES (%d, %d, %d, %f, %f, %f, %f, %f, %f) ON DUPLICATE KEY UPDATE model_id = VALUES(model_id), offset_x = VALUES(offset_x), offset_y = VALUES(offset_y), offset_z = VALUES(offset_z), rotation_x = VALUES(rotation_x), rotation_y = VALUES(rotation_y), rotation_z = VALUES(rotation_z)",
        fvData[fvid][fvDBID], slot, modelid, offsetX, offsetY, dz, rx, ry, relativeAngle);
    mysql_tquery(g_SQL, query, "FactionVehicle_AttachmentSaved", "iiiiffffff",
        playerid, fvid, slot, modelid, offsetX, offsetY, dz, rx, ry, relativeAngle);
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

stock FactionSupply_ClearVehVisual(fvid)
{
    if (!Iter_Contains(FactionVeh, fvid)) return 0;
    foreach (new visualBoxIndex : FactionBoxIter)
    {
        if (fbData[visualBoxIndex][fbStatus] == FACTION_BOX_LOADED &&
            fbData[visualBoxIndex][fbVehicleDBID] == fvData[fvid][fvDBID] &&
            fbVisual[visualBoxIndex] != INVALID_STREAMER_ID)
        {
            DestroyDynamicObject(fbVisual[visualBoxIndex]);
            fbVisual[visualBoxIndex] = INVALID_STREAMER_ID;
        }
    }
    return 1;
}
stock FactionSupply_CreateVehVisual(fvid)
{
    if (!Iter_Contains(FactionVeh, fvid) || !IsValidVehicle(fvData[fvid][fvVeh])) return 0;
    FactionSupply_ClearVehVisual(fvid);
    new slot;
    foreach (new visualBoxIndex : FactionBoxIter)
    {
        if (fbData[visualBoxIndex][fbStatus] != FACTION_BOX_LOADED ||
            fbData[visualBoxIndex][fbVehicleDBID] != fvData[fvid][fvDBID]) continue;
        new Float:offsetX = ((slot % 2) == 0) ? -0.48 : 0.48;
        new Float:offsetY = -1.20 + (float((slot / 2) % 3) * 0.55);
        fbVisual[visualBoxIndex] = CreateDynamicObject(FACTION_BOX_OBJECT, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
        if (fbVisual[visualBoxIndex] != INVALID_STREAMER_ID)
            AttachDynamicObjectToVehicle(fbVisual[visualBoxIndex], fvData[fvid][fvVeh], offsetX, offsetY, 0.90 + (float(slot / 6) * 0.45), 0.0, 0.0, 0.0);
        slot++;
    }
    return 1;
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
    if (!gFactionVehicleModsLoaded)
    {
        DestroyVehicle(vehicleid);
        return Error(playerid, "Data Modshop belum selesai dimuat. Coba lagi sebentar.");
    }
    FactionVehicle_ApplyMods(vehicleid, fvid);
    if (!gFVAttachLoaded)
    {
        DestroyVehicle(vehicleid);
        return Error(playerid, "Data Modif belum selesai dimuat. Coba lagi sebentar.");
    }
    FactionVehicle_ApplyAttachments(vehicleid, fvid);
    fvData[fvid][fvVeh] = vehicleid;
    FactionSupply_CreateVehVisual(fvid);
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
    if (dialogid == DIALOG_FACTION_VEHICLE_ADMIN_LIST)
    {
        if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
        if (!response) return 1;
        if (listitem < 0 || listitem >= gFactionVehicleAdminCount[playerid]) return 1;
        return FactionVehicle_ShowAdminDetail(playerid, gFactionVehicleAdminIndex[playerid][listitem]);
    }
    if (dialogid == DIALOG_FACTION_VEHICLE_ADMIN_DETAIL)
    {
        if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
        new fvid = gFactionVehicleAdminSelected[playerid];
        if (!Iter_Contains(FactionVeh, fvid) || fvData[fvid][fvFaction] != gFactionVehicleAdminFaction[playerid])
            return Error(playerid, "Data kendaraan tidak valid.");
        if (!response) return FactionVehicle_ShowAdminList(playerid, gFactionVehicleAdminFaction[playerid]);
        switch (listitem)
        {
            case 0:
                return ShowPlayerDialog(playerid, DIALOG_FACTION_VEHICLE_ADMIN_RENAME,
                    DIALOG_STYLE_INPUT, "Rename Vehicle", "Masukkan nama kendaraan baru (1-80 karakter):", "Save", "Back");
            case 1:
                return ShowPlayerDialog(playerid, DIALOG_FACTION_VEHICLE_ADMIN_MODEL,
                    DIALOG_STYLE_INPUT, "Change Vehicle Model", "Masukkan model ID kendaraan (400-611):", "Save", "Back");
            case 2:
                return ShowPlayerDialog(playerid, DIALOG_FACTION_VEHICLE_ADMIN_COLOR,
                    DIALOG_STYLE_INPUT, "Change Vehicle Colors", "Format: [color1] [color2]\nGunakan -1 atau 0-255.", "Save", "Back");
            case 3:
            {
                if (fvData[fvid][fvVeh] != 0 || fvData[fvid][fvStatus] != FACTION_VEHICLE_AVAILABLE)
                    return Error(playerid, "Kembalikan kendaraan ke Garage sebelum mengubah lokasi spawn.");
                if (!FactionVehicle_IsAtGarage(playerid, fvData[fvid][fvFaction]))
                    return Error(playerid, "Berdiri di Garage faction yang sesuai untuk menyimpan lokasi spawn.");
                new Float:x, Float:y, Float:z, Float:a, query[384];
                GetPlayerPos(playerid, x, y, z);
                GetPlayerFacingAngle(playerid, a);
                mysql_format(g_SQL, query, sizeof(query),
                    "UPDATE faction_vehicles SET pos_x = %f, pos_y = %f, pos_z = %f, pos_a = %f, virtual_world = %d, interior = %d WHERE vehicle_id = %d AND faction_id = %d",
                    x, y, z, a, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid),
                    fvData[fvid][fvDBID], fvData[fvid][fvFaction]);
                mysql_tquery(g_SQL, query, "FactionVehicle_AdminSpawnDone", "iiffffii",
                    playerid, fvid, x, y, z, a, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));
                return 1;
            }
            case 4:
            {
                if (fvData[fvid][fvVeh] != 0 || fvData[fvid][fvStatus] != FACTION_VEHICLE_AVAILABLE)
                    return Error(playerid, "Kendaraan harus AVAILABLE dan tidak sedang digunakan.");
                new enabled = !fvData[fvid][fvEnabled], query[192];
                mysql_format(g_SQL, query, sizeof(query),
                    "UPDATE faction_vehicles SET enabled = %d WHERE vehicle_id = %d AND faction_id = %d",
                    enabled, fvData[fvid][fvDBID], fvData[fvid][fvFaction]);
                mysql_tquery(g_SQL, query, "FactionVehicle_AdminEnabledDone", "iii", playerid, fvid, enabled);
                return 1;
            }
            case 5:
                return ShowPlayerDialog(playerid, DIALOG_FACTION_VEHICLE_ADMIN_DELETE,
                    DIALOG_STYLE_MSGBOX, "Delete Vehicle",
                    "Hapus kendaraan permanen ini dari Garage faction?\nTindakan ini tidak dapat dibatalkan.",
                    "Delete", "Cancel");
            case 6:
                return FactionVehicle_ShowModshop(playerid, fvid);
            case 7:
                return FactionVehicle_ShowModif(playerid, fvid);
        }
        return 1;
    }
    if (dialogid == DIALOG_FACTION_VEHICLE_ADMIN_RENAME)
    {
        if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
        new fvid = gFactionVehicleAdminSelected[playerid];
        if (!response) return FactionVehicle_ShowAdminDetail(playerid, fvid);
        if (!Iter_Contains(FactionVeh, fvid) || fvData[fvid][fvVeh] != 0 ||
            fvData[fvid][fvStatus] != FACTION_VEHICLE_AVAILABLE)
            return Error(playerid, "Kendaraan harus AVAILABLE sebelum diedit.");
        if (!strlen(inputtext) || strlen(inputtext) > 80)
            return Error(playerid, "Nama kendaraan harus 1-80 karakter.");
        new query[256];
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE faction_vehicles SET vehicle_name = '%e' WHERE vehicle_id = %d AND faction_id = %d",
            inputtext, fvData[fvid][fvDBID], fvData[fvid][fvFaction]);
        mysql_tquery(g_SQL, query, "FactionVehicle_AdminRenameDone", "iis", playerid, fvid, inputtext);
        return 1;
    }
    if (dialogid == DIALOG_FACTION_VEHICLE_ADMIN_MODEL)
    {
        if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
        new fvid = gFactionVehicleAdminSelected[playerid], modelid = strval(inputtext);
        if (!response) return FactionVehicle_ShowAdminDetail(playerid, fvid);
        if (!Iter_Contains(FactionVeh, fvid) || fvData[fvid][fvVeh] != 0 ||
            fvData[fvid][fvStatus] != FACTION_VEHICLE_AVAILABLE)
            return Error(playerid, "Kendaraan harus AVAILABLE sebelum diedit.");
        if (modelid < 400 || modelid > 611)
            return Error(playerid, "Model kendaraan harus berada di antara 400-611.");
        new query[192];
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE faction_vehicles SET model_id = %d WHERE vehicle_id = %d AND faction_id = %d",
            modelid, fvData[fvid][fvDBID], fvData[fvid][fvFaction]);
        mysql_tquery(g_SQL, query, "FactionVehicle_AdminModelDone", "iii", playerid, fvid, modelid);
        return 1;
    }
    if (dialogid == DIALOG_FACTION_VEHICLE_ADMIN_COLOR)
    {
        if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
        new fvid = gFactionVehicleAdminSelected[playerid], color1, color2;
        if (!response) return FactionVehicle_ShowAdminDetail(playerid, fvid);
        if (!Iter_Contains(FactionVeh, fvid) || fvData[fvid][fvVeh] != 0 ||
            fvData[fvid][fvStatus] != FACTION_VEHICLE_AVAILABLE)
            return Error(playerid, "Kendaraan harus AVAILABLE sebelum diedit.");
        if (sscanf(inputtext, "ii", color1, color2))
            return Usage(playerid, "Format warna: [color1] [color2]");
        if ((color1 < -1 || color1 > 255) || (color2 < -1 || color2 > 255))
            return Error(playerid, "Warna harus -1 atau 0-255.");
        new query[192];
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE faction_vehicles SET color1 = %d, color2 = %d WHERE vehicle_id = %d AND faction_id = %d",
            color1, color2, fvData[fvid][fvDBID], fvData[fvid][fvFaction]);
        mysql_tquery(g_SQL, query, "FactionVehicle_AdminColorDone", "iiii", playerid, fvid, color1, color2);
        return 1;
    }
    if (dialogid == DIALOG_FACTION_VEHICLE_ADMIN_MODSHOP)
    {
        if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
        new fvid = gFactionVehicleAdminSelected[playerid];
        if (!response) return FactionVehicle_ShowAdminDetail(playerid, fvid);
        if (!Iter_Contains(FactionVeh, fvid)) return Error(playerid, "Data kendaraan tidak ditemukan.");
        if (listitem == 0)
            return ShowPlayerDialog(playerid, DIALOG_FACTION_VEHICLE_ADMIN_PAINTJOB,
                DIALOG_STYLE_INPUT, "Vehicle Paintjob", "Masukkan paintjob ID (0-3, 3 = tanpa paintjob):", "Save", "Back");
        new slot = listitem - 1;
        if (slot < 0 || slot >= MAX_FACTION_VEHICLE_MOD_SLOTS) return 1;
        gFVAdminSlot[playerid] = slot;
        new prompt[128];
        format(prompt, sizeof(prompt), "Masukkan component ID untuk slot %d. Masukkan 0 untuk melepas komponen.", slot);
        return ShowPlayerDialog(playerid, DIALOG_FACTION_VEHICLE_ADMIN_MODSET,
            DIALOG_STYLE_INPUT, "Vehicle Component", prompt, "Save", "Back");
    }
    if (dialogid == DIALOG_FACTION_VEHICLE_ADMIN_MODSET)
    {
        if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
        new fvid = gFactionVehicleAdminSelected[playerid], slot = gFVAdminSlot[playerid];
        if (!response) return FactionVehicle_ShowModshop(playerid, fvid);
        if (slot < 0 || slot >= MAX_FACTION_VEHICLE_MOD_SLOTS)
            return Error(playerid, "Slot Modshop tidak valid.");
        if (fvid < 0 || fvid >= MAX_FACTIONVEH)
            return Error(playerid, "Data kendaraan tidak valid.");
        if (!Iter_Contains(FactionVeh, fvid))
            return Error(playerid, "Data kendaraan tidak ditemukan.");
        if (fvData[fvid][fvVeh] != 0 || fvData[fvid][fvStatus] != FACTION_VEHICLE_AVAILABLE)
            return Error(playerid, "Kendaraan harus AVAILABLE sebelum Modshop diubah.");
        new component = strval(inputtext), query[256];
        if (component == 0)
        {
            mysql_format(g_SQL, query, sizeof(query),
                "DELETE FROM faction_vehicle_mods WHERE vehicle_id = %d AND slot_id = %d",
                fvData[fvid][fvDBID], slot);
        }
        else
        {
            if (component < 1000 || component > 1193)
                return Error(playerid, "Component ID tidak valid. Gunakan 0 untuk melepas komponen.");
            if (GetVehicleComponentType(component) != slot)
                return Error(playerid, "Component tersebut tidak sesuai dengan slot yang dipilih.");
            mysql_format(g_SQL, query, sizeof(query),
                "INSERT INTO faction_vehicle_mods (vehicle_id, slot_id, component_id) VALUES (%d, %d, %d) ON DUPLICATE KEY UPDATE component_id = VALUES(component_id)",
                fvData[fvid][fvDBID], slot, component);
        }
        mysql_tquery(g_SQL, query, "FactionVehicle_ModSaved", "iiii", playerid, fvid, slot, component);
        return 1;
    }
    if (dialogid == DIALOG_FACTION_VEHICLE_ADMIN_MODIF)
    {
        if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
        new fvid = gFactionVehicleAdminSelected[playerid];
        if (!response) return FactionVehicle_ShowAdminDetail(playerid, fvid);
        if (!Iter_Contains(FactionVeh, fvid)) return Error(playerid, "Data kendaraan tidak ditemukan.");
        if (listitem < 0 || listitem >= MAX_FACTION_VEHICLE_ATTACHMENTS) return 1;
        gFVAdminSlot[playerid] = listitem;
        new prompt[160];
        format(prompt, sizeof(prompt), "Masukkan model object untuk Attachment %d. Gunakan 0 untuk menghapus.", listitem + 1);
        return ShowPlayerDialog(playerid, DIALOG_FACTION_VEHICLE_ADMIN_ATTACH_MODEL,
            DIALOG_STYLE_INPUT, "Vehicle Modif", prompt, "Next", "Back");
    }
    if (dialogid == DIALOG_FACTION_VEHICLE_ADMIN_ATTACH_MODEL)
    {
        if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
        new fvid = gFactionVehicleAdminSelected[playerid], slot = gFVAdminSlot[playerid];
        if (!response) return FactionVehicle_ShowModif(playerid, fvid);
        if (slot < 0 || slot >= MAX_FACTION_VEHICLE_ATTACHMENTS)
            return Error(playerid, "Slot Attachment tidak valid.");
        if (fvid < 0 || fvid >= MAX_FACTIONVEH)
            return Error(playerid, "Data kendaraan tidak valid.");
        if (!Iter_Contains(FactionVeh, fvid))
            return Error(playerid, "Data kendaraan tidak ditemukan.");
        if (fvData[fvid][fvVeh] != 0 || fvData[fvid][fvStatus] != FACTION_VEHICLE_AVAILABLE)
            return Error(playerid, "Kendaraan harus AVAILABLE sebelum Modif diubah.");
        new modelid = strval(inputtext), query[192];
        if (modelid < 0 || modelid > 20000)
            return Error(playerid, "Model object harus berada di antara 0-20000.");
        if (modelid == 0)
        {
            mysql_format(g_SQL, query, sizeof(query),
                "DELETE FROM faction_vehicle_attachments WHERE vehicle_id = %d AND slot_id = %d",
                fvData[fvid][fvDBID], slot);
            mysql_tquery(g_SQL, query, "FactionVeh_AttachRemoved", "iii", playerid, fvid, slot);
            return 1;
        }
        return FactionVeh_BeginAttachEdit(playerid, fvid, slot, modelid);
    }
    if (dialogid == DIALOG_FACTION_VEHICLE_ADMIN_PAINTJOB)
    {
        if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
        new fvid = gFactionVehicleAdminSelected[playerid], paintjob = strval(inputtext);
        if (!response) return FactionVehicle_ShowModshop(playerid, fvid);
        if (!Iter_Contains(FactionVeh, fvid) || fvData[fvid][fvVeh] != 0 ||
            fvData[fvid][fvStatus] != FACTION_VEHICLE_AVAILABLE)
            return Error(playerid, "Kendaraan harus AVAILABLE sebelum paintjob diubah.");
        if (paintjob < 0 || paintjob > 3)
            return Error(playerid, "Paintjob harus 0-3. Gunakan 3 untuk tanpa paintjob.");
        new query[192];
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE faction_vehicles SET paintjob = %d WHERE vehicle_id = %d AND faction_id = %d",
            paintjob, fvData[fvid][fvDBID], fvData[fvid][fvFaction]);
        mysql_tquery(g_SQL, query, "FactionVehicle_PaintjobSaved", "iii", playerid, fvid, paintjob);
        return 1;
    }
    if (dialogid == DIALOG_FACTION_VEHICLE_ADMIN_DELETE)
    {
        if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
        new fvid = gFactionVehicleAdminSelected[playerid];
        if (!response) return FactionVehicle_ShowAdminDetail(playerid, fvid);
        if (!Iter_Contains(FactionVeh, fvid) || fvData[fvid][fvVeh] != 0 ||
            fvData[fvid][fvStatus] != FACTION_VEHICLE_AVAILABLE)
            return Error(playerid, "Hanya kendaraan AVAILABLE yang dapat dihapus.");
        new query[192];
        mysql_format(g_SQL, query, sizeof(query),
            "DELETE FROM faction_vehicles WHERE vehicle_id = %d AND faction_id = %d",
            fvData[fvid][fvDBID], fvData[fvid][fvFaction]);
        mysql_tquery(g_SQL, query, "FactionVehicle_AdminDeleteDone", "ii", playerid, fvid);
        return 1;
    }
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
    fvData[fvid][fvPaintjob] = 3;
    for (new slot; slot < MAX_FACTION_VEHICLE_MOD_SLOTS; slot++) gFactionVehicleMods[fvid][slot] = 0;
    for (new attachSlot; attachSlot < MAX_FACTION_VEHICLE_ATTACHMENTS; attachSlot++)
    {
        gFactionVehicleAttachments[fvid][attachSlot][fvaModel] = 0;
        gFactionVehicleAttachments[fvid][attachSlot][fvaX] = 0.0;
        gFactionVehicleAttachments[fvid][attachSlot][fvaY] = 0.0;
        gFactionVehicleAttachments[fvid][attachSlot][fvaZ] = 0.0;
        gFactionVehicleAttachments[fvid][attachSlot][fvaRX] = 0.0;
        gFactionVehicleAttachments[fvid][attachSlot][fvaRY] = 0.0;
        gFactionVehicleAttachments[fvid][attachSlot][fvaRZ] = 0.0;
        gFactionVehicleAttachments[fvid][attachSlot][fvaObject] = STREAMER_TAG_OBJECT:INVALID_STREAMER_ID;
    }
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
    {
        new factionName[65];
        FactionCore_GetName(gFactionVehiclePendingFaction, factionName, sizeof(factionName));
        Servers(registeringPlayerID, "Kendaraan %s berhasil didaftarkan untuk faction %s. Lokasi parkir tersimpan.", gFactionVehiclePendingName, factionName);
    }
    gFactionVehicleCreatePending = false;
    return 1;
}

stock FactionVehicle_IsAtGarage(playerid, factionid)
{
    foreach (new svid : SVPoint)
        if (FactionCore_CanShareType(factionid, svData[svid][svType]) && IsPlayerInRangeOfPoint(playerid, 3.5, svData[svid][svPosX], svData[svid][svPosY], svData[svid][svPosZ]))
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
    mysql_tquery(g_SQL, query, "FactionVeh_OnRepairPaid", "dddd", playerid, fvid, repairType, amount);
    return 1;
}
function FactionVeh_OnRepairPaid(playerid, fvid, repairType, amount)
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
    FactionVehicle_ClearAttachments(fvid);
    FactionSupply_ClearVehVisual(fvid);
    DestroyVehicle(vehicleid);
    return 1;
}
stock FactionVeh_OnPlayerStateChange(playerid, newstate, oldstate)
{
    #pragma unused oldstate
    if (newstate != PLAYER_STATE_DRIVER) return 1;
    new trackedVehicleID = GetPlayerVehicleID(playerid), fvid = FactionVehicle_FindByVehicle(trackedVehicleID);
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
        if (FactionCore_CanShareType(factionid, svData[svid][svType]) &&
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
        if (FactionCore_CanShareType(factionid, svData[svid][svType]) &&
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
    if (gFactionCargoPending[fvid]) return Error(playerid, "Cargo Flatbed sedang diproses. Tunggu sampai selesai.");
    new vehicleName[81];
    format(vehicleName, sizeof(vehicleName), "%s", fvData[fvid][fvName]);
    RemovePlayerFromVehicle(playerid);
    FactionVehicle_ClearAttachments(fvid);
    FactionSupply_ClearVehVisual(fvid);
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


// Faction Component Supply & Flatbed cargo system (System 3).

stock FactionSupply_FindFree()
{
    for (new boxSlot = 0; boxSlot < MAX_FACTION_BOXES; boxSlot++)
        if (fbData[boxSlot][fbDBID] == 0 && !fbData[boxSlot][fbPending]) return boxSlot;
    return -1;
}
stock FactionSupply_FindCarried(playerid)
{
    new buyer = pData[playerid][pID];
    foreach (new boxIndex : FactionBoxIter)
        if (fbData[boxIndex][fbBuyer] == buyer && fbData[boxIndex][fbFaction] == pData[playerid][pFaction] &&
            fbData[boxIndex][fbStatus] == FACTION_BOX_CARRIED) return boxIndex;
    return -1;
}
stock FactionSupply_AttachPlayerBox(playerid, boxid)
{
    if (!IsPlayerConnected(playerid) || !Iter_Contains(FactionBoxIter, boxid)) return 0;
    new attachSlot = 8;
    if (IsPlayerAttachedObjectSlotUsed(playerid, attachSlot))
    {
        attachSlot = 7;
        if (IsPlayerAttachedObjectSlotUsed(playerid, attachSlot))
        {
            attachSlot = 6;
            if (IsPlayerAttachedObjectSlotUsed(playerid, attachSlot))
                return Error(playerid, "Tidak ada slot object karakter yang tersedia untuk membawa box.");
        }
    }
    gFactionBoxAttachSlot[playerid] = attachSlot;
    SetPlayerAttachedObject(playerid, attachSlot, FACTION_BOX_OBJECT, 1,
        0.12, 0.34, -0.02, 0.0, 90.0, 0.0, 0.70, 0.70, 0.70);
    SetPlayerSpecialAction(playerid, SPECIAL_ACTION_CARRY);
    ApplyAnimation(playerid, "CARRY", "crry_prtial", 4.1, 1, 1, 1, 1, 1, 1);
    Info(playerid, "Box Component siap dibawa ke Flatbed faction Anda.");
    return 1;
}
forward FactionSupply_Load();
public FactionSupply_Load()
{
    for (new initIndex = 0; initIndex < MAX_FACTION_BOXES; initIndex++) fbVisual[initIndex] = INVALID_STREAMER_ID;
    mysql_tquery(g_SQL,
        "UPDATE faction_component_stock s JOIN faction_component_deliveries d ON d.faction_id = s.faction_id SET s.component_stock = s.component_stock + d.amount, d.applied = 1 WHERE d.applied = 0 AND EXISTS (SELECT 1 FROM faction_component_boxes b WHERE b.delivery_id = d.delivery_id AND b.status = 2)",
        "FactionSupply_RecoverApplied");
    return 1;
}
function FactionSupply_RecoverApplied()
{
    mysql_tquery(g_SQL,
        "UPDATE faction_component_boxes b JOIN faction_component_deliveries d ON d.delivery_id = b.delivery_id SET b.status = 3, b.vehicle_id = 0 WHERE b.status = 2 AND d.applied = 1",
        "FactionSupply_RecoverFinalized");
    return 1;
}
function FactionSupply_RecoverFinalized()
{
    mysql_tquery(g_SQL, "DELETE FROM faction_component_boxes WHERE status = 4", "FactionSupply_OnPendingCleaned");
    return 1;
}
function FactionSupply_OnPendingCleaned()
{
    mysql_tquery(g_SQL,
        "SELECT box_id, faction_id, buyer_id, amount, status, vehicle_id, delivery_id FROM faction_component_boxes WHERE status IN (0, 1, 2) ORDER BY box_id ASC",
        "FactionSupply_OnLoaded");
    return 1;
}
function FactionSupply_OnLoaded()
{
    foreach (new oldBoxEntry : FactionBoxIter) Iter_Remove(FactionBoxIter, oldBoxEntry);
    for (new resetBoxIndex = 0; resetBoxIndex < MAX_FACTION_BOXES; resetBoxIndex++) fbVisual[resetBoxIndex] = INVALID_STREAMER_ID;
    new rows = cache_num_rows();
    for (new dbRow = 0; dbRow < rows; dbRow++)
    {
        new freeBoxSlot = FactionSupply_FindFree();
        if (freeBoxSlot == -1) break;
        cache_get_value_name_int(dbRow, "box_id", fbData[freeBoxSlot][fbDBID]);
        cache_get_value_name_int(dbRow, "faction_id", fbData[freeBoxSlot][fbFaction]);
        cache_get_value_name_int(dbRow, "buyer_id", fbData[freeBoxSlot][fbBuyer]);
        cache_get_value_name_int(dbRow, "amount", fbData[freeBoxSlot][fbAmount]);
        cache_get_value_name_int(dbRow, "status", fbData[freeBoxSlot][fbStatus]);
        cache_get_value_name_int(dbRow, "vehicle_id", fbData[freeBoxSlot][fbVehicleDBID]);
        cache_get_value_name_int(dbRow, "delivery_id", fbData[freeBoxSlot][fbDeliveryID]);
        Iter_Add(FactionBoxIter, freeBoxSlot);
    }
    printf("[Faction Supply] Loaded %d active Component boxes.", Iter_Count(FactionBoxIter));
    mysql_tquery(g_SQL, "SELECT faction_id, component_stock FROM faction_component_stock", "FactionVehicle_OnStockLoaded");
    return 1;
}
CMD:fbuy(playerid, params[])
{
    new amount;
    if (sscanf(params, "d", amount)) return Usage(playerid, "/fbuy [amount]");
    new factionid = pData[playerid][pFaction];
    if (!FactionCore_IsEnabled(factionid)) return Error(playerid, "Anda bukan anggota faction aktif.");
    if (!pData[playerid][pOnDuty]) return Error(playerid, "Anda harus OnDuty untuk membeli Component.");
    if (GetPlayerState(playerid) != PLAYER_STATE_ONFOOT) return Error(playerid, "Turun dari kendaraan sebelum membeli Component.");
    if (amount < 1 || amount > 500) return Error(playerid, "Jumlah pembelian minimal 1 dan maksimal 500 Component.");
    if (gFactionBuyPending[playerid]) return Error(playerid, "Pembelian Component Anda sedang diproses.");
    if (FactionSupply_FindCarried(playerid) != -1) return Error(playerid, "Selesaikan box Component yang sedang Anda bawa terlebih dahulu.");
    new slot = FactionSupply_FindFree();
    if (slot == -1) return Error(playerid, "Kapasitas data box Component sedang penuh.");
    if (ComponentPrice <= 0 || amount > (2147483647 / ComponentPrice)) return Error(playerid, "Harga Component server tidak valid.");
    new cost = amount * ComponentPrice;
    gFactionBuyPending[playerid] = true;
    gFactionBuySlot[playerid] = slot;
    gFactionBuyFaction[playerid] = factionid;
    gFactionBuyAmount[playerid] = amount;
    gFactionBuyCost[playerid] = cost;
    gFactionBuyBuyer[playerid] = pData[playerid][pID];
    fbData[slot][fbPending] = true;
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO faction_component_boxes (faction_id, buyer_id, amount, status, vehicle_id, delivery_id) VALUES (%d, %d, %d, 4, 0, 0)",
        factionid, gFactionBuyBuyer[playerid], amount);
    mysql_tquery(g_SQL, query, "FactionSupply_OnBoxCreated", "d", playerid);
    return 1;
}
function FactionSupply_OnBoxCreated(playerid)
{
    if (!gFactionBuyPending[playerid]) return 1;
    new slot = gFactionBuySlot[playerid];
    if (cache_affected_rows() < 1)
    {
        fbData[slot][fbPending] = false;
        gFactionBuyPending[playerid] = false;
        if (IsPlayerConnected(playerid)) Error(playerid, "Pembuatan box gagal. Saldo faction tidak dipotong.");
        return 1;
    }
    new boxdbid = cache_insert_id(), query[384];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE faction_finances f JOIN faction_component_boxes b ON b.faction_id = f.faction_id SET f.balance = f.balance - %d, b.status = 0 WHERE f.faction_id = %d AND f.balance >= %d AND b.box_id = %d AND b.status = 4 AND b.buyer_id = %d",
        gFactionBuyCost[playerid], gFactionBuyFaction[playerid], gFactionBuyCost[playerid],
        boxdbid, gFactionBuyBuyer[playerid]);
    mysql_tquery(g_SQL, query, "FactionSupply_OnPaid", "ddd", playerid, slot, boxdbid);
    return 1;
}
function FactionSupply_OnPaid(playerid, slot, boxdbid)
{
    if (!gFactionBuyPending[playerid]) return 1;
    if (cache_affected_rows() < 1)
    {
        new cleanup[160];
        mysql_format(g_SQL, cleanup, sizeof(cleanup),
            "DELETE FROM faction_component_boxes WHERE box_id = %d AND status = 4", boxdbid);
        mysql_tquery(g_SQL, cleanup);
        fbData[slot][fbPending] = false;
        gFactionBuyPending[playerid] = false;
        if (IsPlayerConnected(playerid)) Error(playerid, "Saldo faction tidak mencukupi. Pembelian dibatalkan.");
        return 1;
    }
    fbData[slot][fbDBID] = boxdbid;
    fbData[slot][fbFaction] = gFactionBuyFaction[playerid];
    fbData[slot][fbBuyer] = gFactionBuyBuyer[playerid];
    fbData[slot][fbAmount] = gFactionBuyAmount[playerid];
    fbData[slot][fbStatus] = FACTION_BOX_CARRIED;
    fbData[slot][fbVehicleDBID] = 0;
    fbData[slot][fbDeliveryID] = 0;
    fbData[slot][fbPending] = false;
    Iter_Add(FactionBoxIter, slot);
    new logQuery[512];
    mysql_format(g_SQL, logQuery, sizeof(logQuery),
        "INSERT INTO faction_transactions (faction_id, actor_reg_id, transaction_type, amount, balance_before, balance_after, description) SELECT faction_id, %d, 'COMPONENT_BUY', %d, balance + %d, balance, 'Pembelian %d Component melalui /fbuy' FROM faction_finances WHERE faction_id = %d",
        gFactionBuyBuyer[playerid], gFactionBuyCost[playerid], gFactionBuyCost[playerid],
        gFactionBuyAmount[playerid], gFactionBuyFaction[playerid]);
    mysql_tquery(g_SQL, logQuery);
    if (IsPlayerConnected(playerid) &&
        pData[playerid][pID] == fbData[slot][fbBuyer] &&
        pData[playerid][pFaction] == fbData[slot][fbFaction])
    {
        FactionSupply_AttachPlayerBox(playerid, slot);
        Info(playerid, "Pembelian %d Component berhasil. Biaya: $%d. Satu box telah dibuat.", fbData[slot][fbAmount], gFactionBuyCost[playerid]);
    }
    gFactionBuyPending[playerid] = false;
    return 1;
}
CMD:fboxrecover(playerid, params[])
{
    #pragma unused params
    if (!FactionCore_IsEnabled(pData[playerid][pFaction])) return Error(playerid, "Anda bukan anggota faction aktif.");
    if (GetPlayerState(playerid) != PLAYER_STATE_ONFOOT) return Error(playerid, "Anda harus berjalan kaki.");
    if (FactionSupply_FindCarried(playerid) != -1) return Error(playerid, "Anda sudah membawa box Component.");
    foreach (new recoverBoxIndex : FactionBoxIter)
    {
        if (fbData[recoverBoxIndex][fbBuyer] == pData[playerid][pID] &&
            fbData[recoverBoxIndex][fbFaction] == pData[playerid][pFaction] &&
            fbData[recoverBoxIndex][fbStatus] == FACTION_BOX_CARRIED)
            return FactionSupply_AttachPlayerBox(playerid, recoverBoxIndex);
    }
    return Error(playerid, "Tidak ada box Component yang dapat dipulihkan.");
}
stock FactionSupply_FindFlatbed(playerid)
{
    new found = -1;
    new Float:best = 9999.0;
    foreach (new fvid : FactionVeh)
    {
        if (fvData[fvid][fvFaction] != pData[playerid][pFaction] ||
            fvData[fvid][fvModel] != FACTION_FLATBED_MODEL ||
            !IsValidVehicle(fvData[fvid][fvVeh])) continue;
        new flatbedVehicleID = fvData[fvid][fvVeh];
        if (GetVehicleVirtualWorld(flatbedVehicleID) != GetPlayerVirtualWorld(playerid)) continue;
        new Float:vx, Float:vy, Float:vz;
        GetVehiclePos(flatbedVehicleID, vx, vy, vz);
        new Float:distance = GetPlayerDistanceFromPoint(playerid, vx, vy, vz);
        if (distance <= 5.0 && distance < best) { best = distance; found = fvid; }
    }
    return found;
}
stock FactionSupply_IsVehicleAtGarage(vehicleid, factionid)
{
    new Float:cargoX, Float:cargoY, Float:cargoZ;
    GetVehiclePos(vehicleid, cargoX, cargoY, cargoZ);
    foreach (new svid : SVPoint)
    {
        if (!FactionCore_CanShareType(factionid, svData[svid][svType]) ||
            GetVehicleVirtualWorld(vehicleid) != svData[svid][svVw]) continue;
        new Float:dx = cargoX - svData[svid][svPosX];
        new Float:dy = cargoY - svData[svid][svPosY];
        new Float:dz = cargoZ - svData[svid][svPosZ];
        if (floatsqroot(dx*dx + dy*dy + dz*dz) <= 8.0) return 1;
    }
    return 0;
}
stock FactionSupply_LoadBox(playerid, boxid, fvid)
{
    if (fbData[boxid][fbPending]) return Error(playerid, "Box sedang diproses.");
    if (gFactionCargoPending[fvid]) return Error(playerid, "Cargo Flatbed sedang diproses. Tunggu sebentar.");
    new loaded = 0;
    foreach (new loadedBoxIndex : FactionBoxIter)
        if (fbData[loadedBoxIndex][fbStatus] == FACTION_BOX_LOADED &&
            fbData[loadedBoxIndex][fbVehicleDBID] == fvData[fvid][fvDBID]) loaded += fbData[loadedBoxIndex][fbAmount];
    if (loaded + fbData[boxid][fbAmount] > 3000)
        return Error(playerid, "Kapasitas Flatbed maksimal 3.000 Component.");
    fbData[boxid][fbPending] = true;
    gFactionCargoPending[fvid] = true;
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE faction_component_boxes SET status = 1, vehicle_id = %d WHERE box_id = %d AND status = 0 AND faction_id = %d AND buyer_id = %d",
        fvData[fvid][fvDBID], fbData[boxid][fbDBID], pData[playerid][pFaction], pData[playerid][pID]);
    mysql_tquery(g_SQL, query, "FactionSupply_OnLoadedBox", "ddd", playerid, boxid, fvid);
    return 1;
}
function FactionSupply_OnLoadedBox(playerid, boxid, fvid)
{
    fbData[boxid][fbPending] = false;
    gFactionCargoPending[fvid] = false;
    if (cache_affected_rows() < 1)
    {
        if (IsPlayerConnected(playerid)) Error(playerid, "Box gagal dimuat atau statusnya sudah berubah.");
        return 1;
    }
    fbData[boxid][fbStatus] = FACTION_BOX_LOADED;
    fbData[boxid][fbVehicleDBID] = fvData[fvid][fvDBID];
    FactionSupply_CreateVehVisual(fvid);
    if (IsPlayerConnected(playerid) &&
        pData[playerid][pID] == fbData[boxid][fbBuyer] &&
        pData[playerid][pFaction] == fbData[boxid][fbFaction])
    {
        if (gFactionBoxAttachSlot[playerid] >= 0 &&
            IsPlayerAttachedObjectSlotUsed(playerid, gFactionBoxAttachSlot[playerid]))
            RemovePlayerAttachedObject(playerid, gFactionBoxAttachSlot[playerid]);
        gFactionBoxAttachSlot[playerid] = -1;
        SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
        ClearAnimations(playerid);
        Info(playerid, "Box berisi %d Component berhasil dimuat ke Flatbed.", fbData[boxid][fbAmount]);
    }
    return 1;
}
stock FactionSupply_BeginDelivery(playerid, fvid)
{
    new factionid = pData[playerid][pFaction], total, count;
    foreach (new deliveryBoxIndex : FactionBoxIter)
        if (fbData[deliveryBoxIndex][fbStatus] == FACTION_BOX_LOADED &&
            fbData[deliveryBoxIndex][fbVehicleDBID] == fvData[fvid][fvDBID])
        { total += fbData[deliveryBoxIndex][fbAmount]; count++; }
    if (!count || total < 1) return Error(playerid, "Flatbed tidak membawa box Component.");
    if (gFactionCargoPending[fvid]) return Error(playerid, "Cargo Flatbed sedang diproses. Tunggu sebentar.");
    if (!FactionSupply_IsVehicleAtGarage(fvData[fvid][fvVeh], factionid))
        return Error(playerid, "Bawa Flatbed ke Garage faction sebelum membongkar cargo.");
    if (gFactionDeliveryPending) return Error(playerid, "Proses pembongkaran cargo lain sedang berjalan.");
    gFactionDeliveryPending = 1;
    gFactionCargoPending[fvid] = true;
    gFactionDeliveryPlayer = playerid;
    gFactionDeliveryBuyer = pData[playerid][pID];
    gFactionDeliveryFaction = factionid;
    gFactionDeliveryAmount = total;
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO faction_component_deliveries (faction_id, vehicle_id, amount, applied) VALUES (%d, %d, %d, 0)",
        factionid, fvData[fvid][fvDBID], total);
    mysql_tquery(g_SQL, query, "FactionSupply_OnDeliveryCreated", "d", fvid);
    return 1;
}
function FactionSupply_OnDeliveryCreated(fvid)
{
    if (cache_affected_rows() < 1) { gFactionCargoPending[fvid] = false; gFactionDeliveryPending = 0; return 1; }
    new deliveryid = cache_insert_id(), query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE faction_component_boxes SET status = 2, delivery_id = %d WHERE vehicle_id = %d AND faction_id = %d AND status = 1",
        deliveryid, fvData[fvid][fvDBID], gFactionDeliveryFaction);
    mysql_tquery(g_SQL, query, "FactionSupply_OnDeliveryMarked", "dd", fvid, deliveryid);
    return 1;
}
function FactionSupply_OnDeliveryMarked(fvid, deliveryid)
{
    if (cache_affected_rows() < 1) { gFactionCargoPending[fvid] = false; gFactionDeliveryPending = 0; return 1; }
    foreach (new markedBoxIndex : FactionBoxIter)
        if (fbData[markedBoxIndex][fbStatus] == FACTION_BOX_LOADED &&
            fbData[markedBoxIndex][fbVehicleDBID] == fvData[fvid][fvDBID])
        { fbData[markedBoxIndex][fbStatus] = FACTION_BOX_DELIVERING; fbData[markedBoxIndex][fbDeliveryID] = deliveryid; }
    new query[384];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE faction_component_stock s JOIN faction_component_deliveries d ON d.faction_id = s.faction_id SET s.component_stock = s.component_stock + d.amount, d.applied = 1 WHERE d.delivery_id = %d AND d.applied = 0 AND EXISTS (SELECT 1 FROM faction_component_boxes b WHERE b.delivery_id = d.delivery_id AND b.status = 2)",
        deliveryid);
    mysql_tquery(g_SQL, query, "FactionSupply_OnDelCredited", "dd", fvid, deliveryid);
    return 1;
}
function FactionSupply_OnDelCredited(fvid, deliveryid)
{
    if (cache_affected_rows() < 1) { gFactionCargoPending[fvid] = false; gFactionDeliveryPending = 0; return 1; }
    gFactionComponentStock[gFactionDeliveryFaction] += gFactionDeliveryAmount;
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE faction_component_boxes SET status = 3, vehicle_id = 0 WHERE delivery_id = %d AND status = 2",
        deliveryid);
    mysql_tquery(g_SQL, query, "FactionSupply_OnDeliveryFinal", "dd", fvid, deliveryid);
    return 1;
}
function FactionSupply_OnDeliveryFinal(fvid, deliveryid)
{
    foreach (new finalBoxIndex : FactionBoxIter)
    {
        if (fbData[finalBoxIndex][fbDeliveryID] == deliveryid)
        {
            fbData[finalBoxIndex][fbStatus] = FACTION_BOX_DELIVERED;
            if (fbVisual[finalBoxIndex] != INVALID_STREAMER_ID) { DestroyDynamicObject(fbVisual[finalBoxIndex]); fbVisual[finalBoxIndex] = INVALID_STREAMER_ID; }
        }
    }
    if (gFactionDeliveryPlayer >= 0 && IsPlayerConnected(gFactionDeliveryPlayer) &&
        pData[gFactionDeliveryPlayer][pID] == gFactionDeliveryBuyer &&
        pData[gFactionDeliveryPlayer][pFaction] == gFactionDeliveryFaction)
        Info(gFactionDeliveryPlayer, "%d Component dari Flatbed berhasil masuk ke stok faction.", gFactionDeliveryAmount);
    gFactionCargoPending[fvid] = false;
    gFactionDeliveryPending = 0;
    return 1;
}
stock FactionSupply_HandleKey(playerid, newkeys, oldkeys)
{
    if (!(newkeys & KEY_NO) || (oldkeys & KEY_NO) || GetPlayerState(playerid) != PLAYER_STATE_ONFOOT) return 0;
    new boxid = FactionSupply_FindCarried(playerid);
    new fvid = FactionSupply_FindFlatbed(playerid);
    if (fvid == -1) return 0;
    if (boxid != -1)
        return FactionSupply_LoadBox(playerid, boxid, fvid);
    if (FactionVehicle_IsAtGarage(playerid, pData[playerid][pFaction]))
        return FactionSupply_BeginDelivery(playerid, fvid);
    return 0;
}
