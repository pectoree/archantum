// Legacy RESTO key binding compatibility. Food Table locations are now database-driven.
#include <YSI_Coding\y_hooks>

enum E_SACFAREA
{
    STREAMER_TAG_CP:Masaksacf
}
new Sacfarea[MAX_PLAYERS][E_SACFAREA];

DeleteSacfMap(playerid)
{
    #pragma unused playerid
    return 1;
}

RefreshMapSacf(playerid)
{
    #pragma unused playerid
    return 1;
}

hook OnPlayerEnterDynamicCP(playerid, STREAMER_TAG_CP:checkpointid)
{
    #pragma unused playerid, checkpointid
    return 1;
}

hook OnPlayerLeaveDynamicCP(playerid, STREAMER_TAG_CP:checkpointid)
{
    #pragma unused playerid, checkpointid
    return 1;
}

hook OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    #pragma unused oldkeys
    if((newkeys & KEY_YES) && GetPlayerState(playerid)==PLAYER_STATE_ONFOOT &&
       pData[playerid][pFaction]>0 && pData[playerid][pOnDuty] && Faction_IsType(playerid,"RESTO"))
        return callcmd::cooking(playerid,"");
    return 1;
}
