//Fishing System -2158.5342,649.9276,52.3672

stock Fish_IsOnBoat(playerid)
{
    if((GetPlayerState(playerid) == PLAYER_STATE_DRIVER || GetPlayerState(playerid) == PLAYER_STATE_PASSENGER) &&
        IsABoat(GetPlayerVehicleID(playerid)))
        return 1;

    new surfingVehicle = GetPlayerSurfingVehicleID(playerid);
    if(surfingVehicle != INVALID_VEHICLE_ID && IsValidVehicle(surfingVehicle) && IsABoat(surfingVehicle))
        return 1;
    return 0;
}

IsPlayerInWater(playerid)
{
    // Players standing on a boat deck must not be classified as swimming.
    if(Fish_IsOnBoat(playerid)) return 0;

	new Float:x,Float:y,Float:pz;
	GetPlayerPos(playerid,x,y,pz);
	if (
 	(IsPlayerInArea(playerid, 2032.1371, 1841.2656, 1703.1653, 1467.1099) && pz <= 9.0484) //lv piratenschiff
  	|| (IsPlayerInArea(playerid, 2109.0725, 2065.8232, 1962.5355, 10.8547) && pz <= 10.0792) //lv visage
  	|| (IsPlayerInArea(playerid, -492.5810, -1424.7122, 2836.8284, 2001.8235) && pz <= 41.06) //lv staucamm
  	|| (IsPlayerInArea(playerid, -2675.1492, -2762.1792, -413.3973, -514.3894) && pz <= 4.24) //sf südwesten kleiner teich
  	|| (IsPlayerInArea(playerid, -453.9256, -825.7167, -1869.9600, -2072.8215) && pz <= 5.72) //sf gammel teich
  	|| (IsPlayerInArea(playerid, 1281.0251, 1202.2368, -2346.7451, -2414.4492) && pz <= 9.3145) //ls neben dem airport
  	|| (IsPlayerInArea(playerid, 2012.6154, 1928.9028, -1178.6207, -1221.4043) && pz <= 18.45) //ls mitte teich
  	|| (IsPlayerInArea(playerid, 2326.4858, 2295.7471, -1400.2797, -1431.1266) && pz <= 22.615) //ls weiter südöstlich
  	|| (IsPlayerInArea(playerid, 2550.0454, 2513.7588, 1583.3751, 1553.0753) && pz <= 9.4171) //lv pool östlich
  	|| (IsPlayerInArea(playerid, 1102.3634, 1087.3705, -663.1653, -682.5446) && pz <= 112.45) //ls pool nordwestlich
  	|| (IsPlayerInArea(playerid, 1287.7906, 1270.4369, -801.3882, -810.0527) && pz <= 87.123) //pool bei maddog's haus oben
  	|| (pz < 1.5)
	)
	{
		return 1;
	}
	return 0;
}

new FishLuck = 10;
new FishRadarLastChange;

forward FishRadar_Update();
public FishRadar_Update()
{
    if(gettime() - FishRadarLastChange >= 7200)
    {
        FishLuck = RandomEx(10, 100);
        FishRadarLastChange = gettime();
        new notice[96];
        format(notice, sizeof(notice), "[FISH RADAR] Fish Luck berubah menjadi %d%%.", FishLuck);
        SendClientMessageToAll(COLOR_YELLOW, notice);
    }

    for(new playerid = 0; playerid < MAX_PLAYERS; playerid++)
    {
        if(!IsPlayerConnected(playerid) || FishRadarText[playerid] == PlayerText:INVALID_TEXT_DRAW)
            continue;

        new bool:show = FishRadarEnabled[playerid] && (IsPlayerInWater(playerid) || Fish_IsOnBoat(playerid));
        if(show)
        {
            new text[48];
            format(text, sizeof(text), "Fish Luck: %d%%", FishLuck);
            PlayerTextDrawSetString(playerid, FishRadarText[playerid], text);
            if(!FishRadarVisible[playerid])
            {
                PlayerTextDrawShow(playerid, FishRadarText[playerid]);
                FishRadarVisible[playerid] = true;
            }
        }
        else if(FishRadarVisible[playerid])
        {
            PlayerTextDrawHide(playerid, FishRadarText[playerid]);
            FishRadarVisible[playerid] = false;
        }
    }
    return 1;
}

hook OnGameModeInit()
{
    FishLuck = RandomEx(10, 100);
    FishRadarLastChange = gettime();
    SetTimer("FishRadar_Update", 1000, true);
    return 1;
}

hook OnPlayerConnect(playerid)
{
    FishRadarEnabled[playerid] = false;
    FishRadarVisible[playerid] = false;
    FishRadarText[playerid] = CreatePlayerTextDraw(playerid, 22.0, 316.0, "Fish Luck: 10%");
    PlayerTextDrawFont(playerid, FishRadarText[playerid], 1);
    PlayerTextDrawLetterSize(playerid, FishRadarText[playerid], 0.20, 1.0);
    PlayerTextDrawColor(playerid, FishRadarText[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid, FishRadarText[playerid], 1);
    PlayerTextDrawSetProportional(playerid, FishRadarText[playerid], 1);
    PlayerTextDrawHide(playerid, FishRadarText[playerid]);
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    if(FishRadarText[playerid] != PlayerText:INVALID_TEXT_DRAW)
        PlayerTextDrawDestroy(playerid, FishRadarText[playerid]);
    FishRadarText[playerid] = PlayerText:INVALID_TEXT_DRAW;
    FishRadarEnabled[playerid] = false;
    FishRadarVisible[playerid] = false;
    return 1;
}

IsPlayerInArea(playerid, Float:minx, Float:maxx, Float:miny, Float:maxy)
{
	new Float:x, Float:y, Float:z;
	GetPlayerPos(playerid, x, y, z);
	if (x > minx && x < maxx && y > miny && y < maxy) return 1;
	return 0;
}

IsAtFishPlace(playerid)
{
	if(IsPlayerConnected(playerid))
	{
	    if(IsPlayerInRangeOfPoint(playerid,1.0,403.8266,-2088.7598,7.8359) || IsPlayerInRangeOfPoint(playerid,1.0,398.7553,-2088.7490,7.8359))
		{
		    return 1;
		}
		else if(IsPlayerInRangeOfPoint(playerid,1.0,396.2197,-2088.6692,7.8359) || IsPlayerInRangeOfPoint(playerid,1.0,391.1094,-2088.7976,7.8359))
		{
		    return 1;
		}
		else if(IsPlayerInRangeOfPoint(playerid,1.0,383.4157,-2088.7849,7.8359) || IsPlayerInRangeOfPoint(playerid,1.0,374.9598,-2088.7979,7.8359))
		{
		    return 1;
		}
		else if(IsPlayerInRangeOfPoint(playerid,1.0,369.8107,-2088.7927,7.8359) || IsPlayerInRangeOfPoint(playerid,1.0,367.3637,-2088.7925,7.8359))
		{
		    return 1;
		}
		else if(IsPlayerInRangeOfPoint(playerid,1.0,362.2244,-2088.7981,7.8359) || IsPlayerInRangeOfPoint(playerid,1.0,354.5382,-2088.7979,7.8359))
		{
		    return 1;
		}
		else if(IsPlayerInWater(playerid) || Fish_IsOnBoat(playerid))
		{
			return 1;
		}
	}
	return 0;
}

// Fishing species data. Inventory quantity represents kilograms for each species.
static const FishSpeciesName[10][24] =
{
    "Ikan Kembung", "Ikan Baronang", "Ikan Ekor Kuning", "Ikan Tongkol",
    "Ikan Kakap Merah", "Ikan Kerapu", "Ikan Barakuda", "Ikan GT",
    "Ikan Tuna", "Ikan Marlin Biru"
};
static const FishSpeciesMin[10] = {1, 2, 4, 8, 16, 32, 50, 100, 170, 300};
static const FishSpeciesMax[10] = {2, 4, 8, 16, 32, 50, 100, 170, 300, 700};
static const FishSpeciesKey[10][16] =
{
    "kembung", "baronang", "ekor_kuning", "tongkol", "kakap_merah",
    "kerapu", "barakuda", "gt", "tuna", "marlin_biru"
};
static const FishJunkKey[4][16] = {"bottle", "iron_rust", "plastic", "branch"};
static const FishJunkName[4][16] = {"Empty Bottle", "Iron Rust", "Plastic", "Branch"};

new FishPlayerQuantity[MAX_PLAYERS][10];
new FishPlayerWeight[MAX_PLAYERS][10];
new FishPlayerJunk[MAX_PLAYERS][4];
new bool:FishPlayerStockLoaded[MAX_PLAYERS];
new bool:FishCenterPlayerBusy[MAX_PLAYERS];

stock Fish_GetPlayerWeight(playerid)
{
    new total;
    for(new i = 0; i < sizeof(FishSpeciesName); i++)
        total += FishPlayerWeight[playerid][i];
    // Keep legacy generic fish inventory usable during transition.
    total += Inventory_Count(playerid, "Ikan");
    return total;
}

new FishStockLoadToken[MAX_PLAYERS];
new FishStockPendingWrites;
new bool:FishCenterTransactionBusy;

stock Fish_LoadPlayerStock(playerid)
{
    FishPlayerStockLoaded[playerid] = false;
    FishStockLoadToken[playerid]++;
    new playerdbid = pData[playerid][pID], token = FishStockLoadToken[playerid];
    for(new i = 0; i < 10; i++)
    {
        FishPlayerQuantity[playerid][i] = 0;
        FishPlayerWeight[playerid][i] = 0;
    }
    for(new j = 0; j < 4; j++) FishPlayerJunk[playerid][j] = 0;
    if(playerdbid < 1) return 0;

    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT species_key, quantity, total_weight FROM fish_player_stock WHERE player_id=%d",
        playerdbid);
    if(!mysql_tquery(g_SQL, query, "Fish_OnPlayerStockLoaded", "ddd", playerid, playerdbid, token))
        return 0;
    return 1;
}

forward Fish_OnPlayerStockLoaded(playerid, playerdbid, token);
public Fish_OnPlayerStockLoaded(playerid, playerdbid, token)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid ||
        FishStockLoadToken[playerid] != token) return 1;
    new key[32];
    for(new row = 0; row < cache_num_rows(); row++)
    {
        cache_get_value_name(row, "species_key", key);
        for(new i = 0; i < 10; i++)
        {
            if(!strcmp(key, FishSpeciesKey[i], true))
            {
                cache_get_value_name_int(row, "quantity", FishPlayerQuantity[playerid][i]);
                cache_get_value_name_int(row, "total_weight", FishPlayerWeight[playerid][i]);
                break;
            }
        }
    }
    FishPlayerStockLoaded[playerid] = true;
    Fish_LoadPlayerJunk(playerid, playerdbid, token);
    return 1;
}

stock Fish_LoadPlayerJunk(playerid, playerdbid, token)
{
    new query[160];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT junk_key, quantity FROM fish_player_junk WHERE player_id=%d", playerdbid);
    mysql_tquery(g_SQL, query, "Fish_OnPlayerJunkLoaded", "ddd", playerid, playerdbid, token);
    return 1;
}

forward Fish_OnPlayerJunkLoaded(playerid, playerdbid, token);
public Fish_OnPlayerJunkLoaded(playerid, playerdbid, token)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid ||
        FishStockLoadToken[playerid] != token) return 1;
    new key[32];
    for(new row = 0; row < cache_num_rows(); row++)
    {
        cache_get_value_name(row, "junk_key", key);
        for(new i = 0; i < 4; i++)
        {
            if(!strcmp(key, FishJunkKey[i], true))
            {
                cache_get_value_name_int(row, "quantity", FishPlayerJunk[playerid][i]);
                break;
            }
        }
    }
    return 1;
}

stock Fish_AddCatch(playerid, species, weight)
{
    FishPlayerQuantity[playerid][species]++;
    FishPlayerWeight[playerid][species] += weight;

    new playerdbid = pData[playerid][pID], query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO fish_player_stock (player_id, species_key, quantity, total_weight) VALUES (%d, '%e', 1, %d) ON DUPLICATE KEY UPDATE quantity=quantity+1, total_weight=total_weight+VALUES(total_weight)",
        playerdbid, FishSpeciesKey[species], weight);
    FishStockPendingWrites++;
    if(!mysql_tquery(g_SQL, query, "Fish_OnCatchSaved", "dd", playerid, playerdbid))
    {
        FishStockPendingWrites--;
        FishPlayerQuantity[playerid][species]--;
        FishPlayerWeight[playerid][species] -= weight;
        Error(playerid, "Gagal menyimpan hasil tangkapan. Silakan coba memancing kembali.");
        return 0;
    }
    return 1;
}

forward Fish_OnCatchSaved(playerid, playerdbid);
public Fish_OnCatchSaved(playerid, playerdbid)
{
    if(FishStockPendingWrites > 0) FishStockPendingWrites--;
    if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
        return 1;
    return 1;
}

stock Fish_AddJunk(playerid, junk)
{
    FishPlayerJunk[playerid][junk]++;
    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO fish_player_junk (player_id, junk_key, quantity) VALUES (%d, '%e', 1) ON DUPLICATE KEY UPDATE quantity=quantity+1",
        pData[playerid][pID], FishJunkKey[junk]);
    mysql_tquery(g_SQL, query);
    return 1;
}

function FishTime(playerid)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pInFish] != 1)
        return 0;

    new roll = RandomEx(1, 100);
    pData[playerid][pWorm]--;
    pData[playerid][pInFish] = 0;
    TogglePlayerControllable(playerid, 1);
    ClearAnimations(playerid);
    SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
    RemovePlayerAttachedObject(playerid, 9);

    if(roll <= 12)
    {
        new junk = RandomEx(0, 3);
        Fish_AddJunk(playerid, junk);
        SendClientMessageEx(playerid, COLOR_GREEN, "Anda mendapatkan sampah: %s (jumlah: %d).", FishJunkName[junk], FishPlayerJunk[playerid][junk]);
        return 1;
    }
    if(roll <= 12 + (FishLuck / 2))
    {
        SendClientMessageEx(playerid, COLOR_GREEN, "Umpan dimakan ikan, tetapi anda tidak mendapatkan tangkapan.");
        return 1;
    }

    // Higher Fish Luck makes bites less frequent but increases the chance of a larger species.
    new species;
    if(RandomEx(1, 100) <= FishLuck)
        species = RandomEx(5, sizeof(FishSpeciesName) - 1);
    else
        species = RandomEx(0, 4);
    if(!IsPlayerInWater(playerid) && FishSpeciesMax[species] >= 100)
    {
        // At the fixed land fishing spot, only species below 100 kg are eligible.
        do { species = RandomEx(0, sizeof(FishSpeciesName) - 1); }
        while(FishSpeciesMax[species] >= 100);
    }

    new weight = RandomEx(FishSpeciesMin[species], FishSpeciesMax[species]);
    Fish_AddCatch(playerid, species, weight);
    new total = Fish_GetPlayerWeight(playerid);
    SendClientMessageEx(playerid, COLOR_GREEN, "Anda mendapatkan %s seberat %d kg. Total ikan: %d/500 kg.",
        FishSpeciesName[species], weight, total);
    if(total > 500)
        Error(playerid, "Berat ikan melebihi 500 kg. Anda tidak dapat memancing lagi sampai beban dikurangi.");
    return 1;
}

stock Fish_IsOnWatercraft(playerid)
{
    if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER && GetPlayerState(playerid) != PLAYER_STATE_PASSENGER)
        return 0;
    new vehicleid = GetPlayerVehicleID(playerid);
    if(!vehicleid || !IsABoat(vehicleid))
        return 0;
    return 1;
}

CMD:fish(playerid,params[])
{
    if(FishCenterTransactionBusy)
        return Error(playerid, "Transaksi Fish Center sedang diproses. Memancing ditahan sementara.");
    if(FishCenterPlayerBusy[playerid])
        return Error(playerid, "Transaksi Fish Center sedang diproses.");
    if(!FishPlayerStockLoaded[playerid])
        return Error(playerid, "Data ikan sedang dimuat. Coba beberapa saat lagi.");
	if(Inventory_Count(playerid, "Fish Rod") > 0)
	{
	    if(pData[playerid][pWorm] > 0)
	    {
	        if(IsAtFishPlace(playerid))
	        {
	            if(IsPlayerInWater(playerid) && !Fish_IsOnWatercraft(playerid))
	                return Error(playerid, "Anda tidak dapat memancing sambil berenang. Gunakan perahu.");
				if(pData[playerid][pInFish] == 0)
				{
					if(Fish_GetPlayerWeight(playerid) > 500)
					{
					    /*SendClientMessage(playerid,COLOR_YELLOW,"*[JOB] You have enough fishes and you are tiered of fishing.");
					    SendClientMessage(playerid,COLOR_YELLOW,"*[JOB] You can sell your fishes at lighthouse");
						AlreadyFished[playerid] = 1;
						//SetPlayerCheckpoint(playerid, 2766.6602,-2575.1614,3.0000,3.0);
						SetTimerEx("StopFish", 1000*60*10, 0, "i",playerid);*/
						Error(playerid, "Berat ikan anda melebihi 500 kg. Kurangi beban ikan sebelum memancing kembali.");
					}
					else
					{
						new random2 = RandomEx(30000, 60000);
						pData[playerid][pInFish] = 1;
						SetTimerEx("FishTime", random2, 0, "i",playerid);
						SendNearbyMessage(playerid, 20.0, COLOR_PURPLE, "** %s swings fishing rod and starts to wait for fish", ReturnName(playerid));
						TogglePlayerControllable(playerid, 0);
						ApplyAnimation(playerid,"SWORD","sword_block",50.0 ,0,1,0,1,1);
	    				SetPlayerAttachedObject(playerid, 9,18632,6,0.079376,0.037070,0.007706,181.482910,0.000000,0.000000,1.000000,1.000000,1.000000);
						InfoTD_MSG(playerid, 10000, "Fishing...");
					}
				}
				else
				{
				    Error(playerid, "Tunggu beberapa saat lagi.");
				    return 1;
				}
			}
			else
			{
			    Error(playerid, "Anda harus berada di laut.");
			    return 1;
			}
		}
		else
		{
			Error(playerid, "Anda tidak mempunyai umpan.");
		}
	}
	else
	{
		Error(playerid, "Anda tidak mempunyai fishing tool/pancingan.");
	}
	return 1;
}

CMD:sellfish(playerid, params[])
{
    if(FishCenterTransactionBusy)
        return Error(playerid, "Transaksi Fish Center sedang diproses. Penjualan ikan ditahan sementara.");
    if(FishCenterPlayerBusy[playerid])
        return Error(playerid, "Transaksi Fish Center sedang diproses.");
    if(!FishPlayerStockLoaded[playerid])
        return Error(playerid, "Data ikan sedang dimuat. Coba beberapa saat lagi.");
    if(!IsPlayerInRangeOfPoint(playerid, 3.0, 359.63, -2032.09, 7.83))
        return Error(playerid, "You're not near a food & farmer warehouse.");

    new fishKg = Fish_GetPlayerWeight(playerid);
    if(fishKg < 1)
        return Error(playerid, "Anda tidak mempunyai ikan.");

    new pay = fishKg * FishPrice;
    for(new i = 0; i < sizeof(FishSpeciesName); i++)
    {
        FishPlayerQuantity[playerid][i] = 0;
        FishPlayerWeight[playerid][i] = 0;
    }
    new query[192];
    mysql_format(g_SQL, query, sizeof(query), "DELETE FROM fish_player_stock WHERE player_id=%d", pData[playerid][pID]);
    mysql_tquery(g_SQL, query);
    new legacyFish = Inventory_Count(playerid, "Ikan");
    if(legacyFish > 0)
        Inventory_Remove(playerid, "Ikan", legacyFish);

    GivePlayerMoneyEx(playerid, pay);
    SendClientMessageEx(playerid, COLOR_GREEN, "Anda menjual %d kg ikan dengan total uang "GREEN_E"%s", fishKg, FormatMoney(pay));
    Food += fishKg;
    Server_MinMoney(pay);
    pData[playerid][pFish] = 0;
    return 1;
}

/*CMD:selfish(playerid, params[])
{
	if(IsPlayerInRangeOfPoint(playerid, 3.0, 359.63, -2032.09, 7.83))
	{
		if(Inventory_Count(playerid, "Ikan") < 1)
			return Error(playerid, "You dont have fish.");

		if(Inventory_Count(playerid, "Ikan") > 45) 
			return ShowNotifError(playerid, "Anda sudah membawa Ikan!", 10000);
		
		new mstr[128];
		format(mstr, sizeof(mstr), ""WHITE_E"Masukan jumlah Ikan:\n"WHITE_E"Ikan Price"GREEN_E"%s /item", FormatMoney(FishPrice));
		ShowPlayerDialog(playerid, DIALOG_IKAN_SELL, DIALOG_STYLE_INPUT, "Sell Ikan", mstr, "Sell", "Cancel");
	}
	else return ShowNotifError(playerid, "Kamu tidak di penjualan atau pembelian Fish!", 10000);
	return 1;
}*/









