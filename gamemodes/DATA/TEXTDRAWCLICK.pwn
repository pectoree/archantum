public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
    if(HelpDesc_HandleClick(playerid, playertextid)) return 1;
}

// original callback body follows
/*public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
    //TD MASUK
    if(playertextid == R22TDON[playerid][14])     // Tombol Input PIN UCP (Textdraw Verifikasi Akun UCP)
    {
        new query[128];
        mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM ucp WHERE ucp_name = '%s'", pData[playerid][pName]);
        mysql_tquery(g_SQL, query, "LoadUcpAccount", "dd", playerid, g_MysqlRaceCheck[playerid]);
    }
    return 1;
}


