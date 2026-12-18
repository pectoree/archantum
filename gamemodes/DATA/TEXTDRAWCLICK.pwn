public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
    CallLocalFunction("FishGame_HandleClick", "ii", playerid, _:playertextid);
    CallLocalFunction("FishCenter_HandleAdminClick", "ii", playerid, _:playertextid);
    //TD MASUK
    if(playertextid == R22TDON[playerid][14])     // Tombol Input PIN UCP (Textdraw Verifikasi Akun UCP)
    {
        new query[128];
        mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM ucp WHERE ucp_name = '%s'", pData[playerid][pName]);
        mysql_tquery(g_SQL, query, "LoadUcpAccount", "dd", playerid, g_MysqlRaceCheck[playerid]);
    }
    return 1;
}
