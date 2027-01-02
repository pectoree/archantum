forward Paycheck_ProcessOnline(playerid);

//----------[ Function Login Register]----------
function LoadUcpAccount(playerid, race_check)
{
	new rows = cache_num_rows(), query[254], PlayerIP[16];
	
	if (race_check != g_MysqlRaceCheck[playerid])
		return KickEx(playerid);

	SetPlayerPos(playerid, 1094.34, -2037.15, 82.75);
	InterpolateCameraPos(playerid, 1533.116943, -1367.901367, 332.058013, 628.761047, -1764.393554, 19.677539, 35000);
    InterpolateCameraLookAt(playerid, 1529.958251, -1371.210693, 330.040313, 629.909790, -1769.228637, 19.127872, 35000);

 	SetTimerEx("ShowPlayerTopTen", 0000, false, "d", playerid);

	if(rows)
	{
		cache_get_value_name_int(0, "reg_id", pData[playerid][pUcpID]);
		cache_get_value_name(0, "password", pData[playerid][pPassword], 65);
		cache_get_value_name(0, "salt", pData[playerid][pSalt], 17);
		cache_get_value_name_int(0, "register", pData[playerid][pUcpRegister]);
		cache_get_value_name_int(0, "pin_code", pData[playerid][pUcpPin]);

		if(GeStatustUcpLogin(playerid) != 0)
		{
			Error(playerid, "Akun UCP ini sedang digunakan!");
			KickEx(playerid);
			return 1;
		}
		if(pData[playerid][pUcpRegister] != 0)
		{
			new lstring[512];
			format(lstring, sizeof(lstring), ""WHITE_E"Akun ini sudah terverifikasi!"WHITE_E"\n\nUCP: "YELLOW_E"%s\n"WHITE_E"Attemps: "YELLOW_E"%d/3"WHITE_E"\n\nHarap login dengan password anda:", pData[playerid][pName], pData[playerid][pAttemps]);
			LoginUI_Show(playerid);
		}
		else
		{
			new lstring[512];
			format(lstring, sizeof(lstring), ""WHITE_E"Akun ini belum terverifikasi!"WHITE_E"\n\nUCP: "YELLOW_E"%s\n"WHITE_E"Attemps: "YELLOW_E"%d/3\n\n"WHITE_E"Masukan PIN yang telah diberikan oleh bot discord:", pData[playerid][pName], pData[playerid][pAttemps]);
			ShowPlayerDialog(playerid, UCP_PIN, DIALOG_STYLE_INPUT, "Account Verification", lstring, "Register", "Abort");
		}
	}
	else
	{
		if(IsValidUcpName(pData[playerid][pName]))
		{
			new str[512];
			format(str, sizeof(str), ""WHITE_E"UCP Name: "YELLOW_E"%s\n\n"RED_E"ERROR: "WHITE_E"Akun UCP dengan nama tersebut belum terdaftar di database.", pData[playerid][pName]);
			ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Account Verification", str, "Close", "");
			KickEx(playerid);
		}
	}
	mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM `banneds` WHERE `name` = '%s' OR `ip` = '%s' OR (`longip` != 0 AND (`longip` & %i) = %i) LIMIT 1", pData[playerid][pName], pData[playerid][pIP], BAN_MASK, (Ban_GetLongIP(PlayerIP) & BAN_MASK));
	mysql_tquery(g_SQL, query, "CheckBan", "i", playerid);
	return 1;
}

function CheckBan(playerid)
{
	if(cache_num_rows() > 0)
	{
		new Reason[40], PlayerName[24], BannedName[24];
	    new banTime_Int, banDate, banIP[16];
		cache_get_value_name(0, "name", BannedName);
		cache_get_value_name(0, "admin", PlayerName);
		cache_get_value_name(0, "reason", Reason);
		cache_get_value_name(0, "ip", banIP);
		cache_get_value_name_int(0, "ban_expire", banTime_Int);
		cache_get_value_name_int(0, "ban_date", banDate);

		new currentTime = gettime();
        if(banTime_Int != 0 && banTime_Int <= currentTime) // Unban the player.
		{
			new query[248];
			mysql_format(g_SQL, query, sizeof(query), "DELETE FROM banneds WHERE name = '%s'", pData[playerid][pName]);
			mysql_tquery(g_SQL, query);
				
			Servers(playerid, "Welcome back to server, its been %s since your ban was lifted.", ReturnTimelapse(banTime_Int, gettime()));
		}
		else
		{
			foreach(new pid : Player)
			{
				if(pData[pid][pTogLog] == 0)
				{
					SendClientMessageEx(pid, COLOR_RED, "Server: "GREY2_E"%s(%i) has been auto-kicked for ban evading.", pData[playerid][pName], playerid);
				}
			}
			new query[248], PlayerIP[16];
  			mysql_format(g_SQL, query, sizeof query, "UPDATE `banneds` SET `last_activity_timestamp` = %i WHERE `name` = '%s'", gettime(), pData[playerid][pName]);
			mysql_tquery(g_SQL, query);
				
			pData[playerid][IsLoggedIn] = false;
			printf("[BANNED INFO]: Ban Getting Called on %s", pData[playerid][pName]);
			GetPlayerIp(playerid, PlayerIP, sizeof(PlayerIP));
			
			InfoTD_MSG(playerid, 5000, "~r~~h~You are banned from this server!");
			//for(new l; l < 20; l++) SendClientMessage(playerid, COLOR_DARK, "\n");
			SendClientMessage(playerid, COLOR_RED, "You are banned from this server!");
			if(banTime_Int == 0)
			{
				new lstr[512];
				format(lstr, sizeof(lstr), "{FF0000}You are banned from this server!\n\n"LB2_E"Ban Info:\n{FF0000}UCP Name/Character Name: {778899}%s\n{FF0000}IP: {778899}%s\n{FF0000}Admin: {778899}%s\n{FF0000}Ban Date: {778899}%s\n{FF0000}Ban Reason: {778899}%s\n{FF0000}Ban Time: {778899}Permanent\n\n{FFFFFF}Merasa tidak bersalah terkena banned? Appeal di Discord Archantum Roleplay", BannedName, PlayerIP, PlayerName, ReturnDate(banDate), Reason);
				ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"BANNED", lstr, "Exit", "");
			}
			else
			{
				new lstr[512];
				format(lstr, sizeof(lstr), "{FF0000}You are banned from this server!\n\n"LB2_E"Ban Info:\n{FF0000}UCP Name/Character Name: {778899}%s\n{FF0000}IP: {778899}%s\n{FF0000}Admin: {778899}%s\n{FF0000}Ban Date: {778899}%s\n{FF0000}Ban Reason: {778899}%s\n{FF0000}Ban Time: {778899}%s\n\n{FFFFFF}Merasa tidak bersalah terkena banned? Appeal di Discord Archantum Roleplay ", BannedName, PlayerIP, PlayerName, ReturnDate(banDate), Reason, ReturnTimelapse(gettime(), banTime_Int));
				ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, ""RED_E"BANNED", lstr, "Exit", "");
			}
			KickEx(playerid);
			return 1;
  		}
	}
	return 1;
}

function AssignPlayerData(playerid)
{
	new aname[MAX_PLAYER_NAME], ucpname[MAX_PLAYER_NAME], twname[MAX_PLAYER_NAME], email[40], age[128], ip[128], regdate[50], lastlogin[50];
	
	if(pData[playerid][pID] < 1)
	{
		Error(playerid, "Database player not found!");
		KickEx(playerid);
		return 1;
	}	
	//cache_get_value_name_int(0, "reg_id", pData[playerid][pID]);
	cache_get_value_name(0, "ucp_name", ucpname);
	format(pData[playerid][pUcp], MAX_PLAYER_NAME, "%s", ucpname);
	cache_get_value_name(0, "adminname", aname);
	format(pData[playerid][pAdminname], MAX_PLAYER_NAME, "%s", aname);
	cache_get_value_name(0, "twittername", twname);
	format(pData[playerid][pTwittername], MAX_PLAYER_NAME, "%s", twname);
	cache_get_value_name(0, "ip", ip);
	format(pData[playerid][pIP], 128, "%s", ip);
	cache_get_value_name(0, "email", email);
	format(pData[playerid][pEmail], 40, "%s", email);
	cache_get_value_name_int(0, "admin", pData[playerid][pAdmin]);
	cache_get_value_name_int(0, "helper", pData[playerid][pHelper]);
	cache_get_value_name_int(0, "level", pData[playerid][pLevel]);
	cache_get_value_name_int(0, "levelup", pData[playerid][pLevelUp]);
	cache_get_value_name_int(0, "vip", pData[playerid][pVip]);
	cache_get_value_name_int(0, "vip_time", pData[playerid][pVipTime]);
	cache_get_value_name_int(0, "gold", pData[playerid][pGold]);
	cache_get_value_name(0, "reg_date", regdate);
	format(pData[playerid][pRegDate], 128, "%s", regdate);
	cache_get_value_name(0, "last_login", lastlogin);
	format(pData[playerid][pLastLogin], 128, "%s", lastlogin);
	cache_get_value_name_int(0, "money", pData[playerid][pMoney]);
	cache_get_value_name_int(0, "bmoney", pData[playerid][pBankMoney]);
	cache_get_value_name_int(0, "brek", pData[playerid][pBankRek]);
	cache_get_value_name_int(0, "bankcard_expiry", pData[playerid][pBankCardExpiry]);
	cache_get_value_name_int(0, "phone", pData[playerid][pPhone]);
	cache_get_value_name_int(0, "phonecredit", pData[playerid][pPhoneCredit]);
	cache_get_value_name_int(0, "phonebook", pData[playerid][pPhoneBook]);
	cache_get_value_name_int(0, "gpsins", pData[playerid][pGpsIns]);
	cache_get_value_name_int(0, "twtins", pData[playerid][pTwtIns]);
	cache_get_value_name_int(0, "aonains", pData[playerid][pAonaIns]);
	cache_get_value_name_int(0, "radarin", pData[playerid][pRadarIns]);
	cache_get_value_name_int(0, "radar_cooldown_until", FishRadarAppCooldown[playerid]);
	FishRadarAppCooldownPlayerDbId[playerid] = pData[playerid][pID];
	cache_get_value_name_int(0, "wt", pData[playerid][pWT]);
	cache_get_value_name_int(0, "hours", pData[playerid][pHours]);
	cache_get_value_name_int(0, "minutes", pData[playerid][pMinutes]);
	cache_get_value_name_int(0, "seconds", pData[playerid][pSeconds]);
	cache_get_value_name_int(0, "paycheck", pData[playerid][pPaycheck]);
	cache_get_value_name_int(0, "skin", pData[playerid][pSkin]);
	cache_get_value_name_int(0, "facskin", pData[playerid][pFacSkin]);
	cache_get_value_name_int(0, "gender", pData[playerid][pGender]);
	cache_get_value_name(0, "age", age);
	format(pData[playerid][pAge], 128, "%s", age);
	cache_get_value_name(0, "origin", pData[playerid][pOrigin]);
	cache_get_value_name(0, "ethnic_race", pData[playerid][pEthnic]);
	cache_get_value_name_int(0, "height", pData[playerid][pHeight]);
	cache_get_value_name_int(0, "weight", pData[playerid][pWeight]);
	cache_get_value_name(0, "arch_id_no", pData[playerid][pArchIdNo]);
	cache_get_value_name_int(0, "idcard_issued_at", pData[playerid][pIDCardIssuedAt]);
	cache_get_value_name_int(0, "indoor", pData[playerid][pInDoor]);
	cache_get_value_name_int(0, "inhouse", pData[playerid][pInHouse]);
	cache_get_value_name_int(0, "inbiz", pData[playerid][pInBiz]);
	cache_get_value_name_float(0, "posx", pData[playerid][pPosX]);
	cache_get_value_name_float(0, "posy", pData[playerid][pPosY]);
	cache_get_value_name_float(0, "posz", pData[playerid][pPosZ]);
	cache_get_value_name_float(0, "posa", pData[playerid][pPosA]);
	cache_get_value_name_int(0, "interior", pData[playerid][pInt]);
	cache_get_value_name_int(0, "world", pData[playerid][pWorld]);
	cache_get_value_name_float(0, "health", pData[playerid][pHealth]);
	cache_get_value_name_float(0, "armour", pData[playerid][pArmour]);
	cache_get_value_name_int(0, "hunger", pData[playerid][pHunger]);
	cache_get_value_name_int(0, "energy", pData[playerid][pEnergy]);
	cache_get_value_name_int(0, "stress", pData[playerid][pStress]);
	cache_get_value_name_int(0, "sick", pData[playerid][pSick]);
	// pSickTime is a runtime damage interval, not a persisted timestamp.
	// Restart its interval on login while retaining the durable sick flag.
	pData[playerid][pSickTime] = (pData[playerid][pSick] == 1) ? gettime() : 0;
	pData[playerid][pSickIconShown] = false;
	cache_get_value_name_int(0, "hospital", pData[playerid][pHospital]);
	cache_get_value_name_int(0, "injured", pData[playerid][pInjured]);
	cache_get_value_name_int(0, "duty", pData[playerid][pOnDuty]);
	cache_get_value_name_int(0, "faction_duty_minutes", pData[playerid][pFactionDutyMinutes]);
	cache_get_value_name_int(0, "dutytime", pData[playerid][pOnDutyTime]);
	cache_get_value_name_int(0, "faction", pData[playerid][pFaction]);
    pData[playerid][pFactionType][0]=EOS;
    cache_get_value_name(0,"faction_type",pData[playerid][pFactionType],12);
	cache_get_value_name_int(0, "factionrank", pData[playerid][pFactionRank]);
	cache_get_value_name_int(0, "factionlead", pData[playerid][pFactionLead]);
	cache_get_value_name_int(0, "family", pData[playerid][pFamily]);
	cache_get_value_name_int(0, "familyrank", pData[playerid][pFamilyRank]);
	cache_get_value_name_int(0, "workshop", pData[playerid][pWorkshop]);
	cache_get_value_name_int(0, "workshoprank", pData[playerid][pWorkshopRank]);
	cache_get_value_name_int(0, "jail", pData[playerid][pJail]);
	cache_get_value_name_int(0, "jail_time", pData[playerid][pJailTime]);
	cache_get_value_name_int(0, "rehab", pData[playerid][pRehab]);
	cache_get_value_name_int(0, "rehab_time", pData[playerid][pRehabTime]);
	cache_get_value_name_int(0, "drug_use_count", pData[playerid][pUseDrug]);
	cache_get_value_name_int(0, "drug_test_value", pData[playerid][pDrugTestValue]);
	cache_get_value_name_int(0, "drug_test_time", pData[playerid][pDrugTestTime]);
	cache_get_value_name_int(0, "health_cert_time", pData[playerid][pHealthCertTime]);
	cache_get_value_name_int(0, "testdrug", pData[playerid][pTdrug]);
	cache_get_value_name_int(0, "criminal_cert_time", pData[playerid][pCriminalCertTime]);
	// Older builds stored certificate issue timestamps. Convert only recent legacy records once.
	new certNow=gettime(), certWindow=14*86400;
	if(pData[playerid][pHealthCertTime]>0&&pData[playerid][pHealthCertTime]<=certNow&&pData[playerid][pHealthCertTime]>certNow-certWindow)
		pData[playerid][pHealthCertTime]+=certWindow;
	if(pData[playerid][pCriminalCertTime]>0&&pData[playerid][pCriminalCertTime]<=certNow&&pData[playerid][pCriminalCertTime]>certNow-certWindow)
		pData[playerid][pCriminalCertTime]+=certWindow;
	cache_get_value_name_int(0, "robbing", pData[playerid][pRobbing]);
	cache_get_value_name_int(0, "robbing_time", pData[playerid][pRobbingTime]);
	cache_get_value_name_int(0, "arrest", pData[playerid][pArrest]);
	cache_get_value_name_int(0, "arrest_time", pData[playerid][pArrestTime]);
	cache_get_value_name_int(0, "warn", pData[playerid][pWarn]);
	cache_get_value_name_int(0, "job", pData[playerid][pJob]);
	cache_get_value_name_int(0, "job2", pData[playerid][pJob2]);
	cache_get_value_name_int(0, "jobtime", pData[playerid][pJobTime]);
	cache_get_value_name_int(0, "sidejobtime", pData[playerid][pSideJobTime]);
	cache_get_value_name_int(0, "exitjob", pData[playerid][pExitJob]);
	cache_get_value_name_int(0, "taxitime", pData[playerid][pTaxiTime]);
	cache_get_value_name_int(0, "medicine", pData[playerid][pMedicine]);
	cache_get_value_name_int(0, "medkit", pData[playerid][pMedkit]);
	cache_get_value_name_int(0, "mask", pData[playerid][pMask]);
	cache_get_value_name_int(0, "helmet", pData[playerid][pHelmet]);
	cache_get_value_name_int(0, "fightingstyle", pData[playerid][pFightingStyle]);
	cache_get_value_name_int(0, "snack", pData[playerid][pSnack]);
	cache_get_value_name_int(0, "sprunk", pData[playerid][pSprunk]);
	cache_get_value_name_int(0, "gas", pData[playerid][pGas]);
	cache_get_value_name_int(0, "bandage", pData[playerid][pBandage]);
	cache_get_value_name_int(0, "gps", pData[playerid][pGPS]);
	cache_get_value_name_int(0, "material", pData[playerid][pMaterial]);
	cache_get_value_name_int(0, "component", pData[playerid][pComponent]);
	cache_get_value_name_int(0, "food", pData[playerid][pFood]);
	cache_get_value_name_int(0, "seed", pData[playerid][pSeed]);
	cache_get_value_name_int(0, "potato", pData[playerid][pPotato]);
	cache_get_value_name_int(0, "wheat", pData[playerid][pWheat]);
	cache_get_value_name_int(0, "orange", pData[playerid][pOrange]);
	cache_get_value_name_int(0, "price1", pData[playerid][pPrice1]);
	cache_get_value_name_int(0, "price2", pData[playerid][pPrice2]);
	cache_get_value_name_int(0, "price3", pData[playerid][pPrice3]);
	cache_get_value_name_int(0, "price4", pData[playerid][pPrice4]);
	cache_get_value_name_int(0, "marijuana", pData[playerid][pMarijuana]);
	cache_get_value_name_int(0, "ephedrine", pData[playerid][pEphedrine]);
	cache_get_value_name_int(0, "cocaine", pData[playerid][pCocaine]);
	cache_get_value_name_int(0, "meth", pData[playerid][pMeth]);
	cache_get_value_name_int(0, "muriatic", pData[playerid][pMuriatic]);
	cache_get_value_name_int(0, "plant", pData[playerid][pPlant]);
	cache_get_value_name_int(0, "plant_time", pData[playerid][pPlantTime]);
	cache_get_value_name_int(0, "fishtool", pData[playerid][pFishTool]);
	cache_get_value_name_int(0, "fish", pData[playerid][pFish]);
	cache_get_value_name_int(0, "worm", pData[playerid][pWorm]);
	cache_get_value_name_int(0, "idcard", pData[playerid][pIDCard]);
	cache_get_value_name_int(0, "idcard_time", pData[playerid][pIDCardTime]);
	cache_get_value_name_int(0, "drivelic", pData[playerid][pDriveLic]);
	cache_get_value_name_int(0, "drivelic_time", pData[playerid][pDriveLicTime]);
	cache_get_value_name_int(0, "lumberlic", pData[playerid][pLumberLic]);
	cache_get_value_name_int(0, "lumberlic_time", pData[playerid][pLumberLicTime]);
	cache_get_value_name_int(0, "trucklic", pData[playerid][pTruckLic]);
	cache_get_value_name_int(0, "trucklic_time", pData[playerid][pTruckLicTime]);
	cache_get_value_name_int(0, "weaponlic", pData[playerid][pWeapLic]);
	cache_get_value_name_int(0, "weaponlic_time", pData[playerid][pWeapLicTime]);
	cache_get_value_name_int(0, "hbemode", pData[playerid][pHBEMode]);
	cache_get_value_name_int(0, "helptype", pData[playerid][pHelpType]);
	cache_get_value_name_int(0, "togpm", pData[playerid][pTogPM]);
	cache_get_value_name_int(0, "toglog", pData[playerid][pTogLog]);
	cache_get_value_name_int(0, "togads", pData[playerid][pTogAds]);
	cache_get_value_name_int(0, "togwt", pData[playerid][pTogWT]);
    pData[playerid][pTogTwitter] = 1;
	cache_get_value_name_int(0, "togtwitter", pData[playerid][pTogTwitter]);
	cache_get_value_name_int(0, "togreport", pData[playerid][pTogReport]);
	cache_get_value_name_int(0, "togask", pData[playerid][pTogAsk]);
	cache_get_value_name_int(0, "togadminchat", pData[playerid][pTogAdminchat]);
	cache_get_value_name_int(0, "togspeedcam", pData[playerid][pTogSpeedcam]);
	cache_get_value_name_int(0, "daging", pData[playerid][pDaging]);
	cache_get_value_name_int(0, "gandum", pData[playerid][pGandum]);
	cache_get_value_name_int(0, "susu", pData[playerid][pSusu]);
	cache_get_value_name_int(0, "susuolah", pData[playerid][pSusuolah]);
	cache_get_value_name_int(0, "staterpack", pData[playerid][pStarterPack]);
	
	cache_get_value_name_int(0, "Gun1", pData[playerid][pGuns][0]);
	cache_get_value_name_int(0, "Gun2", pData[playerid][pGuns][1]);
	cache_get_value_name_int(0, "Gun3", pData[playerid][pGuns][2]);
	cache_get_value_name_int(0, "Gun4", pData[playerid][pGuns][3]);
	cache_get_value_name_int(0, "Gun5", pData[playerid][pGuns][4]);
	cache_get_value_name_int(0, "Gun6", pData[playerid][pGuns][5]);
	cache_get_value_name_int(0, "Gun7", pData[playerid][pGuns][6]);
	cache_get_value_name_int(0, "Gun8", pData[playerid][pGuns][7]);
	cache_get_value_name_int(0, "Gun9", pData[playerid][pGuns][8]);
	cache_get_value_name_int(0, "Gun10", pData[playerid][pGuns][9]);
	cache_get_value_name_int(0, "Gun11", pData[playerid][pGuns][10]);
	cache_get_value_name_int(0, "Gun12", pData[playerid][pGuns][11]);
	cache_get_value_name_int(0, "Gun13", pData[playerid][pGuns][12]);
	
	cache_get_value_name_int(0, "Ammo1", pData[playerid][pAmmo][0]);
	cache_get_value_name_int(0, "Ammo2", pData[playerid][pAmmo][1]);
	cache_get_value_name_int(0, "Ammo3", pData[playerid][pAmmo][2]);
	cache_get_value_name_int(0, "Ammo4", pData[playerid][pAmmo][3]);
	cache_get_value_name_int(0, "Ammo5", pData[playerid][pAmmo][4]);
	cache_get_value_name_int(0, "Ammo6", pData[playerid][pAmmo][5]);
	cache_get_value_name_int(0, "Ammo7", pData[playerid][pAmmo][6]);
	cache_get_value_name_int(0, "Ammo8", pData[playerid][pAmmo][7]);
	cache_get_value_name_int(0, "Ammo9", pData[playerid][pAmmo][8]);
	cache_get_value_name_int(0, "Ammo10", pData[playerid][pAmmo][9]);
	cache_get_value_name_int(0, "Ammo11", pData[playerid][pAmmo][10]);
	cache_get_value_name_int(0, "Ammo12", pData[playerid][pAmmo][11]);
	cache_get_value_name_int(0, "Ammo13", pData[playerid][pAmmo][12]);
	
	for (new i; i < 17; i++)
	{
		WeaponSettings[playerid][i][Position][0] = -0.116;
		WeaponSettings[playerid][i][Position][1] = 0.189;
		WeaponSettings[playerid][i][Position][2] = 0.088;
		WeaponSettings[playerid][i][Position][3] = 0.0;
		WeaponSettings[playerid][i][Position][4] = 44.5;
		WeaponSettings[playerid][i][Position][5] = 0.0;
		WeaponSettings[playerid][i][Bone] = 1;
		WeaponSettings[playerid][i][Hidden] = false;
	}
	WeaponTick[playerid] = 0;
	EditingWeapon[playerid] = 0;
	new string[128];
	mysql_format(g_SQL, string, sizeof(string), "SELECT * FROM weaponsettings WHERE Owner = '%d'", pData[playerid][pID]);
	mysql_tquery(g_SQL, string, "OnWeaponsLoaded", "d", playerid);

	new invQuery[256];
	mysql_format(g_SQL, invQuery, sizeof(invQuery), "SELECT * FROM `inventory` WHERE `ID` = '%d'", pData[playerid][pID]);
	mysql_tquery(g_SQL, invQuery, "LoadPlayerItems", "d", playerid);
	Fish_LoadPlayerStock(playerid);
	
	KillTimer(pData[playerid][LoginTimer]);
	pData[playerid][LoginTimer] = 0;
	pData[playerid][IsLoggedIn] = true;

	for(new i = 0; i != MAX_INVENTORY; i ++) 
	{
		if(InventoryData[playerid][i][invExists]) 
		{
			InventoryData[playerid][i][invExists] = false;
			InventoryData[playerid][i][invModel] = 0;
			InventoryData[playerid][i][invQuantity] = 0;
		}
	}

	LoginUI_Hide(playerid);           

	Servers(playerid, "Hallo "LB_E"%s"WHITE_E"! Welcome back to Archantum Roleplay", ReturnName(playerid));
	Servers(playerid, "Last login: "YELLOW_E"%s", pData[playerid][pLastLogin]);
	Servers(playerid, "Successfully loaded your characters database in "RED_E"%dms", GetPlayerPing(playerid));
	Servers(playerid, "Don't Forget to Follow Server Rules!");
	
	SetSpawnInfo(playerid, NO_TEAM, pData[playerid][pSkin], pData[playerid][pPosX], pData[playerid][pPosY], pData[playerid][pPosZ], pData[playerid][pPosA], 0, 0, 0, 0, 0, 0);
	SpawnPlayer(playerid);
	
	LoadLunarSystem(playerid);
	MySQL_LoadPlayerToys(playerid);
	LoadPlayerVehicle(playerid);
	RefreshMapJobDaging(playerid);
	LoadArea(playerid);
	RefreshMapJobSapi(playerid);
	RefreshMapSacf(playerid);

	/*new mstr[64];
	format(mstr, sizeof(mstr), "{004BFF}ID : {FFFFFF}%i", playerid);
	pData[playerid][pLabel] = Create3DTextLabel(mstr, 0x008080FF, 30.0, 40.0, 50.0, 40.0, 0);
	Attach3DTextLabelToPlayer(pData[playerid][pLabel], playerid, 0.0, 0.0, 0.6);*/

	return 1;
}

function OnPlayerRegister(playerid)
{
	if(!IsPlayerConnected(playerid)) return 1;
	if(pData[playerid][IsLoggedIn] == true)
		return Error(playerid, "You already logged in!");

	new insertedId=cache_insert_id();
	if(insertedId<1)
	{
		DeletePVar(playerid,"NewCharFirstSpawnPending");
		RegisterUI_Show(playerid);
		return Error(playerid,"Character registration failed. Please retry.");
	}
	pData[playerid][pID] = insertedId;
	new profileSerial = (pData[playerid][pID] % 90000) + 10000;
	format(pData[playerid][pArchIdNo], 8, "%05d", profileSerial);
	new profileQuery[160];
	mysql_format(g_SQL, profileQuery, sizeof(profileQuery),
		"UPDATE players SET arch_id_no='%e' WHERE reg_id=%d LIMIT 1",
		pData[playerid][pArchIdNo], pData[playerid][pID]);
	mysql_tquery(g_SQL, profileQuery);
	pData[playerid][IsLoggedIn] = true;

	pData[playerid][pPosX] = DEFAULT_POS_X;
	pData[playerid][pPosY] = DEFAULT_POS_Y;
	pData[playerid][pPosZ] = DEFAULT_POS_Z;
	pData[playerid][pPosA] = DEFAULT_POS_A;
	pData[playerid][pInt] = 0;
	pData[playerid][pWorld] = 0;
	if(pData[playerid][pGender] < 1 || pData[playerid][pGender] > 2) pData[playerid][pGender] = 0;
	pData[playerid][pHelpType] = 0;
	
	format(pData[playerid][pAdminname], MAX_PLAYER_NAME, "None");
	format(pData[playerid][pEmail], 40, "None");
	format(pData[playerid][pTwittername], 40, "None");
	pData[playerid][pHealth] = 100.0;
	pData[playerid][pArmour] = 0.0;
	pData[playerid][pLevel] = 1;
	pData[playerid][pHunger] = 100;
	pData[playerid][pEnergy] = 100;
	pData[playerid][pMoney] = FirstSpawnPrice;
	pData[playerid][pBankMoney] = 500;
	pData[playerid][pWorkshop] = -1;
	pData[playerid][pFightingStyle] = 4;
	
	new query[128], rand = RandomEx(100000, 999999);
	new rek = rand;
	mysql_format(g_SQL, query, sizeof(query), "SELECT brek FROM players WHERE brek='%d'", rek);
	mysql_tquery(g_SQL, query, "BankRek", "id", playerid, rek);

	LoginUI_Hide(playerid);
	
	SetSpawnInfo(playerid, NO_TEAM, 0, pData[playerid][pPosX], pData[playerid][pPosY], pData[playerid][pPosZ], pData[playerid][pPosA], 0, 0, 0, 0, 0, 0);
	SpawnPlayer(playerid);
	if(GetPVarInt(playerid,"NewCharFirstSpawnPending")==1)
	{
		DeletePVar(playerid,"NewCharFirstSpawnPending");
		SetPVarInt(playerid,"NewCitizenWelcomePending",1);
		ShowPlayerDialog(playerid,DIALOG_FIRST_SPAWN,DIALOG_STYLE_LIST,
			"First Spawn","Market Station\nUnity Station\nGlen Park","Select","Cancel");
	}

	LoadLunarSystem(playerid);

	return 1;
}

function BankRek(playerid, brek)
{
	if(cache_num_rows() > 0)
	{
		//Rekening Exist
		new query[128], rand = RandomEx(100000, 999999);
		new rek = rand;
		mysql_format(g_SQL, query, sizeof(query), "SELECT brek FROM players WHERE brek='%d'", rek);
		mysql_tquery(g_SQL, query, "BankRek", "dd", playerid, rek);
		Info(playerid, "Your Bank rekening number is same with someone. We will research new.");
	}
	else
	{
		new expiry=gettime()+2592000,query[192];
	    mysql_format(g_SQL,query,sizeof(query),"UPDATE players SET brek='%d',bankcard_expiry=%d WHERE reg_id=%d",brek,expiry,pData[playerid][pID]);
		mysql_tquery(g_SQL,query);
		Government_Credit(500,pData[playerid][pID],"BANK_ACCOUNT");
		pData[playerid][pBankRek]=brek;
        pData[playerid][pBankCardExpiry]=expiry;
        Info(playerid,"Rekening bank berhasil dibuat. Arch Bank Card otomatis aktif selama 30 hari.");
	}
    return true;
}

function PhoneNumber(playerid, phone)
{
	if(cache_num_rows() > 0)
	{
		//Rekening Exist
		new query[128], rand = RandomEx(1111, 9888);
		new phones = rand+pData[playerid][pID];
		mysql_format(g_SQL, query, sizeof(query), "SELECT phone FROM players WHERE phone='%d'", phones);
		mysql_tquery(g_SQL, query, "PhoneNumber", "is", playerid, phones);
		Info(playerid, "Your Phone number is same with someone. We will research new.");
	}
	else
	{
		new query[128];
	    mysql_format(g_SQL, query, sizeof(query), "UPDATE players SET phone='%d' WHERE reg_id=%d", phone, pData[playerid][pID]);
		mysql_tquery(g_SQL, query);
		pData[playerid][pPhone] = phone;
	}
    return true;
}

function OnLoginTimeout(playerid)
{
	pData[playerid][LoginTimer] = 0;

	ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Login", "You have been kicked for taking too long to login successfully to your account.", "Okay", "");
	KickEx(playerid);
	return 1;
}


function _KickPlayerDelayed(playerid)
{
	Kick(playerid);
	return 1;
}

function SafeLogin(playerid)
{
	// Main Menu Features.
	SetPlayerVirtualWorld(playerid, 0);
	
	//Filtering Invalid UCP Format Name
	if(!IsValidUcpName(pData[playerid][pName]))
    {
        Error(playerid, "Nama tidak sesuai dengan format UCP.");
        Error(playerid, "Penggunaan nama harus mengikuti format UCP.");
        Error(playerid, "Sebagai contoh: Rulay, Kaizo dll.");
        KickEx(playerid);
    }
}

//---------[Admin Function ]----------

function a_ChangeAdminName(otherplayer, playerid, nname[])
{
	if(cache_num_rows() > 0)
	{
		// Name Exists
		Error(playerid, "Akun "DARK_E"'%s' "GREY_E"Telah ada! Harap gunakan yang lain", nname);
	}
	else
	{
		new query[512];
	    format(query, sizeof(query), "UPDATE players SET adminname='%e' WHERE reg_id=%d", nname, pData[otherplayer][pID]);
		mysql_tquery(g_SQL, query);
		format(pData[otherplayer][pAdminname], MAX_PLAYER_NAME, "%s", nname);
		Servers(playerid, "You has set admin name player %s to %s", pData[otherplayer][pName], nname);
	}
    return true;
}

function LoadStats(playerid, PlayersName[])
{
	if(!cache_num_rows())
	{
		Error(playerid, "Account '%s' does not exist.", PlayersName);
	}
	else
	{
		new email[40], admin, helper, level, levelup, vip, viptime, coin, regdate[40], lastlogin[40], money, bmoney, brek,
			jam, menit, detik, gender, age[40], faction, family, warn, job, job2, int, world;
		cache_get_value_index(0, 0, email);
		cache_get_value_index_int(0, 1, admin);
		cache_get_value_index_int(0, 2, helper);
		cache_get_value_index_int(0, 3, level);
		cache_get_value_index_int(0, 4, levelup);
		cache_get_value_index_int(0, 5, vip);
		cache_get_value_index_int(0, 6, viptime);
		cache_get_value_index_int(0, 7, coin);
		cache_get_value_index(0, 8, regdate);
		cache_get_value_index(0, 9, lastlogin);
		cache_get_value_index_int(0, 10, money);
		cache_get_value_index_int(0, 11, bmoney);
		cache_get_value_index_int(0, 12, brek);
		cache_get_value_index_int(0, 13, jam);
		cache_get_value_index_int(0, 14, menit);
		cache_get_value_index_int(0, 15, detik);
		cache_get_value_index_int(0, 16, gender);
		cache_get_value_index(0, 17, age);
		cache_get_value_index_int(0, 18, faction);
		cache_get_value_index_int(0, 19, family);
		cache_get_value_index_int(0, 20, warn);
		cache_get_value_index_int(0, 21, job);
		cache_get_value_index_int(0, 22, job2);
		cache_get_value_index_int(0, 23, int);
		cache_get_value_index_int(0, 24, world);
		
		new header[248], scoremath = ((level)*5), fac[24], Cache:checkfamily, gstr[2468], query[128];
	
		if(faction == 1)
		{
			fac = "San Andreas Police";
		}
		else if(faction == 2)
		{
			fac = "San Andreas Goverment";
		}
		else if(faction == 3)
		{
			fac = "San Andreas Medic";
		}
		else if(faction == 4)
		{
			fac = "San Andreas News";
		}
		else
		{
			fac = "None";
		}
		
		new name[40];
		if(admin == 1)
		{
			name = ""RED_E"Administrator(1)";
		}
		else if(admin == 2)
		{
			name = ""RED_E"Senior Admin(2)";
		}
		else if(admin == 3)
		{
			name = ""RED_E"Lead Admin(3)";
		}
		else if(admin == 4)
		{
			name = ""RED_E"Head Admin(4)";
		}
		else if(admin== 5)
		{
			name = ""RED_E"Server Owner(5)";
		}
		else if(helper >= 1 && admin == 0)
		{
			name = ""GREEN_E"Helper";
		}
		else
		{
			name = "None";
		}
		
		new name1[30];
		if(vip == 1)
		{
			name1 = ""LG_E"Regular(1)";
		}
		else if(vip == 2)
		{
			name1 = ""YELLOW_E"Premium(2)";
		}
		else if(vip == 3)
		{
			name1 = ""PURPLE_E"VIP Player(3)";
		}
		else
		{
			name1 = "None";
		}
		
		format(query, sizeof(query), "SELECT * FROM `familys` WHERE `ID`='%d'", family);
		checkfamily = mysql_query(g_SQL, query);

		new atext[512];

		new boost = pData[playerid][pBooster];
		new boosttime = pData[playerid][pBoostTime];
		if(boost == 1)
		{
			atext = "{7fff00}Yes";
		}
		else 
		{
			atext = "{ff0000}No";
		}
		
		new rows = cache_num_rows(), fname[128];
		
		if(rows)
		{
			new fam[128];
			cache_get_value_name(0, "name", fam);
			format(fname, 128, fam);
		}
		else
		{
			format(fname, 128, "None");
		}
		
		format(header,sizeof(header),"Stats:"YELLOW_E"%s"WHITE_E" ("BLUE_E"%s"WHITE_E")", PlayersName, ReturnTime());
		format(gstr,sizeof(gstr),""RED_E"In Character"WHITE_E"\n");
		format(gstr,sizeof(gstr),"%sGender: [%s] | Money: ["GREEN_E"%s"WHITE_E"] | Bank: ["GREEN_E"%s"WHITE_E"] | Rekening Bank: [%d] | Phone Number: [None]\n", gstr,(gender == 2) ? ("Female") : ("Male") , FormatMoney(money), FormatMoney(bmoney), brek);
		format(gstr,sizeof(gstr),"%sBirdthdate: [%s] | Job: [None] | Job2: [None] | Faction: [%s] | Family: [%s]\n\n", gstr, age, fac, fname);
		format(gstr,sizeof(gstr),"%s"RED_E"Out of Character"WHITE_E"\n",gstr);
		format(gstr,sizeof(gstr),"%sLevel score: [%d/%d] | Email: [%s] | Warning:[%d/10] | Last Login: [%s]\n", gstr, levelup, scoremath, email, warn, lastlogin);
		format(gstr,sizeof(gstr),"%sStaff: [%s"WHITE_E"] | Time Played: [%d hour(s) %d minute(s) %02d second(s)] | Gold Coin: [%d]\n", gstr, name, jam, menit, detik, coin);
		if(vip != 0)
		{
			format(gstr,sizeof(gstr),"%sInterior: [%d] | Virtual World: [%d] | Register Date: [%s] | VIP Level: [%s"WHITE_E"] | VIP Time: [%s] | Roleplay Booster: [%s"WHITE_E"] | Boost Time: [%s]", gstr, int, world, regdate, name1, ReturnTimelapse(gettime(), viptime), boost, ReturnTimelapse(gettime(), boosttime));
		}
		else
		{
			format(gstr,sizeof(gstr),"%sInterior: [%d] | Virtual World: [%d] | Register Date: [%s] | VIP Level: [%s"WHITE_E"] | VIP Time: [None] | Roleplay Booster: [%s"WHITE_E"] | Boost Time: [%s]", gstr, int, world, regdate, name1, boost, ReturnTimelapse(gettime(), boosttime));
		}
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, header, gstr, "Close", "");
		
		cache_delete(checkfamily);
	}
	return true;
}

function CheckPlayerIP(playerid, zplayerIP[])
{
	new count = cache_num_rows(), datez, line[248], tstr[64], lstr[128];
	if(count)
	{
		datez = 0;
 		line = "";
 		format(line, sizeof(line), "Names matching IP: %s:\n\n", zplayerIP);
 		for(new i = 0; i != count; i++)
		{
			// Get the name  ache and append it to the dialog content
			cache_get_value_index(i, 0, lstr);
			strcat(line, lstr);
			datez ++;

			if(datez == 5)
				strcat(line, "\n"), datez = 0;
			else
				strcat(line, "\t\t");
		}

		tstr = "{ACB5BA}Aliases for {70CAFA}", strcat(tstr, zplayerIP);
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, tstr, line, "Close", "");
	}
	else
 	{
		Error(playerid, "No other accounts from this IP!");
	}
	return 1;
}

function CheckPlayerIP2(playerid, zplayerIP[])
{
	new rows = cache_num_rows(), datez, line[248], tstr[64], lstr[128];
	if(!rows)
	{
		Error(playerid, "No other accounts from this IP!");
	}
	else
 	{
 		datez = 0;
 		line = "";
 		format(line, sizeof(line), "Names matching IP: %s:\n\n", zplayerIP);
 		for(new i = 0; i != rows; i++)
		{
			// Get the name from the cache and append it to the dialog content
			cache_get_value_index(i, 0, lstr);
			strcat(line, lstr);
			datez ++;

			if(datez == 5)
				strcat(line, "\n"), datez = 0;
			else
				strcat(line, "\t\t");
		}

		tstr = "{ACB5BA}Aliases for {70CAFA}", strcat(tstr, zplayerIP);
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, tstr, line, "Close", "");
	}
	return 1;
}

function JailPlayer(playerid)
{
	ShowPlayerDialog(playerid, -1, DIALOG_STYLE_LIST, "Close", "Close", "Close", "Close");
	SetPlayerPositionEx(playerid, -310.64, 1894.41, 34.05, 178.17, 2000);
	SetPlayerInterior(playerid, 10);
	SetPlayerVirtualWorld(playerid, 100);
	SetPlayerWantedLevel(playerid, 0);
	SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
	//ResetPlayerWeaponsEx(playerid);
	pData[playerid][pInBiz] = -1;
	pData[playerid][pInHouse] = -1;
	pData[playerid][pInDoor] = -1;
	pData[playerid][pCuffed] = 0;
	PlayerPlaySound(playerid, 1186, 0, 0, 0);
	return true;
}

function RehabPlayer(playerid)
{
	ShowPlayerDialog(playerid, -1, DIALOG_STYLE_LIST, "Close", "Close", "Close", "Close");
	SetPlayerPositionEx(playerid, 1153.74, -1330.82, -44.28+0.2, 359.26, 2000);
	SetPlayerInterior(playerid, 10);
	SetPlayerVirtualWorld(playerid, 100);
	SetPlayerWantedLevel(playerid, 0);
	SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
	//ResetPlayerWeaponsEx(playerid);
	pData[playerid][pInBiz] = -1;
	pData[playerid][pInHouse] = -1;
	pData[playerid][pInDoor] = -1;
	pData[playerid][pCuffed] = 0;
	PlayerPlaySound(playerid, 1186, 0, 0, 0);
	return true;
}

//-----------[ Banneds Function ]----------

function OnOBanQueryData(adminid, NameToBan[], banReason[], banTime)
{
	new mstr[512];
	mstr = "";
	if(!cache_num_rows())
	{
		Error(adminid, "Account '%s' does not exist.", NameToBan);
	}
	else
	{
		new datez, PlayerIP[16];
		cache_get_value_index(0, 0, PlayerIP);
		if(banTime != 0)
	    {
			datez = gettime() + (banTime * 86400);
            Servers(adminid, "You have temp-banned %s (IP: %s) from the server.", NameToBan, PlayerIP);
			SendClientMessageToAllEx(COLOR_RED, "Server: "GREY2_E"Admin %s telah membanned offline player %s selama %d hari. [Reason: %s]", pData[adminid][pAdminname], NameToBan, banTime, banReason);
		}
		else
		{
			Servers(adminid, "You have permanent-banned %s (IP: %s) from the server.", NameToBan, PlayerIP);
			SendClientMessageToAllEx(COLOR_RED, "Server: "GREY2_E"Admin %s telah membanned offline player %s secara permanent. [Reason: %s]", pData[adminid][pAdminname], NameToBan, banReason);
		}
		new query[512];
		mysql_format(g_SQL, query, sizeof(query), "INSERT INTO banneds(name, ip, admin, reason, ban_date, ban_expire) VALUES ('%s', '%s', '%s', '%s', UNIX_TIMESTAMP(), %d)", NameToBan, PlayerIP, pData[adminid][pAdminname], banReason, datez);
		mysql_tquery(g_SQL, query);
	}
	return true;
}

function OnOBanUcpQueryData(adminid, NameToBan[], banReason[], banTime)
{
	new mstr[512];
	mstr = "";
	if(!cache_num_rows())
	{
		Error(adminid, "Account UCP '%s' does not exist.", NameToBan);
	}
	else
	{
		new datez, PlayerIP[16];
		cache_get_value_index(0, 0, PlayerIP);
		if(banTime != 0)
	    {
			datez = gettime() + (banTime * 86400);
            Servers(adminid, "You have temp-banned %s (IP: %s) from the server.", NameToBan, PlayerIP);
			SendClientMessageToAllEx(COLOR_RED, "Server: "GREY2_E"Admin %s telah membanned offline UCP %s selama %d hari. [Reason: %s]", pData[adminid][pAdminname], NameToBan, banTime, banReason);
		}
		else
		{
			Servers(adminid, "You have permanent-banned %s (IP: %s) from the server.", NameToBan, PlayerIP);
			SendClientMessageToAllEx(COLOR_RED, "Server: "GREY2_E"Admin %s telah membanned offline UCP %s secara permanent. [Reason: %s]", pData[adminid][pAdminname], NameToBan, banReason);
		}
		new query[512];
		mysql_format(g_SQL, query, sizeof(query), "INSERT INTO banneds(name, ip, admin, reason, ban_date, ban_expire) VALUES ('%s', '%s', '%s', '%s', UNIX_TIMESTAMP(), %d)", NameToBan, PlayerIP, pData[adminid][pAdminname], banReason, datez);
		mysql_tquery(g_SQL, query);
	}
	return true;
}


//-------------[ Player Update Function ]----------

function DragUpdate(playerid, targetid)
{
    if(pData[targetid][pDragged] && pData[targetid][pDraggedBy] == playerid)
    {
        static
        Float:fX,
        Float:fY,
        Float:fZ,
        Float:fAngle;

        GetPlayerPos(playerid, fX, fY, fZ);
        GetPlayerFacingAngle(playerid, fAngle);

        fX -= 3.0 * floatsin(-fAngle, degrees);
        fY -= 3.0 * floatcos(-fAngle, degrees);

        SetPlayerPos(targetid, fX, fY, fZ);
        Backpack_UpdateDraggedDrop(targetid);
        SetPlayerInterior(targetid, GetPlayerInterior(playerid));
        SetPlayerVirtualWorld(targetid, GetPlayerVirtualWorld(playerid));
		//ApplyAnimation(targetid, "PED", "BIKE_fall_off", 4.1, 0, 1, 1, 1, 0, 1);
		ApplyAnimation(targetid,"PED","WALK_civi",4.1,1,1,1,1,1);
    }
    return 1;
}

function UnfreezePee(playerid)
{
    TogglePlayerControllable(playerid, 1);
    ClearAnimations(playerid);
	StopLoopingAnim(playerid);
	SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
	return 1;
}

function UnfreezeSleep(playerid)
{
    TogglePlayerControllable(playerid, 1);
    pData[playerid][pEnergy] = 100;
	pData[playerid][pHunger] -= 3;
    ClearAnimations(playerid);
	StopLoopingAnim(playerid);
	SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
	InfoTD_MSG(playerid, 3000, "Sleeping Done!");
	return 1;
}

function RefullCar(playerid, vehicleid)
{
	if(!IsPlayerConnected(playerid)) return 0;
	//if(!IsValidVehicle(vehicleid)) return 0;
	if(!IsValidTimer(pData[playerid][pActivity])) return 0;
	if(GetNearestVehicleToPlayer(playerid, 3.8, false) == vehicleid)
    {
		if(pData[playerid][pActivityTime] >= 100 && IsValidVehicle(vehicleid))
		{
			new fuels = GetVehicleFuel(vehicleid);
		
			SetVehicleFuel(vehicleid, fuels+300);
			InfoTD_MSG(playerid, 8000, "Refulling done!");
			//SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s has successfully refulling the vehicle.", ReturnName(playerid));
			KillTimer(pData[playerid][pActivity]);
			pData[playerid][pActivityTime] = 0;
			HidePlayerProgressBar(playerid, pData[playerid][activitybar]);
			PlayerTextDrawHide(playerid, ActiveTD[playerid]);
		}
		else if(pData[playerid][pActivityTime] < 100 && IsValidVehicle(vehicleid))
		{
			pData[playerid][pActivityTime] += 5;
			SetPlayerProgressBarValue(playerid, pData[playerid][activitybar], pData[playerid][pActivityTime]);
		}
		else
		{
			Error(playerid, "Refulling fail! Anda tidak berada didekat kendaraan tersebut!");
			KillTimer(pData[playerid][pActivity]);
			pData[playerid][pActivityTime] = 0;
			HidePlayerProgressBar(playerid, pData[playerid][activitybar]);
			PlayerTextDrawHide(playerid, ActiveTD[playerid]);
		}
	}
	else
	{
		Error(playerid, "Refulling fail! Anda tidak berada didekat kendaraan tersebut!");
		KillTimer(pData[playerid][pActivity]);
		pData[playerid][pActivityTime] = 0;
		HidePlayerProgressBar(playerid, pData[playerid][activitybar]);
		PlayerTextDrawHide(playerid, ActiveTD[playerid]);
		return 1;
	}
	return 1;
}

//Bank
function SearchRek(playerid, rek)
{
	if(!cache_num_rows())
	{
		// Rekening tidak ada
		Error(playerid, "Rekening bank "YELLOW_E"'%d' "WHITE_E"tidak terdaftar!", rek);
		pData[playerid][pTransfer] = 0;
	    
	}
	else
	{
	    // Proceed
		new query[128];
		mysql_format(g_SQL, query, sizeof(query), "SELECT username,brek FROM players WHERE brek='%d'", rek);
		mysql_tquery(g_SQL, query, "SearchRek2", "id", playerid, rek);
	}
}

function SearchRek2(playerid, rek)
{
	if(cache_num_rows())
	{
		new name[128], brek, mstr[128];
		cache_get_value_index(0, 0, name);
		cache_get_value_index_int(0, 1, brek);
		
		//format(pData[playerid][pTransferName], 128, "%s" name);
		pData[playerid][pTransferName] = name;
		pData[playerid][pTransferRek] = brek;
		format(mstr, sizeof(mstr), ""WHITE_E"No Rek Target: "YELLOW_E"%d\n"WHITE_E"Nama Target: "YELLOW_E"%s\n"WHITE_E"Jumlah: "GREEN_E"%s\n\n"WHITE_E"Anda yakin akan melanjutkan mentransfer?", brek, name, FormatMoney(pData[playerid][pTransfer]));
		ShowPlayerDialog(playerid, DIALOG_BANKCONFIRM, DIALOG_STYLE_MSGBOX, ""LB_E"Bank", mstr, "Transfer", "Cancel");
	}
	return true;
}

//Atm
function SearchRekAtm(playerid, rek)
{
	if(!cache_num_rows())
	{
		// Rekening tidak ada
		Error(playerid, "Rekening bank "YELLOW_E"'%d' "WHITE_E"tidak terdaftar!", rek);
		pData[playerid][pTransfer] = 0;
	    
	}
	else
	{
	    // Proceed
		new query[128];
		mysql_format(g_SQL, query, sizeof(query), "SELECT username,brek FROM players WHERE brek='%d'", rek);
		mysql_tquery(g_SQL, query, "SearchRekAtm2", "id", playerid, rek);
	}
}

function SearchRekAtm2(playerid, rek)
{
	new id = -1;
	id = GetClosestATM(playerid);
	if(pData[playerid][pTransfer] > AtmData[id][atmStock])
		return Error(playerid, "Mesin atm tidak memiliki stock uang sebanyak itu");

	if(cache_num_rows())
	{
		new name[128], brek, mstr[128];
		cache_get_value_index(0, 0, name);
		cache_get_value_index_int(0, 1, brek);
		
		//format(pData[playerid][pTransferName], 128, "%s" name);
		pData[playerid][pTransferName] = name;
		pData[playerid][pTransferRek] = brek;
		format(mstr, sizeof(mstr), ""WHITE_E"No Rek Target: "YELLOW_E"%d\n"WHITE_E"Nama Target: "YELLOW_E"%s\n"WHITE_E"Jumlah: "GREEN_E"%s\n\n"WHITE_E"Anda yakin akan melanjutkan mentransfer?", brek, name, FormatMoney(pData[playerid][pTransfer]));
		ShowPlayerDialog(playerid, DIALOG_ATMCONFIRM, DIALOG_STYLE_MSGBOX, ""LB_E"Bank", mstr, "Transfer", "Cancel");
	}
	return true;
}

//----------[ JOB FUNCTION ]-------------

//Server Timer
function pCountDown()
{
	Count--;
	if(0 >= Count)
	{
		Count = -1;
		KillTimer(countTimer);
		foreach(new ii : Player)
		{
 			if(showCD[ii] == 1)
   			{
   				GameTextForPlayer(ii, "~w~GO~r~!~g~!~b~!", 2500, 6);
   				PlayerPlaySound(ii, 1057, 0, 0, 0);
   				showCD[ii] = 0;
			}
		}
	}
	else
	{
		foreach(new ii : Player)
		{
 			if(showCD[ii] == 1)
   			{
				GameTextForPlayer(ii, CountText[Count-1], 2500, 6);
				PlayerPlaySound(ii, 1056, 0, 0, 0);
   			}
		}
	}
	return 1;
}

// Convert the host's UTC clock to WIB (UTC+7), including date rollover.
stock World_GetWIBDateTime(&year, &month, &day, &hour, &minute)
{
	new second, daysInMonth;
	getdate(year, month, day);
	gettime(hour, minute, second);

	hour += 7;
	if(hour >= 24)
	{
		hour -= 24;
		day++;
	}

	switch(month)
	{
		case 2: daysInMonth = ((year % 400 == 0 || (year % 4 == 0 && year % 100 != 0)) ? 29 : 28);
		case 4, 6, 9, 11: daysInMonth = 30;
		default: daysInMonth = 31;
	}
	if(day > daysInMonth)
	{
		day = 1;
		month++;
		if(month > 12)
		{
			month = 1;
			year++;
		}
	}
	return 1;
}

//Player Update Time
function onlineTimer()
{
	// Date and time TextDraws use WIB, independent of the host timezone.
	new datestring[64];
	new hours, minutes, days, months, years;
	new MonthName[12][] =
	{
		"January", "February", "March", "April", "May", "June",
		"July", "August", "September", "October", "November", "December"
	};
	World_GetWIBDateTime(years, months, days, hours, minutes);
	format(datestring, sizeof datestring, "%s%d %s %s%d", ((days < 10) ? ("0") : ("")), days, MonthName[months-1], (years < 10) ? ("0") : (""), years);
	TextDrawSetString(TextDate, datestring);
	new weatherLabel[32];
	World_GetWeatherName(WorldWeather, weatherLabel, sizeof(weatherLabel));
	format(datestring, sizeof datestring, "[ %02d:%02d | %s ]", hours, minutes, weatherLabel);
	TextDrawSetString(TextTime, datestring);
	format(datestring, sizeof datestring, "%s%d:%s%d", (hours < 10) ? ("0") : (""), hours, (minutes < 10) ? ("0") : (""), minutes);
	TextDrawSetString(FVTimeStr, datestring);

	// World controller uses WIB date/hour, never the host's local clock.
	if(WorldWeatherYear != years || WorldWeatherMonth != months || WorldWeatherDay != days)
	{
		WorldWeatherYear = years;
		WorldWeatherMonth = months;
		WorldWeatherDay = days;
		WorldWeatherChangesToday = 0;
		WorldWeatherLastChangeHour = -10;
	}
	if(WorldLastSyncHour != hours)
	{
		new bool:firstWorldSync = (WorldLastSyncHour == -1);
		WorldLastSyncHour = hours;
		World_ApplyTime(hours, minutes);

		// Randomized automatic weather changes: maximum 3 per WIB day.
		if(!firstWorldSync && WorldWeatherChangesToday < 3 &&
			((hours - WorldWeatherLastChangeHour + 24) % 24) >= 4 &&
			RandomEx(0, 100) < 15)
		{
			new nextWeather = RandomEx(0, 45), weatherName[32], weatherMessage[128];
			if(nextWeather == WorldWeather) nextWeather = (nextWeather + 1) % 46;
			World_ApplyWeather(nextWeather);
			WorldWeatherChangesToday++;
			WorldWeatherLastChangeHour = hours;
			World_GetWeatherName(nextWeather, weatherName, sizeof(weatherName));
			format(weatherMessage, sizeof(weatherMessage), "Cuaca dunia berubah otomatis menjadi %s (ID %d).", weatherName, nextWeather);
			World_ShowAllDialog("WEATHER UPDATE", weatherMessage);
		}
	}

    /*foreach (new i : Player) 
	{
		SetPlayerTime(i, hours, minutes);
		if(pData[i][pInDoor] <= -1 || pData[i][pInHouse] <= -1 || pData[i][pInBiz] <= -1)
        {
			SetPlayerWeather(i, GetGVarInt("g_Weather"));
		}
	}*/
	// Increase server uptime
	up_seconds ++;
	if(up_seconds == 60)
	{
	    up_seconds = 0, up_minutes ++;
	    if(up_minutes == 60)
	    {
	        up_minutes = 0, up_hours ++;
	        if(up_hours == 24) up_hours = 0, up_days ++;
			new tstr[128];
			format(tstr, sizeof(tstr), ""BLUE_E"UPTIME: "WHITE_E"The server has been online for %s.", Uptime());
			SendClientMessageToAll(COLOR_WHITE, tstr);

			// Sync Server
			mysql_tquery(g_SQL, "OPTIMIZE TABLE `bisnis`,`houses`,`toys`,`vehicle`");
			
			// Random Signal Status Error
			new sgid = Iter_Random(Signal);
			sgData[sgid][sgSeconds] = 60 * 20;
			sgData[sgid][sgStatus] = 1;
	        Signal_Save(sgid);
			Signal_Refresh(sgid);

			// Refresh Topten
			RefreshTopTen();
			
			//SetTimer("changeWeather", 10000, false);
		}
	}
	foreach(new bid : Bisnis)
	{
		if(strcmp(bData[bid][bOwner], "-"))
		{
			if(bData[bid][bVisit] != 0 && bData[bid][bVisit] <= gettime())
			{
				Bisnis_Reset(bid);
				Bisnis_Save(bid);
			}
		}
	}
	foreach(new hid : Houses)
	{
		if(strcmp(hData[hid][hOwner], "-"))
		{
			if(hData[hid][hVisit] != 0 && hData[hid][hVisit] <= gettime())
			{
				HouseReset(hid);
				House_Save(hid);
			}
		}
	}
	foreach(new venid : Vending)
	{
		if(strcmp(vmData[venid][venOwner], "-"))
		{
			if(vmData[venid][venVisit] != 0 && vmData[venid][venVisit] <= gettime())
			{
				Vending_Reset(venid);
				Vending_Save(venid);
			}
		}
	}
	foreach(new drid : Dealer)
	{
		if(strcmp(drData[drid][dOwner], "-"))
		{
			if(drData[drid][dVisit] != 0 && drData[drid][dVisit] <= gettime())
			{
				Dealer_Reset(drid);
				Dealer_Save(drid);
			}
		}
	}
	foreach(new ii : Player)
	{
		// Online Timer
		if(pData[ii][IsLoggedIn] == true /*&& cAFK[ii] == 0*/)
		{
			pData[ii][pPaycheck] ++;
            Paycheck_ProcessOnline(ii);
			
			
			pData[ii][pSeconds] ++, pData[ii][pCurrSeconds] ++;
			if(pData[ii][pOnDuty] >= 1)
			{
				//pData[ii][pOnDutyTime]++;
			}
			if(pData[ii][pTaxiDuty] >= 1)
			{
				pData[ii][pTaxiTime]++;
			}
			if(pData[ii][pSeconds] == 60)
			{
				new scoremath = ((pData[ii][pLevel])*5);

		    	pData[ii][pMinutes]++, pData[ii][pCurrMinutes] ++;
		    	pData[ii][pSeconds] = 0, pData[ii][pCurrSeconds] = 0;
				
				switch(pData[ii][pMinutes])
				{
					case 20:
					{
						if(pData[ii][pBooster] == 1)
						{
							AddPlayerSalary(ii, "Bonus Boost ( RP Booster )", 2500);
						}
						Servers(ii, "Gunakan "YELLOW_E"'/help'"WHITE_E" untuk melihat command");
						Servers(ii, "Gunakan "YELLOW_E"'/ask'"WHITE_E" untuk bertanya & "YELLOW_E"'/report'"WHITE_E" untuk melaporkan seseorang");
					}
				    case 40:
		            {
					    /*if(pData[ii][pHours] != 0)
					   	{
						   	format(lstr, sizeof(lstr), "~y~You have been online for ~r~~h~%d~y~ hours and ~r~~h~%d~y~ minutes.", pData[ii][pHours], pData[ii][pMinutes]);
							format(mstr, sizeof(mstr), ""RED_E"*** {FFE4C4}You have been online for %d hours and %d minutes.", pData[ii][pHours], pData[ii][pMinutes]);
						}
						else
						{
				            format(lstr, sizeof(lstr), "~y~You have been online for ~r~~h~%d~y~ minutes.", pData[ii][pMinutes]);
							format(mstr, sizeof(mstr), ""RED_E"*** {FFE4C4}You have been online for %d minutes.", pData[ii][pMinutes]);
						}
						InfoTD_MSG(ii, 10000, lstr);
						SendClientMessage(ii, 0xFFE4C4FF, mstr);
 						PlayerPlaySound(ii, 1138, 0.0, 0.0, 0.0);*/
						//SetPlayerTime(ii, hours, minutes);
						if(pData[ii][pBooster] == 1)
						{
							pData[ii][pPaycheck] = 3601;
						}
						
						Servers(ii, "Gunakan "YELLOW_E"'/claimsp'"WHITE_E" untuk mendapatkan starter pack");
					}
					case 60:
					{
						
						
						pData[ii][pHours] ++;
						pData[ii][pLevelUp] += 1;
						pData[ii][pMinutes] = 0;
						UpdatePlayerData(ii);
			            
						/*PlayerPlaySound(ii, 1139, 0.0, 0.0, 0.0);

						if(pData[ii][pHours] != 1)
						{
							format(lstr, sizeof(lstr), "~y~You have been online for ~r~~h~%d~y~ hours.", pData[ii][pHours]);
							format(mstr, sizeof(mstr), ""RED_E"*** {FFE4C4}You have been online for %d hours.", pData[ii][pHours]);
						}
						else
						{
						    format(lstr, sizeof(lstr), "~y~You have been online for ~r~~h~one~y~ hour.");
						    format(mstr, sizeof(mstr), ""RED_E"*** {FFE4C4}You have been online for an hour.");
						}
						InfoTD_MSG(ii, 10000, lstr);
						SendClientMessage(ii, 0xFFE4C4FF, mstr);*/
						if(pData[ii][pLevelUp] >= scoremath)
						{
							new mstr[128];
							pData[ii][pLevel] += 1;
							pData[ii][pHours] ++;
							SetPlayerScore(ii, pData[ii][pLevel]);
							format(mstr,sizeof(mstr),"~g~Level Up!~n~~w~Sekarang anda level ~r~%d", pData[ii][pLevel]);
							GameTextForPlayer(ii, mstr, 6000, 1);
						}
					}
				}
				if(pData[ii][pCurrMinutes] == 60)
				{
				    pData[ii][pCurrMinutes] = 0;
				    pData[ii][pCurrHours] ++;
				}
			}
   		}
		
		// Booster Expired Checking
		if(pData[ii][pBooster] > 0)
		{
			if(pData[ii][pBoostTime] != 0 && pData[ii][pBoostTime] <= gettime())
			{
				Info(ii, "Maaf, Booster player anda sudah habis! sekarang anda adalah player biasa!");
				pData[ii][pBooster] = 0;
				pData[ii][pBoostTime] = 0;
			}
		}
		//VIP Expired Checking
		if(pData[ii][pVip] > 0)
		{
			if(pData[ii][pVipTime] != 0 && pData[ii][pVipTime] <= gettime())
			{
				Info(ii, "Maaf, Level VIP player anda sudah habis! sekarang anda adalah player biasa!");
				pData[ii][pVip] = 0;
				pData[ii][pVipTime] = 0;
			}
		}
		//ID Card Expired Checking
		if(pData[ii][pIDCard] > 0)
		{
			if(pData[ii][pIDCardTime] != 0 && pData[ii][pIDCardTime] <= gettime())
			{
				Info(ii, "Masa berlaku ID Card anda telah habis, silahkan perpanjang kembali!");
				pData[ii][pIDCard] = 0;
				pData[ii][pIDCardTime] = 0;
			}
		}
		//Weapon License Expired
		if(pData[ii][pWeapLic] > 0)
		{
			if(pData[ii][pWeapLicTime] != 0 && pData[ii][pWeapLicTime] <= gettime())
			{
				Info(ii, "Masa berlaku Weapon License anda telah habis, silahkan perpanjang kembali!");
				pData[ii][pWeapLic] = 0;
				pData[ii][pWeapLicTime] = 0;
			}
		}
		//Robbing Expired
		if(pData[ii][pRobbing] > 0)
		{
			if(pData[ii][pRobbingTime] != 0 && pData[ii][pRobbingTime] <= gettime())
			{
				Info(ii, "Robbing time anda telah selesai, kamu bisa melakukan perampokan kembali!");
				pData[ii][pRobbing] = 0;
				pData[ii][pRobbingTime] = 0;
			}
		}
		//Lumber License
		if(pData[ii][pLumberLic] > 0)
		{
			if(pData[ii][pLumberLicTime] != 0 && pData[ii][pLumberLicTime] <= gettime())
			{
				Info(ii, "Masa berlaku Lumber License anda telah habis, silahkan perpanjang kembali!");
				pData[ii][pLumberLic] = 0;
				pData[ii][pLumberLicTime] = 0;
			}
		}
		//Trucker License
		if(pData[ii][pTruckLic] > 0)
		{
			if(pData[ii][pTruckLicTime] != 0 && pData[ii][pTruckLicTime] <= gettime())
			{
				Info(ii, "Masa berlaku Truck License anda telah habis, silahkan perpanjang kembali!");
				pData[ii][pTruckLic] = 0;
				pData[ii][pTruckLicTime] = 0;
			}
		}

		if(pData[ii][pExitJob] != 0 && pData[ii][pExitJob] <= gettime())
		{
			Info(ii, "Now you can exit from your current job!");
			pData[ii][pExitJob] = 0;
		}
		if(pData[ii][pDriveLic] > 0)
		{
			if(pData[ii][pDriveLicTime] != 0 && pData[ii][pDriveLicTime] <= gettime())
			{
				Info(ii, "Masa berlaku Driving anda telah habis, silahkan perpanjang kembali!");
				pData[ii][pDriveLic] = 0;
				pData[ii][pDriveLicTime] = 0;
			}
		}
		if(pData[ii][pHealthCertTime]>0&&pData[ii][pHealthCertTime]<=gettime())
		{
			pData[ii][pHealthCertTime]=0;
			Info(ii,"Masa berlaku Health Certificate telah habis.");
			UpdatePlayerData(ii);
		}
		if(pData[ii][pCriminalCertTime]>0&&pData[ii][pCriminalCertTime]<=gettime())
		{
			pData[ii][pCriminalCertTime]=0;
			Info(ii,"Masa berlaku Criminal Clearance Certificate telah habis.");
			UpdatePlayerData(ii);
		}
		//Player JobTime Delay
		if(pData[ii][pJobTime] > 0)
		{
			pData[ii][pJobTime]--;
		}
		if(pData[ii][pSideJobTime] > 0)
		{
			pData[ii][pSideJobTime]--;
		}
		// Duty Delay
		if(pData[ii][pDutyHour] > 0)
		{
			pData[ii][pDutyHour]--;
		}
		// Rob Delay
		if(pData[ii][pRobTime] > 0)
		{
			pData[ii][pRobTime]--;
		}
		// Get Loc timer
		if(pData[ii][pSuspectTimer] > 0)
		{
			pData[ii][pSuspectTimer]--;
		}
		// Speedcam Timer
		if(pData[ii][TimerSpeedcam] > 0)
		{
			pData[ii][TimerSpeedcam]--;
		}
		//Warn Player Check
		if(pData[ii][pWarn] >= 20)
		{
			new ban_time = gettime() + (5 * 86400), query[512], PlayerIP[16], giveplayer[24];
			GetPlayerIp(ii, PlayerIP, sizeof(PlayerIP));
			GetPlayerName(ii, giveplayer, sizeof(giveplayer));
			pData[ii][pWarn] = 0;
			//SetPlayerPosition(ii, 227.46, 110.0, 999.02, 360.0000, 10);
			BanPlayerMSG(ii, ii, "20 Total Warning", true);
			SendClientMessageToAllEx(COLOR_RED, "Server: "GREY2_E"Player %s(%d) telah otomatis dibanned permanent dari server. [Reason: 20 Total Warning]", giveplayer, ii);
			
			mysql_format(g_SQL, query, sizeof(query), "INSERT INTO banneds(name, ip, admin, reason, ban_date, ban_expire) VALUES ('%s', '%s', 'Server Ban', '20 Total Warning', %i, %d)", giveplayer, PlayerIP, gettime(), ban_time);
			mysql_tquery(g_SQL, query);
			KickEx(ii);
		}
		//Farmer
		if(pData[ii][pPlant] >= 20)
		{
			pData[ii][pPlant] = 0;
			pData[ii][pPlantTime] = 600;
		}
		if(pData[ii][pPlantTime] > 0)
		{
			pData[ii][pPlantTime]--;
			if(pData[ii][pPlantTime] < 1)
			{
				pData[ii][pPlantTime] = 0;
				pData[ii][pPlant] = 0;
			}
		}
		new pid = GetClosestPlant(ii);
		if(pid != -1)
		{
			if(IsPlayerInDynamicCP(ii, PlantData[pid][PlantCP]) && pid != -1)
			{
				new type[24], mstr[128];
				if(PlantData[pid][PlantType] == 1)
				{
					type = "Potato";
				}
				else if(PlantData[pid][PlantType] == 2)
				{
					type = "Wheat";
				}
				else if(PlantData[pid][PlantType] == 3)
				{
					type = "Orange";
				}
				else if(PlantData[pid][PlantType] == 4)
				{
					type = "Marijuana";
				}
				if(PlantData[pid][PlantTime] > 1)
				{
					format(mstr, sizeof(mstr), "~w~Plant Type: ~g~%s ~n~~w~Plant Time: ~r~%s", type, ConvertToMinutes(PlantData[pid][PlantTime]));
					InfoTD_MSG(ii, 1000, mstr);
				}
				else
				{
					format(mstr, sizeof(mstr), "~w~Plant Type: ~g~%s ~n~~w~Plant Time: ~g~Now", type);
					InfoTD_MSG(ii, 1000, mstr);
				}
			}
		}
	}
	return 1;
}

//----------[ Other Function ]-----------

function SetPlayerToUnfreeze(playerid, Float:x, Float:y, Float:z, Float:a)
{
    if(!IsPlayerInRangeOfPoint(playerid, 15.0, x, y, z))
        return 0;

    pData[playerid][pFreeze] = 0;
    SetPlayerPos(playerid, x, y, z);
	SetPlayerFacingAngle(playerid, a);
    TogglePlayerControllable(playerid, 1);
    return 1;
}

function SetVehicleToUnfreeze(playerid, vehicleid, Float:x, Float:y, Float:z, Float:a)
{
    if(!IsPlayerInRangeOfPoint(playerid, 15.0, x, y, z))
        return 0;

    pData[playerid][pFreeze] = 0;
    SetVehiclePos(vehicleid, x, y, z);
	SetVehicleZAngle(vehicleid, a);
    TogglePlayerControllable(playerid, 1);
    return 1;
}

function ShowRedScreen(playerid)
{
	if(pData[playerid][pRedScreen] <= 8)
	{
		TextDrawHideForPlayer(playerid, Text:RedScreen);
		SetTimerEx("DirectRedScreen", 2000, 0, "d", playerid);
		if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
		{
			ApplyAnimation(playerid, "PED", "WALK_DRUNK", 4.1, 1, 1, 1, 1, 1, 1);
		}
	}
	else
	{
		pData[playerid][pRedScreen] = 0;
		TextDrawHideForPlayer(playerid, Text:RedScreen);
		SetPlayerDrunkLevel(playerid, 0);
		ClearAnimations(playerid, 1);
		StopLoopingAnim(playerid);
	}
	return 1;
}

function DirectRedScreen(playerid)
{
	pData[playerid][pRedScreen] += 1;
	TextDrawShowForPlayer(playerid, Text:RedScreen);
	SetTimerEx("ShowRedScreen", 1000, 0, "d", playerid);
	return 1;
}

function ChangeTwitterName(playerid, name[])
{
	if(cache_num_rows() > 0)
	{
		new str[254];
		format(str, sizeof(str), "ERROR: Sudah ada akun twitter yang memiliki username tersebut!\n\nUsername mu sekarang: @%s\nMasukan nama twitter yang kamu inginkan:", pData[playerid][pTwittername]);
		ShowPlayerDialog(playerid, TWITTER_NAME, DIALOG_STYLE_INPUT, "Twitter Name", str, "Yes", "No");
	}
	else
	{
		new query[512];
		mysql_format(g_SQL, query, sizeof(query), "UPDATE players SET twittername = '%s' WHERE reg_id = '%d'", name, pData[playerid][pID]);
		mysql_tquery(g_SQL, query);

		format(pData[playerid][pTwittername], 40, name);
		Info(playerid, "Kamu telah merubah username twitter mu menjadi @%s", pData[playerid][pTwittername]);
	}
	return 1;
}

function TimerUntogglePlayer(playerid)
{
	TogglePlayerControllable(playerid, 1);
	return 1;
}

RefreshTopTen()
{
	mysql_tquery(g_SQL, "SELECT username, hours FROM players WHERE hours > 0 ORDER BY hours DESC LIMIT 10", "SetStringTopTen");
	return 1;
}

function SetStringTopTen()
{
	new username[MAX_PLAYER_NAME], ontime, string[1024];

	string = "~y~Top ten players:~w~";
    new rows = cache_num_rows();
    if(!rows)
	{
    	strcat(string, "~n~- n/a");
    }
    else
    {
	    for(new i = 0; i < rows; i ++)
	    {
	        cache_get_value_name(i, "username", username);
	        cache_get_value_name_int(i, "hours", ontime);
	        format(string, sizeof(string), "%s~n~%s (%i hrs)", string, username, ontime);
		}
	}
	TextDrawSetString(TopTenList, string);
    return 1;
}

function ShowPlayerTopTen(playerid)
{
	TextDrawShowForPlayer(playerid, TopTenList);
	return 1;
}

function VipSetNumber(playerid, phnumber)
{
	new rows = cache_num_rows();
	if(rows > 0)
	{
		Error(playerid, "Nomor tersebut sudah yang memiliki!");
	}
	else
	{
		pData[playerid][pPhone] = phnumber;
		pData[playerid][pVipNumber] = gettime() + 30;
		Info(playerid, "Kamu telah merubah nomor hanphone mu menjadi "YELLOW_E"%d"WHITE_E"", pData[playerid][pPhone]);

		new cQuery[254];
		mysql_format(g_SQL, cQuery, sizeof(cQuery), "UPDATE players SET phone = '%d' WHERE reg_id = '%d'", phnumber, pData[playerid][pID]);
		mysql_tquery(g_SQL, cQuery);
	}
}

function AdminSetNumber(playerid, phnumber)
{
	new rows = cache_num_rows();
	if(rows > 0)
	{
		Error(playerid, "Nomor tersebut sudah yang memiliki!");
	}
	else
	{
		pData[playerid][pPhone] = phnumber;
		Info(playerid, "Kamu telah merubah nomor hanphone mu menjadi "YELLOW_E"%d"WHITE_E"", pData[playerid][pPhone]);

		new cQuery[254];
		mysql_format(g_SQL, cQuery, sizeof(cQuery), "UPDATE players SET phone = '%d' WHERE reg_id = '%d'", phnumber, pData[playerid][pID]);
		mysql_tquery(g_SQL, cQuery);
	}
}

function cookingsacf(playerid, type)
{
	if(!IsPlayerConnected(playerid)) return 0;
	if(!IsValidTimer(pData[playerid][pMasak])) return 0;
	{
		if(pData[playerid][pActivityTime] >= 100)
		{
			if(IsPlayerInRangeOfPoint(playerid, 1.5, 332.35, -1829.42, 4.49))
			{
				ShowNotifInfo(playerid, "Anda telah berhasil membuatn makan/minuman", 10000);
				ShowNotifSukses(playerid, "Cooking Succes!", 10000);
				TogglePlayerControllable(playerid, 1);
				KillTimer(pData[playerid][pMasak]);

				pData[playerid][pLoading] = false;

				pData[playerid][pActivityTime] = 0;
				pData[playerid][pEnergy] -= 3;
				ClearAnimations(playerid);
			}
		}
		else if(pData[playerid][pActivityTime] < 100)
		{
			if(IsPlayerInRangeOfPoint(playerid, 1.5, 332.35, -1829.42, 4.49))
			{
				pData[playerid][pActivityTime] += 5;
				ApplyAnimation(playerid, "BD_FIRE", "wash_up", 4.1, 0, 0, 0, 0, 0, 1);
			}
		}
	}
	return 1;
}

function restartserver(playerid)
{
	SendRconCommand("hostname ARCHANTUM ROLEPLAY");
	SendRconCommand("password 0");
	GameTextForAll("Server will restart in 10 seconds", 200, 3);
	foreach(new i : Player)
	{
		if(IsPlayerInAnyVehicle(i))
		{
			RemovePlayerFromVehicle(i);
		}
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
		SetPlayerInterior(i,0);
		TogglePlayerControllable(i, 0);
		InterpolateCameraPos(i, 1294.263549, -1337.225830, 278.767089, 1337.283325, -1430.924926, 68.419837, 10000);
		InterpolateCameraLookAt(i, 1291.685546, -1333.435791, 276.769744, 1339.189086, -1435.458740, 67.518539, 10000);
		SendClientMessageToAll(-1, "Ini me-restart server. Database aman tidak bakal roleback...");
		KickEx(i);
	}

	new DCC_Channel:mt, DCC_Embed:logss;
	new y, m, d, timestamp[200];
	getdate(y, m , d);
	mt = DCC_FindChannelById("1581001110225952829");
	format(timestamp, sizeof(timestamp), "%02i%02i%02i", y, m, d);
	logss = DCC_CreateEmbed("ARCHANTUM ROLEPLAY");
	DCC_SetEmbedTitle(logss, "ARCHANTUM");
	DCC_SetEmbedTimestamp(logss, timestamp);
	DCC_SetEmbedColor(logss, 0xff0000);
	DCC_SetEmbedImage(logss, "");
	DCC_SetEmbedThumbnail(logss, "");
	DCC_SetEmbedFooter(logss, "ARCHANTUM", "");
	new stroi[5000];
	format(stroi, sizeof(stroi), "RESTART SERVER");
	format(stroi, sizeof(stroi), "@everyone");
	DCC_AddEmbedField(logss, "SERVER STATUS:", stroi, true);
	DCC_SendChannelEmbedMessage(mt, logss);


	print("====================================");
	print("										");
	print("										");
	print("										");
	print("										");
	print("										");
	print("										");
	print("										");
	print("										");
	print("										");
	print("										");
	print("Server Restarting...					");
	print("										");
	print("										");
	print("										");
	print("										");
	print("										");
	print("										");
	print("										");
	print("										");
	print("										");
	print("====================================");
	return GameModeExit();	
}

function DelayUnfreeze(playerid)
{
    TogglePlayerControllable(playerid, 1);
}

stock LoadingObject(playerid)
{
    TogglePlayerControllable(playerid, 0);
    SetTimerEx("DelayUnfreeze", 10000, 0, "i", playerid);
}

function pakebandage(playerid)
{
	if(!IsPlayerConnected(playerid)) return 0;
	if(!IsValidTimer(pData[playerid][pTimebandage])) return 0;
	if(pData[playerid][pActivityTime] >= 100)
	{
		GameTextForPlayer(playerid, "~w~SELESAI!", 5000, 3);
		TogglePlayerControllable(playerid, 1);
		KillTimer(pData[playerid][pTimebandage]);
		pData[playerid][pActivityTime] = 0;
		pData[playerid][pLoading] = false;
		ClearAnimations(playerid);

		RemovePlayerAttachedObject(playerid, 9);
		SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);

		new Float:darahhh;
		GetPlayerHealth(playerid, darahhh);
		SetPlayerHealthEx(playerid, darahhh+15);
		InfoTD_MSG(playerid, 3000, "Restore +15 Health");
		Inventory_Remove(playerid, "Bandage", 1);
	}
	else if(pData[playerid][pActivityTime] < 100)
	{
		pData[playerid][pActivityTime] += 20;
		SetPlayerProgressBarValue(playerid, pData[playerid][activitybar], pData[playerid][pActivityTime]);
	}
	return 1;
}
