// Dynamic NEWS faction commands. Faction identity is verified against the database.
#define NEWS_ACT_BROADCAST 1
#define NEWS_ACT_TEXT 2
#define NEWS_ACT_INVITE 3
#define NEWS_ACT_REMOVE 4
#define NEWS_ACT_LIVE 5
#define NEWS_ACT_ONLINE 6
new NEWS_Action[MAX_PLAYERS], NEWS_DbId[MAX_PLAYERS], NEWS_Target[MAX_PLAYERS], NEWS_TargetDb[MAX_PLAYERS];
new NEWS_Text[MAX_PLAYERS][128];

stock News_Request(playerid,action,const text[],targetid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn])
        return Error(playerid,"Player tidak valid.");
    if(action!=NEWS_ACT_LIVE&&pData[playerid][pFaction]<1)
        return Error(playerid,"Kamu bukan anggota faction aktif.");
    if(action==NEWS_ACT_LIVE)
    {
        if(targetid==INVALID_PLAYER_ID||!IsPlayerConnected(targetid)||!pData[targetid][IsLoggedIn])
            return Error(playerid,"Host NEWS tidak ditemukan.");
    }
    NEWS_Action[playerid]=action;
    NEWS_DbId[playerid]=pData[playerid][pID];
    NEWS_Target[playerid]=targetid;
    NEWS_TargetDb[playerid]=(targetid!=INVALID_PLAYER_ID&&IsPlayerConnected(targetid))?pData[targetid][pID]:0;
    format(NEWS_Text[playerid],sizeof(NEWS_Text[]),"%s",text);
    new factionid=(action==NEWS_ACT_LIVE)?pData[targetid][pFaction]:pData[playerid][pFaction];
    new query[192];
    mysql_format(g_SQL,query,sizeof(query),"SELECT type,name FROM factions WHERE id=%d AND is_active=1 LIMIT 1",factionid);
    mysql_tquery(g_SQL,query,"News_OnFaction","dd",playerid,NEWS_DbId[playerid]);
    return 1;
}
forward News_OnFaction(playerid,dbid);
public News_OnFaction(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid||!pData[playerid][IsLoggedIn]) return 1;
    if(!cache_num_rows()) return Error(playerid,"Data faction NEWS tidak ditemukan.");
    new type[12],factionname[48];
    cache_get_value_name(0,"type",type,sizeof(type));
    cache_get_value_name(0,"name",factionname,sizeof(factionname));
    if(strcmp(type,"NEWS",true)!=0) return Error(playerid,"Command ini hanya tersedia untuk faction NEWS.");
    new action=NEWS_Action[playerid],targetid=NEWS_Target[playerid];
    if(action!=NEWS_ACT_LIVE&&!pData[playerid][pOnDuty])
        return Error(playerid,"Kamu harus On Duty untuk menggunakan layanan NEWS.");
    if(action==NEWS_ACT_LIVE)
    {
        if(!IsPlayerConnected(targetid)||pData[targetid][pID]!=NEWS_TargetDb[playerid]||
            !pData[targetid][pOnDuty]||!pData[targetid][pBroadcast]||pData[playerid][pNewsGuest]!=targetid)
            return Error(playerid,"Undangan LIVE sudah tidak aktif.");
        foreach(new i:Player)
            if(IsPlayerConnected(i))
                SendClientMessageEx(i,COLOR_LIGHTGREEN,"[%s] Guest %s: %s",factionname,ReturnName(playerid),NEWS_Text[playerid]);
        return 1;
    }
    switch(action)
    {
        case NEWS_ACT_BROADCAST:
        {
            if(!pData[playerid][pBroadcast])
            {
                pData[playerid][pBroadcast]=true;
                SendNearbyMessage(playerid,30.0,COLOR_PURPLE,"* %s memulai siaran NEWS.",ReturnName(playerid));
                Servers(playerid,"Siaran dimulai. Gunakan /bc [teks] untuk mengirim berita.");
            }
            else
            {
                pData[playerid][pBroadcast]=false;
                foreach(new i:Player) if(pData[i][pNewsGuest]==playerid) pData[i][pNewsGuest]=INVALID_PLAYER_ID;
                SendNearbyMessage(playerid,30.0,COLOR_PURPLE,"* %s mengakhiri siaran NEWS.",ReturnName(playerid));
                Servers(playerid,"Siaran NEWS dihentikan.");
            }
        }
        case NEWS_ACT_TEXT:
        {
            if(!pData[playerid][pBroadcast]) return Error(playerid,"Mulai siaran dengan /broadcast terlebih dahulu.");
            if(isnull(NEWS_Text[playerid])) return Error(playerid,"Teks berita kosong.");
            foreach(new i:Player)
            {
                if(strlen(NEWS_Text[playerid])>64)
                {
                    SendClientMessageEx(i,COLOR_ORANGE,"[%s] Reporter %s: %.64s",factionname,ReturnName(playerid),NEWS_Text[playerid]);
                    SendClientMessageEx(i,COLOR_ORANGE,"...%s",NEWS_Text[playerid][64]);
                }
                else SendClientMessageEx(i,COLOR_ORANGE,"[%s] Reporter %s: %s",factionname,ReturnName(playerid),NEWS_Text[playerid]);
            }
        }
        case NEWS_ACT_INVITE:
        {
            if(!pData[playerid][pBroadcast]) return Error(playerid,"Kamu harus sedang siaran untuk mengundang guest.");
            if(!IsPlayerConnected(targetid)||pData[targetid][pID]!=NEWS_TargetDb[playerid]||!NearPlayer(playerid,targetid,5.0))
                return Error(playerid,"Player target sudah tidak berada di dekatmu.");
            if(targetid==playerid||pData[targetid][pNewsGuest]!=INVALID_PLAYER_ID)
                return Error(playerid,"Player tersebut tidak dapat menjadi guest.");
            pData[targetid][pNewsGuest]=playerid;
            Info(playerid,"%s berhasil ditambahkan sebagai guest.",ReturnName(targetid));
            Info(targetid,"%s mengundangmu ke siaran LIVE. Gunakan /live [teks].",ReturnName(playerid));
        }
        case NEWS_ACT_REMOVE:
        {
            if(!pData[playerid][pBroadcast]) return Error(playerid,"Kamu harus sedang siaran untuk menghapus guest.");
            if(!IsPlayerConnected(targetid)||pData[targetid][pID]!=NEWS_TargetDb[playerid]||!NearPlayer(playerid,targetid,5.0))
                return Error(playerid,"Player target sudah tidak berada di dekatmu.");
            if(targetid==playerid||pData[targetid][pNewsGuest]!=playerid)
                return Error(playerid,"Player tersebut bukan guest siaranmu.");
            pData[targetid][pNewsGuest]=INVALID_PLAYER_ID;
            Info(playerid,"%s dikeluarkan dari siaran.",ReturnName(targetid));
            Info(targetid,"Undangan LIVE dari %s telah berakhir.",ReturnName(playerid));
        }
        case NEWS_ACT_ONLINE:
        {
            new list[4096],line[128],duty[16];
            format(list,sizeof(list),"Name\tRank\tStatus\tDuty Time\n");
            foreach(new i:Player)
            {
                if(pData[i][pFaction]!=pData[playerid][pFaction]) continue;
                format(duty,sizeof(duty),pData[i][pOnDuty]?"On Duty":"Off Duty");
                format(line,sizeof(line),"%s(%d)\t%s(%d)\t%s\t%d min\n",
                    pData[i][pName],i,GetFactionRank(i),pData[i][pFactionRank],duty,pData[i][pFactionDutyMinutes]);
                strcat(list,line,sizeof(list));
            }
            ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_TABLIST_HEADERS,factionname,list,"Close","");
        }
    }
    return 1;
}

new FC_AnnouncementText[MAX_PLAYERS][256];
forward FactionAnnouncement_OnName(playerid,playerdbid,factionid,mode);
stock FactionAnnouncement_Request(playerid,mode,const message[],color=COLOR_WHITE)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pFaction]<1) return 0;
    format(FC_AnnouncementText[playerid],256,"%s",message);
    SetPVarInt(playerid,"FC_ANNOUNCEMENT_COLOR",color);
    SetPVarInt(playerid,"FC_ANNOUNCEMENT_MODE",mode);
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT COALESCE(NULLIF(shortname,''),type) AS shortname FROM factions WHERE id=%d AND is_active=1 LIMIT 1",
        pData[playerid][pFaction]);
    mysql_tquery(g_SQL,query,"FactionAnnouncement_OnName","dddd",playerid,pData[playerid][pID],pData[playerid][pFaction],mode);
    return 1;
}
public FactionAnnouncement_OnName(playerid,playerdbid,factionid,mode)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pID]!=playerdbid||
        pData[playerid][pFaction]!=factionid||GetPVarInt(playerid,"FC_ANNOUNCEMENT_MODE")!=mode) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows()) return Error(playerid,"Short Name faction gagal dimuat dari database.");
    new shortname[20],message[256],color=GetPVarInt(playerid,"FC_ANNOUNCEMENT_COLOR");
    cache_get_value_name(0,"shortname",shortname,sizeof(shortname));
    format(message,sizeof(message),"%s",FC_AnnouncementText[playerid]);
    if(mode==1)
    {
        new out[512];
        format(out,sizeof(out),"** %s: %s(%d) %s: %s **",shortname,GetFactionRank(playerid),pData[playerid][pFactionRank],pData[playerid][pName],message);
        SendClientMessageToAll(COLOR_WHITE,"|___________ Faction Announcement ___________|");
        SendClientMessageToAll(color,out);
    }
    else if(mode==2)
    {
        foreach(new i:Player)
        {
            if(pData[i][pFaction]<=0||Faction_IsType(i,"RESTO")) continue;
            SendClientMessageEx(i,0xFFD7004A,"** [%s Department] %s(%d) %s: %s",shortname,GetFactionRank(playerid),pData[playerid][pFactionRank],pData[playerid][pName],message);
        }
        new bubble[192];
        format(bubble,sizeof(bubble),"[<DEPARTMENT>]\n* %s *",message);
        SetPlayerChatBubble(playerid,bubble,0xFFD7004A,10.0,3000);
    }
    else if(mode==3)
        SendNearbyMessage(playerid,60.0,COLOR_YELLOW,"[%s Megaphone] %s says: %s",shortname,ReturnName(playerid),message);
    FC_AnnouncementText[playerid][0]=EOS;
    DeletePVar(playerid,"FC_ANNOUNCEMENT_COLOR");
    DeletePVar(playerid,"FC_ANNOUNCEMENT_MODE");
    return 1;
}

//-----------[ Faction Commands ]------------
CMD:factionhelp(playerid)
{
	if(Faction_IsType(playerid,"PD"))
	{
		new str[3500];
		strcat(str, ""BLUE_E"SAPD: /locker /or (/r)adio /od /d(epartement) (/gov)ernment (/m)egaphone /invite /uninvite /setrank\n");
		strcat(str, ""WHITE_E"SAPD: /sapdonline /(un)cuff /tazer /detain /arrest /release /flare /destroyflare /checkveh /takedl\n");
		strcat(str, ""BLUE_E"SAPD: /takemarijuana /spike /destroyspike /destroyallspike /findphone /pservice /fservice /giveweaplic /takeweaplic\n");
		strcat(str, ""BLUE_E"SAPD: /impoundpv /unimpoundpv /pmdc /giveinvoice /invoiceinfo /togspeedcam /takeweapon /roadblock\n");
		strcat(str, ""WHITE_E"Fasilitas: /locker /management /fconfig /fguntable /fgarage /fbroke /fdespawn /frepair /salary /publicservice /fservice /factionhelp\nNOTE: Gaji masuk otomatis ke Paycheck App dan dapat dicairkan setelah 30 menit (wajib memiliki rekening).\n");
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"SAPD", str, "Close", "");
	}
	else if(Faction_IsType(playerid,"GOV"))
	{
		new str[3500];
		strcat(str, ""LB_E"SAGS: /locker /or (/r)adio /od /d(epartement) (/gov)ernment (/m)egaphone /invite /uninvite /setrank\n");
		strcat(str, ""WHITE_E"SAGS: /sagsonline /(un)cuff /sealbisnis /sealhouse /giveinvoice /invoiceinfo\n");
		strcat(str, ""WHITE_E"Fasilitas: /locker /management /fconfig /fgarage /fbroke /fdespawn /frepair /salary /publicservice /fservice /factionhelp\nNOTE: Gaji masuk otomatis ke Paycheck App dan dapat dicairkan setelah 30 menit (wajib memiliki rekening).\n");
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"SAGS", str, "Close", "");
	}
	else if(Faction_IsType(playerid,"MD"))
	{
		new str[3500];
		strcat(str, ""PINK_E"SAMD: /locker /or (/r)adio /od /d(epartement) (/gov)ernment (/m)egaphone /invite /uninvite /setrank\n");
		strcat(str, ""WHITE_E"SAMD: /samdonline /loadinjured /dropinjured /ems /healbone /revive /salve /rehab /emdc /fdrugtable /giveinvoice /invoiceinfo\n");
		strcat(str, ""WHITE_E"Fasilitas: /locker /management /fconfig /fdrugtable /fgarage /fbroke /fdespawn /frepair /salary /publicservice /fservice /factionhelp\nNOTE: Gaji masuk otomatis ke Paycheck App dan dapat dicairkan setelah 30 menit (wajib memiliki rekening).\n");
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"SAMD", str, "Close", "");
	}
	else if(Faction_IsType(playerid,"NEWS"))
	{
		new str[3500];
		strcat(str, ""ORANGE_E"SANA: /locker /or (/r)adio /od /d(epartement) (/gov)ernment (/m)egaphone /invite /uninvite /setrank\n");
		strcat(str, ""WHITE_E"SANA: /sanaonline /broadcast /bc /live /inviteguest /removeguest /giveinvoice /invoiceinfo\n");
		strcat(str, ""WHITE_E"Fasilitas: /locker /management /fgarage /fbroke /fdespawn /frepair /salary /publicservice /fservice /factionhelp\nNOTE: Gaji masuk otomatis ke Paycheck App dan dapat dicairkan setelah 30 menit (wajib memiliki rekening).\n");
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"SANEWS", str, "Close", "");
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
	if(!Faction_IsType(playerid,"GOV"))
		return Error(playerid, "Kamu bukan anggota SAGS!");

	if(pData[playerid][pFactionRank] < 3)
		return Error(playerid, "Hanya SAGS level 2 keatas yang bisa melakukan ini!");
	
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
	if(!Faction_IsType(playerid,"GOV"))
		return Error(playerid, "Kamu bukan anggota SAGS!");

	if(pData[playerid][pFactionRank] < 3)
		return Error(playerid, "Hanya SAGS level 2 keatas yang bisa melakukan ini!");
	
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
	if(!Faction_IsType(playerid,"GOV"))
		return Error(playerid, "Kamu bukan anggota SAGS!");

	if(pData[playerid][pFactionRank] < 3)
		return Error(playerid, "Hanya SAGS level 2 keatas yang bisa melakukan ini!");
	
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
	if(!Faction_IsType(playerid,"PD"))
    	return Error(playerid, "Kamu harus menjadi police officer.");

    if(pData[playerid][pFactionRank] < 2)
    	return Error(playerid,"Hanya rank 2-5 yang bisa menggunakan ini");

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
	if(!Faction_IsType(playerid,"PD"))
    	return Error(playerid, "Kamu harus menjadi police officer.");

    if(pData[playerid][pFactionRank] < 2)
    	return Error(playerid,"Hanya rank 2-5 yang bisa menggunakan ini");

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

	if(!Faction_IsType(playerid,"PD"))
    	return Error(playerid, "Kamu harus menjadi police officer.");

    if(pData[playerid][pFactionRank] < 2)
    	return Error(playerid,"Hanya rank 2-5 yang bisa menggunakan ini");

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

	if(!Faction_IsType(playerid,"PD"))
    	return Error(playerid, "Kamu harus menjadi police officer.");

    if(pData[playerid][pFactionRank] < 3)
    	return Error(playerid,"Hanya rank 3-5 yang bisa menggunakan ini");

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
    #pragma unused params
    return FactionServices_OpenPoint(playerid);
}

CMD:or(playerid,params[])
{
    new text[128];
    if(pData[playerid][pFaction]<=0) return Error(playerid,"Kamu bukan anggota faction.");
    if(sscanf(params,"s[128]",text)) return Usage(playerid,"/or [text]");
    if(strlen(text)>128) return Error(playerid,"Text maksimal 128 karakter.");
    SendFactionMessage(pData[playerid][pFaction],COLOR_RADIO,"* (( %s: %s ))",pData[playerid][pName],text);
    return 1;
}

CMD:r(playerid,params[])
{
    new text[128],mstr[512],facname[24];
    if(pData[playerid][pFaction]<=0) return Error(playerid,"Kamu bukan anggota faction.");
    if(pData[playerid][pInjured]) return Error(playerid,"Kamu tidak bisa melakukan ini ketika sedang injured.");
    if(GetSignalNearest(playerid)==0) return Error(playerid,"Perangkat anda tidak mendapatkan sinyal di wilayah ini.");
    if(sscanf(params,"s[128]",text)) return Usage(playerid,"/r [text]");
    if(strlen(text)>128) return Error(playerid,"Text maksimal 128 karakter.");
    format(facname,sizeof(facname),"%s",pData[playerid][pFactionType]);
    if(!facname[0]) format(facname,sizeof(facname),"Faction");
    SendFactionMessage(pData[playerid][pFaction],COLOR_RADIO,"** [%s Radio] %s(%d) %s: %s",facname,GetFactionRank(playerid),pData[playerid][pFactionRank],pData[playerid][pName],text);
    format(mstr,sizeof(mstr),"[<RADIO>]\n* %s *",text);
    SetPlayerChatBubble(playerid,mstr,COLOR_RADIO,10.0,3000);
    return 1;
}

CMD:od(playerid,params[])
{
    new text[128];
    if(pData[playerid][pFaction]<=0) return Error(playerid,"Kamu bukan anggota faction.");
    if(sscanf(params,"s[128]",text)) return Usage(playerid,"/od [text]");
    if(strlen(text)>128) return Error(playerid,"Text maksimal 128 karakter.");
    foreach(new i:Player)
    {
        if(pData[i][pFaction]<=0||Faction_IsType(i,"RESTO")) continue;
        SendClientMessageEx(i,0xFFD7004A,"** (( %s: %s ))",pData[playerid][pName],text);
    }
    return 1;
}

CMD:d(playerid,params[])
{
    new text[128];
    if(pData[playerid][pFaction]<=0) return Error(playerid,"Kamu bukan anggota faction.");
    if(pData[playerid][pInjured]) return Error(playerid,"Kamu tidak bisa melakukan ini ketika sedang injured.");
    if(sscanf(params,"s[128]",text)) return Usage(playerid,"/d [text]");
    if(strlen(text)>128) return Error(playerid,"Text maksimal 128 karakter.");
    return FactionAnnouncement_Request(playerid,2,text);
}

CMD:m(playerid,params[])
{
    if(pData[playerid][pFaction]<=0) return Error(playerid,"Kamu bukan anggota faction.");
    if(isnull(params)) return Usage(playerid,"/m [text]");
    if(strlen(params)>64) return Error(playerid,"Text maksimal 64 karakter.");
    return FactionAnnouncement_Request(playerid,3,params,COLOR_YELLOW);
}

CMD:gov(playerid,params[])
{
    new color=COLOR_WHITE;
    if(pData[playerid][pFaction]<=0) return Error(playerid,"Kamu bukan anggota faction.");
    if(pData[playerid][pFactionRank]<5) return Error(playerid,"Minimal rank 5 untuk pengumuman faction.");
    if(isnull(params)) return Usage(playerid,"/gov [announcement]");
    if(strlen(params)>240) return Error(playerid,"Pengumuman maksimal 240 karakter.");
    if(Faction_IsType(playerid,"PD")) color=COLOR_BLUE;
    else if(Faction_IsType(playerid,"GOV")) color=COLOR_LBLUE;
    else if(Faction_IsType(playerid,"MD")) color=COLOR_PINK2;
    else if(Faction_IsType(playerid,"NEWS")) color=COLOR_ORANGE2;
    else if(Faction_IsType(playerid,"RESTO")) color=COLOR_GREEN;
    else return Error(playerid,"Tipe faction tidak valid.");
    return FactionAnnouncement_Request(playerid,1,params,color);
}

CMD:setrank(playerid, params[])
{
    #pragma unused params
    return FC_OpenMemberMgmt(playerid);
}

CMD:uninvite(playerid, params[])
{
    #pragma unused params
    return FC_OpenMemberMgmt(playerid);
}

CMD:invite(playerid, params[])
{
    return FactionCore_OpenInvite(playerid);
}

CMD:locker(playerid, params[])
{
    if(pData[playerid][pFaction]>0)
        return FactionCore_OpenLocker(playerid);
    if(pData[playerid][pVip]<1)
        return Error(playerid,"You cant use this commands!");
    foreach(new lid : Lockers)
    {
        if(IsPlayerInRangeOfPoint(playerid,2.5,lData[lid][lPosX],lData[lid][lPosY],lData[lid][lPosZ])
            && pData[playerid][pVip]>0 && lData[lid][lType]==6)
        {
            ShowPlayerDialog(playerid,DIALOG_LOCKERVIP,DIALOG_STYLE_LIST,"VIP Locker","Health\nWeapons\nClothing\nVip Toys","Okay","Cancel");
            return 1;
        }
    }
    return Error(playerid,"Locker tidak ditemukan di dekatmu.");
}

//SAPD Commands
CMD:sapdonline(playerid, params[])
{
	if(!Faction_IsType(playerid,"PD"))
        return Error(playerid, "Kamu harus menjadi police officer.");
	if(pData[playerid][pFactionRank] < 1)
		return Error(playerid, "Kamu harus memiliki peringkat tertinggi!");
		
	new duty[16], lstr[1024];
	format(lstr, sizeof(lstr), "Name\tRank\tStatus\tDuty Time\n");
	foreach(new i: Player)
	{
		if(pData[i][pFaction] == pData[playerid][pFaction])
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
	if(!Faction_IsType(playerid,"PD"))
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
	if(!Faction_IsType(playerid,"PD"))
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

    if(!Faction_IsType(playerid,"PD"))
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
	if(Faction_IsType(playerid,"PD") || Faction_IsType(playerid,"GOV"))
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
	if(Faction_IsType(playerid,"PD") || Faction_IsType(playerid,"GOV"))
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

CMD:takeweapon(playerid,params[])
{
    new otherid;
    if(!Faction_IsType(playerid,"PD")||!pData[playerid][pOnDuty])
        return Error(playerid,"Hanya petugas PD On Duty yang dapat mengambil senjata.");
    if(sscanf(params,"u",otherid)) return Usage(playerid,"/takeweapon [playerid]");
    if(otherid==INVALID_PLAYER_ID||!IsPlayerConnected(otherid))
        return Error(playerid,"Player tidak ditemukan.");
    if(otherid==playerid) return Error(playerid,"Tidak dapat mengambil senjata sendiri.");
    if(GetPlayerVirtualWorld(playerid)!=GetPlayerVirtualWorld(otherid)||
        GetPlayerInterior(playerid)!=GetPlayerInterior(otherid))
        return Error(playerid,"Player harus berada di lokasi yang sama.");
    new Float:x,Float:y,Float:zpos;
    GetPlayerPos(otherid,x,y,zpos);
    if(!IsPlayerInRangeOfPoint(playerid,5.0,x,y,zpos))
        return Error(playerid,"Player harus berada dalam jarak 5 meter.");
    ResetPlayerWeaponsEx(otherid);
    Info(playerid,"Senjata %s berhasil disita.",pData[otherid][pName]);
    Info(otherid,"Petugas %s telah menyita senjatamu.",pData[playerid][pName]);
    return 1;
}

CMD:uncuff(playerid, params[])
{
	if(Faction_IsType(playerid,"PD") || Faction_IsType(playerid,"GOV"))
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

#define FA_ARREST_USE 1
#define FA_RELEASE_USE 2
new FA_ArrestTarget[MAX_PLAYERS],FA_ArrestTargetDbId[MAX_PLAYERS],FA_ArrestCell[MAX_PLAYERS],FA_ArrestTime[MAX_PLAYERS],FA_ArrestFine[MAX_PLAYERS];
new FA_ReleaseTarget[MAX_PLAYERS],FA_ReleaseTargetDbId[MAX_PLAYERS];

forward FA_CheckArrestPoint(playerid,callback[]);
stock FA_RequestArrestPermission(playerid,action)
{
    if(!Faction_IsType(playerid,"PD")) return Error(playerid,"Kamu harus menjadi anggota SAPD.");
    if(!pData[playerid][pOnDuty]) return Error(playerid,"Kamu harus On Duty untuk menggunakan Arrest Point.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT Faction_HasPermission(%d,%d,'arrest.use') AS allowed",
        pData[playerid][pFaction],pData[playerid][pFactionRank]);
    mysql_tquery(g_SQL,query,"FA_OnArrestPermission","ddddd",
        playerid,pData[playerid][pID],pData[playerid][pFaction],pData[playerid][pFactionRank],action);
    return 1;
}
forward FA_OnArrestPermission(playerid,playerdbid,factionid,ranklevel,action);
public FA_OnArrestPermission(playerid,playerdbid,factionid,ranklevel,action)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        pData[playerid][pFaction]!=factionid||pData[playerid][pFactionRank]!=ranklevel) return 1;
    if(!Faction_IsType(playerid,"PD")||!pData[playerid][pOnDuty])
        return Error(playerid,"Status SAPD atau On Duty berubah. Ulangi perintah.");
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memeriksa permission arrest.use.");
    new allowed;
    if(!cache_num_rows()) return Error(playerid,"Permission arrest.use belum tersedia. Jalankan migrasi faction arrest permission.");
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed) return Error(playerid,"Rank kamu tidak memiliki permission arrest.use.");
    if(action==FA_ARREST_USE) return FA_CheckArrestPoint(playerid,"FA_OnArrestPoint");
    if(action==FA_RELEASE_USE) return FA_CheckArrestPoint(playerid,"FA_OnReleasePoint");
    return 1;
}
stock FA_CheckArrestPoint(playerid,callback[])
{
    new query[512],Float:x,Float:y,Float:z;
    if(!Faction_IsType(playerid,"PD")) return Error(playerid,"Kamu harus menjadi anggota SAPD.");
    if(!pData[playerid][pOnDuty]) return Error(playerid,"Kamu harus On Duty untuk menggunakan Arrest Point.");
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id FROM faction_points WHERE faction_id=%d AND point_type='arrest' AND world=%d AND interior=%d AND POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2)<=64.0 LIMIT 1",
        pData[playerid][pFaction],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z);
    mysql_tquery(g_SQL,query,callback,"dd",playerid,pData[playerid][pID]);
    return 1;
}
CMD:release(playerid, params[])
{
    new otherid;
    if(sscanf(params,"u",otherid)) return Usage(playerid,"/release <ID/Name>");
    if(otherid==INVALID_PLAYER_ID) return Error(playerid,"Player tersebut belum masuk!");
    if(otherid==playerid) return Error(playerid,"You cant release yourself!");
    if(pData[otherid][pArrest]==0) return Error(playerid,"The player isn't in arrest!");
    FA_ReleaseTarget[playerid]=otherid;
    FA_ReleaseTargetDbId[playerid]=pData[otherid][pID];
    return FA_RequestArrestPermission(playerid,FA_RELEASE_USE);
}
forward FA_OnReleasePoint(playerid,playerdbid);
public FA_OnReleasePoint(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(!Faction_IsType(playerid,"PD")||!pData[playerid][pOnDuty]) return Error(playerid,"Status SAPD atau On Duty berubah.");
    if(mysql_errno(g_SQL)) return Error(playerid,"Database arrest point gagal dibaca.");
    if(!cache_num_rows()) return Error(playerid,"Kamu harus berada di Arrest Point faction.");
    new otherid=FA_ReleaseTarget[playerid];
    if(!IsPlayerConnected(otherid)||pData[otherid][pID]!=FA_ReleaseTargetDbId[playerid]||pData[otherid][pArrest]==0)
        return Error(playerid,"Target sudah tidak berada dalam tahanan atau sesi pemain berubah.");
    pData[otherid][pArrest]=0;
    pData[otherid][pArrestTime]=0;
    SetPlayerInterior(otherid,0);
    SetPlayerVirtualWorld(otherid,0);
    SetPlayerPositionEx(otherid,-1606.2198,718.9774,12.0896,6.9493,2000);
    SetPlayerSpecialAction(otherid,SPECIAL_ACTION_NONE);
    SendClientMessageToAllEx(COLOR_BLUE,"[PRISON]"WHITE_E"Officer %s telah membebaskan %s dari penjara.",ReturnName(playerid),ReturnName(otherid));
    return 1;
}
CMD:arrest(playerid, params[])
{
    new otherid,cellid,times,denda;
    if(sscanf(params,"uddd",otherid,cellid,times,denda))
        return Usage(playerid,"/arrest [playerid/PartOfName] [cell id] [minutes] [denda]");
    if(otherid==INVALID_PLAYER_ID||!NearPlayer(playerid,otherid,5.0))
        return Error(playerid,"The player is disconnected or not near you.");
    if(times<1||times>120) return Error(playerid,"The specified time can't be below 1 or above 120.");
    if(cellid<1||cellid>4) return Error(playerid,"The specified cell id can't be below 1 or above 4.");
    if(denda<100||denda>20000) return Error(playerid,"The specified denda can't be below 100 or above 20,000.");
    if(pData[otherid][pArrest]>0) return Error(playerid,"Player tersebut sudah berada dalam tahanan.");
    FA_ArrestTarget[playerid]=otherid;
    FA_ArrestTargetDbId[playerid]=pData[otherid][pID];
    FA_ArrestCell[playerid]=cellid;
    FA_ArrestTime[playerid]=times;
    FA_ArrestFine[playerid]=denda;
    return FA_RequestArrestPermission(playerid,FA_ARREST_USE);
}
forward FA_OnArrestPoint(playerid,playerdbid);
public FA_OnArrestPoint(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(!Faction_IsType(playerid,"PD")||!pData[playerid][pOnDuty]) return Error(playerid,"Status SAPD atau On Duty berubah.");
    if(mysql_errno(g_SQL)) return Error(playerid,"Database arrest point gagal dibaca.");
    if(!cache_num_rows()) return Error(playerid,"Kamu harus berada di Arrest Point faction.");
    new otherid=FA_ArrestTarget[playerid],cellid=FA_ArrestCell[playerid],times=FA_ArrestTime[playerid],denda=FA_ArrestFine[playerid];
    if(!IsPlayerConnected(otherid)||pData[otherid][pID]!=FA_ArrestTargetDbId[playerid]||!NearPlayer(playerid,otherid,5.0))
        return Error(playerid,"Target sudah tidak berada di dekatmu atau sesi pemain berubah.");
    if(pData[otherid][pArrest]>0) return Error(playerid,"Target sudah berada dalam tahanan.");
    GivePlayerMoneyEx(otherid,-denda);
    pData[otherid][pArrest]=cellid;
    pData[otherid][pArrestTime]=times*60;
    SetPlayerArrest(otherid,cellid);
    FactionServicePoints_Award(playerid,"arrest");
    SendClientMessageToAllEx(COLOR_BLUE,"[PRISON]"WHITE_E" %s telah ditangkap dan dipenjarakan oleh polisi selama %d menit dengan denda "GREEN_E"%s.",ReturnName(otherid),times,FormatMoney(denda));
    return 1;
}

CMD:findphone(playerid, params[])
{
	if(!Faction_IsType(playerid,"PD"))
		return Error(playerid, "Kamu harus menjadi police officer.");

	new otherid;
	if(sscanf(params, "u", otherid))
	{
	    Usage(playerid, "/findphone <ID/Name>");
	    return true;
	}

	if(pData[playerid][pSuspectTimer] > 1)
		return Error(playerid, "Anad harus menunggu %d detik untuk melanjutkan GetLoc",pData[playerid][pSuspectTimer]);

    if(otherid == INVALID_PLAYER_ID)
        return Error(playerid, "Player tersebut belum masuk!");
	
	if(otherid == playerid)
		return Error(playerid, "You cant getloc yourself!");

	if(pData[otherid][pPhone] == 0) return Error(playerid, "Player tersebut belum memiliki Ponsel");
	if(pData[otherid][pUsePhone] == 0) return Error(playerid, "Tidak dapat mendeteksi lokasi, Ponsel tersebut yang dituju sedang Offline");

    new zone[MAX_ZONE_NAME];
	GetPlayer3DZone(otherid, zone, sizeof(zone));
	new Float:sX, Float:sY, Float:sZ;
	GetPlayerPos(otherid, sX, sY, sZ);
	SetPlayerCheckpoint(playerid, sX, sY, sZ, 5.0);
	Info(playerid, "Target Nama : %s", pData[otherid][pName]);
	Info(playerid, "Target Akun Twitter : %s", pData[otherid][pTwittername]);
	Info(playerid, "Lokasi : %s", zone);
	Info(playerid, "Nomer Telepon : %d", pData[otherid][pPhone]);
	return 1;
}

/*CMD:su(playerid, params[])
{
	new crime[64];
	if(sscanf(params, "us[64]", otherid, crime)) return Usage(playerid, "(/su)spect [playerid] [crime discription]");

	if (Faction_IsType(playerid,"PD") || Faction_IsType(playerid,"GOV"))
	{
		if(IsPlayerConnected(otherid))
		{
			if(otherid != INVALID_PLAYER_ID)
			{
				if(otherid == playerid)
				{
					Error(playerid, COLOR_GREY, "Kamu tidak dapat mensuspek dirimu!");
					return 1;
				}
				if(pData[playerid][pFaction] > 0)
				{
					Error(playerid, COLOR_GREY, "Tidak dapat mensuspek fraksi!");
					return 1;
				}
				WantedPoints[otherid] += 1;
				pData[playerid][pSuspect] = 1;
				SetPlayerCriminal(otherid,playerid, crime);
				return 1;
			}
		}
		else
		{
			Error(playerid, "Invalid player specified.");
			return 1;
		}
	}
	else
	{
		Error(playerid, "   You are not a Cop/Gov!");
	}
	return 1;
}*/

CMD:ticket(playerid, params[])
{
	if(!Faction_IsType(playerid,"PD"))
			return Error(playerid, "Kamu harus menjadi sapd officer.");
	
	new vehid, ticket;
	if(sscanf(params, "dd", vehid, ticket))
		return Usage(playerid, "/ticket [vehid] [ammount] | /checkveh - for find vehid");
	
	if(vehid == INVALID_VEHICLE_ID || !IsValidVehicle(vehid))
		return Error(playerid, "Invalid id");
	
	if(ticket < 0 || ticket > 500)
		return Error(playerid, "Ammount max of ticket is $1 - $500!");
	
	new nearid = GetNearestVehicleToPlayer(playerid, 5.0, false);
	
	foreach(new ii : PVehicles)
	{
		if(vehid == pvData[ii][cVeh])
		{
			if(vehid == nearid)
			{
				if(pvData[ii][cTicket] >= 2000)
					return Error(playerid, "Kendaraan ini sudah mempunyai terlalu banyak ticket!");
					
				pvData[ii][cTicket] += ticket;
				Info(playerid, "Anda telah menilang kendaraan %s(id: %d) dengan denda sejumlah "RED_E"%s", GetVehicleName(vehid), vehid, FormatMoney(ticket));
				return 1;
			}
			else return Error(playerid, "Anda harus berada dekat dengan kendaraan tersebut!");
		}
	}
	return 1;
}

CMD:checkveh(playerid, params[])
{
	if(!Faction_IsType(playerid,"PD"))
		if(pData[playerid][pAdmin] < 1)
			return Error(playerid, "Kamu harus menjadi sapd officer.");
		
	static carid = -1;
	new vehicleid = GetNearestVehicleToPlayer(playerid, 3.0, false);

	if(vehicleid == INVALID_VEHICLE_ID || !IsValidVehicle(vehicleid))
		return Error(playerid, "You not in near any vehicles.");
	
	if((carid = Vehicle_Nearest(playerid)) != -1)
	{
		new query[128];
		mysql_format(g_SQL, query, sizeof(query), "SELECT username FROM players WHERE reg_id='%d'", pvData[carid][cOwner]);
		mysql_query(g_SQL, query);
		new rows = cache_num_rows();
		if(rows) 
		{
			new owner[32];
			cache_get_value_index(0, 0, owner);
			
			if(strcmp(pvData[carid][cPlate], "None"))
			{
				Info(playerid, "ID: %d | Model: %s | Owner: %s | Plate: %s | Plate Time: %s", vehicleid, GetVehicleName(vehicleid), owner, pvData[carid][cPlate], ReturnTimelapse(gettime(), pvData[carid][cPlateTime]));
			}
			else
			{
				Info(playerid, "ID: %d | Model: %s | Owner: %s | Plate: None | Plate Time: None", vehicleid, GetVehicleName(vehicleid), owner);
			}
		}
		else
		{
			Error(playerid, "This vehicle no owned found!");
			return 1;
		}
	}
	else
	{
		Error(playerid, "You are not in near owned private vehicle.");
		return 1;
	}	
	return 1;
}


CMD:takemarijuana(playerid, params[])
{
	if(!Faction_IsType(playerid,"PD"))
        return Error(playerid, "Kamu harus menjadi sapd officer.");
	if(pData[playerid][pFactionRank] < 1)
		return Error(playerid, "You must be 1 rank level!");

	new otherid;
	if(sscanf(params, "u", otherid))
	{
	    Usage(playerid, "/takemarijuana <ID/Name> | Melenyapkan Marijuana");
	    return true;
	}

	if(!IsPlayerConnected(otherid) || otherid == INVALID_PLAYER_ID)
        return Error(playerid, "Player tersebut belum masuk!");

 	if(!NearPlayer(playerid, otherid, 4.0))
        return Error(playerid, "The specified player is disconnected or not near you.");
		
	pData[otherid][pMarijuana] = 0;
	Info(playerid, "Anda telah mengambil semua marijuana milik %s.", ReturnName(otherid));
	Info(otherid, "Officer %s telah mengambil semua marijuana milik anda", ReturnName(playerid));
	return 1;
}

CMD:takedl(playerid, params[])
{
	if(!Faction_IsType(playerid,"PD"))
        return Error(playerid, "Kamu harus menjadi sapd officer.");
	if(pData[playerid][pFactionRank] < 2)
		return Error(playerid, "You must be 2 rank level!");

	new otherid;
	if(sscanf(params, "u", otherid))
	{
	    Usage(playerid, "/takedl <ID/Name> | Tilang Driving License(SIM)");
	    return true;
	}

	if(!IsPlayerConnected(otherid) || otherid == INVALID_PLAYER_ID)
        return Error(playerid, "Player tersebut belum masuk!");

 	if(!NearPlayer(playerid, otherid, 4.0))
        return Error(playerid, "The specified player is disconnected or not near you.");
		
	pData[otherid][pDriveLic] = 0;
	pData[otherid][pDriveLicTime] = 0;
	Info(playerid, "Anda telah menilang Driving License milik %s.", ReturnName(otherid));
	Info(otherid, "Officer %s telah menilang Driving License milik anda", ReturnName(playerid));
	return 1;
}

//SAGS Commands
CMD:sagsonline(playerid, params[])
{
	if(!Faction_IsType(playerid,"GOV"))
        return Error(playerid, "Kamu harus menjadi sags officer.");
	if(pData[playerid][pFactionRank] < 1)
		return Error(playerid, "Kamu harus memiliki peringkat tertinggi!");
		
	new duty[16], lstr[1024];
	format(lstr, sizeof(lstr), "Name\tRank\tStatus\tDuty Time\n");
	foreach(new i: Player)
	{
		if(pData[i][pFaction] == pData[playerid][pFaction])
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
	ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS, "SAGS Online", lstr, "Close", "");
	return 1;
}

//SAMD Commands
CMD:loadinjured(playerid, params[])
{
    static
        seatid,
		otherid;

    if(!Faction_IsType(playerid,"MD"))
        return Error(playerid, "You must be part of a medical faction.");

    if(sscanf(params, "u", otherid))
        return Usage(playerid, "/loadinjured [playerid/PartOfName]");

    if(otherid == INVALID_PLAYER_ID || !NearPlayer(playerid, otherid, 10.0))
        return Error(playerid, "Player tersebut tidak berada didekat mu.");

    if(otherid == playerid)
        return Error(playerid, "You can't load yourself into an ambulance.");

    if(!pData[otherid][pInjured])
        return Error(playerid, "That player is not injured.");
	
	if(!IsPlayerInAnyVehicle(playerid))
	{
	    Error(playerid, "You must be in a Ambulance to load patient!");
	    return true;
	}
		
	new i = GetPlayerVehicleID(playerid);
    if(GetVehicleModel(i) == 416)
    {
        seatid = GetAvailableSeat(i, 2);

        if(seatid == -1)
            return Error(playerid, "There is no room for the patient.");

        ClearAnimations(otherid);
        pData[otherid][pInjured] = 2;

        PutPlayerInVehicle(otherid, i, seatid);
        SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s opens up the ambulance and loads %s on the stretcher.", ReturnName(playerid), ReturnName(otherid));

        TogglePlayerControllable(otherid, 0);
        SetPlayerHealthEx(otherid, 100.0);
        Info(otherid, "You're injured ~r~now you're on ambulance.");
        return 1;
    }
    else Error(playerid, "You must be in an ambulance.");
    return 1;
}

CMD:dropinjured(playerid, params[])
{

    if(!Faction_IsType(playerid,"MD"))
        return Error(playerid, "You must be part of a medical faction.");
	new otherid;
    if(sscanf(params, "u", otherid))
        return Usage(playerid, "/dropinjured [playerid/PartOfName]");

    if(otherid == INVALID_PLAYER_ID || !IsPlayerInVehicle(playerid, GetPlayerVehicleID(playerid)))
        return Error(playerid, "Player tersebut tidak berada didekat mu.");

    if(otherid == playerid)
        return Error(playerid, "You can't deliver yourself to the hospital.");

    if(pData[otherid][pInjured] != 2)
        return Error(playerid, "That player is not injured.");

    if(IsPlayerInRangeOfPoint(playerid, 5.0, 1176.40, -1308.37, 13.96))
    {
		RemovePlayerFromVehicle(otherid);
		pData[otherid][pHospital] = 1;
		pData[otherid][pHospitalTime] = 0;
		pData[otherid][pInjured] = 1;
		ResetPlayerWeaponsEx(otherid);
        Info(playerid, "You have delivered %s to the hospital.", ReturnName(otherid));
        Info(otherid, "You have recovered at the nearest hospital by officer %s.", ReturnName(playerid));
    }
    else Error(playerid, "You must be near a hospital deliver location.");
    return 1;
}

CMD:samdonline(playerid, params[])
{
	if(!Faction_IsType(playerid,"MD"))
        return Error(playerid, "Kamu harus menjadi samd officer.");
	if(pData[playerid][pFactionRank] < 1)
		return Error(playerid, "Kamu harus memiliki peringkat tertinggi!");
		
	new duty[16], lstr[1024];
	format(lstr, sizeof(lstr), "Name\tRank\tStatus\tDuty Time\n");
	foreach(new i: Player)
	{
		if(pData[i][pFaction] == pData[playerid][pFaction])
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
	ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS, "SAMD Online", lstr, "Close", "");
	return 1;
}

CMD:ems(playerid, params[])
{
	if(!Faction_IsType(playerid,"MD"))
        return Error(playerid, "Kamu harus menjadi samd officer.");
	
	foreach(new ii : Player)
	{
		if(pData[ii][pInjured])
		{
			SendClientMessageEx(playerid, COLOR_PINK2, "EMS Player: "WHITE_E"%s(id: %d)", ReturnName(ii), ii);
		}
	}
	Info(playerid, "/findems [id] to search injured player!");
	return 1;
}

CMD:revive(playerid, params[])
{
	if(!Faction_IsType(playerid,"MD"))
        return ShowNotifError(playerid, "Kamu bukan anggota SAMD!", 10000);

	new otherid;
    if(sscanf(params, "u", otherid))
        return Usage(playerid, "/revive [playerid/PartOfName]");

    if(!IsPlayerConnected(otherid))
        return ShowNotifError(playerid, "Player belum masuk!", 10000);

    if(!pData[otherid][pInjured])
        return ShowNotifError(playerid, "Tidak bisa revive karena tidak injured.", 10000);

    if(!IsPlayerConnected(otherid) || !NearPlayer(playerid, otherid, 4.0))
        return ShowNotifError(playerid, "Player disconnect atau tidak berada didekat anda.", 10000);

    /*if(pData[playerid][pMedkit] < 1)
    	return Error(playerid, "Tidak dapat Revive karena anda tidak memiliki Obat");*/

    if(Inventory_Count(playerid, "Medkit") < 1)
		return ShowNotifError(playerid, "Tidak dapat Revive karena anda tidak memiliki Medkit", 10000);

    GameTextForPlayer(playerid, "~w~REVIVING...", 3000, 3);

    pData[playerid][pMedkit] -= 1;
    pData[otherid][pInjured] = 0;
    pData[otherid][pHospital] = 0;
    pData[otherid][pSick] = 0;
    pData[otherid][pSickTime] = 0;
    if(pData[otherid][pHunger] < 20) pData[otherid][pHunger] = 20;
    if(pData[otherid][pEnergy] < 20) pData[otherid][pEnergy] = 20;
    pData[otherid][pHungerTime] = gettime();
    pData[otherid][pEnergyTime] = gettime();
    pData[otherid][pRedScreen] = 0;
    TextDrawHideForPlayer(otherid, Text:RedScreen);
    SetPlayerDrunkLevel(otherid, 0);
    if(pData[otherid][pSickIconShown])
    {
        PlayerTextDrawHide(otherid, HospitalSickIcon[otherid]);
        pData[otherid][pSickIconShown] = false;
    }
    PlayerTextDrawHide(otherid, StressRedScreen[otherid]);
    Stress_SetValue(otherid, 70);
    ShowNotifStress(otherid, "Perawatan SAMD menurunkan Stress menjadi 70.", 6000);
    pData[otherid][pHead] = 100;
    pData[otherid][pPerut] = 100;
    pData[otherid][pRHand] = 100;
    pData[otherid][pLHand] = 100;
    pData[otherid][pRFoot] = 100;
    pData[otherid][pLFoot] = 100;

    SetPlayerSpecialAction(otherid, SPECIAL_ACTION_NONE);
    ClearAnimations(otherid);
    StopLoopingAnim(otherid);
    TogglePlayerControllable(otherid, 1);

    ApplyAnimation(playerid, "MEDIC", "CPR", 4.1, 0, 0, 0, 0, 0, 1);
    Inventory_Remove(playerid, "Medkit", 1);

    SetPlayerHealthEx(otherid, 100.0);
    SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s menyembuhkan segala luka %s.", ReturnName(playerid), ReturnName(otherid));
    FactionServicePoints_Award(playerid,"revive");
    Info(otherid, "%s has revived you.", ReturnName(playerid));
    return 1;
}

CMD:salve(playerid, params[])
{
    #pragma unused params
    return MD_PublicSalve(playerid);
}

CMD:rehab(playerid, params[])
{
	if(!Faction_IsType(playerid,"MD"))
		return ShowNotifError(playerid, "Only SAMD!", 10000);

	if(!IsPlayerInRangeOfPoint(playerid, 4.5, 2206.36, -63.64, 26.48))
		return ShowNotifError(playerid, "Kamu harus berada di point rehabilitation", 10000);
	
	new otherid;
	if(sscanf(params, "d", otherid))
		return Usage(playerid, "/usage [otherid/playerid]");

	if(!IsPlayerConnected(otherid) || !NearPlayer(playerid, otherid, 4.0))
        return ShowNotifError(playerid, "Player disconnect atau tidak berada didekat anda.", 10000);

 	if(otherid == playerid)
		return ShowNotifError(playerid, "You can't rehab yourself!", 10000);

	if(pData[otherid][pRehabTime] != 0)
		return ShowNotifError(playerid, "Player ini sedang dalam masa rehabilitas", 10000);

	if(pData[otherid][pUseDrug] <= 0)
		return ShowNotifError(playerid, "Orang tersebut bukan pengguna drugs", 10000);

	if(pData[otherid][pUseDrug] >= 1 && pData[otherid][pUseDrug] <= 10)
	{
		pData[otherid][pRehab] = 1;
		pData[otherid][pRehabTime] = 10 * 60;
		Info(playerid, "Kamu telah memberi waktu rehab "GREEN_E"(Low User) "WHITE_E"kepada %s selama 10menit", pData[otherid][pName]);
		Info(otherid, "%s telah memberi waktu rehab "GREEN_E"(Low User) "WHITE_E"kepadamu selama 10menit", pData[playerid][pName]);
		SetPlayerPos(otherid, 1153.74, -1330.82, -44.28+0.2);
		SetPlayerFacingAngle(otherid, 359.26);
		SetPlayerInterior(otherid, 3);
		SetPlayerVirtualWorld(otherid, 0);
		TogglePlayerControllable(otherid, 0);
		SetTimerEx("TimerUntogglePlayer", 3000, 0, "d", otherid);
	}
	else if(pData[otherid][pUseDrug] >= 11 && pData[otherid][pUseDrug] <= 20)
	{
		pData[otherid][pRehab] = 1;
		pData[otherid][pRehabTime] = 20 * 60;
		Info(playerid, "Kamu telah memberi waktu rehab "YELLOW_E"(Medium User) "WHITE_E"kepada %s selama 20menit", pData[otherid][pName]);
		Info(otherid, "%s telah memberi waktu rehab "YELLOW_E"(Medium User) "WHITE_E"kepadamu selama 20menit", pData[playerid][pName]);
		SetPlayerPos(otherid, 1153.74, -1330.82, -44.28+0.2);
		SetPlayerFacingAngle(otherid, 359.26);
		SetPlayerInterior(otherid, 3);
		SetPlayerVirtualWorld(otherid, 0);
		TogglePlayerControllable(otherid, 0);
		SetTimerEx("TimerUntogglePlayer", 3000, 0, "d", otherid);
	}
	else if(pData[otherid][pUseDrug] >= 21)
	{
		pData[otherid][pRehab] = 1;
		pData[otherid][pRehabTime] = 30 * 60;
		Info(playerid, "Kamu telah memberi waktu rehab "RED_E"(Hard User) "WHITE_E"kepada %s selama 30menit", pData[otherid][pName]);
		Info(otherid, "%s telah memberi waktu rehab "RED_E"(Hard User) "WHITE_E"kepadamu selama 30menit", pData[playerid][pName]);
		SetPlayerPos(otherid, 1153.74, -1330.82, -44.28+0.2);
		SetPlayerFacingAngle(otherid, 359.26);
		SetPlayerInterior(otherid, 3);
		SetPlayerVirtualWorld(otherid, 0);
		TogglePlayerControllable(otherid, 0);
		SetTimerEx("TimerUntogglePlayer", 3000, 0, "d", otherid);
	}
	return 1;
}

CMD:healbone(playerid, params[])
{
	new Float:health;
	health = GetPlayerHealth(playerid, health);

	if(!Faction_IsType(playerid,"MD"))
        return ShowNotifError(playerid, "Kamu harus menjadi samd officer.", 10000);

	if(Inventory_Count(playerid, "Medicine") < 1)
		return ShowNotifError(playerid, "Tidak dapat Revive karena anda tidak memiliki Medicine", 10000);

	new otherid;
	if(sscanf(params, "u", otherid))
        return Usage(playerid, "/healbone [playerid/PartOfName]");

    if(otherid == INVALID_PLAYER_ID || !NearPlayer(playerid, otherid, 5.0))
        return ShowNotifError(playerid, "Player tersebut tidak berada didekat mu.", 10000);

    if(otherid == playerid)
        return ShowNotifError(playerid, "Kamu tidak bisa memperbaiki kesehatan tulang dirimu sendiri.", 10000);
	
	pData[playerid][pMedicine]--;
	
	SetPlayerHealthEx(playerid, health+50);
	pData[otherid][pHead] += 60;
	pData[otherid][pPerut] += 60;
	pData[otherid][pRHand] += 60;
	pData[otherid][pLHand] += 60;
	pData[otherid][pRFoot] += 60;
	pData[otherid][pLFoot] += 60;
	pData[otherid][pSickTime] = 0;
	Stress_SetValue(otherid, 70);
	ShowNotifStress(otherid, "Perawatan SAMD menurunkan Stress menjadi 70.", 6000);
    ClearAnimations(otherid);
	SetPlayerDrunkLevel(otherid, 0);
	ApplyAnimation(otherid, "CARRY", "crry_prtial", 4.1, 0, 0, 0, 0, 0, 1);
	Inventory_Remove(playerid, "Medicine", 1);
	SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s has given medicine to %s with the right hand.", ReturnName(playerid), ReturnName(otherid));
    Info(otherid, "Officer %s has resalve your sick character.", ReturnName(playerid));
	return 1;
}

// NEWS Commands
CMD:sanaonline(playerid,params[])
{
    #pragma unused params
    return News_Request(playerid,NEWS_ACT_ONLINE,"",INVALID_PLAYER_ID);
}
CMD:broadcast(playerid,params[])
{
    #pragma unused params
    return News_Request(playerid,NEWS_ACT_BROADCAST,"",INVALID_PLAYER_ID);
}
CMD:bc(playerid,params[])
{
    if(isnull(params)) return Usage(playerid,"/bc [broadcast text]");
    if(strlen(params)>127) return Error(playerid,"Teks berita maksimal 127 karakter.");
    return News_Request(playerid,NEWS_ACT_TEXT,params,INVALID_PLAYER_ID);
}
CMD:live(playerid,params[])
{
    if(isnull(params)) return Usage(playerid,"/live [live chat]");
    if(strlen(params)>127) return Error(playerid,"Teks LIVE maksimal 127 karakter.");
    if(pData[playerid][pNewsGuest]==INVALID_PLAYER_ID)
        return Error(playerid,"Kamu belum diundang ke siaran NEWS.");
    return News_Request(playerid,NEWS_ACT_LIVE,params,pData[playerid][pNewsGuest]);
}
CMD:inviteguest(playerid,params[])
{
    new otherid;
    if(sscanf(params,"u",otherid)) return Usage(playerid,"/inviteguest [playerid/PartOfName]");
    if(otherid==INVALID_PLAYER_ID) return Error(playerid,"Player tidak ditemukan.");
    return News_Request(playerid,NEWS_ACT_INVITE,"",otherid);
}
CMD:removeguest(playerid,params[])
{
    new otherid;
    if(sscanf(params,"u",otherid)) return Usage(playerid,"/removeguest [playerid/PartOfName]");
    if(otherid==INVALID_PLAYER_ID) return Error(playerid,"Player tidak ditemukan.");
    return News_Request(playerid,NEWS_ACT_REMOVE,"",otherid);
}

forward DutyHour(playerid);
public DutyHour(playerid)
{
	if(pData[playerid][pOnDuty] < 1)
		return KillTimer(DutyTimer);

	pData[playerid][pDutyHour] += 1;
	if(pData[playerid][pDutyHour] == 3600)
	{
		if(pData[playerid][pFaction] == 1)
		{
			AddPlayerSalary(playerid, "Duty(SAPD)", factionprice);
			pData[playerid][pDutyHour] = 0;
			Servers(playerid, "Anda telah Duty selama 1 Jam dan Anda mendapatkan Pending Salary anda");
		}
		else if(pData[playerid][pFaction] == 2)
		{
			AddPlayerSalary(playerid, "Duty(SAGS)", factionprice);
			pData[playerid][pDutyHour] = 0;
			Servers(playerid, "Anda telah Duty selama 1 Jam dan Anda mendapatkan Pending Salary anda");
		}
		else if(pData[playerid][pFaction] == 3)
		{
			AddPlayerSalary(playerid, "Duty(SAMD)", factionprice);
			pData[playerid][pDutyHour] = 0;
			Servers(playerid, "Anda telah Duty selama 1 Jam dan Anda mendapatkan Pending Salary anda");
		}
		else if(pData[playerid][pFaction] == 4)
		{
			AddPlayerSalary(playerid, "Duty(SANEWS)", factionprice);
			pData[playerid][pDutyHour] = 0;
			Servers(playerid, "Anda telah Duty selama 1 Jam dan Anda mendapatkan Pending Salary anda");
		}
	}
	return 1;
}

//=============[ CMD SACF ]==========================//
CMD:sacfonline(playerid, params[])
{
	if(!Faction_IsType(playerid,"RESTO"))
        return Error(playerid, "Kamu harus menjadi sacf officer.");
	if(pData[playerid][pFactionRank] < 1)
		return Error(playerid, "Kamu harus memiliki peringkat tertinggi!");
		
	new duty[16], lstr[1024];
	format(lstr, sizeof(lstr), "Name\tRank\tStatus\tDuty Time\n");
	foreach(new i: Player)
	{
		if(pData[i][pFaction] == pData[playerid][pFaction])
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
	ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS, "SACF Online", lstr, "Close", "");
	return 1;
}

CMD:gudangpedagang(playerid, params[])
{
	if(!Faction_IsType(playerid,"RESTO"))
       return ShowNotifError(playerid, "You must be part of a SACF faction.", 10000);

    foreach(new pid : Pedagang)
	{
        if(IsPlayerInRangeOfPoint(playerid, 4.0, pdgDATA[pid][pdgPosX], pdgDATA[pid][pdgPosY], pdgDATA[pid][pdgPosZ]))
        {
            ShowPedagangMenu(playerid, pid);
        }
    }
    return 1;
}

ShowPedagangMenu(playerid, pid)
{
    pData[playerid][pdgMenuType] = 0;
    pData[playerid][pInPdg] = pid;

    new Dstring[1280];
	format(Dstring, sizeof(Dstring), "Gudang Pedagang\tPC\n\
	gandum\t(%d)\n", pdgDATA[pid][pdgGandum]);
	format(Dstring, sizeof(Dstring), "%sDaging\t(%d)\n", Dstring, pdgDATA[pid][pdgDaging]);
	format(Dstring, sizeof(Dstring), "%sSusu Olah\t(%d)\n", Dstring, pdgDATA[pid][pdgSusuolah]);
	format(Dstring, sizeof(Dstring), "%sBurger\t(%d)\n", Dstring, pdgDATA[pid][pdgBurger]);
	format(Dstring, sizeof(Dstring), "%sRoti\t(%d)\n", Dstring, pdgDATA[pid][pdgRoti]);
	format(Dstring, sizeof(Dstring), "%sSteck\t(%d)\n", Dstring, pdgDATA[pid][pdgSteak]);
	format(Dstring, sizeof(Dstring), "%sMilk\t(%d)\n", Dstring, pdgDATA[pid][pdgMilk]);
    ShowPlayerDialog(playerid, GUDANG_SACF, DIALOG_STYLE_TABLIST_HEADERS, "LIST GUDANG", Dstring, "Select", "Cancel");
    return 1;
}

CMD:cooking(playerid, params[])
{
    #pragma unused params
    return FactionResto_OpenTable(playerid);
}

CMD:invoiceinfo(playerid, params[])
{
	if(pData[playerid][pFaction] <= 0)
		return Error(playerid, "You are not faction!");
	ShowInvoiceInfo(playerid);
	return 1;
}

CMD:togspeedcam(playerid)
{
	if(!pData[playerid][pTogSpeedcam])
	{
		pData[playerid][pTogSpeedcam] = 1;
		Info(playerid, "Anda telah menonaktifkan Info Speedcam");
	}
	else
	{
		pData[playerid][pTogSpeedcam] = 0;
		Info(playerid, "Anda telah mengaktifkan Info Speedcam");
	}
	return 1;
}