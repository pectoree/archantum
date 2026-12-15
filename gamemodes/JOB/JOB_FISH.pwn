//Fishing System -2158.5342,649.9276,52.3672

IsPlayerInWater(playerid)
{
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
		else if(IsPlayerInWater(playerid))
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

stock Fish_GetPlayerWeight(playerid)
{
    new total;
    for(new i = 0; i < sizeof(FishSpeciesName); i++)
        total += Inventory_Count(playerid, FishSpeciesName[i]);
    return total;
}

function FishTime(playerid)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pInFish] != 1)
        return 0;

    new roll = RandomEx(1, 100);
    pData[playerid][pWorm]--;
    pData[playerid][pInFish] = 0;
    TogglePlayerControllable(playerid, 1);
    RemovePlayerAttachedObject(playerid, 9);

    if(roll <= 12)
    {
        new junk = RandomEx(0, 3);
        static const JunkNames[4][16] = {"Empty Bottle", "Iron Rust", "Plastic", "Branch"};
        Inventory_Add(playerid, JunkNames[junk], 1264, 1);
        Info(playerid, "Anda mendapatkan sampah: %s.", JunkNames[junk]);
        return 1;
    }
    if(roll <= 20)
    {
        Info(playerid, "Umpan dimakan ikan, tetapi anda tidak mendapatkan tangkapan.");
        return 1;
    }

    new species = RandomEx(0, sizeof(FishSpeciesName) - 1);
    if(!IsPlayerInWater(playerid) && FishSpeciesMax[species] >= 100)
    {
        // At the fixed land fishing spot, only species below 100 kg are eligible.
        do { species = RandomEx(0, sizeof(FishSpeciesName) - 1); }
        while(FishSpeciesMax[species] >= 100);
    }

    new weight = RandomEx(FishSpeciesMin[species], FishSpeciesMax[species]);
    Inventory_Add(playerid, FishSpeciesName[species], 19630, weight);
    new total = Fish_GetPlayerWeight(playerid);
    Info(playerid, "Anda mendapatkan %s seberat %d kg. Total ikan: %d/500 kg.",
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
	if(pData[playerid][pFishTool] > 0)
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
    if(!IsPlayerInRangeOfPoint(playerid, 3.0, 359.63, -2032.09, 7.83))
        return Error(playerid, "You're not near a food & farmer warehouse.");

    new fishKg = Fish_GetPlayerWeight(playerid);
    if(fishKg < 1)
        return Error(playerid, "Anda tidak mempunyai ikan.");

    new pay = fishKg * FishPrice;
    for(new i = 0; i < sizeof(FishSpeciesName); i++)
    {
        new amount = Inventory_Count(playerid, FishSpeciesName[i]);
        if(amount > 0)
            Inventory_Remove(playerid, FishSpeciesName[i], amount);
    }

    GivePlayerMoneyEx(playerid, pay);
    Info(playerid, "Anda menjual %d kg ikan dengan total uang "GREEN_E"%s", fishKg, FormatMoney(pay));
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









