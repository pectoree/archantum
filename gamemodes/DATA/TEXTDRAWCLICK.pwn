public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
    if(CallLocalFunction("FishGame_HandleClick","dd",playerid,_:playertextid))
        return 1;
    if(FactionUI_OnClick(playerid,_:playertextid))
        return 1;
    if(FactionColor_OnClick(playerid,_:playertextid))
        return 1;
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

public OnPlayerClickTextDraw(playerid,Text:clickedid)
{
    if(clickedid==Text:INVALID_TEXT_DRAW)
    {
        if(FactionUI_Cancel(playerid)) return 1;
        if(FactionColor_Cancel(playerid)) return 1;
    }
    return 1;
}
