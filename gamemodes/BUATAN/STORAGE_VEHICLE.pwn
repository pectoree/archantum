/*

	STORAGE VEHICLE 

*/

#include <YSI_Coding\y_hooks>

enum E_VEHICLE_STORAGE_DATA {
	vehInvIndex,
    vehInvName[32],
    vehInvModel,
    vehInvQuantity
};

new VehicleStorageData[MAX_PRIVATE_VEHICLE][MAX_VEHICLE_STORAGE][E_VEHICLE_STORAGE_DATA];
new VehicleItemSelection[MAX_PLAYERS][MAX_INVENTORY];

function VehicleInventoryLoaded(index)
{
    for (new i = 0; i != cache_num_rows(); i ++)
    {
	    for (new slot = 0; slot != MAX_VEHICLE_STORAGE; slot ++) if(!pvData[index][vehTrunkType][slot])
	    {
    	    pvData[index][vehTrunkType][slot]   	= e_TRUNK_INVENTORY;

	        cache_get_value_name(i, "itemName", VehicleStorageData[index][slot][vehInvName]);

	        cache_get_value_name_int(i, "itemID", VehicleStorageData[index][slot][vehInvIndex]);
	        cache_get_value_name_int(i, "itemModel", VehicleStorageData[index][slot][vehInvModel]);
	        cache_get_value_name_int(i, "itemQuantity", VehicleStorageData[index][slot][vehInvQuantity]);

	        break;
	    }
    }
    return 1;
}

function VehicleInventoryCreated(index, slot)
{
	VehicleStorageData[index][slot][vehInvIndex] = cache_insert_id();
	return 1;
}

Vehicle_ShowTrunk(playerid, vehicleid)
{
	new output[600],
		amounts[MAX_INVENTORY],
		string[256];

	format(output, sizeof(output), "Item\tAmmo/Quantity\tDurability\n");
	for(new i = 0; i != MAX_VEHICLE_STORAGE; i++)
	{
		switch(_:pvData[vehicleid][vehTrunkType][i])
		{
			case e_TRUNK_INVENTORY:
			{
				amounts[i] = VehicleStorageData[vehicleid][i][vehInvQuantity];
				strunpack(string, VehicleStorageData[vehicleid][i][vehInvName]);
				format(output, sizeof(output), "%s%s\t%d\t \n", output, string, amounts[i]);
			}
			default: format(output, sizeof(output), "%s{AFAFAF}Empty Slot\t \t \n", output);
		}
	}

	format(output, sizeof(output), "%sFish Storage\tLihat ikan\t \n", output);
	new title[80];
    format(title, sizeof(title), "Vehicle Trunk (%.2f/%.2f kg)",
        float(Vehicle_GetStoredItemWeight(vehicleid)) / 1000.0,
        float(Vehicle_GetStorageCapacity(vehicleid)) / 1000.0);
	ShowPlayerDialog(playerid, DIALOG_VSTORAGE, DIALOG_STYLE_TABLIST_HEADERS, title, output, "Select", "Close");
	return 1;
}

// Storage capacity is determined by the vehicle model. All values are grams.
stock Vehicle_GetStorageCapacity(index)
{
    new model = pvData[index][cModel];
    switch(model)
    {
        // Motorcycles and bicycles: 20 kg.
        case 448, 461, 462, 463, 468, 471, 481, 509, 510, 521, 522, 523, 581, 586: return 20000;
        // SUVs and off-road vehicles: 150 kg.
        case 400, 404, 470, 489, 490, 495, 500, 505, 579: return 150000;
        // Vans: 250 kg.
        case 413, 418, 440, 482, 498, 508: return 250000;
        // Pickups: 300 kg.
        case 422, 478, 543, 554: return 300000;
        // Heavy trucks: 1,000 kg.
        case 403, 407, 408, 414, 435, 443, 455, 456, 486, 514, 515, 528, 556, 557: return 1000000;
    }
    return 100000; // Standard cars: 100 kg.
}

stock Vehicle_GetStoredItemWeight(index)
{
    new total;
    for(new slot = 0; slot < MAX_VEHICLE_STORAGE; slot++)
    {
        if(pvData[index][vehTrunkType][slot] != e_TRUNK_INVENTORY) continue;
        new itemName[32];
        strunpack(itemName, VehicleStorageData[index][slot][vehInvName]);
        total += Inventory_GetItemWeight(itemName) * VehicleStorageData[index][slot][vehInvQuantity];
    }
    return total;
}

stock Vehicle_ShowInventoryItems(playerid)
{
    new output[2048], itemName[32], line[96], count;
    output[0] = EOS;

    for(new i = 0; i < MAX_INVENTORY; i++)
    {
        if(!InventoryData[playerid][i][invExists] || InventoryData[playerid][i][invQuantity] < 1)
            continue;

        strunpack(itemName, InventoryData[playerid][i][invItem]);
        format(line, sizeof(line), "%s (%d) - %dg/unit\n",
            itemName,
            InventoryData[playerid][i][invQuantity],
            Inventory_GetItemWeight(itemName));
        strcat(output, line, sizeof(output));
        VehicleItemSelection[playerid][count++] = i;
    }

    if(!count)
        return Error(playerid, "Inventory kamu tidak memiliki item untuk disimpan.");

    SetPVarInt(playerid, "VehicleItemSelectionCount", count);
    ShowPlayerDialog(playerid, DIALOG_VSTITEMS, DIALOG_STYLE_LIST, "Store Inventory Item", output, "Store", "Back");
    return 1;
}

Vehicle_AddItem(playerid, index, slot, items[], model, requestedQuantity = -1)
{
    // A Backpack has a separate bag ID and contents table. Vehicle trunk
    // rows cannot preserve that relationship, so keep it with the player.
    if(!strcmp(items, "Backpack", true) || !strcmp(items, "Tas", true))
        return Error(playerid, "Backpack tidak dapat disimpan di bagasi kendaraan.");

	if(index < 0 || index >= MAX_PRIVATE_VEHICLE || slot < 0 || slot >= MAX_VEHICLE_STORAGE)
		return Error(playerid, "Slot bagasi tidak valid.");

	if(pvData[index][cID] <= 0 || pvData[index][cVeh] == INVALID_VEHICLE_ID)
		return Error(playerid, "Data kendaraan tidak valid.");

	if(pvData[index][vehTrunkType][slot] != e_TRUNK_NOTHING)
		return Error(playerid, "Slot bagasi sudah terisi.");

	if(!PlayerHasItem(playerid, items))
	{
		ShowPlayerDialog(playerid, DIALOG_VSOPTIONS, DIALOG_STYLE_LIST, "Your item(s)", "Store Drugs\nStore Seeds\nStore Foods\nStore Items", "Select", "<<");
		return Error(playerid, "Kamu tidak memiliki item %s", items);
	}

	new availableQuantity = Inventory_Count(playerid, items);
	new quantity = (requestedQuantity < 1) ? availableQuantity : requestedQuantity;
	new nearest_vehicle = GetPVarInt(playerid, "CarStorage");

	if(quantity < 1 || quantity > availableQuantity)
		return Error(playerid, "Jumlah item tidak valid atau stok inventory tidak cukup.");

	if(Vehicle_Nearest(playerid) != nearest_vehicle)
		return Error(playerid, "Terlalu jauh dari posisi kendaraan yang kamu operasikan, gagal meletakkan item!"), SetTrunkStatus(pvData[nearest_vehicle][cVeh], false);

    new addedWeight = Inventory_GetItemWeight(items) * quantity;
    new currentStorageWeight = Vehicle_GetStoredItemWeight(index);
    new storageCapacity = Vehicle_GetStorageCapacity(index);
    if(currentStorageWeight + addedWeight > storageCapacity)
    {
        SetTrunkStatus(pvData[nearest_vehicle][cVeh], false);
        return Error(playerid, "Kapasitas bagasi penuh. Kurangi jumlah item yang disimpan.");
    }

    pvData[index][vehTrunkType][slot] = e_TRUNK_INVENTORY;

    format(VehicleStorageData[index][slot][vehInvName], 32, items);
    VehicleStorageData[index][slot][vehInvModel] = model; 
    VehicleStorageData[index][slot][vehInvQuantity] = quantity;

    new query[400];
    mysql_format(g_SQL, query, sizeof(query), "INSERT INTO `carstorage` (`itemVehicle`,`itemName`,`itemModel`,`itemQuantity`) VALUES('%d', '%s', '%d', '%d');", pvData[index][cID], items, model, quantity);
    mysql_tquery(g_SQL, query, "VehicleInventoryCreated", "dd", index, slot);

	SetTrunkStatus(pvData[nearest_vehicle][cVeh], false);
    Servers(playerid, "Sukses meletakkan %s kedalam bagasi!", items);

	Inventory_Remove(playerid, items, quantity);
	return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
	if(dialogid == DIALOG_VSTORAGE)
	{
		if(response)
		{
			new vehid = GetPVarInt(playerid, "CarStorageIndex"),
			nearest_vehicle = GetPVarInt(playerid, "CarStorage");

			if(!Vehicle_IsOwner(playerid, vehid)) {
				SetTrunkStatus(pvData[nearest_vehicle][cVeh], false);
				return Servers(playerid, "Hanya dapat melihat isi bagasi, tidak dapat mengoperasikan isi didalamnya!");
			}

            if(listitem == MAX_VEHICLE_STORAGE)
            {
                if(Vehicle_Nearest(playerid) != nearest_vehicle)
                    return Error(playerid, "Kamu terlalu jauh dari kendaraan.");
                return callcmd::unloadfish(playerid, "");
            }
            if(listitem >= MAX_VEHICLE_STORAGE)
                return Error(playerid, "Invalid list-item");

			SetPVarInt(playerid, "VehicleTrunkList", listitem);

			switch(_:pvData[vehid][vehTrunkType][listitem])
			{
				case e_TRUNK_INVENTORY:
				{
					if(!VehicleStorageData[vehid][listitem][vehInvModel])
						return Error(playerid, "Tidak ada item dilist ini!");

					if(Vehicle_Nearest(playerid) != nearest_vehicle)
						return Error(playerid, "Terlalu jauh dari posisi kendaraan yang kamu operasikan, gagal meletakkan item!"), SetTrunkStatus(pvData[nearest_vehicle][cVeh], false);

					if(Inventory_Add(playerid, VehicleStorageData[vehid][listitem][vehInvName], VehicleStorageData[vehid][listitem][vehInvModel], VehicleStorageData[vehid][listitem][vehInvQuantity]) == -1)
						return 1;

					mysql_tquery(g_SQL, sprintf("DELETE FROM `carstorage` WHERE `itemID`='%d';", VehicleStorageData[vehid][listitem][vehInvIndex]));

					SetTrunkStatus(pvData[nearest_vehicle][cVeh], false);

					Servers(playerid, "Sukses mengambil %s (%d) dari dalam bagasi!", VehicleStorageData[vehid][listitem][vehInvName], VehicleStorageData[vehid][listitem][vehInvQuantity]);

					pvData[vehid][vehTrunkType][listitem] = e_TRUNK_NOTHING;
					VehicleStorageData[vehid][listitem][vehInvName][0] = EOS;
					VehicleStorageData[vehid][listitem][vehInvIndex] = VehicleStorageData[vehid][listitem][vehInvModel] = VehicleStorageData[vehid][listitem][vehInvQuantity] = 0;
				}
				default: ShowPlayerDialog(playerid, DIALOG_VSOPTIONS, DIALOG_STYLE_LIST, "Your item(s)", "Store Drugs\nStore Seeds\nStore Foods", "Select", "<<");
			}
		}
		else SetTrunkStatus(pvData[GetPVarInt(playerid, "CarStorage")][cVeh], false);
		return 1;
	}
	if(dialogid == DIALOG_VSOPTIONS)
	{
		if(response)
		{

			switch(listitem)
			{
				case 0: ShowPlayerDialog(playerid, DIALOG_VSTDURGS, DIALOG_STYLE_LIST, "Select Drugs", "Marijuana\nCocaine\nMuriatic\nEphedrine\nMeth", "Store", "<<");
				case 1: ShowPlayerDialog(playerid, DIALOG_VSTSEEDS, DIALOG_STYLE_LIST, "Select Seeds", "Seeds", "Store", "<<");
				case 2: ShowPlayerDialog(playerid, DIALOG_VSTFOODS, DIALOG_STYLE_LIST, "Select Foods", "Snack\nBig Burger\nSteak\nMilk\nRoti\nWater", "Store", "<<");
				case 3: Vehicle_ShowInventoryItems(playerid);

			}
		}
		else callcmd::bagasi(playerid, "");

		return 1;
	}
	if(dialogid == DIALOG_VSTDURGS)
	{
		if(response)
		{
			new 
			slot = GetPVarInt(playerid, "VehicleTrunkList"),
			index = GetPVarInt(playerid, "CarStorageIndex");

			switch(listitem)
			{
				case 0: Vehicle_AddItem(playerid, index, slot, "Marijuana", 1580);
				case 1: Vehicle_AddItem(playerid, index, slot, "Cocaine", 1580);
				case 2: Vehicle_AddItem(playerid, index, slot, "Muriatic", 1580);
				case 3: Vehicle_AddItem(playerid, index, slot, "Ephedrine", 1580);
				case 4: Vehicle_AddItem(playerid, index, slot, "Meth", 1580);
			}
		}
		return 1;
	}
	if(dialogid == DIALOG_VSTSEEDS)
	{
		if(response)
		{
			new 
			slot = GetPVarInt(playerid, "VehicleTrunkList"),
			index = GetPVarInt(playerid, "CarStorageIndex");

			switch(listitem)
			{
				case 0: Vehicle_AddItem(playerid, index, slot, "Seeds", 1578);
			}
		}
	}
	if(dialogid == DIALOG_VSTITEMS)
	{
		if(GetPVarInt(playerid, "VehiclePendingItemAmount"))
		{
			SetPVarInt(playerid, "VehiclePendingItemAmount", 0);
			if(!response) return 1;

			new amount = strval(inputtext);
			new inventorySlot = GetPVarInt(playerid, "VehiclePendingInventorySlot");
			if(inventorySlot < 0 || inventorySlot >= MAX_INVENTORY || !InventoryData[playerid][inventorySlot][invExists])
				return Error(playerid, "Item sudah tidak tersedia di inventory.");
			if(amount < 1 || amount > InventoryData[playerid][inventorySlot][invQuantity])
				return Error(playerid, "Jumlah harus sesuai stok item di inventory.");

			new itemName[32];
			strunpack(itemName, InventoryData[playerid][inventorySlot][invItem]);
			new slot = GetPVarInt(playerid, "VehicleTrunkList");
			new index = GetPVarInt(playerid, "CarStorageIndex");
			return Vehicle_AddItem(playerid, index, slot, itemName, InventoryData[playerid][inventorySlot][invModel], amount);
		}

		if(response)
		{
			new count = GetPVarInt(playerid, "VehicleItemSelectionCount");
			if(listitem < 0 || listitem >= count || listitem >= MAX_INVENTORY)
				return Error(playerid, "Pilihan item tidak valid.");

			new inventorySlot = VehicleItemSelection[playerid][listitem];
			if(inventorySlot < 0 || inventorySlot >= MAX_INVENTORY || !InventoryData[playerid][inventorySlot][invExists])
				return Error(playerid, "Item sudah tidak tersedia di inventory.");

			new itemName[32], prompt[128];
			strunpack(itemName, InventoryData[playerid][inventorySlot][invItem]);
			format(prompt, sizeof(prompt), "Masukkan jumlah %s (tersedia: %d):", itemName, InventoryData[playerid][inventorySlot][invQuantity]);
			SetPVarInt(playerid, "VehiclePendingInventorySlot", inventorySlot);
			SetPVarInt(playerid, "VehiclePendingItemAmount", 1);
			ShowPlayerDialog(playerid, DIALOG_VSTITEMS, DIALOG_STYLE_INPUT, "Jumlah Item Bagasi", prompt, "Simpan", "Batal");
		}
		return 1;
	}

	if(dialogid == DIALOG_VSTFOODS)
	{
		if(response)
		{
			new 
			slot = GetPVarInt(playerid, "VehicleTrunkList"),
			index = GetPVarInt(playerid, "CarStorageIndex");

			switch(listitem)
			{
				case 0: Vehicle_AddItem(playerid, index, slot, "Snack", 2768);
				case 1: Vehicle_AddItem(playerid, index, slot, "Big Burger", 2703);
				case 2: Vehicle_AddItem(playerid, index, slot, "Steak", 19882);
				case 3: Vehicle_AddItem(playerid, index, slot, "Milk", 19570);
				case 4: Vehicle_AddItem(playerid, index, slot, "Roti", 19579);
				case 5: Vehicle_AddItem(playerid, index, slot, "Water", 1484);
			}
		}
		return 1;
	}
	return 1;
}

CMD:bagasi(playerid, params[])
{
	new nearest_vehicle, vehicleid;

	if(pData[playerid][pInjured]) 
		return Error(playerid, "Keadaan terluka (injured) tidak dapat mengoperasikan perintah ini.");

	if(IsPlayerInAnyVehicle(playerid))
	{
		if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
			return Error(playerid, "~r~ERROR: ~w~Kemudikan kendaraan untuk mengoperasikan bagasi!.");

		if((vehicleid = GetPlayerVehicleID(playerid)) != INVALID_VEHICLE_ID)
		{
			if(IsABike(vehicleid))
				return Error(playerid, "Kendaraan ini tidak memiliki bagasi!.");
		}
	}
	else
	{
		new index;

		if((nearest_vehicle = Vehicle_Nearest(playerid)) != -1)
		{
            index = nearest_vehicle;
			SetPVarInt(playerid, "CarStorage", nearest_vehicle);
			SetPVarInt(playerid, "CarStorageIndex", index);

			Vehicle_ShowTrunk(playerid, index);
			SetTrunkStatus(pvData[index][cVeh], true);
		}
		else Error(playerid, "Kamu tidak berada dekat dengan kendaraan lainnya!");
	}
	return 1;
}