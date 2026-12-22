
//Private Vehicle Player System Define

#define MAX_PRIVATE_VEHICLE 1000
#define MAX_PLAYER_VEHICLE 3
#define RETURN_INVALID_VEHICLE_ID -1
//new Float: VehicleFuel[MAX_VEHICLES] = 100.0;
new bool:VehicleHealthSecurity[MAX_VEHICLES] = false, Float:VehicleHealthSecurityData[MAX_VEHICLES] = 1000.0;

#define MAX_VEHICLE_STORAGE 8

enum e_TRUNK_FLAGS
{
	e_TRUNK_NOTHING = 0,
	e_TRUNK_WEAPON,
	e_TRUNK_INVENTORY
};

stock PV_IsOwnerOnline(ownerid)
{
    if(ownerid < 1) return 0;
    foreach(new playerid : Player)
    {
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == ownerid && pData[playerid][IsLoggedIn] == true)
            return 1;
    }
    return 0;
}

enum pvdata
{
	cID,
	cOwner,
	cModel,
	cName[128],
	cColor1,
	cColor2,
	cPaintJob,
	cNeon,
	cTogNeon,
	cLocked,
	cInsu,
	cClaim,
	cClaimTime,
	cPlate[15],
	cPlateTime,
	cTicket,
	cParkid,
	cPrice,
	Float:cHealth,
	cFuel,
	Float:cPosX,
	Float:cPosY,
	Float:cPosZ,
	Float:cPosA,
	cInt,
	cVw,
	cDamage0,
	cDamage1,
	cDamage2,
	cDamage3,
	cMod[17],
	cLumber,
	cProduct,
	cGun[5],
	cAmmo[5],
	cMoney,
	cComponent,
	cMaterial,
	cSeed,
	cMarijuana,
	cRefleMoney,
	cGasOil,
	cRent,
	cRentRemaining,
	cRentLastTick,
	cVeh,
	bool:cToys,
	bool:LoadedStorage,
	// Trunk Storage
	e_TRUNK_FLAGS:vehTrunkType[MAX_VEHICLE_STORAGE],
};

new pvData[MAX_PRIVATE_VEHICLE][pvdata],
Iterator:PVehicles<MAX_PRIVATE_VEHICLE + 1>;

stock PV_GetRentalTime(index)
{
    static output[32];
    new remaining;
    if(pvData[index][cRent] == -1)
    {
        remaining = pvData[index][cRentRemaining];
        if(pvData[index][cRentLastTick] > 0)
        {
            new elapsed = gettime() - pvData[index][cRentLastTick];
            if(elapsed > 0) remaining -= elapsed;
        }
    }
    else if(pvData[index][cRent] > 0)
        remaining = pvData[index][cRent] - gettime();
    else
    {
        format(output, sizeof(output), "Owned");
        return output;
    }
    if(remaining < 0) remaining = 0;
    format(output, sizeof(output), "%02d:%02d:%02d",
        remaining / 3600, (remaining % 3600) / 60, remaining % 60);
    return output;
}

enum E_VTOYS
{
	vtModelid,
	Float:vtX,
	Float:vtY,
	Float:vtZ,
	Float:vtRX,
	Float:vtRY,
	Float:vtRZ,
	//Temp
	vtObj
}

new vToys[MAX_VEHICLES][6][E_VTOYS];

//Private Vehicle Player System Native
new const g_arrVehicleNames[][] = {
	"Landstalker", "Bravura", "Buffalo", "Linerunner", "Perrenial", "Sentinel", "Dumper", "Firetruck", "Trashmaster",
	"Stretch", "Manana", "Infernus", "Voodoo", "Pony", "Mule", "Cheetah", "Ambulance", "Leviathan", "Moonbeam",
	"Esperanto", "Taxi", "Washington", "Bobcat", "Whoopee", "BF Injection", "Hunter", "Premier", "Enforcer",
	"Securicar", "Banshee", "Predator", "Bus", "Rhino", "Barracks", "Hotknife", "Trailer", "Previon", "Coach",
	"Cabbie", "Stallion", "Rumpo", "RC Bandit", "Romero", "Packer", "Monster", "Admiral", "Squalo", "Seasparrow",
	"Pizzaboy", "Tram", "Trailer", "Turismo", "Speeder", "Reefer", "Tropic", "Flatbed", "Yankee", "Caddy", "Solair",
	"Berkley's RC Van", "Skimmer", "PCJ-600", "Faggio", "Freeway", "RC Baron", "RC Raider", "Glendale", "Oceanic",
	"Sanchez", "Sparrow", "Patriot", "Quad", "Coastguard", "Dinghy", "Hermes", "Sabre", "Rustler", "ZR-350", "Walton",
	"Regina", "Comet", "BMX", "Burrito", "Camper", "Marquis", "Baggage", "Dozer", "Maverick", "News Chopper", "Rancher",
	"FBI Rancher", "Virgo", "Greenwood", "Jetmax", "Hotring", "Sandking", "Blista Compact", "Police Maverick",
	"Boxville", "Benson", "Mesa", "RC Goblin", "Hotring Racer A", "Hotring Racer B", "Bloodring Banger", "Rancher",
	"Super GT", "Elegant", "Journey", "Bike", "Mountain Bike", "Beagle", "Cropduster", "Stunt", "Tanker", "Roadtrain",
	"Nebula", "Majestic", "Buccaneer", "Shamal", "Hydra", "FCR-900", "NRG-500", "HPV1000", "Cement Truck", "Tow Truck",
	"Fortune", "Cadrona", "SWAT Truck", "Willard", "Forklift", "Tractor", "Combine", "Feltzer", "Remington", "Slamvan",
	"Blade", "Streak", "Freight", "Vortex", "Vincent", "Bullet", "Clover", "Sadler", "Firetruck", "Hustler", "Intruder",
	"Primo", "Cargobob", "Tampa", "Sunrise", "Merit", "Utility", "Nevada", "Yosemite", "Windsor", "Monster", "Monster",
	"Uranus", "Jester", "Sultan", "Stratum", "Elegy", "Raindance", "RC Tiger", "Flash", "Tahoma", "Savanna", "Bandito",
	"Freight Flat", "Streak Carriage", "Kart", "Mower", "Dune", "Sweeper", "Broadway", "Tornado", "AT-400", "DFT-30",
	"Huntley", "Stafford", "BF-400", "News Van", "Tug", "Trailer", "Emperor", "Wayfarer", "Euros", "Hotdog", "Club",
	"Freight Box", "Trailer", "Andromada", "Dodo", "RC Cam", "Launch", "LSPD Car", "SFPD Car", "LVPD Car",
	"Police Rancher", "Picador", "S.W.A.T", "Alpha", "Phoenix", "Glendale", "Sadler", "Luggage", "Luggage", "Stairs",
	"Boxville", "Tiller", "Utility Trailer"
};

ReturnPVehiclesID(playerid, hslot)
{
	new tmpcount;
	if(hslot < 1 && hslot > MAX_PRIVATE_VEHICLE) return -1;
	foreach(new vehid : PVehicles)
	{
		if(pvData[vehid][cClaim] != 1)
		{
			if(pvData[vehid][cOwner] == pData[playerid][pID])
			{
	     		tmpcount++;
	       		if(tmpcount == hslot)
	       		{
	        		return vehid;
		  		}
		  	}
	    }
	}
	return -1;
}  

ReturnPVehiclesLockID(playerid, hslot)
{
	new tmpcount;
	if(hslot < 1 && hslot > MAX_PRIVATE_VEHICLE) return -1;
	foreach(new vehid : PVehicles)
	{
		if(IsValidVehicle(pvData[vehid][cVeh]))
		{
			if(pvData[vehid][cOwner] == pData[playerid][pID])
			{
	     		tmpcount++;
	       		if(tmpcount == hslot)
	       		{
	        		return vehid;
		  		}
		  	}
	    }
	}
	return -1;
}

ReturnPVehiclesInsuID(playerid, hslot)
{
	new tmpcount;
	if(hslot < 1 && hslot > MAX_PRIVATE_VEHICLE) return -1;
	foreach(new vehid : PVehicles)
	{
		if(pvData[vehid][cVeh] == 0 && pvData[vehid][cClaim] == 1 && pvData[vehid][cClaimTime] == 0)
		{
			if(pvData[vehid][cOwner] == pData[playerid][pID])
			{
	     		tmpcount++;
	       		if(tmpcount == hslot)
	       		{
	        		return vehid;
		  		}
		  	}
	    }
	}
	return -1;
}

GetVehiclesInsurance(playerid)
{
	new tmpcount;
	foreach(new vehid : PVehicles)
	{
		if(pvData[vehid][cVeh] == 0 && pvData[vehid][cClaim] == 1 && pvData[vehid][cClaimTime] == 0)
		{
			if(pvData[vehid][cOwner] == pData[playerid][pID])
			{
     			tmpcount++;
     		}
		}
	}
	return tmpcount;
}

GetEngineStatus(vehicleid)
{
	static
	engine,
	lights,
	alarm,
	doors,
	bonnet,
	boot,
	objective;

	GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);

	if(engine != 1)
		return 0;

	return 1;
}

GetDoorStatus(vehicleid)
{
	static
	engine,
	lights,
	alarm,
	doors,
	bonnet,
	boot,
	objective;

	GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);

	if(doors != 1)
		return 0;

	return 1;
}

GetLightStatus(vehicleid)
{
	static
	engine,
	lights,
	alarm,
	doors,
	bonnet,
	boot,
	objective;

	GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);

	if(lights != 1)
		return 0;

	return 1;
}

GetHoodStatus(vehicleid)
{
	static
	engine,
	lights,
	alarm,
	doors,
	bonnet,
	boot,
	objective;

	GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);

	if(bonnet != 1)
		return 0;

	return 1;
}

GetTrunkStatus(vehicleid)
{
	static
	engine,
	lights,
	alarm,
	doors,
	bonnet,
	boot,
	objective;

	GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);

	if(boot != 1)
		return 0;

	return 1;
}

SetTrunkStatus(vehicleid, status)
{
    static engine, lights, alarm, doors, bonnet, boot, objective;
    GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
    return SetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, status, objective);
}

GetVehicleModelByName(const name[])
{
	if(IsNumeric(name) && (strval(name) >= 400 && strval(name) <= 611))
		return strval(name);

	for (new i = 0; i < sizeof(g_arrVehicleNames); i ++)
	{
		if(strfind(g_arrVehicleNames[i], name, true) != -1)
		{
			return i + 400;
		}
	}
	return 0;
}

Vehicle_Nearest(playerid, Float:range = 3.5)
{
	static
	Float:fX,
	Float:fY,
	Float:fZ;

	foreach(new i:PVehicles)
	{
		if(Iter_Contains(PVehicles, i)) 
		{
			GetVehiclePos(pvData[i][cVeh], fX, fY, fZ);

			if(IsPlayerInRangeOfPoint(playerid, range, fX, fY, fZ)) 
			{
				return i;
			}
		}
	}
	return -1;
}

Vehicle_Nearest2(playerid, Float:range = 6.0)
{
	static
	Float:fX,
	Float:fY,
	Float:fZ;

	for(new i = 0; i != MAX_PRIVATE_VEHICLE; i++) if(Iter_Contains(PVehicles, i)) {
		GetVehiclePos(pvData[i][cVeh], fX, fY, fZ);

		if(IsPlayerInRangeOfPoint(playerid, range, fX, fY, fZ)) {
			return i;
		}
	}
	return -1;
}

Vehicle_IsOwner(playerid, carid)
{
	if(!pData[playerid][IsLoggedIn] || pData[playerid][pID] == -1)
		return 0;

	if((Iter_Contains(PVehicles, carid) && pvData[carid][cOwner] != 0) && pvData[carid][cOwner] == pData[playerid][pID])
		return 1;

	return 0;
}

Vehicle_GetStatus(carid)
{
	GetVehicleDamageStatus(pvData[carid][cVeh], pvData[carid][cDamage0], pvData[carid][cDamage1], pvData[carid][cDamage2], pvData[carid][cDamage3]);

	GetVehicleHealth(pvData[carid][cVeh], pvData[carid][cHealth]);
	pvData[carid][cFuel] = GetVehicleFuel(pvData[carid][cVeh]);
	if(pvData[carid][cOwner])
	{
		GetVehiclePos(pvData[carid][cVeh], pvData[carid][cPosX], pvData[carid][cPosY], pvData[carid][cPosZ]);
		GetVehicleZAngle(pvData[carid][cVeh],pvData[carid][cPosA]);
	}
	return 1;
}

SetValidVehicleHealth(vehicleid, Float:health) {
	VehicleHealthSecurity[vehicleid] = true;
	SetVehicleHealth(vehicleid, health);
	return 1;
}

ValidRepairVehicle(vehicleid) {
	VehicleHealthSecurity[vehicleid] = true;
	RepairVehicle(vehicleid);
	return 1;
}

GetOwnedVeh(playerid)
{
	new tmpcount;
	foreach(new vid : PVehicles)
	{
	    if(pvData[vid][cOwner] == pData[playerid][pID])
	    {
     		tmpcount++;
		}
	}
	return tmpcount;
}

ReturnPlayerVehID(playerid, hslot)
{
	new tmpcount;
	if(hslot < 1 && hslot > MAX_PLAYER_VEHICLE) return -1;
	foreach(new vid : PVehicles)
	{
	    if(pvData[vid][cOwner] == pData[playerid][pID])
	    {
     		tmpcount++;
       		if(tmpcount == hslot)
       		{
        		return vid;
  			}
	    }
	}
	return -1;
}

function SuccessRepair(playerid)
{
	new vehid = GetNearestVehicleToPlayer(playerid, 3.5, false);
	if(!IsPlayerConnected(playerid)) return 0;
	if(!IsValidTimer(pData[playerid][pRepairTime])) return 0;
	if(pData[playerid][pActivityTime] >= 100)
	{
		SetValidVehicleHealth(vehid, 1000);

		ShowNotifSukses(playerid, "Berhasil memperbaiki kendaraan!", 8000);
		TogglePlayerControllable(playerid, 1);
		KillTimer(pData[playerid][pRepairTime]);
		pData[playerid][pActivityTime] = 0;
		pData[playerid][pLoading] = false;
		ClearAnimations(playerid);
		pData[playerid][pRepairkit] -= 1;
	}
	else if(pData[playerid][pActivityTime] < 100)
	{
		pData[playerid][pActivityTime] += 5;
		ApplyAnimation(playerid, "BD_FIRE", "wash_up", 4.1, 1, 0, 0, 1, 0, 1);
	}
	return 1;
}
//Private Vehicle Player System Function

function OnPlayerVehicleRespawn(i)
{
	/*if(IsValidVehicle(pvData[i][cVeh]))
		DestroyVehicle(pvData[i][cVeh]);*/
	
	pvData[i][cVeh] = CreateVehicle(pvData[i][cModel], pvData[i][cPosX], pvData[i][cPosY], pvData[i][cPosZ], pvData[i][cPosA], pvData[i][cColor1], pvData[i][cColor2], 60000);
	SetVehicleNumberPlate(pvData[i][cVeh], pvData[i][cPlate]);
	SetVehicleVirtualWorld(pvData[i][cVeh], pvData[i][cVw]);
	LinkVehicleToInterior(pvData[i][cVeh], pvData[i][cInt]);
	SetVehicleFuel(pvData[i][cVeh], pvData[i][cFuel]);
	if(pvData[i][cHealth] < 350.0)
	{
		SetValidVehicleHealth(pvData[i][cVeh], 350.0);
	}
	else
	{
		SetValidVehicleHealth(pvData[i][cVeh], pvData[i][cHealth]);
	}
	UpdateVehicleDamageStatus(pvData[i][cVeh], pvData[i][cDamage0], pvData[i][cDamage1], pvData[i][cDamage2], pvData[i][cDamage3]);
	if(pvData[i][cVeh] != INVALID_VEHICLE_ID)
	{
		if(pvData[i][cPaintJob] != -1)
		{
			ChangeVehiclePaintjob(pvData[i][cVeh], pvData[i][cPaintJob]);
		}
		for(new z = 0; z < 17; z++)
		{
			if(pvData[i][cMod][z]) AddVehicleComponent(pvData[i][cVeh], pvData[i][cMod][z]);
		}
		if(pvData[i][cLocked] == 1)
		{
			SwitchVehicleDoors(pvData[i][cVeh], true);
		}
		else
		{
			SwitchVehicleDoors(pvData[i][cVeh], false);
		}
	}
	SetTimerEx("OnLoadVehicleStorage", 2000, false, "d", i);
	MySQL_LoadVehicleToys(i);
    return 1;
}

function OnLoadVehicleStorage(i)
{
	if(IsValidVehicle(pvData[i][cVeh]))
	{
		if(IsAPickup(pvData[i][cVeh]))
		{
			if(pvData[i][cLumber] > -1)
			{
				for(new lid; lid < pvData[i][cLumber]; lid++)
				{
					if(!IsValidDynamicObject(LumberObjects[pvData[i][cVeh]][lid]))
					{
						LumberObjects[pvData[i][cVeh]][lid] = CreateDynamicObject(19793, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
						AttachDynamicObjectToVehicle(LumberObjects[pvData[i][cVeh]][lid], pvData[i][cVeh], LumberAttachOffsets[lid][0], LumberAttachOffsets[lid][1], LumberAttachOffsets[lid][2], 0.0, 0.0, LumberAttachOffsets[lid][3]);
					}
				}
			}
			else if(pvData[i][cLumber] == -1)
			{
				for(new a; a < LUMBER_LIMIT; a++)
				{
					if(IsValidDynamicObject(LumberObjects[pvData[i][cVeh]][a]))
					{
						DestroyDynamicObject(LumberObjects[pvData[i][cVeh]][a]);
						LumberObjects[pvData[i][cVeh]][a] = -1;
					}
				}
			}
		}
		if(pvData[i][cTogNeon] == 1)
		{
			if(pvData[i][cNeon] != 0)
			{
				SetVehicleNeonLights(pvData[i][cVeh], true, pvData[i][cNeon], 0);
			}
		}
		
		/*if(TruckerVehObject[pvData[i][cVeh]] != 0)
		{
			if(IsValidDynamicObject(TruckerVehObject[pvData[i][cVeh]]))
			{
				DestroyDynamicObject(TruckerVehObject[pvData[i][cVeh]]);
				TruckerVehObject[pvData[i][cVeh]] = 0;
			}
		}*/


		if(pvData[i][cProduct] > 0)
		{
			VehProduct[pvData[i][cVeh]] = pvData[i][cProduct];
		}
		else
		{
			VehProduct[pvData[i][cVeh]] = 0;
		}

		if(pvData[i][cGasOil] > 0)
		{
			VehGasOil[pvData[i][cVeh]] = pvData[i][cGasOil];
		}
		else
		{
			VehGasOil[pvData[i][cVeh]] = 0;
		}
		
		/*if(pvData[i][cMoney] > 0)
		{
			VehMoney[pvData[i][cVeh]] = pvData[i][cMoney];
		}
		else
		{
			VehMoney[pvData[i][cVeh]] = 0;
		}

		if(pvData[i][cComponent] > 0)
		{
			VehComponent[pvData[i][cVeh]] = pvData[i][cComponent];
		}
		else
		{
			VehComponent[pvData[i][cVeh]] = 0;
		}

		if(pvData[i][cMaterial] > 0)
		{
			VehMaterial[pvData[i][cVeh]] = pvData[i][cMaterial];
		}
		else
		{
			VehMaterial[pvData[i][cVeh]] = 0;
		}

		if(pvData[i][cSeed] > 0)
		{
			VehSeed[pvData[i][cVeh]] = pvData[i][cSeed];
		}
		else
		{
			VehSeed[pvData[i][cVeh]] = 0;
		}

		if(pvData[i][cMarijuana] > 0)
		{
			VehMarijuana[pvData[i][cVeh]] = pvData[i][cMarijuana];
		}
		else
		{
			VehMarijuana[pvData[i][cVeh]] = 0;
		}*/

		if(pvData[i][cRefleMoney] > 0)
		{
			VehRefleMoney[pvData[i][cVeh]] = pvData[i][cRefleMoney];
		}
		else
		{
			VehRefleMoney[pvData[i][cVeh]] = 0;
		}
	}
}

function LoadPlayerVehicle(playerid)
{
	new query[128];
	mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM `vehicle` WHERE `owner` = %d", pData[playerid][pID]);
	mysql_query(g_SQL, query, true);
	new count = cache_num_rows(), tempString[56], vehname[128];
	if(count > 0)
	{
		for(new z = 0; z < count; z++)
		{
			new i = Iter_Free(PVehicles);
			cache_get_value_name_int(z, "id", pvData[i][cID]);
			//pvData[i][VehicleOwned] = true;
			cache_get_value_name_int(z, "owner", pvData[i][cOwner]);
			cache_get_value_name_int(z, "locked", pvData[i][cLocked]);
			cache_get_value_name_int(z, "insu", pvData[i][cInsu]);
			cache_get_value_name_int(z, "claim", pvData[i][cClaim]);
			cache_get_value_name_int(z, "claim_time", pvData[i][cClaimTime]);
			cache_get_value_name_float(z, "x", pvData[i][cPosX]);
			cache_get_value_name_float(z, "y", pvData[i][cPosY]);
			cache_get_value_name_float(z, "z", pvData[i][cPosZ]);
			cache_get_value_name_float(z, "a", pvData[i][cPosA]);
			cache_get_value_name_float(z, "health", pvData[i][cHealth]);
			cache_get_value_name_int(z, "fuel", pvData[i][cFuel]);
			cache_get_value_name_int(z, "int", pvData[i][cInt]);
			cache_get_value_name_int(z, "vw", pvData[i][cVw]);
			cache_get_value_name_int(z, "damage0", pvData[i][cDamage0]);
			cache_get_value_name_int(z, "damage1", pvData[i][cDamage1]);
			cache_get_value_name_int(z, "damage2", pvData[i][cDamage2]);
			cache_get_value_name_int(z, "damage3", pvData[i][cDamage3]);
			cache_get_value_name_int(z, "color1", pvData[i][cColor1]);
			cache_get_value_name_int(z, "color2", pvData[i][cColor2]);
			cache_get_value_name_int(z, "paintjob", pvData[i][cPaintJob]);
			cache_get_value_name_int(z, "neon", pvData[i][cNeon]);
			pvData[i][cTogNeon] = 0;
			cache_get_value_name_int(z, "price", pvData[i][cPrice]);
			cache_get_value_name_int(z, "model", pvData[i][cModel]);
			cache_get_value_name(z, "name", vehname);
			if(!strcmp(vehname, "None", true))
			{
				format(pvData[i][cName], 128, GetVehicleModelName(pvData[i][cModel]));
			}
			else
			{
				format(pvData[i][cName], 128, vehname);
			}
			cache_get_value_name(z, "plate", tempString);
			format(pvData[i][cPlate], 16, tempString);
			cache_get_value_name_int(z, "plate_time", pvData[i][cPlateTime]);
			cache_get_value_name_int(z, "ticket", pvData[i][cTicket]);
			cache_get_value_name_int(z, "parkid", pvData[i][cParkid]);
			cache_get_value_name_int(z, "mod0", pvData[i][cMod][0]);
			cache_get_value_name_int(z, "mod1", pvData[i][cMod][1]);
			cache_get_value_name_int(z, "mod2", pvData[i][cMod][2]);
			cache_get_value_name_int(z, "mod3", pvData[i][cMod][3]);
			cache_get_value_name_int(z, "mod4", pvData[i][cMod][4]);
			cache_get_value_name_int(z, "mod5", pvData[i][cMod][5]);
			cache_get_value_name_int(z, "mod6", pvData[i][cMod][6]);
			cache_get_value_name_int(z, "mod7", pvData[i][cMod][7]);
			cache_get_value_name_int(z, "mod8", pvData[i][cMod][8]);
			cache_get_value_name_int(z, "mod9", pvData[i][cMod][9]);
			cache_get_value_name_int(z, "mod10", pvData[i][cMod][10]);
			cache_get_value_name_int(z, "mod11", pvData[i][cMod][11]);
			cache_get_value_name_int(z, "mod12", pvData[i][cMod][12]);
			cache_get_value_name_int(z, "mod13", pvData[i][cMod][13]);
			cache_get_value_name_int(z, "mod14", pvData[i][cMod][14]);
			cache_get_value_name_int(z, "mod15", pvData[i][cMod][15]);
			cache_get_value_name_int(z, "mod16", pvData[i][cMod][16]);
			cache_get_value_name_int(z, "lumber", pvData[i][cLumber]);
			cache_get_value_name_int(z, "product", pvData[i][cProduct]);

			cache_get_value_name_int(z, "Weapon1", pvData[i][cGun][0]);
			cache_get_value_name_int(z, "Weapon2", pvData[i][cGun][1]);
			cache_get_value_name_int(z, "Weapon3", pvData[i][cGun][2]);
			cache_get_value_name_int(z, "Weapon4", pvData[i][cGun][3]);
			cache_get_value_name_int(z, "Weapon5", pvData[i][cGun][4]);

			cache_get_value_name_int(z, "Ammo1", pvData[i][cAmmo][0]);
			cache_get_value_name_int(z, "Ammo2", pvData[i][cAmmo][1]);
			cache_get_value_name_int(z, "Ammo3", pvData[i][cAmmo][2]);
			cache_get_value_name_int(z, "Ammo4", pvData[i][cAmmo][3]);
			cache_get_value_name_int(z, "Ammo5", pvData[i][cAmmo][4]);

			cache_get_value_name_int(z, "component", pvData[i][cComponent]);
			cache_get_value_name_int(z, "material", pvData[i][cMaterial]);
			cache_get_value_name_int(z, "seed", pvData[i][cSeed]);
			cache_get_value_name_int(z, "marijuana", pvData[i][cMarijuana]);
			cache_get_value_name_int(z, "money", pvData[i][cMoney]);
			cache_get_value_name_int(z, "gasoil", pvData[i][cGasOil]);
			cache_get_value_name_int(z, "rental", pvData[i][cRent]);
			cache_get_value_name_int(z, "rental_remaining", pvData[i][cRentRemaining]);
			pvData[i][cRentLastTick] = (pvData[i][cRent] == -1) ? gettime() : 0;

			Iter_Add(PVehicles, i);
			if(pvData[i][cClaim] == 0 && pvData[i][cParkid] == -1)
			{
				OnPlayerVehicleRespawn(i);
			}
			else
			{
				pvData[i][cVeh] = 0;
			}
		}
		printf("[P_VEHICLE] Loaded player vehicle from: %s(%d)", pData[playerid][pName], playerid);
	}
	return 1;
}

function EngineStatus(playerid, vehicleid)
{
	new count = 0;
	foreach(new ii : PVehicles)
	{
		if(vehicleid == pvData[ii][cVeh])
		{
			if(!GetEngineStatus(pvData[ii][cVeh]))
			{
				count++;
				if(pvData[ii][cTicket] >= 1)
					return Error(playerid, "Kendaraan ini telah ditilang oleh Polisi! /v my - untuk memeriksa");

				new Float: f_vHealth;
				GetVehicleHealth(pvData[ii][cVeh], f_vHealth);
				if(f_vHealth < 350.0) 
					return Error(playerid, "Kendaraan tidak dapat Menyala, Sudah rusak!");

				if(GetVehicleFuel(pvData[ii][cVeh]) <= 0.0) 
					return Error(playerid, "Kendaraan tidak dapat Menyala, Bensin habis!");

				SwitchVehicleEngine(pvData[ii][cVeh], true);
				SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s menyalakan mesin kendaraan %s.", ReturnName(playerid), pvData[ii][cName]);
				CallLocalFunction("InfoTD_MSG", "dis", playerid, 4000, "Engine ~g~START");
				ShowNotifSukses(playerid, "Kamu berhasil menyalakan mesin kendaraan", 5000);
			}
			else
			{
				//SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s mematikan mesin kendaraan %s.", ReturnName(playerid, 0), GetVehicleNameByVehicle(GetPlayerVehicleID(playerid)));
				SwitchVehicleEngine(pvData[ii][cVeh], false);
				//Info(playerid, "Engine turn off..");
				SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mematikan mematikan kendaraan %s.", ReturnName(playerid), pvData[ii][cName]);
				CallLocalFunction("InfoTD_MSG", "dis", playerid, 4000, "Engine ~r~OFF");
				ShowNotifSukses(playerid, "Kamu berhasil mematikan mesin kendaraan", 5000);
				return 1;
			}
		}
	}

	if(count < 1)
	{	
		if(!GetEngineStatus(vehicleid))
		{
			new Float: f_vHealth;
			GetVehicleHealth(vehicleid, f_vHealth);
			if(f_vHealth < 350.0) 
				return Error(playerid, "Kendaraan tidak dapat Menyala, Sudah rusak!");

			if(GetVehicleFuel(vehicleid) <= 0.0) 
				return Error(playerid, "Kendaraan tidak dapat Menyala, Bensin habis!");

			//Info(playerid, "Mesin kendaraan tidak dapat menyala, silahkan coba lagi!");
			SwitchVehicleEngine(vehicleid, true);
			SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s menyalakan mesin kendaraan %s.", ReturnName(playerid), GetVehicleName(vehicleid));
			CallLocalFunction("InfoTD_MSG", "dis", playerid, 4000, "Engine ~g~START");
			//GameTextForPlayer(playerid, "~w~ENGINE ~r~CAN'T START", 1000, 3);
		}
		else
		{
			//SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s mematikan mesin kendaraan %s.", ReturnName(playerid, 0), GetVehicleNameByVehicle(GetPlayerVehicleID(playerid)));
			SwitchVehicleEngine(vehicleid, false);
			//Info(playerid, "Engine turn off..");
			SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mematikan mematikan kendaraan %s.", ReturnName(playerid), GetVehicleName(vehicleid));
			CallLocalFunction("InfoTD_MSG", "dis", playerid, 4000, "Engine ~r~OFF");
		}
	}
	return 1;
}

function RemovePlayerVehicle(playerid)
{
	foreach(new i : PVehicles)
	{
		if(pvData[i][cParkid] == -1)
		{
			Vehicle_GetStatus(i);
		}
		if(pvData[i][cOwner] == pData[playerid][pID])
		{
			new cQuery[2248]/*, color1, color2, paintjob*/;
			pvData[i][cOwner] = -1;
			//GetVehicleColor(pvData[i][cVeh], color1, color2);
			//paintjob = GetVehiclePaintjob(pvData[i][cVeh]);
			//pvData[i][VehicleOwned] = false;
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "UPDATE `vehicle` SET ");
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`x`='%f', ", cQuery, pvData[i][cPosX]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`y`='%f', ", cQuery, pvData[i][cPosY]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`z`='%f', ", cQuery, pvData[i][cPosZ]+0.1);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`a`='%f', ", cQuery, pvData[i][cPosA]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`health`='%f', ", cQuery, pvData[i][cHealth]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`fuel`=%d, ", cQuery, pvData[i][cFuel]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`int`=%d, ", cQuery, pvData[i][cInt]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`price`=%d, ", cQuery, pvData[i][cPrice]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`vw`=%d, ", cQuery, pvData[i][cVw]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`model`=%d, ", cQuery, pvData[i][cModel]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`name`='%s', ", cQuery, pvData[i][cName]);
			if(pvData[i][cLocked] == 1)
				mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`locked`=1, ", cQuery);
			else
				mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`locked`=0, ", cQuery);
			/*if(pvData[i][VehicleAlarm])
				mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`alarm` = 1, ", cQuery);
			else
				mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`alarm` = 0, ", cQuery);*/
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`insu`='%d', ", cQuery, pvData[i][cInsu]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`claim`='%d', ", cQuery, pvData[i][cClaim]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`claim_time`='%d', ", cQuery, pvData[i][cClaimTime]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`plate`='%e', ", cQuery, pvData[i][cPlate]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`plate_time`='%d', ", cQuery, pvData[i][cPlateTime]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`ticket`='%d', ", cQuery, pvData[i][cTicket]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`parkid`='%d', ", cQuery, pvData[i][cParkid]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`color1`=%d, ", cQuery, pvData[i][cColor1]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`color2`=%d, ", cQuery, pvData[i][cColor2]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`paintjob`=%d, ", cQuery, pvData[i][cPaintJob]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`neon`=%d, ", cQuery, pvData[i][cNeon]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`damage0`=%d, ", cQuery, pvData[i][cDamage0]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`damage1`=%d, ", cQuery, pvData[i][cDamage1]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`damage2`=%d, ", cQuery, pvData[i][cDamage2]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`damage3`=%d, ", cQuery, pvData[i][cDamage3]);
			new tempString[56];
			for(new z = 0; z < 17; z++)
			{
				format(tempString, sizeof(tempString), "mod%d", z);
				mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`%s`=%d, ", cQuery, tempString, pvData[i][cMod][z]);
			}
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`lumber`=%d, ", cQuery, pvData[i][cLumber]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`product`=%d,", cQuery, pvData[i][cProduct]);
			for(new gun = 0; gun < 5; gun ++) 
			{
				mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`Weapon%d`=%d, `Ammo%d`=%d,", cQuery, gun + 1, pvData[i][cGun][gun], gun + 1, pvData[i][cAmmo][gun]);
		    }
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`component`=%d,", cQuery, pvData[i][cComponent]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`material`=%d,", cQuery, pvData[i][cMaterial]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`seed`=%d,", cQuery, pvData[i][cSeed]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`marijuana`=%d,", cQuery, pvData[i][cMarijuana]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`money`=%d,", cQuery, pvData[i][cMoney]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`gasoil`=%d,", cQuery, pvData[i][cGasOil]);
			if(pvData[i][cRent] == -1)
			{
				new elapsed = gettime() - pvData[i][cRentLastTick];
				if(elapsed > 0) pvData[i][cRentRemaining] -= elapsed;
				if(pvData[i][cRentRemaining] < 0) pvData[i][cRentRemaining] = 0;
				pvData[i][cRentLastTick] = gettime();
			}
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`rental_remaining`=%d, ", cQuery, pvData[i][cRentRemaining]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%s`rental`=%d ", cQuery, pvData[i][cRent]);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "%sWHERE `id` = %d", cQuery, pvData[i][cID]);
			mysql_query(g_SQL, cQuery, true);

			if(pvData[i][cNeon] != 0)
			{
				SetVehicleNeonLights(pvData[i][cVeh], false, pvData[i][cNeon], 0);
			}
			
			RemoveVehicleToys(pvData[i][cVeh]);
			if(pvData[i][cVeh] != 0)
			{
				if(IsValidVehicle(pvData[i][cVeh])) 
					DestroyVehicle(pvData[i][cVeh]);

				pvData[i][cVeh] = 0;
			}
			Iter_SafeRemove(PVehicles, i, i);
		}
	}
	return 1;
}

function OnVehStarterPack(playerid, pid, model, color1, color2, cost, Float:x, Float:y, Float:z, Float:a, rental)
{
	new i = Iter_Free(PVehicles);
	
	pvData[i][cID] = cache_insert_id();
	pvData[i][cOwner] = pid;
	pvData[i][cModel] = model;
	pvData[i][cColor1] = color1;
	pvData[i][cColor2] = color2;
	pvData[i][cPaintJob] = -1;
	pvData[i][cNeon] = 0;
	pvData[i][cTogNeon] = 0;
	pvData[i][cLocked] = 0;
	pvData[i][cInsu] = 3;
	pvData[i][cClaim] = 0;
	pvData[i][cClaimTime] = 0;
	pvData[i][cTicket] = 0;
	pvData[i][cParkid] = -1;
	pvData[i][cPrice] = cost;
	pvData[i][cHealth] = 2000;
	pvData[i][cFuel] = 100;
	format(pvData[i][cPlate], 16, "None");
	format(pvData[i][cName], 128, GetVehicleModelName(pvData[i][cModel]));
	pvData[i][cPlateTime] = 0;
	pvData[i][cPosX] = x;
	pvData[i][cPosY] = y;
	pvData[i][cPosZ] = z;
	pvData[i][cPosA] = a;
	pvData[i][cInt] = GetPlayerInterior(playerid);
	pvData[i][cVw] = GetPlayerVirtualWorld(playerid);
	pvData[i][cLumber] = -1;
	pvData[i][cProduct] = 0;
	pvData[i][cComponent] = 0;
	pvData[i][cMaterial] = 0;
	pvData[i][cSeed] = 0;
	pvData[i][cMarijuana] = 0;
	pvData[i][cMoney] = 0;
	pvData[i][cGasOil] = 0;
	pvData[i][cRent] = rental;

	for(new j = 0; j < 17; j++)
	{
		pvData[i][cMod][j] = 0;
	}
	for(new s = 0; s < 5; s++)
	{
		pvData[i][cGun][s] = 0;
		pvData[i][cAmmo][s] = 0;
	}
	Iter_Add(PVehicles, i);
	OnPlayerVehicleRespawn(i);
	Servers(playerid, "Kamu telah berhasil mengclaim starterpack berupa uang "GREEN_LIGHT"$80"WHITE_E", snack, sprunk dan kendaraan sepeda 1 days");
	return 1;
}

function OnVehCreated(playerid, oid, pid, model, color1, color2, Float:x, Float:y, Float:z, Float:a)
{
	new i = Iter_Free(PVehicles);
	new price = GetVehicleCost(model);
	pvData[i][cID] = cache_insert_id();
	pvData[i][cOwner] = pid;
	pvData[i][cModel] = model;
	pvData[i][cColor1] = color1;
	pvData[i][cColor2] = color2;
	pvData[i][cPaintJob] = -1;
	pvData[i][cNeon] = 0;
	pvData[i][cTogNeon] = 0;
	pvData[i][cLocked] = 0;
	pvData[i][cInsu] = 3;
	pvData[i][cClaim] = 0;
	pvData[i][cClaimTime] = 0;
	pvData[i][cTicket] = 0;
	pvData[i][cParkid] = -1;
	pvData[i][cPrice] = price;
	pvData[i][cHealth] = 2000;
	pvData[i][cFuel] = 100;
	format(pvData[i][cPlate], 16, "None");
	format(pvData[i][cName], 128, GetVehicleModelName(pvData[i][cModel]));
	pvData[i][cPlateTime] = 0;
	pvData[i][cPosX] = x;
	pvData[i][cPosY] = y;
	pvData[i][cPosZ] = z;
	pvData[i][cPosA] = a;
	pvData[i][cInt] = 0;
	pvData[i][cVw] = 0;
	pvData[i][cLumber] = -1;
	pvData[i][cProduct] = 0;
	pvData[i][cComponent] = 0;
	pvData[i][cMaterial] = 0;
	pvData[i][cSeed] = 0;
	pvData[i][cMarijuana] = 0;
	pvData[i][cMoney] = 0;
	pvData[i][cGasOil] = 0;
	pvData[i][cRent] = 0;

	for(new j = 0; j < 17; j++)
	{
		pvData[i][cMod][j] = 0;
	}
	for(new s = 0; s < 5; s++)
	{
		pvData[i][cGun][s] = 0;
		pvData[i][cAmmo][s] = 0;
	}
	Iter_Add(PVehicles, i);
	OnPlayerVehicleRespawn(i);
	Servers(playerid, "Anda telah membuat kendaraan kepada %s dengan (model=%d, color1=%d, color2=%d)", pData[oid][pName], model, color1, color2);
	return 1;
}

function OnVehBuyPV(playerid, pid, model, color1, color2, cost, Float:x, Float:y, Float:z, Float:a)
{
	new i = Iter_Free(PVehicles);

	pvData[i][cID] = cache_insert_id();
	pvData[i][cOwner] = pid;
	pvData[i][cModel] = model;
	pvData[i][cColor1] = color1;
	pvData[i][cColor2] = color2;
	pvData[i][cPaintJob] = -1;
	pvData[i][cNeon] = 0;
	pvData[i][cTogNeon] = 0;
	pvData[i][cLocked] = 0;
	pvData[i][cInsu] = 3;
	pvData[i][cClaim] = 0;
	pvData[i][cClaimTime] = 0;
	pvData[i][cTicket] = 0;
	pvData[i][cParkid] = -1;
	pvData[i][cPrice] = cost;
	pvData[i][cHealth] = 2000;
	pvData[i][cFuel] = 100;
	format(pvData[i][cPlate], 16, "None");
	format(pvData[i][cName], 128, GetVehicleModelName(pvData[i][cModel]));
	pvData[i][cPlateTime] = 0;
	pvData[i][cPosX] = x;
	pvData[i][cPosY] = y;
	pvData[i][cPosZ] = z;
	pvData[i][cPosA] = a;
	pvData[i][cInt] = 0;
	pvData[i][cVw] = 0;
	pvData[i][cLumber] = -1;
	pvData[i][cProduct] = 0;
	pvData[i][cComponent] = 0;
	pvData[i][cMaterial] = 0;
	pvData[i][cSeed] = 0;
	pvData[i][cMarijuana] = 0;
	pvData[i][cMoney] = 0;
	pvData[i][cGasOil] = 0;
	pvData[i][cRent] = 0;

	for(new j = 0; j < 17; j++)
	{
		pvData[i][cMod][j] = 0;
	}
	for(new s = 0; s < 5; s++)
	{
		pvData[i][cGun][s] = 0;
		pvData[i][cAmmo][s] = 0;
	}

	Iter_Add(PVehicles, i);
	OnPlayerVehicleRespawn(i);
	Servers(playerid, "Anda telah membeli kendaraan seharga %s dengan model %s(%d)", FormatMoney(GetVehicleCost(model)), GetVehicleModelName(model), model);
	SetPlayerPosition(playerid, 1283.73, -1300.59, 13.38, 84.92, 0);
	pData[playerid][pBuyPvModel] = 0;
	return 1;
}

function OnVehBuyVIPPV(playerid, pid, model, color1, color2, cost, Float:x, Float:y, Float:z, Float:a)
{
	new i = Iter_Free(PVehicles);
	pvData[i][cID] = cache_insert_id();
	pvData[i][cOwner] = pid;
	pvData[i][cModel] = model;
	pvData[i][cColor1] = color1;
	pvData[i][cColor2] = color2;
	pvData[i][cPaintJob] = -1;
	pvData[i][cNeon] = 0;
	pvData[i][cTogNeon] = 0;
	pvData[i][cLocked] = 0;
	pvData[i][cInsu] = 3;
	pvData[i][cClaim] = 0;
	pvData[i][cClaimTime] = 0;
	pvData[i][cTicket] = 0;
	pvData[i][cParkid] = -1;
	pvData[i][cPrice] = cost;
	pvData[i][cHealth] = 2000;
	pvData[i][cFuel] = 100;
	format(pvData[i][cPlate], 16, "None");
	format(pvData[i][cName], 128, GetVehicleModelName(pvData[i][cModel]));
	pvData[i][cPlateTime] = 0;
	pvData[i][cPosX] = x;
	pvData[i][cPosY] = y;
	pvData[i][cPosZ] = z;
	pvData[i][cPosA] = a;
	pvData[i][cInt] = 0;
	pvData[i][cVw] = 0;
	pvData[i][cLumber] = -1;
	pvData[i][cProduct] = 0;
	pvData[i][cComponent] = 0;
	pvData[i][cMaterial] = 0;
	pvData[i][cSeed] = 0;
	pvData[i][cMarijuana] = 0;
	pvData[i][cMoney] = 0;
	pvData[i][cGasOil] = 0;
	pvData[i][cRent] = 0;

	for(new j = 0; j < 17; j++)
	{
		pvData[i][cMod][j] = 0;
	}
	for(new s = 0; s < 5; s++)
	{
		pvData[i][cGun][s] = 0;
		pvData[i][cAmmo][s] = 0;
	}

	Iter_Add(PVehicles, i);
	OnPlayerVehicleRespawn(i);
	Servers(playerid, "Anda telah membeli kendaraan VIP seharga %d gold dengan model %s(%d)", GetVipVehicleCost(model), GetVehicleModelName(model), model);
	SetPlayerPosition(playerid, 1283.73, -1300.59, 13.38, 84.92, 0);
	return 1;
}

function OnVehRentPV(playerid, pid, model, color1, color2, cost, Float:x, Float:y, Float:z, Float:a, rental)
{
	new i = Iter_Free(PVehicles);
	
	pvData[i][cID] = cache_insert_id();
	pvData[i][cOwner] = pid;
	pvData[i][cModel] = model;
	pvData[i][cColor1] = color1;
	pvData[i][cColor2] = color2;
	pvData[i][cPaintJob] = -1;
	pvData[i][cNeon] = 0;
	pvData[i][cTogNeon] = 0;
	pvData[i][cLocked] = 0;
	pvData[i][cInsu] = 3;
	pvData[i][cClaim] = 0;
	pvData[i][cClaimTime] = 0;
	pvData[i][cTicket] = 0;
	pvData[i][cParkid] = -1;
	pvData[i][cPrice] = cost;
	pvData[i][cHealth] = 2000;
	pvData[i][cFuel] = 100;
	format(pvData[i][cPlate], 16, "None");
	format(pvData[i][cName], 128, GetVehicleModelName(pvData[i][cModel]));
	pvData[i][cPlateTime] = 0;
	pvData[i][cPosX] = x;
	pvData[i][cPosY] = y;
	pvData[i][cPosZ] = z;
	pvData[i][cPosA] = a;
	pvData[i][cInt] = 0;
	pvData[i][cVw] = 0;
	pvData[i][cLumber] = -1;
	pvData[i][cProduct] = 0;
	pvData[i][cComponent] = 0;
	pvData[i][cMaterial] = 0;
	pvData[i][cSeed] = 0;
	pvData[i][cMarijuana] = 0;
	pvData[i][cMoney] = 0;
	pvData[i][cGasOil] = 0;
	pvData[i][cRent] = rental;

	for(new j = 0; j < 17; j++)
	{
		pvData[i][cMod][j] = 0;
	}
	for(new s = 0; s < 5; s++)
	{
		pvData[i][cGun][s] = 0;
		pvData[i][cAmmo][s] = 0;
	}

	Iter_Add(PVehicles, i);
	OnPlayerVehicleRespawn(i);
	Servers(playerid, "Anda telah menyewa kendaraan seharga $500 / one days dengan model %s(%d)", GetVehicleModelName(model), model);
	SetPlayerPosition(playerid, 1283.73, -1300.59, 13.38, 84.92, 0);
	pData[playerid][pBuyPvModel] = 0;
	return 1;
}

/*function OnVehBuyPV(playerid, pid, model, color1, color2, cost, Float:x, Float:y, Float:z, Float:a)
{
	new i = Iter_Free(PVehicles);
	new deid = pData[playerid][pGetDEID];

	pvData[i][cID] = cache_insert_id();
	pvData[i][cOwner] = pid;
	pvData[i][cModel] = model;
	pvData[i][cColor1] = color1;
	pvData[i][cColor2] = color2;
	pvData[i][cPaintJob] = -1;
	pvData[i][cNeon] = 0;
	pvData[i][cTogNeon] = 0;
	pvData[i][cLocked] = 0;
	pvData[i][cInsu] = 3;
	pvData[i][cClaim] = 0;
	pvData[i][cClaimTime] = 0;
	pvData[i][cTicket] = 0;
	pvData[i][cParkid] = -1;
	pvData[i][cPrice] = cost;
	pvData[i][cHealth] = 2000;
	pvData[i][cFuel] = 100;
	format(pvData[i][cPlate], 16, "None");
	format(pvData[i][cName], 128, GetVehicleModelName(pvData[i][cModel]));
	pvData[i][cPlateTime] = 0;
	pvData[i][cPosX] = x;
	pvData[i][cPosY] = y;
	pvData[i][cPosZ] = z;
	pvData[i][cPosA] = a;
	pvData[i][cInt] = drData[deid][dVehInt];
	pvData[i][cVw] = drData[deid][dVehVW];
	pvData[i][cLumber] = -1;
	pvData[i][cProduct] = 0;
	pvData[i][cComponent] = 0;
	pvData[i][cMaterial] = 0;
	pvData[i][cSeed] = 0;
	pvData[i][cMarijuana] = 0;
	pvData[i][cMoney] = 0;
	pvData[i][cGasOil] = 0;
	pvData[i][cRent] = 0;

	for(new j = 0; j < 17; j++)
	{
		pvData[i][cMod][j] = 0;
	}
	for(new s = 0; s < 5; s++)
	{
		pvData[i][cGun][s] = 0;
		pvData[i][cAmmo][s] = 0;
	}
	Iter_Add(PVehicles, i);
	OnPlayerVehicleRespawn(i);
	Servers(playerid, "Anda telah membeli kendaraan seharga %s dengan model %s(%d)", FormatMoney(pData[playerid][pGetDEIDPRICE]), GetVehicleModelName(model), model);
	SetPlayerRaceCheckpoint(playerid, 1, x, y, z, 0.0, 0.0, 0.0, 3.5);
	Info(playerid, "Pergi menuju checkpoint untuk mengambil kendaraan yang sudah dibeli");
	
	new Float:PX, Float:PY, Float:PZ;
	GetPlayerPos(playerid, PX, PY, PZ);
	SetPlayerPos(playerid, PX, PY, PZ+0.5);
	
	drData[deid][dStock] -= 1;
	drData[deid][dMoney] += pData[playerid][pGetDEIDPRICE];
	Dealer_Save(deid);
	Dealer_Refresh(deid);

	pData[playerid][pGetDEID] = -1;
	pData[playerid][pBuyPvModel] = 0;
	pData[playerid][pGetDEIDPRICE] = 0;
	return 1;
}

function OnVehBuyVIPPV(playerid, pid, model, color1, color2, cost, Float:x, Float:y, Float:z, Float:a)
{
	new i = Iter_Free(PVehicles);
	pvData[i][cID] = cache_insert_id();
	pvData[i][cOwner] = pid;
	pvData[i][cModel] = model;
	pvData[i][cColor1] = color1;
	pvData[i][cColor2] = color2;
	pvData[i][cPaintJob] = -1;
	pvData[i][cNeon] = 0;
	pvData[i][cTogNeon] = 0;
	pvData[i][cLocked] = 0;
	pvData[i][cInsu] = 3;
	pvData[i][cClaim] = 0;
	pvData[i][cClaimTime] = 0;
	pvData[i][cTicket] = 0;
	pvData[i][cParkid] = -1;
	pvData[i][cPrice] = cost;
	pvData[i][cHealth] = 2000;
	pvData[i][cFuel] = 100;
	format(pvData[i][cPlate], 16, "None");
	format(pvData[i][cName], 128, GetVehicleModelName(pvData[i][cModel]));
	pvData[i][cPlateTime] = 0;
	pvData[i][cPosX] = x;
	pvData[i][cPosY] = y;
	pvData[i][cPosZ] = z;
	pvData[i][cPosA] = a;
	pvData[i][cInt] = 0;
	pvData[i][cVw] = 0;
	pvData[i][cLumber] = -1;
	pvData[i][cProduct] = 0;
	pvData[i][cComponent] = 0;
	pvData[i][cMaterial] = 0;
	pvData[i][cSeed] = 0;
	pvData[i][cMarijuana] = 0;
	pvData[i][cMoney] = 0;
	pvData[i][cGasOil] = 0;
	pvData[i][cRent] = 0;

	for(new j = 0; j < 17; j++)
	{
		pvData[i][cMod][j] = 0;
	}
	for(new s = 0; s < 5; s++)
	{
		pvData[i][cGun][s] = 0;
		pvData[i][cAmmo][s] = 0;
	}
	Iter_Add(PVehicles, i);
	OnPlayerVehicleRespawn(i);
	Servers(playerid, "Anda telah membeli kendaraan VIP seharga %d gold dengan model %s(%d)", GetVipVehicleCost(model), GetVehicleModelName(model), model);
	SetPlayerRaceCheckpoint(playerid, 1, x, y, z, 0.0, 0.0, 0.0, 3.5);
	Info(playerid, "Pergi menuju checkpoint untuk mengambil kendaraan yang sudah dibeli");

	new Float:PX, Float:PY, Float:PZ;
	GetPlayerPos(playerid, PX, PY, PZ);
	SetPlayerPos(playerid, PX, PY, PZ);
	
	pData[playerid][pGetDEID] = -1;
	pData[playerid][pBuyPvModel] = 0;
	return 1;
}

function OnVehRentPV(playerid, pid, model, color1, color2, cost, Float:x, Float:y, Float:z, Float:a, rental)
{
	new i = Iter_Free(PVehicles);
	new deid = pData[playerid][pGetDEID];
	
	pvData[i][cID] = cache_insert_id();
	pvData[i][cOwner] = pid;
	pvData[i][cModel] = model;
	pvData[i][cColor1] = color1;
	pvData[i][cColor2] = color2;
	pvData[i][cPaintJob] = -1;
	pvData[i][cNeon] = 0;
	pvData[i][cTogNeon] = 0;
	pvData[i][cLocked] = 0;
	pvData[i][cInsu] = 3;
	pvData[i][cClaim] = 0;
	pvData[i][cClaimTime] = 0;
	pvData[i][cTicket] = 0;
	pvData[i][cParkid] = -1;
	pvData[i][cPrice] = cost;
	pvData[i][cHealth] = 2000;
	pvData[i][cFuel] = 100;
	format(pvData[i][cPlate], 16, "None");
	format(pvData[i][cName], 128, GetVehicleModelName(pvData[i][cModel]));
	pvData[i][cPlateTime] = 0;
	pvData[i][cPosX] = x;
	pvData[i][cPosY] = y;
	pvData[i][cPosZ] = z;
	pvData[i][cPosA] = a;
	pvData[i][cInt] = drData[deid][dVehInt];
	pvData[i][cVw] = drData[deid][dVehVW];
	pvData[i][cLumber] = -1;
	pvData[i][cProduct] = 0;
	pvData[i][cComponent] = 0;
	pvData[i][cMaterial] = 0;
	pvData[i][cSeed] = 0;
	pvData[i][cMarijuana] = 0;
	pvData[i][cMoney] = 0;
	pvData[i][cGasOil] = 0;
	pvData[i][cRent] = rental;

	for(new j = 0; j < 17; j++)
	{
		pvData[i][cMod][j] = 0;
	}
	for(new s = 0; s < 5; s++)
	{
		pvData[i][cGun][s] = 0;
		pvData[i][cAmmo][s] = 0;
	}
	Iter_Add(PVehicles, i);
	OnPlayerVehicleRespawn(i);
	Servers(playerid, "Anda telah menyewa kendaraan selama 1 hari dengan harga %s model %s(%d)", FormatMoney(pData[playerid][pGetDEIDPRICE]), GetVehicleModelName(model), model);
	SetPlayerRaceCheckpoint(playerid, 1, x, y, z, 0.0, 0.0, 0.0, 3.5);
	Info(playerid, "Pergi menuju checkpoint untuk mengambil kendaraan yang sudah disewa");

	new Float:PX, Float:PY, Float:PZ;
	GetPlayerPos(playerid, PX, PY, PZ);
	SetPlayerPos(playerid, PX, PY, PZ+0.5);
	
	drData[deid][dStock] -= 1;
	drData[deid][dMoney] += pData[playerid][pGetDEIDPRICE];
	Dealer_Save(deid);
	Dealer_Refresh(deid);

	pData[playerid][pGetDEID] = -1;
	pData[playerid][pBuyPvModel] = 0;
	pData[playerid][pGetDEIDPRICE] = 0;
	return 1;
}*/



function OnVehRenidPV(playerid, pid, model, color1, color2, cost, Float:x, Float:y, Float:z, Float:a, rental)
{
	new i = Iter_Free(PVehicles);
	new renid = pData[playerid][pGetRENID];
	
	pvData[i][cID] = cache_insert_id();
	pvData[i][cOwner] = pid;
	pvData[i][cModel] = model;
	pvData[i][cColor1] = color1;
	pvData[i][cColor2] = color2;
	pvData[i][cPaintJob] = -1;
	pvData[i][cNeon] = 0;
	pvData[i][cTogNeon] = 0;
	pvData[i][cLocked] = 0;
	pvData[i][cInsu] = 3;
	pvData[i][cClaim] = 0;
	pvData[i][cClaimTime] = 0;
	pvData[i][cTicket] = 0;
	pvData[i][cParkid] = -1;
	pvData[i][cPrice] = cost;
	pvData[i][cHealth] = 2000;
	pvData[i][cFuel] = 100;
	format(pvData[i][cPlate], 16, "None");
	format(pvData[i][cName], 128, GetVehicleModelName(pvData[i][cModel]));
	pvData[i][cPlateTime] = 0;
	pvData[i][cPosX] = x;
	pvData[i][cPosY] = y;
	pvData[i][cPosZ] = z;
	pvData[i][cPosA] = a;
	pvData[i][cInt] = 0;
	pvData[i][cVw] = 0;
	pvData[i][cLumber] = -1;
	pvData[i][cProduct] = 0;
	pvData[i][cComponent] = 0;
	pvData[i][cMaterial] = 0;
	pvData[i][cSeed] = 0;
	pvData[i][cMarijuana] = 0;
	pvData[i][cMoney] = 0;
	pvData[i][cGasOil] = 0;
	pvData[i][cRent] = rental;

	for(new j = 0; j < 17; j++)
	{
		pvData[i][cMod][j] = 0;
	}
	for(new s = 0; s < 5; s++)
	{
		pvData[i][cGun][s] = 0;
		pvData[i][cAmmo][s] = 0;
	}	
	Iter_Add(PVehicles, i);
	OnPlayerVehicleRespawn(i);

	SetPlayerRaceCheckpoint(playerid, 1, x, y, z, 0.0, 0.0, 0.0, 3.5);
	Info(playerid, "Anda telah menyewa kendaraan selama 1 hari dengan harga %s model %s(%d)", FormatMoney(rnData[renid][rPrice]), GetVehicleModelName(model), model);
	Info(playerid, "Pergi menuju checkpoint untuk mengambil kendaraan yang sudah disewa");

	new Float:PX, Float:PY, Float:PZ;
	GetPlayerPos(playerid, PX, PY, PZ);
	SetPlayerPos(playerid, PX, PY, PZ+0.5);

	pData[playerid][pGetRENID] = -1;
	return 1;
}



function RespawnPV(vehicleid)
{
	SetVehicleToRespawn(vehicleid);
	SetValidVehicleHealth(vehicleid, 2000);
	SetVehicleFuel(vehicleid, 100);
	return 1;
}

// Private Vehicle Player System Commands

CMD:aeject(playerid, params[])
{
	if(pData[playerid][pAdmin] > 1)
		return Error(playerid, "Anda bukan Admin!");

	new vehicleid = GetPlayerVehicleID(playerid);
	if(IsPlayerInAnyVehicle(playerid) && GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
	{
		new otherid;
		if(sscanf(params, "u", otherid))
			return Usage(playerid, "/aeject [playerid id/name]");

		if(IsPlayerInVehicle(otherid, vehicleid))
		{
			SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s telah menendang %s dari kendaraannya.", ReturnName(playerid));
			Servers(otherid, "{ff0000}%s {ffffff}telah menendang anda dari kendaraan", pData[playerid][pAdminname]);
			RemovePlayerFromVehicle(otherid);
		}
		else
		{
			Error(otherid, "Player/Target tidak berada didalam Kendaraan");
		}
	}
	else
	{
		Error(playerid, "Anda tidak berada didalam kendaraan");
	}
	return 1;
}

CMD:eject(playerid, params[])
{
	new vehicleid = GetPlayerVehicleID(playerid);
	if(IsPlayerInAnyVehicle(playerid) && GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
	{
		new otherid;
		if(sscanf(params, "u", otherid))
			return Usage(playerid, "/eject [playerid id/name]");

		if(IsPlayerInVehicle(otherid, vehicleid))
		{
			SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s telah menendang %s dari kendaraannya.", ReturnName(playerid), ReturnName(otherid));
			Servers(otherid, "%s telah menendang anda dari kendaraan", pData[playerid][pName]);
			RemovePlayerFromVehicle(otherid);
		}
		else
		{
			Error(otherid, "Player/Target tidak berada didalam Kendaraan");
		}
	}
	else
	{
		Error(playerid, "Anda tidak berada didalam kendaraan");
	}
	return 1;
}

// SA-MP 0.3.7 vehicle palette (256 entries); HEX inputs are mapped to nearest palette entry.
new const PVVehiclePalette[256] =
{
    0x000000,    0xF5F5F5,    0x2A77A1,    0x840410,    0x263739,    0x86446E,    0xD78E10,    0x4C75B7,
    0xBDBEC6,    0x5E7072,    0x46597A,    0x656A79,    0x5D7E8D,    0x58595A,    0xD6DAD6,    0x9CA1A3,
    0x335F3F,    0x730E1A,    0x7B0A2A,    0x9F9D94,    0x3B4E78,    0x732E3E,    0x691E3B,    0x96918C,
    0x515459,    0x3F3E45,    0xA5A9A7,    0x635C5A,    0x3D4A68,    0x979592,    0x421F21,    0x5F272B,
    0x8494AB,    0x767B7C,    0x646464,    0x5A5752,    0x252527,    0x2D3A35,    0x93A396,    0x6D7A88,
    0x221918,    0x6F675F,    0x7C1C2A,    0x5F0A15,    0x193826,    0x5D1B20,    0x9D9872,    0x7A7560,
    0x989586,    0xADB0B0,    0x848988,    0x304F45,    0x4D6268,    0x162248,    0x272F4B,    0x7D6256,
    0x9EA4AB,    0x9C8D71,    0x6D1822,    0x4E6881,    0x9C9C98,    0x917347,    0x661C26,    0x949D9F,
    0xA4A7A5,    0x8E8C46,    0x341A1E,    0x6A7A8C,    0xAAAD8E,    0xAB988F,    0x851F2E,    0x6F8297,
    0x585853,    0x9AA790,    0x601A23,    0x20202C,    0xA4A096,    0xAA9D84,    0x78222B,    0x0E316D,
    0x722A3F,    0x7B715E,    0x741D28,    0x1E2E32,    0x4D322F,    0x7C1B44,    0x2E5B20,    0x395A83,
    0x6D2837,    0xA7A28F,    0xAFB1B1,    0x364155,    0x6D6C6E,    0x0F6A89,    0x204B6B,    0x2B3E57,
    0x9B9F9D,    0x6C8495,    0x4D8495,    0xAE9B7F,    0x406C8F,    0x1F253B,    0xAB9276,    0x134573,
    0x96816C,    0x64686A,    0x105082,    0xA19983,    0x385694,    0x525661,    0x7F6956,    0x8C929A,
    0x596E87,    0x473532,    0x44624F,    0x730A27,    0x223457,    0x640D1B,    0xA3ADC6,    0x695853,
    0x9B8B80,    0x620B1C,    0x5B5D5E,    0x624428,    0x731827,    0x1B376D,    0xEC6AAE,    0x000000,
    0x177517,    0x210606,    0x125478,    0x452A0D,    0x571E1E,    0x010701,    0x25225A,    0x2C89AA,
    0x8A4DBD,    0x35963A,    0xB7B7B7,    0x464C8D,    0x84888C,    0x817867,    0x817A26,    0x6A506F,
    0x583E6F,    0x8CB972,    0x824F78,    0x6D276A,    0x1E1D13,    0x1E1306,    0x1F2518,    0x2C4531,
    0x1E4C99,    0x2E5F43,    0x1E9948,    0x1E9999,    0x999976,    0x7C8499,    0x992E1E,    0x2C1E08,
    0x142407,    0x993E4D,    0x1E4C99,    0x198181,    0x1A292A,    0x16616F,    0x1B6687,    0x6C3F99,
    0x481A0E,    0x7A7399,    0x746D99,    0x53387E,    0x222407,    0x3E190C,    0x46210E,    0x991E1E,
    0x8D4C8D,    0x805B80,    0x7B3E7E,    0x3C1737,    0x733517,    0x781818,    0x83341A,    0x8E2F1C,
    0x7E3E53,    0x7C6D7C,    0x020C02,    0x072407,    0x163012,    0x16301B,    0x642B4F,    0x368452,
    0x999590,    0x818D96,    0x99991E,    0x7F994C,    0x839292,    0x788222,    0x2B3C99,    0x3A3A0B,
    0x8A794E,    0x0E1F49,    0x15371C,    0x15273A,    0x375775,    0x060820,    0x071326,    0x20394B,
    0x2C5089,    0x15426C,    0x103250,    0x241663,    0x692015,    0x8C8D94,    0x516013,    0x090F02,
    0x8C573A,    0x52888E,    0x995C52,    0x99581E,    0x993A63,    0x998F4E,    0x99311E,    0x0D1842,
    0x521E1E,    0x42420D,    0x4C991E,    0x082A1D,    0x96821D,    0x197F19,    0x3B141F,    0x745217,
    0x893F8D,    0x7E1A6C,    0x0B370B,    0x27450D,    0x071F24,    0x784573,    0x8A653A,    0x732617,
    0x319490,    0x56941D,    0x59163D,    0x1B8A2F,    0x38160B,    0x041804,    0x355D8E,    0x2E3F5B,
    0x561A28,    0x4E0E27,    0x706C67,    0x3B3E42,    0x2E2D33,    0x7B7E7D,    0x4A4442,    0x28344E

};

stock PV_HexDigit(value)
{
    if(value >= '0' && value <= '9') return value - '0';
    if(value >= 'A' && value <= 'F') return value - 'A' + 10;
    if(value >= 'a' && value <= 'f') return value - 'a' + 10;
    return -1;
}

stock PV_ParseHexColor(const input[], &rgb)
{
    new value[16], len;
    format(value, sizeof(value), "%s", input);
    if(value[0] == '#')
    {
        new temp[16];
        strmid(temp, value, 1, strlen(value), sizeof(temp));
        format(value, sizeof(value), "%s", temp);
    }
    if(value[0] == '0' && (value[1] == 'x' || value[1] == 'X'))
    {
        new temp[16];
        strmid(temp, value, 2, strlen(value), sizeof(temp));
        format(value, sizeof(value), "%s", temp);
    }
    len = strlen(value);
    if(len == 3)
    {
        new expanded[7];
        format(expanded, sizeof(expanded), "%c%c%c%c%c%c",
            value[0], value[0], value[1], value[1], value[2], value[2]);
        format(value, sizeof(value), "%s", expanded);
        len = 6;
    }
    if(len < 3 || len > 6) return 0;
    while(len < 6)
    {
        strins(value, "0", 0);
        len++;
    }
    rgb = 0;
    for(new i = 0; i < 6; i++)
    {
        new digit = PV_HexDigit(value[i]);
        if(digit < 0) return 0;
        rgb = (rgb << 4) | digit;
    }
    return 1;
}

stock PV_IsAllowedVehicleModel(model)
{
    // Admin vehicle creation is limited to ordinary, non-combat vehicle models.
    switch(model)
    {
        case 425, 432, 447, 464, 465, 476, 501, 520, 564, 601: return 0;
    }
    return (model >= 400 && model <= 611);
}

stock PV_ParseVehicleColor(const input[])
{
    if(IsNumeric(input))
    {
        new id = strval(input);
        return (id >= 0 && id <= 255) ? id : -1;
    }
    if(!strcmp(input, "black", true)) return 0;
    if(!strcmp(input, "white", true)) return 1;
    if(!strcmp(input, "blue", true)) return 7;
    if(!strcmp(input, "red", true)) return 3;
    if(!strcmp(input, "yellow", true)) return 6;
    if(!strcmp(input, "green", true)) return 128;
    if(!strcmp(input, "darkgreen", true) || !strcmp(input, "dark_green", true)) return 37;
    if(!strcmp(input, "purple", true)) return 5;
    if(!strcmp(input, "pink", true)) return 126;
    if(!strcmp(input, "silver", true)) return 15;
    if(!strcmp(input, "gray", true) || !strcmp(input, "grey", true)) return 13;
    if(!strcmp(input, "brown", true)) return 123;
    if(!strcmp(input, "maroon", true)) return 17;
    if(!strcmp(input, "cyan", true)) return 155;
    new rgb;
    if(!PV_ParseHexColor(input, rgb)) return -1;
    new red = (rgb >> 16) & 0xFF, green = (rgb >> 8) & 0xFF, blue = rgb & 0xFF;
    new best = 0, bestDistance = 2147483647;
    for(new i = 0; i < 256; i++)
    {
        new pr = (PVVehiclePalette[i] >> 16) & 0xFF;
        new pg = (PVVehiclePalette[i] >> 8) & 0xFF;
        new pb = PVVehiclePalette[i] & 0xFF;
        new dr = red-pr, dg = green-pg, db = blue-pb;
        new distance = dr*dr + dg*dg + db*db;
        if(distance < bestDistance) { bestDistance = distance; best = i; }
    }
    return best;
}

new ChechVehIndex[MAX_PLAYERS];
new ChechVehDbId[MAX_PLAYERS];

CMD:chechveh(playerid, params[])
{
    if(!isnull(params)) return Usage(playerid, "/chechveh");
    new index = Vehicle_Nearest(playerid);
    if(index < 0) return Error(playerid, "Tidak ada kendaraan terdekat.");
    if(!IsValidVehicle(pvData[index][cVeh]))
        return Error(playerid, "Kendaraan terdekat sedang tidak berada di dunia.");
    ChechVehIndex[playerid] = index;
    ChechVehDbId[playerid] = pvData[index][cID];
    new query[640];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT username, (SELECT COALESCE(SUM(quantity),0) FROM fish_vehicle_cargo WHERE vehicle_db_id=%d) AS fish_quantity, (SELECT COALESCE(SUM(total_weight),0) FROM fish_vehicle_cargo WHERE vehicle_db_id=%d) AS fish_weight, (SELECT COALESCE(SUM(quantity),0) FROM fish_vehicle_junk WHERE vehicle_db_id=%d) AS junk_quantity FROM players WHERE reg_id=%d LIMIT 1",
        pvData[index][cID], pvData[index][cID], pvData[index][cID], pvData[index][cOwner]);
    mysql_tquery(g_SQL, query, "ChechVeh_OnLoaded", "dd", playerid, pvData[index][cID]);
    return 1;
}

forward ChechVeh_OnLoaded(playerid, vehicle_db_id);
public ChechVeh_OnLoaded(playerid, vehicle_db_id)
{
    if(!IsPlayerConnected(playerid) || ChechVehDbId[playerid] != vehicle_db_id) return 1;
    new index = ChechVehIndex[playerid];
    if(index < 0 || index >= MAX_PRIVATE_VEHICLE || pvData[index][cID] != vehicle_db_id)
        return Error(playerid, "Data kendaraan berubah. Silakan ulangi /chechveh.");
    new owner[MAX_PLAYER_NAME], fishQuantity, fishWeight, junkQuantity;
    if(cache_num_rows())
    {
        cache_get_value_name(0, "username", owner);
        cache_get_value_name_int(0, "fish_quantity", fishQuantity);
        cache_get_value_name_int(0, "fish_weight", fishWeight);
        cache_get_value_name_int(0, "junk_quantity", junkQuantity);
    }
    else format(owner, sizeof(owner), "Tidak diketahui");
    new vehicleid = pvData[index][cVeh], locked[16], status[24], vehicleType[16];
    if(pvData[index][cLocked]) format(locked, sizeof(locked), "Terkunci");
    else format(locked, sizeof(locked), "Terbuka");
    if(vehicleid > 0 && IsValidVehicle(vehicleid)) format(status, sizeof(status), "Spawned");
    else format(status, sizeof(status), "Stored");
    if(pvData[index][cRent] == -1 || pvData[index][cRent] > gettime()) format(vehicleType, sizeof(vehicleType), "Rental");
    else format(vehicleType, sizeof(vehicleType), "Private");
    SendClientMessageEx(playerid, COLOR_YELLOW, "===== INFORMASI KENDARAAN TERDEKAT =====");
    SendClientMessageEx(playerid, COLOR_WHITE, "Model: %s (%d) | Vehicle ID: %d | Database ID: %d",
        GetVehicleModelName(pvData[index][cModel]), pvData[index][cModel], vehicleid, vehicle_db_id);
    SendClientMessageEx(playerid, COLOR_WHITE, "Pemilik: %s | Tipe: %s | Status: %s | Kunci: %s",
        owner, vehicleType, status, locked);
    if(vehicleid > 0 && IsValidVehicle(vehicleid))
    {
        new engineText[16], trunkText[16];
        if(GetEngineStatus(vehicleid)) format(engineText, sizeof(engineText), "Aktif");
        else format(engineText, sizeof(engineText), "Mati");
        if(GetTrunkStatus(vehicleid)) format(trunkText, sizeof(trunkText), "Terbuka");
        else format(trunkText, sizeof(trunkText), "Tertutup");
        SendClientMessageEx(playerid, COLOR_WHITE, "Health: %.1f | Mesin: %s | Bagasi: %s",
            pvData[index][cHealth], engineText, trunkText);
    }
    SendClientMessageEx(playerid, COLOR_GREEN, "Fish Cargo: %d ekor/unit | %d kg | Fishing Junk: %d unit",
        fishQuantity, fishWeight, junkQuantity);
    return 1;
}

CMD:createpv(playerid, params[])
{
	if(pData[playerid][pAdmin] < 5)
		return PermissionError(playerid);

    new model, color1, color2, otherid, rest[128], modelName[64], color1Text[16], color2Text[16];
    if(sscanf(params, "uS()[128]", otherid, rest))
        return Usage(playerid, "/createpv [name/playerid] [model ID/name] [color1 ID/name/HEX] [color2 ID/name/HEX]");
    new len = strlen(rest);
    while(len > 0 && rest[len-1] <= ' ') len--;
    new color2Start = len;
    while(color2Start > 0 && rest[color2Start-1] > ' ') color2Start--;
    if(color2Start == len) return Usage(playerid, "/createpv [name/playerid] [model] [color1] [color2]");
    strmid(color2Text, rest, color2Start, len, sizeof(color2Text));
    len = color2Start;
    while(len > 0 && rest[len-1] <= ' ') len--;
    new color1Start = len;
    while(color1Start > 0 && rest[color1Start-1] > ' ') color1Start--;
    if(color1Start == len) return Usage(playerid, "/createpv [name/playerid] [model] [color1] [color2]");
    strmid(color1Text, rest, color1Start, len, sizeof(color1Text));
    while(color1Start > 0 && rest[color1Start-1] <= ' ') color1Start--;
    strmid(modelName, rest, 0, color1Start, sizeof(modelName));
    model = GetVehicleModelByName(modelName);
    color1 = PV_ParseVehicleColor(color1Text);
    color2 = PV_ParseVehicleColor(color2Text);
    if(!PV_IsAllowedVehicleModel(model)) return Error(playerid, "Model tidak ditemukan atau tidak termasuk kendaraan yang diizinkan: %s.", modelName);
    if(color1 < 0 || color2 < 0) return Error(playerid, "Warna tidak valid. Gunakan ID 0-255, nama warna, atau HEX seperti #FFF000.");
	if(otherid == INVALID_PLAYER_ID) return Error(playerid, "Invalid player ID!");
	new count = 0, limit = MAX_PLAYER_VEHICLE + pData[otherid][pVip];
	foreach(new ii : PVehicles)
	{
		if(pvData[ii][cOwner] == pData[otherid][pID])
			count++;
	}
	if(count >= limit)
	{
		Error(playerid, "This player have too many vehicles, sell a vehicle first!");
		return 1;
	}
	new cQuery[1024];
	new Float:x,Float:y,Float:z, Float:a;
	GetPlayerPos(otherid,x,y,z);
	GetPlayerFacingAngle(otherid,a);
	mysql_format(g_SQL, cQuery, sizeof(cQuery), "INSERT INTO `vehicle` (`owner`, `model`, `color1`, `color2`, `x`, `y`, `z`, `a`) VALUES (%d, %d, %d, %d, '%f', '%f', '%f', '%f')", pData[otherid][pID], model, color1, color2, x, y, z, a);
	mysql_tquery(g_SQL, cQuery, "OnVehCreated", "ddddddffff", playerid, otherid, pData[otherid][pID], model, color1, color2, x, y, z, a);
	return 1;
}

CMD:deletepv(playerid, params[])
{
	if(pData[playerid][pAdmin] < 5)
		return PermissionError(playerid);

	new vehid;
	if(sscanf(params, "d", vehid)) return Usage(playerid, "/deletepv [vehid] | /apv - for find vehid");
	if(vehid == INVALID_VEHICLE_ID) return Error(playerid, "Invalid id");

	foreach(new i : PVehicles)			
	{
		if(vehid == pvData[i][cVeh])
		{
			Servers(playerid, "Your deleted private vehicle id %d (database id: %d).", vehid, pvData[i][cID]);

			new query[128];
			mysql_format(g_SQL, query, sizeof(query), "DELETE FROM vehicle WHERE id = '%d'", pvData[i][cID]);
			mysql_tquery(g_SQL, query);

			MySQL_ResetVehicleToys(i);
			if(IsValidVehicle(pvData[i][cVeh])) 
				DestroyVehicle(pvData[i][cVeh]);
			
			Iter_SafeRemove(PVehicles, i, i);
		}
	}
	return 1;
}


CMD:destroypv(playerid, params[])
{
    if(pData[playerid][pAdmin] < 5)
        return PermissionError(playerid);

    new vehid = INVALID_VEHICLE_ID;
    if(isnull(params))
    {
        if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
            return Error(playerid, "Kamu harus menjadi pengemudi atau gunakan /destroypv [vehicleid].");
        vehid = GetPlayerVehicleID(playerid);
    }
    else if(sscanf(params, "d", vehid))
        return Usage(playerid, "/destroypv [vehicleid]");

    if(vehid <= 0 || vehid >= MAX_VEHICLES || !IsValidVehicle(vehid))
        return Error(playerid, "ID kendaraan tidak valid atau kendaraan tidak aktif.");

    new index = -1;
    foreach(new i : PVehicles)
    {
        if(pvData[i][cVeh] == vehid)
        {
            index = i;
            break;
        }
    }
    if(index == -1)
        return Error(playerid, "Kendaraan tersebut bukan private vehicle.");

    new vehicleDbId = pvData[index][cID];
    new vehicleModel = pvData[index][cModel];
    new query[160];

    mysql_format(g_SQL, query, sizeof(query),
        "DELETE FROM fish_vehicle_cargo WHERE vehicle_db_id=%d", vehicleDbId);
    mysql_tquery(g_SQL, query);
    mysql_format(g_SQL, query, sizeof(query),
        "DELETE FROM fish_vehicle_junk WHERE vehicle_db_id=%d", vehicleDbId);
    mysql_tquery(g_SQL, query);
    mysql_format(g_SQL, query, sizeof(query),
        "DELETE FROM vehicle WHERE id=%d", vehicleDbId);
    mysql_tquery(g_SQL, query);

    MySQL_ResetVehicleToys(index);
    if(GetPlayerVehicleID(playerid) == vehid)
        RemovePlayerFromVehicle(playerid);
    if(IsValidVehicle(pvData[index][cVeh]))
        DestroyVehicle(pvData[index][cVeh]);
    pvData[index][cVeh] = 0;
    Iter_SafeRemove(PVehicles, index, index);

    SendClientMessageEx(playerid, COLOR_GREEN, "Kendaraan pribadi %s (ID %d / DB %d) berhasil dihapus permanen.",
        GetVehicleModelName(vehicleModel), vehid, vehicleDbId);
    return 1;
}

/*CMD:deletepv(playerid, params[])
{
	if(pData[playerid][pAdmin] < 4)
		return PermissionError(playerid);
		
	new otherid;
	if(sscanf(params, "u", otherid)) return Usage(playerid, "/gotopv [name/playerid]");
	if(otherid == INVALID_PLAYER_ID) return Error(playerid, "Invalid playerid");
	
	new bool:found = false, msg2[512], Float:fx, Float:fy, Float:fz;
	format(msg2, sizeof(msg2), "ID\tModel\tLocation\n");
	foreach(new i : PVehicles)
	{
		if(pvData[i][cOwner] == pData[otherid][pID])
		{
			GetVehiclePos(pvData[i][cVeh], fx, fy, fz);
			format(msg2, sizeof(msg2), "%s%d\t%s\t%s\n", msg2, pvData[i][cVeh], GetVehicleModelName(pvData[i][cModel]), GetLocation(fx, fy, fz));
			found = true;
		}
	}
	if(found)
		ShowPlayerDialog(playerid, DIALOG_DELETEVEH, DIALOG_STYLE_TABLIST_HEADERS, "Delete Vehicles", msg2, "Delete", "Close");
	else
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Vehicles", "Player ini tidak memeliki kendaraan", "Close", "");
			
	return 1;
}

CMD:gotopv(playerid, params[])
{
	if(pData[playerid][pAdmin] < 4)
		return PermissionError(playerid);
		
	new otherid;
	if(sscanf(params, "u", otherid)) return Usage(playerid, "/gotopv [name/playerid]");
	if(otherid == INVALID_PLAYER_ID) return Error(playerid, "Invalid playerid");
	
	new bool:found = false, msg2[512], Float:fx, Float:fy, Float:fz;
	format(msg2, sizeof(msg2), "ID\tModel\tLocation\n");
	foreach(new i : PVehicles)
	{
		if(pvData[i][cOwner] == pData[otherid][pID])
		{
			GetVehiclePos(pvData[i][cVeh], fx, fy, fz);
			format(msg2, sizeof(msg2), "%s%d\t%s\t%s\n", msg2, pvData[i][cVeh], GetVehicleModelName(pvData[i][cModel]), GetLocation(fx, fy, fz));
			found = true;
		}
	}
	if(found)
		ShowPlayerDialog(playerid, DIALOG_GOTOVEH, DIALOG_STYLE_TABLIST_HEADERS, "Goto Vehicles", msg2, "Goto", "Close");
	else
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Vehicles", "Player ini tidak memeliki kendaraan", "Close", "");
			
	return 1;
}

CMD:getpv(playerid, params[])
{
	if(pData[playerid][pAdmin] < 4)
		return PermissionError(playerid);
		
	new otherid;
	if(sscanf(params, "u", otherid)) return Usage(playerid, "/getpv [name/playerid]");
	if(otherid == INVALID_PLAYER_ID) return Error(playerid, "Invalid playerid");
	
	new bool:found = false, msg2[512], Float:fx, Float:fy, Float:fz;
	format(msg2, sizeof(msg2), "ID\tModel\tLocation\n");
	foreach(new i : PVehicles)
	{
		if(pvData[i][cOwner] == pData[otherid][pID])
		{
			GetVehiclePos(pvData[i][cVeh], fx, fy, fz);
			format(msg2, sizeof(msg2), "%s%d\t%s\t%s\n", msg2, pvData[i][cVeh], GetVehicleModelName(pvData[i][cModel]), GetLocation(fx, fy, fz));
			found = true;
		}
	}
	if(found)
		ShowPlayerDialog(playerid, DIALOG_GETVEH, DIALOG_STYLE_TABLIST_HEADERS, "Get Vehicles", msg2, "Get", "Close");
	else
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Vehicles", "Player ini tidak memeliki kendaraan", "Close", "");
			
	return 1;
}*/

CMD:pvlist(playerid, params[])
{
	if(pData[playerid][pAdmin] < 1)
		return PermissionError(playerid);

	new count = 0, created = 0;
	foreach(new i : PVehicles)
	{
		count++;
		if(IsValidVehicle(pvData[i][cVeh]))
		{
			created++;
		}
	}
	Info(playerid, "Foreach total: %d, Created: %d", count, created);
	return 1;
}

CMD:ainsu(playerid, params[])
{
	if(pData[playerid][pAdmin] < 1)
		return PermissionError(playerid);

	new otherid;
	if(sscanf(params, "u", otherid)) return Usage(playerid, "/ainsu [name/playerid]");
	if(otherid == INVALID_PLAYER_ID || !IsPlayerConnected(otherid)) return Error(playerid, "Invalid playerid");

	new bool:found = false, msg2[512];
	format(msg2, sizeof(msg2), "ID\tInsurance\tClaim Time\tTicket\n");
	foreach(new i : PVehicles)
	{
		if(pvData[i][cVeh] == 0 && pvData[i][cClaim] == 1 || pvData[i][cTicket] >= 1)
		{
			if(pvData[i][cOwner] == pData[otherid][pID])
			{
				new statusticket[128];
				if(pvData[i][cTicket] == 0)
				{
					statusticket = "{00ff00}No{ffffff}";
				}
				else
				{
					statusticket = "{ff0000}Yes{ffffff}";
				}
				if(pvData[i][cClaimTime] != 0)
				{
					format(msg2, sizeof(msg2), "%s%d\t%s\t%s\t"RED_E"%s\n", msg2, pvData[i][cVeh], GetVehicleModelName(pvData[i][cModel]), ReturnTimelapse(gettime(), pvData[i][cClaimTime]), statusticket);
					found = true;
				}
				else
				{
					format(msg2, sizeof(msg2), "%s%d\t%s\tClaimed\t"RED_E"%s\n", msg2, pvData[i][cVeh], GetVehicleModelName(pvData[i][cModel]), statusticket);
					found = true;
				}
			}
		}
	}
	if(found)
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS, "Insurance Vehicles", msg2, "Close", "");
	else
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Vehicles", "Player tidak memeliki kendaraan", "Close", "");
	return 1;
}

CMD:apv(playerid, params[])
{
	if(pData[playerid][pAdmin] < 1)
		return PermissionError(playerid);

	new otherid;
	if(sscanf(params, "u", otherid)) return Usage(playerid, "/apv [name/playerid]");
	if(otherid == INVALID_PLAYER_ID) return Error(playerid, "Invalid playerid");

	new bool:found = false, msg2[512];
	format(msg2, sizeof(msg2), "ID\tModel\tPlate Time\tRental\n");
	foreach(new i : PVehicles)
	{
		if(pvData[i][cClaim] != 1)
		{
			if(pvData[i][cOwner] == pData[otherid][pID])
			{
				if(strcmp(pvData[i][cPlate], "None"))
				{
					if(pvData[i][cRent] != 0)
					{
						format(msg2, sizeof(msg2), "%s%d\t%s\t%s(%s)\t%s\n", msg2, pvData[i][cVeh], GetVehicleModelName(pvData[i][cModel]), pvData[i][cPlate], ReturnTimelapse(gettime(), pvData[i][cPlateTime]), PV_GetRentalTime(i));
						found = true;
					}
					else
					{
						format(msg2, sizeof(msg2), "%s%d\t%s\t%s(%s)\tOwned\n", msg2, pvData[i][cVeh], GetVehicleModelName(pvData[i][cModel]), pvData[i][cPlate], ReturnTimelapse(gettime(), pvData[i][cPlateTime]));
						found = true;
					}
				}
				else
				{
					if(pvData[i][cRent] != 0)
					{
						format(msg2, sizeof(msg2), "%s%d\t%s\t%s\t%s\n", msg2, pvData[i][cVeh], GetVehicleModelName(pvData[i][cModel]), pvData[i][cPlate], PV_GetRentalTime(i));
						found = true;
					}
					else
					{
						format(msg2, sizeof(msg2), "%s%d\t%s\t%s\tOwned\n", msg2, pvData[i][cVeh], GetVehicleModelName(pvData[i][cModel]), pvData[i][cPlate]);
						found = true;
					}
				}
			}
		}
	}
	if(found)
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS, "Player Vehicles", msg2, "Close", "");
	else
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Vehicles", "Player ini tidak memeliki kendaraan", "Close", "");

	/*new bool:found = false, msg2[512], Float:fx, Float:fy, Float:fz;
	format(msg2, sizeof(msg2), "ID\tModel\tPlate\tPlate Time\n");
	foreach(new i : PVehicles)
	{
		if(pvData[i][cOwner] == pData[otherid][pID])
		{
			if(strcmp(pvData[i][cPlate], "None"))
			{
				GetVehiclePos(pvData[i][cVeh], fx, fy, fz);
				format(msg2, sizeof(msg2), "%s%d\t%s(id: %d)\t%s\t%s\n", msg2, pvData[i][cVeh], GetVehicleModelName(pvData[i][cModel]), pvData[i][cVeh], pvData[i][cPlate], ReturnTimelapse(gettime(), pvData[i][cPlateTime]));
				found = true;
			}
			else
			{
				GetVehiclePos(pvData[i][cVeh], fx, fy, fz);
				format(msg2, sizeof(msg2), "%s%d\t%s(id: %d)\t%s\tNone\n", msg2, pvData[i][cVeh], GetVehicleModelName(pvData[i][cModel]), pvData[i][cVeh], pvData[i][cPlate]);
				found = true;
			}
		}
	}
	if(found)
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS, "Vehicles Plate", msg2, "Close", "");
	else
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Vehicles Plate", "Anda tidak memeliki kendaraan", "Close", "");*/
	return 1;
}

CMD:aveh(playerid, params[])
{
	if(pData[playerid][pAdmin] < 1)
		return PermissionError(playerid);

	new vehicleid = GetNearestVehicleToPlayer(playerid, 5.0, false);

	if(vehicleid == INVALID_VEHICLE_ID)
		return Error(playerid, "Kamu tidak berada didekat Kendaraan apapun.");
	
	Servers(playerid, "Vehicle ID near on you id: %d (Model: %s(%d))", vehicleid, GetVehicleName(vehicleid), GetVehicleModel(vehicleid));
	return 1;
}

CMD:sendveh(playerid, params[])
{
	if(pData[playerid][pAdmin] < 1)
		return PermissionError(playerid);
	
	new otherid, vehid, Float:x, Float:y, Float:z;
	if(sscanf(params, "ud", otherid, vehid)) return Usage(playerid, "/sendveh [playerid/name] [vehid] | /apv - for find vehid");
	
	if(!IsPlayerConnected(otherid)) return Error(playerid, "Player id not online!");
	if(!IsValidVehicle(vehid)) return Error(playerid, "Invalid veh id");
	
	GetPlayerPos(otherid, x, y, z);
	SetVehiclePos(vehid, x, y, z+0.5);
	SetVehicleVirtualWorld(vehid, GetPlayerVirtualWorld(otherid));
	LinkVehicleToInterior(vehid, GetPlayerInterior(otherid));
	Servers(playerid, "Your has send vehicle id %d to player %s(%d) | Location: %s.", vehid, pData[otherid][pName], otherid, GetLocation(x, y, z));
	return 1;
}

CMD:getveh(playerid, params[])
{
	if(pData[playerid][pAdmin] < 1)
		return PermissionError(playerid);

	new vehid, Float:posisiX, Float:posisiY, Float:posisiZ;
	if(sscanf(params, "d", vehid)) return Usage(playerid, "/getveh [vehid] | /apv - for find vehid");
	if(vehid == INVALID_VEHICLE_ID) return Error(playerid, "Invalid id");
	if(!IsValidVehicle(vehid)) return Error(playerid, "Invalid veh id");
	GetPlayerPos(playerid, posisiX, posisiY, posisiZ);
	Servers(playerid, "Your get spawn vehicle to %s (vehicle id: %d).", GetLocation(posisiX, posisiY, posisiZ), vehid);
    new driver = INVALID_PLAYER_ID;
    foreach(new target : Player)
    {
        if(GetPlayerVehicleID(target) == vehid && GetPlayerVehicleSeat(target) == 0)
        {
            driver = target;
            break;
        }
    }
    if(driver != INVALID_PLAYER_ID && driver != playerid)
        RemovePlayerFromVehicle(driver);

	SetVehiclePos(vehid, posisiX, posisiY, posisiZ+0.5);
	SetVehicleVirtualWorld(vehid, GetPlayerVirtualWorld(playerid));
	LinkVehicleToInterior(vehid, GetPlayerInterior(playerid));

    if(driver != INVALID_PLAYER_ID && driver != playerid)
    {
        new bool:passengerSeatOccupied = false;
        foreach(new target : Player)
        {
            if(target != driver && GetPlayerVehicleID(target) == vehid &&
                GetPlayerVehicleSeat(target) == 1)
            {
                passengerSeatOccupied = true;
                break;
            }
        }
        if(!passengerSeatOccupied)
            PutPlayerInVehicle(driver, vehid, 1);
        else
        {
            SetPlayerInterior(driver, GetPlayerInterior(playerid));
            SetPlayerVirtualWorld(driver, GetPlayerVirtualWorld(playerid));
            SetPlayerPos(driver, posisiX + 2.0, posisiY, posisiZ + 0.5);
        }
    }
    PutPlayerInVehicle(playerid, vehid, 0);
	return 1;
}

CMD:gotoveh(playerid, params[])
{
	if(pData[playerid][pAdmin] < 1)
		return PermissionError(playerid);

	new vehid, Float:posisiX, Float:posisiY, Float:posisiZ;
	if(sscanf(params, "d", vehid)) return Usage(playerid, "/gotoveh [vehid] | /apv - for find vehid");
	if(vehid == INVALID_VEHICLE_ID) return Error(playerid, "Invalid id");
	if(!IsValidVehicle(vehid)) return Error(playerid, "Invalid id");
	
	GetVehiclePos(vehid, posisiX, posisiY, posisiZ);
	Servers(playerid, "Your teleport to %s (vehicle id: %d).", GetLocation(posisiX, posisiY, posisiZ), vehid);
	SetPlayerPosition(playerid, posisiX, posisiY, posisiZ+3.0, 4.0, 0);
	return 1;
}

Vehicle_WeaponStorage(playerid, vehicleid)
{
    if(vehicleid == -1)
        return 0;

    static
        string[1024];

    string[0] = 0;
    foreach(new i : PVehicles)
    {
    	if(vehicleid == pvData[i][cVeh])
    	{
    		if(pvData[i][cOwner] == pData[playerid][pID])
    		{
			    for(new z = 0; z < 5; z ++)
			    {
			        if(!pvData[i][cGun][z])
			            format(string, sizeof(string), "%sSlot Kosong\n", string);

			        else
			            format(string, sizeof(string), "%s%s (Ammo: %d)\n", string, ReturnWeaponName(pvData[i][cGun][z]), pvData[i][cAmmo][z]);
			    }
			    ShowPlayerDialog(playerid, VEHICLE_WEAPONS, DIALOG_STYLE_LIST, "Weapon Storage", string, "Select", "Cancel");
			}
			else return Error(playerid, "kendaraan ini bukan milikmu.");
		}
	}
    return 1;
}

Vehicle_TrunknStorage(playerid, vehicleid)
{
    if(vehicleid == -1)
        return 0;

	new vehid = GetNearestVehicleToPlayer(playerid, 3.5, false);
	foreach(new i : PVehicles)
	{
		if(vehid == pvData[i][cVeh])
		{
			if(pvData[i][cOwner] == pData[playerid][pID])
			{
			    new items[1], string[10 * 32];

			    for (new z = 0; z < 5; z ++) if(pvData[i][cGun][z]) 
				{
			        items[0]++;
			    }
		    	format(string, sizeof(string), "Weapon Storage (%d/5)\n", items[0]);
		    	format(string, sizeof(string), "%sMoney Storage ({00ff00}%s{ffffff}/{00ff00}$100.000)\n", string, FormatMoney(pvData[i][cMoney]));
			    format(string, sizeof(string), "%sComponent Storage (%d/2500)\n", string, pvData[i][cComponent]);
			    format(string, sizeof(string), "%sMaterial Storage (%d/2500)\n", string, pvData[i][cMaterial]);
			    format(string, sizeof(string), "%sSeed Storage (%d/1000)\n", string, pvData[i][cSeed]);
			    format(string, sizeof(string), "%s"RED_E"Marijuana Storage (%dkg/100kg)"WHITE_E"\n", string, pvData[i][cMarijuana]);
			    ShowPlayerDialog(playerid, VEHICLE_STORAGE, DIALOG_STYLE_LIST, "Vehicle Storage", string, "Select", "Cancel");
			}
			else return Error(playerid, "kendaraan ini bukan milikmu.");
		}
	}
	return 1;
}

CMD:vstorage(playerid, params[])
{
	if(pData[playerid][pAdmin] < 5)
		return Error(playerid, "Kamu bukan admin");

	new vehid = GetNearestVehicleToPlayer(playerid, 3.5, false);
	foreach(new i : PVehicles)
	{
		if(vehid == pvData[i][cVeh])
		{
			if(pvData[i][cOwner] == pData[playerid][pID])
			{
				Vehicle_TrunknStorage(playerid, vehid);
			}
			else return Error(playerid, "kendaraan ini bukan milikmu.");
		}
	}
	return 1;
}

CMD:v(playerid, params[])
{
	static
	type[20],
	string[225],
	vehicleid;

	if(sscanf(params, "s[20]S()[128]", type, string))
	{
		SendClientMessage(playerid,COLOR_BLUE,"|__________________ Vehicle Command __________________|");
		SendClientMessage(playerid,COLOR_WHITE,"VEHICLE: /v [(en)gine(Y)] [(li)ghts(N)] [hood] [boot] [tow] [untow]");
		SendClientMessage(playerid,COLOR_WHITE,"VEHICLE: /v [my] [lock] [park] [storage] [repair]");
		return 1;
	}
	else if(!strcmp(type, "engine", true))
	{
		vehicleid = GetPlayerVehicleID(playerid);
		if(IsPlayerInAnyVehicle(playerid) && GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
		{	
			if(!IsEngineVehicle(vehicleid))
				return ShowNotifError(playerid, "Kamu tidak berada didalam kendaraan.", 5000);
			
			if(GetEngineStatus(vehicleid))
			{
				EngineStatus(playerid, vehicleid);
			}
			else
			{
				ShowNotifInfo(playerid, "Anda mencoba menyalakan mesin kendaraan..", 5000);
				InfoTD_MSG(playerid, 4000, "Start Engine...");
				SetTimerEx("EngineStatus", 2000, false, "id", playerid, vehicleid);
			}
		}
		else return ShowNotifError(playerid, "Anda harus mengendarai kendaraan!", 5000);
	}
	else if(!strcmp(type,"lights",true))
	{
		vehicleid = GetPlayerVehicleID(playerid);
		if(IsPlayerInAnyVehicle(playerid) && GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
		{	
			if(!IsEngineVehicle(vehicleid))
				return Error(playerid, "Kamu tidak berada didalam kendaraan.");
			
			switch(GetLightStatus(vehicleid))
			{
				case false:
				{
					SwitchVehicleLight(vehicleid, true);
				}
				case true:
				{
					SwitchVehicleLight(vehicleid, false);
				}
			}
		}
		else return Error(playerid, "Anda harus mengendarai kendaraan!");
	}
	else if(!strcmp(type,"hood",true))
	{
        if(IsPlayerInAnyVehicle(playerid)) return Error(playerid, "Kamu harus keluar dari kendaraan.");

        vehicleid = GetNearestVehicleToPlayer(playerid, 3.5, false);

        if(vehicleid == INVALID_VEHICLE_ID)
        	return Error(playerid, "Kamu tidak berada didekat Kendaraan apapun.");

        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);
        switch (GetHoodStatus(vehicleid))
        {
        	case false:
        	{
        		SwitchVehicleBonnet(vehicleid, true);
        		InfoTD_MSG(playerid, 4000, "Vehicle Hood ~g~Dibuka");
        	}
        	case true:
        	{
        		SwitchVehicleBonnet(vehicleid, false);
        		InfoTD_MSG(playerid, 4000, "Vehicle Hood ~r~Ditutup");
        	}
        }
    }
    else if(!strcmp(type,"boot",true))
    {
    	if(IsPlayerInAnyVehicle(playerid)) return Error(playerid, "Kamu harus keluar dari kendaraan.");

    	vehicleid = GetNearestVehicleToPlayer(playerid, 3.5, false);

    	if(vehicleid == INVALID_VEHICLE_ID)
    		return Error(playerid, "Kamu tidak berada didekat Kendaraan apapun.");

    	switch (GetTrunkStatus(vehicleid))
    	{
    		case false:
    		{
    			SwitchVehicleBoot(vehicleid, true);
    			Info(playerid, "Vehicle boot "GREEN_E"dibuka.");
    		}
    		case true:
    		{
    			SwitchVehicleBoot(vehicleid, false);
    			Info(playerid, "Vehicle boot "RED_E"ditutup.");
    		}
    	}
    }
    else if(!strcmp(type,"lock",true))
    {
		return callcmd::kunci(playerid, params);
	}
    else if(!strcmp(type,"park",true))
    {
    	if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
    		return Error(playerid, "Kamu harus menaiki kendaraan");

    	new vehid = GetPlayerVehicleID(playerid);
    	foreach(new ii : PVehicles)
    	{
    		if(vehid == pvData[ii][cVeh])
    		{
    			if(pvData[ii][cOwner] == pData[playerid][pID])
    			{
    				Vehicle_GetStatus(ii);
    				if(IsValidVehicle(pvData[ii][cVeh]))
    					DestroyVehicle(pvData[ii][cVeh]);

    				pvData[ii][cVeh] = 0;

					PlayerPlaySound(playerid, 1145, 0.0, 0.0, 0.0);
					OnPlayerVehicleRespawn(ii);
					InfoTD_MSG(playerid, 4000, "Kamu telah ~g~Memparkirkan~w~ Kendaraan ini!");
					SetPlayerArmedWeapon(playerid, 0);
					PutPlayerInVehicle(playerid, pvData[ii][cVeh], 0);
    			}
    			else return Error(playerid, "Kamu harus menaikan kendaraan pribadimu");
    		}
    	}
	}
	else if(!strcmp(type,"my",true))
	{
		if(!GetOwnedVeh(playerid)) return Error(playerid, "You don't have any Vehicle.");
		new vid, _tmpstring[128], count = GetOwnedVeh(playerid), CMDSString[512], status[30], status1[30];
		CMDSString = "";
		strcat(CMDSString,"No\tName\tPlate\tStatus\n",sizeof(CMDSString));
		Loop(itt, (count + 1), 1)
		{
			vid = ReturnPlayerVehID(playerid, itt);
			if(pvData[vid][cParkid] != -1)
			{
				status = "{3BBD44}Garkot";
			}
			else if(pvData[vid][cClaim] != 0)
			{
				status = "{D2D2AB}Insurance";
			}
			else
			{
				status = "{FFFF00}Spawned";
			}

			if(pvData[vid][cRent] != 0)
			{
				status1 = "{BABABA}(Rental)";
			}
			else 
			{
				status1 = "";
			}

			if(itt == count)
			{
				format(_tmpstring, sizeof(_tmpstring), "{ffffff}%d.\t%s%s{ffffff}\t%s\t%s\n", itt, GetVehicleModelName(pvData[vid][cModel]), status1, pvData[vid][cPlate], status);
			}
			else format(_tmpstring, sizeof(_tmpstring), "{ffffff}%d.\t%s%s{ffffff}\t%s\t%s\n", itt, GetVehicleModelName(pvData[vid][cModel]), status1, pvData[vid][cPlate], status);
			strcat(CMDSString, _tmpstring);
		}
		ShowPlayerDialog(playerid, DIALOG_MYVEH, DIALOG_STYLE_TABLIST_HEADERS, "My Vehicle", CMDSString, "Select", "Cancel");
	}
	else if(!strcmp(type,"insu",true))
	{
		new bool:found = false, msg2[512];
		format(msg2, sizeof(msg2), "ID\tInsurance\tClaim Time\tTicket\n");
		foreach(new i : PVehicles)
		{
			if(pvData[i][cVeh] == 0 && pvData[i][cClaim] == 1)
			{
				if(pvData[i][cOwner] == pData[playerid][pID])
				{
					new statusticket[128];
					if(pvData[i][cTicket] == 0)
					{
						statusticket = "{00ff00}No{ffffff}";
					}
					else
					{
						statusticket = "{ff0000}Yes{ffffff}";
					}

					if(pvData[i][cClaimTime] != 0)
					{
						format(msg2, sizeof(msg2), "%s%d\t%s\t%s\t"RED_E"%s\n", msg2, pvData[i][cVeh], GetVehicleModelName(pvData[i][cModel]), ReturnTimelapse(gettime(), pvData[i][cClaimTime]), statusticket);
						found = true;
					}
					else
					{
						format(msg2, sizeof(msg2), "%s%d\t%s\tClaimed\t"RED_E"%s\n", msg2, pvData[i][cVeh], GetVehicleModelName(pvData[i][cModel]), statusticket);
						found = true;
					}
				}
			}
		}
		if(found)
			ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS, "Vehicles Insurance", msg2, "Close", "");
		else
			ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Vehicles Insurance", "Anda tidak memeliki kendaraan yang berada di insu", "Close", "");
	}
	else if(!strcmp(type,"neon",true))
	{
		vehicleid = GetPlayerVehicleID(playerid);
		if(IsPlayerInAnyVehicle(playerid) && GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
		{
			if(!IsEngineVehicle(vehicleid))
				return Error(playerid, "Kamu tidak berada didalam kendaraan.");
			
			new carid = -1;
			if((carid = Vehicle_Nearest(playerid)) != -1)
			{
				if(Vehicle_IsOwner(playerid, carid))
				{
					if(pvData[carid][cTogNeon] == 0)
					{
						if(pvData[carid][cNeon] != 0)
						{
							SetVehicleNeonLights(pvData[carid][cVeh], true, pvData[carid][cNeon], 0);
							InfoTD_MSG(playerid, 4000, "Neon ~g~ON");
							pvData[carid][cTogNeon] = 1;
						}
						else
						{
							SetVehicleNeonLights(pvData[carid][cVeh], false, pvData[carid][cNeon], 0);
							pvData[carid][cTogNeon] = 0;
						}
					}
					else
					{
						SetVehicleNeonLights(pvData[carid][cVeh], false, pvData[carid][cNeon], 0);
						InfoTD_MSG(playerid, 4000, "Neon ~r~OFF");
						pvData[carid][cTogNeon] = 0;
					}
				}
			}
		}
		else return Error(playerid, "Anda harus mengendarai kendaraan!");
	}
	else if(!strcmp(type, "storage", true))
	{
		if(IsPlayerInAnyVehicle(playerid)) 
			return Error(playerid, "You must exit from the vehicle.");

		new x = GetNearestVehicleToPlayer(playerid, 3.5, false);

		static
		carid = -1;

		if((carid = Vehicle_Nearest(playerid)) != -1)
		{
			if(pvData[carid][cLocked] != 0) return Error(playerid, "Bagasi terkunci");
			if(IsAVehicleStorage(x))
			{
				if(Vehicle_IsOwner(playerid, carid) || pData[playerid][pFaction] == 1)
				{
					new vehid = GetNearestVehicleToPlayer(playerid, 3.5, false);
					foreach(new i : PVehicles)
					{
						if(vehid == pvData[i][cVeh])
						{
							if(pvData[i][cOwner] == pData[playerid][pID])
							{
								if(GetVehicleModel(vehid) == 509 || GetVehicleModel(vehid) == 510 || GetVehicleModel(vehid) == 481)
									return Error(playerid, "Kendaraan ini tidak memiliki storage untuk menyimpan barang");
								{
									if(!GetTrunkStatus(vehid))
										return Error(playerid, "Kamu harus membuka trunk kendaraanmu untuk membuka storage");
									{
										ShowPlayerDialog(playerid, DIALOG_BAGASI, DIALOG_STYLE_LIST, "BAGASI", "Storage Weapons\nStorage [1]\nstorage [2]\nFish Storage", "Select", "<<<");
									}
								}
							}
						}
					}
				}
			}
		}
	}
	else if(!strcmp(type,"tow",true))
	{
		return callcmd::tow(playerid, params);
	}
	else if(!strcmp(type,"untow",true))
	{
		return callcmd::untow(playerid, params);
	}
	else if(!strcmp(type, "repair", true))
	{
		if(pData[playerid][pRepairkit] < 1)
			return Error(playerid, "Kamu tidak memiliki repairkit");

		if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
			return Error(playerid, "Kamu harus berada di dalam kendaraan");

		SetValidVehicleHealth(GetPlayerVehicleID(playerid), 2000);
		ValidRepairVehicle(GetPlayerVehicleID(playerid));
	    Servers(playerid, "Vehicle Fixed!");
	    pData[playerid][pRepairkit] -= 1;
	}
	return 1;
}

CMD:speedlimit(playerid, params[])
{
	new speed;
	if(sscanf(params, "i", speed)) return Usage(playerid, "/speedlimit [Max MPH] - /speedlimit 0 -  untuk menonaktifkan");
	if (GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
	    return Error(playerid, "Kamu harus mengendarai kendaraan!");

	if(speed < 0 || speed > 500) return Error(playerid, "Limit speed tidak bisa kurang dari 0 dan lebih dari 500!");
	LimitSpeed[playerid] = speed;
	if(speed == 0) Info(playerid, "Kamu telah menonaktifkan limit speed.");
    else Info(playerid, "kamu merubah limit speed kendaraanmu menjadi {ff0000}%d{ffffff}/Mph (termasuk jika kamu berpindah kendaraan)", speed);
	return 1;
}

/*SetPrivateVehiclePark(playerid, vehicleid, Float:newx, Float:newy, Float:newz, Float:newangle, Float:health, fuel)
{
	foreach(new ii : PVehicles)
	{
		if(vehicleid == pvData[ii][cVeh])
		{
			new Float:oldx, Float:oldy, Float:oldz;
			oldx = pvData[ii][cPosX];
			oldy = pvData[ii][cPosY];
			oldz = pvData[ii][cPosZ];
			 
			if(oldx == newx && oldy == newy && oldz == newz) return 0;
			 
			pvData[ii][cPosX] = newx;
			pvData[ii][cPosY] = newy;
			pvData[ii][cPosZ] = newz;
			pvData[ii][cPosA] = newangle;
			GetVehicleDamageStatus(pvData[ii][cVeh], pvData[ii][cDamage][0], pvData[ii][cDamage][1], pvData[ii][cDamage][2], pvData[ii][cDamage][4]);
			 
			DestroyVehicle(pvData[ii][cVeh]);
			
			pvData[ii][cVeh] = CreateVehicle(pvData[i][cModel], pvData[i][cPosX], pvData[i][cPosY], pvData[i][cPosZ], pvData[i][cPosA], pvData[i][cColor1], pvData[i][cColor2], -1);
			SetVehicleNumberPlate(pvData[i][cVeh], pvData[i][cPlate]);
			SetVehicleVirtualWorld(pvData[i][cVeh], pvData[i][cVw]);
			LinkVehicleToInterior(pvData[i][cVeh], pvData[i][cInt]);
			SetVehicleFuel(pvData[i][cVeh], pvData[i][cFuel]);
			SetValidVehicleHealth(pvData[i][cVeh], pvData[i][cHealth]);
			UpdateVehicleDamageStatus(pvData[i][cVeh], pvData[i][cDamage][0], pvData[i][cDamage][1], pvData[i][cDamage][2], pvData[i][cDamage][3]);
			 
        }
	}
	return 0;
}*/

CMD:unrentpv(playerid, params[])
{		
	new vehid;
	if(!IsPlayerInRangeOfPoint(playerid, 3.0, 908.49, 256.45, 1289.98)) return Error(playerid, "You must in city hall!");
	if(sscanf(params, "d", vehid)) return Usage(playerid, "/unrentpv [vehid] | /mypv - for find vehid");
	if(vehid == INVALID_VEHICLE_ID) return Error(playerid, "Invalid id");

	foreach(new i : PVehicles)			
	{
		if(vehid == pvData[i][cVeh])
		{
			if(pvData[i][cOwner] == pData[playerid][pID])
			{
				if(pvData[i][cRent] != 0)
				{
					Info(playerid, "You has unrental the vehicle id %d (database id: %d).", vehid, pvData[i][cID]);
					new query[128];
					mysql_format(g_SQL, query, sizeof(query), "DELETE FROM vehicle WHERE id = '%d'", pvData[i][cID]);
					mysql_tquery(g_SQL, query);
					if(IsValidVehicle(pvData[i][cVeh])) DestroyVehicle(pvData[i][cVeh]);
					Iter_SafeRemove(PVehicles, i, i);
				}
				else return Error(playerid, "This is not rental vehicle! use /sellpv for sell owned vehicle.");
			}
			else return Error(playerid, "ID kendaraan ini bukan punya mu! gunakan /v my(/mypv) untuk mencari ID.");
		}
	}
	return 1;
}

CMD:agivepv(playerid, params[])
{
	if(pData[playerid][pAdmin] < 5)
		return PermissionError(playerid);

	new vehid, otherid;
	if(sscanf(params, "ud", otherid, vehid)) return Usage(playerid, "/agivepv [playerid/name] [vehid] | /v my(mypv) - for find vehid");
	if(vehid == INVALID_VEHICLE_ID) return Error(playerid, "Invalid id");

	if(!IsPlayerConnected(otherid) || !NearPlayer(playerid, otherid, 4.0))
		return Error(playerid, "The specified player is disconnected or not near you.");

	foreach(new i : PVehicles)
	{
		if(vehid == pvData[i][cVeh])
		{
			if(pvData[i][cOwner] == pData[playerid][pID])
			{
				new nearid = GetNearestVehicleToPlayer(playerid, 5.0, false);
				if(vehid == nearid)
				{
					if(pvData[i][cRent] != 0) return Error(playerid, "You can't give rental vehicle!");
					Info(playerid, "Anda memberikan kendaraan %s(%d) anda kepada %s.", GetVehicleName(vehid), GetVehicleModel(vehid), ReturnName(otherid));
					Info(otherid, "%s Telah memberikan kendaraan %s(%d) kepada anda.(/mypv)", ReturnName(playerid), GetVehicleName(vehid), GetVehicleModel(vehid));
					pvData[i][cOwner] = pData[otherid][pID];
					new query[128];
					mysql_format(g_SQL, query, sizeof(query), "UPDATE vehicle SET owner='%d' WHERE id='%d'", pData[otherid][pID], pvData[i][cID]);
					mysql_tquery(g_SQL, query);
					return 1;
				}
				else return Error(playerid, "Anda harus berada di dekat kendaraan yang anda jual!");
			}
			else return Error(playerid, "ID kendaraan ini bukan punya mu! gunakan /v my(/mypv) untuk mencari ID.");
		}
	}
	return 1;
}

CMD:givepv(playerid, params[])
{
	new vehid, otherid;
	if(sscanf(params, "ud", otherid, vehid)) return Usage(playerid, "/givepv [playerid/name] [vehid] | /v my(mypv) - for find vehid");
	if(vehid == INVALID_VEHICLE_ID) return Error(playerid, "Invalid id");

	if(!IsPlayerConnected(otherid) || !NearPlayer(playerid, otherid, 4.0))
		return Error(playerid, "The specified player is disconnected or not near you.");

	new count = 0, limit = MAX_PLAYER_VEHICLE + pData[otherid][pVip];
	foreach(new ii : PVehicles)
	{
		if(pvData[ii][cOwner] == pData[otherid][pID])
			count++;
	}
	if(count >= limit)
	{
		Error(playerid, "This player have too many vehicles, sell a vehicle first!");
		return 1;
	}
	foreach(new i : PVehicles)
	{
		if(vehid == pvData[i][cVeh])
		{
			if(pvData[i][cOwner] == pData[playerid][pID])
			{
				new nearid = GetNearestVehicleToPlayer(playerid, 5.0, false);
				if(vehid == nearid)
				{
					if(pvData[i][cRent] != 0) return Error(playerid, "You can't give rental vehicle!");
					Info(playerid, "Anda memberikan kendaraan %s(%d) anda kepada %s.", GetVehicleName(vehid), GetVehicleModel(vehid), ReturnName(otherid));
					Info(otherid, "%s Telah memberikan kendaraan %s(%d) kepada anda.(/mypv)", ReturnName(playerid), GetVehicleName(vehid), GetVehicleModel(vehid));
					pvData[i][cOwner] = pData[otherid][pID];
					new query[128];
					mysql_format(g_SQL, query, sizeof(query), "UPDATE vehicle SET owner='%d' WHERE id='%d'", pData[otherid][pID], pvData[i][cID]);
					mysql_tquery(g_SQL, query);
					return 1;
				}
				else return Error(playerid, "Anda harus berada di dekat kendaraan yang anda jual!");
			}
			else return Error(playerid, "ID kendaraan ini bukan punya mu! gunakan /v my(/mypv) untuk mencari ID.");
		}
	}
	return 1;
}

GetDistanceToCar(playerid, veh, Float: posX = 0.0, Float: posY = 0.0, Float: posZ = 0.0) {

	new
	Float: Floats[2][3];

	if(posX == 0.0 && posY == 0.0 && posZ == 0.0) {
		if(!IsPlayerInAnyVehicle(playerid)) GetPlayerPos(playerid, Floats[0][0], Floats[0][1], Floats[0][2]);
		else GetVehiclePos(GetPlayerVehicleID(playerid), Floats[0][0], Floats[0][1], Floats[0][2]);
	}
	else {
		Floats[0][0] = posX;
		Floats[0][1] = posY;
		Floats[0][2] = posZ;
	}
	GetVehiclePos(veh, Floats[1][0], Floats[1][1], Floats[1][2]);
	return floatround(floatsqroot((Floats[1][0] - Floats[0][0]) * (Floats[1][0] - Floats[0][0]) + (Floats[1][1] - Floats[0][1]) * (Floats[1][1] - Floats[0][1]) + (Floats[1][2] - Floats[0][2]) * (Floats[1][2] - Floats[0][2])));
}

GetClosestCar(playerid, exception = INVALID_VEHICLE_ID) 
{

	new
	Float: Distance,
	target = -1,
	Float: vPos[3];

	if(!IsPlayerInAnyVehicle(playerid)) GetPlayerPos(playerid, vPos[0], vPos[1], vPos[2]);
	else GetVehiclePos(GetPlayerVehicleID(playerid), vPos[0], vPos[1], vPos[2]);

	for(new v; v < MAX_VEHICLES; v++) if(GetVehicleModel(v) >= 400) 
	{
		if(v != exception && (target < 0 || Distance > GetDistanceToCar(playerid, v, vPos[0], vPos[1], vPos[2]))) 
		{
			target = v;
            Distance = GetDistanceToCar(playerid, v, vPos[0], vPos[1], vPos[2]); // Before the rewrite, we'd be running GetPlayerPos 2000 times...
        }
    }
    return target;
}

CMD:tow(playerid, params[]) 
{
	if(IsPlayerInAnyVehicle(playerid))
	{
		new carid = GetPlayerVehicleID(playerid);
		if(IsATowTruck(carid))
		{
			new closestcar = GetClosestCar(playerid, carid);

			if(GetDistanceToCar(playerid, closestcar) <= 8 && !IsTrailerAttachedToVehicle(carid)) 
			{
				Info(playerid, "You has towed the vehicle in trailer.");
				AttachTrailerToVehicle(closestcar, carid);
				return 1;
			}
		}
		else
		{
			Error(playerid, "Anda harus mengendarai Tow truck.");
			return 1;
		}
	}
	else
	{
		Error(playerid, "Anda harus mengendarai Tow truck.");
		return 1;
	}
	return 1;
}

CMD:untow(playerid, params[])
{
	if(IsPlayerInAnyVehicle(playerid))
	{
		if(IsTrailerAttachedToVehicle(GetPlayerVehicleID(playerid)))
		{
			ShowNotifInfo(playerid, "You has untowed the vehicle trailer.", 5000);
			DetachTrailerFromVehicle(GetPlayerVehicleID(playerid));
		}
		else
		{
			ShowNotifError(playerid, "Tow penderek kosong!", 5000);
		}
	}
	else
	{
		ShowNotifError(playerid, "Anda harus mengendarai Tow truck.", 5000);
		return 1;
	}
	return 1;
}

/*CMD:vmenu(playerid, params[])
{
	new vehicleid = GetNearestVehicleToPlayer(playerid, 3.5, false);

   	if(vehicleid == INVALID_VEHICLE_ID) ShowNotifError(playerid, "Kamu tidak berada didekat Kendaraan apapun.", 5000);
   	{
   		ShowPlayerDialog(playerid, DIALOG_VMENU, DIALOG_STYLE_LIST, "Vehicle Menu", "Mesin\nKunci\nBagasi\nBuka/Tutup Hood\nBuka/Tutup Trunk\nOn/Off Neon", "Pilih", "Batal");
   	}
   	return 1;
}*/

cmd:kunci(playerid, params[])
{
	new bool:found = false, msg2[512], locked[128];
	format(msg2, sizeof(msg2), "Model\tStatus\n");
	format(msg2, sizeof(msg2), "%s{7fffd4}Nearest Vehicles"WHITE_E"\t\n", msg2);
	foreach(new i : PVehicles)
	{
		if(IsValidVehicle(pvData[i][cVeh]))
		{
			if(pvData[i][cOwner] == pData[playerid][pID])
			{
				if(pvData[i][cLocked] == 1)
				{
					locked = ""RED_E"Locked"WHITE_E"";
					PlayAudioStreamForPlayer(playerid, "https://cdn.discordapp.com/attachments/955329178885042186/1052091263312216114/car-lock-sound-effect.mp3", 5.0, 5.0, 5.0, 5.0);
				}
				else if(pvData[i][cLocked] == 0)
				{
					locked = ""GREEN_LIGHT"Unlocked"WHITE_E"";
					PlayAudioStreamForPlayer(playerid, "https://cdn.discordapp.com/attachments/955329178885042186/1052091263312216114/car-lock-sound-effect.mp3", 5.0, 5.0, 5.0, 5.0);
				}
				if(strcmp(pvData[i][cPlate], "None"))
				{
					if(pvData[i][cRent] != 0)
					{
						format(msg2, sizeof(msg2), "%s%s (ID: %d)\t%s\n", msg2, GetVehicleModelName(pvData[i][cModel]), pvData[i][cVeh], locked);
						found = true;
					}
					else
					{
						format(msg2, sizeof(msg2), "%s%s (ID: %d)\t%s\n", msg2, GetVehicleModelName(pvData[i][cModel]), pvData[i][cVeh], locked);
						found = true;
					}
				}
				else
				{
					if(pvData[i][cRent] != 0)
					{
						format(msg2, sizeof(msg2), "%s%s (ID: %d)\t%s\n", msg2, GetVehicleModelName(pvData[i][cModel]), pvData[i][cVeh], locked);
						found = true;
					}
					else
					{
						format(msg2, sizeof(msg2), "%s%s (ID: %d)\t%s\n", msg2, GetVehicleModelName(pvData[i][cModel]), pvData[i][cVeh], locked);
						found = true;
					}
				}
			}
		}
	}
	if(found)
		ShowPlayerDialog(playerid, DIALOG_PVEHLOCKED, DIALOG_STYLE_TABLIST_HEADERS, "(Unlock/Lock) Vehicles", msg2, "Select", "Close");
	else
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Vehicles", "Anda tidak memeliki kendaraan", "Close", "");

	return 1;
}

forward OnVehRenidPVHourly(playerid, ownerid, model, cost, Float:x, Float:y, Float:z, Float:a, remaining);
public OnVehRenidPVHourly(playerid, ownerid, model, cost, Float:x, Float:y, Float:z, Float:a, remaining)
{
    new dbid = cache_insert_id();
    if(mysql_errno(g_SQL) != 0 || dbid < 1)
    {
        printf("[RENTAL] Hourly vehicle insert failed for owner=%d model=%d (mysql_errno=%d).", ownerid, model, mysql_errno(g_SQL));
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == ownerid)
        {
            GivePlayerMoneyEx(playerid, cost);
            Error(playerid, "Penyewaan gagal disimpan. Pembayaran dikembalikan.");
        }
        return 1;
    }
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != ownerid)
        return 1; // The database row will be loaded normally on the owner's next login.
    new i = Iter_Free(PVehicles);
    if(i == -1)
    {
        new query[96];
        mysql_format(g_SQL, query, sizeof(query), "DELETE FROM vehicle WHERE id=%d", dbid);
        mysql_tquery(g_SQL, query);
        if(IsPlayerConnected(playerid)) GivePlayerMoneyEx(playerid, cost);
        return 1;
    }
    pvData[i][cID] = dbid;
    pvData[i][cOwner] = ownerid;
    pvData[i][cModel] = model;
    pvData[i][cColor1] = 0;
    pvData[i][cColor2] = 0;
    pvData[i][cPaintJob] = -1;
    pvData[i][cNeon] = 0;
    pvData[i][cTogNeon] = 0;
    pvData[i][cLocked] = 0;
    pvData[i][cInsu] = 3;
    pvData[i][cClaim] = 0;
    pvData[i][cClaimTime] = 0;
    pvData[i][cTicket] = 0;
    pvData[i][cParkid] = -1;
    pvData[i][cPrice] = cost;
    pvData[i][cHealth] = 2000.0;
    pvData[i][cFuel] = 100;
    pvData[i][cDamage0] = 0;
    pvData[i][cDamage1] = 0;
    pvData[i][cDamage2] = 0;
    pvData[i][cDamage3] = 0;
    pvData[i][cRefleMoney] = 0;
    pvData[i][cToys] = false;
    pvData[i][LoadedStorage] = false;
    pvData[i][cVeh] = 0;
    for(new trunk = 0; trunk < MAX_VEHICLE_STORAGE; trunk++)
        pvData[i][vehTrunkType][trunk] = e_TRUNK_NOTHING;
    format(pvData[i][cPlate], 16, "None");
    format(pvData[i][cName], 128, GetVehicleModelName(model));
    pvData[i][cPlateTime] = 0;
    pvData[i][cPosX] = x;
    pvData[i][cPosY] = y;
    pvData[i][cPosZ] = z;
    pvData[i][cPosA] = a;
    pvData[i][cInt] = 0;
    pvData[i][cVw] = 0;
    pvData[i][cLumber] = -1;
    pvData[i][cProduct] = 0;
    pvData[i][cComponent] = 0;
    pvData[i][cMaterial] = 0;
    pvData[i][cSeed] = 0;
    pvData[i][cMarijuana] = 0;
    pvData[i][cMoney] = 0;
    pvData[i][cGasOil] = 0;
    pvData[i][cRent] = -1;
    pvData[i][cRentRemaining] = remaining;
    pvData[i][cRentLastTick] = gettime();
    for(new j; j < 17; j++) pvData[i][cMod][j] = 0;
    for(new gun; gun < 5; gun++)
    {
        pvData[i][cGun][gun] = 0;
        pvData[i][cAmmo][gun] = 0;
    }
    Iter_Add(PVehicles, i);
    OnPlayerVehicleRespawn(i);
    if(IsPlayerConnected(playerid))
    {
        new message[160];
        format(message, sizeof(message), "Sewa %s selama %d jam berhasil. Total biaya: $%s.",
            GetVehicleModelName(model), remaining / 3600, FormatMoney(cost));
        SendClientMessage(playerid, 0x33CC33FF, message);
        SendClientMessage(playerid, 0xFFFFFFFF, "Pergi menuju checkpoint untuk mengambil kendaraan sewaan.");
        SetPlayerRaceCheckpoint(playerid, 1, x, y, z, 0.0, 0.0, 0.0, 3.5);
    }
    return 1;
}
