/*

	SAN ANDREAS CAFE FOOD

*/
#include <YSI_Coding/y_hooks>

enum E_SACFAREA
{
	STREAMER_TAG_CP:Masaksacf
}
new Sacfarea[MAX_PLAYERS][E_SACFAREA];

DeleteSacfMap(playerid)
{
	if(IsValidDynamicCP(Sacfarea[playerid][Masaksacf]))
	{
		DestroyDynamicCP(Sacfarea[playerid][Masaksacf]);
		Sacfarea[playerid][Masaksacf] = STREAMER_TAG_CP: -1;
	}
}

RefreshMapSacf(playerid)
{
	DeleteSacfMap(playerid);

	if(FactionCore_PlayerIsType(playerid, "SACF"))
	{
		if(!pData[playerid][pOndutysacf])
		{
			Sacfarea[playerid][Masaksacf] = CreateDynamicCP(332.35, -1829.42, 4.49, 1.5, -1, -1, -1, 30.0);
		}
		else
		{
			Sacfarea[playerid][Masaksacf] = CreateDynamicCP(0.0, 0.0, 0.0, 0.0, -1, -1, -1, 0.0);
		}
	}
	return 1;
}

hook OnPlayerEnterDynamicCP(playerid, STREAMER_TAG_CP:checkpointid)
{
	if(GetPlayerState(playerid) == PLAYER_STATE_ONFOOT && FactionCore_PlayerIsType(playerid, "SACF") && pData[playerid][pOndutysacf] == true)
	{
		if(IsPlayerInDynamicCP(playerid, Sacfarea[playerid][Masaksacf]))
		{
			if(checkpointid == Sacfarea[playerid][Masaksacf])
			{
				showinfotombol(playerid, "Untuk Memasak");
			}
		}
	}
	return 1;
}

hook OnPlayerLeaveDynamicCP(playerid, STREAMER_TAG_CP:checkpointid)
{
	if(checkpointid == Sacfarea[playerid][Masaksacf])
	{
		HideInfoTombol(playerid);
	}
	return 1;
}

hook OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    if(newkeys & KEY_YES && GetPlayerState(playerid) == PLAYER_STATE_ONFOOT && FactionCore_PlayerIsType(playerid, "SACF") && pData[playerid][pOndutysacf] == true)
    {
    	if(IsPlayerInRangeOfPoint(playerid, 1.5, 332.35, -1829.42, 4.49))
    	{
    		return callcmd::cooking(playerid, "");
    	}
    }
    return 1;
}