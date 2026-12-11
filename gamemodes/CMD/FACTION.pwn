//-----------[ Faction Commands ]------------
CMD:factionhelp(playerid)
{
	if(FactionCore_PlayerIsType(playerid, "SAPD"))
	{
		new str[3500];
		strcat(str, ""BLUE_E"SAPD: /locker /or (/r)adio /od /d(epartement) (/gov)ernment (/m)egaphone /invite /uninvite /setrank\n");
		strcat(str, ""WHITE_E"SAPD: /sapdonline /(un)cuff /tazer /detain /arrest /release /flare /destroyflare /checkveh /takedl\n");
		strcat(str, ""BLUE_E"SAPD: /takemarijuana /spike /destroyspike /destroyallspike /findphone /createplate /giveweaplic /takeweaplic\n");
		strcat(str, ""BLUE_E"SAPD: /impoundpv /unimpoundpv /pmdc /giveinvoice /invoiceinfo /togspeedcam /takeweapon /roadblock\n");
		strcat(str, ""WHITE_E"NOTE: Lama waktu duty anda akan menjadi gaji anda pada saat paycheck!\n");
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"SAPD", str, "Close", "");
	}
	else if(FactionCore_PlayerIsType(playerid, "SAGS"))
	{
		new str[3500];
		strcat(str, ""LB_E"SAGS: /locker /or (/r)adio /od /d(epartement) (/gov)ernment (/m)egaphone /invite /uninvite /setrank\n");
		strcat(str, ""WHITE_E"SAGS: /sagsonline /(un)cuff /sealbisnis /sealhouse /giveinvoice /invoiceinfo\n");
		strcat(str, ""WHITE_E"NOTE: Lama waktu duty anda akan menjadi gaji anda pada saat paycheck!\n");
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"SAGS", str, "Close", "");
	}
	else if(FactionCore_PlayerIsType(playerid, "SAMD"))
	{
		new str[3500];
		strcat(str, ""PINK_E"SAMD: /locker /or (/r)adio /od /d(epartement) (/gov)ernment (/m)egaphone /invite /uninvite /setrank\n");
		strcat(str, ""WHITE_E"SAMD: /samdonline /loadinjured /dropinjured /ems /healbone /revive /salve /rehab /emdc /giveinvoice /invoiceinfo\n");
		strcat(str, ""WHITE_E"NOTE: Lama waktu duty anda akan menjadi gaji anda pada saat paycheck!\n");
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"SAMD", str, "Close", "");
	}
	else if(FactionCore_PlayerIsType(playerid, "SANA"))
	{
		new str[3500];
		strcat(str, ""ORANGE_E"SANA: /locker /or (/r)adio /od /d(epartement) (/gov)ernment (/m)egaphone /invite /uninvite /setrank\n");
		strcat(str, ""WHITE_E"SANA: /sanaonline /broadcast /bc /live /inviteguest /removeguest /giveinvoice /invoiceinfo\n");
		strcat(str, ""WHITE_E"NOTE: Lama waktu duty anda akan menjadi gaji anda pada saat paycheck!\n");
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"SANEWS", str, "Close", "");
	}
	else if (FactionCore_IsEnabled(pData[playerid][pFaction]))
	{
		new str[3500], factionName[MAX_FACTION_NAME], title[96];
		FactionCore_GetName(pData[playerid][pFaction], factionName, sizeof(factionName));
		format(str, sizeof(str), ""WHITE_E"%s: /or /r /od /d /m /gov /invite /uninvite /setrank /factionhelp\n", factionName);
		strcat(str, ""WHITE_E"Faction Core: komunikasi, undangan anggota, pengeluaran anggota, dan pengaturan rank.\n");
		strcat(str, ""WHITE_E"Faction type NONE hanya mendapat fitur Faction Core umum; type organisasi mendapat fitur sesuai kategorinya.\n");
		format(title, sizeof(title), "Faction: %s", factionName);
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, title, str, "Close", "");
	}
	else if(pData[playerid][pFamily] != -1)
	{
		new str[3500];
		strcat(str, ""WHITE_E"Family: /fsafe /f(amily) /finvite /funinvite /fsetrank /npcfam\n");
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"Family", str, "Close", "");
	}
	else
	{
		Error(playerid, "Anda tidak bergabung dalam faction/family manapun!");
	}
	return 1;
}

CMD:sealbisnis(playerid, params[])
{
	if(!FactionCore_PlayerIsType(playerid, "SAGS"))
		return Error(playerid, "Kamu bukan anggota SAGS!");

	if(!FactionRank_HasPermission(playerid, "service.seal"))
		return Error(playerid, "Rank Anda tidak memiliki permission service.seal.");
	
	static bid, type[128];
	if(sscanf(params, "ds[128]", bid, type))
		return Usage(playerid, "/sealbisnis [bid] [seal | unseal]");

	if(!strcmp(type, "seal", true))
	{
		if(IsPlayerInRangeOfPoint(playerid, 3.5, bData[bid][bExtposX], bData[bid][bExtposY], bData[bid][bExtposZ]))
		{
			if(!strcmp(bData[bid][bOwner], "-"))
				return Error(playerid,"Kamu tidak dapat menyegel bisnis yang tidak memiliki owner");
			
			if(bData[bid][bLocked] >= 2)
				return Error(playerid, "Bisnis ini sudah disegel!");

			bData[bid][bLocked] = 2;
			Bisnis_Refresh(bid);
			Bisnis_Save(bid);

			Info(playerid, "Kamu telah menyegel bisnis milik %s (ID: %d) yang berlokasi di %s", bData[bid][bOwner], bid, GetLocation(bData[bid][bExtposX], bData[bid][bExtposY], bData[bid][bExtposZ]));
		}
		else return Error(playerid, "Kamu tidak berada dekat dengan bisnis point tersebut"); 
	}
	if(!strcmp(type, "unseal", true))
	{
		if(IsPlayerInRangeOfPoint(playerid, 3.5, bData[bid][bExtposX], bData[bid][bExtposY], bData[bid][bExtposZ]))
		{
			if(bData[bid][bLocked] != 2)
				return Error(playerid, "Bisnis ini tidak disegel!");

			bData[bid][bLocked] = 0;
			Bisnis_Refresh(bid);
			Bisnis_Save(bid);

			Info(playerid, "Kamu telah membuka segel bisnis milik %s (ID: %d) yang berlokasi di %s", bData[bid][bOwner], bid, GetLocation(bData[bid][bExtposX], bData[bid][bExtposY], bData[bid][bExtposZ]));
		}
		else return Error(playerid, "Kamu tidak berada dekat dengan bisnis point tersebut"); 
	}
	return 1;
}

CMD:sealhouse(playerid, params[])
{
	if(!FactionCore_PlayerIsType(playerid, "SAGS"))
		return Error(playerid, "Kamu bukan anggota SAGS!");

	if(!FactionRank_HasPermission(playerid, "service.seal"))
		return Error(playerid, "Rank Anda tidak memiliki permission service.seal.");
	
	static hid, type[128];
	if(sscanf(params, "ds[128]", hid, type))
		return Usage(playerid, "/sealhouse [hid] [seal | unseal]");

	if(!strcmp(type, "seal", true))
	{
		if(IsPlayerInRangeOfPoint(playerid, 3.5, hData[hid][hExtposX], hData[hid][hExtposY], hData[hid][hExtposZ]))
		{
			if(!strcmp(hData[hid][hOwner], "-"))
				return Error(playerid,"Kamu tidak dapat menyegel rumah yang tidak memiliki owner");
			
			if(hData[hid][hLocked] >= 2)
				return Error(playerid, "Rumah ini sudah disegel!");

			hData[hid][hLocked] = 2;
			House_Refresh(hid);
			House_Save(hid);

			Info(playerid, "Kamu telah menyegel rumah miliki %s (ID: %d) yang berlokasi di %s", hData[hid][hOwner], hid, GetLocation(hData[hid][hExtposX], hData[hid][hExtposY], hData[hid][hExtposZ]));
		}
		else return Error(playerid, "Kamu tidak berada dekat dengan point point tersebut"); 
	}
	if(!strcmp(type, "unseal", true))
	{
		if(IsPlayerInRangeOfPoint(playerid, 3.5, hData[hid][hExtposX], hData[hid][hExtposY], hData[hid][hExtposZ]))
		{
			if(hData[hid][hLocked] != 2)
				return Error(playerid, "Rumah ini tidak disegel!");

			hData[hid][hLocked] = 0;
			House_Refresh(hid);
			House_Save(hid);

			Info(playerid, "Kamu telah membuka segel rumah miliki %s (ID: %d) yang berlokasi di %s", hData[hid][hOwner], hid, GetLocation(hData[hid][hExtposX], hData[hid][hExtposY], hData[hid][hExtposZ]));
		}
		else return Error(playerid, "Kamu tidak berada dekat dengan point rumah tersebut"); 
	}
	return 1;
}

CMD:sealdealer(playerid, params[])
{
	if(!FactionCore_PlayerIsType(playerid, "SAGS"))
		return Error(playerid, "Kamu bukan anggota SAGS!");

	if(!FactionRank_HasPermission(playerid, "service.seal"))
		return Error(playerid, "Rank Anda tidak memiliki permission service.seal.");
	
	static id, type[128];
	if(sscanf(params, "ds[128]", id, type))
		return Usage(playerid, "/sealdealer [id] [seal | unseal]");

	if(!strcmp(type, "seal", true))
	{
		if(IsPlayerInRangeOfPoint(playerid, 3.5, drData[id][dPosX], drData[id][dPosY], drData[id][dPosZ]))
		{
			if(!strcmp(drData[id][dOwner], "-"))
				return Error(playerid,"Kamu tidak dapat menyegel dealer yang tidak memiliki owner");
			
			if(drData[id][dLock] >= 1)
				return Error(playerid, "dealer ini sudah disegel!");

			drData[id][dLock] = 1;
			Dealer_Refresh(id);
			Dealer_Save(id);

			Info(playerid, "Kamu telah menyegel dealer miliki %s (ID: %d) yang berlokasi di %s", drData[id][dOwner], id, GetLocation(drData[id][dPosX], drData[id][dPosY], drData[id][dPosZ]));
		}
		else return Error(playerid, "Kamu tidak berada dekat dengan point point tersebut"); 
	}
	if(!strcmp(type, "unseal", true))
	{
		if(IsPlayerInRangeOfPoint(playerid, 3.5, drData[id][dPosX], drData[id][dPosY], drData[id][dPosZ]))
		{
			if(drData[id][dLock] != 1)
				return Error(playerid, "Dealer ini tidak disegel!");

			drData[id][dLock] = 0;
			Dealer_Refresh(id);
			Dealer_Save(id);

			Info(playerid, "Kamu telah membuka segel dealer miliki %s (ID: %d) yang berlokasi di %s", drData[id][dOwner], id, GetLocation(drData[id][dPosX], drData[id][dPosY], drData[id][dPosZ]));
		}
		else return Error(playerid, "Kamu tidak berada dekat dengan point dealer tersebut");
	}
	return 1;
}

CMD:impoundpv(playerid, params[])
{
	if(!FactionCore_PlayerIsType(playerid, "SAPD"))
    	return Error(playerid, "Kamu harus menjadi police officer.");

    if(!FactionRank_HasPermission(playerid, "vehicle.impound"))
        return Error(playerid, "Rank Anda tidak memiliki permission vehicle.impound.");

    if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT)
    	return Error(playerid, "Kamu harus turun dari kendaraan");

	new vehicleid = GetNearestVehicleToPlayer(playerid, 5.0, false);

	if(vehicleid == INVALID_VEHICLE_ID)
		return Error(playerid, "Kamu tidak berada didekat Kendaraan apapun");

	new string[1024];
	format(string, sizeof(string), "Anda yakin ingin memberi tilang pada kendaraan %s (ID: %d)", GetVehicleName(vehicleid), vehicleid);
	ShowPlayerDialog(playerid, DIALOG_TICKET, DIALOG_STYLE_MSGBOX, "Dialog Ticket", string, "Yes", "No");

	SetPVarInt(playerid, "GiveTicketVehicle", vehicleid);
	return 1;
}

CMD:unimpoundpv(playerid, params[])
{
	if(!FactionCore_PlayerIsType(playerid, "SAPD"))
    	return Error(playerid, "Kamu harus menjadi police officer.");

    if(!FactionRank_HasPermission(playerid, "vehicle.impound"))
        return Error(playerid, "Rank Anda tidak memiliki permission vehicle.impound.");

    if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT)
    	return Error(playerid, "Kamu harus turun dari kendaraan");

	new vehicleid = GetNearestVehicleToPlayer(playerid, 5.0, false);

	if(vehicleid == INVALID_VEHICLE_ID)
		return Error(playerid, "Kamu tidak berada didekat Kendaraan apapun");

	new string[1024];
	format(string, sizeof(string), "Anda yakin ingin menghapus tilang pada kendaraan %s (ID: %d)", GetVehicleName(vehicleid), vehicleid);
	ShowPlayerDialog(playerid, DIALOG_CLEARTICKET, DIALOG_STYLE_MSGBOX, "Clear Ticket", string, "Yes", "No");

	SetPVarInt(playerid, "ClearVehTicket", vehicleid);
	return 1;
}

CMD:giveweaplic(playerid, params[])
{
	if(!pData[playerid][pOnDuty])
		return Error(playerid, "You must on duty to give weapon license.");

	if(!FactionCore_PlayerIsType(playerid, "SAPD"))
    	return Error(playerid, "Kamu harus menjadi police officer.");

    if(!FactionRank_HasPermission(playerid, "service.weapon_license.issue"))
        return Error(playerid, "Rank Anda tidak memiliki permission service.weapon_license.issue.");

    new otherid;
    if(sscanf(params, "d", otherid))
    	return Usage(playerid, "/giveweaplic [playerid]");

    if(otherid == playerid)
    	return Error(playerid, "You cannot use for yourself.");

    if(otherid == INVALID_PLAYER_ID)
    	return Error(playerid, "That player is disconnected.");

    if(!NearPlayer(playerid, otherid, 5.0))
        return Error(playerid, "You must be near this player.");

    if(pData[otherid][pWeapLic] == 1)
    	return Error(playerid, "Player tersebut sudah memiliki weapon license");

    pData[otherid][pWeapLic] = 1;
    pData[otherid][pWeapLicTime] = gettime() + (86400 * 8);
    Info(playerid, "Kamu berhasil memberikan %s weapon license dengan masa berlaku 1 minggu", ReturnName(otherid));
    Info(otherid, "%s telah memberikanmu weapon license dengan masa berlaku 1 minggu", ReturnName(playerid));
    return 1;
}

CMD:takeweaplic(playerid, params[])
{
	if(!pData[playerid][pOnDuty])
		return Error(playerid, "You must on duty to take weapon license.");

	if(!FactionCore_PlayerIsType(playerid, "SAPD"))
    	return Error(playerid, "Kamu harus menjadi police officer.");

    if(!FactionRank_HasPermission(playerid, "service.weapon_license.revoke"))
        return Error(playerid, "Rank Anda tidak memiliki permission service.weapon_license.revoke.");

    new otherid;
    if(sscanf(params, "d", otherid))
    	return Usage(playerid, "/giveweaplic [playerid]");

    if(otherid == playerid)
    	return Error(playerid, "You cannot use for yourself.");

    if(otherid == INVALID_PLAYER_ID)
    	return Error(playerid, "That player is disconnected.");

    if(!NearPlayer(playerid, otherid, 5.0))
        return Error(playerid, "You must be near this player.");

    if(pData[otherid][pWeapLic] == 0)
    	return Error(playerid, "Player tersebut tidak memiliki weapon license");

    pData[otherid][pWeapLic] = 0;
    pData[otherid][pWeapLicTime] = 0;
    Info(playerid, "Kamu berhasil menarik weapon license milik %s", ReturnName(otherid));
    Info(otherid, "%s telah menarik weapon license milikmu", ReturnName(playerid));
    return 1;
}

CMD:createplate(playerid, params[])
{
	if(!FactionCore_PlayerIsType(playerid, "SAPD"))
		return Error(playerid, "Kamu bukan anggota sapd");

	if(!FactionRank_HasPermission(playerid, "vehicle.plate.create"))
		return Error(playerid, "Rank Anda tidak memiliki permission vehicle.plate.create.");

	if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
		return Error(playerid, "Kamu harus mengendarai kendaraan");

	if(!IsPlayerInRangeOfPoint(playerid, 5.0, 1579.78, -1632.09, 13.38))
		return Error(playerid, "Kamu tidak berada ditempat pembuatan plate");

	if(pData[playerid][pMoney] < 150)
		return Error(playerid, "Kamu harus memegang uang sejumlah "GREEN_LIGHT"$150");

	new vehid = GetPlayerVehicleID(playerid);
	foreach(new i :PVehicles)
	{
		if(vehid == pvData[i][cVeh])
		{
			new rand = RandomEx(1111, 9999);
			format(pvData[i][cPlate], 32, "R %d RP", rand);
			pvData[i][cPlateTime] = gettime() + (15 * 86400);
			
			Vehicle_GetStatus(i);
			RemoveVehicleToys(pvData[i][cVeh]);
			if(IsValidVehicle(pvData[i][cVeh]))
				DestroyVehicle(pvData[i][cVeh]);

			pvData[i][cVeh] = 0;

			OnPlayerVehicleRespawn(i);
			PlayerPlaySound(playerid, 1145, 0.0, 0.0, 0.0);
			PutPlayerInVehicle(playerid, pvData[i][cVeh], 0);

			GivePlayerMoneyEx(playerid, -150);
			Server_AddMoney(150);
			Info(playerid, "Kamu telah memasang plat %s pada kendaraan %s(ID: %d)", pvData[i][cPlate], GetVehicleModelName(pvData[i][cModel]), pvData[i][cVeh]);
		}
	}
	return 1;
}

CMD:or(playerid, params[])
{
	if (!FactionCore_IsEnabled(pData[playerid][pFaction]))
		return Error(playerid, "Anda tidak tergabung dalam faction aktif.");
	if (!FactionRank_HasPermission(playerid, "service.radio"))
		return Error(playerid, "Rank Anda tidak memiliki permission service.radio.");
	if (isnull(params))
		return Usage(playerid, "/or [text]");
	new factionid = pData[playerid][pFaction];
	SendFactionMessage(factionid, COLOR_RADIO, "* (( %s: %s ))", pData[playerid][pName], params);
	return 1;
}
CMD:r(playerid, params[])
{
	new text[128], factionName[MAX_FACTION_NAME], bubble[160];
	if (!FactionCore_IsEnabled(pData[playerid][pFaction]))
		return Error(playerid, "Anda tidak tergabung dalam faction aktif.");
	if (!FactionRank_HasPermission(playerid, "service.radio"))
		return Error(playerid, "Rank Anda tidak memiliki permission service.radio.");
	if (pData[playerid][pInjured] != 0)
		return Error(playerid, "Kamu tidak bisa melakukan ini ketika sedang injured");
	if (GetSignalNearest(playerid) == 0)
		return Error(playerid, "Perangkat anda tidak mendapatkan sinyal di wilayah ini.");
	if (sscanf(params, "s[128]", text))
		return Usage(playerid, "/r(adio) [text]");
	FactionCore_GetName(pData[playerid][pFaction], factionName, sizeof(factionName));
	SendFactionMessage(pData[playerid][pFaction], COLOR_RADIO, "** [%s Radio] %s(%d) %s: %s", factionName, GetFactionRank(playerid), pData[playerid][pFactionRank], pData[playerid][pName], text);
	format(bubble, sizeof(bubble), "[<RADIO>] %s", text);
	SetPlayerChatBubble(playerid, bubble, COLOR_RADIO, 10.0, 3000);
	return 1;
}
CMD:od(playerid, params[])
{
	new text[128];
	if (!FactionCore_IsEnabled(pData[playerid][pFaction]))
		return Error(playerid, "Anda tidak tergabung dalam faction aktif.");
	if (!FactionRank_HasPermission(playerid, "service.radio"))
		return Error(playerid, "Rank Anda tidak memiliki permission service.radio.");
	if (sscanf(params, "s[128]", text))
		return Usage(playerid, "/od [text]");
	for (new factionid = 1; factionid <= MAX_FACTION_ID; factionid++)
	{
		if (FactionCore_IsEnabled(factionid))
			SendFactionMessage(factionid, 0xFFD7004A, "** (( %s: %s ))", pData[playerid][pName], text);
	}
	return 1;
}
CMD:d(playerid, params[])
{
	new text[128], factionName[MAX_FACTION_NAME], bubble[160];
	if (!FactionCore_IsEnabled(pData[playerid][pFaction]))
		return Error(playerid, "Anda tidak tergabung dalam faction aktif.");
	if (!FactionRank_HasPermission(playerid, "service.radio"))
		return Error(playerid, "Rank Anda tidak memiliki permission service.radio.");
	if (pData[playerid][pInjured] != 0)
		return Error(playerid, "Kamu tidak bisa melakukan ini ketika sedang injured");
	if (sscanf(params, "s[128]", text))
		return Usage(playerid, "/d [text]");
	FactionCore_GetName(pData[playerid][pFaction], factionName, sizeof(factionName));
	for (new factionid = 1; factionid <= MAX_FACTION_ID; factionid++)
	{
		if (FactionCore_IsEnabled(factionid))
			SendFactionMessage(factionid, 0xFFD7004A, "** [%s Departement] %s(%d) %s: %s", factionName, GetFactionRank(playerid), pData[playerid][pFactionRank], pData[playerid][pName], text);
	}
	format(bubble, sizeof(bubble), "[<DEPARTEMENT>] %s", text);
	SetPlayerChatBubble(playerid, bubble, 0xFFD7004A, 10.0, 3000);
	return 1;
}
CMD:m(playerid, params[])
{
	new factionName[MAX_FACTION_NAME];
	if (!FactionCore_IsEnabled(pData[playerid][pFaction]))
		return Error(playerid, "Anda tidak tergabung dalam faction aktif.");
	if (!FactionRank_HasPermission(playerid, "service.megaphone"))
		return Error(playerid, "Rank Anda tidak memiliki permission service.megaphone.");
	if (isnull(params))
		return Usage(playerid, "/m [text]");
	FactionCore_GetName(pData[playerid][pFaction], factionName, sizeof(factionName));
	SendNearbyMessage(playerid, 60.0, COLOR_YELLOW, "[%s Megaphone] %s says: %s", factionName, ReturnName(playerid), params);
	return 1;
}
CMD:gov(playerid, params[])
{
	new factionName[MAX_FACTION_NAME], message[1024];
	if (!FactionCore_IsEnabled(pData[playerid][pFaction]))
		return Error(playerid, "Anda tidak tergabung dalam faction aktif.");
	if (!FactionRank_HasPermission(playerid, "service.gov"))
		return Error(playerid, "Rank Anda tidak memiliki permission service.gov.");
	if (isnull(params))
		return Usage(playerid, "/gov [announcement]");
	FactionCore_GetName(pData[playerid][pFaction], factionName, sizeof(factionName));
	format(message, sizeof(message), "** %s: %s(%d) %s: %s **", factionName, GetFactionRank(playerid), pData[playerid][pFactionRank], pData[playerid][pName], params);
	SendClientMessageToAll(COLOR_WHITE, "|___________ Government News Announcement ___________|");
	SendClientMessageToAll(COLOR_YELLOW, message);
	return 1;
}

CMD:setrank(playerid, params[])
{
    new rankid, otherid;
    if (!FactionCore_CanManageRanks(playerid))
        return Error(playerid, "Rank Anda tidak memiliki permission member.setrank.");
    if (!FactionRank_RequireLoaded(playerid)) return 1;
    if (sscanf(params, "ud", otherid, rankid))
        return Usage(playerid, "/setrank [playerid/PartOfName] [rankid]");
    if (!IsPlayerConnected(otherid) || otherid == playerid)
        return Error(playerid, "Player tidak valid.");
    if (pData[otherid][pFaction] != pData[playerid][pFaction])
        return Error(playerid, "Player bukan anggota faction Anda.");
    if (FactionRank_FindIndex(pData[playerid][pFaction], rankid) == -1)
        return Error(playerid, "Rank ID tidak ditemukan pada faction Anda.");
    if (!FactionRank_IsSuperior(playerid, otherid))
        return Error(playerid, "Anda hanya dapat mengubah rank anggota dengan urutan lebih rendah.");
    if (FactionRank_GetOrder(pData[playerid][pFaction], rankid) >=
        FactionRank_GetOrder(pData[playerid][pFaction], pData[playerid][pFactionRank]))
        return Error(playerid, "Rank tujuan harus berada di bawah urutan rank Anda.");

    pData[otherid][pFactionRank] = rankid;
    UpdatePlayerData(otherid);
    Servers(playerid, "Rank %s diubah menjadi %s (ID %d).", pData[otherid][pName], GetFactionRank(otherid), rankid);
    Servers(otherid, "%s mengubah rank faction Anda menjadi %s.", pData[playerid][pName], GetFactionRank(otherid));
    return 1;
}

CMD:uninvite(playerid, params[])
{
    if (!pData[playerid][pOnDuty] || !FactionRank_HasPermission(playerid, "member.uninvite"))
        return Error(playerid, "Anda harus OnDuty dan memiliki permission member.uninvite.");
    if (!FactionRank_RequireLoaded(playerid)) return 1;
    new otherid;
    if (sscanf(params, "u", otherid))
        return Usage(playerid, "/uninvite [playerid/PartOfName]");
    if (!IsPlayerConnected(otherid) || otherid == playerid)
        return Error(playerid, "Player tidak valid.");
    if (pData[otherid][pFaction] != pData[playerid][pFaction])
        return Error(playerid, "Player bukan anggota faction Anda.");
    if (!FactionRank_IsSuperior(playerid, otherid))
        return Error(playerid, "Anda tidak dapat mengeluarkan anggota dengan rank setara atau lebih tinggi.");

    pData[otherid][pFaction] = 0;
    pData[otherid][pFactionRank] = 0;
    pData[otherid][pOnDuty] = 0;
    UpdatePlayerData(otherid);
    SetFactionColor(otherid);
    Servers(playerid, "Anda mengeluarkan %s dari faction.", pData[otherid][pName]);
    Servers(otherid, "%s mengeluarkan Anda dari faction.", pData[playerid][pName]);
    return 1;
}

CMD:invite(playerid, params[])
{
	if (!FactionCore_CanManageMembers(playerid))
		return Error(playerid, "Anda harus OnDuty dan memiliki permission member.invite.");
	if (!FactionCore_RequireLoaded(playerid)) return 1;

	new otherid;
	if (sscanf(params, "u", otherid))
		return Usage(playerid, "/invite [playerid/PartOfName]");
	if (!IsPlayerConnected(otherid) || otherid == playerid)
		return Error(playerid, "Player tidak valid.");
	if (!NearPlayer(playerid, otherid, 5.0))
		return Error(playerid, "Anda harus berada dekat dengan player tersebut.");
	if (pData[otherid][pFamily] != -1)
		return Error(playerid, "Player sudah bergabung dengan family.");
	if (pData[otherid][pFaction] != 0)
		return Error(playerid, "Player sudah bergabung dengan faction.");
	if (!FactionCore_IsEnabled(pData[playerid][pFaction]))
		return Error(playerid, "Faction Anda sedang tidak aktif.");
	if (pData[otherid][pFacOffer] != -1 && pData[otherid][pFacInviteExpire] > gettime())
		return Error(playerid, "Player masih memiliki undangan faction yang aktif.");

	pData[otherid][pFacInvite] = pData[playerid][pFaction];
	pData[otherid][pFacOffer] = playerid;
	pData[otherid][pFacOfferRegID] = pData[playerid][pID];
	pData[otherid][pFacInviteExpire] = gettime() + FACTION_INVITE_SECONDS;
	Servers(playerid, "Anda mengundang %s ke faction %s.", pData[otherid][pName], gFactionName[pData[playerid][pFaction]]);
	Info(otherid, "%s mengundang Anda ke faction %s. Ketik /accept faction atau /deny faction. Undangan berlaku 120 detik.", pData[playerid][pName], gFactionName[pData[playerid][pFaction]]);
	return 1;
}

CMD:locker(playerid, params[])
{
	if (FactionManagement_TryOpen(playerid)) return 1;
	if(pData[playerid][pFaction] < 1)
		if(pData[playerid][pVip] < 1)
			return Error(playerid, "You cant use this commands!");
		
	foreach(new lid : Lockers)
	{
        new bool:duplicateLocker;
        if (lData[lid][lType] > 0)
        {
            foreach(new otherlid : Lockers)
                if (otherlid < lid && lData[otherlid][lType] == lData[lid][lType]) duplicateLocker = true;
        }
        if (duplicateLocker) continue;
		if(IsPlayerInRangeOfPoint(playerid, 2.5, lData[lid][lPosX], lData[lid][lPosY], lData[lid][lPosZ]))
		{
			if(pData[playerid][pVip] > 0 && lData[lid][lType] == -1)
			{
				ShowPlayerDialog(playerid, DIALOG_LOCKERVIP, DIALOG_STYLE_LIST, "VIP Locker", "Health\nWeapons\nClothing\nVip Toys", "Okay", "Cancel");
			}
			else if(FactionCore_PlayerIsType(playerid, "SAPD") && FactionCore_CanShareType(pData[playerid][pFaction], lData[lid][lType]))
			{
				ShowPlayerDialog(playerid, DIALOG_LOCKERSAPD, DIALOG_STYLE_LIST, "SAPD Lockers", "Toggle Duty\nHealth\nArmour\nWeapons/Items\nClothing\nClothing War\nUniform", "Proceed", "Cancel");
			}
			else if(FactionCore_PlayerIsType(playerid, "SAGS") && FactionCore_CanShareType(pData[playerid][pFaction], lData[lid][lType]))
			{
				ShowPlayerDialog(playerid, DIALOG_LOCKERSAGS, DIALOG_STYLE_LIST, "SAGS Lockers", "Toggle Duty\nHealth\nArmour\nWeapons\nClothing\nUniform", "Proceed", "Cancel");
			}
			else if(FactionCore_PlayerIsType(playerid, "SAMD") && FactionCore_CanShareType(pData[playerid][pFaction], lData[lid][lType]))
			{
				ShowPlayerDialog(playerid, DIALOG_LOCKERSAMD, DIALOG_STYLE_LIST, "SAMD Lockers", "Toggle Duty\nHealth\nArmour\nWeapons/Items\nClothing\nUniform", "Proceed", "Cancel");
			}
			else if(FactionCore_PlayerIsType(playerid, "SANA") && FactionCore_CanShareType(pData[playerid][pFaction], lData[lid][lType]))
			{
				ShowPlayerDialog(playerid, DIALOG_LOCKERSANEW, DIALOG_STYLE_LIST, "SANA Lockers", "Toggle Duty\nHealth\nArmour\nWeapons\nClothing\nUniform", "Proceed", "Cancel");
			}
			else if(FactionCore_PlayerIsType(playerid, "SACF") && FactionCore_CanShareType(pData[playerid][pFaction], lData[lid][lType]))
			{
				ShowPlayerDialog(playerid, DIALOG_LOCKERSACF, DIALOG_STYLE_LIST, "SACF Lockers", "Toggle Duty\nHealth\nArmour\nWeapons\nClothing\nUniform", "Proceed", "Cancel");
			}
			else if(FactionCore_IsEnabled(pData[playerid][pFaction]) && FactionCore_CanShareType(pData[playerid][pFaction], lData[lid][lType]))
			{
				ShowPlayerDialog(playerid, DIALOG_FACTION_SKIN_LOCKER, DIALOG_STYLE_LIST, "Faction Locker", "Uniform", "Pilih", "Tutup");
			}
			else return Error(playerid, "You are not in this faction type!");
		}
	}
	return 1;
}

//SAPD Commands
CMD:sapdonline(playerid, params[])
{
	if(!FactionCore_PlayerIsType(playerid, "SAPD"))
        return Error(playerid, "Kamu harus menjadi police officer.");
	if(pData[playerid][pFactionRank] < 1)
		return Error(playerid, "Kamu harus memiliki peringkat tertinggi!");
		
	new duty[16], lstr[1024];
	format(lstr, sizeof(lstr), "Name\tRank\tStatus\tDuty Time\n");
	foreach(new i: Player)
	{
		if(FactionCore_PlayerIsType(i, "SAPD"))
		{
			switch(pData[i][pOnDuty])
			{
				case 0:
				{
					duty = "Off Duty";
				}
				case 1:
				{
					duty = ""BLUE_E"On Duty";
				}
			}
			format(lstr, sizeof(lstr), "%s%s(%d)\t%s(%d)\t%s\t%d detik", lstr, pData[i][pName], i, GetFactionRank(i), pData[i][pFactionRank], duty, pData[i][pOnDutyTime]);
			format(lstr, sizeof(lstr), "%s\n", lstr);
		}
	}
	format(lstr, sizeof(lstr), "%s\n", lstr);
	ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS, "SAPD Online", lstr, "Close", "");
	return 1;
}

CMD:flare(playerid, params[])
{
	if(!FactionCore_PlayerIsType(playerid, "SAPD"))
        return Error(playerid, "Kamu harus menjadi police officer.");
		
    new Float:x, Float:y, Float:z, Float:a;
    GetPlayerPos(playerid, x, y, z);
	GetPlayerFacingAngle(playerid, a);
	
	if(IsValidDynamicObject(pData[playerid][pFlare]))
		DestroyDynamicObject(pData[playerid][pFlare]);
		
	pData[playerid][pFlare] = CreateDynamicObject(18728, x, y, z-2.8, 0, 0, a-90);
	Info(playerid, "Flare: request backup is actived! /destroyflare to delete flare.");
	SendFactionMessage(1, COLOR_RADIO, "[FLARE] "WHITE_E"Officer %s has request a backup in near (%s).", ReturnName(playerid), GetLocation(x, y, z));
	SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s deployed a flare on the ground.", ReturnName(playerid));
    return 1;
}

CMD:destroyflare(playerid, params[])
{
	if(!FactionCore_PlayerIsType(playerid, "SAPD"))
        return Error(playerid, "Kamu harus menjadi police officer.");
		
	if(IsValidDynamicObject(pData[playerid][pFlare]))
		DestroyDynamicObject(pData[playerid][pFlare]);
	Info(playerid, "Your flare is deleted.");
	return 1;
}

alias:detain("undetain")
CMD:detain(playerid, params[])
{
    new vehicleid = GetNearestVehicleToPlayer(playerid, 3.0, false), otherid;

    if(!FactionCore_PlayerIsType(playerid, "SAPD"))
        return Error(playerid, "Kamu harus menjadi police officer.");
	
    if(sscanf(params, "u", otherid))
        return Usage(playerid, "/detain [playerid/PartOfName]");

    if(otherid == INVALID_PLAYER_ID)
        return Error(playerid, "That player is disconnected.");

    if(otherid == playerid)
        return Error(playerid, "You cannot detained yourself.");

    if(!NearPlayer(playerid, otherid, 5.0))
        return Error(playerid, "You must be near this player.");

    if(!pData[otherid][pCuffed])
        return Error(playerid, "The player is not cuffed at the moment.");

    if(vehicleid == INVALID_VEHICLE_ID)
        return Error(playerid, "You are not near any vehicle.");

    if(GetVehicleMaxSeats(vehicleid) < 2)
        return Error(playerid, "You can't detain that player in this vehicle.");

    if(IsPlayerInVehicle(otherid, vehicleid))
    {
        TogglePlayerControllable(otherid, 1);

        RemoveFromVehicle(otherid);
        SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s opens the door and pulls %s out the vehicle.", ReturnName(playerid), ReturnName(otherid));
    }
    else
    {
        new seatid = GetAvailableSeat(vehicleid, 2);

        if(seatid == -1)
            return Error(playerid, "There are no more seats remaining.");

        new
            string[64];

        format(string, sizeof(string), "You've been ~r~detained~w~ by %s.", ReturnName(playerid));
        TogglePlayerControllable(otherid, 0);

        //StopDragging(otherid);
        PutPlayerInVehicle(otherid, vehicleid, seatid);

        SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s opens the door and places %s into the vehicle.", ReturnName(playerid), ReturnName(otherid));
        InfoTD_MSG(otherid, 3500, string);
    }
    return 1;
}
CMD:cuff(playerid, params[])
{
	if(FactionCore_PlayerIsType(playerid, "SAPD") || FactionCore_PlayerIsType(playerid, "SAGS"))
	{
		if(!pData[playerid][pOnDuty])
			return Error(playerid, "You must on duty to use cuff.");
		
		new otherid;
		if(sscanf(params, "u", otherid))
			return Usage(playerid, "/cuff [playerid/PartOfName]");

		if(otherid == INVALID_PLAYER_ID)
			return Error(playerid, "That player is disconnected.");

		if(otherid == playerid)
			return Error(playerid, "You cannot handcuff yourself.");

		if(!NearPlayer(playerid, otherid, 5.0))
			return Error(playerid, "You must be near this player.");

		if(GetPlayerState(otherid) != PLAYER_STATE_ONFOOT)
			return Error(playerid, "The player must be onfoot before you can cuff them.");

		if(pData[otherid][pCuffed])
			return Error(playerid, "The player is already cuffed at the moment.");

		pData[otherid][pCuffed] = 1;
		SetPlayerSpecialAction(otherid, SPECIAL_ACTION_CUFFED);
		
		new mstr[128];
		format(mstr, sizeof(mstr), "You've been ~r~cuffed~w~ by %s.", ReturnName(playerid));
		InfoTD_MSG(otherid, 3500, mstr);

		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s tightens a pair of handcuffs on %s's wrists.", ReturnName(playerid), ReturnName(otherid));
	}
	else
	{
		return Error(playerid, "You not police/gov.");
	}
    return 1;
}

/*CMD:createlic(playerid, params[])
{
	if(FactionCore_PlayerIsType(playerid, "SAPD") || FactionCore_PlayerIsType(playerid, "SAGS"))
	{
		if(!pData[playerid][pOnDuty])
			return Error(playerid, "You must on duty to use create license.");
			
		new String[512], giveplayerid, type;
		if(sscanf(params, "ud", giveplayerid, type))
		{
			SendClientMessageEx(playerid, COLOR_WHITE, "KEGUNAAN: /createlic [playerid] [type]");
			SendClientMessageEx(playerid, COLOR_ORANGE, "Types: 1 = Trucker, 2 = Lumberjack");
			return 1;
		}

		if(!IsPlayerConnected(giveplayerid))
		{
			SendClientMessageEx(playerid, COLOR_ORANGE, "Invalid player specified.");
			return 1;
		}
		switch(type)
		{
		case 1:
			{
				if(pData[giveplayerid][pTruckLic] == 1)
				{
					SendClientMessageEx(playerid, COLOR_RED, "This player already has a Trucking license.");
					return 1;
				}
				format(String, sizeof(String), "You have given a Trucking license to %s.",GetPlayerName(giveplayerid));
				SendClientMessageEx(playerid, COLOR_WHITE, String);
				format(String, sizeof(String), "%s has given you a Trucking license.",ReturnName(playerid));
				SendClientMessageEx(giveplayerid, COLOR_WHITE, String);
				pData[playerid][pTruckLic] = 1;
				pData[playerid][pTruckLicTime] = gettime() + (15 * 86400);
				return 1;
			}
		case 2:
			{
				if(pData[giveplayerid][pLumberLic] == 1)
				{
					SendClientMessageEx(playerid, COLOR_RED, "This player already has a Lumberjack license.");
					return 1;
				}
				format(String, sizeof(String), "You have given a Lumberjack license to %s.",GetPlayerName(giveplayerid));
				SendClientMessageEx(playerid, COLOR_WHITE, String);
				format(String, sizeof(String), "%s has given you a Lumberjack license.",ReturnName(playerid));
				pData[playerid][pLumberLic] = 1;
				pData[playerid][pLumberLicTime] = gettime() + (15 * 86400);
				return 1;
			}
		default:
			{
				SendClientMessageEx(playerid, COLOR_WHITE, "Invalid license type! /givelicense [playerid] [type]");
				SendClientMessageEx(playerid, COLOR_ORANGE, "Types: 1 = Trucker, 2 = Lumberjack");
			}
		}
	}
	return 1;
}*/

CMD:takeweapon(playerid, params[])
{
	if(FactionCore_PlayerIsType(playerid, "SAPD"))
        return Error(playerid, "Kamu harus menjadi police officer.");
	{
		new otherid;
		if(sscanf(params, "u", playerid)) return Usage(playerid, "USAGE: /takeweapon [playerid/partofname]");

		if(IsPlayerConnected(playerid))
		{
			ResetPlayerWeaponsEx(playerid);
			Info(playerid, "You has taken gun from %s", pData[otherid][pName]);
			Info(otherid, "Officer %s has taken your gun.", pData[playerid][pName]);
		}
	}
	return 1;
}

CMD:uncuff(playerid, params[])
{
	if(FactionCore_PlayerIsType(playerid, "SAPD") || FactionCore_PlayerIsType(playerid, "SAGS"))
	{
	
		if(!pData[playerid][pOnDuty])
			return Error(playerid, "You must on duty to use cuff.");
		
		new otherid;
		if(sscanf(params, "u", otherid))
			return Usage(playerid, "/uncuff [playerid/PartOfName]");

		if(otherid == INVALID_PLAYER_ID)
			return Error(playerid, "That player is disconnected.");

		if(otherid == playerid)
			return Error(playerid, "You cannot uncuff yourself.");

		if(!NearPlayer(playerid, otherid, 5.0))
			return Error(playerid, "You must be near this player.");

		if(!pData[otherid][pCuffed])
			return Error(playerid, "The player is not cuffed at the moment.");

		static
			string[64];

		pData[otherid][pCuffed] = 0;
		SetPlayerSpecialAction(otherid, SPECIAL_ACTION_NONE);

		format(string, sizeof(string), "You've been ~g~uncuffed~w~ by %s.", ReturnName(playerid));
		InfoTD_MSG(otherid, 3500, string);

		SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s loosens the pair of handcuffs on %s's wrists.", ReturnName(playerid), ReturnName(otherid));
	}
	else
	{
		return Error(playerid, "You not police/gov.");
	}
    return 1;
}

CMD:release(playerid, params[])
{
	if(!FactionCore_PlayerIsType(playerid, "SAPD"))
        return Error(playerid, "Kamu harus menjadi police officer.");
	
	if(!IsPlayerInRangeOfPoint(playerid, 3.0, 1529.44, -1683.79, 5.89))
		return Error(playerid, "You must be near an arrest point.");

	new otherid;
	if(sscanf(params, "u", otherid))
	{
	    Usage(playerid, "/release <ID/Name>");
	    return true;
	}

    if(otherid == INVALID_PLAYER_ID)
        return Error(playerid, "Player tersebut belum masuk!");
	
	if(otherid == playerid)
		return Error(playerid, "You cant release yourself!");

	if(pData[otherid][pArrest] == 0)
	    return Error(playerid, "The player isn't in arrest!");

	pData[otherid][pArrest] = 0;
	pData[otherid][pArrestTime] = 0;
	SetPlayerInterior(otherid, 0);
	SetPlayerVirtualWorld(otherid, 0);
	SetPlayerPositionEx(otherid,  -1606.2198 ,718.9774 ,12.0896, 6.9493, 2000);
	SetPlayerSpecialAction(otherid, SPECIAL_ACTION_NONE);

	SendClientMessageToAllEx(COLOR_BLUE, "[PRISON]"WHITE_E"Officer %s telah membebaskan %s dari penjara.", ReturnName(playerid), ReturnName(otherid));
	return true;
}


CMD:arrest(playerid, params[])
{
    static
        denda,
		cellid,
        times,
		otherid;

    if(!FactionCore_PlayerIsType(playerid, "SAPD"))
        return Error(playerid, "Kamu harus menjadi police officer.");
		
	if(!IsPlayerInRangeOfPoint(playerid, 3.0, 1529.44, -1683.79, 5.89))
		return Error(playerid, "You must be near an arrest point.");

    if(sscanf(params, "uddd", otherid, cellid, times, denda))
        return Usage(playerid, "/arrest [playerid/PartOfName] [cell id] [minutes] [denda]");

    if(otherid == INVALID_PLAYER_ID || !NearPlayer(playerid, otherid, 5.0))
        return Error(playerid, "The player is disconnected or not near you.");
		
	/*if(otherid == playerid)
		return Error(playerid, "You cant arrest yourself!");*/

    if(times < 1 || times > 120)
        return Error(playerid, "The specified time can't be below 1 or above 120.");

    if(cellid < 1 || cellid > 4)
        return Error(playerid, "The specified cell id can't be below 1 or above 4.");

    if(denda < 100 || denda > 20000)
        return Error(playerid, "The specified denda can't be below 100 or above 20,000.");

    /*if(!IsPlayerNearArrest(playerid))
        return Error(playerid, "You must be near an arrest point.");*/

    GivePlayerMoneyEx(otherid, -denda);
    pData[otherid][pArrest] = cellid;
    pData[otherid][pArrestTime] = times * 60;

    SetPlayerArrest(otherid, cellid);

    SendClientMessageToAllEx(COLOR_BLUE, "[PRISON]"WHITE_E" %s telah ditangkap dan dipenjarakan oleh polisi selama %d hari dengan denda "GREEN_E"%s.", ReturnName(otherid), times, FormatMoney(denda));
    return 1;
}
