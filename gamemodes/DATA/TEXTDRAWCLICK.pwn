public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
    if(playerid>=0 && playerid<MAX_PLAYERS && FUI_Active[playerid] && FUI_Mode[playerid]!=FUI_WEAPON)
    {
        printf("[FACTION UI CLICK] player=%d mode=%d page=%d td=%d prev=%d next=%d close=%d",
            playerid,FUI_Mode[playerid],FUI_Page[playerid],_:playertextid,
            _:FUI_Prev[playerid],_:FUI_Next[playerid],_:FUI_Close[playerid]);
    }
    if(playerid>=0 && playerid<MAX_PLAYERS && FC_ColorGridActive[playerid])
    {
        printf("[COLOR UI CLICK] player=%d mode=%d page=%d td=%d prev=%d next=%d close=%d",
            playerid,FC_ColorMode[playerid],FC_ColorPage[playerid],_:playertextid,
            _:FC_ColorPrev[playerid],_:FC_ColorNext[playerid],_:FC_ColorClose[playerid]);
    }
    // Faction selectors own their touch hitboxes before any other UI module.
    if(FactionUI_OnClick(playerid,_:playertextid)) return 1;
    if(FactionColor_OnClick(playerid,_:playertextid)) return 1;
    if(CallLocalFunction("FishGame_HandleClick","dd",playerid,_:playertextid)) return 1;
    CallLocalFunction("FishCenter_HandleAdminClick","dd",playerid,_:playertextid);

    if(playertextid==R22TDON[playerid][14])
    {
        new query[128];
        mysql_format(g_SQL,query,sizeof(query),
            "SELECT * FROM ucp WHERE ucp_name='%s'",pData[playerid][pName]);
        mysql_tquery(g_SQL,query,"LoadUcpAccount","dd",playerid,g_MysqlRaceCheck[playerid]);
    }
    return 1;
}

hook OnPlayerDisconnect(playerid,reason)
{
    #pragma unused reason
    FactionUI_Cancel(playerid);
    FactionColor_Cancel(playerid);
    return 1;
}
