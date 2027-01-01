
#define MAX_INVENTORY 35
#define MAX_INVENTORY_BASE 30
#define MAX_BACKPACK_SLOTS 5

enum inventoryData
{
	invExists,
	invID,
	invItem[32 char],
	invModel,
	invQuantity
};

new InventoryData[MAX_PLAYERS][MAX_INVENTORY][inventoryData];
new bool:InventoryTransferBusy[MAX_PLAYERS];
new InventoryDialogSelectedSlot[MAX_PLAYERS];

	
enum e_InventoryItems
{
	e_InventoryItem[32],
	e_InventoryModel
};


new const g_aInventoryItems[][e_InventoryItems] =
{
	{"Backpack", 3026},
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
	{"Bomb", 363},
	{"Seed", 1279},
	{"Potato", 760},
	{"Orange", 949},
	{"Wheat", 804}
};

stock Inventory_Clear(playerid)
{
	if(InventoryTransferBusy[playerid]) return 0;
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

stock Inventory_GetSlotCapacity(playerid)
{
    if(Inventory_GetItemID(playerid,"Backpack")!=-1 ||
        Inventory_GetItemID(playerid,"Tas")!=-1)
        return MAX_INVENTORY_BASE+MAX_BACKPACK_SLOTS;
    return MAX_INVENTORY_BASE;
}
stock Inventory_BackpackExtraSlotsUsed(playerid)
{
    for(new i=MAX_INVENTORY_BASE;i<MAX_INVENTORY;i++)
        if(InventoryData[playerid][i][invExists]) return 1;
    return 0;
}
stock Inventory_GetFreeID(playerid)
{
    new capacity=Inventory_GetSlotCapacity(playerid);
    if(Inventory_Items(playerid)>=capacity) return -1;
    for(new i;i<capacity;i++)
        if(!InventoryData[playerid][i][invExists]) return i;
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
	if(InventoryTransferBusy[playerid]) return 0;
	new
	    itemid = Inventory_GetItemID(playerid, item),
	    string[128];

	if(itemid == -1 || quantity < 1)
	    return 0;

	new currentQuantity = InventoryData[playerid][itemid][invQuantity];
	new addedWeight = Inventory_GetItemWeight(item) * (quantity - currentQuantity);
	if(addedWeight > 0 && Inventory_GetWeight(playerid) + addedWeight > 80000)
	    return Error(playerid, "Berat inventory melebihi kapasitas 80 kg.");

	format(string, sizeof(string), "UPDATE `inventory` SET `invQuantity` = %d WHERE `ID` = '%d' AND `invID` = '%d'", quantity, pData[playerid][pID], InventoryData[playerid][itemid][invID]);
	mysql_tquery(g_SQL, string);
	InventoryData[playerid][itemid][invQuantity] = quantity;
	return 1;
}

stock Inventory_Remove(playerid, item[], quantity = 1)
{
    if(InventoryTransferBusy[playerid]) return 0;

    new itemid = Inventory_GetItemID(playerid, item);
    if(quantity == 0 || quantity < -1 || itemid == -1)
        return 0;

    new currentQuantity = InventoryData[playerid][itemid][invQuantity];
    if(currentQuantity < 1)
        return 0;
    if((!strcmp(item,"Backpack",true)||!strcmp(item,"Tas",true)) &&
        (quantity==-1||quantity>=currentQuantity) &&
        Inventory_BackpackExtraSlotsUsed(playerid))
        return Error(playerid,"Kosongkan slot 31-35 sebelum melepas Backpack.");

    new query[192], inventoryId = InventoryData[playerid][itemid][invID];
    if(quantity == -1 || quantity >= currentQuantity)
    {
        InventoryData[playerid][itemid][invExists] = false;
        InventoryData[playerid][itemid][invModel] = 0;
        InventoryData[playerid][itemid][invQuantity] = 0;
        InventoryData[playerid][itemid][invID] = 0;
        strpack(InventoryData[playerid][itemid][invItem], "", 32 char);

        mysql_format(g_SQL, query, sizeof(query),
            "DELETE FROM `inventory` WHERE `ID`=%d AND `invID`=%d",
            pData[playerid][pID], inventoryId);
        mysql_tquery(g_SQL, query);
    }
    else
    {
        InventoryData[playerid][itemid][invQuantity] = currentQuantity - quantity;
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE `inventory` SET `invQuantity`=`invQuantity`-%d WHERE `ID`=%d AND `invID`=%d AND `invQuantity`>=%d",
            quantity, pData[playerid][pID], inventoryId, quantity);
        mysql_tquery(g_SQL, query);
    }
    return 1;
}

stock Medicine_Use(playerid, bool:allowLegacy = true)
{
    new bool:hasInventoryMedicine = (Inventory_Count(playerid, "Medicine") > 0);
    if(!hasInventoryMedicine && (!allowLegacy || pData[playerid][pMedicine] < 1))
        return ShowNotifStress(playerid, "Kamu tidak memiliki Medicine.", 6000);

    new bool:wasSick = (pData[playerid][pSick] == 1);
    new bool:stressEffect = (pData[playerid][pStress] > 80);
    if(!wasSick && !stressEffect)
        return ShowNotifStress(playerid, "Medicine hanya dapat digunakan saat sakit atau Stress di atas 80.", 6000);

    if(hasInventoryMedicine)
        Inventory_Remove(playerid, "Medicine", 1);
    else
        pData[playerid][pMedicine]--;

    if(wasSick)
    {
        pData[playerid][pSick] = 0;
        pData[playerid][pSickTime] = 0;
        if(pData[playerid][pHunger] < 10) pData[playerid][pHunger] = 10;
        if(pData[playerid][pEnergy] < 10) pData[playerid][pEnergy] = 10;
        pData[playerid][pHungerTime] = gettime();
        pData[playerid][pEnergyTime] = gettime();
    }

    if(stressEffect)
        Stress_SetValue(playerid, 70);

    PlayerTextDrawHide(playerid, HospitalSickIcon[playerid]);
    pData[playerid][pSickIconShown] = false;
    PlayerTextDrawHide(playerid, StressRedScreen[playerid]);
    ClearAnimations(playerid);
    StopLoopingAnim(playerid);
    SetPlayerDrunkLevel(playerid, 0);
    Sick_SaveState(playerid);
    UpdatePlayerData(playerid);

    if(wasSick && stressEffect)
        ShowNotifStress(playerid, "Medicine menyembuhkan sakit dan menurunkan Stress menjadi 70.", 6000);
    else if(wasSick)
        ShowNotifStress(playerid, "Medicine berhasil digunakan untuk menyembuhkan kondisi sakit.", 6000);
    else
        ShowNotifStress(playerid, "Medicine menurunkan Stress menjadi 70.", 6000);

    SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil medicine dan langsung menggunakannya", ReturnName(playerid));
    ApplyAnimation(playerid, "SMOKING", "M_smkstnd_loop", 2.1, 0, 0, 0, 0, 0);
    return 1;
}

// Strict registry validation for persistent general-item storage.
// Do not use Inventory_GetItemID here: that function only searches the
// player's current inventory and would reject valid items not carried yet.
stock Inventory_IsKnownItem(const item[])
{
    if(isnull(item)) return 0;
    // Accept legacy names until the Backpack migration has been applied.
    if(!strcmp(item, "Tas", true)) return 1;
    for(new i = 0; i < sizeof(g_aInventoryItems); i++)
    {
        if(!strcmp(item, g_aInventoryItems[i][e_InventoryItem], true))
            return 1;
    }
    return 0;
}

// Storage System Phase 1: centralized item weights in grams.
stock Inventory_GetItemWeight(item[])
{
    if(!strcmp(item, "Tas", true) || !strcmp(item, "Backpack", true)) return 1200;
    if(!strcmp(item, "GPS", true)) return 250;
    if(!strcmp(item, "Phone", true)) return 180;
    if(!strcmp(item, "Medkit", true)) return 1000;
    if(!strcmp(item, "Portable Radio", true)) return 350;
    if(!strcmp(item, "Mask", true)) return 150;
    if(!strcmp(item, "Snack", true)) return 150;
    if(!strcmp(item, "Water", true) || !strcmp(item, "Sprunk", true)) return 600;
    if(!strcmp(item, "Rolling Paper", true)) return 5;
    if(!strcmp(item, "Rolled Weed", true)) return 10;
    if(!strcmp(item, "Weed", true)) return 1;
    if(!strcmp(item, "Component", true)) return 100;
    if(!strcmp(item, "Weed Seed", true)) return 2;
    if(!strcmp(item, "9mm Luger", true)) return 12;
    if(!strcmp(item, "12 Gauge", true)) return 45;
    if(!strcmp(item, "9mm Silenced Schematic", true) || !strcmp(item, "Shotgun Schematic", true)) return 50;
    if(!strcmp(item, "9mm Silenced Material", true) || !strcmp(item, "Shotgun Material", true)) return 250;
    if(!strcmp(item, "Fuel Can", true)) return 1200;
    if(!strcmp(item, "Fish Rod", true)) return 1800;
    if(!strcmp(item, "Bait", true)) return 20;
    if(!strcmp(item, "Fried Chicken", true)) return 350;
    if(!strcmp(item, "Pizza Stack", true)) return 500;
    if(!strcmp(item, "Patty Burger", true)) return 300;
    if(!strcmp(item, "Boombox", true)) return 2500;
    if(!strcmp(item, "Medicine", true) || !strcmp(item, "Antidepressant", true)) return 20;
    if(!strcmp(item, "Marijuana", true) || !strcmp(item, "Cocaine", true) || !strcmp(item, "Muriatic", true) || !strcmp(item, "Ephedrine", true) || !strcmp(item, "Meth", true)) return 1;
    if(!strcmp(item, "Daging", true) || !strcmp(item, "Daging Sapi Mentah", true)) return 500;
    if(!strcmp(item, "Susu", true) || !strcmp(item, "Milk", true)) return 1000;
    if(!strcmp(item, "Susu Olah", true)) return 500;
    if(!strcmp(item, "Ikan", true)) return 1000;
    if(!strcmp(item, "Potongan Daging Sapi", true)) return 250;
    if(!strcmp(item, "Kemasan Daging Sapi", true)) return 600;
    if(!strcmp(item, "Big Burger", true)) return 400;
    if(!strcmp(item, "Steak", true)) return 450;
    if(!strcmp(item, "Roti", true)) return 250;
    if(!strcmp(item, "Bandage", true)) return 50;
    if(!strcmp(item, "Clip Pistol", true)) return 180;
    if(!strcmp(item, "Clip Rifle", true)) return 450;
    if(!strcmp(item, "Bomb", true)) return 1500;
    if(!strcmp(item, "Seed", true)) return 2;
    // Harvest quantities are stored in kilograms: one unit weighs one kilogram.
    if(!strcmp(item, "Potato", true) || !strcmp(item, "Orange", true) || !strcmp(item, "Wheat", true)) return 1000;
    return 1;
}
#define MAX_INVENTORY_DROPS (500)

enum E_INVENTORY_DROP
{
    bool:dropExists,
    dropName[32],
    dropModel,
    dropQuantity,
    Float:dropX,
    Float:dropY,
    Float:dropZ,
    dropWorld,
    dropInterior,
    STREAMER_TAG_OBJECT:dropObject,
    STREAMER_TAG_3D_TEXT_LABEL:dropLabel
}
new InventoryDropData[MAX_INVENTORY_DROPS][E_INVENTORY_DROP];

stock Inventory_GetRegistryIndex(const item[])
{
    if(!strcmp(item, "Tas", true)) return Inventory_GetRegistryIndex("Backpack");
    for(new i = 0; i < sizeof(g_aInventoryItems); i++)
    {
        if(!strcmp(item, g_aInventoryItems[i][e_InventoryItem], true))
            return i;
    }
    return -1;
}

// Resolve the inventory registry from its stable zero-based ID or display name.
stock Inventory_ResolveRegistryItem(const input[],itemName[],itemSize,&modelid,&itemid)
{
    itemid=-1;
    modelid=0;
    if(isnull(input)) return 0;
    if(IsNumeric(input))
    {
        itemid=strval(input);
        if(itemid<0||itemid>=sizeof(g_aInventoryItems)) return 0;
    }
    else
    {
        itemid=Inventory_GetRegistryIndex(input);
        if(itemid<0) return 0;
    }
    format(itemName,itemSize,"%s",g_aInventoryItems[itemid][e_InventoryItem]);
    modelid=g_aInventoryItems[itemid][e_InventoryModel];
    return 1;
}

stock Inventory_DropItem(playerid, inventorySlot, quantityToDrop)
{
    if(!IsPlayerConnected(playerid)) return 0;
    if(inventorySlot < 0 || inventorySlot >= MAX_INVENTORY ||
        !InventoryData[playerid][inventorySlot][invExists])
        return Error(playerid, "Slot inventory tidak valid.");
    if(InventoryTransferBusy[playerid])
        return Error(playerid, "Inventory sedang diproses transaksi lain.");
    // Accept -1 as an explicit Drop All request; normalize it before validation.
    if(quantityToDrop == -1)
        quantityToDrop = InventoryData[playerid][inventorySlot][invQuantity];
    if(quantityToDrop < 1 || quantityToDrop > InventoryData[playerid][inventorySlot][invQuantity])
        return Error(playerid, "Jumlah item yang dijatuhkan tidak valid.");

    new itemName[32];
    strunpack(itemName, InventoryData[playerid][inventorySlot][invItem]);

    // A Backpack is dropped as a persistent bag object with its own storage.
    if(!strcmp(itemName, "Tas", true) || !strcmp(itemName, "Backpack", true))
    {
        if(quantityToDrop != 1)
            return Error(playerid, "Backpack hanya dapat dijatuhkan sebagai satu objek.");
        return Backpack_DropCarriedBag(playerid);
    }

    new registryIndex = Inventory_GetRegistryIndex(itemName);
    if(registryIndex == -1) return Error(playerid, "Item tidak terdaftar untuk dijatuhkan.");

    new dropSlot = -1;
    for(new i = 0; i < MAX_INVENTORY_DROPS; i++)
    {
        if(!InventoryDropData[i][dropExists])
        {
            dropSlot = i;
            break;
        }
    }
    if(dropSlot == -1)
        return Error(playerid, "Tempat item dunia sedang penuh. Coba lagi nanti.");

    new Float:x, Float:y, Float:z, Float:angle;
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, angle);
    x += 0.65 * floatsin(-angle, degrees);
    y += 0.65 * floatcos(-angle, degrees);
    z -= 0.96;

    new world = GetPlayerVirtualWorld(playerid);
    new interior = GetPlayerInterior(playerid);
    new STREAMER_TAG_OBJECT:objectid = CreateDynamicObject(
        g_aInventoryItems[registryIndex][e_InventoryModel],
        x, y, z, 0.0, 0.0, angle, world, interior
    );
    if(objectid == STREAMER_TAG_OBJECT:INVALID_STREAMER_ID)
        return Error(playerid, "Objek item dunia gagal dibuat.");

    new label[96];
    format(label, sizeof(label), "%s x%d", itemName, quantityToDrop);
    new STREAMER_TAG_3D_TEXT_LABEL:labelid = CreateDynamic3DTextLabel(
        label, COLOR_YELLOW, x, y, z + 0.35, 8.0,
        INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1, world, interior
    );

    InventoryDropData[dropSlot][dropExists] = true;
    format(InventoryDropData[dropSlot][dropName], 32, "%s", itemName);
    InventoryDropData[dropSlot][dropModel] = g_aInventoryItems[registryIndex][e_InventoryModel];
    InventoryDropData[dropSlot][dropQuantity] = quantityToDrop;
    InventoryDropData[dropSlot][dropX] = x;
    InventoryDropData[dropSlot][dropY] = y;
    InventoryDropData[dropSlot][dropZ] = z;
    InventoryDropData[dropSlot][dropWorld] = world;
    InventoryDropData[dropSlot][dropInterior] = interior;
    InventoryDropData[dropSlot][dropObject] = objectid;
    InventoryDropData[dropSlot][dropLabel] = labelid;

    if(quantityToDrop == InventoryData[playerid][inventorySlot][invQuantity])
    {
        if(!Inventory_Remove(playerid, itemName, -1))
        {
            DestroyDynamicObject(objectid);
            DestroyDynamic3DTextLabel(labelid);
            InventoryDropData[dropSlot][dropExists] = false;
            return Error(playerid, "Item gagal dikeluarkan dari inventory.");
        }
    }
    else if(!Inventory_Remove(playerid, itemName, quantityToDrop))
    {
        DestroyDynamicObject(objectid);
        DestroyDynamic3DTextLabel(labelid);
        InventoryDropData[dropSlot][dropExists] = false;
        return Error(playerid, "Item gagal dikeluarkan dari inventory.");
    }

    SendClientMessageEx(playerid, COLOR_GREEN,
        "Kamu menjatuhkan %s x%d. Jongkok lalu tekan tombol interaksi untuk mengambilnya.",
        itemName, quantityToDrop);
    return 1;
}

stock Inventory_TryPickupNearbyDrop(playerid)
{
    if(!IsPlayerConnected(playerid) || GetPlayerState(playerid) != PLAYER_STATE_ONFOOT)
        return 0;

    new nearest = -1;
    new Float:bestDistance = 1.6;
    for(new i = 0; i < MAX_INVENTORY_DROPS; i++)
    {
        if(!InventoryDropData[i][dropExists] ||
            InventoryDropData[i][dropWorld] != GetPlayerVirtualWorld(playerid) ||
            InventoryDropData[i][dropInterior] != GetPlayerInterior(playerid))
            continue;

        new Float:distance = GetPlayerDistanceFromPoint(
            playerid,
            InventoryDropData[i][dropX],
            InventoryDropData[i][dropY],
            InventoryDropData[i][dropZ]
        );
        if(distance <= bestDistance)
        {
            bestDistance = distance;
            nearest = i;
        }
    }
    if(nearest == -1) return 0;

    new itemName[32], quantity = InventoryDropData[nearest][dropQuantity];
    format(itemName, sizeof(itemName), "%s", InventoryDropData[nearest][dropName]);

    if(!Inventory_CanAddItem(playerid, itemName, quantity))
    {
        Error(playerid, "Inventory tidak cukup slot atau berat untuk mengambil item.");
        return 1;
    }

    if(Inventory_Add(playerid, itemName, InventoryDropData[nearest][dropModel], quantity) == -1)
    {
        Error(playerid, "Item gagal dimasukkan ke inventory. Item tetap berada di dunia.");
        return 1;
    }

    if(IsValidDynamicObject(InventoryDropData[nearest][dropObject]))
        DestroyDynamicObject(InventoryDropData[nearest][dropObject]);
    if(IsValidDynamic3DTextLabel(InventoryDropData[nearest][dropLabel]))
        DestroyDynamic3DTextLabel(InventoryDropData[nearest][dropLabel]);

    InventoryDropData[nearest][dropExists] = false;
    InventoryDropData[nearest][dropName][0] = EOS;
    InventoryDropData[nearest][dropQuantity] = 0;
    InventoryDropData[nearest][dropObject] = STREAMER_TAG_OBJECT:INVALID_STREAMER_ID;
    InventoryDropData[nearest][dropLabel] = STREAMER_TAG_3D_TEXT_LABEL:INVALID_STREAMER_ID;

    Info(playerid, "Kamu mengambil %s x%d ke inventory.", itemName, quantity);
    return 1;
}

CMD:takeitem(playerid, params[])
{
    if(!isnull(params))
        return Usage(playerid, "/takeitem");
    if(pData[playerid][pInjured])
        return Error(playerid, "Kondisi injured tidak dapat mengambil item.");
    if(Inventory_TryPickupNearbyDrop(playerid))
        return 1;
    return Error(playerid, "Tidak ada item jatuh di dekatmu.");
}

stock Inventory_GetWeight(playerid)
{
    new total = pData[playerid][pMoney] / 100;
    for(new i = 0; i < MAX_INVENTORY; i++)
    {
        if(!InventoryData[playerid][i][invExists]) continue;
        new name[32];
        strunpack(name, InventoryData[playerid][i][invItem]);
        total += Inventory_GetItemWeight(name) * InventoryData[playerid][i][invQuantity];
    }
    return total;
}
stock Inventory_CanAddWeight(playerid, item[], quantity)
{
    if(quantity < 1) return 0;
    return (Inventory_GetWeight(playerid) + (Inventory_GetItemWeight(item) * quantity) <= 80000);
}

stock Inventory_CanAddItem(playerid, item[], quantity)
{
    if(quantity < 1 || !Inventory_IsKnownItem(item)) return 0;
    if(!Inventory_CanAddWeight(playerid, item, quantity)) return 0;
    if(Inventory_GetItemID(playerid, item) == -1 && Inventory_GetFreeID(playerid) == -1) return 0;
    return 1;
}
stock Inventory_ShowMaxItems(playerid)
{
    // 49+ item rows with tab-separated labels; keep sufficient room for all.
    new dialog[8192], line[128];
    format(dialog, sizeof(dialog), "Item\tBerat/unit (gram)\n");
    for(new i = 0; i < sizeof(g_aInventoryItems); i++)
    {
        format(line, sizeof(line), "%s\t%d g\n", g_aInventoryItems[i][e_InventoryItem], Inventory_GetItemWeight(g_aInventoryItems[i][e_InventoryItem]));
        strcat(dialog, line);
    }
    ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS, "Daftar Berat Item", dialog, "Tutup", "");
    return 1;
}

stock Inventory_Add(playerid, item[], model, quantity = 1)
{
	if(InventoryTransferBusy[playerid]) return -1;
	new
		itemid = Inventory_GetItemID(playerid, item),
		string[128];

	if(quantity < 1)
	{
		Error(playerid, "Jumlah item tidak valid.");
		return -1;
	}

    // A Backpack is an individual owned object, not a stackable commodity.
    if(!strcmp(item, "Backpack", true) || !strcmp(item, "Tas", true))
    {
        if(quantity != 1 || itemid != -1 || Inventory_Count(playerid, "Backpack") > 0 || Inventory_Count(playerid, "Tas") > 0)
        {
            Error(playerid, "Kamu hanya dapat membawa satu Backpack dalam inventory.");
            return -1;
        }
    }

	// Reject names outside the canonical item registry. Unknown names must
	// never enter persistent inventory with the fallback one-gram weight.
	if(!Inventory_IsKnownItem(item))
	{
		Error(playerid, "Item tidak terdaftar dalam sistem inventory.");
		return -1;
	}

	if(!Inventory_CanAddWeight(playerid, item, quantity))
	{
		Error(playerid, "Berat inventory melebihi kapasitas 80 kg.");
		return -1;
	}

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
    new name[32];
    strunpack(name, InventoryData[playerid][itemid][invItem]);
    if(!strcmp(name, "Backpack", true) || !strcmp(name, "Tas", true))
        Backpack_OnInventoryCreated(playerid, itemid);
	return 1;
}

function ShowInventory(playerid, targetid)
{
    if (!IsPlayerConnected(playerid))
	    return 0;

	new
	    items[MAX_INVENTORY],
		amounts[MAX_INVENTORY],
		str[2048],
		string[352],
		count = 0;

	format(str, sizeof(str), "Name\tAmount\n");
	format(str, sizeof(str), "%s\nMoney\t$%s", str, pData[targetid][pMoney]);
    forex(i, Inventory_GetSlotCapacity(targetid))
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
    if(!IsPlayerConnected(playerid))
        return 0;

    new unitWeight, totalWeight, currentWeight;
    new str[4096], itemName[64], title[96];

    format(str, sizeof(str), "Nama\tJumlah\tBerat/unit\tTotal gram\n");
    for(new i = 0; i < Inventory_GetSlotCapacity(playerid); i++)
    {
        if(!InventoryData[playerid][i][invExists])
        {
            strcat(str, "{AFAFAF}Slot Kosong\t-\t-\t-\n");
            continue;
        }

        strunpack(itemName, InventoryData[playerid][i][invItem]);
        unitWeight = Inventory_GetItemWeight(itemName);
        totalWeight = unitWeight * InventoryData[playerid][i][invQuantity];
        format(str, sizeof(str), "%s{FFFFFF}%s\t%d\t%d g\t%d g\n",
            str, itemName, InventoryData[playerid][i][invQuantity], unitWeight, totalWeight);
    }

    currentWeight = Inventory_GetWeight(playerid);
    format(title, sizeof(title), "Inventory (%.3f / 80.000 kg)",
        float(currentWeight) / 1000.0);
    ShowPlayerDialog(playerid, DIALOG_INVENTORY, DIALOG_STYLE_TABLIST_HEADERS,
        title, str, "Select", "Close");
    return 1;
}

function LoadPlayerItems(playerid)
{
	new name[128];
	new count = cache_num_rows();
	if(count > MAX_INVENTORY)
	{
		printf("[INVENTORY] Character %d has %d item rows; runtime capacity is %d. Remaining DB rows were not loaded.",
			pData[playerid][pID], count, MAX_INVENTORY);
		count = MAX_INVENTORY;
	}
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

function OnPlayerUseItem(playerid, itemid, name[])
{
    if(!strcmp(name, "Backpack", true) || !strcmp(name, "Tas", true))
        return Backpack_Open(playerid);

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
		callcmd::phone(playerid, "");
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
	else if(!strcmp(name, "Medicine"))
    {
        return Medicine_Use(playerid, false);
    }
    else if(!strcmp(name, "Antidepressant"))
	{
		if(pData[playerid][pStress] >= 80)
			return ShowNotifError(playerid, "Antidepressant tidak dapat digunakan saat Stress 80 atau lebih. Gunakan Medicine.", 7000);
		new newStress = pData[playerid][pStress] - 20;
		if(newStress < 0) newStress = 0;
		Stress_SetValue(playerid, newStress);
		Inventory_Remove(playerid, "Antidepressant", 1);
		ShowNotifError(playerid, "Antidepressant digunakan. Stress berkurang 20.", 6000);
		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil dan menggunakan Antidepressant.", ReturnName(playerid));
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
		pData[playerid][pHealthCertTime]=0;
		UpdatePlayerData(playerid);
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
		pData[playerid][pHealthCertTime]=0;
		UpdatePlayerData(playerid);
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
		pData[playerid][pHealthCertTime]=0;
		UpdatePlayerData(playerid);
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
    #pragma unused params
    pData[playerid][pStorageSelect] = 0;
    return InventoryUI_Open(playerid);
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

CMD:maxitems(playerid, params[])
{
    return Inventory_ShowMaxItems(playerid);
}

CMD:itemlist(playerid, params[])
{
    #pragma unused params
    new list[4096],line[96];
    format(list,sizeof(list),"ID\tITEM\tMODEL\n");
    for(new i;i<sizeof(g_aInventoryItems);i++)
    {
        format(line,sizeof(line),"%d\t%s\t%d\n",
            i,g_aInventoryItems[i][e_InventoryItem],g_aInventoryItems[i][e_InventoryModel]);
        strcat(list,line,sizeof(list));
    }
    return ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_TABLIST_HEADERS,
        "Inventory Item Registry",list,"Close","");
}