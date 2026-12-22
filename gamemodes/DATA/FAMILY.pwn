//Family System
#define MAX_FAMILY 5

enum familyss
{
	fName[50],
	fLeader[MAX_PLAYER_NAME],
	fMotd[100],
	fColor,
	Float:fExtposX,
	Float:fExtposY,
	Float:fExtposZ,
	Float:fExtposA,
	Float:fIntposX,
	Float:fIntposY,
	Float:fIntposZ,
	Float:fIntposA,
	fInt,
	Float:fSafeposX,
	Float:fSafeposY,
	Float:fSafeposZ,
	Float:fSafeposA,
	fMoney,
	fMarijuana,
	fComponent,
	fMaterial,
	fStorageMax,
	fMaxGun,
	fStorageSlots,
	fGun[15],
	fAmmo[15],
	//Not Save
	Text3D:fLabelext,
	Text3D:fLabelint,
	Text3D:fLabelsafe,
	fPickext,
	fPickint,
	fPicksafe
};

new fData[MAX_FAMILY][familyss],
	Iterator:FAMILYS<MAX_FAMILY>;

new bool:FamilyStorageSlotsEditBusy[MAX_PLAYERS];
new FamilyStorageSlotsEditId[MAX_PLAYERS];
new FamilyStorageSlotsEditTarget[MAX_PLAYERS];

Family_Save(id)
{
	new dquery[2048];
	format(dquery, sizeof(dquery), "UPDATE familys SET name='%s', leader='%s', motd='%s', color='%d', extposx='%f', extposy='%f', extposz='%f', extposa='%f', intposx='%f', intposy='%f', intposz='%f', intposa='%f', fint='%d'",
	fData[id][fName],
	fData[id][fLeader],
	fData[id][fMotd],
	fData[id][fColor],
	fData[id][fExtposX],
	fData[id][fExtposY],
	fData[id][fExtposZ],
	fData[id][fExtposA],
	fData[id][fIntposX],
	fData[id][fIntposY],
	fData[id][fIntposZ],
	fData[id][fIntposA],
	fData[id][fInt]);
	
	for (new i = 0; i < 15; i ++) 
	{
        format(dquery, sizeof(dquery), "%s, Weapon%d='%d', Ammo%d='%d'", dquery, i + 1, fData[id][fGun][i], i + 1, fData[id][fAmmo][i]);
    }
	
	format(dquery, sizeof(dquery), "%s, safex='%f', safey='%f', safez='%f', money='%d', marijuana='%d', component='%d', material='%d', storage_max='%d', max_gun='%d', storage_slots='%d' WHERE ID='%d'",
	dquery,
	fData[id][fSafeposX],
	fData[id][fSafeposY],
	fData[id][fSafeposZ],
	fData[id][fMoney],
	fData[id][fMarijuana],
	fData[id][fComponent],
	fData[id][fMaterial],
	fData[id][fStorageMax],
	fData[id][fMaxGun],
	fData[id][fStorageSlots],
	id);
	return mysql_tquery(g_SQL, dquery);
}


Family_Refresh(id)
{
	if(id != -1)
	{
		if(IsValidDynamic3DTextLabel(fData[id][fLabelext]))
            DestroyDynamic3DTextLabel(fData[id][fLabelext]);

        if(IsValidDynamicPickup(fData[id][fPickext]))
            DestroyDynamicPickup(fData[id][fPickext]);

        if(IsValidDynamic3DTextLabel(fData[id][fLabelint]))
            DestroyDynamic3DTextLabel(fData[id][fLabelint]);

        if(IsValidDynamicPickup(fData[id][fPickint]))
            DestroyDynamicPickup(fData[id][fPickint]);
			
		if(IsValidDynamic3DTextLabel(fData[id][fLabelsafe]))
            DestroyDynamic3DTextLabel(fData[id][fLabelsafe]);

        if(IsValidDynamicPickup(fData[id][fPicksafe]))
            DestroyDynamicPickup(fData[id][fPicksafe]);
		
		new mstr[512], tstr[128];
		format(mstr,sizeof(mstr),"[Family ID: %d]\n{FFFFFF}%s\n{FFFFFF}Press {FF0000}ENTER {FFFFFF}to enter", id, fData[id][fName]);
		fData[id][fPickext] = CreateDynamicPickup(19130, 23, fData[id][fExtposX], fData[id][fExtposY], fData[id][fExtposZ], 0, 0);
		fData[id][fLabelext] = CreateDynamic3DTextLabel(mstr, COLOR_YELLOW, fData[id][fExtposX], fData[id][fExtposY], fData[id][fExtposZ]+0.35, 15.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1, 0, 0);

        if(fData[id][fIntposX] != 0.0 && fData[id][fIntposY] != 0.0 && fData[id][fIntposZ] != 0.0)
        {
            format(mstr,sizeof(mstr),"[Family ID: %d]\n{FFFFFF}%s\n{FFFFFF}Press {FF0000}ENTER {FFFFFF}to exit", id, fData[id][fName]);

            fData[id][fLabelint] = CreateDynamic3DTextLabel(mstr, COLOR_YELLOW, fData[id][fIntposX], fData[id][fIntposY], fData[id][fIntposZ]+0.7, 5.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1, id, fData[id][fInt]);
            fData[id][fPickint] = CreateDynamicPickup(19130, 23, fData[id][fIntposX], fData[id][fIntposY], fData[id][fIntposZ], id, fData[id][fInt], -1, 7);
        }
		if(fData[id][fSafeposX] != 0.0 && fData[id][fSafeposY] != 0.0 && fData[id][fSafeposZ] != 0.0)
		{
			format(tstr, sizeof(tstr), "[Family ID: %d]\nSafe Point", id);
			fData[id][fLabelsafe] = CreateDynamic3DTextLabel(tstr, COLOR_YELLOW, fData[id][fSafeposX], fData[id][fSafeposY], fData[id][fSafeposZ]+0.7, 5.0);
            fData[id][fPicksafe] = CreateDynamicPickup(1239, 23, fData[id][fSafeposX], fData[id][fSafeposY], fData[id][fSafeposZ], id, fData[id][fInt], -1, 7);
		}
	}
}

/*LoadFamily()
{
	mysql_tquery(g_SQL, "SELECT ID,name,leader,motd,color,extposx,extposy,extposz,extposa,intposx,intposy,intposz,intposa,fint,safex,safey,safez,money,marijuana FROM familys ORDER BY ID", "LoadFamilyData");
}*/

Family_WeaponStorage(playerid, fid)
{
    if(fid == -1)
        return 0;

    static
        string[320];

    string[0] = 0;

    for (new i = 0; i < fData[fid][fMaxGun]; i ++)
    {
        if(!fData[fid][fGun][i])
            format(string, sizeof(string), "%sSlot Kosong\n", string);

        else
            format(string, sizeof(string), "%s%s (Ammo: %d)\n", string, ReturnWeaponName(fData[fid][fGun][i]), fData[fid][fAmmo][i]);
    }
    ShowPlayerDialog(playerid, FAMILY_WEAPONS, DIALOG_STYLE_LIST, "Weapon Storage", string, "Select", "Cancel");
    return 1;
}

Family_OpenStorage(playerid, fid)
{
    if(fid < 0 || fid >= MAX_FAMILY || !Iter_Contains(FAMILYS, fid))
        return 0;

    new
        items[1],
        string[192];

    for (new i = 0; i < fData[fid][fMaxGun]; i ++) if(fData[fid][fGun][i])
    {
        items[0]++;
    }
    format(string, sizeof(string), "Weapon Storage (%d/%d)\nItem Storage (Max %d kg | %d slots)",
        items[0], fData[fid][fMaxGun], fData[fid][fStorageMax] / 1000, fData[fid][fStorageSlots]);
    ShowPlayerDialog(playerid, FAMILY_STORAGE, DIALOG_STYLE_LIST, "Family Storage", string, "Select", "Cancel");
    return 1;
}

function OnFamilyCreated(id)
{
	Family_Save(id);
	Family_Refresh(id);
	return 1;
}

function LoadFamilys()
{
    new rows = cache_num_rows();
 	if(rows)
  	{
   		new fid, name[50], leader[MAX_PLAYER_NAME], motd[100];
		for(new i; i < rows; i++)
		{
  			cache_get_value_name_int(i, "ID", fid);
	    	cache_get_value_name(i, "name", name);
			format(fData[fid][fName], 50, name);
		    cache_get_value_name(i, "leader", leader);
			format(fData[fid][fLeader], MAX_PLAYER_NAME, leader);
			cache_get_value_name(i, "motd", motd);
			format(fData[fid][fMotd], 100, motd);
		    cache_get_value_name_int(i, "color", fData[fid][fColor]);
		    cache_get_value_name_float(i, "extposx", fData[fid][fExtposX]);
		    cache_get_value_name_float(i, "extposy", fData[fid][fExtposY]);
		    cache_get_value_name_float(i, "extposz", fData[fid][fExtposZ]);
		    cache_get_value_name_float(i, "extposa", fData[fid][fExtposA]);
		    cache_get_value_name_float(i, "intposx", fData[fid][fIntposX]);
		    cache_get_value_name_float(i, "intposy", fData[fid][fIntposY]);
		    cache_get_value_name_float(i, "intposz", fData[fid][fIntposZ]);
		    cache_get_value_name_float(i, "intposa", fData[fid][fIntposA]);
		    cache_get_value_name_int(i, "fint", fData[fid][fInt]);
			cache_get_value_name_float(i, "safex", fData[fid][fSafeposX]);
			cache_get_value_name_float(i, "safey", fData[fid][fSafeposY]);
			cache_get_value_name_float(i, "safez", fData[fid][fSafeposZ]);
			cache_get_value_name_int(i, "money", fData[fid][fMoney]);
			cache_get_value_name_int(i, "marijuana", fData[fid][fMarijuana]);
			cache_get_value_name_int(i, "component", fData[fid][fComponent]);
			cache_get_value_name_int(i, "material", fData[fid][fMaterial]);
			cache_get_value_name_int(i, "storage_max", fData[fid][fStorageMax]);
			cache_get_value_name_int(i, "max_gun", fData[fid][fMaxGun]);
			cache_get_value_name_int(i, "storage_slots", fData[fid][fStorageSlots]);
			if(fData[fid][fStorageMax] < 1000) fData[fid][fStorageMax] = 100000;
			if(fData[fid][fMaxGun] < 1 || fData[fid][fMaxGun] > 15) fData[fid][fMaxGun] = 15;
			if(fData[fid][fStorageSlots] < 1 || fData[fid][fStorageSlots] > 30) fData[fid][fStorageSlots] = 10;
			
			cache_get_value_name_int(i, "Weapon1", fData[fid][fGun][0]);
			cache_get_value_name_int(i, "Weapon2", fData[fid][fGun][1]);
			cache_get_value_name_int(i, "Weapon3", fData[fid][fGun][2]);
			cache_get_value_name_int(i, "Weapon4", fData[fid][fGun][3]);
			cache_get_value_name_int(i, "Weapon5", fData[fid][fGun][4]);
			cache_get_value_name_int(i, "Weapon6", fData[fid][fGun][5]);
			cache_get_value_name_int(i, "Weapon7", fData[fid][fGun][6]);
			cache_get_value_name_int(i, "Weapon8", fData[fid][fGun][7]);
			cache_get_value_name_int(i, "Weapon9", fData[fid][fGun][8]);
			cache_get_value_name_int(i, "Weapon10", fData[fid][fGun][9]);
			cache_get_value_name_int(i, "Weapon11", fData[fid][fGun][10]);
			cache_get_value_name_int(i, "Weapon12", fData[fid][fGun][11]);
			cache_get_value_name_int(i, "Weapon13", fData[fid][fGun][12]);
			cache_get_value_name_int(i, "Weapon14", fData[fid][fGun][13]);
			cache_get_value_name_int(i, "Weapon15", fData[fid][fGun][14]);
			
			cache_get_value_name_int(i, "Ammo1", fData[fid][fAmmo][0]);
			cache_get_value_name_int(i, "Ammo2", fData[fid][fAmmo][1]);
			cache_get_value_name_int(i, "Ammo3", fData[fid][fAmmo][2]);
			cache_get_value_name_int(i, "Ammo4", fData[fid][fAmmo][3]);
			cache_get_value_name_int(i, "Ammo5", fData[fid][fAmmo][4]);
			cache_get_value_name_int(i, "Ammo6", fData[fid][fAmmo][5]);
			cache_get_value_name_int(i, "Ammo7", fData[fid][fAmmo][6]);
			cache_get_value_name_int(i, "Ammo8", fData[fid][fAmmo][7]);
			cache_get_value_name_int(i, "Ammo9", fData[fid][fAmmo][8]);
			cache_get_value_name_int(i, "Ammo10", fData[fid][fAmmo][9]);
			cache_get_value_name_int(i, "Ammo11", fData[fid][fAmmo][10]);
			cache_get_value_name_int(i, "Ammo12", fData[fid][fAmmo][11]);
			cache_get_value_name_int(i, "Ammo13", fData[fid][fAmmo][12]);
			cache_get_value_name_int(i, "Ammo14", fData[fid][fAmmo][13]);
			cache_get_value_name_int(i, "Ammo15", fData[fid][fAmmo][14]);
			/*for (new j = 0; j < 10; j ++)
			{
				format(str, 24, "Weapon%d", j + 1);
				cache_get_value_name_int(i, str, fData[fid][fGun][j]);

				format(str, 24, "Ammo%d", j + 1);
				cache_get_value_name_int(i, str, fData[fid][fAmmo][j]);
			}*/
			
			Iter_Add(FAMILYS, fid);
			Family_Refresh(fid);
	    }
	    printf("[FAMILY] Number of Familys loaded: %d.", rows);
	}
}

//----------[ Family Commands ]-----------


CMD:fcreate(playerid, params[])
{
	if(pData[playerid][pAdmin] < 5)
		return PermissionError(playerid);
		
	new fid = Iter_Free(FAMILYS);
	if(fid == -1) 
		return Error(playerid, "You cant create more family slot empty!");

	new name[50], otherid, query[128];
	if(sscanf(params, "s[50]u", name, otherid)) 
		return Usage(playerid, "/fcreate [name] [playerid]");

	if(otherid == INVALID_PLAYER_ID)
		return Error(playerid, "invalid playerid.");
	
	if(pData[otherid][pFamily] != -1)
		return Error(playerid, "Player tersebut sudah bergabung family");
		
	if(pData[otherid][pFaction] != 0)
		return Error(playerid, "Player tersebut sudah bergabung faction");
		
	pData[otherid][pFamily] = fid;
	pData[otherid][pFamilyRank] = 6;
		
	format(fData[fid][fName], 50, name);
	format(fData[fid][fLeader], 50, pData[otherid][pName]);
	format(fData[fid][fMotd], 50, "None");
	fData[fid][fStorageMax] = 100000;
	fData[fid][fMaxGun] = 15;
	fData[fid][fStorageSlots] = 10;
	fData[fid][fColor] = 0;
	fData[fid][fExtposX] = 0;
	fData[fid][fExtposY] = 0;
	fData[fid][fExtposZ] = 0;
	fData[fid][fExtposA] = 0;
	
	fData[fid][fIntposX] = 0;
	fData[fid][fIntposY] = 0;
	fData[fid][fIntposZ] = 0;
	fData[fid][fIntposA] = 0;
	fData[fid][fInt] = 0;
	
	fData[fid][fMoney] = 0;
	fData[fid][fMarijuana] = 0;
	fData[fid][fComponent] = 0;
	fData[fid][fMaterial] = 0;
	fData[fid][fSafeposX] = 0;
	fData[fid][fSafeposY] = 0;
	fData[fid][fSafeposZ] = 0;

	Iter_Add(FAMILYS, fid);
	Servers(playerid, "Anda telah berhasil membuat family ID: %d dengan leader: %s", fid, pData[otherid][pName]);
	Servers(otherid, "Admin %s telah menset anda sebagai leader dari family ID: %d", pData[playerid][pAdminname], fid);
	SendStaffMessage(COLOR_RED, "Admin %s telah membuat family ID: %d dengan leader: %s", pData[playerid][pAdminname], fid, pData[otherid][pName]);
	
	mysql_format(g_SQL, query, sizeof(query), "INSERT INTO familys SET ID=%d, name='%s', leader='%s'", fid, name, pData[otherid][pName]);
	mysql_tquery(g_SQL, query, "OnFamilyCreated", "i", fid);
	return 1;
}

CMD:fedit(playerid, params[])
{
    static
        fid,
        type[24],
        string[128],
		otherid;

    if(pData[playerid][pAdmin] < 5)
        return PermissionError(playerid);

    if(sscanf(params, "ds[24]S()[128]", fid, type, string))
    {
        Usage(playerid, "/fedit [id] [name]");
        Names(playerid, "location, interior, name, leader, safe, money, marijuana, component, material, storage, maxgun, slots");
        return 1;
    }
    if((fid < 0 || fid >= MAX_FAMILY))
        return Error(playerid, "You have specified an invalid ID.");
	if(!Iter_Contains(FAMILYS, fid)) return Error(playerid, "The you specified ID of doesn't exist.");

    if(!strcmp(type, "location", true))
    {
		GetPlayerPos(playerid, fData[fid][fExtposX], fData[fid][fExtposY], fData[fid][fExtposZ]);
		GetPlayerFacingAngle(playerid, fData[fid][fExtposA]);

        Family_Save(fid);
		Family_Refresh(fid);

        SendStaffMessage(COLOR_RED, "%s has adjusted the location of entrance ID: %d.", pData[playerid][pAdminname], fid);
    }
    else if(!strcmp(type, "interior", true))
    {
        GetPlayerPos(playerid, fData[fid][fIntposX], fData[fid][fIntposY], fData[fid][fIntposZ]);
		GetPlayerFacingAngle(playerid, fData[fid][fIntposA]);

		fData[fid][fInt] = GetPlayerInterior(playerid);
        Family_Save(fid);
		Family_Refresh(fid);

        SendStaffMessage(COLOR_RED, "%s has adjusted the interior spawn of entrance ID: %d.", pData[playerid][pAdminname], fid);
    }
    else if(!strcmp(type, "name", true))
    {
        new name[50];

        if(sscanf(string, "s[50]", name))
            return Usage(playerid, "/fedit [id] [name] [fname]");

        format(fData[fid][fName], 50, name);
		Family_Save(fid);
		Family_Refresh(fid);

        SendStaffMessage(COLOR_LRED, "Admin %s has changed the family name ID: %d to: %s.", pData[playerid][pAdminname], fid, name);
    }
    else if(!strcmp(type, "leader", true))
    {
        if(sscanf(string, "d", otherid))
            return Usage(playerid, "/fedit [id] [leader] [playerid]");
		
		if(otherid == INVALID_PLAYER_ID)
			return Error(playerid, "invalid player fid");

        format(fData[fid][fLeader], 50, pData[otherid][pName]);
        pData[otherid][pFamily] = fid;
        pData[otherid][pFamilyRank] = 6;
		Family_Save(fid);
		Family_Refresh(fid);

        SendStaffMessage(COLOR_LRED, "Admin %s has changed the family leader ID: %d to: %s.", pData[playerid][pAdminname], fid, pData[otherid][pName]);
    }
    else if(!strcmp(type, "safe", true))
    {
        GetPlayerPos(playerid, fData[fid][fSafeposX], fData[fid][fSafeposY], fData[fid][fSafeposZ]);

        Family_Save(fid);
		Family_Refresh(fid);
		
		SendStaffMessage(COLOR_LRED, "Admin %s has changed the family safepos ID: %d.", pData[playerid][pAdminname], fid);
    }
    else if(!strcmp(type, "money", true))
    {
        new money;

        if(sscanf(string, "d", money))
            return Usage(playerid, "/fedit [id] [money] [ammount]");

        fData[fid][fMoney] = money;
		
        Family_Save(fid);
		Family_Refresh(fid);
		
		SendStaffMessage(COLOR_LRED, "Admin %s has changed the family money ID: %d to %s.", pData[playerid][pAdminname], fid, FormatMoney(money));
    }
    else if(!strcmp(type, "marijuana", true))
    {
        new marijuana;

        if(sscanf(string, "d", marijuana))
            return Usage(playerid, "/fedit [id] [marijuana] [ammount]");

        fData[fid][fMarijuana] = marijuana;
		
        Family_Save(fid);
		Family_Refresh(fid);
		
		SendStaffMessage(COLOR_LRED, "Admin %s has changed the family marijuana ID: %d to %s.", pData[playerid][pAdminname], fid, marijuana);
    }
	else if(!strcmp(type, "component", true))
    {
        new comp;

        if(sscanf(string, "d", comp))
            return Usage(playerid, "/fedit [id] [component] [ammount]");

        fData[fid][fComponent] = comp;
		
        Family_Save(fid);
		Family_Refresh(fid);
		
		SendStaffMessage(COLOR_LRED, "Admin %s has changed the family component ID: %d to %s.", pData[playerid][pAdminname], fid, comp);
    }
	else if(!strcmp(type, "storage", true))
    {
        new capacity;
        if(sscanf(string, "d", capacity)) return Usage(playerid, "/fedit [fid] [storage] [kapasitas_kg]");
        if(capacity < 1 || capacity > 5000) return Error(playerid, "Kapasitas Family harus 1 sampai 5000 kg.");
        fData[fid][fStorageMax] = capacity * 1000;
        Family_Save(fid);
        SendStaffMessage(COLOR_LRED, "Admin %s mengatur kapasitas storage Family ID %d menjadi %d kg.", pData[playerid][pAdminname], fid, capacity);
    }
    else if(!strcmp(type, "slots", true))
    {
        new slots;
        if(sscanf(string, "d", slots)) return Usage(playerid, "/fedit [fid] [slots] [1-30]");
        if(slots < 1 || slots > 30) return Error(playerid, "Item Storage Family dibatasi 1 sampai 30 slot.");
        if(slots < fData[fid][fStorageSlots])
        {
            if(FamilyStorageSlotsEditBusy[playerid])
                return Error(playerid, "Pemeriksaan perubahan slot Family sedang diproses.");
            new query[192];
            FamilyStorageSlotsEditBusy[playerid] = true;
            FamilyStorageSlotsEditId[playerid] = fid;
            FamilyStorageSlotsEditTarget[playerid] = slots;
            mysql_format(g_SQL, query, sizeof(query),
                "SELECT COUNT(*) AS occupied FROM family_storage_items WHERE family_id=%d AND slot_id >= %d AND quantity > 0",
                fid, slots);
            if(!mysql_tquery(g_SQL, query, "Family_OnStorageSlotsChecked", "ddd", playerid, fid, slots))
            {
                FamilyStorageSlotsEditBusy[playerid] = false;
                return Error(playerid, "Pemeriksaan slot storage gagal dimulai.");
            }
            return 1;
        }
        fData[fid][fStorageSlots] = slots;
        Family_Save(fid);
        SendStaffMessage(COLOR_LRED, "Admin %s mengatur Item Storage Family ID %d menjadi %d slot.", pData[playerid][pAdminname], fid, slots);
    }
    else if(!strcmp(type, "maxgun", true))
    {
        new maxgun;
        if(sscanf(string, "d", maxgun)) return Usage(playerid, "/fedit [fid] [maxgun] [1-15]");
        if(maxgun < 1 || maxgun > 15) return Error(playerid, "Batas weapon storage Family adalah 1 sampai 15 slot.");
        for(new i = maxgun; i < 15; i++) if(fData[fid][fGun][i]) return Error(playerid, "Kosongkan slot senjata di atas batas baru terlebih dahulu.");
        fData[fid][fMaxGun] = maxgun;
        Family_Save(fid);
        SendStaffMessage(COLOR_LRED, "Admin %s mengatur weapon storage Family ID %d menjadi %d slot.", pData[playerid][pAdminname], fid, maxgun);
    }
	else if(!strcmp(type, "material", true))
    {
        new mat;

        if(sscanf(string, "d", mat))
            return Usage(playerid, "/fedit [id] [material] [ammount]");

        fData[fid][fMaterial] = mat;
		
        Family_Save(fid);
		Family_Refresh(fid);
		
		SendStaffMessage(COLOR_LRED, "Admin %s has changed the family material ID: %d to %s.", pData[playerid][pAdminname], fid, mat);
    }
    return 1;
}


forward Family_OnStorageSlotsChecked(playerid, fid, slots);
public Family_OnStorageSlotsChecked(playerid, fid, slots)
{
    if(playerid < 0 || playerid >= MAX_PLAYERS) return 1;
    FamilyStorageSlotsEditBusy[playerid] = false;
    if(!IsPlayerConnected(playerid)) return 1;
    if(mysql_errno(g_SQL) != 0)
        return Error(playerid, "Gagal memeriksa slot Item Storage Family.");
    if(pData[playerid][pAdmin] < 5 || FamilyStorageSlotsEditId[playerid] != fid ||
        FamilyStorageSlotsEditTarget[playerid] != slots || fid < 0 || fid >= MAX_FAMILY ||
        !Iter_Contains(FAMILYS, fid))
        return Error(playerid, "Perubahan slot Family dibatalkan karena data atau akses berubah.");

    new occupied;
    cache_get_value_name_int(0, "occupied", occupied);
    if(occupied > 0)
        return Error(playerid, "Slot di atas batas baru masih berisi item. Kosongkan slot tersebut dahulu.");

    fData[fid][fStorageSlots] = slots;
    Family_Save(fid);
    SendStaffMessage(COLOR_LRED, "Admin %s mengatur Item Storage Family ID %d menjadi %d slot.",
        pData[playerid][pAdminname], fid, slots);
    return 1;
}

CMD:fgoto(playerid, params[])
{
	if(pData[playerid][pAdmin] < 3)
		return PermissionError(playerid);

	new fid;
	if(sscanf(params, "d", fid))
		return Usage(playerid, "/fgoto [family id]");

	if(!Iter_Contains(FAMILYS, fid))
		return Error(playerid, "Invalid family ID!");
	
	SetPlayerPos(playerid, fData[fid][fExtposX], fData[fid][fExtposY], fData[fid][fExtposZ]);
	SetPlayerFacingAngle(playerid, fData[fid][fExtposA]);
	Info(playerid, "Anda telah diteleport menuju family id %d", fid);
	return 1;
}

CMD:fsafe(playerid)
{
	if(pData[playerid][pFamily] == -1)
		return Error(playerid, "Anda bukan anggota family");
		
	new fid = pData[playerid][pFamily];
	if(IsPlayerInRangeOfPoint(playerid, 3.0, fData[fid][fSafeposX], fData[fid][fSafeposY], fData[fid][fSafeposZ]))
    {
     	ShowPlayerDialog(playerid, FAMILY_SAFE, DIALOG_STYLE_LIST, "Family SAFE", "Storage\nMarijuana\nComponent\nMaterial\nMoney", "Select", "Cancel");
    }
 	else
   	{
     	Error(playerid, "You aren't in range in area family safe.");
    }
	return 1;
}

CMD:finvite(playerid, params[])
{
	if(pData[playerid][pFamily] == -1)
		return Error(playerid, "You are not in family!");
		
	if(pData[playerid][pFamilyRank] < 5)
		return Error(playerid, "You must family rank 5 - 6!");
	
	new otherid;
    if(sscanf(params, "u", otherid))
        return Usage(playerid, "/invite [playerid/PartOfName]");
		
	if(!IsPlayerConnected(otherid))
		return Error(playerid, "Invalid ID.");
	
	if(otherid == playerid)
		return Error(playerid, "Invalid ID.");
		
	if(!NearPlayer(playerid, otherid, 5.0))
        return Error(playerid, "You must be near this player.");
	
	if(pData[otherid][pFamily] != -1)
		return Error(playerid, "Player tersebut sudah bergabung family!");
	
	if(pData[otherid][pFaction] != 0)
		return Error(playerid, "Player tersebut sudah bergabung faction!");
		
	pData[otherid][pFamInvite] = pData[playerid][pFamily];
	pData[otherid][pFamOffer] = playerid;
	Servers(playerid, "Anda telah menginvite %s untuk menjadi anggota family.", pData[otherid][pName]);
	Servers(otherid, "%s telah menginvite anda untuk menjadi anggota family. Type: /accept family or /deny family!", pData[playerid][pName]);
	return 1;
}

CMD:funinvite(playerid, params[])
{
	if(pData[playerid][pFamily] == -1)
		return Error(playerid, "You are not in family!");
		
	if(pData[playerid][pFamilyRank] < 5)
		return Error(playerid, "You must family level 5 - 6!");
	
	new otherid;
    if(sscanf(params, "u", otherid))
        return Usage(playerid, "/uninvite [playerid/PartOfName]");
		
	if(!IsPlayerConnected(otherid))
		return Error(playerid, "Invalid ID.");
	
	if(otherid == playerid)
		return Error(playerid, "Invalid ID.");
	
	if(pData[otherid][pFamily] != pData[playerid][pFamily])
		return Error(playerid, "Player tersebut bukan anggota family mu");

	if(pData[otherid][pFamilyRank] > pData[playerid][pFamilyRank])
		return Error(playerid, "You cant kick him.");
		
	pData[otherid][pFamilyRank] = 0;
	pData[otherid][pFamily] = -1;
	Servers(playerid, "Anda telah mengeluarkan %s dari anggota family.", pData[otherid][pName]);
	Servers(otherid, "%s telah mengeluarkan anda dari anggota family.", pData[playerid][pName]);
	return 1;
}

CMD:fsetrank(playerid, params[])
{
	new rank, otherid;
	if(pData[playerid][pFamilyRank] < 6)
		return Error(playerid, "You must family leader!");
		
	if(sscanf(params, "ud", otherid, rank))
        return Usage(playerid, "/fsetrank [playerid/PartOfName] [rank 1-6]");
	
	if(!IsPlayerConnected(otherid))
		return Error(playerid, "Invalid ID.");
	
	if(otherid == playerid)
		return Error(playerid, "Invalid ID.");
	
	if(pData[otherid][pFamily] != pData[playerid][pFamily])
		return Error(playerid, "This player is not in your family!");
	
	if(rank < 1 || rank > 6)
		return Error(playerid, "rank must 1 - 6 only");
	
	pData[otherid][pFamilyRank] = rank;
	Servers(playerid, "You has set %s family rank to level %d", pData[otherid][pName], rank);
	Servers(otherid, "%s has set your family rank to level %d", pData[playerid][pName], rank);
	return 1;
}

CMD:f(playerid, params[])
{
    new text[128];
    
    if(pData[playerid][pFamily] == -1)
        return Error(playerid, "You must in family member to use this command");
    
    if(pData[playerid][pInjured] != 0)
	 	return Error(playerid, "Kamu tidak bisa melakukan ini ketika sedang injured");

    if(sscanf(params,"s[128]",text))
        return Usage(playerid, "/f(family) [text]");

    if(strval(text) > 128)
        return Error(playerid,"Text too long.");
	
	SendFamilyMessage(pData[playerid][pFamily], COLOR_FAMILY, ""FAMILY_E"* %s %s: %s *", GetFamilyRank(playerid), pData[playerid][pName], params);
    return 1;
}

alias:finfo("fstat", "fstats")
CMD:finfo(playerid, params[])
{
	if(pData[playerid][pFamily] == -1)
        return Error(playerid, "You must in family member to use this command!");
	
	ShowPlayerDialog(playerid, FAMILY_INFO, DIALOG_STYLE_LIST, "Family Info", "Family Info\nFamily Online\nFamily Member", "Select", "Cancel");
	return 1;
}

function ShowFamilyInfo(playerid)
{
	new rows = cache_num_rows();
 	if(rows)
  	{
 		new fname[50],
 			fleader[50],
			fmarijuana,
			fcomponent,
			fmaterial,
			fmoney,
			string[512];
			
		cache_get_value_index(0, 0, fname);
		cache_get_value_index(0, 1, fleader);
		cache_get_value_index_int(0, 2, fmarijuana);
		cache_get_value_index_int(0, 3, fcomponent);
		cache_get_value_index_int(0, 4, fmaterial);
		cache_get_value_index_int(0, 5, fmoney);

		format(string, sizeof(string), "Family ID: %d\nFamily Name: %s\nFamily Leader: %s\nFamily Marijuana: %d\nFamily Component: %d\nFamily Material: %d\nFamily Money: %s",
		pData[playerid][pFamily], fname, fleader, fmarijuana, fcomponent, fmaterial, FormatMoney(fmoney));
		
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Family Info", string, "Okay", "");
	}
}

function ShowFamilyMember(playerid)
{
	new rows = cache_num_rows(), pid, username[50], frank, query[1048];
 	if(rows)
  	{
		for(new i = 0; i != rows; i++)
		{
			cache_get_value_index(i, 0, username);
			pid = GetID(username);
			
			format(query, sizeof(query), "%s"WHITE_E"%d. %s ", query, (i+1), username);
			
			if(IsPlayerConnected(pid))
				strcat(query, ""GREEN_E"(ONLINE) ");
			else
				strcat(query, ""RED_E"(OFFLINE) ");
			
			cache_get_value_index_int(i, 1, frank);
			if(frank == 1)
			{
				strcat(query, ""FAMILY_E"Outsider(1)");
			}
			else if(frank == 2)
			{
				strcat(query, ""FAMILY_E"Associate(2)");
			}
			else if(frank == 3)
			{
				strcat(query, ""FAMILY_E"Soldier(3)");
			}
			else if(frank == 4)
			{
				strcat(query, ""FAMILY_E"Advisor(4)");
			}
			else if(frank == 5)
			{
				strcat(query, ""FAMILY_E"UnderBoss(5)");
			}
			else if(frank == 6)
			{
				strcat(query, ""FAMILY_E"GodFather(6)");
			}
			else
			{
				strcat(query, ""FAMILY_E"None(0)");
			}
			strcat(query, "\n{FFFFFF}");
		}
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Family Member", query, "Okay", "");
	}
}

CMD:fmenu(playerid, params[])
{
	static
		userid = -1;

	if(pData[playerid][pFamily] == -1)
		return ShowNotifError(playerid, "ANDA TIDAK DAPAT MENGAKSES INI", 10000);

	if (!IsPlayerNearPlayer(playerid, userid, 3.0))
	{
		ShowPlayerDialog(playerid, DIALOG_FMENU, DIALOG_STYLE_LIST, "Family Menu" , "Geledah\nIkat\nBuka Ikatan\nSeret\nMasukan Mobil\nKeluarkan Paksa" , "Select" , "Cancel");
	}

	return 1;
}