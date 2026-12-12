CMD:acmds(playerid)
{
	if(pData[playerid][pAdmin] < 1)
		return PermissionError(playerid);

	new line3[2480];
	strcat(line3, ""WHITE_E"Moderator/Admin Commands:"LB2_E"\n\
 	/aduty /a /h /asay /togooc /o /goto /gethere /freeze /unfreeze /arevive /spec /slap\n\
 	/caps /peject /astats /ostats /acuff /auncuff /jetpack /getip /aka /akaip /jail /unjail\n\
	/kick /ban /unban /respawnjobs /setbooster /asettings\n\
	/reports /asks /ans /ar /dr /vmodels /vehname /apv /aveh /gotoveh /getveh /aject /setvw /adamagelogs");

	strcat(line3, "\n\n"WHITE_E"Admin Junior Commands:"LB2_E"\n\
 	/sethp /setbone /afuel /agl /clearreports /afix /setskin /akill /ann /cd /settime /setweather /gotows\n\
    /ojail /owarn /setam /gotoco /gotohouse /gotobisnis /gotodoor /gotolocker /gotogs /banip /unbanip /asalve\n\
    /gotorent /gotows /sendto /frespawnveh /respawnsamd /respawnsana /respawnsapd /respawnsacf /respawnsags");

	strcat(line3, "\n\n"WHITE_E"Admin Commands:"LB2_E"\n\
	/oban /banucp /areloadweap /resetweap /sethbe /gotodealer /gotopark /gotoobj /gotopfarm /gotosignal\n\
 	/asignal /gotospeedcam /gotoven/createdoor /editdoor /gotoven /gotosvpoint");

	strcat(line3, ""WHITE_E"\n\nHead Admin Commands:"LB2_E"\n\
	/setname /setvip /takemoney /takegold /giveweap\n\
	/veh /destroysveh");

	if (pData[playerid][pAdmin] >= 5)
	{
		strcat(line3, "\n\n"WHITE_E"Faction Management (Admin Level 5+):"LB2_E"\n\
		/createfaction /editfaction /factionlist /createsvpoint /deletesvpoint /gotosvpoint /createfactionveh");
	}

	strcat(line3, "\n\n"WHITE_E"Executive Admin Commands:"LB2_E"\n\
	/sethelperlevel /setadminname /setmoney /givemoney /setbankmoney /givebankmoney /setjob1 /setjob2 /setjobtime\n\
	/setmaterial /setcomponent /createpv /destroypv /explode /makequiz /agive /mappinghelp /setlevel /setgender\n\
	/mappinghelp /resetrobbank /createsignal /editsignal /editspeedcam /createspeedcam /editven /fcreate /ainv\n\
	/fedit /fdelete /afkick /awskick /setstock /createnpcfam /deletenpcfam /createsvpoint /deletesvpoint /createpayphone /editpayphone");

	strcat(line3,"\n\n"WHITE_E"Developer/CEO:"LB2_E"\n\
	/setadminlevel /setgold /givegold /setstock /setprice /setpassword /createven /editven\n\
	/createhouse /edithouse /createbisnis /editbisnis /createdealer /editdealer /setitem(inventory) /itemlist(inventory)\n\
	/restockalldealer /createpfarm /editpfarm /createrent /editrent /createws /wsdelete /wsedit\n\
	/spdealerall /spbisnisall /sphouseall /restockalldealer /setjobprice /setarmorall /sethpall /sipbisnisall /sipdealerall");

	strcat(line3, "\n"BLUE_E"Archantum:RP "WHITE_E"- Anti-Cheat is actived.\n\
	"PINK_E"NOTE: All admin commands log is saved in database! | Abuse Commands? Kick And Demote Premanent!.");
	ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""ORANGE_E"Archantum:RP"YELLOW_E"Staff Commands", line3, "OK","");
	return true;
}



CMD:ahelp(playerid)
{
	return callcmd::acmds(playerid);
}

CMD:wl(playerid, params[])
{		
	if(pData[playerid][pHelper] < 1)
		if(pData[playerid][pAdmin] < 1)
			return PermissionError(playerid);

	new pname[128];
	if(sscanf(params, "s[128]", pname))
		return Usage(playerid, "/wl [Player_Name]");

	if(strlen(pname) > 24)
		return Error(playerid, "Max 24 character");

	if(!IsValidRoleplayName(pname))
		return Error(playerid, "Penggunaan nama harus mengikuti format Firstname_Lastname.");

	format(File, sizeof(File), "[AkunPlayer]/Whitelist/%s.ini", pname);

	if(dini_Exists(File))
		return Error(playerid, "Akun tersebut sudah pernah terdaftar");

	dini_Create(File);
	dini_IntSet(File, "Whitelisted", 1);

	SendStaffMessage(COLOR_RED, "Staff %s telah menghapus whitelist akun %s", pData[playerid][pAdminname], pname);
	return 1;
}

CMD:unwl(playerid, params[])
{		
	if(pData[playerid][pHelper] < 1)
		if(pData[playerid][pAdmin] < 1)
			return PermissionError(playerid);

	new pname[128];
	if(sscanf(params, "s[128]", pname))
		return Usage(playerid, "/unwl [Player_Name]");

	if(strlen(pname) > 24)
		return Error(playerid, "Max 24 character");

	if(!IsValidRoleplayName(pname))
		return Error(playerid, "Penggunaan nama harus mengikuti format Firstname_Lastname.");

	format(File, sizeof(File), "[AkunPlayer]/Whitelist/%s.ini", pname);

	if(!dini_Exists(File))
		return Error(playerid, "Akun tersebut belum  pernah terdaftar");

	dini_Remove(File);

	SendStaffMessage(COLOR_RED, "Staff %s telah menghapus whitelist akun %s", pData[playerid][pAdminname], pname);
	return 1;
}

CMD:afkick(playerid, params[])
{
	if(pData[playerid][pAdmin] < 5)
		return PermissionError(playerid);

	new otherid;
    if(sscanf(params, "u", otherid))
        return Usage(playerid, "/afkick [playerid/PartOfName]");
		
	if(!IsPlayerConnected(otherid))
		return Error(playerid, "Invalid ID.");
	
	if(otherid == playerid)
		return Error(playerid, "Invalid ID.");

	pData[otherid][pFamily] = -1;
	pData[otherid][pFamilyRank] = 0;
	Servers(playerid, "Anda telah mengeluarkan %s dari family.", pData[otherid][pName]);
	Servers(otherid, "Admin %s telah mengkick anda dari family.", pData[playerid][pAdminname]);
	return 1;
}

CMD:awskick(playerid, params[])
{
	if(pData[playerid][pAdmin] < 5)
		return PermissionError(playerid);

	new otherid;
    if(sscanf(params, "u", otherid))
        return Usage(playerid, "/awskick [playerid/PartOfName]");
		
	if(!IsPlayerConnected(otherid))
		return Error(playerid, "Invalid ID.");
	
	if(otherid == playerid)
		return Error(playerid, "Invalid ID.");

	pData[otherid][pWorkshop] = -1;
	pData[otherid][pWorkshopRank] = 0;
	Servers(playerid, "Anda telah mengeluarkan %s dari workshop.", pData[otherid][pName]);
	Servers(otherid, "Admin %s telah mengkick anda dari workshop.", pData[playerid][pAdminname]);
	return 1;
}

CMD:asalve(playerid, params[])
{
	if(pData[playerid][pAdmin] < 1)
	if(pData[playerid][pHelper] < 1)
        return Error(playerid, "You must be a admin.");
	
	new otherid;
	if(sscanf(params, "u", otherid))
        return Usage(playerid, "/salve [playerid/PartOfName]");

    if(pData[otherid][pSick] == 0)
        return Error(playerid, "That player is not sick.");
        
	pData[otherid][pHunger] += 50;
	pData[otherid][pEnergy] += 50;
	pData[otherid][pBladder] += 50;
	pData[otherid][pSick] = 0;
	pData[otherid][pSickTime] = 0;
    ClearAnimations(otherid);
    ApplyAnimation(otherid, "CARRY", "crry_prtial", 4.1, 0, 0, 0, 0, 0, 1);
	SetPlayerDrunkLevel(otherid, 0);
	Info(otherid, "Admin %s telah menyembuhkan penyakitmu", pData[playerid][pAdminname]);
	SendStaffMessage(COLOR_RED, "Admin %s telah menyembuhkan penyakit %s", pData[playerid][pAdminname], ReturnName(otherid));
	return 1;
}

CMD:arelease(playerid, params[])
{
	if(pData[playerid][pAdmin] < 5)
        return Error(playerid, "Kamu harus menjadi Admin level 5.");

	new otherid;
	if(sscanf(params, "u", otherid))
	{
	    Usage(playerid, "/arelease <ID/Name>");
	    return true;
	}

    if(otherid == INVALID_PLAYER_ID)
        return Error(playerid, "Player tersebut belum masuk!");

	if(pData[otherid][pArrest] == 0)
	    return Error(playerid, "The player isn't in arrest!");

	pData[otherid][pArrest] = 0;
	pData[otherid][pArrestTime] = 0;
	SetPlayerInterior(otherid, 0);
	SetPlayerVirtualWorld(otherid, 0);
	SetPlayerPositionEx(otherid, 1526.69, -1678.05, 5.89, 267.76, 2000);
	SetPlayerSpecialAction(otherid, SPECIAL_ACTION_NONE);
	return true;
}

CMD:makequiz(playerid, params[])
{
	if(pData[playerid][pAdmin] > 4)
	{
		new tmp[128], string[256], str[256], pr;
		if(sscanf(params, "s", tmp)) {
			Usage(playerid, "/makequiz [option]");
			Usage(playerid, "question, answer, price, end");
			Info(playerid, "Tolong buat jawabannya dulu.");
			return 1;
		}
		if(!strcmp(tmp, "question", true, 8))
		{
			if(sscanf(params, "s[128]s[256]", tmp, str)) return Usage(playerid, "/makequiz question [question]");
			if (quiz == 1) return Error(playerid, "Kuis sudah dimulai kamu bisa mengakhirinya dengan /makequiz end.");
			if (answermade == 0) return Error(playerid, "tolong buat jawaban dulu...");
			if (qprs == 0) return Error(playerid, "Tolong tambahkan hadiah terlebih dahulu.");
			format(string, sizeof(string), "{7fffd4}[QUIZ]: {ffff00}%s? Hadiah {00FF00}$%d.", str, qprs);
			SendClientMessageToAll(0xFFFF00FF, string);
			SendClientMessageToAll(-1,"{ffffff}Anda bisa memberi jawaban dengan menggunakan {ff0000}/answer.");
			quiz = 1;
		}
		else if(!strcmp(tmp, "answer", true, 6))
		{
			if(sscanf(params, "s[128]s[256]", tmp, str)) return Usage(playerid, "/makequiz answer [answer]");
			if (quiz == 1) return Info(playerid, "Kuis sudah dimulai kamu bisa mengakhirinya dengan /makequiz end.");
			answers = str;
			answermade = 1;
			format(string, sizeof(string), "Anda telah membuat jawaban, {00FF00}%s.", str);
			SendClientMessage(playerid, 0xFFFFFFFF, string);
		}
		else if(!strcmp(tmp, "price", true, 5))
		{
			if(sscanf(params, "s[128]d", tmp, pr)) return Usage(playerid, "/makequiz price [amount]");
			if (quiz == 1) return Error(playerid, "Kuis sudah dimulai kamu bisa mengakhirinya dengan / makequiz end.");
			if (answermade == 0) return Error(playerid, " Membuat jawabannya lebih dulu...");
			if (pr <= 0) return Error(playerid, "buat harga lebih besar dari 0!");
			qprs = pr;
			format(string, sizeof(string), "Anda telah menempatkan {00FF00}%d {ffffff}sebagai jumlah hadiah untuk kuis.", pr);
			SendClientMessage(playerid, 0xFFFFFFFF, string);
		}
		else if(!strcmp(tmp, "end", true, 3))
		{
			if (quiz == 0) return Error(playerid, "Sayangnya tidak ada kuis dari admin server.");
			SendClientMessageToAll(0xFF0000FF, "Sayangnya Admin server telah mengakhiri kuis tersebut.");
			answermade = 0;
			quiz = 0;
			qprs = 0;
			answers = "";
		}
	}
	else return PermissionError(playerid);
	return 1;
}

CMD:answer(playerid, params[])
{
	new tmp[256], string[256];
	if (quiz == 0) return Error(playerid, "Sayangnya tidak ada kuis dari admin server.");
	if (sscanf(params, "s[256]", tmp)) return Usage(playerid, "/answer [jawaban]");
	if(strcmp(tmp, answers, true)==0)
	{
		GivePlayerMoneyEx(playerid, qprs);
		format(string, sizeof(string), "[QUIZ]: %s telah memberikan jawaban yang benar '%s' dari kuis dan mendapatkan hadiah {00FF00}%d.", ReturnName(playerid), answers, qprs);
		SendClientMessageToAll(0xFFFF00FF, string);
		answermade = 0;
		quiz = 0;
		qprs = 0;
		answers = "";
	}
	else
	{
		Error(playerid,"Jawaban yang salah coba keberuntungan Anda lain kali.");
	}
	return 1;
}

CMD:hcmds(playerid)
{
	if(pData[playerid][pAdmin] < 1)
		if(pData[playerid][pHelper] == 0)
		return PermissionError(playerid);

	new line3[2480];
	strcat(line3, ""WHITE_E"Junior Helper Commands:"LB2_E"\n\
 	/aduty /h /asay /o /goto /sendto /gethere /freeze /unfreeze\n\
	/kick /slap /caps /acuff /auncuff /reports /ar /dr");

	strcat(line3, "\n\n"WHITE_E"Senior Helper Commands:"LB2_E"\n\
 	/spec /peject /astats /ostats /jetpack\n\
    /jail /unjail");

	strcat(line3, "\n\n"WHITE_E"Head Helper Commands:"LB2_E"\n\
	/respawnsapd /respawnsags /respawnsamd /respawnsana /respawnjobs\n");
 	
	strcat(line3, "\n"BLUE_E"Archantum:RP "WHITE_E"- Anti-Cheat is actived.\n\
	"PINK_E"NOTE: All admin commands log is saved in database! | Abuse Commands? Kick And Demote Premanent!.");
	ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""ORANGE_E"Archantum:RP"YELLOW_E"Staff Commands", line3, "OK","");
	return true;
}

CMD:admins(playerid, params[])
{
    new count = 0;
	if(pData[playerid][pAdmin] > 0)
	{
	    SendClientMessage(playerid, COLOR_WHITE, "{ffff00}=========={ffffff}[{ff0000}Staff Online{ffffff}]{ffff00}==========");

		foreach(new i:Player)
		{
			if(pData[i][pAdmin] > 0 || pData[i][pHelper] > 0)
			{
			    //SendClientMessage(playerid, COLOR_WHITE, "{ffff00}=========={ffffff}[{ff0000}Staff Online{ffffff}]{ffff00}==========");
			    if(pData[i][pAdminDuty] == 0)
				{
			  	    //SendClientMessageEx(playerid, COLOR_WHITE, "{ffff00}=========={ffffff}[{ff0000}Staff Online{ffffff}]{ffff00}==========");
			  	    SendClientMessageEx(playerid, COLOR_WHITE, ""WHITE_E"[%s"WHITE_E"] %s (%s) (ID: %i) ["GREEN_E"Roleplaying"WHITE_E"]", GetStaffRank(i), pData[i][pAdminname], pData[i][pName], i);
			        count++;
				}
				if(pData[i][pAdminDuty] == 1)
				{
			  	    //SendClientMessageEx(playerid, COLOR_WHITE, "{ffff00}=========={ffffff}[{ff0000}Staff Online{ffffff}]{ffff00}==========");
			  	    SendClientMessageEx(playerid, COLOR_WHITE, ""WHITE_E"[%s"WHITE_E"] %s (%s) (ID: %i) ["RED_E"On Duty"WHITE_E"]", GetStaffRank(i), pData[i][pAdminname], pData[i][pName], i);
			        count++;
				}
			}
		}
		if(count > 0)
		{
			SendClientMessageEx(playerid, COLOR_WHITE, "Anda bisa {ffff00}'/report' {ffffff}Melaporkan sesuatu saat admin sedang online");
			SendClientMessageEx(playerid, COLOR_WHITE, "Anda bisa {ffff00}'/ask' {ffffff}Untuk bertanya saat admin sedang online");
		}
		else return SendClientMessageEx(playerid, COLOR_WHITE, "Tidak ada admin yang online saat ini"); //ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"Staff Online", "There are no admin online!", "Close", "");
	}
	else
	{
		foreach(new i:Player)
		{
			if(pData[i][pAdmin] > 0 || pData[i][pHelper] > 0)
			{
				SendClientMessage(playerid, COLOR_WHITE, "{ffff00}=========={ffffff}[{ff0000}Staff Online{ffffff}]{ffff00}==========");

			    if(pData[i][pAdminDuty] == 0)
				{
				    //SendClientMessageEx(playerid, COLOR_WHITE, "{ffff00}=========={ffffff}[{ff0000}Staff Online{ffffff}]{ffff00}==========");
					SendClientMessageEx(playerid, COLOR_WHITE, ""WHITE_E"[%s"WHITE_E"] %s (%s) (ID: %i) ["GREEN_E"Roleplaying"WHITE_E"]", GetStaffRank(i), pData[i][pAdminname], pData[i][pName], i);
					count++;
				}
				if(pData[i][pAdminDuty] == 1)
				{
				    //SendClientMessageEx(playerid, COLOR_WHITE, "{ffff00}=========={ffffff}[{ff0000}Staff Online{ffffff}]{ffff00}==========");
					SendClientMessageEx(playerid, COLOR_WHITE, ""WHITE_E"[%s"WHITE_E"] %s (%s) (ID: %i) ["RED_E"On Duty"WHITE_E"]", GetStaffRank(i), pData[i][pAdminname], pData[i][pName], i);
				}
			}
		}
		if(count > 0)
		{
			SendClientMessageEx(playerid, COLOR_WHITE, "Anda bisa {ffff00}'/report' {ffffff}saat admin sedang online");
		}
		else return SendClientMessageEx(playerid, COLOR_WHITE, "Tidak ada admin yang online");
	}
	return 1;
}

/*CMD:admins(playerid, params[])
{
	new count = 0, line3[512];
	if(pData[playerid][pAdmin] > 0)
	{
		foreach(new i:Player)
		{
			if(pData[i][pAdmin] > 0 || pData[i][pHelper] > 0)
			{
				format(line3, sizeof(line3), "%s\n"WHITE_E"[%s"WHITE_E"] %s(%s) (ID: %i)", line3, GetStaffRank(i), pData[i][pName], pData[i][pAdminname], i);
				count++;
			}
		}
		if(count > 0)
		{
			ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"Staff Online", line3, "Close", "");
		}
		else return ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"Staff Online", "There are no admin online!", "Close", "");
	}
	else
	{
		foreach(new i:Player)
		{
			if(pData[i][pAdmin] > 0 || pData[i][pHelper] > 0)
			{
				if(pData[i][pAdminDuty] == 1)
				{
					format(line3, sizeof(line3), "%s\n"WHITE_E"[%s"WHITE_E"] %s (ID: %i)", line3, GetStaffRank(i), pData[i][pAdminname], i);
					count++;
				}
			}
		}
		if(count > 0)
		{
			ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"Staff Online", line3, "Close", "");
		}
		else return ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"Staff Online", "There are no admin online duty!", "Close", "");
	}
	return 1;
}*/

CMD:adminjail(playerid, params[])
{
	if(pData[playerid][pAdmin] < 1)
		if(pData[playerid][pHelper] == 0)
			return PermissionError(playerid);
			
	new count = 0, line3[512];
	foreach(new i:Player)
	{
		if(pData[i][pJail] > 0)
		{
			format(line3, sizeof(line3), "%s\n"WHITE_E"%s(ID: %d) [Jail Time: %d seconds]", line3, pData[i][pName], i, pData[i][pJailTime]);
			count++;
		}
	}
	if(count > 0)
	{
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"Jail Player", line3, "Close", "");
	}
	else
	{
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"Jail Player", "There are no player in jail!", "Close", "");
	}
	return 1;
}

//---------------------------[ Admin Level 1 ]--------------------
CMD:aduty(playerid, params[])
{
	if(pData[playerid][pAdmin] < 1)
		if(pData[playerid][pHelper] == 0)
			return PermissionError(playerid);
			
	if(!strcmp(pData[playerid][pAdminname], "None"))
		return Error(playerid, "Kamu harus setting Nama Admin mu!");
	
	if(!pData[playerid][pAdminDuty])
    {
		if(pData[playerid][pAdmin] > 0)
		{
			SetPlayerColor(playerid, 0xFF000000);
			pData[playerid][pAdminDuty] = 1;
			SetPlayerName(playerid, pData[playerid][pAdminname]);
			SendStaffMessage(COLOR_RED, "* %s telah on duty admin.", pData[playerid][pName]);
		}
		else
		{
			SetPlayerColor(playerid, COLOR_GREEN);
			pData[playerid][pAdminDuty] = 1;
			SetPlayerName(playerid, pData[playerid][pAdminname]);
			SendStaffMessage(COLOR_RED, "* %s telah on helper duty.", pData[playerid][pName]);
		}
    }
    else
    {
        if(pData[playerid][pFaction] != -1 && pData[playerid][pOnDuty]) 
            SetFactionColor(playerid);
        else 
            SetPlayerColor(playerid, COLOR_WHITE);
                
        SetPlayerName(playerid, pData[playerid][pName]);
        pData[playerid][pAdminDuty] = 0;
        SendStaffMessage(COLOR_RED, "* %s telah off admin duty.", pData[playerid][pName]);
    }
	return 1;
}

CMD:asay(playerid, params[]) 
{
    new text[225];

    if(pData[playerid][pAdmin] < 1)
		if(pData[playerid][pHelper] == 0)
			return PermissionError(playerid);

    if(sscanf(params,"s[225]",text))
        return Usage(playerid, "/asay [text]");
        
    SendClientMessageToAllEx(COLOR_RED,"{ff0000}**[STAFF]** (%s{ff0000}) "YELLOW_E"%s: "LG_E"%s", GetStaffRank(playerid), pData[playerid][pAdminname], ColouredText(text));
    return 1;
}

CMD:h(playerid, params[])
{
    if(pData[playerid][pAdmin] < 1)
		if(pData[playerid][pHelper] == 0)
			return PermissionError(playerid);

	if(isnull(params))
	{
	    Usage(playerid, "/h <text>");
	    return true;
	}

    // Decide about multi-line msgs
	new i = -1;
	new line[512];
	if(strlen(params) > 70)
	{
		i = strfind(params, " ", false, 60);
		if(i > 80 || i == -1) i = 70;

		// store the second line text
		line = " ";
		strcat(line, params[i]);

		// delete the rest from msg
		params[i] = EOS;
	}
	new mstr[512];
	format(mstr, sizeof(mstr), "{1e90ff}[Helper Chat] (%s{1e90ff}) "WHITEP_E"%s(%i): {ffffff}%s", GetStaffRank(playerid), pData[playerid][pAdminname], playerid, params);
	foreach(new ii : Player) 
	{
		if(pData[ii][pAdmin] > 0 || pData[ii][pHelper] == 1)
		{
			SendClientMessage(ii, COLOR_LB, mstr);	
		}
	}
	if(i != -1)
	{
		foreach(new ii : Player)
		{
			if(pData[ii][pAdmin] > 0 || pData[ii][pHelper] == 1)
			{
				SendClientMessage(ii, COLOR_LB, line);
			}
		}
	}
	return 1;
}

CMD:a(playerid, params[])
{
    if(pData[playerid][pAdmin] < 1)
			return PermissionError(playerid);

	if(isnull(params))
	{
	    Usage(playerid, "/a <text>");
	    return true;
	}

    // Decide about multi-line msgs
	new i = -1;
	new line[512];
	if(strlen(params) > 70)
	{
		i = strfind(params, " ", false, 60);
		if(i > 80 || i == -1) i = 70;

		// store the second line text
		line = " ";
		strcat(line, params[i]);

		// delete the rest from msg
		params[i] = EOS;
	}
	new mstr[512];
	format(mstr, sizeof(mstr), ""RED_E"[Admin Chat] {7fffd4}%s {ffff00}%s(%i): {ffffff}%s", GetStaffRank(playerid), pData[playerid][pAdminname], playerid, params);
	foreach(new ii : Player) 
	{
		if(pData[ii][pAdmin] > 0)
		{
			if(pData[playerid][pTogAdminchat] == 0)
			{
				SendClientMessage(ii, COLOR_LB, mstr);	
			}
		}
	}
	if(i != -1)
	{
		foreach(new ii : Player)
		{
			if(pData[ii][pAdmin] > 0)
			{
				if(pData[playerid][pTogAdminchat] == 0)
				{
					SendClientMessage(ii, COLOR_LB, line);
				}
			}
		}
	}
	return true;
}

CMD:togooc(playerid, params[])
{
    if(pData[playerid][pAdmin] < 1)
        return PermissionError(playerid);

    if(TogOOC == 0)
    {
        SendClientMessageToAllEx(COLOR_RED, "Server: {ffff00}Admin %s has disabled global OOC chat.", pData[playerid][pAdminname]);
        TogOOC = 1;
    }
    else
    {
        SendClientMessageToAllEx(COLOR_RED, "Server: {ffff00}Admin %s has enabled global OOC chat (DON'T SPAM).", pData[playerid][pAdminname]);
        TogOOC = 0;
    }
    return 1;
}

CMD:o(playerid, params[])
{
    if(TogOOC == 1 && pData[playerid][pAdmin] < 1 && pData[playerid][pHelper] < 1) 
            return Error(playerid, "An administrator has disabled global OOC chat.");

    if(isnull(params))
        return Usage(playerid, "/o [global OOC]");

    /*if(pData[playerid][pDisableOOC])
        return Error(playerid, "You must enable OOC chat first.");*/

    if(strlen(params) < 90)
    {
        foreach (new i : Player) if(pData[i][IsLoggedIn] == true && pData[i][pSpawned] == 1)
        {
            if(pData[playerid][pAdmin] == 1) SendClientMessageEx(i, COLOR_WHITE, "(( {B0D12A}[VOLUNTEER] %s{FFFFFF}: %s {FFFFFF}))", pData[playerid][pAdminname], ColouredText(params));
            else if(pData[playerid][pAdmin] == 2) SendClientMessageEx(i, COLOR_WHITE, "(( {FFC0CB}[HELPER] %s{FFFFFF}: %s {FFFFFF}))", pData[playerid][pAdminname], ColouredText(params));
            else if(pData[playerid][pAdmin] == 3) SendClientMessageEx(i, COLOR_WHITE, "(( {FFFF00}[ADMINISTRATOR] %s{FFFFFF}: %s {FFFFFF}))", pData[playerid][pAdminname], ColouredText(params));
            else if(pData[playerid][pAdmin] == 4) SendClientMessageEx(i, COLOR_WHITE, "(( {FF0000}[SENIOR ADMIN] %s{FFFFFF}: %s {FFFFFF}))", pData[playerid][pAdminname], ColouredText(params));
            else if(pData[playerid][pAdmin] == 5) SendClientMessageEx(i, COLOR_WHITE, "(( {00FFFF}[MANAGEMENT] %s{FFFFFF}: %s {FFFFFF}))", pData[playerid][pAdminname], ColouredText(params));
            else if(pData[playerid][pAdmin] == 6) SendClientMessageEx(i, COLOR_WHITE, "(( {000000}[CEO] %s{FFFFFF}: %s {FFFFFF}))", pData[playerid][pAdminname], ColouredText(params));
			else if(pData[playerid][pHelper] > 0 && pData[playerid][pAdmin] == 0)
			{
				SendClientMessageEx(i, COLOR_WHITE, "(( {00FF00}[HELPER] %s{FFFFFF}: %s {FFFFFF}))", pData[playerid][pAdminname], ColouredText(params));
			}
            else
            {
                SendClientMessageEx(i, COLOR_WHITE, "(( {33FFCC}Player %s{FFFFFF} (%d): %s ))", pData[playerid][pName], playerid, params);
            }
        }
    }
    else
        return Error(playerid, "The text to long, maximum character is 90");

    return 1;
}

CMD:id(playerid, params[])
{
	if(pData[playerid][pAdmin] < 1)
   		if(pData[playerid][pHelper] == 0)
     		return PermissionError(playerid);
	
	new otherid;
	if(sscanf(params, "u", otherid))
        return Usage(playerid, "/id [playerid/PartOfName]");
	
	if(!IsPlayerConnected(otherid))
		return Error(playerid, "No player online or name is not found!");
	
	Servers(playerid, "Name: %s(ID: %d)", pData[otherid][pName], otherid);
	return 1;
}

CMD:goto(playerid, params[])
{
	if(pData[playerid][pAdmin] < 1)
   		if(pData[playerid][pHelper] == 0)
     		return PermissionError(playerid);
			
	new otherid;
	if(sscanf(params, "u", otherid))
        return Usage(playerid, "/goto [playerid/PartOfName]");

    if(!IsPlayerConnected(otherid))
        return Error(playerid, "Player belum masuk!");
		
	SendPlayerToPlayer(playerid, otherid);
	Servers(otherid, "%s has been teleported to you.", pData[playerid][pName]);
	Servers(playerid, "You has teleport to %s position.", pData[otherid][pName]);
	return 1;
}

CMD:sendto(playerid, params[])
{
    static
        type[24],
		otherid;

    if(pData[playerid][pAdmin] < 2)
   		if(pData[playerid][pHelper] == 0)
     		return PermissionError(playerid);

    if(sscanf(params, "us[32]", otherid, type))
    {
        Usage(playerid, "/send [player] [name]");
        Names(playerid, "ls, lv, sf, sapd, dealer, pemancingan, rs, balkot, bank");
        return 1;
    }
	
	if(!IsPlayerConnected(otherid))
        return Error(playerid, "Player not connected!");

	if(!strcmp(type,"ls")) 
	{
        if(GetPlayerState(otherid) == PLAYER_STATE_DRIVER) 
		{
            SetVehiclePos(GetPlayerVehicleID(otherid), 1737.48, -1856.07, 13.41);
        }
        else 
		{
            SetPlayerPosition(otherid,1737.48, -1856.07, 13.41, 270.85);
        }
        SetPlayerFacingAngle(otherid, 270.85);
        SetPlayerInterior(otherid, 0);
        SetPlayerVirtualWorld(otherid, 0);
		Servers(playerid, "Player %s telah berhasil di teleport", pData[otherid][pName]);
		Servers(otherid, "Admin %s telah mengirim anda ke teleport spawn", pData[playerid][pAdminname]);
		pData[otherid][pInDoor] = -1;
		pData[otherid][pInHouse] = -1;
		pData[otherid][pInBiz] = -1;
    }
    else if(!strcmp(type,"sf")) 
	{
        if(GetPlayerState(otherid) == PLAYER_STATE_DRIVER) 
		{
            SetVehiclePos(GetPlayerVehicleID(otherid),-1425.8307,-292.4445,14.1484);
        }
        else 
		{
            SetPlayerPosition(otherid,-1425.8307,-292.4445,14.1484,750);
        }
        SetPlayerFacingAngle(otherid,179.4088);
        SetPlayerInterior(otherid, 0);
        SetPlayerVirtualWorld(otherid, 0);
		Servers(playerid, "Player %s telah berhasil di teleport", pData[otherid][pName]);
		Servers(otherid, "Admin %s telah mengirim anda ke teleport spawn", pData[playerid][pAdminname]);
		pData[otherid][pInDoor] = -1;
		pData[otherid][pInHouse] = -1;
		pData[otherid][pInBiz] = -1;
    }
    else if(!strcmp(type,"lv")) 
	{
        if(GetPlayerState(otherid) == PLAYER_STATE_DRIVER) 
		{
            SetVehiclePos(GetPlayerVehicleID(otherid),1686.0118,1448.9471,10.7695);
        }
        else 
		{
            SetPlayerPosition(otherid,1686.0118,1448.9471,10.7695,750);
        }
        SetPlayerFacingAngle(otherid,179.4088);
        SetPlayerInterior(otherid, 0);
        SetPlayerVirtualWorld(otherid, 0);
		Servers(playerid, "Player %s telah berhasil di teleport", pData[otherid][pName]);
		Servers(otherid, "Admin %s telah mengirim anda ke teleport spawn", pData[playerid][pAdminname]);
		pData[otherid][pInDoor] = -1;
		pData[otherid][pInHouse] = -1;
		pData[otherid][pInBiz] = -1;
    }
    else if(!strcmp(type,"sapd"))
	{
        if(GetPlayerState(otherid) == PLAYER_STATE_DRIVER)
		{
            SetVehiclePos(GetPlayerVehicleID(otherid), 1546.55, -1669.18, 13.56);
        }
        else
		{
            SetPlayerPosition(otherid, 1546.55, -1669.18, 13.56, 750);
        }
        SetPlayerFacingAngle(otherid, 89.69);
        SetPlayerInterior(otherid, 0);
        SetPlayerVirtualWorld(otherid, 0);
		Servers(playerid, "Player %s telah berhasil di teleport", pData[otherid][pName]);
		Servers(otherid, "Admin %s telah mengirim anda ke teleport spawn", pData[playerid][pAdminname]);
		pData[otherid][pInDoor] = -1;
		pData[otherid][pInHouse] = -1;
		pData[otherid][pInBiz] = -1;
    }
    else if(!strcmp(type,"dealer"))
	{
        if(GetPlayerState(otherid) == PLAYER_STATE_DRIVER)
		{
            SetVehiclePos(GetPlayerVehicleID(otherid), 548.18, -1263.62, 17.24);
        }
        else
		{
            SetPlayerPosition(otherid, 548.18, -1263.62, 17.24,750);
        }
        SetPlayerFacingAngle(otherid, 206.03);
        SetPlayerInterior(otherid, 0);
        SetPlayerVirtualWorld(otherid, 0);
		Servers(playerid, "Player %s telah berhasil di teleport", pData[otherid][pName]);
		Servers(otherid, "Admin %s telah mengirim anda ke teleport spawn", pData[playerid][pAdminname]);
		pData[otherid][pInDoor] = -1;
		pData[otherid][pInHouse] = -1;
		pData[otherid][pInBiz] = -1;
    }
    else if(!strcmp(type,"pemancingan"))
	{
        if(GetPlayerState(otherid) == PLAYER_STATE_DRIVER)
		{
            SetVehiclePos(GetPlayerVehicleID(otherid),363.33, -2042.80, 7.83);
        }
        else
		{
            SetPlayerPosition(otherid, 363.33, -2042.80, 7.83, 750);
        }
        SetPlayerFacingAngle(otherid, 268.46);
        SetPlayerInterior(otherid, 0);
        SetPlayerVirtualWorld(otherid, 0);
		Servers(playerid, "Player %s telah berhasil di teleport", pData[otherid][pName]);
		Servers(otherid, "Admin %s telah mengirim anda ke teleport spawn", pData[playerid][pAdminname]);
		pData[otherid][pInDoor] = -1;
		pData[otherid][pInHouse] = -1;
		pData[otherid][pInBiz] = -1;
    }
    else if(!strcmp(type,"rs"))
	{
        if(GetPlayerState(otherid) == PLAYER_STATE_DRIVER)
		{
            SetVehiclePos(GetPlayerVehicleID(otherid), 1183.89, -1333.06, 13.58);
        }
        else
		{
            SetPlayerPosition(otherid, 1183.89, -1333.06, 13.58, 750);
        }
        SetPlayerFacingAngle(otherid, 272.36);
        SetPlayerInterior(otherid, 0);
        SetPlayerVirtualWorld(otherid, 0);
		Servers(playerid, "Player %s telah berhasil di teleport", pData[otherid][pName]);
		Servers(otherid, "Admin %s telah mengirim anda ke teleport spawn", pData[playerid][pAdminname]);
		pData[otherid][pInDoor] = -1;
		pData[otherid][pInHouse] = -1;
		pData[otherid][pInBiz] = -1;
    }
    else if(!strcmp(type,"balkot"))
	{
        if(GetPlayerState(otherid) == PLAYER_STATE_DRIVER)
		{
            SetVehiclePos(GetPlayerVehicleID(otherid), 1476.68, -1738.55, 13.54);
        }
        else
		{
            SetPlayerPosition(otherid, 1476.68, -1738.55, 13.54, 750);
        }
        SetPlayerFacingAngle(otherid, 1.29);
        SetPlayerInterior(otherid, 0);
        SetPlayerVirtualWorld(otherid, 0);
		Servers(playerid, "Player %s telah berhasil di teleport", pData[otherid][pName]);
		Servers(otherid, "Admin %s telah mengirim anda ke teleport spawn", pData[playerid][pAdminname]);
		pData[otherid][pInDoor] = -1;
		pData[otherid][pInHouse] = -1;
		pData[otherid][pInBiz] = -1;
    }
    else if(!strcmp(type,"bank"))
	{
        if(GetPlayerState(otherid) == PLAYER_STATE_DRIVER)
		{
            SetVehiclePos(GetPlayerVehicleID(otherid), 1451.57, -1026.37, 23.82);
        }
        else
		{
            SetPlayerPosition(otherid, 1451.57, -1026.37, 23.82, 750);
        }
        SetPlayerFacingAngle(otherid, 170.87);
        SetPlayerInterior(otherid, 0);
        SetPlayerVirtualWorld(otherid, 0);
		Servers(playerid, "Player %s telah berhasil di teleport", pData[otherid][pName]);
		Servers(otherid, "Admin %s telah mengirim anda ke teleport spawn", pData[playerid][pAdminname]);
		pData[otherid][pInDoor] = -1;
		pData[otherid][pInHouse] = -1;
		pData[otherid][pInBiz] = -1;
	}
    return 1;
}

CMD:gethere(playerid, params[])
{
    new otherid;

	if(pData[playerid][pAdmin] < 1)
   		if(pData[playerid][pHelper] == 0)
     		return PermissionError(playerid);
			
    if(sscanf(params, "u", otherid))
        return Usage(playerid, "/gethere [playerid/PartOfName]");

    if(!IsPlayerConnected(otherid))
        return Error(playerid, "The specified user(s) are not connected.");
	
	if(pData[playerid][pSpawned] == 0 || pData[otherid][pSpawned] == 0)
		return Error(playerid, "Player/Target sedang tidak spawn!");
		
	if(pData[playerid][pJail] > 0 || pData[otherid][pJail] > 0)
		return Error(playerid, "Player/Target sedang di jail");
		
	if(pData[playerid][pArrest] > 0 || pData[otherid][pArrest] > 0)
		return Error(playerid, "Player/Target sedang di arrest");

	if(pData[playerid][pAdmin] < pData[otherid][pAdmin] > 0)
		return Error(playerid, "Anda tidak dapat menarik Admin dengan level paling tinggi");

    SendPlayerToPlayer(otherid, playerid);

    Servers(playerid, "Anda menarik %s.", pData[otherid][pName]);
    Servers(otherid, "%s telah menarik mu.", pData[playerid][pName]);
    return 1;
}

CMD:freeze(playerid, params[])
{
	if(pData[playerid][pAdmin] < 1)
   		if(pData[playerid][pHelper] == 0)
     		return PermissionError(playerid);
			
	new otherid;
    if(sscanf(params, "u", otherid))
        return Usage(playerid, "/freeze [playerid/PartOfName]");

    if(!IsPlayerConnected(otherid))
        return Error(playerid, "Player belum masuk!");

    pData[playerid][pFreeze] = 1;

    TogglePlayerControllable(otherid, 0);
    Servers(playerid, "You have frozen %s's movements.", ReturnName(otherid));
	Servers(otherid, "You have been frozen movements by admin %s.", pData[playerid][pAdminname]);
    return 1;
}

CMD:unfreeze(playerid, params[])
{
	if(pData[playerid][pAdmin] < 1)
   		if(pData[playerid][pHelper] == 0)
     		return PermissionError(playerid);
			
	new otherid;
    if(sscanf(params, "u", otherid))
        return Usage(playerid, "/unfreeze [playerid/PartOfName]");

    if(!IsPlayerConnected(otherid))
        return Error(playerid, "Player belum masuk!");

    pData[playerid][pFreeze] = 0;

    TogglePlayerControllable(otherid, 1);
    Servers(playerid, "You have unfrozen %s's movements.", ReturnName(otherid));
	Servers(otherid, "You have been unfrozen movements by admin %s.", pData[playerid][pAdminname]);
    return 1;
}

CMD:arevive(playerid, params[])
{
    if(pData[playerid][pAdmin] < 1)
        if(pData[playerid][pHelper] < 2)
            return PermissionError(playerid);
    
    new otherid;
    if(sscanf(params, "u", otherid))
        return Usage(playerid, "/revive [playerid/PartOfName]");

    if(!IsPlayerConnected(otherid))
        return Error(playerid, "Player belum masuk!");

    if(!pData[otherid][pInjured])
        return Error(playerid, "Tidak bisa revive karena tidak injured.");

    pData[otherid][pInjured] = 0;
    pData[otherid][pHospital] = 0;
    pData[otherid][pSick] = 0;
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

    SetPlayerHealthEx(otherid, 100.0);
    SendStaffMessage(COLOR_RED, "Staff %s have revived player %s.", pData[playerid][pAdminname], ReturnName(otherid));
    Info(otherid, "Staff %s has revived your character.", pData[playerid][pAdminname]);
    return 1;
}

CMD:spec(playerid, params[])
{
    if(pData[playerid][pAdmin] < 1)
		if(pData[playerid][pHelper] < 2)
			return PermissionError(playerid);

    if(!isnull(params) && !strcmp(params, "off", true))
    {
        if(GetPlayerState(playerid) != PLAYER_STATE_SPECTATING)
            return Error(playerid, "You are not spectating any player.");

		pData[pData[playerid][pSpec]][playerSpectated]--;
        PlayerSpectatePlayer(playerid, INVALID_PLAYER_ID);
        PlayerSpectateVehicle(playerid, INVALID_VEHICLE_ID);

        SetSpawnInfo(playerid, 0, pData[playerid][pSkin], pData[playerid][pPosX], pData[playerid][pPosY], pData[playerid][pPosZ], pData[playerid][pPosA], 0, 0, 0, 0, 0, 0);
        TogglePlayerSpectating(playerid, false);
        pData[playerid][pSpec] = -1;

        return Servers(playerid, "You are no longer in spectator mode.");
    }
	new otherid;
    if(sscanf(params, "u", otherid))
        return Usage(playerid, "/spectate [playerid/PartOfName] - Type '/spec off' to stop spectating.");

    if(!IsPlayerConnected(otherid))
        return Error(playerid, "Player belum masuk!");
		
	if(otherid == playerid)
		return Error(playerid, "You can't spectate yourself bro..");

    if(pData[playerid][pAdmin] < pData[otherid][pAdmin])
        return Error(playerid, "You can't spectate admin higher than you.");
		
	if(pData[otherid][pSpawned] == 0)
	{
	    Error(playerid, "%s(%i) isn't spawned!", pData[otherid][pName], otherid);
	    return true;
	}

    if(GetPlayerState(playerid) != PLAYER_STATE_SPECTATING)
    {
        GetPlayerPos(playerid, pData[playerid][pPosX], pData[playerid][pPosY], pData[playerid][pPosZ]);
        GetPlayerFacingAngle(playerid, pData[playerid][pPosA]);

        pData[playerid][pInt] = GetPlayerInterior(playerid);
        pData[playerid][pWorld] = GetPlayerVirtualWorld(playerid);
    }
    SetPlayerInterior(playerid, GetPlayerInterior(otherid));
    SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(otherid));

    TogglePlayerSpectating(playerid, 1);

    if(IsPlayerInAnyVehicle(otherid))
	{
		new vID = GetPlayerVehicleID(otherid);
        PlayerSpectateVehicle(playerid, GetPlayerVehicleID(otherid));
		if(GetPlayerState(otherid) == PLAYER_STATE_DRIVER)
	    {
	    	Servers(playerid, "You are now spectating %s(%i) who is driving a %s(%d).", pData[otherid][pName], otherid, GetVehicleModelName(GetVehicleModel(vID)), vID);
		}
		else
		{
		    Servers(playerid, "You are now spectating %s(%i) who is a passenger in %s(%d).", pData[otherid][pName], otherid, GetVehicleModelName(GetVehicleModel(vID)), vID);
		}
	}
    else
	{
        PlayerSpectatePlayer(playerid, otherid);
	}
	pData[otherid][playerSpectated]++;
    SendStaffMessage(COLOR_RED, "%s now spectating %s (ID: %d).", pData[playerid][pAdminname], pData[otherid][pName], otherid);
    Servers(playerid, "You are now spectating %s (ID: %d).", pData[otherid][pName], otherid);
    pData[playerid][pSpec] = otherid;
    return 1;
}

CMD:overdosespec(playerid, params[])
{
    if(pData[playerid][pAdmin] < 1)
		if(pData[playerid][pHelper] < 2)
			return PermissionError(playerid);

    if(!isnull(params) && !strcmp(params, "off", true))
    {
        if(GetPlayerState(playerid) != PLAYER_STATE_SPECTATING)
            return Error(playerid, "You are not spectating any player.");

		pData[pData[playerid][pSpec]][playerSpectated]--;
        PlayerSpectatePlayer(playerid, INVALID_PLAYER_ID);
        PlayerSpectateVehicle(playerid, INVALID_VEHICLE_ID);

        SetSpawnInfo(playerid, 0, pData[playerid][pSkin], pData[playerid][pPosX], pData[playerid][pPosY], pData[playerid][pPosZ], pData[playerid][pPosA], 0, 0, 0, 0, 0, 0);
        TogglePlayerSpectating(playerid, false);
        pData[playerid][pSpec] = -1;

        return Servers(playerid, "You are no longer in spectator mode.");
    }
	new otherid;
    if(sscanf(params, "u", otherid))
        return Usage(playerid, "/overdosespec [playerid/PartOfName] - Type '/overdosespec off' to stop spectating.");

    if(!IsPlayerConnected(otherid))
        return Error(playerid, "Player belum masuk!");
		
	if(otherid == playerid)
		return Error(playerid, "You can't spectate yourself bro..");

    if(pData[playerid][pAdmin] < pData[otherid][pAdmin])
        return Error(playerid, "You can't spectate admin higher than you.");
		
	if(pData[otherid][pSpawned] == 0)
	{
	    Error(playerid, "%s(%i) isn't spawned!", pData[otherid][pName], otherid);
	    return true;
	}

    if(GetPlayerState(playerid) != PLAYER_STATE_SPECTATING)
    {
        GetPlayerPos(playerid, pData[playerid][pPosX], pData[playerid][pPosY], pData[playerid][pPosZ]);
        GetPlayerFacingAngle(playerid, pData[playerid][pPosA]);

        pData[playerid][pInt] = GetPlayerInterior(playerid);
        pData[playerid][pWorld] = GetPlayerVirtualWorld(playerid);
    }
    SetPlayerInterior(playerid, GetPlayerInterior(otherid));
    SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(otherid));

    TogglePlayerSpectating(playerid, 1);

    if(IsPlayerInAnyVehicle(otherid))
	{
		new vID = GetPlayerVehicleID(otherid);
        PlayerSpectateVehicle(playerid, GetPlayerVehicleID(otherid));
		if(GetPlayerState(otherid) == PLAYER_STATE_DRIVER)
	    {
	    	Servers(playerid, "You are now spectating %s(%i) who is driving a %s(%d).", pData[otherid][pName], otherid, GetVehicleModelName(GetVehicleModel(vID)), vID);
		}
		else
		{
		    Servers(playerid, "You are now spectating %s(%i) who is a passenger in %s(%d).", pData[otherid][pName], otherid, GetVehicleModelName(GetVehicleModel(vID)), vID);
		}
	}
    else
	{
        PlayerSpectatePlayer(playerid, otherid);
	}
	pData[otherid][playerSpectated]++;
    SendStaffMessage(COLOR_RED, "%s now spectating %s (ID: %d).", pData[playerid][pAdminname], pData[otherid][pName], otherid);
    Servers(playerid, "You are now spectating %s (ID: %d).", pData[otherid][pName], otherid);
    pData[playerid][pSpec] = otherid;
    return 1;
}

CMD:togadminchat(playerid)
{
	if (pData[playerid][pAdmin] < 1)
	    return ShowNotifError(playerid, "You don't have permission to use this command.", 10000);
	if(!pData[playerid][pTogAdminchat])
	{
		pData[playerid][pTogAdminchat] = 1;
		Info(playerid, "Anda telah menonaktifkan Admin Chat");
	}
	else
	{
		pData[playerid][pTogAdminchat] = 0;
		Info(playerid, "Anda telah mengaktifkan Admin Chat");
	}
	return 1;
}

CMD:togreport(playerid)
{
	if (pData[playerid][pAdmin] < 1)
	    return ShowNotifError(playerid, "You don't have permission to use this command.", 10000);
	if(!pData[playerid][pTogReport])
	{
		pData[playerid][pTogReport] = 1;
		Info(playerid, "Anda telah menonaktifkan Report logs");
	}
	else
	{
		pData[playerid][pTogReport] = 0;
		Info(playerid, "Anda telah mengaktifkan Report logs");
	}
	return 1;
}

CMD:togask(playerid)
{
	if (pData[playerid][pAdmin] < 1)
	    return ShowNotifError(playerid, "You don't have permission to use this command.", 10000);
	if(!pData[playerid][pTogAsk])
	{
		pData[playerid][pTogAsk] = 1;
		Info(playerid, "Anda telah menonaktifkan Ask logs");
	}
	else
	{
		pData[playerid][pTogAsk] = 0;
		Info(playerid, "Anda telah mengaktifkan Ask logs");
	}
	return 1;
}

#define DIALOG_FACTION_CORE_LIST 31210

CMD:factionlist(playerid, params[])
{
    #pragma unused params
    if (pData[playerid][pAdmin] < 5)
        return PermissionError(playerid);
    mysql_tquery(g_SQL,
        "SELECT faction_id, faction_name, faction_type, enabled FROM factions ORDER BY faction_id ASC",
        "FactionCore_FactionListLoaded", "i", playerid);
    return 1;
}

function FactionCore_FactionListLoaded(playerid)
{
    if (!IsPlayerConnected(playerid) || pData[playerid][pAdmin] < 5) return 1;

    new list[32768], line[160], rows = cache_num_rows();
    format(list, sizeof(list), "Faction ID\tFaction Name\tType\tStatus\n");
    for (new row; row < rows; row++)
    {
        new factionid, enabled, factionName[MAX_FACTION_NAME], factionType[17];
        cache_get_value_name_int(row, "faction_id", factionid);
        cache_get_value_name_int(row, "enabled", enabled);
        cache_get_value_name(row, "faction_name", factionName, sizeof(factionName));
        cache_get_value_name(row, "faction_type", factionType, sizeof(factionType));
        // factionid is read from the DB; never substitute the display row index.
        format(line, sizeof(line), "%d\t%s\t%s\t%s\n",
            factionid, factionName, factionType, enabled ? ("Enabled") : ("Disabled"));
        strcat(list, line, sizeof(list));
    }
    ShowPlayerDialog(playerid, DIALOG_FACTION_CORE_LIST, DIALOG_STYLE_TABLIST_HEADERS,
        "Faction Registry", list, "Close", "");
    return 1;
}
