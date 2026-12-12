/*

	CMD DISCORD

*/

DCMD:help(user, channel, params[])
{
	new bool:status;
	DCC_HasGuildMemberRole(guildid, user, rolerrpteam, status);
	if(status == false) return 1;
	if(channel != g_Discord_AdminCommands) return 1;

	new str[1024];
	strcat(str, "**:robot: GLORYPEACE BOT COMMAND:**\n```");
	strcat(str, "\n!help    - List command bot");
	strcat(str, "\n!binducp - Bind karakter ke akun UCP (Admin)");
	strcat(str, "\n!addcs   - Tambah Character Story (Admin)");
	strcat(str, "\n!delcs   - Hapus Character Story (Admin)");
	strcat(str, "\n!jail    - Jail player offline (Admin)");
	strcat(str, "\n!unjail  - Unjail player offline (Admin)");
	strcat(str, "\n!restart - Restart server (Dev)");
	strcat(str, "\n!mt      - Maintenance server (Dev)");
	strcat(str, "\n\n**Untuk player:**");
	strcat(str, "\n!ucp     - Daftar / bind UCP");
	strcat(str, "\n!unverif - Unverif UCP");
	strcat(str, "\n!code    - Minta PIN UCP baru");
	strcat(str, "\n```");
	DCC_SendChannelMessage(channel, str);
	return 1;
}

DCMD:binducp(user, channel, params[])
{
	new bool:status;
	DCC_HasGuildMemberRole(guildid, user, rolerrpteam, status);
	if(status == false) return 1;
	if(channel != g_Discord_AdminCommands) return 1;

	new ucpname[MAX_PLAYER_NAME], pname[MAX_PLAYER_NAME];
	if(sscanf(params, "s[24]s[24]", ucpname, pname))
		return DCC_SendChannelMessage(channel, "**```\n!binducp [ucpname] [Player_Name]\n```**");

	new query[254], channelid[21];
	DCC_GetChannelId(channel, channelid, sizeof(channelid));
	mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM ucp WHERE ucp_name = '%e' LIMIT 1", ucpname);
	mysql_tquery(g_SQL, query, "BindUcpCheck", "sss", pname, ucpname, channelid);
	return 1;
}

// NOTE: !addcs / !delcs tetap pakai dini (sama seperti aslinya).
// Kalau mau full MySQL, kabari schema kolom CS-nya, nanti aku ubah.
DCMD:addcs(user, channel, params[])
{
	new bool:status;
	DCC_HasGuildMemberRole(guildid, user, rolerrpteam, status);
	if(status == false) return 1;
	if(channel != g_Discord_AdminCommands) return 1;


	new name[MAX_PLAYER_NAME], str[254];
	if(sscanf(params, "s[24]", name))
		return DCC_SendChannelMessage(channel, "**```\nUSAGE: !addcs [Player_Name]\n```**");

	format(File, sizeof(File), "[AkunPlayer]/Stats/%s.ini", name);

	if(!dini_Exists(File))
	{
		format(str, sizeof(str), "**```\nERROR: Akun %s belum terdaftar\n```**", name);
		return DCC_SendChannelMessage(channel, str);
	}
	if(dini_Int(File, "CharacterStory") != 0)
		return DCC_SendChannelMessage(channel, "**```\nERROR: Akun sudah punya Character Story\n```**");

	dini_IntSet(File, "CharacterStory", 1);

	foreach(new i : Player)
	{
		if(IsPlayerConnected(i) && !strcmp(name, pData[i][pName]))
		{
			pData[i][pCharStory] = 1;
			Servers(i, "GloryPeace BOT telah mengset character story pada akunmu");
		}
	}
	format(str, sizeof(str), "**```\nINFO: Berhasil memberi Character Story ke %s\n```**", name);
	DCC_SendChannelMessage(channel, str);
	return 1;
}

DCMD:delcs(user, channel, params[])
{
	new bool:status;
	DCC_HasGuildMemberRole(guildid, user, rolerrpteam, status);
	if(status == false) return 1;
	if(channel != g_Discord_AdminCommands) return 1;

	if(channel != g_Discord_Cs) return 1;

	new name[MAX_PLAYER_NAME], str[254];
	if(sscanf(params, "s[24]", name))
		return DCC_SendChannelMessage(channel, "**```\nUSAGE: !delcs [Player_Name]\n```**");

	format(File, sizeof(File), "[AkunPlayer]/Stats/%s.ini", name);

	if(!dini_Exists(File))
	{
		format(str, sizeof(str), "**```\nERROR: Akun %s belum terdaftar\n```**", name);
		return DCC_SendChannelMessage(channel, str);
	}
	if(dini_Int(File, "CharacterStory") != 1)
		return DCC_SendChannelMessage(channel, "**```\nERROR: Akun tidak punya Character Story\n```**");

	dini_IntSet(File, "CharacterStory", 0);

	foreach(new i : Player)
	{
		if(IsPlayerConnected(i) && !strcmp(name, pData[i][pName]))
		{
			pData[i][pCharStory] = 0;
			Servers(i, "GloryPeace BOT telah menghapus character story pada akunmu");
		}
	}
	format(str, sizeof(str), "**```\nINFO: Berhasil menghapus Character Story %s\n```**", name);
	DCC_SendChannelMessage(channel, str);
	return 1;
}

DCMD:ucp(user, channel, params[])
{
	if(channel != chucp) return 1;

	new ucpname[MAX_PLAYER_NAME];
	if(sscanf(params, "s[24]", ucpname))
		return DCC_SendChannelMessage(channel, "**```\nUSAGE: !ucp [ucpname]\n```**");
	if(strlen(ucpname) < 5 || strlen(ucpname) > 20)
		return DCC_SendChannelMessage(channel, "**```\nERROR: Panjang UCP 5-20 karakter\n```**");
	if(!IsValidUcpName(ucpname))
		return DCC_SendChannelMessage(channel, "**```\nERROR: Nama UCP tidak valid (tanpa simbol)\n```**");
	if(strfind(params, "_", false) != -1)
		return DCC_SendChannelMessage(channel, "`[GLORYPEACE BOT]: Jangan pakai '_'`");
	if(strfind(params, " ", false) != -1)
		return DCC_SendChannelMessage(channel, "`[GLORYPEACE BOT]: Jangan pakai spasi`");

	new userid[21];
	DCC_GetUserId(user, userid, sizeof(userid));
	MySQL_CheckDiscordId(ucpname, userid);
	return 1;
}

DCMD:unverif(user, channel, params[])
{
	if(channel != chunverif) return 1;

	new userid[21];
	DCC_GetUserId(user, userid, sizeof(userid));
	MySQL_UnverifUCP(userid);
	return 1;
}

DCMD:code(user, channel, params[])
{
	if(channel != g_discord_code) return 1;

	new userid[21];
	DCC_GetUserId(user, userid, sizeof(userid));
	MySQL_Checkcode(userid);
	return 1;
}

DCMD:restart(user, channel, params[])
{
	new bool:status;
	DCC_HasGuildMemberRole(guildid, user, roledeveloper, status);
	if(status == false) return 1;
	if(channel != g_Discord_AdminCommands) return 1;

	SendRconCommand("hostname GLORYPEACE ROLEPLAY");
	SendRconCommand("password 0");
	GameTextForAll("Server will restart in 20 seconds", 20000, 3);
	DCC_SendChannelMessage(channel, "Successfully restarting server...");

	foreach(new i : Player)
	{
		if(IsPlayerInAnyVehicle(i)) RemovePlayerFromVehicle(i);
		RemovePlayerVehicle(i);
		Report_Clear(i);
		Ask_Clear(i);
		FactionCall_Clear(i);
		Player_ResetCutting(i);
		Player_RemoveLumber(i);
		Player_ResetHarvest(i);
		Player_ResetBoombox(i);
		Player_ResetPayphone(i);
		Player_ResetDamageLog(i);
		Player_ResetAdsLog(i);
		KillTazerTimer(i);
		SaveLunarSystem(i);
		UpdateWeapons(i);
		UpdatePlayerData(i);

		GameTextForPlayer(i, "~r~R~g~estart", 9000, 0);
		SetPlayerInterior(i, 0);
		TogglePlayerControllable(i, 0);
		InterpolateCameraPos(i, 1294.263549, -1337.225830, 278.767089, 1337.283325, -1430.924926, 68.419837, 10000);
		InterpolateCameraLookAt(i, 1291.685546, -1333.435791, 276.769744, 1339.189086, -1435.458740, 67.518539, 10000);
		SendClientMessage(i, -1, "Server restart dalam 20 detik. Data aman.");
		KickEx(i);
	}

	new DCC_Embed:logss;
	new y, m, d, timestamp[20];
	getdate(y, m, d);
	format(timestamp, sizeof(timestamp), "%02i/%02i/%02i", d, m, y);

	logss = DCC_CreateEmbed("GLORYPEACE ROLEPLAY");
	DCC_SetEmbedTitle(logss, "SERVER RESTART");
	DCC_SetEmbedColor(logss, 0xff0000);
	DCC_SetEmbedFooter(logss, "GLORYPEACE ROLEPLAY", "");
	DCC_AddEmbedField(logss, "STATUS:", "RESTART SERVER\n@everyone", true);
	DCC_SendChannelEmbedMessage(g_Discord_Information, logss);

	SetTimer("ResPlayerKickALL", 20500, false);
	return 1;
}

DCMD:mt(user, channel, params[])
{
	new bool:status;
	DCC_HasGuildMemberRole(guildid, user, roledeveloper, status);
	if(status == false) return 1;
	if(channel != g_Discord_AdminCommands) return 1;
	if(channel != servermt) return DCC_SendChannelMessage(channel, "`[GLORYPEACE BOT]: You are not part of the dev team`");

	SendRconCommand("hostname GLORYPEACE ROLEPLAY | [MAINTENANCE]");
	SendRconCommand("password glorypeacerp2023");
	DCC_SendChannelMessage(channel, "Maintenance mode aktif. Kick semua player...");

	foreach(new i : Player)
	{
		Report_Clear(i);
		Ask_Clear(i);
		FactionCall_Clear(i);
		Player_ResetCutting(i);
		Player_RemoveLumber(i);
		Player_ResetHarvest(i);
		Player_ResetBoombox(i);
		Player_ResetPayphone(i);
		Player_ResetDamageLog(i);
		Player_ResetAdsLog(i);
		KillTazerTimer(i);
		SaveLunarSystem(i);
		UpdateWeapons(i);
		UpdatePlayerData(i);

		GameTextForPlayer(i, "~r~M~g~aintenance", 9000, 0);
		SetPlayerInterior(i, 0);
		TogglePlayerControllable(i, 0);
		InterpolateCameraPos(i, 1294.263549, -1337.225830, 278.767089, 1337.283325, -1430.924926, 68.419837, 10000);
		InterpolateCameraLookAt(i, 1291.685546, -1333.435791, 276.769744, 1339.189086, -1435.458740, 67.518539, 10000);
		SendClientMessage(i, -1, "Server maintenance. Data aman.");
		KickEx(i);
	}

	new DCC_Embed:logss;
	logss = DCC_CreateEmbed("GLORYPEACE ROLEPLAY");
	DCC_SetEmbedTitle(logss, "SERVER MAINTENANCE");
	DCC_SetEmbedColor(logss, 0xff0000);
	DCC_SetEmbedFooter(logss, "GLORYPEACE ROLEPLAY", "");
	DCC_AddEmbedField(logss, "STATUS:", "MAINTENANCE\n@everyone", true);
	DCC_SendChannelEmbedMessage(g_Discord_Information, logss);

	DCC_SetBotNickname(guildid, "GLORYPEACE ROLEPLAY [MAINTENANCE]");
	return 1;
}

DCMD:jail(user, channel, params[])
{
	new bool:status;
	DCC_HasGuildMemberRole(guildid, user, rolerrpteam, status);
	if(status == false) return 1;
	if(channel != g_Discord_AdminCommands) return 1;

	new player[MAX_PLAYER_NAME], datez, reason[50];
	if(sscanf(params, "s[24]ds[50]", player, datez, reason))
		return DCC_SendChannelMessage(channel, "`USAGE: !jail <name> <menit> <alasan>`");
	if(strlen(reason) > 50)
		return DCC_SendChannelMessage(channel, "`[GLORYPEACE BOT]: Alasan max 50 karakter`");
	if(datez < 1 || datez > 60)
		return DCC_SendChannelMessage(channel, "`[GLORYPEACE BOT]: Waktu jail 1-60 menit`");

	new query[512];
	mysql_format(g_SQL, query, sizeof(query), "SELECT reg_id FROM players WHERE username = '%e' LIMIT 1", player);
	mysql_tquery(g_SQL, query, "JailPlayerDiscord", "ssi", player, reason, datez);
	return 1;
}

DCMD:unjail(user, channel, params[])
{
	new bool:status;
	DCC_HasGuildMemberRole(guildid, user, rolerrpteam, status);
	if(status == false) return 1;
	if(channel != g_Discord_AdminCommands) return 1;
	if(channel != g_Discord_JailLogs)
		return DCC_SendChannelMessage(channel, "`[GLORYPEACE BOT]: You are not part of the admin team`");

	new player[MAX_PLAYER_NAME];
	if(sscanf(params, "s[24]", player))
		return DCC_SendChannelMessage(channel, "`USAGE: !unjail <name>`");

	new query[512];
	mysql_format(g_SQL, query, sizeof(query), "SELECT reg_id FROM players WHERE username = '%e' LIMIT 1", player);
	mysql_tquery(g_SQL, query, "UnJailPlayerDiscord", "s", player);
	return 1;
}