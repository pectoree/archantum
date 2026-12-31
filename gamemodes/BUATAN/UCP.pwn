#define MAX_UCP 3

enum E_UCP
{
	//Ucp Character
	ucpCharacter[128],
	ucpLastLogin[126],
	ucpLevel
};

new UcpData[MAX_PLAYERS][MAX_UCP][E_UCP];
new ProfileCreateName[MAX_PLAYERS][MAX_PLAYER_NAME];

MySQL_LoadUcpCharacter(playerid)
{
	new query[524];
	mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM players WHERE ucp_name = '%s' ORDER BY last_login DESC LIMIT 3", pData[playerid][pName]);
	mysql_tquery(g_SQL, query, "LoadUcpCharacter", "d", playerid);
	return 1;
}

function LoadUcpCharacter(playerid)
{

	new rows = cache_num_rows(), charname[128], lastlog[128], regdate[128], accountCreated[128], latestLogin[128], str[524], count = 0;
	accountCreated[0] = EOS;
	latestLogin[0] = EOS;

	format(str, sizeof(str), "Character Name\tLevel\tLast Login\n");
	for(new slot = 0; slot < MAX_UCP; slot++)
	{
		UcpData[playerid][slot][ucpCharacter] = EOS;
		UcpData[playerid][slot][ucpLastLogin] = EOS;
	}
	if(rows)
	{
		for(new i = 0; i < rows; i++)
		{
			count++;
			cache_get_value_name(i, "username", charname);
			format(UcpData[playerid][i][ucpCharacter], 126, charname);
			cache_get_value_name(i, "last_login", lastlog);
			cache_get_value_name(i, "reg_date", regdate);
			format(UcpData[playerid][i][ucpLastLogin], 126, lastlog);
			if(regdate[0] != EOS && (accountCreated[0] == EOS || strcmp(regdate, accountCreated, false) < 0))
				format(accountCreated, sizeof(accountCreated), "%s", regdate);
			if(lastlog[0] != EOS && (latestLogin[0] == EOS || strcmp(lastlog, latestLogin, false) > 0))
				format(latestLogin, sizeof(latestLogin), "%s", lastlog);
			cache_get_value_name_int(i, "level" , UcpData[playerid][i][ucpLevel]);

			format(str, sizeof(str), "%s%s\t%d\t%s\n", str, UcpData[playerid][i][ucpCharacter], UcpData[playerid][i][ucpLevel], UcpData[playerid][i][ucpLastLogin]);
		}
		if(accountCreated[0] == EOS) format(accountCreated, sizeof(accountCreated), "Tidak tersedia");
		if(latestLogin[0] == EOS) format(latestLogin, sizeof(latestLogin), "Belum pernah");
		PlayerTextDrawSetString(playerid, R22TDON[playerid][7], accountCreated);
		PlayerTextDrawSetString(playerid, R22TDON[playerid][9], latestLogin);
		if(count < 3)
		{
			format(str, sizeof(str), "%s"YELLOW_E"Create Character", str);
		}
		ShowPlayerDialog(playerid, UCP_CHARACTER, DIALOG_STYLE_TABLIST_HEADERS, "Load Character", str, "Select", "");
	}
	else
	{
		PlayerTextDrawSetString(playerid, R22TDON[playerid][7], "Belum ada karakter");
		PlayerTextDrawSetString(playerid, R22TDON[playerid][9], "Belum pernah");
		format(str, sizeof(str), "%s"YELLOW_E"Create Character", str);
		ShowPlayerDialog(playerid, UCP_CHARACTER, DIALOG_STYLE_TABLIST_HEADERS, "Load Character", str, "Select", "");
	}
	return 1;
}

stock MySQL_LoadUcpLoginDates(playerid)
{
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT MIN(reg_date) AS account_created, MAX(last_login) AS last_login FROM players WHERE ucp_name = '%e'",
        pData[playerid][pName]);
    mysql_tquery(g_SQL, query, "LoadUcpLoginDates", "d", playerid);
    return 1;
}

function LoadUcpLoginDates(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;

    new accountCreated[50], lastLogin[50];
    accountCreated[0] = EOS;
    lastLogin[0] = EOS;
    if(cache_num_rows() > 0)
    {
        cache_get_value_name(0, "account_created", accountCreated);
        cache_get_value_name(0, "last_login", lastLogin);
    }

    if(accountCreated[0] == EOS || !strcmp(accountCreated, "NULL", true))
        format(accountCreated, sizeof(accountCreated), "Belum ada karakter");
    if(lastLogin[0] == EOS || !strcmp(lastLogin, "NULL", true))
        format(lastLogin, sizeof(lastLogin), "Belum pernah");

    PlayerTextDrawSetString(playerid, R22TDON[playerid][7], accountCreated);
    PlayerTextDrawSetString(playerid, R22TDON[playerid][9], lastLogin);
    return 1;
}

MySQL_SpawnUcpCharacter(playerid)
{
	new query[524];
	mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM players WHERE username = '%s' LIMIT 1", pData[playerid][pName]);
	mysql_tquery(g_SQL, query, "SpawnUcpCharacter", "d", playerid);
	return 1;
}

function SpawnUcpCharacter(playerid)
{
	new country[MAX_COUNTRY_LENGTH], city[MAX_CITY_LENGTH];
	GetPlayerCountry(playerid, country, MAX_COUNTRY_LENGTH);
	GetPlayerCity(playerid, city, MAX_CITY_LENGTH);

	if(cache_num_rows() > 0)
	{
		cache_get_value_name_int(0, "reg_id", pData[playerid][pID]);

		foreach(new ii : Player)
		{
			if(pData[ii][pTogLog] == 0)
			{
				SendClientMessageEx(ii, COLOR_LIGHTGREEN, "* %s(%d) "WHITE_E"Telah bergabung kedalam server(%s, %s).", pData[playerid][pName], playerid, city, country);
			}
		}
		new query[1024];
		mysql_format(g_SQL,query,sizeof(query),"SELECT p.*,COALESCE(f.type,CASE p.faction WHEN 1 THEN 'PD' WHEN 2 THEN 'GOV' WHEN 3 THEN 'MD' WHEN 4 THEN 'NEWS' WHEN 5 THEN 'RESTO' ELSE '' END) AS faction_type FROM players p LEFT JOIN factions f ON f.id=p.faction AND f.is_active=1 WHERE p.username='%e' LIMIT 1",pData[playerid][pName]);
		mysql_pquery(g_SQL,query,"AssignPlayerData","d",playerid);
	}
	new query[524], PlayerIP[16];
	mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM `banneds` WHERE `name` = '%s' OR `ip` = '%s' OR (`longip` != 0 AND (`longip` & %i) = %i) LIMIT 1", pData[playerid][pName], pData[playerid][pIP], BAN_MASK, (Ban_GetLongIP(PlayerIP) & BAN_MASK));
	mysql_tquery(g_SQL, query, "CheckBan", "i", playerid);
	return 1;
}

MySQL_CheckCharacterCreate(playerid, const charname[])
{
	new query[524];
	mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM players WHERE username = '%s'", charname);
	mysql_tquery(g_SQL, query, "CheckCharacterCreate", "ds", playerid, charname);
	return 1;
}

function CheckCharacterCreate(playerid, const charname[])
{
	if(cache_num_rows())
	{
		new lstring[524];
		format(lstring, sizeof(lstring), ""WHITE_E"Contoh Nama: Steven_Dreschler, Nick_Raymond, dll.\n\n"RED_E"ERROR: "WHITE_E"Akun dengan nama %s sudah pernah mendaftar!\n\nMasukan nama character yang ingin kamu buat:", charname);
		ShowPlayerDialog(playerid, UCP_CHARACTER_CREATE, DIALOG_STYLE_INPUT, "Create Character", lstring, "Create", "Cancel");
	}
	else
	{
		new query[842], PlayerIP[16], country[MAX_COUNTRY_LENGTH], city[MAX_CITY_LENGTH];
		GetPlayerName(playerid, pData[playerid][pUcp], MAX_PLAYER_NAME);

		SetPlayerName(playerid, charname);
		GetPlayerName(playerid, pData[playerid][pName], MAX_PLAYER_NAME);
		GetPlayerIp(playerid, PlayerIP, sizeof(PlayerIP));
		GetPlayerCountry(playerid, country, MAX_COUNTRY_LENGTH);
		GetPlayerCity(playerid, city, MAX_CITY_LENGTH);
		foreach(new ii : Player)
		{
			if(pData[ii][pTogLog] == 0)
			{
				SendClientMessageEx(ii, COLOR_LIGHTGREEN, "* %s(%d) "WHITE_E"Telah bergabung kedalam server(%s, %s).", pData[playerid][pName], playerid, city, country);
			}
		}
		mysql_format(g_SQL, query, sizeof query, "INSERT INTO `players` (`username`, `ip`, `reg_date`, `last_login`, `age`, `origin`, `height`, `weight`, `ethnic_race`, `gender`) VALUES ('%e', '%s', CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP(), '%e', '%e', %d, %d, '%e', %d)", pData[playerid][pName], PlayerIP, pData[playerid][pAge], pData[playerid][pOrigin], pData[playerid][pHeight], pData[playerid][pWeight], pData[playerid][pEthnic], pData[playerid][pGender]);
		mysql_tquery(g_SQL, query, "OnPlayerRegister", "i", playerid);
	}
	return 1;
}