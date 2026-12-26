public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
    // Give the active fishing control first refusal; unrelated clicks continue
    // to the Fish Center and the remaining textdraw handlers.
    if(CallLocalFunction("FishGame_HandleClick", "dd", playerid, _:playertextid))
        return 1;
    if(CallLocalFunction("FactionUI_OnClick", "dd", playerid, _:playertextid))
        return 1;
    CallLocalFunction("FishCenter_HandleAdminClick", "dd", playerid, _:playertextid);
    //TD MASUK
    if(playertextid == R22TDON[playerid][14])     // Tombol Input PIN UCP (Textdraw Verifikasi Akun UCP)
    {
        new query[128];
        mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM ucp WHERE ucp_name = '%s'", pData[playerid][pName]);
        mysql_tquery(g_SQL, query, "LoadUcpAccount", "dd", playerid, g_MysqlRaceCheck[playerid]);
    }
    return 1;
}
