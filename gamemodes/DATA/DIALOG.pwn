//----------------[ Dialog System ]--------------
//----------[ Dialog Login Register]----------
public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
	printf("[OnDialogResponse]: %s(%d) has used dialog id: %d Listitem: %d", pData[playerid][pName], playerid, dialogid, listitem);
	if (FactionRank_DialogResponse(playerid, dialogid, response, listitem, inputtext)) return 1;
	if (FactionPoint_DialogResponse(playerid, dialogid, response, listitem, inputtext)) return 1;
	if (FactionPayroll_DialogResponse(playerid, dialogid, response, listitem, inputtext)) return 1;
	if (FactionManagement_DialogResponse(playerid, dialogid, response, listitem, inputtext)) return 1;
	if (FactionSkin_DialogResponse(playerid, dialogid, response, listitem, inputtext)) return 1;
	if (FactionVehicle_DialogResponse(playerid, dialogid, response, listitem, inputtext)) return 1;
	if(dialogid == UCP_LOGIN)
    {
        if(!response) 
        	return KickEx(playerid);

		new hashed_pass[65];
		SHA256_PassHash(inputtext, pData[playerid][pSalt], hashed_pass, 65);

		if (strcmp(hashed_pass, pData[playerid][pPassword]) == 0)
		{
			new query1[512];
			printf("[LOGIN] %s(%d) berhasil login dengan password(%s)", pData[playerid][pName], playerid, inputtext);
			
			mysql_format(g_SQL, query1, sizeof(query1), "INSERT INTO loglogin (username,reg_id,password,time) VALUES('%s','%d','%s',CURRENT_TIMESTAMP())", pData[playerid][pName], pData[playerid][pUcpID], inputtext);
			mysql_tquery(g_SQL, query1);
			MySQL_LoadUcpCharacter(playerid);
		}
		else
		{
			pData[playerid][pAttemps]++;

			if (pData[playerid][pAttemps] >= 3)
			{
				ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Account Login", ""WHITE_E"You have mistyped your password too often (3 times).", "Okay", "");
				KickEx(playerid);
			}
			else 
			{
				new lstring[512];
				format(lstring, sizeof(lstring), ""WHITE_E"Akun ini sudah terverifikasi!"WHITE_E"\n\nUCP: "YELLOW_E"%s\n"WHITE_E"Attemps: "YELLOW_E"%d/3\n\n"RED_E"ERROR: "WHITE_E"Wrong password!\nHarap login dengan password anda:", pData[playerid][pName], pData[playerid][pAttemps]);
				ShowPlayerDialog(playerid, UCP_LOGIN, DIALOG_STYLE_PASSWORD, "Account Login", lstring, "Login", "Abort");
			}
		}
        return 1;
    }
	if(dialogid == UCP_PIN)
	{
		if(response)
		{
			new pin = strval(inputtext);

			if(pin != pData[playerid][pUcpPin])
			{
				pData[playerid][pAttemps]++;
				if(pData[playerid][pAttemps] >= 3)
				{
					ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "Verification Account", ""WHITE_E"You have mistyped your PIN too often (3 times).", "Okay", "");
					KickEx(playerid);
				}
				else
				{
					new lstring[512];
					format(lstring, sizeof(lstring), ""WHITE_E"Akun ini belum terverifikasi!"WHITE_E"\n\nUCP: "YELLOW_E"%s"WHITE_E"\nAttemps: "YELLOW_E"%d/3\n\n"RED_E"ERROR: "WHITE_E"PIN yang anda masukan tidak sesuai!\nMasukan PIN yang telah diberikan oleh bot discord:", pData[playerid][pName], pData[playerid][pAttemps]);
					ShowPlayerDialog(playerid, UCP_PIN, DIALOG_STYLE_INPUT, "Verification Account", lstring, "Register", "Abort");
				}
			}
			else
			{
				new lstring[512];
				format(lstring, sizeof(lstring), ""WHITE_E"Akun ini belum terverifikasi!"WHITE_E"\n\nUCP: "YELLOW_E"%s"WHITE_E"\n\nMasukan password yang ingin kamu buat:", pData[playerid][pName]);
				ShowPlayerDialog(playerid, UCP_PASSWORD, DIALOG_STYLE_PASSWORD, "Verification Account", lstring, "Register", "Abort");
			}
		}
		else return KickEx(playerid);
		return 1;
	}
	if(dialogid == UCP_PASSWORD)
	{
		if(response)
		{
			if(strlen(inputtext) <= 5)
			{
				new lstring[512];
				format(lstring, sizeof(lstring), ""WHITE_E"Akun ini belum terverifikasi!"WHITE_E"\n\nUCP: "YELLOW_E"%s"WHITE_E"\n\n"RED_E"ERROR: "WHITE_E"Kata sandi minimal 5 Karakter!\nMasukan password yang ingin kamu buat:", pData[playerid][pName]);
				ShowPlayerDialog(playerid, UCP_PASSWORD, DIALOG_STYLE_PASSWORD, "Verification Account", lstring, "Register", "Abort");
				return 1;
			}

			if(!IsValidPassword(inputtext))
			{
				new lstring[512];
				format(lstring, sizeof(lstring), ""WHITE_E"Akun ini belum terverifikasi!"WHITE_E"\n\nUCP: "YELLOW_E"%s"WHITE_E"\n\n"RED_E"ERROR: "WHITE_E"Sandi valid : A-Z, a-z, 0-9, _, [ ], ( )\nMasukan password yang ingin kamu buat:", pData[playerid][pName]);
				ShowPlayerDialog(playerid, UCP_PASSWORD, DIALOG_STYLE_PASSWORD, "Verification Account", lstring, "Register", "Abort");
				return 1;
			}

			for (new i = 0; i < 16; i++) pData[playerid][pSalt][i] = random(94) + 33;
			SHA256_PassHash(inputtext, pData[playerid][pSalt], pData[playerid][pPassword], 65);

			new query[842], PlayerIP[16];
			GetPlayerIp(playerid, PlayerIP, sizeof(PlayerIP));
			mysql_format(g_SQL, query, sizeof query, "UPDATE ucp SET password = '%s', salt='%e', ip = '%e', register = '1', reg_date = CURRENT_TIMESTAMP() WHERE ucp_name = '%s'", pData[playerid][pPassword], pData[playerid][pSalt], PlayerIP, pData[playerid][pName]);
			mysql_tquery(g_SQL, query);

			MySQL_LoadUcpCharacter(playerid);
		}
		else return KickEx(playerid);
		return 1;
	}
	if(dialogid == UCP_CHARACTER)
	{
		if(response)
		{
			if(UcpData[playerid][listitem][ucpCharacter] != EOS)
			{
				GetPlayerName(playerid, pData[playerid][pUcp], MAX_PLAYER_NAME);

				SetPlayerName(playerid, UcpData[playerid][listitem][ucpCharacter]);
				GetPlayerName(playerid, pData[playerid][pName], MAX_PLAYER_NAME);

				MySQL_SpawnUcpCharacter(playerid);
			}
			else
			{
				new lstring[524];
				format(lstring, sizeof(lstring), ""WHITE_E"Contoh Nama: Steven_Dreschler, Nick_Raymond, dll.\n\nMasukan nama character yang ingin kamu buat:");
				ShowPlayerDialog(playerid, UCP_CHARACTER_CREATE, DIALOG_STYLE_INPUT, "Create Character", lstring, "Create", "Cancel");
			}			
		}
		else return KickEx(playerid);
		return 1;
	}
	if(dialogid == UCP_CHARACTER_CREATE)
	{
		if(response)
		{
			if(!IsValidRoleplayName(inputtext))
			{
				Error(playerid, "Nama tidak sesuai dengan format Roleplay name.");

		        new lstring[524];
				format(lstring, sizeof(lstring), ""WHITE_E"Contoh Nama: Steven_Dreschler, Nick_Raymond, dll.\n\n"RED_E"ERROR: "WHITE_E"Nama tidak sesuai dengan format UCP name.\n\nMasukan nama character yang ingin kamu buat:");
				ShowPlayerDialog(playerid, UCP_CHARACTER_CREATE, DIALOG_STYLE_INPUT, "Create Character", lstring, "Create", "Cancel");
				return 1;
			}
			if(strlen(inputtext) > MAX_PLAYER_NAME)
			{
				new lstring[524];
				format(lstring, sizeof(lstring), ""WHITE_E"Contoh Nama: Steven_Dreschler, Nick_Raymond, dll.\n\n"RED_E"ERROR: "WHITE_E"Panjang nama tidak boleh lebih dari %d character.\n\nMasukan nama character yang ingin kamu buat:", MAX_PLAYER_NAME);
				ShowPlayerDialog(playerid, UCP_CHARACTER_CREATE, DIALOG_STYLE_INPUT, "Create Character", lstring, "Create", "Cancel");
				return 1;
			}

			MySQL_CheckCharacterCreate(playerid, inputtext);
		}
		else return MySQL_LoadUcpCharacter(playerid);
		return 1;
	}
	if(dialogid == DIALOG_PASSWORD)
	{
		if(response)
		{
			if(!(3 < strlen(inputtext) < 20))
			{
				Error(playerid, "Please insert a valid password! Must be between 4-20 characters.");
				callcmd::changepass(playerid);
				return 1;
			}
			if(!IsValidPassword(inputtext))
			{
				Error(playerid, "Password can contain only A-Z, a-z, 0-9, _, [ ], ( )");
				callcmd::changepass(playerid);
				return 1;
			}
			new query[512];
			for (new i = 0; i < 16; i++) pData[playerid][pSalt][i] = random(94) + 33;
			SHA256_PassHash(inputtext, pData[playerid][pSalt], pData[playerid][pPassword], 65);

			mysql_format(g_SQL, query, sizeof(query), "UPDATE ucp SET password = '%s', salt = '%e' WHERE ucp_name = '%s' LIMIT 1", pData[playerid][pPassword], pData[playerid][pSalt], pData[playerid][pUcp]);
			mysql_tquery(g_SQL, query);
			Servers(playerid, "Your UCP password has been updated to "YELLOW_E"'%s'", inputtext);
		}
		return 1;
	}
	if(dialogid == DIALOG_AGE)
    {
		if(!response) 
			return ShowPlayerDialog(playerid, DIALOG_AGE, DIALOG_STYLE_INPUT, "Tanggal Lahir", ""WHITE_E"Masukan tanggal lahir (Tgl/Bulan/Tahun): "YELLOW_E"15/04/1998", "Pilih", "Batal");

		if(response)
		{
			new
				iDay,
				iMonth,
				iYear,
				day,
				month,
				year;
				
			getdate(year, month, day);

			static const
					arrMonthDays[] = {31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31};

			if(sscanf(inputtext, "p</>ddd", iDay, iMonth, iYear)) {
				ShowPlayerDialog(playerid, DIALOG_AGE, DIALOG_STYLE_INPUT, "Tanggal Lahir", ""RED_E"ERROR: "WHITE_E"Invalid Input\n"WHITE_E"Masukan tanggal lahir (Tgl/Bulan/Tahun): "YELLOW_E"15/04/1998", "Pilih", "Batal");
			}
			else if(iYear < 1900 || iYear > year) {
				ShowPlayerDialog(playerid, DIALOG_AGE, DIALOG_STYLE_INPUT, "Tahun Lahir", ""RED_E"ERROR: "WHITE_E"Invalid Input\n"WHITE_E"Masukan tanggal lahir (Tgl/Bulan/Tahun): "YELLOW_E"15/04/1998", "Pilih", "Batal");
			}
			else if(iMonth < 1 || iMonth > 12) {
				ShowPlayerDialog(playerid, DIALOG_AGE, DIALOG_STYLE_INPUT, "Bulan Lahir", ""RED_E"ERROR: "WHITE_E"Invalid Input\n"WHITE_E"Masukan tanggal lahir (Tgl/Bulan/Tahun): "YELLOW_E"15/04/1998", "Pilih", "Batal");
			}
			else if(iDay < 1 || iDay > arrMonthDays[iMonth - 1]) {
				ShowPlayerDialog(playerid, DIALOG_AGE, DIALOG_STYLE_INPUT, "Tanggal Lahir", ""RED_E"ERROR: "WHITE_E"Invalid Input\n"WHITE_E"Masukan tanggal lahir (Tgl/Bulan/Tahun): "YELLOW_E"15/04/1998", "Pilih", "Batal");
			}
			else 
			{
				format(pData[playerid][pAge], 50, inputtext);
				ShowPlayerDialog(playerid, DIALOG_GENDER, DIALOG_STYLE_LIST, "Gender", "1. Male/Laki-Laki\n2. Female/Perempuan", "Pilih", "Batal");
			}
		}
		else ShowPlayerDialog(playerid, DIALOG_AGE, DIALOG_STYLE_INPUT, "Tanggal Lahir", ""WHITE_E"Masukan tanggal lahir (Tgl/Bulan/Tahun): "YELLOW_E"15/04/1998", "Pilih", "Batal");
		return 1;
	}
	if(dialogid == DIALOG_GENDER)
    {
		if(!response) return ShowPlayerDialog(playerid, DIALOG_GENDER, DIALOG_STYLE_LIST, "Gender", "1. Male/Laki-Laki\n2. Female/Perempuan", "Pilih", "Batal");
		if(response)
		{
			switch (listitem) 
			{
				case 0: 
				{
					pData[playerid][pGender] = 1;
				}
				case 1: 
				{
					pData[playerid][pGender] = 2;
				}
			}
			
			ShowPlayerDialog(playerid, DIALOG_FIRST_SPAWN, DIALOG_STYLE_LIST, "Pilih lokasi spawn pertama anda", "Market Station\nUnity Station\nGlen Park", "Select", "Cancel");
		}
		else ShowPlayerDialog(playerid, DIALOG_GENDER, DIALOG_STYLE_LIST, "Gender", "1. Male/Laki-Laki\n2. Female/Perempuan", "Pilih", "Batal");
		return 1;
	}
	if(dialogid == DIALOG_FIRST_SPAWN)
	{
		if(response)
		{
			switch(listitem+1)
			{
				case 1:
				{
					pData[playerid][pSkin] = 137;

					pData[playerid][pPosX] = 822.71;
					pData[playerid][pPosY] = -1347.60;
					pData[playerid][pPosZ] = 13.52;
					pData[playerid][pPosA] = 88.1;

					SetPlayerSkin(playerid,pData[playerid][pSkin]);
					SetSpawnInfo(playerid, 0, pData[playerid][pSkin], 822.71, -1347.60, 13.52, 88.17, 0, 0, 0, 0, 0, 0);
					SpawnPlayer(playerid);
				}
				case 2:
				{
					pData[playerid][pSkin] = 137;

					pData[playerid][pPosX] = 1743.01;
					pData[playerid][pPosY] = -1860.74;
					pData[playerid][pPosZ] = 13.57;
					pData[playerid][pPosA] = 357.33;
					
					SetPlayerSkin(playerid,pData[playerid][pSkin]);
					SetSpawnInfo(playerid, 0, pData[playerid][pSkin], 1743.01, -1860.74, 13.57, 357.33, 0, 0, 0, 0, 0, 0);
					SpawnPlayer(playerid);
				}
				case 3:
				{
					pData[playerid][pSkin] = 137;

					pData[playerid][pPosX] = 1817.25;
					pData[playerid][pPosY] = -1371.02;
					pData[playerid][pPosZ] = 15.07;
					pData[playerid][pPosA] = 269.88;

					SetPlayerSkin(playerid,pData[playerid][pSkin]);
					SetSpawnInfo(playerid, 0, pData[playerid][pSkin], 1817.25, -1371.02, 15.07, 269.88, 0, 0, 0, 0, 0, 0);
					SpawnPlayer(playerid);
				}
			}

			new str[128];
			if(pData[playerid][pGender] == 1)
			{
				str = "Male/Laki-Laki";
			}
			else if(pData[playerid][pGender] == 2)
			{
				str = "Female/Perempuan";
			}
			else
			{
				str = "Unknown";
			}
			SendClientMessageEx(playerid,COLOR_WHITE,""LB_E"SERVER: "WHITE_E"Registrasi Berhasil! Terima kasih "YELLOW_E"%s"WHITE_E" telah bergabung ke dalam server!", pData[playerid][pName]);
			SendClientMessageEx(playerid,COLOR_WHITE,""LB_E"SERVER: "WHITE_E"Tanggal Lahir : "YELLOW_E"%s "WHITE_E"| Gender : "YELLOW_E"%s"WHITE_E"", pData[playerid][pAge], str);
			SendClientMessageEx(playerid,COLOR_WHITE,""LB_E"SERVER: "WHITE_E"Gunakan "YELLOW_E"/claimsp"WHITE_E" untuk mendapatkan starter pack");
		}
		else return ShowPlayerDialog(playerid, DIALOG_FIRST_SPAWN, DIALOG_STYLE_LIST, "Pilih lokasi spawn pertama anda", "Market Station\nUnity Station\nGlen Park", "Select", "Cancel");
		return 1;
	}
	if(dialogid == DIALOG_EMAIL)
	{
		if(response)
		{
			if(isnull(inputtext))
			{
				Error(playerid, "This field cannot be left empty!");
				callcmd::email(playerid);
				return 1;
			}
			if(!(2 < strlen(inputtext) < 40))
			{
				Error(playerid, "Please insert a valid email! Must be between 3-40 characters.");
				callcmd::email(playerid);
				return 1;
			}
			if(!IsValidPassword(inputtext))
			{
				Error(playerid, "Email can contain only A-Z, a-z, 0-9, _, [ ], ( )  and @");
				callcmd::email(playerid);
				return 1;
			}
			new query[512];
			mysql_format(g_SQL, query, sizeof(query), "UPDATE players SET email='%e' WHERE reg_id='%d'", inputtext, pData[playerid][pID]);
			mysql_tquery(g_SQL, query);
			Servers(playerid, "Your e-mail has been set to "YELLOW_E"%s!"WHITE_E"(relogin for /stats update)", inputtext);
			return 1;
		}
		return 1;
	}
	if(dialogid == DIALOG_STATS)
	{
		if(response)
		{
			return callcmd::settings(playerid);
		}
		return 1;
	}
	if(dialogid == DIALOG_SETTINGS)
	{
		if(response)
		{
			switch(listitem)
			{
				case 0:
				{
					return callcmd::email(playerid);
				}
				case 1:
				{
					return callcmd::changepass(playerid);
				}
				case 2:
				{	
					ShowPlayerDialog(playerid, DIALOG_HBEMODE, DIALOG_STYLE_LIST, "HBE Mode", ""LG_E"Simple\n"LG_E"Modern\n"RED_E"Disable", "Set", "Close");
				}
				case 3:
				{
					return callcmd::togpm(playerid);
				}
				case 4:
				{
					return callcmd::toglog(playerid);
				}
				case 5:
				{
					return callcmd::togads(playerid);
				}
				case 6:
				{
					return callcmd::togwt(playerid);
				}
			}
		}
		return 1;
	}
	if(dialogid == DIALOG_HBEMODE)
	{
		if(response)
		{
			switch(listitem)
			{
				case 0:
				{
					PlayerTextDrawHide(playerid, MthirstBOX[playerid]);
					PlayerTextDrawHide(playerid, MhungerBOX[playerid]);
					PlayerTextDrawHide(playerid, MhungerSTR[playerid]);
					PlayerTextDrawHide(playerid, MthirstSTR[playerid]);
                    PlayerTextDrawHide(playerid, MstressBOX[playerid]);
                    PlayerTextDrawHide(playerid, MstressSTR[playerid]);
					PlayerTextDrawHide(playerid, MpidSTR[playerid]);
					PlayerTextDrawHide(playerid, MpmoneySTR[playerid]);
					PlayerTextDrawHide(playerid, MpgoldSTR[playerid]);
					PlayerTextDrawHide(playerid, MpnameSTR[playerid]);
					for(new txd; txd < 15; txd++)
					{
						TextDrawHideForPlayer(playerid, ModernHBE[txd]);
					}

					PlayerTextDrawHide(playerid, MVhealthTD[playerid]);
					PlayerTextDrawHide(playerid, MVfuelTD[playerid]);
					PlayerTextDrawHide(playerid, MVfuelStr[playerid]);
					PlayerTextDrawHide(playerid, MVhealthStr[playerid]);
					PlayerTextDrawHide(playerid, MVhealthStr[playerid]);
					PlayerTextDrawHide(playerid, MVEngineOnTD[playerid]);
					PlayerTextDrawHide(playerid, MVEngineOffTD[playerid]);
					PlayerTextDrawHide(playerid, MVkompasTD[playerid]);
					PlayerTextDrawHide(playerid, MVlockTD[playerid]);
					PlayerTextDrawHide(playerid, MVnameTD[playerid]);
					PlayerTextDrawHide(playerid, MVspeedTD[playerid]);
					for(new txd; txd < 15; txd++)
					{
						TextDrawHideForPlayer(playerid, MVehicleSpd[txd]);
					}
					
					pData[playerid][pHBEMode] = 1;
					
					for(new txd; txd < 10; txd++)
					{
						TextDrawShowForPlayer(playerid, FivemHBEV2[txd]);
					}
					PlayerTextDrawShow(playerid, FHHealthBar[playerid]);
					PlayerTextDrawShow(playerid, FHArmorBar[playerid]);
					PlayerTextDrawShow(playerid, FHHungerBar[playerid]);
					PlayerTextDrawShow(playerid, FHThirstBar[playerid]);
					PlayerTextDrawShow(playerid, FHBurgerIcon[playerid]);
					PlayerTextDrawShow(playerid, FHDrinkIcon[playerid]);
					PlayerTextDrawShow(playerid, FHHealthIcon[playerid]);
					PlayerTextDrawShow(playerid, FHArmorIcon[playerid]);

					TextDrawShowForPlayer(playerid, TextDate);
					TextDrawShowForPlayer(playerid, TextTime);
				}
				case 1:
				{
					for(new txd; txd < 10; txd++)
					{
						TextDrawHideForPlayer(playerid, FivemHBEV2[txd]);
					}
					PlayerTextDrawHide(playerid, FHHealthBar[playerid]);
					PlayerTextDrawHide(playerid, FHArmorBar[playerid]);
					PlayerTextDrawHide(playerid, FHHungerBar[playerid]);
					PlayerTextDrawHide(playerid, FHThirstBar[playerid]);
					PlayerTextDrawHide(playerid, FHBurgerIcon[playerid]);
					PlayerTextDrawHide(playerid, FHDrinkIcon[playerid]);
					PlayerTextDrawHide(playerid, FHHealthIcon[playerid]);
					PlayerTextDrawHide(playerid, FHArmorIcon[playerid]);
					
					pData[playerid][pHBEMode] = 2;

					PlayerTextDrawShow(playerid, MthirstBOX[playerid]);
					PlayerTextDrawShow(playerid, MhungerBOX[playerid]);
					PlayerTextDrawShow(playerid, MhungerSTR[playerid]);
					PlayerTextDrawShow(playerid, MthirstSTR[playerid]);
                    PlayerTextDrawShow(playerid, MstressBOX[playerid]);
                    PlayerTextDrawShow(playerid, MstressSTR[playerid]);
					PlayerTextDrawShow(playerid, MpidSTR[playerid]);
					PlayerTextDrawShow(playerid, MpmoneySTR[playerid]);
					PlayerTextDrawShow(playerid, MpgoldSTR[playerid]);
					PlayerTextDrawShow(playerid, MpnameSTR[playerid]);
					for(new txd; txd < 15; txd++)
					{
						TextDrawShowForPlayer(playerid, ModernHBE[txd]);
					}

					TextDrawShowForPlayer(playerid, TextDate);
					TextDrawShowForPlayer(playerid, TextTime);
					
				}
				case 2:
				{
					pData[playerid][pHBEMode] = 0;
					
					TextDrawHideForPlayer(playerid, TextDate);
					TextDrawHideForPlayer(playerid, TextTime);

					for(new txd; txd < 10; txd++)
					{
						TextDrawHideForPlayer(playerid, FivemHBEV2[txd]);
					}
					PlayerTextDrawHide(playerid, FHHealthBar[playerid]);
					PlayerTextDrawHide(playerid, FHArmorBar[playerid]);
					PlayerTextDrawHide(playerid, FHHungerBar[playerid]);
					PlayerTextDrawHide(playerid, FHThirstBar[playerid]);
					PlayerTextDrawHide(playerid, FHBurgerIcon[playerid]);
					PlayerTextDrawHide(playerid, FHDrinkIcon[playerid]);
					PlayerTextDrawHide(playerid, FHHealthIcon[playerid]);
					PlayerTextDrawHide(playerid, FHArmorIcon[playerid]);

					PlayerTextDrawHide(playerid, FVLocationStr[playerid]);
					PlayerTextDrawHide(playerid, FVFuelStr[playerid]);
					PlayerTextDrawHide(playerid, FVSpeedStr[playerid]);
					for(new txd; txd < 3; txd++)
					{
						TextDrawHideForPlayer(playerid, FivemVehicle[txd]);
					}
					TextDrawHideForPlayer(playerid, FVTimeStr);

					//
					PlayerTextDrawHide(playerid, MthirstBOX[playerid]);
					PlayerTextDrawHide(playerid, MhungerBOX[playerid]);
					PlayerTextDrawHide(playerid, MhungerSTR[playerid]);
					PlayerTextDrawHide(playerid, MthirstSTR[playerid]);
                    PlayerTextDrawHide(playerid, MstressBOX[playerid]);
                    PlayerTextDrawHide(playerid, MstressSTR[playerid]);
					PlayerTextDrawHide(playerid, MpidSTR[playerid]);
					PlayerTextDrawHide(playerid, MpmoneySTR[playerid]);
					PlayerTextDrawHide(playerid, MpgoldSTR[playerid]);
					PlayerTextDrawHide(playerid, MpnameSTR[playerid]);
					for(new txd; txd < 15; txd++)
					{
						TextDrawHideForPlayer(playerid, ModernHBE[txd]);
					}

					PlayerTextDrawHide(playerid, MVhealthTD[playerid]);
					PlayerTextDrawHide(playerid, MVfuelTD[playerid]);
					PlayerTextDrawHide(playerid, MVfuelStr[playerid]);
					PlayerTextDrawHide(playerid, MVhealthStr[playerid]);
					PlayerTextDrawHide(playerid, MVhealthStr[playerid]);
					PlayerTextDrawHide(playerid, MVEngineOnTD[playerid]);
					PlayerTextDrawHide(playerid, MVEngineOffTD[playerid]);
					PlayerTextDrawHide(playerid, MVkompasTD[playerid]);
					PlayerTextDrawHide(playerid, MVlockTD[playerid]);
					PlayerTextDrawHide(playerid, MVnameTD[playerid]);
					PlayerTextDrawHide(playerid, MVspeedTD[playerid]);
					for(new txd; txd < 15; txd++)
					{
						TextDrawHideForPlayer(playerid, MVehicleSpd[txd]);
					}
				}
			}
		}
		return 1;
	}
	if(dialogid == DIALOG_CHANGEAGE)
    {
		if(response)
		{
			new
				iDay,
				iMonth,
				iYear,
				day,
				month,
				year;
				
			getdate(year, month, day);

			static const
					arrMonthDays[] = {31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31};

			if(sscanf(inputtext, "p</>ddd", iDay, iMonth, iYear)) {
				ShowPlayerDialog(playerid, DIALOG_CHANGEAGE, DIALOG_STYLE_INPUT, "Tanggal Lahir", "Error! Invalid Input\nMasukan tanggal lahir (Tgl/Bulan/Tahun): 15/04/1998", "Pilih", "Batal");
			}
			else if(iYear < 1900 || iYear > year) {
				ShowPlayerDialog(playerid, DIALOG_CHANGEAGE, DIALOG_STYLE_INPUT, "Tahun Lahir", "Error! Invalid Input\nMasukan tanggal lahir (Tgl/Bulan/Tahun): 15/04/1998", "Pilih", "Batal");
			}
			else if(iMonth < 1 || iMonth > 12) {
				ShowPlayerDialog(playerid, DIALOG_CHANGEAGE, DIALOG_STYLE_INPUT, "Bulan Lahir", "Error! Invalid Input\nMasukan tanggal lahir (Tgl/Bulan/Tahun): 15/04/1998", "Pilih", "Batal");
			}
			else if(iDay < 1 || iDay > arrMonthDays[iMonth - 1]) {
				ShowPlayerDialog(playerid, DIALOG_CHANGEAGE, DIALOG_STYLE_INPUT, "Tanggal Lahir", "Error! Invalid Input\nMasukan tanggal lahir (Tgl/Bulan/Tahun): 15/04/1998", "Pilih", "Batal");
			}
			else 
			{
				format(pData[playerid][pAge], 50, inputtext);
				Info(playerid, "New Age for your character is "YELLOW_E"%s.", pData[playerid][pAge]);
				GivePlayerMoneyEx(playerid, -20);
				Server_AddMoney(20);
			}
		}
		return 1;
	}
	if(dialogid == DIALOG_GOLDSHOP)
	{
		if(response)
		{
			switch(listitem)
			{
				case 0:
				{
					if(pData[playerid][pGold] < 500) return Error(playerid, "Not enough gold!");
					ShowPlayerDialog(playerid, DIALOG_GOLDNAME, DIALOG_STYLE_INPUT, "Change Name", "Input new nickname:\nExample: Charles_Sanders\n", "Change", "Cancel");
				}
				case 1:
				{
					if(pData[playerid][pGold] < 500) return Error(playerid, "Not enough gold!");
					pData[playerid][pGold] -= 500;
					pData[playerid][pWarn] = 0;
					Info(playerid, "Warning have been reseted for 500 gold. Total Warning: 0");
				}
				case 2:
				{
					if(pData[playerid][pGold] < 300) return Error(playerid, "Not enough gold!");
					pData[playerid][pGold] -= 300;
					pData[playerid][pVip] = 1;
					pData[playerid][pVipTime] = gettime() + (14 * 86400);
					Info(playerid, "You has bought VIP level 1 for 300 gold(14 days).");
				}
				case 3:
				{
					if(pData[playerid][pGold] < 400) return Error(playerid, "Not enough gold!");
					pData[playerid][pGold] -= 400;
					pData[playerid][pVip] = 2;
					pData[playerid][pVipTime] = gettime() + (14 * 86400);
					Info(playerid, "You has bought VIP level 2 for 400 gold(14 days).");
				}
				case 4:
				{
					if(pData[playerid][pGold] < 500) return Error(playerid, "Not enough gold!");
					pData[playerid][pGold] -= 500;
					pData[playerid][pVip] = 3;
					pData[playerid][pVipTime] = gettime() + (14 * 86400);
					Info(playerid, "You has bought VIP level 3 for 500 gold(14 days).");
				}
			}
		}
		return 1;
	}
	if(dialogid == DIALOG_GOLDNAME)
	{
		if(response)
		{
			if(strlen(inputtext) < 4) return Error(playerid, "New name can't be shorter than 4 characters!"),  ShowPlayerDialog(playerid, DIALOG_GOLDNAME, DIALOG_STYLE_INPUT, ""WHITE_E"Change Name", "Enter your new name:", "Enter", "Exit");
			if(strlen(inputtext) > 20) return Error(playerid, "New name can't be longer than 20 characters!"),  ShowPlayerDialog(playerid, DIALOG_GOLDNAME, DIALOG_STYLE_INPUT, ""WHITE_E"Change Name", "Enter your new name:", "Enter", "Exit");
			if(!IsValidRoleplayName(inputtext))
			{
				Error(playerid, "Name contains invalid characters, please doublecheck!");
				ShowPlayerDialog(playerid, DIALOG_GOLDNAME, DIALOG_STYLE_INPUT, ""WHITE_E"Change Name", "Enter your new name:", "Enter", "Exit");
				return 1;
			}
			new query[512];
			mysql_format(g_SQL, query, sizeof(query), "SELECT username FROM players WHERE username='%s'", inputtext);
			mysql_tquery(g_SQL, query, "ChangeName", "is", playerid, inputtext);
		}
		return 1;
	}
	//--------------[VENDING MACHINE]-------------------
	if(dialogid == VENDING_MENU)
	{
		new venid = pData[playerid][pGetVENID];
		if(response)
		{
			switch(listitem)
			{
				case 0:
				{
					if(!Player_OwnsVending(playerid, venid))
						return Error(playerid, "Kamu bukan pemilik vending machine ini.");

					if(pData[playerid][pGetVENID] == -1)
						return Error(playerid, "Kamu harus relog");

					new str[128];
					format(str, sizeof(str), ""WHITE_E"Drink Price: "GREEN_E"%d "WHITE_E" (batas harga hanya $1 sampai $25)", vmData[venid][venDrinkPrice]);
					ShowPlayerDialog(playerid, VENDING_DRINK_PRICE, DIALOG_STYLE_INPUT, "Edit Price", str, "Edit", "Back");
				}
				case 1:
				{
					if(!Player_OwnsVending(playerid, venid))
						return Error(playerid, "Kamu bukan pemilik vending machine ini.");

					if(pData[playerid][pGetVENID] == -1)
						return Error(playerid, "Kamu harus relog");
					
					//Vending Money
					ShowPlayerDialog(playerid, VENDING_MONEY, DIALOG_STYLE_LIST, "Vending Money", "Withdraw Money\nDeposit Money", "Select", "Back");
				}
			}
		}
		return 1;
	}
	if(dialogid == VENDING_DRINK_PRICE)
	{
		new venid = pData[playerid][pGetVENID];
		if(Player_OwnsVending(playerid, pData[playerid][pGetVENID]))
		{
			if(response)
			{
				if(isnull(inputtext))
				{
					new str[128];
					format(str,sizeof(str), "Please enter the new product price for %d:", vmData[venid][venDrinkPrice]);
					ShowPlayerDialog(playerid, VENDING_DRINK_PRICE, DIALOG_STYLE_INPUT, "Vending: Set Price", str, "Modify", "Back");
					return 1;
				}
				if(strval(inputtext) < 1 || strval(inputtext) > 500)
				{
					new str[128];
					format(str,sizeof(str), "Drink Price: %d (batas harga hanya $1 sampai $500)", vmData[venid][venDrinkPrice]);
					ShowPlayerDialog(playerid, VENDING_DRINK_PRICE, DIALOG_STYLE_INPUT, "Vending: Set Price", str, "Modify", "Back");
					return 1;
				}
				vmData[venid][venDrinkPrice] = strval(inputtext);
				Vending_Save(venid);
				VendingLabel_Refresh(venid);

				Servers(playerid, "You have adjusted the price of %d to: %s!", vmData[venid][venDrinkPrice], FormatMoney(strval(inputtext)));
			}
			else
			{
				callcmd::vmedit(playerid, "\0");
			}
		}
		return 1;
	}
	if(dialogid == VENDING_MONEY)
	{
		if(response)
		{
			new venid = pData[playerid][pGetVENID];
			if(response)
			{
				switch (listitem)
				{
					case 0: 
					{
						if(!Player_OwnsVending(playerid, venid))
							return Error(playerid, "Kamu bukan pemilik vending machine ini.");

						new str[128];
						format(str, sizeof(str), ""WHITE_E"Money Balance: "GREEN_E"%s\n\n"WHITE_E"Please enter how much money you wish to withdraw from the safe:", FormatMoney(vmData[venid][venMoney]));
						ShowPlayerDialog(playerid, VENDING_WITHDRAWMONEY, DIALOG_STYLE_INPUT, "Withdraw Money", str, "Withdraw", "Back");
					}
					case 1: 
					{
						if(!Player_OwnsVending(playerid, venid))
							return Error(playerid, "Kamu bukan pemilik vending machine ini.");

						new str[128];
						format(str, sizeof(str), ""WHITE_E"Money Balance: "GREEN_E"%s\n\n"WHITE_E"Please enter how much money you wish to deposit into the safe:", FormatMoney(vmData[venid][venMoney]));
						ShowPlayerDialog(playerid, VENDING_DEPOSITMONEY, DIALOG_STYLE_INPUT, "Deposit Money", str, "Deposit", "Back");
					}
				}
			}
			else callcmd::vmedit(playerid, "\0");
		}
		return 1;
	}
	if(dialogid == VENDING_WITHDRAWMONEY)
	{
		new venid = pData[playerid][pGetVENID];
		if(response)
		{
			new amount = strval(inputtext);

			if(isnull(inputtext))
			{
				new str[128];
				format(str, sizeof(str), ""WHITE_E"Money Balance: "GREEN_E"%s\n\n"WHITE_E"Please enter how much money you wish to withdraw from the safe:", FormatMoney(vmData[venid][venMoney]));
				ShowPlayerDialog(playerid, VENDING_WITHDRAWMONEY, DIALOG_STYLE_INPUT, "Withdraw Money", str, "Withdraw", "Back");
				return 1;
			}
			if(amount < 1 || amount > vmData[venid][venMoney])
			{
				new str[128];
				format(str, sizeof(str), ""RED_E"ERROR: "WHITE_E"Insufficient funds.\n\nMoney Balance: "GREEN_E"%s\n\n"WHITE_E"Please enter how much money you wish to withdraw from the safe:", FormatMoney(vmData[venid][venMoney]));
				ShowPlayerDialog(playerid, VENDING_WITHDRAWMONEY, DIALOG_STYLE_INPUT, "Withdraw Money", str, "Withdraw", "Back");
				return 1;
			}
			vmData[venid][venMoney] -= amount;
			GivePlayerMoneyEx(playerid, amount);

			Vending_Save(venid);
			SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s has withdrawn %s money from vending storage.", ReturnName(playerid), FormatMoney(amount));
			return 1;
		}
		else callcmd::vmedit(playerid, "\0");
		return 1;
	}
	if(dialogid == VENDING_DEPOSITMONEY)
	{
		new venid = pData[playerid][pGetVENID];
		if(vmData[venid][venMoney] > 50000) return Error(playerid, "Penyimpanan sudah penuh!");

		if(response)
		{
			new amount = strval(inputtext);

			if(isnull(inputtext))
			{
				new str[128];
				format(str, sizeof(str), ""WHITE_E"Money Balance: "GREEN_E"%s\n\n"WHITE_E"Please enter how much money you wish to deposit into the safe:", FormatMoney(vmData[venid][venMoney]));
				ShowPlayerDialog(playerid, VENDING_DEPOSITMONEY, DIALOG_STYLE_INPUT, "Deposit Money", str, "Deposit", "Back");
				return 1;
			}
			if(amount < 1 || amount > pData[playerid][pMoney])
			{
				new str[128];
				format(str, sizeof(str), ""RED_E"ERROR: "WHITE_E"Insufficient funds.\n\nMoney Balance: "GREEN_E"%s\n\n"WHITE_E"Please enter how much money you wish to deposit into the safe:", FormatMoney(vmData[venid][venMoney]));
				ShowPlayerDialog(playerid, VENDING_DEPOSITMONEY, DIALOG_STYLE_INPUT, "Deposit Money", str, "Deposit", "Back");
				return 1;
			}
			vmData[venid][venMoney] += amount;
			GivePlayerMoneyEx(playerid, -amount);

			Vending_Save(venid);
			SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s has deposited %s money into vending storage.", ReturnName(playerid), FormatMoney(amount));
		}
		else callcmd::vmedit(playerid, "\0");
		return 1;
	}
	if(dialogid == VENDING_DEPOSITSPRUNK)
	{
		new venid = pData[playerid][pGetVENID];
		if(vmData[venid][venProduct] > 100) return Error(playerid, "Penyimpanan sprunk sudah penuh!");

		if(response)
		{
			new amount = strval(inputtext);

			if(isnull(inputtext))
			{
				new str[1024];
				format(str, sizeof(str), ""WHITE_E"Sprunk Balance: "GREEN_E"%d\n\n"WHITE_E"Silakan masukkan berapa banyak sprunk yang ingin Anda setorkan ke dalam vending:", vmData[venid][venProduct]);
				ShowPlayerDialog(playerid, VENDING_DEPOSITSPRUNK, DIALOG_STYLE_INPUT, "Deposit Sprunk", str, "Deposit", "Back");
				return 1;
			}
			if(amount < 1 || amount > pData[playerid][pSprunk])
			{
				new str[1024];
				format(str, sizeof(str), ""RED_E"ERROR: "WHITE_E"Sprunk milikmu tidak mencukupi.\n\nSprunk Balance: "GREEN_E"%d\n\n"WHITE_E"Silakan masukkan berapa banyak sprunk yang ingin Anda setorkan ke dalam vending:", vmData[venid][venProduct]);
				ShowPlayerDialog(playerid, VENDING_DEPOSITSPRUNK, DIALOG_STYLE_INPUT, "Deposit Sprunk", str, "Deposit", "Back");
				return 1;
			}
			vmData[venid][venProduct] += amount;
			pData[playerid][pSprunk] -= amount;

			Vending_Save(venid);
			VendingLabel_Refresh(venid);
			SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "** %s has deposited %d sprunk into vending storage.", ReturnName(playerid), amount);
		}
		else callcmd::vmedit(playerid, "\0");
		return 1;
	}
	if(dialogid == DIALOG_MY_VENDING)
	{
		if(response) 
		{
			new venid = ReturnPlayerVendingID(playerid, (listitem + 1));
			DisablePlayerRaceCheckpoint(playerid);
			SetPlayerRaceCheckpoint(playerid, 1, vmData[venid][venX], vmData[venid][venY], vmData[venid][venZ], 0.0, 0.0, 0.0, 4.5);
			Info(playerid, "Vending Machine milikmu yang berlokasi di %s telah di tandai", GetLocation(vmData[venid][venX], vmData[venid][venY], vmData[venid][venZ]));
		}
		return 1;
	}
	//-------------[WORKSHOP DIALOG]-----------
	if(dialogid == WORKSHOP_MENU)
	{
		if(!response) return 1;
		new wid = pData[playerid][pWorkshop];

		new status[128];
		if(wData[wid][wStatus] == 1)
		{
			status = "{FF0000}Closed";
		}
		else
		{
			status = "{00FF00}Opened";
		}
		switch(listitem) 
		{
			case 0:
			{
				new mstr[248], lstr[512];
				format(mstr,sizeof(mstr),""WHITE_E"Workshop ID %d", wid);
				format(lstr,sizeof(lstr),""WHITE_E"Workshop Name:\t"RED_E"%s\n"WHITE_E"Workshop Status:\t%s\nWorkshop Member\t", wData[wid][wName], status);
				ShowPlayerDialog(playerid, WORKSHOP_INFO, DIALOG_STYLE_TABLIST, mstr, lstr,"Select","Close");
			}
			case 1:
			{
				if(pData[playerid][pOnDuty] == 1)
				{
					pData[playerid][pOnDuty] = 0;
					SetPlayerColor(playerid, COLOR_WHITE);
					SetPlayerSkin(playerid, pData[playerid][pSkin]);
					SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengganti pakaian kerja dengan pakaian biasa", ReturnName(playerid));
				}
				else
				{
					pData[playerid][pOnDuty] = 1;
					SetPlayerColor(playerid, COLOR_WHITE);
					if(pData[playerid][pGender] == 1)
					{
						SetPlayerSkin(playerid, 268);
						pData[playerid][pFacSkin] = 268;
					}
					else
					{
						SetPlayerSkin(playerid, 69); //194
						pData[playerid][pFacSkin] = 69; //194
					}
					SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengambil pakaian kerja dari dalam locker dan langsung memakainya", ReturnName(playerid));
				}
			}
			case 2:
			{
				//Workshop Money
				ShowPlayerDialog(playerid, WORKSHOP_MONEY, DIALOG_STYLE_LIST, "Workshop Money", "Withdraw Money\nDeposit Money", "Select", "Back");
			}
			case 3:
			{
				//Workshop Component
				ShowPlayerDialog(playerid, WORKSHOP_COMPONENT, DIALOG_STYLE_LIST, "Workshop Component", "Withdraw Component\nDeposit Component", "Select", "Back");
			}
			case 4:
			{
				if(pData[playerid][pComponent] < 100)
				return Error(playerid, "Kamu harus memiliki 100 component untuk membuat ini");

				if(pData[playerid][pActivityTime] > 5)
					return Error(playerid, "Kamu masih memiliki activity progress");

				TogglePlayerControllable(playerid, 0);
				ApplyAnimation(playerid, "BD_FIRE", "wash_up", 4.1, 1, 0, 0, 1, 0, 1);
				pData[playerid][pMechanic] = SetTimerEx("WorkshopCreateRepairkit", 1000, true, "id", playerid, pData[playerid][pWorkshop]);
				PlayerTextDrawSetString(playerid, ActiveTD[playerid], "Creating Repairkit..");
				PlayerTextDrawShow(playerid, ActiveTD[playerid]);
				ShowPlayerProgressBar(playerid, pData[playerid][activitybar]);
			}
		}
		return 1;
	}
	if(dialogid == WORKSHOP_INFO)
	{
		new wid = pData[playerid][pWorkshop];
		if(response)
		{
			switch(listitem)
			{
				case 0:
				{
					if(pData[playerid][pWorkshopRank] < 6)
					return Error(playerid,"Hanya rank 6 yang bisa mengubah nama.");

					new mstr[248];
					format(mstr,sizeof(mstr),""WHITE_E"Nama Workshop: "RED_E"%s\n\n"WHITE_E"Masukkan nama workshop yang kamu inginkan\nMaksimal 32 karakter untuk nama workshop", wData[wid][wName]);
					ShowPlayerDialog(playerid, WORKSHOP_NAME, DIALOG_STYLE_INPUT,"Workshop Name", mstr,"Done","Back");
				}
				case 1:
				{
					return callcmd::lockws(playerid, "\0");
				}
				case 2:
				{
					if(pData[playerid][pWorkshop] == -1)
						return Error(playerid, "Kamu bukan anggota workshop!");

					new query[512];
					mysql_format(g_SQL, query, sizeof(query), "SELECT username,workshoprank FROM players WHERE workshop = %d", pData[playerid][pWorkshop]);
					mysql_tquery(g_SQL, query, "ShowWorkshopMember", "i", playerid);
				}
			}
		}
		return 1;
	}
	if(dialogid == WORKSHOP_NAME)
	{
		if(response)
		{
			new wid = pData[playerid][pWorkshop];

			if(!Player_OwnsWorkshop(playerid, wid)) return Error(playerid, "You don't own this workshop.");
			
			if (isnull(inputtext))
			{
				new mstr[512];
				format(mstr,sizeof(mstr),""RED_E"NOTE: "WHITE_E"Nama Workshop tidak di perbolehkan kosong!\n\n"WHITE_E"Nama Workshop: "RED_E"%s\n\n"WHITE_E"Masukkan nama Workshop yang kamu inginkan\nMaksimal 32 karakter untuk nama Bisnis", wData[wid][wName]);
				ShowPlayerDialog(playerid, WORKSHOP_NAME, DIALOG_STYLE_INPUT,"Workshop Name", mstr,"Done","Back");
				return 1;
			}
			if(strlen(inputtext) > 32 || strlen(inputtext) < 5)
			{
				new mstr[512];
				format(mstr,sizeof(mstr),""RED_E"NOTE: "WHITE_E"Nama Workshop harus 5 sampai 32 karakter.\n\n"WHITE_E"Nama Workshop: "RED_E"%s\n\n"WHITE_E"Masukkan nama Workshop yang kamu inginkan\nMaksimal 32 karakter untuk nama Bisnis", wData[wid][wName]);
				ShowPlayerDialog(playerid, WORKSHOP_NAME, DIALOG_STYLE_INPUT,"Workshop Name", mstr,"Done","Back");
				return 1;
			}
			format(wData[wid][wName], 32, ColouredText(inputtext));

			Workshop_Refresh(wid);
			Workshop_Save(wid);

			Servers(playerid, "Workshop name set to: \"%s\".", wData[wid][wName]);
		}
		else return callcmd::wsstorage(playerid, "\0");
		return 1;
	}
	if(dialogid == WORKSHOP_MONEY)
	{
		if(response)
		{
			new wid = pData[playerid][pWorkshop];
			if(wid == -1) return Error(playerid, "Kamu bukan anggota workshop!");
			if(response)
			{
				switch (listitem)
				{
					case 0: 
					{
						if(pData[playerid][pWorkshopRank] < 5)
							return Error(playerid, "Hanya rank 5 dan 6 yang bisa mengambil ini!");
							
						new str[128];
						format(str, sizeof(str), ""WHITE_E"Money Balance: "GREEN_E"%s/$1.500,000\n\n"WHITE_E"Please enter how much money you wish to withdraw from the safe:", Forma