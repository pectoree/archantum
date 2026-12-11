
#define MAX_INVENTORY 25

enum inventoryData
{
	invExists,
	invID,
	invItem[32 char],
	invModel,
	invQuantity
};

new InventoryData[MAX_PLAYERS][MAX_INVENTORY][inventoryData];

	
enum e_InventoryItems
{
	e_InventoryItem[32],
	e_InventoryModel
};


new const g_aInventoryItems[][e_InventoryItems] =
{
	{"Tas", 3026},
	{"GPS", 18875},
	{"Phone", 18867},
	{"Medkit", 1580},
	{"Portable Radio", 19942},
	{"Mask", 19036},
	{"Snack", 2768},
	{"Water", 2958},
	{"Sprunk", 2958},
	{"Rolling Paper", 19873},
	{"Rolled Weed", 3027},
	{"Weed", 1578},
	{"Component", 19627},
	{"Weed Seed", 1279},
	{"9mm Luger", 19995},
	{"12 Gauge", 19995},
	{"9mm Silenced Schematic", 3111},
	{"Shotgun Schematic", 3111},
	{"9mm Silenced Material", 3052},
	{"Shotgun Material", 3052},
	{"Fuel Can", 1650},
	{"Fish Rod", 18632},
	{"Bait", 19566},
	{"Fried Chicken", 19847},
	{"Pizza Stack", 19580},
	{"Patty Burger", 2703},
	{"Boombox", 2226},
	{"Medicine", 1575},
	{"Antidepressant", 1575},
	{"Marijuana", 1580},
	{"Cocaine", 1580},
	{"Muriatic", 1580},
	{"Ephedrine", 1580},
	{"Meth", 1580},
	{"Daging", 2805},
	{"Susu", 19570},
	{"Susu Olah", 19570},
	{"Ikan", 19630},
	{"Daging Sapi Mentah", 2805},
	{"Potongan Daging Sapi", 2805},
	{"Kemasan Daging Sapi", 2805},
	{"Big Burger", 2703},
	{"Steak", 19882},
	{"Milk", 19570},
	{"Roti", 19579},
	{"Bandage", 11747},
	{"Clip Pistol", 19995},
	{"Clip Rifle", 19995},
	{"Bomb", 363}
};

stock Inventory_Clear(playerid)
{
	static
	    string[64];

	forex(i, MAX_INVENTORY)
	{
	    if (InventoryData[playerid][i][invExists])
	    {
	        InventoryData[playerid][i][invExists] = 0;
	        InventoryData[playerid][i][invModel] = 0;
	        InventoryData[playerid][i][invQuantity] = 0;
		}
	}
	mysql_format(g_SQL, string, sizeof(string), "DELETE FROM `inventory` WHERE `ID` = '%d'", pData[playerid][pID]);
	return mysql_tquery(g_SQL, string);
}

stock Inventory_GetItemID(playerid, item[])
{
	forex(i, MAX_INVENTORY)
	{
	    if (!InventoryData[playerid][i][invExists])
	        continue;

		if (!strcmp(InventoryData[playerid][i][invItem], item)) return i;
	}
	return -1;
}

stock Inventory_GetFreeID(playerid)
{
	if (Inventory_Items(playerid) >= 20)
		return -1;

	forex(i, MAX_INVENTORY)
	{
	    if (!InventoryData[playerid][i][invExists])
	        return i;
	}
	return -1;
}

stock Inventory_Items(playerid)
{
    new count;

    forex(i, MAX_INVENTORY) if (InventoryData[playerid][i][invExists]) {
        count++;
	}
	return count;
}

stock Inventory_Count(playerid, item[])
{
	new itemid = Inventory_GetItemID(playerid, item);

	if (itemid != -1)
	    return InventoryData[playerid][itemid][invQuantity];

	return 0;
}

stock PlayerHasItem(playerid, item[])
{
	return (Inventory_GetItemID(playerid, item) != -1);
}

stock Inventory_Set(playerid, item[], model, amount)
{
	new itemid = Inventory_GetItemID(playerid, item);

	if (itemid == -1 && amount > 0)
		Inventory_Add(playerid, item, model, amount);

	else if (amount > 0 && itemid != -1)
	    Inventory_SetQuantity(playerid, item, amount);

	else if (amount < 1 && itemid != -1)
	    Inventory_Remove(playerid, item, -1);

	return 1;
}

stock Inventory_SetQuantity(playerid, item[], quantity)
{
	new
	    itemid = Inventory_GetItemID(playerid, item),
	    string[128];

	if (itemid != -1)
	{
	    format(string, sizeof(string), "UPDATE `inventory` SET `invQuantity` = %d WHERE `ID` = '%d' AND `invID` = '%d'", quantity, pData[playerid][pID], InventoryData[playerid][itemid][invID]);
	    mysql_tquery(g_SQL, string);

	    InventoryData[playerid][itemid][invQuantity] = quantity;
	}
	return 1;
}

stock Inventory_Remove(playerid, item[], quantity = 1)
{
	new
		itemid = Inventory_GetItemID(playerid, item),
		string[128];

	if (itemid != -1)
	{
	    if (InventoryData[playerid][itemid][invQuantity] > 0)
	    {
	        InventoryData[playerid][itemid][invQuantity] -= quantity;
		}
		if (quantity == -1 || InventoryData[playerid][itemid][invQuantity] < 1)
		{
		    InventoryData[playerid][itemid][invExists] = false;
		    InventoryData[playerid][itemid][invModel] = 0;
		    InventoryData[playerid][itemid][invQuantity] = 0;
		    strpack(InventoryData[playerid][itemid][invItem], "", 32 char);

		    mysql_format(g_SQL, string, sizeof(string), "DELETE FROM `inventory` WHERE `ID` = '%d' AND `invID` = '%d'", pData[playerid][pID], InventoryData[playerid][itemid][invID]);
	        mysql_tquery(g_SQL, string);

			/*forex(i, MAX_INVENTORY)
			{
			    InventoryData[playerid][i][invExists] = false;
			    InventoryData[playerid][i][invModel] = 0;
			    InventoryData[playerid][i][invQuantity] = 0;
			}
			new invQuery[256];

		    mysql_format(g_SQL,invQuery, sizeof(invQuery), "SELECT * FROM `inventory` WHERE `ID` = '%d'", pData[playerid][pID]);
			mysql_tquery(g_SQL, invQuery, "LoadPlayerItems", "d", playerid);*/
		}
		else if (quantity != -1 && InventoryData[playerid][itemid][invQuantity] > 0)
		{
			mysql_format(g_SQL, string, sizeof(string), "UPDATE `inventory` SET `invQuantity` = `invQuantity` - %d WHERE `ID` = '%d' AND `invID` = '%d'", quantity, pData[playerid][pID], InventoryData[playerid][itemid][invID]);
            mysql_tquery(g_SQL, string);
		}
		return 1;
	}
	return 0;
}

stock Inventory_Add(playerid, item[], model, quantity = 1)
{
	new
		itemid = Inventory_GetItemID(playerid, item),
		string[128];

	if (itemid == -1)
	{
	    itemid = Inventory_GetFreeID(playerid);

	    if (itemid != -1)
	    {
	        InventoryData[playerid][itemid][invExists] = true;
	        InventoryData[playerid][itemid][invModel] = model;
	        InventoryData[playerid][itemid][invQuantity] = quantity;

	        strpack(InventoryData[playerid][itemid][invItem], item, 32 char);

			format(string, sizeof(string), "INSERT INTO `inventory` (`ID`, `invItem`, `invModel`, `invQuantity`) VALUES('%d', '%s', '%d', '%d')", pData[playerid][pID], item, model, quantity);
			mysql_tquery(g_SQL, string, "OnInventoryAdd", "dd", playerid, itemid);
	        return itemid;
		}
		return -1;
	}
	else
	{
	    format(string, sizeof(string), "UPDATE `inventory` SET `invQuantity` = `invQuantity` + %d WHERE `ID` = '%d' AND `invID` = '%d'", quantity, pData[playerid][pID], InventoryData[playerid][itemid][invID]);
	    mysql_tquery(g_SQL, string);

	    InventoryData[playerid][itemid][invQuantity] += quantity;
	}
	return itemid;
}

function OnInventoryAdd(playerid, itemid)
{
	InventoryData[playerid][itemid][invID] = cache_insert_id();
	return 1;
}

function ShowInventory(playerid, targetid)
{
    if (!IsPlayerConnected(playerid))
	    return 0;

	new
	    items[MAX_INVENTORY],
		amounts[MAX_INVENTORY],
		str[512],
		string[352],
		count = 0;

	format(str, sizeof(str), "Name\tAmount\n");
	format(str, sizeof(str), "%s\nMoney\t$%s", str, pData[targetid][pMoney]);
    forex(i, MAX_INVENTORY)
	{
 		if (InventoryData[targetid][i][invExists])
        {
            count++;
   			items[i] = InventoryData[targetid][i][invModel];
   			amounts[i] = InventoryData[targetid][i][invQuantity];
   			strunpack(string, InventoryData[targetid][i][invItem]);
   			format(str, sizeof(str), "%s\n%s\t%d", str, string, amounts[i]);
		}
	}
	ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS, sprintf("%s Inventory", ReturnName(targetid)), str,  "Close", "");
	return 1;
}

stock OpenInventory(playerid)
{
    if (!IsPlayerConnected(playerid))
	    return 0;

	new
		amounts[MAX_INVENTORY],
		str[512],
		string[256];

	format(str, sizeof(str), "Name\tAmount\t%0.4d KG/50.00KG\n", pData[playerid][pMaxitem]);
    forex(i, MAX_INVENTORY)
	{
	    if (!InventoryData[playerid][i][invExists])
	        format(str, sizeof(str), "%s{AFAFAF}Empty Slot\n", str);

		else
		{
			amounts[i] = InventoryData[playerid][i][invQuantity];
			strunpack(string, InventoryData[playerid][i][invItem]);
			format(str, sizeof(str), "%s{FFFFFF}%s\t%d\n", str, string, amounts[i]);
		}
	}
	ShowPlayerDialog(playerid, DIALOG_INVENTORY, DIALOG_STYLE_TABLIST_HEADERS, "Inventory", str, "Select", "Close");
	return 1;
}

function LoadPlayerItems(playerid)
{
	new name[128];
	new count = cache_num_rows();
	if(count > 0)
	{
	    forex(i, count)
	    {
	        InventoryData[playerid][i][invExists] = true;

	        cache_get_value_name_int(i, "invID", InventoryData[playerid][i][invID]);
	        cache_get_value_name_int(i, "invModel", InventoryData[playerid][i][invModel]);
	        cache_get_value_name_int(i, "invQuantity", InventoryData[playerid][i][invQuantity]);

	        cache_get_value_name(i, "invItem", name);

			strpack(InventoryData[playerid][i][invItem], name, 32 char);
		}
	}
	return 1;
}

stock Phone_ShowMenu(playerid)
{
	/*if(pData[playerid][pPhone] == 0) 
		return Error(playerid, "Anda tidak memiliki Ponsel!");*/

	if(Inventory_Count(playerid, "Phone") < 1)
		return ShowNotifError(playerid, "Kamu tidak memilik phone!", 10000);
	
	if(pData[playerid][pUsePhone] == 0) 
		return Error(playerid, "Handphone anda sedang dimatikan");

	if(pData[playerid][pGpsIns] < 1 && pData[playerid][pTwtIns] < 1 && pData[playerid][pAonaIns] < 1)
	{
		ShowPlayerDialog(playerid, DIALOG_PHONE, DIALOG_STYLE_LIST, "Phone", "MyTax\nInvoice\nContact\nMBanking\nApp Store", "Select", "Exit");
	}
	else if(pData[playerid][pGpsIns] < 1 && pData[playerid][pTwtIns] < 1 && pData[playerid][pAonaIns] > 0)
	{
		ShowPlayerDialog(playerid, DIALOG_PHONE, DIALOG_STYLE_LIST, "Phone", "MyTax\nInvoice\nContact\nMBanking\nApp Store\nAds Of News Agency", "Select", "Exit");
	}
	else if(pData[playerid][pGpsIns] > 0 && pData[playerid][pTwtIns] < 1 && pData[playerid][pAonaIns] < 1)
	{
		ShowPlayerDialog(playerid, DIALOG_PHONE, DIALOG_STYLE_LIST, "Phone", "MyTax\nInvoice\nContact\nMBanking\nApp Store\nGps", "Select", "Exit");
	}
	else if(pData[playerid][pGpsIns] < 1 && pData[playerid][pTwtIns] > 0 && pData[playerid][pAonaIns] < 1)
	{
		ShowPlayerDialog(playerid, DIALOG_PHONE, DIALOG_STYLE_LIST, "Phone", "MyTax\nInvoice\nContact\nMBanking\nApp Store\nTwitter", "Select", "Exit");
	}
	else if(pData[playerid][pGpsIns] > 0 && pData[playerid][pTwtIns] > 0 && pData[playerid][pAonaIns] < 1)
	{
		ShowPlayerDialog(playerid, DIALOG_PHONE, DIALOG_STYLE_LIST, "Phone", "MyTax\nInvoice\nContact\nMBanking\nApp Store\nGps\nTwitter", "Select", "Exit");
	}
	else if(pData[playerid][pGpsIns] < 1 && pData[playerid][pTwtIns] > 0 && pData[playerid][pAonaIns] > 0)
	{
		ShowPlayerDialog(playerid, DIALOG_PHONE, DIALOG_STYLE_LIST, "Phone", "MyTax\nInvoice\nContact\nMBanking\nApp Store\nAds of News Agency\nTwitter", "Select", "Exit");
	}
	else if(pData[playerid][pGpsIns] > 0 && pData[playerid][pTwtIns] < 1 && pData[playerid][pAonaIns] > 0)
	{
		ShowPlayerDialog(playerid, DIALOG_PHONE, DIALOG_STYLE_LIST, "Phone", "MyTax\nInvoice\nContact\nMBanking\nApp Store\nAds of News Agency\nGps", "Select", "Exit");
	}
	else if(pData[playerid][pGpsIns] > 0 && pData[playerid][pTwtIns] > 0 && pData[playerid][pAonaIns] > 0)
	{
		ShowPlayerDialog(playerid, DIALOG_PHONE, DIALOG_STYLE_LIST, "Phone", "MyTax\nInvoice\nContact\nMBanking\nApp Store\nTwitter\nGps\nAds of New Agency", "Select", "Exit");
	}
	return 1;
}


function OnPlayerUseItem(playerid, itemid, name[])
{
	if(!strcmp(name, "Snack"))
	{
        pData[playerid][pHunger] += 9;
		Inventory_Remove(playerid, "Snack", 1);
		ApplyAnimation(playerid, "FOOD", "EAT_Burger", 4.1, 0, 0, 0, 0, 0, 1);
        SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil snack di tas dan memakannya", ReturnName(playerid));
	}
	else if(!strcmp(name, "Fried Chicken"))
	{
        pData[playerid][pHunger] += 11;
		Inventory_Remove(playerid, "Fried Chicken", 1);
		ApplyAnimation(playerid, "FOOD", "EAT_Chicken", 4.1, 0, 0, 0, 0, 0, 1);
        SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil Fried Chicken di tas dan memakannya", ReturnName(playerid));
	}
	else if(!strcmp(name, "Pizza Stack"))
	{
        pData[playerid][pHunger] += 13;
		Inventory_Remove(playerid, "Pizza Stack", 1);
		ApplyAnimation(playerid, "FOOD", "EAT_Pizza", 4.1, 0, 0, 0, 0, 0, 1);
        SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil Pizza Stack di tas dan memakannya", ReturnName(playerid));
	}
	else if(!strcmp(name, "Patty Burger"))
	{
        pData[playerid][pHunger] += 15;
		Inventory_Remove(playerid, "Patty Burger", 1);
		ApplyAnimation(playerid, "FOOD", "EAT_Burger", 4.1, 0, 0, 0, 0, 0, 1);
        SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil Patty Burger di tas dan memakannya", ReturnName(playerid));
	}
	else if(!strcmp(name, "Water"))
	{
        pData[playerid][pEnergy] += 10;
		Inventory_Remove(playerid, "Water", 1);
		ApplyAnimation(playerid, "VENDING", "VEND_DRINK2_P", 4.1, 0, 0, 0, 0, 0, 1);
        SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil mineral di tas dan meminumnya", ReturnName(playerid));
	}
	else if(!strcmp(name, "Sprunk"))
	{
        pData[playerid][pEnergy] += 8;
		Inventory_Remove(playerid, "Sprunk", 1);
		ApplyAnimation(playerid, "VENDING", "VEND_DRINK2_P", 4.1, 0, 0, 0, 0, 0, 1);
        SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil Sprunk di tas dan meminumnya", ReturnName(playerid));
	}
	else if(!strcmp(name, "Milk"))
	{
        pData[playerid][pEnergy] += 26;
		Inventory_Remove(playerid, "Milk", 1);
		ApplyAnimation(playerid, "VENDING", "VEND_DRINK2_P", 4.1, 0, 0, 0, 0, 0, 1);
        SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil milk di tas dan meminumnya", ReturnName(playerid));
	}
	else if(!strcmp(name, "Big Burger"))
	{
        pData[playerid][pHunger] += 27;
		Inventory_Remove(playerid, "Big Burger", 1);
		ApplyAnimation(playerid, "FOOD", "EAT_Burger", 4.1, 0, 0, 0, 0, 0, 1);
        SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil Big Burger di tas dan memakannya", ReturnName(playerid));
	}
	else if(!strcmp(name, "Steak"))
	{
        pData[playerid][pHunger] += 31;
		Inventory_Remove(playerid, "Steak", 1);
		ApplyAnimation(playerid, "FOOD", "EAT_Burger", 4.1, 0, 0, 0, 0, 0, 1);
        SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil Stack di tas dan memakannya", ReturnName(playerid));
	}
	else if(!strcmp(name, "Roti"))
	{
        pData[playerid][pHunger] += 24;
		Inventory_Remove(playerid, "Roti", 1);
		ApplyAnimation(playerid, "FOOD", "EAT_Burger", 4.1, 0, 0, 0, 0, 0, 1);
        SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil Roti di tas dan memakannya", ReturnName(playerid));
	}
	else if(!strcmp(name, "Phone"))
	{
		Phone_ShowMenu(playerid);
	}
	else if(!strcmp(name, "GPS"))
	{
		return ShowNotifError(playerid, "Tidak bisa digunakan", 10000);
	}
	else if(!strcmp(name, "Medkit"))
	{
		new Float:darahh;
		/*if(pData[playerid][pFirstAid])
			return Error(playerid, "You already using a Medkit");*/

		if (ReturnHealth(playerid) > 99)
		    return Error(playerid, "Anda tidak perlu menggunakan medkit sekarang.");

	    GetPlayerHealth(playerid, darahh);
	    SetPlayerHealthEx(playerid, darahh+50);
	    Inventory_Remove(playerid, "Medkit", 1);

	    SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s membuka kotak P3K dan menggunakannya.", ReturnName(playerid));
	}
	else if(!strcmp(name, "Fuel Can"))
	{
		if(IsPlayerInAnyVehicle(playerid))
			return Error(playerid, "Anda harus berada diluar kendaraan!");

		if(pData[playerid][pActivityTime] > 5) return Error(playerid, "Anda masih memiliki activity progress!");

		new vehicleid = GetNearestVehicleToPlayer(playerid, 3.5, false);
		if(IsValidVehicle(vehicleid))
		{
			new fuel = GetVehicleFuel(vehicleid);
			
			if(GetEngineStatus(vehicleid))
				return Error(playerid, "Turn off vehicle engine.");
			
			if(fuel >= 100)
				return Error(playerid, "This vehicle gas is full.");
			
			if(!IsEngineVehicle(vehicleid))
				return Error(playerid, "This vehicle can't be refull.");

			if(!GetHoodStatus(vehicleid))
				return Error(playerid, "The hood must be opened before refull the vehicle.");

			Inventory_Remove(playerid, "Fuel Can", 1);
			Info(playerid, "Don't move from your position or you will failed to refulling this vehicle.");
			ApplyAnimation(playerid, "BD_FIRE", "wash_up", 4.1, 0, 0, 0, 0, 0, 1);
			pData[playerid][pActivity] = SetTimerEx("RefullCar", 1000, true, "id", playerid, vehicleid);
			PlayerTextDrawSetString(playerid, ActiveTD[playerid], "Refulling...");
			PlayerTextDrawShow(playerid, ActiveTD[playerid]);
			ShowPlayerProgressBar(playerid, pData[playerid][activitybar]);
			SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s menggisi bensin kendaraan dengan menggunakan kedua tangan.", ReturnName(playerid));
		}

	}
	else if(!strcmp(name, "Component"))
	{
		return Error(playerid, "Tidak bisa digunakan");
	}
	else if(!strcmp(name, "Antidepressant"))
	{
		if(pData[playerid][pStress] < 20.0)
			return Error(playerid, "Stress terlalu rendah. Gunakan Medicine.");
		if(pData[playerid][pStress] >= 100.0)
			return Error(playerid, "Stress kamu sudah berada di 100%.");

		pData[playerid][pStress] += 30.0;
		if(pData[playerid][pStress] > 100.0)
			pData[playerid][pStress] = 100.0;

		Inventory_Remove(playerid, "Antidepressant", 1);
		ApplyAnimation(playerid, "VENDING", "VEND_DRINK2_P", 4.1, 0, 0, 0, 0, 0, 1);
		Info(playerid, "Antidepressant digunakan. Stress bertambah 30 poin.");
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE,
			"* %s menggunakan Antidepressant.", ReturnName(playerid));
	}
	else if(!strcmp(name, "Medicine"))
	{
                if(pData[playerid][pSick] != 1 &&
                   pData[playerid][pStressCritical] != 1 &&
                   pData[playerid][pStress] > 20.0)
                    return ShowNotifError(playerid, "Kamu tidak sedang sakit atau membutuhkan Medicine.", 4000);

		pData[playerid][pSick] = 0;
		pData[playerid][pSickTime] = 0;
		pData[playerid][pStress] = 30.0;
		pData[playerid][pStressCritical] = 2;
		pData[playerid][pStressDamageTime] = 0;
		pData[playerid][pStressDamageNotify] = 0;
		SetPlayerDrunkLevel(playerid, 0);
            PlayerTextDrawHide(playerid, StressEffectTD[playerid]);
		Inventory_Remove(playerid, "Medicine", 1);
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil medicine dan langsung menggunakannya", ReturnName(playerid));

		ApplyAnimation(playerid,"SMOKING","M_smkstnd_loop",2.1,0,0,0,0,0);
	}
	else if(!strcmp(name, "Bandage"))
	{
		SendNearbyMessage(playerid, 20.0, COLOR_PURPLE, "* %s membalut luka menggunakan perban", ReturnName(playerid));
		SetPlayerSpecialAction(playerid, SPECIAL_ACTION_CARRY);
		SetPlayerAttachedObject(playerid, 9, 11738, 5, 0.105, 0.086, 0.22, -80.3, 3.3, 28.7, 0.35, 0.35, 0.35);

		pData[playerid][pTimebandage] = SetTimerEx("pakebandage", 1000, true, "i", playerid);
		Showbar(playerid, 5, "USE BANDAGE", "pakebandage");
	}
	else if(!strcmp(name, "Marijuana"))
	{
		new Float:health;
		GetPlayerHealth(playerid, health);
		if(health+25 > 95)
		{
			Error(playerid, "Over dosis!");
			TextDrawShowForPlayer(playerid, Text:RedScreen);
			SetTimerEx("ShowRedScreen", 1000, 0, "d", playerid);
			if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
			{
				ApplyAnimation(playerid, "PED", "WALK_DRUNK", 4.1, 1, 1, 1, 1, 1, 1);
			}
			SetPlayerHealthEx(playerid, 95);
			return 1;
		}

		Inventory_Remove(playerid, "Marijuana", 1);
		pData[playerid][pUseDrug]++;
		SetPlayerHealthEx(playerid, health+25);
		SetPlayerDrunkLevel(playerid, 4000);
		ApplyAnimation(playerid,"SMOKING","M_smkstnd_loop",2.1,0,0,0,0,0);
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil 1g marijuana dan langsung menghisapnya", ReturnName(playerid));
	}
	else if(!strcmp(name, "Cocaine"))
	{
		new Float:armor;
		GetPlayerArmour(playerid, armor);
		if(armor+25 > 95)
		{
			Error(playerid, "Over dosis!");
			TextDrawShowForPlayer(playerid, Text:RedScreen);
			SetTimerEx("ShowRedScreen", 1000, 0, "d", playerid);
			if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
			{
				ApplyAnimation(playerid, "PED", "WALK_DRUNK", 4.1, 1, 1, 1, 1, 1, 1);
			}
			SetPlayerArmourEx(playerid, 95);
			return 1;
		}

		Inventory_Remove(playerid, "Cocaine", 1);
		pData[playerid][pUseDrug]++;
		SetPlayerArmourEx(playerid, armor+20);
		SetPlayerDrunkLevel(playerid, 4000);
		ApplyAnimation(playerid,"SMOKING","M_smkstnd_loop",2.1,0,0,0,0,0);
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil 1g cocaine dan langsung menghisapnya", ReturnName(playerid));
	}
	else if(!strcmp(name, "Meth"))
	{
		new Float:armor, Float:health;
		GetPlayerArmour(playerid, armor);
		GetPlayerHealth(playerid, health);
		if(armor+25 > 95)
		{
			Error(playerid, "Over dosis!");
			TextDrawShowForPlayer(playerid, Text:RedScreen);
			SetTimerEx("ShowRedScreen", 1000, 0, "d", playerid);
			if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
			{
				ApplyAnimation(playerid, "PED", "WALK_DRUNK", 4.1, 1, 1, 1, 1, 1, 1);
			}
			SetPlayerArmourEx(playerid, 95);
		}
		else if(health+25 > 95)
		{
			Error(playerid, "Over dosis!");
			TextDrawShowForPlayer(playerid, Text:RedScreen);
			SetTimerEx("ShowRedScreen", 1000, 0, "d", playerid);
			if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
			{
				ApplyAnimation(playerid, "PED", "WALK_DRUNK", 4.1, 1, 1, 1, 1, 1, 1);
			}
			SetPlayerHealthEx(playerid, 95);
			return 1;
		}

		Inventory_Remove(playerid, "Meth", 1);
		pData[playerid][pUseDrug]++;
		SetPlayerArmourEx(playerid, armor+20);
		SetPlayerHealthEx(playerid, health+20);
		SetPlayerDrunkLevel(playerid, 4000);
		ApplyAnimation(playerid,"SMOKING","M_smkstnd_loop",2.1,0,0,0,0,0);
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil 1g meth dan langsung menghisapnya", ReturnName(playerid));
	}
	else if(!strcmp(name, "Clip Pistol"))
	{
		if(GetPlayerWeapon(playerid) == 0)
		return Error(playerid, "Kamu harus memegang senjata api");

		new weaponid = GetPlayerWeapon(playerid), ammo = GetPlayerAmmo(playerid);

		if(weaponid < 22 || weaponid > 32)
			return Error(playerid, "this weapon does not support to use clip");

		if(weaponid >= 22 && weaponid <= 24) //PISTOL
		{
			if(weaponid == 22 || weaponid == 23)
			{
				GivePlayerWeaponEx(playerid, weaponid, ammo+50);
			}
			else
			{
				GivePlayerWeaponEx(playerid, weaponid, ammo+34);
			}
			pData[playerid][pAmmoPistol] -= 1;
			Inventory_Remove(playerid, "Clip Pistol", 1);
			Info(playerid, "Succes reloaded ammo weapon %s with Pistol Clip", ReturnWeaponName(weaponid));
			ApplyAnimation(playerid, "PYTHON", "python_reload", 4.1, 0, 0, 0, 0, 0);
		}
	}
	else if(!strcmp(name, "Clip Rifle"))
	{
		if(GetPlayerWeapon(playerid) == 0)
		return Error(playerid, "Kamu harus memegang senjata api");

		new weaponid = GetPlayerWeapon(playerid), ammo = GetPlayerAmmo(playerid);

		if(weaponid < 28 || weaponid > 32)
			return Error(playerid, "this weapon does not support to use clip");

		if(weaponid >= 28 && weaponid <= 32) //Rifle
		{
			Inventory_Remove(playerid, "Clip Rifle", 1);
			GivePlayerWeaponEx(playerid, weaponid, ammo+200);
			Info(playerid, "Succes reloaded ammo weapon %s with Rifle Clip", ReturnWeaponName(weaponid));
			ApplyAnimation(playerid, "RIFLE", "RIFLE_load", 4.1, 0, 0, 0, 0, 0);
		}
	}
	return 1;
}

CMD:inventory(playerid, params[])
{
    pData[playerid][pStorageSelect] = 0;
    OpenInventory(playerid);
    return 1;
}

CMD:setitem(playerid, params[])
{
	new
	    userid,
		item[32],
		amount;

	if (pData[playerid][pAdmin] < 6)
	    return Error(playerid, "You don't have permission to use this command.");

	if (sscanf(params, "uds[32]", userid, amount, item))
	    return SendSyntaxMessage(playerid, "/setitem [playerid/PartOfName] [amount] [item name]");

	for (new i = 0; i < sizeof(g_aInventoryItems); i ++) if (!strcmp(g_aInventoryItems[i][e_InventoryItem], item, true))
	{
        Inventory_Set(userid, g_aInventoryItems[i][e_InventoryItem], g_aInventoryItems[i][e_InventoryModel], amount);

		return Servers(playerid, "You have set %s's \"%s\" to %d.", ReturnName(userid), item, amount);
	}
	Error(playerid, "Invalid item name (use /itemlist for a list).");
	return 1;
}

CMD:itemlist(playerid, params[])
{
	new
	    string[1024];

	if (!strlen(string)) {
		for (new i = 0; i < sizeof(g_aInventoryItems); i ++) {
			format(string, sizeof(string), "%s%s\n", string, g_aInventoryItems[i][e_InventoryItem]);
		}
	}
	return ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_LIST, "List of Items", string, "Select", "Cancel");
}