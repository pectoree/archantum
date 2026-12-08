//------------[ Textdraw ]------------


//Info textdraw
new PlayerText:InfoTD[MAX_PLAYERS];
new PlayerText:StressEffectTD[MAX_PLAYERS];
new PlayerText:StressDizzyPanelTD[MAX_PLAYERS];
new PlayerText:StressDizzyTextTD[MAX_PLAYERS];
new Text:TextTime, Text:TextDate;
new Text:RedScreen, Text:StressRedScreen, Text:TopTenList;
//Server Name textdraw
new Text:SOIRP_TXD;
new Text:REALITYTD[4];

new TD_Random_Messages_Intro[ ][ ] =
{
	"~b~Rchantum ~w~Roleplay",
	"~w~Rchantum ~b~Roleplay"
};

function TDUpdates()
{
	TextDrawSetString(Text:REALITYTD[3], TD_Random_Messages_Intro[random(sizeof(TD_Random_Messages_Intro))]);
}

//HBE textdraw Modern
new Text:TDEditor_TD[19];

new PlayerText:DPname[MAX_PLAYERS];
new PlayerText:DPmoney[MAX_PLAYERS];
new PlayerText:DPcoin[MAX_PLAYERS];

new PlayerText:DPvehname[MAX_PLAYERS];
new PlayerText:DPvehengine[MAX_PLAYERS];
new PlayerText:DPvehspeed[MAX_PLAYERS];
new Text:DPvehfare[MAX_PLAYERS];

//HBE textdraw Simple
new PlayerText:SPvehname[MAX_PLAYERS];
new PlayerText:SPvehengine[MAX_PLAYERS];
new PlayerText:SPvehspeed[MAX_PLAYERS];

new PlayerText:ActiveTD[MAX_PLAYERS];

//Modshop Textdraw
new Text:ModTD[19];

//TEXTDRAW SIMPEL BY RULAY
new PlayerText:TdByRulay[MAX_PLAYERS][23];
new Text:waktu;
new PlayerText:darah[MAX_PLAYERS];
new PlayerText:vest[MAX_PLAYERS];
new PlayerText:lapar_stats[MAX_PLAYERS];
new PlayerText:haus_stats[MAX_PLAYERS];
new PlayerText:bensin_stats[MAX_PLAYERS];
new PlayerText:km_stats[MAX_PLAYERS];
//TEXTDRAW ONPLAYERCONNECT
new PlayerText:R22TDON[MAX_PLAYERS][16];

//TEXTDRAW MODERN BY GIMZZ
new Text:ModernHBE[15];
new PlayerText:MthirstBOX[MAX_PLAYERS];
new PlayerText:MhungerBOX[MAX_PLAYERS];
new PlayerText:MhungerSTR[MAX_PLAYERS];
new PlayerText:MthirstSTR[MAX_PLAYERS];
new PlayerText:MstressBOX[MAX_PLAYERS];
new PlayerText:MstressSTR[MAX_PLAYERS];
new PlayerText:MpidSTR[MAX_PLAYERS];
new PlayerText:MpmoneySTR[MAX_PLAYERS];
new PlayerText:MpgoldSTR[MAX_PLAYERS];
new PlayerText:MpnameSTR[MAX_PLAYERS];

new Text:MVehicleSpd[15];
new PlayerText:MVhealthTD[MAX_PLAYERS];
new PlayerText:MVfuelTD[MAX_PLAYERS];
new PlayerText:MVfuelStr[MAX_PLAYERS];
new PlayerText:MVhealthStr[MAX_PLAYERS];
new PlayerText:MVEngineOnTD[MAX_PLAYERS];
new PlayerText:MVEngineOffTD[MAX_PLAYERS];
new PlayerText:MVkompasTD[MAX_PLAYERS];
new PlayerText:MVlockTD[MAX_PLAYERS];
new PlayerText:MVnameTD[MAX_PLAYERS];
new PlayerText:MVspeedTD[MAX_PLAYERS];

//Textdraw Simple new
new Text:FivemHBEV2[10];
new PlayerText:FHHealthBar[MAX_PLAYERS];
new PlayerText:FHArmorBar[MAX_PLAYERS];
new PlayerText:FHHungerBar[MAX_PLAYERS];
new PlayerText:FHThirstBar[MAX_PLAYERS];
new PlayerText:FHBurgerIcon[MAX_PLAYERS];
new PlayerText:FHDrinkIcon[MAX_PLAYERS];
new PlayerText:FHHealthIcon[MAX_PLAYERS];
new PlayerText:FHArmorIcon[MAX_PLAYERS];

new Text:FivemVehicle[3];
new Text:FVTimeStr;
new PlayerText:FVLocationStr[MAX_PLAYERS];
new PlayerText:FVFuelStr[MAX_PLAYERS];
new PlayerText:FVSpeedStr[MAX_PLAYERS];

CreatePlayerTextDraws(playerid)
{
	
    StressEffectTD[playerid] = CreatePlayerTextDraw(playerid, 320.0, 145.0, "~r~You are stressed");
    PlayerTextDrawAlignment(playerid, StressEffectTD[playerid], 2);
    PlayerTextDrawFont(playerid, StressEffectTD[playerid], 2);
    PlayerTextDrawLetterSize(playerid, StressEffectTD[playerid], 0.35, 1.5);
    PlayerTextDrawColor(playerid, StressEffectTD[playerid], 0xFF5555FF);
    PlayerTextDrawSetOutline(playerid, StressEffectTD[playerid], 1);
    PlayerTextDrawSetShadow(playerid, StressEffectTD[playerid], 0);
    PlayerTextDrawSetProportional(playerid, StressEffectTD[playerid], 1);

    // Overlay merah transparan seluruh layar.
    StressDizzyPanelTD[playerid] = CreatePlayerTextDraw(playerid, 0.0, 0.0, "_");
    PlayerTextDrawFont(playerid, StressDizzyPanelTD[playerid], 1);
    PlayerTextDrawLetterSize(playerid, StressDizzyPanelTD[playerid], 0.5, 0.5);
    PlayerTextDrawTextSize(playerid, StressDizzyPanelTD[playerid], 640.0, 480.0);
    PlayerTextDrawUseBox(playerid, StressDizzyPanelTD[playerid], 1);
    PlayerTextDrawBoxColor(playerid, StressDizzyPanelTD[playerid], 0xFF000088);
    PlayerTextDrawSetShadow(playerid, StressDizzyPanelTD[playerid], 0);
    PlayerTextDrawSetOutline(playerid, StressDizzyPanelTD[playerid], 0);
    PlayerTextDrawSetSelectable(playerid, StressDizzyPanelTD[playerid], 0);

    // Peringatan di tengah layar.
    StressDizzyTextTD[playerid] = CreatePlayerTextDraw(playerid, 320.0, 180.0, "~r~PANDANGAN TERGANGGU~n~~w~STRESS TERLALU TINGGI");
    PlayerTextDrawAlignment(playerid, StressDizzyTextTD[playerid], 2);
    PlayerTextDrawFont(playerid, StressDizzyTextTD[playerid], 2);
    PlayerTextDrawLetterSize(playerid, StressDizzyTextTD[playerid], 0.25, 1.1);
    PlayerTextDrawColor(playerid, StressDizzyTextTD[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid, StressDizzyTextTD[playerid], 1);
    PlayerTextDrawSetShadow(playerid, StressDizzyTextTD[playerid], 0);
    PlayerTextDrawSetProportional(playerid, StressDizzyTextTD[playerid], 1);
    PlayerTextDrawSetSelectable(playerid, StressDizzyTextTD[playerid], 0);
//New Fivem HBE
	FHHealthBar[playerid] = CreatePlayerTextDraw(playerid, 16.000000, 443.000000, "ld_drv:blkdot");
	PlayerTextDrawFont(playerid, FHHealthBar[playerid], 4);
	PlayerTextDrawLetterSize(playerid, FHHealthBar[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, FHHealthBar[playerid], 42.000000, -13.500000);
	PlayerTextDrawSetOutline(playerid, FHHealthBar[playerid], 1);
	PlayerTextDrawSetShadow(playerid, FHHealthBar[playerid], 0);
	PlayerTextDrawAlignment(playerid, FHHealthBar[playerid], 1);
	PlayerTextDrawColor(playerid, FHHealthBar[playerid], -16776961);
	PlayerTextDrawBackgroundColor(playerid, FHHealthBar[playerid], 255);
	PlayerTextDrawBoxColor(playerid, FHHealthBar[playerid], 50);
	PlayerTextDrawUseBox(playerid, FHHealthBar[playerid], 1);
	PlayerTextDrawSetProportional(playerid, FHHealthBar[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, FHHealthBar[playerid], 0);

	FHArmorBar[playerid] = CreatePlayerTextDraw(playerid, 59.000000, 443.000000, "ld_drv:blkdot");
	PlayerTextDrawFont(playerid, FHArmorBar[playerid], 4);
	PlayerTextDrawLetterSize(playerid, FHArmorBar[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, FHArmorBar[playerid], 42.500000, -13.500000);
	PlayerTextDrawSetOutline(playerid, FHArmorBar[playerid], 1);
	PlayerTextDrawSetShadow(playerid, FHArmorBar[playerid], 0);
	PlayerTextDrawAlignment(playerid, FHArmorBar[playerid], 1);
	PlayerTextDrawColor(playerid, FHArmorBar[playerid], 255);
	PlayerTextDrawBackgroundColor(playerid, FHArmorBar[playerid], 255);
	PlayerTextDrawBoxColor(playerid, FHArmorBar[playerid], 50);
	PlayerTextDrawUseBox(playerid, FHArmorBar[playerid], 1);
	PlayerTextDrawSetProportional(playerid, FHArmorBar[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, FHArmorBar[playerid], 0);

	FHHungerBar[playerid] = CreatePlayerTextDraw(playerid, 105.000000, 443.000000, "ld_drv:blkdot");
	PlayerTextDrawFont(playerid, FHHungerBar[playerid], 4);
	PlayerTextDrawLetterSize(playerid, FHHungerBar[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, FHHungerBar[playerid], 14.000000, -13.500000);
	PlayerTextDrawSetOutline(playerid, FHHungerBar[playerid], 1);
	PlayerTextDrawSetShadow(playerid, FHHungerBar[playerid], 0);
	PlayerTextDrawAlignment(playerid, FHHungerBar[playerid], 1);
	PlayerTextDrawColor(playerid, FHHungerBar[playerid], -764862721);
	PlayerTextDrawBackgroundColor(playerid, FHHungerBar[playerid], 255);
	PlayerTextDrawBoxColor(playerid, FHHungerBar[playerid], 50);
	PlayerTextDrawUseBox(playerid, FHHungerBar[playerid], 1);
	PlayerTextDrawSetProportional(playerid, FHHungerBar[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, FHHungerBar[playerid], 0);

	FHThirstBar[playerid] = CreatePlayerTextDraw(playerid, 120.000000, 443.000000, "ld_drv:blkdot");
	PlayerTextDrawFont(playerid, FHThirstBar[playerid], 4);
	PlayerTextDrawLetterSize(playerid, FHThirstBar[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, FHThirstBar[playerid], 14.000000, -13.500000);
	PlayerTextDrawSetOutline(playerid, FHThirstBar[playerid], 1);
	PlayerTextDrawSetShadow(playerid, FHThirstBar[playerid], 0);
	PlayerTextDrawAlignment(playerid, FHThirstBar[playerid], 1);
	PlayerTextDrawColor(playerid, FHThirstBar[playerid], 1097458175);
	PlayerTextDrawBackgroundColor(playerid, FHThirstBar[playerid], 255);
	PlayerTextDrawBoxColor(playerid, FHThirstBar[playerid], 50);
	PlayerTextDrawUseBox(playerid, FHThirstBar[playerid], 1);
	PlayerTextDrawSetProportional(playerid, FHThirstBar[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, FHThirstBar[playerid], 0);

	FHBurgerIcon[playerid] = CreatePlayerTextDraw(playerid, 108.000000, 432.000000, "HUD:radar_pizza");
	PlayerTextDrawFont(playerid, FHBurgerIcon[playerid], 4);
	PlayerTextDrawLetterSize(playerid, FHBurgerIcon[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, FHBurgerIcon[playerid], 8.500000, 8.000000);
	PlayerTextDrawSetOutline(playerid, FHBurgerIcon[playerid], 1);
	PlayerTextDrawSetShadow(playerid, FHBurgerIcon[playerid], 0);
	PlayerTextDrawAlignment(playerid, FHBurgerIcon[playerid], 1);
	PlayerTextDrawColor(playerid, FHBurgerIcon[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, FHBurgerIcon[playerid], -1);
	PlayerTextDrawBoxColor(playerid, FHBurgerIcon[playerid], 50);
	PlayerTextDrawUseBox(playerid, FHBurgerIcon[playerid], 1);
	PlayerTextDrawSetProportional(playerid, FHBurgerIcon[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, FHBurgerIcon[playerid], 0);

	FHDrinkIcon[playerid] = CreatePlayerTextDraw(playerid, 123.000000, 432.000000, "HUD:radar_diner");
	PlayerTextDrawFont(playerid, FHDrinkIcon[playerid], 4);
	PlayerTextDrawLetterSize(playerid, FHDrinkIcon[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, FHDrinkIcon[playerid], 8.500000, 8.000000);
	PlayerTextDrawSetOutline(playerid, FHDrinkIcon[playerid], 1);
	PlayerTextDrawSetShadow(playerid, FHDrinkIcon[playerid], 0);
	PlayerTextDrawAlignment(playerid, FHDrinkIcon[playerid], 1);
	PlayerTextDrawColor(playerid, FHDrinkIcon[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, FHDrinkIcon[playerid], -1);
	PlayerTextDrawBoxColor(playerid, FHDrinkIcon[playerid], 50);
	PlayerTextDrawUseBox(playerid, FHDrinkIcon[playerid], 1);
	PlayerTextDrawSetProportional(playerid, FHDrinkIcon[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, FHDrinkIcon[playerid], 0);

	FHHealthIcon[playerid] = CreatePlayerTextDraw(playerid, 18.000000, 432.000000, "HUD:radar_girlfriend");
	PlayerTextDrawFont(playerid, FHHealthIcon[playerid], 4);
	PlayerTextDrawLetterSize(playerid, FHHealthIcon[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, FHHealthIcon[playerid], 8.500000, 8.000000);
	PlayerTextDrawSetOutline(playerid, FHHealthIcon[playerid], 1);
	PlayerTextDrawSetShadow(playerid, FHHealthIcon[playerid], 0);
	PlayerTextDrawAlignment(playerid, FHHealthIcon[playerid], 1);
	PlayerTextDrawColor(playerid, FHHealthIcon[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, FHHealthIcon[playerid], -1);
	PlayerTextDrawBoxColor(playerid, FHHealthIcon[playerid], 50);
	PlayerTextDrawUseBox(playerid, FHHealthIcon[playerid], 1);
	PlayerTextDrawSetProportional(playerid, FHHealthIcon[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, FHHealthIcon[playerid], 0);

	FHArmorIcon[playerid] = CreatePlayerTextDraw(playerid, 60.000000, 432.000000, "HUD:radar_tshirt");
	PlayerTextDrawFont(playerid, FHArmorIcon[playerid], 4);
	PlayerTextDrawLetterSize(playerid, FHArmorIcon[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, FHArmorIcon[playerid], 8.500000, 8.000000);
	PlayerTextDrawSetOutline(playerid, FHArmorIcon[playerid], 1);
	PlayerTextDrawSetShadow(playerid, FHArmorIcon[playerid], 0);
	PlayerTextDrawAlignment(playerid, FHArmorIcon[playerid], 1);
	PlayerTextDrawColor(playerid, FHArmorIcon[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, FHArmorIcon[playerid], -1);
	PlayerTextDrawBoxColor(playerid, FHArmorIcon[playerid], 50);
	PlayerTextDrawUseBox(playerid, FHArmorIcon[playerid], 1);
	PlayerTextDrawSetProportional(playerid, FHArmorIcon[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, FHArmorIcon[playerid], 0);

	//Fivem speedometer vehicle new
	FVLocationStr[playerid] = CreatePlayerTextDraw(playerid, 139.000000, 426.000000, "ESE I San Andreas");
	PlayerTextDrawFont(playerid, FVLocationStr[playerid], 1);
	PlayerTextDrawLetterSize(playerid, FVLocationStr[playerid], 0.224999, 1.049999);
	PlayerTextDrawTextSize(playerid, FVLocationStr[playerid], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, FVLocationStr[playerid], 0);
	PlayerTextDrawSetShadow(playerid, FVLocationStr[playerid], 0);
	PlayerTextDrawAlignment(playerid, FVLocationStr[playerid], 1);
	PlayerTextDrawColor(playerid, FVLocationStr[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, FVLocationStr[playerid], 255);
	PlayerTextDrawBoxColor(playerid, FVLocationStr[playerid], 50);
	PlayerTextDrawUseBox(playerid, FVLocationStr[playerid], 0);
	PlayerTextDrawSetProportional(playerid, FVLocationStr[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, FVLocationStr[playerid], 0);

	FVFuelStr[playerid] = CreatePlayerTextDraw(playerid, 156.000000, 406.000000, "100");
	PlayerTextDrawFont(playerid, FVFuelStr[playerid], 1);
	PlayerTextDrawLetterSize(playerid, FVFuelStr[playerid], 0.258332, 1.649999);
	PlayerTextDrawTextSize(playerid, FVFuelStr[playerid], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, FVFuelStr[playerid], 0);
	PlayerTextDrawSetShadow(playerid, FVFuelStr[playerid], 0);
	PlayerTextDrawAlignment(playerid, FVFuelStr[playerid], 3);
	PlayerTextDrawColor(playerid, FVFuelStr[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, FVFuelStr[playerid], 255);
	PlayerTextDrawBoxColor(playerid, FVFuelStr[playerid], 50);
	PlayerTextDrawUseBox(playerid, FVFuelStr[playerid], 0);
	PlayerTextDrawSetProportional(playerid, FVFuelStr[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, FVFuelStr[playerid], 0);

	FVSpeedStr[playerid] = CreatePlayerTextDraw(playerid, 189.000000, 406.000000, "0");
	PlayerTextDrawFont(playerid, FVSpeedStr[playerid], 1);
	PlayerTextDrawLetterSize(playerid, FVSpeedStr[playerid], 0.258332, 1.649999);
	PlayerTextDrawTextSize(playerid, FVSpeedStr[playerid], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, FVSpeedStr[playerid], 0);
	PlayerTextDrawSetShadow(playerid, FVSpeedStr[playerid], 0);
	PlayerTextDrawAlignment(playerid, FVSpeedStr[playerid], 3);
	PlayerTextDrawColor(playerid, FVSpeedStr[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, FVSpeedStr[playerid], 255);
	PlayerTextDrawBoxColor(playerid, FVSpeedStr[playerid], 50);
	PlayerTextDrawUseBox(playerid, FVSpeedStr[playerid], 0);
	PlayerTextDrawSetProportional(playerid, FVSpeedStr[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, FVSpeedStr[playerid], 0);

	//TD MODERM BY GIMZZ
	MthirstBOX[playerid] = CreatePlayerTextDraw(playerid, 542.000000, 390.000, "ld_drv:blkdot");
	PlayerTextDrawFont(playerid, MthirstBOX[playerid], 4);
	PlayerTextDrawLetterSize(playerid, MthirstBOX[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, MthirstBOX[playerid], 87.000000, 14.000000);
	PlayerTextDrawSetOutline(playerid, MthirstBOX[playerid], 1);
	PlayerTextDrawSetShadow(playerid, MthirstBOX[playerid], 0);
	PlayerTextDrawAlignment(playerid, MthirstBOX[playerid], 1);
	PlayerTextDrawColor(playerid, MthirstBOX[playerid], 1687547326);
	PlayerTextDrawBackgroundColor(playerid, MthirstBOX[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MthirstBOX[playerid], 50);
	PlayerTextDrawUseBox(playerid, MthirstBOX[playerid], 1);
	PlayerTextDrawSetProportional(playerid, MthirstBOX[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MthirstBOX[playerid], 0);

	MhungerBOX[playerid] = CreatePlayerTextDraw(playerid, 542.000000, 369.000, "ld_drv:blkdot");
	PlayerTextDrawFont(playerid, MhungerBOX[playerid], 4);
	PlayerTextDrawLetterSize(playerid, MhungerBOX[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, MhungerBOX[playerid], 87.000000, 14.000000);
	PlayerTextDrawSetOutline(playerid, MhungerBOX[playerid], 1);
	PlayerTextDrawSetShadow(playerid, MhungerBOX[playerid], 0);
	PlayerTextDrawAlignment(playerid, MhungerBOX[playerid], 1);
	PlayerTextDrawColor(playerid, MhungerBOX[playerid], 1433087934);
	PlayerTextDrawBackgroundColor(playerid, MhungerBOX[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MhungerBOX[playerid], 50);
	PlayerTextDrawUseBox(playerid, MhungerBOX[playerid], 1);
	PlayerTextDrawSetProportional(playerid, MhungerBOX[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MhungerBOX[playerid], 0);

	MhungerSTR[playerid] = CreatePlayerTextDraw(playerid, 585.000000, 370.000, "100%");
	PlayerTextDrawFont(playerid, MhungerSTR[playerid], 1);
	PlayerTextDrawLetterSize(playerid, MhungerSTR[playerid], 0.233333, 1.200000);
	PlayerTextDrawTextSize(playerid, MhungerSTR[playerid], 400.000000, 83.500000);
	PlayerTextDrawSetOutline(playerid, MhungerSTR[playerid], 0);
	PlayerTextDrawSetShadow(playerid, MhungerSTR[playerid], 0);
	PlayerTextDrawAlignment(playerid, MhungerSTR[playerid], 2);
	PlayerTextDrawColor(playerid, MhungerSTR[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, MhungerSTR[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MhungerSTR[playerid], 50);
	PlayerTextDrawUseBox(playerid, MhungerSTR[playerid], 0);
	PlayerTextDrawSetProportional(playerid, MhungerSTR[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MhungerSTR[playerid], 0);

	MthirstSTR[playerid] = CreatePlayerTextDraw(playerid, 585.000000, 391.000, "100%");
	PlayerTextDrawFont(playerid, MthirstSTR[playerid], 1);
	PlayerTextDrawLetterSize(playerid, MthirstSTR[playerid], 0.233333, 1.200000);
	PlayerTextDrawTextSize(playerid, MthirstSTR[playerid], 400.000000, 83.500000);
	PlayerTextDrawSetOutline(playerid, MthirstSTR[playerid], 0);
	PlayerTextDrawSetShadow(playerid, MthirstSTR[playerid], 0);
	PlayerTextDrawAlignment(playerid, MthirstSTR[playerid], 2);
	PlayerTextDrawColor(playerid, MthirstSTR[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, MthirstSTR[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MthirstSTR[playerid], 50);
	PlayerTextDrawUseBox(playerid, MthirstSTR[playerid], 0);
	PlayerTextDrawSetProportional(playerid, MthirstSTR[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MthirstSTR[playerid], 0);


	// MODERN HUD STRESS BAR

	MstressBOX[playerid] = CreatePlayerTextDraw(playerid, 542.0, 411.000, "ld_drv:blkdot");

	PlayerTextDrawFont(playerid, MstressBOX[playerid], 4);

	PlayerTextDrawLetterSize(playerid, MstressBOX[playerid], 0.6, 2.0);

	PlayerTextDrawTextSize(playerid, MstressBOX[playerid], 87.0, 14.0);

	PlayerTextDrawSetOutline(playerid, MstressBOX[playerid], 1);

	PlayerTextDrawSetShadow(playerid, MstressBOX[playerid], 0);

	PlayerTextDrawAlignment(playerid, MstressBOX[playerid], 1);

	PlayerTextDrawColor(playerid, MstressBOX[playerid], 0xD93636FF);

	PlayerTextDrawBackgroundColor(playerid, MstressBOX[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MstressBOX[playerid], 50);

	PlayerTextDrawUseBox(playerid, MstressBOX[playerid], 1);

	PlayerTextDrawSetProportional(playerid, MstressBOX[playerid], 1);

	PlayerTextDrawSetSelectable(playerid, MstressBOX[playerid], 0);


	MstressSTR[playerid] = CreatePlayerTextDraw(playerid, 585.0, 412.000, "0%");

	PlayerTextDrawFont(playerid, MstressSTR[playerid], 1);

	PlayerTextDrawLetterSize(playerid, MstressSTR[playerid], 0.233333, 1.200000);

	PlayerTextDrawTextSize(playerid, MstressSTR[playerid], 400.000000, 83.500000);

	PlayerTextDrawSetOutline(playerid, MstressSTR[playerid], 0);

	PlayerTextDrawSetShadow(playerid, MstressSTR[playerid], 0);

	PlayerTextDrawAlignment(playerid, MstressSTR[playerid], 2);

	PlayerTextDrawColor(playerid, MstressSTR[playerid], -1);

	PlayerTextDrawBackgroundColor(playerid, MstressSTR[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MstressSTR[playerid], 50);
	PlayerTextDrawUseBox(playerid, MstressSTR[playerid], 0);

	PlayerTextDrawSetProportional(playerid, MstressSTR[playerid], 1);

	PlayerTextDrawSetSelectable(playerid, MstressSTR[playerid], 0);


	MpidSTR[playerid] = CreatePlayerTextDraw(playerid, 530.000000, 356.000, "123");
	PlayerTextDrawFont(playerid, MpidSTR[playerid], 1);
	PlayerTextDrawLetterSize(playerid, MpidSTR[playerid], 0.129167, 0.850000);
	PlayerTextDrawTextSize(playerid, MpidSTR[playerid], 400.000000, 15.000000);
	PlayerTextDrawSetOutline(playerid, MpidSTR[playerid], 0);
	PlayerTextDrawSetShadow(playerid, MpidSTR[playerid], 0);
	PlayerTextDrawAlignment(playerid, MpidSTR[playerid], 2);
	PlayerTextDrawColor(playerid, MpidSTR[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, MpidSTR[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MpidSTR[playerid], 50);
	PlayerTextDrawUseBox(playerid, MpidSTR[playerid], 0);
	PlayerTextDrawSetProportional(playerid, MpidSTR[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MpidSTR[playerid], 0);

	MpmoneySTR[playerid] = CreatePlayerTextDraw(playerid, 541.000000, 356.000, "$100.000.000");
	PlayerTextDrawFont(playerid, MpmoneySTR[playerid], 1);
	PlayerTextDrawLetterSize(playerid, MpmoneySTR[playerid], 0.129167, 0.850000);
	PlayerTextDrawTextSize(playerid, MpmoneySTR[playerid], 582.500000, 17.000000);
	PlayerTextDrawSetOutline(playerid, MpmoneySTR[playerid], 0);
	PlayerTextDrawSetShadow(playerid, MpmoneySTR[playerid], 0);
	PlayerTextDrawAlignment(playerid, MpmoneySTR[playerid], 1);
	PlayerTextDrawColor(playerid, MpmoneySTR[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, MpmoneySTR[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MpmoneySTR[playerid], 50);
	PlayerTextDrawUseBox(playerid, MpmoneySTR[playerid], 0);
	PlayerTextDrawSetProportional(playerid, MpmoneySTR[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MpmoneySTR[playerid], 0);

	MpgoldSTR[playerid] = CreatePlayerTextDraw(playerid, 587.000000, 356.000, "G1500");
	PlayerTextDrawFont(playerid, MpgoldSTR[playerid], 1);
	PlayerTextDrawLetterSize(playerid, MpgoldSTR[playerid], 0.129167, 0.850000);
	PlayerTextDrawTextSize(playerid, MpgoldSTR[playerid], 582.500000, 17.000000);
	PlayerTextDrawSetOutline(playerid, MpgoldSTR[playerid], 0);
	PlayerTextDrawSetShadow(playerid, MpgoldSTR[playerid], 0);
	PlayerTextDrawAlignment(playerid, MpgoldSTR[playerid], 1);
	PlayerTextDrawColor(playerid, MpgoldSTR[playerid], -2686721);
	PlayerTextDrawBackgroundColor(playerid, MpgoldSTR[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MpgoldSTR[playerid], 50);
	PlayerTextDrawUseBox(playerid, MpgoldSTR[playerid], 0);
	PlayerTextDrawSetProportional(playerid, MpgoldSTR[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MpgoldSTR[playerid], 0);

	MpnameSTR[playerid] = CreatePlayerTextDraw(playerid, 576.000000, 341.000, "Tommy_Davidson");
	PlayerTextDrawFont(playerid, MpnameSTR[playerid], 1);
	PlayerTextDrawLetterSize(playerid, MpnameSTR[playerid], 0.170833, 1.200001);
	PlayerTextDrawTextSize(playerid, MpnameSTR[playerid], 400.000000, 105.000000);
	PlayerTextDrawSetOutline(playerid, MpnameSTR[playerid], 0);
	PlayerTextDrawSetShadow(playerid, MpnameSTR[playerid], 0);
	PlayerTextDrawAlignment(playerid, MpnameSTR[playerid], 2);
	PlayerTextDrawColor(playerid, MpnameSTR[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, MpnameSTR[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MpnameSTR[playerid], 50);
	PlayerTextDrawUseBox(playerid, MpnameSTR[playerid], 0);
	PlayerTextDrawSetProportional(playerid, MpnameSTR[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MpnameSTR[playerid], 0);

//speedometer modern
	MVhealthTD[playerid] = CreatePlayerTextDraw(playerid, 431.000000, 420.000000, "ld_drv:blkdot");
	PlayerTextDrawFont(playerid, MVhealthTD[playerid], 4);
	PlayerTextDrawLetterSize(playerid, MVhealthTD[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, MVhealthTD[playerid], 87.000000, 14.000000);
	PlayerTextDrawSetOutline(playerid, MVhealthTD[playerid], 1);
	PlayerTextDrawSetShadow(playerid, MVhealthTD[playerid], 0);
	PlayerTextDrawAlignment(playerid, MVhealthTD[playerid], 1);
	PlayerTextDrawColor(playerid, MVhealthTD[playerid], -16777026);
	PlayerTextDrawBackgroundColor(playerid, MVhealthTD[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MVhealthTD[playerid], 50);
	PlayerTextDrawUseBox(playerid, MVhealthTD[playerid], 1);
	PlayerTextDrawSetProportional(playerid, MVhealthTD[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MVhealthTD[playerid], 0);

	MVfuelTD[playerid] = CreatePlayerTextDraw(playerid, 431.000000, 399.000000, "ld_drv:blkdot");
	PlayerTextDrawFont(playerid, MVfuelTD[playerid], 4);
	PlayerTextDrawLetterSize(playerid, MVfuelTD[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, MVfuelTD[playerid], 87.000000, 14.000000);
	PlayerTextDrawSetOutline(playerid, MVfuelTD[playerid], 1);
	PlayerTextDrawSetShadow(playerid, MVfuelTD[playerid], 0);
	PlayerTextDrawAlignment(playerid, MVfuelTD[playerid], 1);
	PlayerTextDrawColor(playerid, MVfuelTD[playerid], -764862786);
	PlayerTextDrawBackgroundColor(playerid, MVfuelTD[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MVfuelTD[playerid], 50);
	PlayerTextDrawUseBox(playerid, MVfuelTD[playerid], 1);
	PlayerTextDrawSetProportional(playerid, MVfuelTD[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MVfuelTD[playerid], 0);

	MVfuelStr[playerid] = CreatePlayerTextDraw(playerid, 472.000000, 400.000000, "100L");
	PlayerTextDrawFont(playerid, MVfuelStr[playerid], 1);
	PlayerTextDrawLetterSize(playerid, MVfuelStr[playerid], 0.233333, 1.200000);
	PlayerTextDrawTextSize(playerid, MVfuelStr[playerid], 400.000000, 83.500000);
	PlayerTextDrawSetOutline(playerid, MVfuelStr[playerid], 0);
	PlayerTextDrawSetShadow(playerid, MVfuelStr[playerid], 0);
	PlayerTextDrawAlignment(playerid, MVfuelStr[playerid], 2);
	PlayerTextDrawColor(playerid, MVfuelStr[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, MVfuelStr[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MVfuelStr[playerid], 50);
	PlayerTextDrawUseBox(playerid, MVfuelStr[playerid], 0);
	PlayerTextDrawSetProportional(playerid, MVfuelStr[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MVfuelStr[playerid], 0);

	MVhealthStr[playerid] = CreatePlayerTextDraw(playerid, 474.000000, 421.000000, "100%");
	PlayerTextDrawFont(playerid, MVhealthStr[playerid], 1);
	PlayerTextDrawLetterSize(playerid, MVhealthStr[playerid], 0.233333, 1.200000);
	PlayerTextDrawTextSize(playerid, MVhealthStr[playerid], 400.000000, 83.500000);
	PlayerTextDrawSetOutline(playerid, MVhealthStr[playerid], 0);
	PlayerTextDrawSetShadow(playerid, MVhealthStr[playerid], 0);
	PlayerTextDrawAlignment(playerid, MVhealthStr[playerid], 2);
	PlayerTextDrawColor(playerid, MVhealthStr[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, MVhealthStr[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MVhealthStr[playerid], 50);
	PlayerTextDrawUseBox(playerid, MVhealthStr[playerid], 0);
	PlayerTextDrawSetProportional(playerid, MVhealthStr[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MVhealthStr[playerid], 0);

	MVEngineOnTD[playerid] = CreatePlayerTextDraw(playerid, 451.000000, 388.000000, "ld_drv:blkdot");
	PlayerTextDrawFont(playerid, MVEngineOnTD[playerid], 4);
	PlayerTextDrawLetterSize(playerid, MVEngineOnTD[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, MVEngineOnTD[playerid], 4.000000, 5.000000);
	PlayerTextDrawSetOutline(playerid, MVEngineOnTD[playerid], 1);
	PlayerTextDrawSetShadow(playerid, MVEngineOnTD[playerid], 0);
	PlayerTextDrawAlignment(playerid, MVEngineOnTD[playerid], 1);
	PlayerTextDrawColor(playerid, MVEngineOnTD[playerid], 16711935);
	PlayerTextDrawBackgroundColor(playerid, MVEngineOnTD[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MVEngineOnTD[playerid], 50);
	PlayerTextDrawUseBox(playerid, MVEngineOnTD[playerid], 1);
	PlayerTextDrawSetProportional(playerid, MVEngineOnTD[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MVEngineOnTD[playerid], 0);

	MVEngineOffTD[playerid] = CreatePlayerTextDraw(playerid, 451.000000, 388.000000, "ld_drv:blkdot");
	PlayerTextDrawFont(playerid, MVEngineOffTD[playerid], 4);
	PlayerTextDrawLetterSize(playerid, MVEngineOffTD[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, MVEngineOffTD[playerid], 4.000000, 5.000000);
	PlayerTextDrawSetOutline(playerid, MVEngineOffTD[playerid], 1);
	PlayerTextDrawSetShadow(playerid, MVEngineOffTD[playerid], 0);
	PlayerTextDrawAlignment(playerid, MVEngineOffTD[playerid], 1);
	PlayerTextDrawColor(playerid, MVEngineOffTD[playerid], -1962934017);
	PlayerTextDrawBackgroundColor(playerid, MVEngineOffTD[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MVEngineOffTD[playerid], 50);
	PlayerTextDrawUseBox(playerid, MVEngineOffTD[playerid], 1);
	PlayerTextDrawSetProportional(playerid, MVEngineOffTD[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MVEngineOffTD[playerid], 0);

	MVkompasTD[playerid] = CreatePlayerTextDraw(playerid, 508.000000, 386.000000, "NNE");
	PlayerTextDrawFont(playerid, MVkompasTD[playerid], 1);
	PlayerTextDrawLetterSize(playerid, MVkompasTD[playerid], 0.129167, 0.850000);
	PlayerTextDrawTextSize(playerid, MVkompasTD[playerid], 582.500000, 17.000000);
	PlayerTextDrawSetOutline(playerid, MVkompasTD[playerid], 0);
	PlayerTextDrawSetShadow(playerid, MVkompasTD[playerid], 0);
	PlayerTextDrawAlignment(playerid, MVkompasTD[playerid], 2);
	PlayerTextDrawColor(playerid, MVkompasTD[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, MVkompasTD[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MVkompasTD[playerid], 50);
	PlayerTextDrawUseBox(playerid, MVkompasTD[playerid], 0);
	PlayerTextDrawSetProportional(playerid, MVkompasTD[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MVkompasTD[playerid], 0);

	MVlockTD[playerid] = CreatePlayerTextDraw(playerid, 477.000000, 386.000000, "UNLOCKED");
	PlayerTextDrawFont(playerid, MVlockTD[playerid], 1);
	PlayerTextDrawLetterSize(playerid, MVlockTD[playerid], 0.129167, 0.850000);
	PlayerTextDrawTextSize(playerid, MVlockTD[playerid], 582.500000, 32.000000);
	PlayerTextDrawSetOutline(playerid, MVlockTD[playerid], 0);
	PlayerTextDrawSetShadow(playerid, MVlockTD[playerid], 0);
	PlayerTextDrawAlignment(playerid, MVlockTD[playerid], 2);
	PlayerTextDrawColor(playerid, MVlockTD[playerid], 9109759);
	PlayerTextDrawBackgroundColor(playerid, MVlockTD[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MVlockTD[playerid], 50);
	PlayerTextDrawUseBox(playerid, MVlockTD[playerid], 0);
	PlayerTextDrawSetProportional(playerid, MVlockTD[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MVlockTD[playerid], 0);

	MVnameTD[playerid] = CreatePlayerTextDraw(playerid, 476.000000, 371.000000, "POLICE CAR (LS)");
	PlayerTextDrawFont(playerid, MVnameTD[playerid], 1);
	PlayerTextDrawLetterSize(playerid, MVnameTD[playerid], 0.170833, 1.200001);
	PlayerTextDrawTextSize(playerid, MVnameTD[playerid], 400.000000, 82.000000);
	PlayerTextDrawSetOutline(playerid, MVnameTD[playerid], 0);
	PlayerTextDrawSetShadow(playerid, MVnameTD[playerid], 0);
	PlayerTextDrawAlignment(playerid, MVnameTD[playerid], 2);
	PlayerTextDrawColor(playerid, MVnameTD[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, MVnameTD[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MVnameTD[playerid], 50);
	PlayerTextDrawUseBox(playerid, MVnameTD[playerid], 0);
	PlayerTextDrawSetProportional(playerid, MVnameTD[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MVnameTD[playerid], 0);

	MVspeedTD[playerid] = CreatePlayerTextDraw(playerid, 421.000000, 375.000000, "0");
	PlayerTextDrawFont(playerid, MVspeedTD[playerid], 1);
	PlayerTextDrawLetterSize(playerid, MVspeedTD[playerid], 0.170833, 1.200001);
	PlayerTextDrawTextSize(playerid, MVspeedTD[playerid], 400.000000, 18.000000);
	PlayerTextDrawSetOutline(playerid, MVspeedTD[playerid], 0);
	PlayerTextDrawSetShadow(playerid, MVspeedTD[playerid], 0);
	PlayerTextDrawAlignment(playerid, MVspeedTD[playerid], 2);
	PlayerTextDrawColor(playerid, MVspeedTD[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, MVspeedTD[playerid], 255);
	PlayerTextDrawBoxColor(playerid, MVspeedTD[playerid], 50);
	PlayerTextDrawUseBox(playerid, MVspeedTD[playerid], 0);
	PlayerTextDrawSetProportional(playerid, MVspeedTD[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, MVspeedTD[playerid], 0);
	//TD ONPLAYERCONNECT
	R22TDON[playerid][0] = CreatePlayerTextDraw(playerid, -3.000000, -3.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, R22TDON[playerid][0], 4);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][0], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][0], 197.000000, 458.500000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][0], 1);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][0], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][0], 1);
	PlayerTextDrawColor(playerid, R22TDON[playerid][0], 183);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][0], 255);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][0], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][0], 1);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][0], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][0], 0);

	R22TDON[playerid][1] = CreatePlayerTextDraw(playerid, 83.000000, 54.000000, "ARCHANTUM");
	PlayerTextDrawFont(playerid, R22TDON[playerid][1], 2);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][1], 0.441666, 2.099999);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][1], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][1], 1);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][1], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][1], 2);
	PlayerTextDrawColor(playerid, R22TDON[playerid][1], -1);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][1], -16776961);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][1], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][1], 0);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][1], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][1], 0);

	R22TDON[playerid][2] = CreatePlayerTextDraw(playerid, 83.000000, 30.000000, "WELCOME");
	PlayerTextDrawFont(playerid, R22TDON[playerid][2], 2);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][2], 0.625000, 2.449999);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][2], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][2], 1);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][2], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][2], 2);
	PlayerTextDrawColor(playerid, R22TDON[playerid][2], 65535);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][2], -1);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][2], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][2], 0);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][2], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][2], 0);

	R22TDON[playerid][3] = CreatePlayerTextDraw(playerid, 84.000000, 73.000000, "ROLEPLAY");
	PlayerTextDrawFont(playerid, R22TDON[playerid][3], 2);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][3], 0.441666, 2.099999);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][3], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][3], 1);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][3], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][3], 2);
	PlayerTextDrawColor(playerid, R22TDON[playerid][3], -16776961);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][3], -1);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][3], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][3], 0);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][3], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][3], 0);

	R22TDON[playerid][4] = CreatePlayerTextDraw(playerid, 28.000000, 161.000000, "UCP Name :");
	PlayerTextDrawFont(playerid, R22TDON[playerid][4], 2);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][4], 0.191667, 1.650000);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][4], 395.500000, 162.000000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][4], 0);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][4], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][4], 2);
	PlayerTextDrawColor(playerid, R22TDON[playerid][4], -1);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][4], 255);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][4], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][4], 0);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][4], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][4], 0);

	R22TDON[playerid][5] = CreatePlayerTextDraw(playerid, 92.000000, 161.000000, "Rulayyyyyyyyyyy");
	PlayerTextDrawFont(playerid, R22TDON[playerid][5], 2);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][5], 0.191667, 1.650000);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][5], 395.500000, 162.000000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][5], 0);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][5], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][5], 2);
	PlayerTextDrawColor(playerid, R22TDON[playerid][5], -1);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][5], 255);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][5], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][5], 0);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][5], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][5], 0);

	R22TDON[playerid][6] = CreatePlayerTextDraw(playerid, 43.000000, 183.000000, "ACCOUNT CREATED :");
	PlayerTextDrawFont(playerid, R22TDON[playerid][6], 2);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][6], 0.191667, 1.650000);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][6], 395.500000, 162.000000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][6], 0);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][6], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][6], 2);
	PlayerTextDrawColor(playerid, R22TDON[playerid][6], -1);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][6], 255);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][6], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][6], 0);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][6], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][6], 0);

	R22TDON[playerid][7] = CreatePlayerTextDraw(playerid, 106.000000, 183.000000, "31/12/2222");
	PlayerTextDrawFont(playerid, R22TDON[playerid][7], 2);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][7], 0.191667, 1.650000);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][7], 395.500000, 162.000000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][7], 0);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][7], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][7], 2);
	PlayerTextDrawColor(playerid, R22TDON[playerid][7], -1);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][7], 255);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][7], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][7], 0);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][7], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][7], 0);

	R22TDON[playerid][8] = CreatePlayerTextDraw(playerid, 31.000000, 205.000000, "LAST LOGIN :");
	PlayerTextDrawFont(playerid, R22TDON[playerid][8], 2);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][8], 0.191667, 1.650000);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][8], 395.500000, 162.000000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][8], 0);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][8], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][8], 2);
	PlayerTextDrawColor(playerid, R22TDON[playerid][8], -1);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][8], 255);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][8], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][8], 0);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][8], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][8], 0);

	R22TDON[playerid][9] = CreatePlayerTextDraw(playerid, 86.000000, 205.000000, "31/12/2222");
	PlayerTextDrawFont(playerid, R22TDON[playerid][9], 2);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][9], 0.191667, 1.650000);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][9], 395.500000, 162.000000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][9], 0);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][9], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][9], 2);
	PlayerTextDrawColor(playerid, R22TDON[playerid][9], -1);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][9], 255);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][9], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][9], 0);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][9], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][9], 0);

	R22TDON[playerid][10] = CreatePlayerTextDraw(playerid, 0.000000, 124.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, R22TDON[playerid][10], 4);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][10], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][10], 194.000000, 0.500000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][10], 1);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][10], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][10], 1);
	PlayerTextDrawColor(playerid, R22TDON[playerid][10], -1);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][10], 255);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][10], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][10], 1);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][10], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][10], 0);

	R22TDON[playerid][11] = CreatePlayerTextDraw(playerid, 0.000000, 264.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, R22TDON[playerid][11], 4);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][11], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][11], 194.000000, 0.500000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][11], 1);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][11], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][11], 1);
	PlayerTextDrawColor(playerid, R22TDON[playerid][11], -1);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][11], 255);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][11], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][11], 1);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][11], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][11], 0);

	R22TDON[playerid][12] = CreatePlayerTextDraw(playerid, 14.000000, 268.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, R22TDON[playerid][12], 4);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][12], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][12], 155.500000, 60.000000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][12], 1);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][12], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][12], 1);
	PlayerTextDrawColor(playerid, R22TDON[playerid][12], 1296911721);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][12], 255);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][12], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][12], 1);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][12], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][12], 0);

	R22TDON[playerid][13] = CreatePlayerTextDraw(playerid, 26.000000, 275.000000, "SELAMAT DATANG DI ARCHANTUM ROLEPLAY,SILAHKAN KALIAN BEROLEPLAY SEKREATIF MUNGKIN.");
	PlayerTextDrawFont(playerid, R22TDON[playerid][13], 1);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][13], 0.170833, 1.650000);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][13], 154.500000, 412.500000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][13], 0);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][13], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][13], 1);
	PlayerTextDrawColor(playerid, R22TDON[playerid][13], -1);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][13], 255);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][13], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][13], 0);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][13], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][13], 0);

	R22TDON[playerid][14] = CreatePlayerTextDraw(playerid, 121.000000, 356.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, R22TDON[playerid][14], 4);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][14], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][14], 48.000000, 27.500000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][14], 1);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][14], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][14], 1);
	PlayerTextDrawColor(playerid, R22TDON[playerid][14], 16777215);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][14], 255);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][14], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][14], 1);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][14], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][14], 1);

	R22TDON[playerid][15] = CreatePlayerTextDraw(playerid, 146.000000, 362.000000, "LOGIN ->");
	PlayerTextDrawFont(playerid, R22TDON[playerid][15], 2);
	PlayerTextDrawLetterSize(playerid, R22TDON[playerid][15], 0.220833, 1.600000);
	PlayerTextDrawTextSize(playerid, R22TDON[playerid][15], 405.500000, 95.500000);
	PlayerTextDrawSetOutline(playerid, R22TDON[playerid][15], 1);
	PlayerTextDrawSetShadow(playerid, R22TDON[playerid][15], 0);
	PlayerTextDrawAlignment(playerid, R22TDON[playerid][15], 2);
	PlayerTextDrawColor(playerid, R22TDON[playerid][15], -1);
	PlayerTextDrawBackgroundColor(playerid, R22TDON[playerid][15], 255);
	PlayerTextDrawBoxColor(playerid, R22TDON[playerid][15], 50);
	PlayerTextDrawUseBox(playerid, R22TDON[playerid][15], 0);
	PlayerTextDrawSetProportional(playerid, R22TDON[playerid][15], 1);
	PlayerTextDrawSetSelectable(playerid, R22TDON[playerid][15], 0);
	//TEXTDRAW MODERN
	darah[playerid] = CreatePlayerTextDraw(playerid, 9.000000, 428.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, darah[playerid], 4);
	PlayerTextDrawLetterSize(playerid, darah[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, darah[playerid], 37.000000, 17.500000);
	PlayerTextDrawSetOutline(playerid, darah[playerid], 1);
	PlayerTextDrawSetShadow(playerid, darah[playerid], 0);
	PlayerTextDrawAlignment(playerid, darah[playerid], 1);
	PlayerTextDrawColor(playerid, darah[playerid], 16711935);
	PlayerTextDrawBackgroundColor(playerid, darah[playerid], 255);
	PlayerTextDrawBoxColor(playerid, darah[playerid], 50);
	PlayerTextDrawUseBox(playerid, darah[playerid], 1);
	PlayerTextDrawSetProportional(playerid, darah[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, darah[playerid], 0);

	vest[playerid] = CreatePlayerTextDraw(playerid, 48.000000, 429.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, vest[playerid], 4);
	PlayerTextDrawLetterSize(playerid, vest[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, vest[playerid], 36.500000, 16.500000);
	PlayerTextDrawSetOutline(playerid, vest[playerid], 1);
	PlayerTextDrawSetShadow(playerid, vest[playerid], 0);
	PlayerTextDrawAlignment(playerid, vest[playerid], 1);
	PlayerTextDrawColor(playerid, vest[playerid], 255);
	PlayerTextDrawBackgroundColor(playerid, vest[playerid], 255);
	PlayerTextDrawBoxColor(playerid, vest[playerid], 50);
	PlayerTextDrawUseBox(playerid, vest[playerid], 1);
	PlayerTextDrawSetProportional(playerid, vest[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, vest[playerid], 0);

	lapar_stats[playerid] = CreatePlayerTextDraw(playerid, 87.000000, 446.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, lapar_stats[playerid], 4);
	PlayerTextDrawLetterSize(playerid, lapar_stats[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, lapar_stats[playerid], 17.500000, -17.000000);
	PlayerTextDrawSetOutline(playerid, lapar_stats[playerid], 1);
	PlayerTextDrawSetShadow(playerid, lapar_stats[playerid], 0);
	PlayerTextDrawAlignment(playerid, lapar_stats[playerid], 1);
	PlayerTextDrawColor(playerid, lapar_stats[playerid], -764862721);
	PlayerTextDrawBackgroundColor(playerid, lapar_stats[playerid], 255);
	PlayerTextDrawBoxColor(playerid, lapar_stats[playerid], 50);
	PlayerTextDrawUseBox(playerid, lapar_stats[playerid], 1);
	PlayerTextDrawSetProportional(playerid, lapar_stats[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, lapar_stats[playerid], 0);

	haus_stats[playerid] = CreatePlayerTextDraw(playerid, 108.000000, 446.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, haus_stats[playerid], 4);
	PlayerTextDrawLetterSize(playerid, haus_stats[playerid], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, haus_stats[playerid], 16.000000, -17.500000);
	PlayerTextDrawSetOutline(playerid, haus_stats[playerid], 1);
	PlayerTextDrawSetShadow(playerid, haus_stats[playerid], 0);
	PlayerTextDrawAlignment(playerid, haus_stats[playerid], 1);
	PlayerTextDrawColor(playerid, haus_stats[playerid], 65535);
	PlayerTextDrawBackgroundColor(playerid, haus_stats[playerid], 255);
	PlayerTextDrawBoxColor(playerid, haus_stats[playerid], 50);
	PlayerTextDrawUseBox(playerid, haus_stats[playerid], 1);
	PlayerTextDrawSetProportional(playerid, haus_stats[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, haus_stats[playerid], 0);

	TdByRulay[playerid][0] = CreatePlayerTextDraw(playerid, 9.000000, 428.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][0], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][0], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][0], 37.500000, 1.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][0], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][0], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][0], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][0], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][0], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][0], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][0], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][0], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][0], 0);

	TdByRulay[playerid][1] = CreatePlayerTextDraw(playerid, 9.000000, 428.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][1], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][1], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][1], 0.500000, 17.500000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][1], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][1], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][1], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][1], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][1], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][1], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][1], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][1], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][1], 0);

	TdByRulay[playerid][2] = CreatePlayerTextDraw(playerid, 9.000000, 445.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][2], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][2], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][2], 37.000000, 1.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][2], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][2], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][2], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][2], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][2], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][2], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][2], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][2], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][2], 0);

	TdByRulay[playerid][3] = CreatePlayerTextDraw(playerid, 46.000000, 429.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][3], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][3], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][3], 0.500000, 17.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][3], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][3], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][3], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][3], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][3], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][3], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][3], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][3], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][3], 0);

	TdByRulay[playerid][4] = CreatePlayerTextDraw(playerid, 48.000000, 429.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][4], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][4], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][4], 0.500000, 17.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][4], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][4], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][4], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][4], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][4], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][4], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][4], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][4], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][4], 0);

	TdByRulay[playerid][5] = CreatePlayerTextDraw(playerid, 48.000000, 445.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][5], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][5], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][5], 37.000000, 1.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][5], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][5], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][5], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][5], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][5], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][5], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][5], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][5], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][5], 0);

	TdByRulay[playerid][6] = CreatePlayerTextDraw(playerid, 48.000000, 428.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][6], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][6], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][6], 37.500000, 1.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][6], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][6], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][6], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][6], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][6], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][6], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][6], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][6], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][6], 0);

	TdByRulay[playerid][7] = CreatePlayerTextDraw(playerid, 85.000000, 429.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][7], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][7], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][7], 0.500000, 17.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][7], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][7], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][7], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][7], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][7], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][7], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][7], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][7], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][7], 0);

	TdByRulay[playerid][8] = CreatePlayerTextDraw(playerid, 87.000000, 429.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][8], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][8], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][8], 0.500000, 17.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][8], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][8], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][8], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][8], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][8], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][8], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][8], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][8], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][8], 0);

	TdByRulay[playerid][9] = CreatePlayerTextDraw(playerid, 87.000000, 428.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][9], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][9], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][9], 17.500000, 1.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][9], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][9], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][9], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][9], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][9], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][9], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][9], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][9], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][9], 0);

	TdByRulay[playerid][10] = CreatePlayerTextDraw(playerid, 87.000000, 445.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][10], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][10], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][10], 17.000000, 1.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][10], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][10], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][10], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][10], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][10], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][10], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][10], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][10], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][10], 0);

	TdByRulay[playerid][11] = CreatePlayerTextDraw(playerid, 104.000000, 429.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][11], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][11], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][11], 0.500000, 17.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][11], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][11], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][11], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][11], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][11], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][11], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][11], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][11], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][11], 0);

	TdByRulay[playerid][12] = CreatePlayerTextDraw(playerid, 107.000000, 429.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][12], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][12], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][12], 0.500000, 17.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][12], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][12], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][12], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][12], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][12], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][12], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][12], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][12], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][12], 0);

	TdByRulay[playerid][13] = CreatePlayerTextDraw(playerid, 107.000000, 428.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][13], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][13], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][13], 17.500000, 1.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][13], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][13], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][13], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][13], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][13], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][13], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][13], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][13], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][13], 0);

	TdByRulay[playerid][14] = CreatePlayerTextDraw(playerid, 107.000000, 445.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][14], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][14], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][14], 17.000000, 1.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][14], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][14], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][14], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][14], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][14], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][14], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][14], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][14], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][14], 0);

	TdByRulay[playerid][15] = CreatePlayerTextDraw(playerid, 124.000000, 429.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][15], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][15], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][15], 0.500000, 17.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][15], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][15], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][15], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][15], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][15], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][15], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][15], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][15], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][15], 0);

	TdByRulay[playerid][16] = CreatePlayerTextDraw(playerid, 125.500000, 431.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][16], 5);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][16], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][16], -21.000000, 11.500000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][16], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][16], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][16], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][16], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][16], 0);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][16], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][16], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][16], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][16], 0);
	PlayerTextDrawSetPreviewModel(playerid, TdByRulay[playerid][16], 19835);
	PlayerTextDrawSetPreviewRot(playerid, TdByRulay[playerid][16], -10.000000, 0.000000, -34.000000, 1.099997);
	PlayerTextDrawSetPreviewVehCol(playerid, TdByRulay[playerid][16], 0, 0);

	TdByRulay[playerid][17] = CreatePlayerTextDraw(playerid, 105.500000, 431.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][17], 5);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][17], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][17], -21.000000, 11.500000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][17], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][17], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][17], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][17], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][17], 0);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][17], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][17], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][17], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][17], 0);
	PlayerTextDrawSetPreviewModel(playerid, TdByRulay[playerid][17], 2703);
	PlayerTextDrawSetPreviewRot(playerid, TdByRulay[playerid][17], -81.000000, 0.000000, -34.000000, 1.099997);
	PlayerTextDrawSetPreviewVehCol(playerid, TdByRulay[playerid][17], 0, 0);

	TdByRulay[playerid][18] = CreatePlayerTextDraw(playerid, 62.500000, 424.000000, "HUD:radar_tshirt");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][18], 5);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][18], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][18], -22.500000, 19.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][18], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][18], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][18], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][18], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][18], 0);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][18], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][18], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][18], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][18], 0);
	PlayerTextDrawSetPreviewModel(playerid, TdByRulay[playerid][18], 373);
	PlayerTextDrawSetPreviewRot(playerid, TdByRulay[playerid][18], -51.000000, 0.000000, -58.000000, 1.719998);
	PlayerTextDrawSetPreviewVehCol(playerid, TdByRulay[playerid][18], 0, 0);

	TdByRulay[playerid][19] = CreatePlayerTextDraw(playerid, 19.500000, 431.000000, "HUD:radar_girlfriend");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][19], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][19], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][19], -8.000000, 10.500000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][19], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][19], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][19], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][19], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][19], 0);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][19], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][19], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][19], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][19], 0);

	bensin_stats[playerid] = CreatePlayerTextDraw(playerid, 130.000000, 401.000000, "100");
	PlayerTextDrawFont(playerid, bensin_stats[playerid], 1);
	PlayerTextDrawLetterSize(playerid, bensin_stats[playerid], 0.237498, 1.500000);
	PlayerTextDrawTextSize(playerid, bensin_stats[playerid], 407.500000, 59.500000);
	PlayerTextDrawSetOutline(playerid, bensin_stats[playerid], 0);
	PlayerTextDrawSetShadow(playerid, bensin_stats[playerid], 0);
	PlayerTextDrawAlignment(playerid, bensin_stats[playerid], 2);
	PlayerTextDrawColor(playerid, bensin_stats[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, bensin_stats[playerid], 255);
	PlayerTextDrawBoxColor(playerid, bensin_stats[playerid], 50);
	PlayerTextDrawUseBox(playerid, bensin_stats[playerid], 0);
	PlayerTextDrawSetProportional(playerid, bensin_stats[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, bensin_stats[playerid], 0);

	km_stats[playerid] = CreatePlayerTextDraw(playerid, 173.000000, 401.000000, "1000");
	PlayerTextDrawFont(playerid, km_stats[playerid], 1);
	PlayerTextDrawLetterSize(playerid, km_stats[playerid], 0.237498, 1.500000);
	PlayerTextDrawTextSize(playerid, km_stats[playerid], 407.500000, 59.500000);
	PlayerTextDrawSetOutline(playerid, km_stats[playerid], 0);
	PlayerTextDrawSetShadow(playerid, km_stats[playerid], 0);
	PlayerTextDrawAlignment(playerid, km_stats[playerid], 2);
	PlayerTextDrawColor(playerid, km_stats[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, km_stats[playerid], 255);
	PlayerTextDrawBoxColor(playerid, km_stats[playerid], 50);
	PlayerTextDrawUseBox(playerid, km_stats[playerid], 0);
	PlayerTextDrawSetProportional(playerid, km_stats[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, km_stats[playerid], 0);

	TdByRulay[playerid][20] = CreatePlayerTextDraw(playerid, 147.000000, 401.000000, "FUEL");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][20], 1);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][20], 0.237498, 1.500000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][20], 407.500000, 59.500000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][20], 0);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][20], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][20], 2);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][20], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][20], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][20], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][20], 0);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][20], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][20], 0);

	TdByRulay[playerid][21] = CreatePlayerTextDraw(playerid, 160.000000, 403.000000, "ld_bum:blkdot");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][21], 4);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][21], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][21], 1.000000, 11.000000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][21], 1);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][21], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][21], 1);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][21], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][21], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][21], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][21], 1);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][21], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][21], 0);

	TdByRulay[playerid][22] = CreatePlayerTextDraw(playerid, 194.000000, 401.000000, "KMH");
	PlayerTextDrawFont(playerid, TdByRulay[playerid][22], 1);
	PlayerTextDrawLetterSize(playerid, TdByRulay[playerid][22], 0.237498, 1.500000);
	PlayerTextDrawTextSize(playerid, TdByRulay[playerid][22], 407.500000, 59.500000);
	PlayerTextDrawSetOutline(playerid, TdByRulay[playerid][22], 0);
	PlayerTextDrawSetShadow(playerid, TdByRulay[playerid][22], 0);
	PlayerTextDrawAlignment(playerid, TdByRulay[playerid][22], 2);
	PlayerTextDrawColor(playerid, TdByRulay[playerid][22], -1);
	PlayerTextDrawBackgroundColor(playerid, TdByRulay[playerid][22], 255);
	PlayerTextDrawBoxColor(playerid, TdByRulay[playerid][22], 50);
	PlayerTextDrawUseBox(playerid, TdByRulay[playerid][22], 0);
	PlayerTextDrawSetProportional(playerid, TdByRulay[playerid][22], 1);
	PlayerTextDrawSetSelectable(playerid, TdByRulay[playerid][22], 0);
	//Info textdraw
	InfoTD[playerid] = CreatePlayerTextDraw(playerid, 148.888, 361.385, "WELCOME");
 	PlayerTextDrawLetterSize(playerid, InfoTD[playerid], 0.326, 1.654);
	PlayerTextDrawAlignment(playerid, InfoTD[playerid], 1);
	PlayerTextDrawColor(playerid, InfoTD[playerid], -1);
	PlayerTextDrawSetOutline(playerid, InfoTD[playerid], -1);
	PlayerTextDrawBackgroundColor(playerid, InfoTD[playerid], 0x000000FF);
	PlayerTextDrawFont(playerid, InfoTD[playerid], 1);
	PlayerTextDrawSetProportional(playerid, InfoTD[playerid], 1);
	
	ActiveTD[playerid] = CreatePlayerTextDraw(playerid, 274.000000, 176.583435, "LODING...");
	PlayerTextDrawLetterSize(playerid, ActiveTD[playerid], 0.374000, 1.349166);
	PlayerTextDrawAlignment(playerid, ActiveTD[playerid], 1);
	PlayerTextDrawColor(playerid, ActiveTD[playerid], -1);
	PlayerTextDrawSetShadow(playerid, ActiveTD[playerid], 0);
	PlayerTextDrawSetOutline(playerid, ActiveTD[playerid], 1);
	PlayerTextDrawBackgroundColor(playerid, ActiveTD[playerid], 255);
	PlayerTextDrawFont(playerid, ActiveTD[playerid], 1);
	PlayerTextDrawSetProportional(playerid, ActiveTD[playerid], 1);
	PlayerTextDrawSetShadow(playerid, ActiveTD[playerid], 0);
	
	//HBE Textdraw Modern
	DPname[playerid] = CreatePlayerTextDraw(playerid, 537.000000, 367.333251, "Pateeer");
	PlayerTextDrawLetterSize(playerid, DPname[playerid], 0.328999, 1.179998);
	PlayerTextDrawAlignment(playerid, DPname[playerid], 1);
	PlayerTextDrawColor(playerid, DPname[playerid], -1);
	PlayerTextDrawSetShadow(playerid, DPname[playerid], 0);
	PlayerTextDrawSetOutline(playerid, DPname[playerid], 1);
	PlayerTextDrawBackgroundColor(playerid, DPname[playerid], 255);
	PlayerTextDrawFont(playerid, DPname[playerid], 0);
	PlayerTextDrawSetProportional(playerid, DPname[playerid], 1);
	PlayerTextDrawSetShadow(playerid, DPname[playerid], 0);

	DPmoney[playerid] = CreatePlayerTextDraw(playerid, 535.000000, 381.916473, "$50.000");
	PlayerTextDrawLetterSize(playerid, DPmoney[playerid], 0.231499, 1.034165);
	PlayerTextDrawAlignment(playerid, DPmoney[playerid], 1);
	PlayerTextDrawColor(playerid, DPmoney[playerid], 16711935);
	PlayerTextDrawSetShadow(playerid, DPmoney[playerid], 0);
	PlayerTextDrawSetOutline(playerid, DPmoney[playerid], 1);
	PlayerTextDrawBackgroundColor(playerid, DPmoney[playerid], 255);
	PlayerTextDrawFont(playerid, DPmoney[playerid], 1);
	PlayerTextDrawSetProportional(playerid, DPmoney[playerid], 1);
	PlayerTextDrawSetShadow(playerid, DPmoney[playerid], 0);

	DPcoin[playerid] = CreatePlayerTextDraw(playerid, 535.500000, 392.999877, "5000_Coin");
	PlayerTextDrawLetterSize(playerid, DPcoin[playerid], 0.246000, 0.952498);
	PlayerTextDrawAlignment(playerid, DPcoin[playerid], 1);
	PlayerTextDrawColor(playerid, DPcoin[playerid], -65281);
	PlayerTextDrawSetShadow(playerid, DPcoin[playerid], 0);
	PlayerTextDrawSetOutline(playerid, DPcoin[playerid], 1);
	PlayerTextDrawBackgroundColor(playerid, DPcoin[playerid], 255);
	PlayerTextDrawFont(playerid, DPcoin[playerid], 1);
	PlayerTextDrawSetProportional(playerid, DPcoin[playerid], 1);
	PlayerTextDrawSetShadow(playerid, DPcoin[playerid], 0);

	/*TDEditor_PTD[playerid][3] = CreatePlayerTextDraw(playerid, 565.500000, 405.833404, "LD_SPAC:white");
	PlayerTextDrawLetterSize(playerid, TDEditor_PTD[playerid][3], 0.000000, 0.000000);
	PlayerTextDrawTextSize(playerid, TDEditor_PTD[playerid][3], 68.000000, 8.000000);
	PlayerTextDrawAlignment(playerid, TDEditor_PTD[playerid][3], 1);
	PlayerTextDrawColor(playerid, TDEditor_PTD[playerid][3], 16711935);
	PlayerTextDrawSetShadow(playerid, TDEditor_PTD[playerid][3], 0);
	PlayerTextDrawSetOutline(playerid, TDEditor_PTD[playerid][3], 0);
	PlayerTextDrawBackgroundColor(playerid, TDEditor_PTD[playerid][3], 255);
	PlayerTextDrawFont(playerid, TDEditor_PTD[playerid][3], 4);
	PlayerTextDrawSetProportional(playerid, TDEditor_PTD[playerid][3], 0);
	PlayerTextDrawSetShadow(playerid, TDEditor_PTD[playerid][3], 0);

	TDEditor_PTD[playerid][4] = CreatePlayerTextDraw(playerid, 565.500000, 420.416717, "LD_SPAC:white");
	PlayerTextDrawLetterSize(playerid, TDEditor_PTD[playerid][4], 0.000000, 0.000000);
	PlayerTextDrawTextSize(playerid, TDEditor_PTD[playerid][4], 68.000000, 8.000000);
	PlayerTextDrawAlignment(playerid, TDEditor_PTD[playerid][4], 1);
	PlayerTextDrawColor(playerid, TDEditor_PTD[playerid][4], 16711935);
	PlayerTextDrawSetShadow(playerid, TDEditor_PTD[playerid][4], 0);
	PlayerTextDrawSetOutline(playerid, TDEditor_PTD[playerid][4], 0);
	PlayerTextDrawBackgroundColor(playerid, TDEditor_PTD[playerid][4], 255);
	PlayerTextDrawFont(playerid, TDEditor_PTD[playerid][4], 4);
	PlayerTextDrawSetProportional(playerid, TDEditor_PTD[playerid][4], 0);
	PlayerTextDrawSetShadow(playerid, TDEditor_PTD[playerid][4], 0);

	TDEditor_PTD[playerid][5] = CreatePlayerTextDraw(playerid, 565.500000, 435.000091, "LD_SPAC:white");
	PlayerTextDrawLetterSize(playerid, TDEditor_PTD[playerid][5], 0.000000, 0.000000);
	PlayerTextDrawTextSize(playerid, TDEditor_PTD[playerid][5], 68.000000, 8.000000);
	PlayerTextDrawAlignment(playerid, TDEditor_PTD[playerid][5], 1);
	PlayerTextDrawColor(playerid, TDEditor_PTD[playerid][5], 16711935);
	PlayerTextDrawSetShadow(playerid, TDEditor_PTD[playerid][5], 0);
	PlayerTextDrawSetOutline(playerid, TDEditor_PTD[playerid][5], 0);
	PlayerTextDrawBackgroundColor(playerid, TDEditor_PTD[playerid][5], 255);
	PlayerTextDrawFont(playerid, TDEditor_PTD[playerid][5], 4);
	PlayerTextDrawSetProportional(playerid, TDEditor_PTD[playerid][5], 0);
	PlayerTextDrawSetShadow(playerid, TDEditor_PTD[playerid][5], 0);*/

	DPvehname[playerid] = CreatePlayerTextDraw(playerid, 431.000000, 367.333312, "Turismo");
	PlayerTextDrawLetterSize(playerid, DPvehname[playerid], 0.299499, 1.121665);
	PlayerTextDrawAlignment(playerid, DPvehname[playerid], 1);
	PlayerTextDrawColor(playerid, DPvehname[playerid], -1);
	PlayerTextDrawSetShadow(playerid, DPvehname[playerid], 0);
	PlayerTextDrawSetOutline(playerid, DPvehname[playerid], 1);
	PlayerTextDrawBackgroundColor(playerid, DPvehname[playerid], 255);
	PlayerTextDrawFont(playerid, DPvehname[playerid], 1);
	PlayerTextDrawSetProportional(playerid, DPvehname[playerid], 1);
	PlayerTextDrawSetShadow(playerid, DPvehname[playerid], 0);

	DPvehengine[playerid] = CreatePlayerTextDraw(playerid, 462.000000, 381.916778, "ON");
	PlayerTextDrawLetterSize(playerid, DPvehengine[playerid], 0.229000, 0.940832);
	PlayerTextDrawAlignment(playerid, DPvehengine[playerid], 1);
	PlayerTextDrawColor(playerid, DPvehengine[playerid], 16711935);
	PlayerTextDrawSetShadow(playerid, DPvehengine[playerid], 0);
	PlayerTextDrawSetOutline(playerid, DPvehengine[playerid], 1);
	PlayerTextDrawBackgroundColor(playerid, DPvehengine[playerid], 255);
	PlayerTextDrawFont(playerid, DPvehengine[playerid], 1);
	PlayerTextDrawSetProportional(playerid, DPvehengine[playerid], 1);
	PlayerTextDrawSetShadow(playerid, DPvehengine[playerid], 0);

	DPvehspeed[playerid] = CreatePlayerTextDraw(playerid, 460.000000, 391.833312, "120_Mph");
	PlayerTextDrawLetterSize(playerid, DPvehspeed[playerid], 0.266999, 0.946666);
	PlayerTextDrawAlignment(playerid, DPvehspeed[playerid], 1);
	PlayerTextDrawColor(playerid, DPvehspeed[playerid], -1);
	PlayerTextDrawSetShadow(playerid, DPvehspeed[playerid], 0);
	PlayerTextDrawSetOutline(playerid, DPvehspeed[playerid], 1);
	PlayerTextDrawBackgroundColor(playerid, DPvehspeed[playerid], 255);
	PlayerTextDrawFont(playerid, DPvehspeed[playerid], 1);
	PlayerTextDrawSetProportional(playerid, DPvehspeed[playerid], 1);
	PlayerTextDrawSetShadow(playerid, DPvehspeed[playerid], 0);

	DPvehfare[playerid] = TextDrawCreate(462.000000, 401.166687, "$500.000");
	TextDrawLetterSize(DPvehfare[playerid], 0.216000, 0.952498);
	TextDrawAlignment(DPvehfare[playerid], 1);
	TextDrawColor(DPvehfare[playerid], 16711935);
	TextDrawSetShadow(DPvehfare[playerid], 0);
	TextDrawSetOutline(DPvehfare[playerid], 1);
	TextDrawBackgroundColor(DPvehfare[playerid], 255);
	TextDrawFont(DPvehfare[playerid], 1);
	TextDrawSetProportional(DPvehfare[playerid], 1);
	TextDrawSetShadow(DPvehfare[playerid], 0);

	/*TDEditor_PTD[playerid][10] = CreatePlayerTextDraw(playerid, 459.000000, 415.749938, "LD_SPAC:white");
	PlayerTextDrawLetterSize(playerid, TDEditor_PTD[playerid][10], 0.000000, 0.000000);
	PlayerTextDrawTextSize(playerid, TDEditor_PTD[playerid][10], 61.000000, 9.000000);
	PlayerTextDrawAlignment(playerid, TDEditor_PTD[playerid][10], 1);
	PlayerTextDrawColor(playerid, TDEditor_PTD[playerid][10], 16711935);
	PlayerTextDrawSetShadow(playerid, TDEditor_PTD[playerid][10], 0);
	PlayerTextDrawSetOutline(playerid, TDEditor_PTD[playerid][10], 0);
	PlayerTextDrawBackgroundColor(playerid, TDEditor_PTD[playerid][10], 255);
	PlayerTextDrawFont(playerid, TDEditor_PTD[playerid][10], 4);
	PlayerTextDrawSetProportional(playerid, TDEditor_PTD[playerid][10], 0);
	PlayerTextDrawSetShadow(playerid, TDEditor_PTD[playerid][10], 0);

	TDEditor_PTD[playerid][11] = CreatePlayerTextDraw(playerid, 459.500000, 432.083221, "LD_SPAC:white");
	PlayerTextDrawLetterSize(playerid, TDEditor_PTD[playerid][11], 0.000000, 0.000000);
	PlayerTextDrawTextSize(playerid, TDEditor_PTD[playerid][11], 61.000000, 9.000000);
	PlayerTextDrawAlignment(playerid, TDEditor_PTD[playerid][11], 1);
	PlayerTextDrawColor(playerid, TDEditor_PTD[playerid][11], 16711935);
	PlayerTextDrawSetShadow(playerid, TDEditor_PTD[playerid][11], 0);
	PlayerTextDrawSetOutline(playerid, TDEditor_PTD[playerid][11], 0);
	PlayerTextDrawBackgroundColor(playerid, TDEditor_PTD[playerid][11], 255);
	PlayerTextDrawFont(playerid, TDEditor_PTD[playerid][11], 4);
	PlayerTextDrawSetProportional(playerid, TDEditor_PTD[playerid][11], 0);
	PlayerTextDrawSetShadow(playerid, TDEditor_PTD[playerid][11], 0);*/
	
	//HBE textdraw Simple
	SPvehname[playerid] = CreatePlayerTextDraw(playerid, 540.000000, 366.749908, "Turismo");
	PlayerTextDrawLetterSize(playerid, SPvehname[playerid], 0.319000, 1.022498);
	PlayerTextDrawAlignment(playerid, SPvehname[playerid], 1);
	PlayerTextDrawColor(playerid, SPvehname[playerid], -1);
	PlayerTextDrawSetShadow(playerid, SPvehname[playerid], 0);
	PlayerTextDrawSetOutline(playerid, SPvehname[playerid], 2);
	PlayerTextDrawBackgroundColor(playerid, SPvehname[playerid], 255);
	PlayerTextDrawFont(playerid, SPvehname[playerid], 1);
	PlayerTextDrawSetProportional(playerid, SPvehname[playerid], 1);
	PlayerTextDrawSetShadow(playerid, SPvehname[playerid], 0);

	SPvehspeed[playerid] = CreatePlayerTextDraw(playerid, 538.000000, 412.833160, "250_Mph");
	PlayerTextDrawLetterSize(playerid, SPvehspeed[playerid], 0.275498, 1.244166);
	PlayerTextDrawAlignment(playerid, SPvehspeed[playerid], 1);
	PlayerTextDrawColor(playerid, SPvehspeed[playerid], -1);
	PlayerTextDrawSetShadow(playerid, SPvehspeed[playerid], 0);
	PlayerTextDrawSetOutline(playerid, SPvehspeed[playerid], 2);
	PlayerTextDrawBackgroundColor(playerid, SPvehspeed[playerid], 255);
	PlayerTextDrawFont(playerid, SPvehspeed[playerid], 1);
	PlayerTextDrawSetProportional(playerid, SPvehspeed[playerid], 1);
	PlayerTextDrawSetShadow(playerid, SPvehspeed[playerid], 0);

	SPvehengine[playerid] = CreatePlayerTextDraw(playerid, 611.500000, 414.000152, "ON");
	PlayerTextDrawLetterSize(playerid, SPvehengine[playerid], 0.280999, 1.104166);
	PlayerTextDrawAlignment(playerid, SPvehengine[playerid], 1);
	PlayerTextDrawColor(playerid, SPvehengine[playerid], 16711935);
	PlayerTextDrawSetShadow(playerid, SPvehengine[playerid], 0);
	PlayerTextDrawSetOutline(playerid, SPvehengine[playerid], 2);
	PlayerTextDrawBackgroundColor(playerid, SPvehengine[playerid], 255);
	PlayerTextDrawFont(playerid, SPvehengine[playerid], 1);
	PlayerTextDrawSetProportional(playerid, SPvehengine[playerid], 1);
	PlayerTextDrawSetShadow(playerid, SPvehengine[playerid], 0);
}

CreateTextDraw()
{		
	//Fivem HBE new
	FivemHBEV2[0] = TextDrawCreate(15.000000, 428.000000, "ld_drv:blkdot");
	TextDrawFont(FivemHBEV2[0], 4);
	TextDrawLetterSize(FivemHBEV2[0], 0.600000, 2.000000);
	TextDrawTextSize(FivemHBEV2[0], 88.000000, 1.500000);
	TextDrawSetOutline(FivemHBEV2[0], 1);
	TextDrawSetShadow(FivemHBEV2[0], 0);
	TextDrawAlignment(FivemHBEV2[0], 1);
	TextDrawColor(FivemHBEV2[0], -1);
	TextDrawBackgroundColor(FivemHBEV2[0], 255);
	TextDrawBoxColor(FivemHBEV2[0], 50);
	TextDrawUseBox(FivemHBEV2[0], 1);
	TextDrawSetProportional(FivemHBEV2[0], 1);
	TextDrawSetSelectable(FivemHBEV2[0], 0);

	FivemHBEV2[1] = TextDrawCreate(15.000000, 443.000000, "ld_drv:blkdot");
	TextDrawFont(FivemHBEV2[1], 4);
	TextDrawLetterSize(FivemHBEV2[1], 0.600000, 2.000000);
	TextDrawTextSize(FivemHBEV2[1], 88.000000, 1.500000);
	TextDrawSetOutline(FivemHBEV2[1], 1);
	TextDrawSetShadow(FivemHBEV2[1], 0);
	TextDrawAlignment(FivemHBEV2[1], 1);
	TextDrawColor(FivemHBEV2[1], -1);
	TextDrawBackgroundColor(FivemHBEV2[1], 255);
	TextDrawBoxColor(FivemHBEV2[1], 50);
	TextDrawUseBox(FivemHBEV2[1], 1);
	TextDrawSetProportional(FivemHBEV2[1], 1);
	TextDrawSetSelectable(FivemHBEV2[1], 0);

	FivemHBEV2[2] = TextDrawCreate(15.000000, 443.000000, "ld_drv:blkdot");
	TextDrawFont(FivemHBEV2[2], 4);
	TextDrawLetterSize(FivemHBEV2[2], 0.600000, 2.000000);
	TextDrawTextSize(FivemHBEV2[2], 1.000000, -13.500000);
	TextDrawSetOutline(FivemHBEV2[2], 1);
	TextDrawSetShadow(FivemHBEV2[2], 0);
	TextDrawAlignment(FivemHBEV2[2], 1);
	TextDrawColor(FivemHBEV2[2], -1);
	TextDrawBackgroundColor(FivemHBEV2[2], 255);
	TextDrawBoxColor(FivemHBEV2[2], 50);
	TextDrawUseBox(FivemHBEV2[2], 1);
	TextDrawSetProportional(FivemHBEV2[2], 1);
	TextDrawSetSelectable(FivemHBEV2[2], 0);

	FivemHBEV2[3] = TextDrawCreate(102.000000, 443.000000, "ld_drv:blkdot");
	TextDrawFont(FivemHBEV2[3], 4);
	TextDrawLetterSize(FivemHBEV2[3], 0.600000, 2.000000);
	TextDrawTextSize(FivemHBEV2[3], 1.000000, -13.500000);
	TextDrawSetOutline(FivemHBEV2[3], 1);
	TextDrawSetShadow(FivemHBEV2[3], 0);
	TextDrawAlignment(FivemHBEV2[3], 1);
	TextDrawColor(FivemHBEV2[3], -1);
	TextDrawBackgroundColor(FivemHBEV2[3], 255);
	TextDrawBoxColor(FivemHBEV2[3], 50);
	TextDrawUseBox(FivemHBEV2[3], 1);
	TextDrawSetProportional(FivemHBEV2[3], 1);
	TextDrawSetSelectable(FivemHBEV2[3], 0);

	FivemHBEV2[4] = TextDrawCreate(58.000000, 443.000000, "ld_drv:blkdot");
	TextDrawFont(FivemHBEV2[4], 4);
	TextDrawLetterSize(FivemHBEV2[4], 0.600000, 2.000000);
	TextDrawTextSize(FivemHBEV2[4], 1.000000, -13.500000);
	TextDrawSetOutline(FivemHBEV2[4], 1);
	TextDrawSetShadow(FivemHBEV2[4], 0);
	TextDrawAlignment(FivemHBEV2[4], 1);
	TextDrawColor(FivemHBEV2[4], -1);
	TextDrawBackgroundColor(FivemHBEV2[4], 255);
	TextDrawBoxColor(FivemHBEV2[4], 50);
	TextDrawUseBox(FivemHBEV2[4], 1);
	TextDrawSetProportional(FivemHBEV2[4], 1);
	TextDrawSetSelectable(FivemHBEV2[4], 0);

	FivemHBEV2[5] = TextDrawCreate(104.000000, 428.000000, "ld_drv:blkdot");
	TextDrawFont(FivemHBEV2[5], 4);
	TextDrawLetterSize(FivemHBEV2[5], 0.600000, 2.000000);
	TextDrawTextSize(FivemHBEV2[5], 31.000000, 1.500000);
	TextDrawSetOutline(FivemHBEV2[5], 1);
	TextDrawSetShadow(FivemHBEV2[5], 0);
	TextDrawAlignment(FivemHBEV2[5], 1);
	TextDrawColor(FivemHBEV2[5], -1);
	TextDrawBackgroundColor(FivemHBEV2[5], 255);
	TextDrawBoxColor(FivemHBEV2[5], 50);
	TextDrawUseBox(FivemHBEV2[5], 1);
	TextDrawSetProportional(FivemHBEV2[5], 1);
	TextDrawSetSelectable(FivemHBEV2[5], 0);

	FivemHBEV2[6] = TextDrawCreate(104.000000, 443.000000, "ld_drv:blkdot");
	TextDrawFont(FivemHBEV2[6], 4);
	TextDrawLetterSize(FivemHBEV2[6], 0.600000, 2.000000);
	TextDrawTextSize(FivemHBEV2[6], 1.000000, -13.500000);
	TextDrawSetOutline(FivemHBEV2[6], 1);
	TextDrawSetShadow(FivemHBEV2[6], 0);
	TextDrawAlignment(FivemHBEV2[6], 1);
	TextDrawColor(FivemHBEV2[6], -1);
	TextDrawBackgroundColor(FivemHBEV2[6], 255);
	TextDrawBoxColor(FivemHBEV2[6], 50);
	TextDrawUseBox(FivemHBEV2[6], 1);
	TextDrawSetProportional(FivemHBEV2[6], 1);
	TextDrawSetSelectable(FivemHBEV2[6], 0);

	FivemHBEV2[7] = TextDrawCreate(119.000000, 443.000000, "ld_drv:blkdot");
	TextDrawFont(FivemHBEV2[7], 4);
	TextDrawLetterSize(FivemHBEV2[7], 0.600000, 2.000000);
	TextDrawTextSize(FivemHBEV2[7], 1.000000, -13.500000);
	TextDrawSetOutline(FivemHBEV2[7], 1);
	TextDrawSetShadow(FivemHBEV2[7], 0);
	TextDrawAlignment(FivemHBEV2[7], 1);
	TextDrawColor(FivemHBEV2[7], -1);
	TextDrawBackgroundColor(FivemHBEV2[7], 255);
	TextDrawBoxColor(FivemHBEV2[7], 50);
	TextDrawUseBox(FivemHBEV2[7], 1);
	TextDrawSetProportional(FivemHBEV2[7], 1);
	TextDrawSetSelectable(FivemHBEV2[7], 0);

	FivemHBEV2[8] = TextDrawCreate(134.000000, 443.000000, "ld_drv:blkdot");
	TextDrawFont(FivemHBEV2[8], 4);
	TextDrawLetterSize(FivemHBEV2[8], 0.600000, 2.000000);
	TextDrawTextSize(FivemHBEV2[8], 1.000000, -13.500000);
	TextDrawSetOutline(FivemHBEV2[8], 1);
	TextDrawSetShadow(FivemHBEV2[8], 0);
	TextDrawAlignment(FivemHBEV2[8], 1);
	TextDrawColor(FivemHBEV2[8], -1);
	TextDrawBackgroundColor(FivemHBEV2[8], 255);
	TextDrawBoxColor(FivemHBEV2[8], 50);
	TextDrawUseBox(FivemHBEV2[8], 1);
	TextDrawSetProportional(FivemHBEV2[8], 1);
	TextDrawSetSelectable(FivemHBEV2[8], 0);

	FivemHBEV2[9] = TextDrawCreate(104.000000, 443.000000, "ld_drv:blkdot");
	TextDrawFont(FivemHBEV2[9], 4);
	TextDrawLetterSize(FivemHBEV2[9], 0.600000, 2.000000);
	TextDrawTextSize(FivemHBEV2[9], 31.000000, 1.500000);
	TextDrawSetOutline(FivemHBEV2[9], 1);
	TextDrawSetShadow(FivemHBEV2[9], 0);
	TextDrawAlignment(FivemHBEV2[9], 1);
	TextDrawColor(FivemHBEV2[9], -1);
	TextDrawBackgroundColor(FivemHBEV2[9], 255);
	TextDrawBoxColor(FivemHBEV2[9], 50);
	TextDrawUseBox(FivemHBEV2[9], 1);
	TextDrawSetProportional(FivemHBEV2[9], 1);
	TextDrawSetSelectable(FivemHBEV2[9], 0);

	///new fivem speedometer vehicle
	FivemVehicle[0] = TextDrawCreate(156.000000, 408.000000, "FU");
	TextDrawFont(FivemVehicle[0], 1);
	TextDrawLetterSize(FivemVehicle[0], 0.154165, 0.800000);
	TextDrawTextSize(FivemVehicle[0], 400.000000, 17.000000);
	TextDrawSetOutline(FivemVehicle[0], 0);
	TextDrawSetShadow(FivemVehicle[0], 0);
	TextDrawAlignment(FivemVehicle[0], 1);
	TextDrawColor(FivemVehicle[0], -1);
	TextDrawBackgroundColor(FivemVehicle[0], 255);
	TextDrawBoxColor(FivemVehicle[0], 50);
	TextDrawUseBox(FivemVehicle[0], 0);
	TextDrawSetProportional(FivemVehicle[0], 1);
	TextDrawSetSelectable(FivemVehicle[0], 0);

	FivemVehicle[1] = TextDrawCreate(162.000000, 408.000000, "EL");
	TextDrawFont(FivemVehicle[1], 1);
	TextDrawLetterSize(FivemVehicle[1], 0.154165, 0.800000);
	TextDrawTextSize(FivemVehicle[1], 400.000000, 17.000000);
	TextDrawSetOutline(FivemVehicle[1], 0);
	TextDrawSetShadow(FivemVehicle[1], 0);
	TextDrawAlignment(FivemVehicle[1], 1);
	TextDrawColor(FivemVehicle[1], -1);
	TextDrawBackgroundColor(FivemVehicle[1], 255);
	TextDrawBoxColor(FivemVehicle[1], 50);
	TextDrawUseBox(FivemVehicle[1], 0);
	TextDrawSetProportional(FivemVehicle[1], 1);
	TextDrawSetSelectable(FivemVehicle[1], 0);

	FivemVehicle[2] = TextDrawCreate(190.000000, 408.000000, "KM/H");
	TextDrawFont(FivemVehicle[2], 1);
	TextDrawLetterSize(FivemVehicle[2], 0.154165, 0.800000);
	TextDrawTextSize(FivemVehicle[2], 400.000000, 17.000000);
	TextDrawSetOutline(FivemVehicle[2], 0);
	TextDrawSetShadow(FivemVehicle[2], 0);
	TextDrawAlignment(FivemVehicle[2], 1);
	TextDrawColor(FivemVehicle[2], -1);
	TextDrawBackgroundColor(FivemVehicle[2], 255);
	TextDrawBoxColor(FivemVehicle[2], 50);
	TextDrawUseBox(FivemVehicle[2], 0);
	TextDrawSetProportional(FivemVehicle[2], 1);
	TextDrawSetSelectable(FivemVehicle[2], 0);

	FVTimeStr = TextDrawCreate(140.000000, 389.000000, "18:20");
	TextDrawFont(FVTimeStr, 1);
	TextDrawLetterSize(FVTimeStr, 0.166666, 0.899999);
	TextDrawTextSize(FVTimeStr, 400.000000, 17.000000);
	TextDrawSetOutline(FVTimeStr, 0);
	TextDrawSetShadow(FVTimeStr, 0);
	TextDrawAlignment(FVTimeStr, 1);
	TextDrawColor(FVTimeStr, -1);
	TextDrawBackgroundColor(FVTimeStr, 255);
	TextDrawBoxColor(FVTimeStr, 50);
	TextDrawUseBox(FVTimeStr, 0);
	TextDrawSetProportional(FVTimeStr, 1);
	TextDrawSetSelectable(FVTimeStr, 0);

	//Top Ten
	TopTenList = TextDrawCreate(527.000000, 191.000000, "~y~Top ten players:~n~~w~- n/a");
	TextDrawBackgroundColor(TopTenList, 255);
	TextDrawFont(TopTenList, 1);
	TextDrawLetterSize(TopTenList, 0.189999, 1.100000);
	TextDrawColor(TopTenList, -1);
	TextDrawSetOutline(TopTenList, 1);
	TextDrawSetProportional(TopTenList, 1);

	//Blink Red Screen
	RedScreen = TextDrawCreate(317.000000, -400.000000, "OVERDOSIS");
	TextDrawFont(RedScreen, 1);
	TextDrawLetterSize(RedScreen, 200.258332, 100.750000);
	TextDrawTextSize(RedScreen, 1000.500000, 1000.500000);
	TextDrawSetOutline(RedScreen, 1);
	TextDrawSetShadow(RedScreen, 0);
	TextDrawAlignment(RedScreen, 2);
	TextDrawColor(RedScreen, 0xFF0000FF);
	TextDrawBackgroundColor(RedScreen, 255);
	TextDrawBoxColor(RedScreen, 0xFF0000FF);
	TextDrawUseBox(RedScreen, 1);

	// Overlay merah khusus sistem stres.
	StressRedScreen = TextDrawCreate(317.000000, -400.000000, "STRESS");
	TextDrawFont(StressRedScreen, 1);
	TextDrawLetterSize(StressRedScreen, 200.258332, 100.750000);
	TextDrawTextSize(StressRedScreen, 1000.500000, 1000.500000);
	TextDrawSetOutline(StressRedScreen, 1);
	TextDrawSetShadow(StressRedScreen, 0);
	TextDrawAlignment(StressRedScreen, 2);
	TextDrawColor(StressRedScreen, 0xFF000088);
	TextDrawBackgroundColor(StressRedScreen, 255);
	TextDrawBoxColor(StressRedScreen, 0xFF000088);
	TextDrawUseBox(StressRedScreen, 1);

	//Date and Time
	TextDate = TextDrawCreate(618.000000, 120.000000,"--");
	TextDrawBackgroundColor(TextDate, 255);
	TextDrawFont(TextDate, 1);
	TextDrawTextSize(TextDate, 735.500000, 610.000000);
	TextDrawLetterSize(TextDate, 0.199999, 1.250000);
	TextDrawSetOutline(TextDate, 1);
	TextDrawSetProportional(TextDate, 1);
	TextDrawAlignment(TextDate, 3);
	TextDrawSetShadow(TextDate, 1);
	TextDrawColor(TextDate,0xFFFFFFFF);

	TextTime = TextDrawCreate(600.000000, 150.000000,"--");
	TextDrawLetterSize(TextTime,0.270833, 1.150000);
	TextDrawFont(TextTime , 3);
	TextDrawTextSize(TextTime, 796.500000, 847.000000);
	TextDrawSetOutline(TextTime , 1);
	TextDrawAlignment(TextTime, 3);
    TextDrawSetProportional(TextTime , 1);
	TextDrawBackgroundColor(TextTime, 255);
	TextDrawSetShadow(TextTime, 1);
	TextDrawColor(TextTime,0xFFFFFFFF);
	
	//Server Name
	SOIRP_TXD = TextDrawCreate(25.777742, 421.119964, "~y~Relative ~w~Roleplay");
	TextDrawLetterSize(SOIRP_TXD, 0.269998, 1.405864);
	TextDrawAlignment(SOIRP_TXD, 1);
	TextDrawColor(SOIRP_TXD, 0xFF0000FF);
	TextDrawSetShadow(SOIRP_TXD, 0);
	TextDrawSetOutline(SOIRP_TXD, 1);
	TextDrawBackgroundColor(SOIRP_TXD, 0x000000FF);
	TextDrawFont(SOIRP_TXD, 1);
	TextDrawSetProportional(SOIRP_TXD, 1);
	
	//HBE textdraw Modern
	TDEditor_TD[0] = TextDrawCreate(531.000000, 365.583435, "LD_SPAC:white");
	TextDrawLetterSize(TDEditor_TD[0], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[0], 164.000000, 109.000000);
	TextDrawAlignment(TDEditor_TD[0], 1);
	TextDrawColor(TDEditor_TD[0], 120);
	TextDrawSetShadow(TDEditor_TD[0], 0);
	TextDrawSetOutline(TDEditor_TD[0], 0);
	TextDrawBackgroundColor(TDEditor_TD[0], 255);
	TextDrawFont(TDEditor_TD[0], 4);
	TextDrawSetProportional(TDEditor_TD[0], 0);
	TextDrawSetShadow(TDEditor_TD[0], 0);

	TDEditor_TD[1] = TextDrawCreate(533.000000, 367.916778, "LD_SPAC:white");
	TextDrawLetterSize(TDEditor_TD[1], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[1], 105.000000, 13.000000);
	TextDrawAlignment(TDEditor_TD[1], 1);
	TextDrawColor(TDEditor_TD[1], 16777215);
	TextDrawSetShadow(TDEditor_TD[1], 0);
	TextDrawSetOutline(TDEditor_TD[1], 0);
	TextDrawBackgroundColor(TDEditor_TD[1], 255);
	TextDrawFont(TDEditor_TD[1], 4);
	TextDrawSetProportional(TDEditor_TD[1], 0);
	TextDrawSetShadow(TDEditor_TD[1], 0);

	TDEditor_TD[2] = TextDrawCreate(543.500000, 399.416625, "");
	TextDrawLetterSize(TDEditor_TD[2], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[2], 15.000000, 20.000000);
	TextDrawAlignment(TDEditor_TD[2], 1);
	TextDrawColor(TDEditor_TD[2], -1);
	TextDrawSetShadow(TDEditor_TD[2], 0);
	TextDrawSetOutline(TDEditor_TD[2], 0);
	TextDrawBackgroundColor(TDEditor_TD[2], 0);
	TextDrawFont(TDEditor_TD[2], 5);
	TextDrawSetProportional(TDEditor_TD[2], 0);
	TextDrawSetShadow(TDEditor_TD[2], 0);
	TextDrawSetPreviewModel(TDEditor_TD[2], 2703);
	TextDrawSetPreviewRot(TDEditor_TD[2], 0.000000, 90.000000, 80.000000, 1.000000);

	TDEditor_TD[3] = TextDrawCreate(536.500000, 414.000030, "");
	TextDrawLetterSize(TDEditor_TD[3], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[3], 26.000000, 19.000000);
	TextDrawAlignment(TDEditor_TD[3], 1);
	TextDrawColor(TDEditor_TD[3], -1);
	TextDrawSetShadow(TDEditor_TD[3], 0);
	TextDrawSetOutline(TDEditor_TD[3], 0);
	TextDrawBackgroundColor(TDEditor_TD[3], 0);
	TextDrawFont(TDEditor_TD[3], 5);
	TextDrawSetProportional(TDEditor_TD[3], 0);
	TextDrawSetShadow(TDEditor_TD[3], 0);
	TextDrawSetPreviewModel(TDEditor_TD[3], 1546);
	TextDrawSetPreviewRot(TDEditor_TD[3], 0.000000, 0.000000, 200.000000, 1.000000);

	TDEditor_TD[4] = TextDrawCreate(543.000000, 428.000030, "");
	TextDrawLetterSize(TDEditor_TD[4], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[4], 17.000000, 17.000000);
	TextDrawAlignment(TDEditor_TD[4], 1);
	TextDrawColor(TDEditor_TD[4], -1);
	TextDrawSetShadow(TDEditor_TD[4], 0);
	TextDrawSetOutline(TDEditor_TD[4], 0);
	TextDrawBackgroundColor(TDEditor_TD[4], 0);
	TextDrawFont(TDEditor_TD[4], 5);
	TextDrawSetProportional(TDEditor_TD[4], 0);
	TextDrawSetShadow(TDEditor_TD[4], 0);
	TextDrawSetPreviewModel(TDEditor_TD[4], 2738);
	TextDrawSetPreviewRot(TDEditor_TD[4], 0.000000, 0.000000, 100.000000, 1.000000);

	TDEditor_TD[5] = TextDrawCreate(425.000000, 365.583557, "LD_SPAC:white");
	TextDrawLetterSize(TDEditor_TD[5], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[5], 102.000000, 92.000000);
	TextDrawAlignment(TDEditor_TD[5], 1);
	TextDrawColor(TDEditor_TD[5], 120);
	TextDrawSetShadow(TDEditor_TD[5], 0);
	TextDrawSetOutline(TDEditor_TD[5], 0);
	TextDrawBackgroundColor(TDEditor_TD[5], 255);
	TextDrawFont(TDEditor_TD[5], 4);
	TextDrawSetProportional(TDEditor_TD[5], 0);
	TextDrawSetShadow(TDEditor_TD[5], 0);

	TDEditor_TD[6] = TextDrawCreate(428.000000, 367.916717, "LD_SPAC:white");
	TextDrawLetterSize(TDEditor_TD[6], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[6], 97.000000, 11.000000);
	TextDrawAlignment(TDEditor_TD[6], 1);
	TextDrawColor(TDEditor_TD[6], 16777215);
	TextDrawSetShadow(TDEditor_TD[6], 0);
	TextDrawSetOutline(TDEditor_TD[6], 0);
	TextDrawBackgroundColor(TDEditor_TD[6], 255);
	TextDrawFont(TDEditor_TD[6], 4);
	TextDrawSetProportional(TDEditor_TD[6], 0);
	TextDrawSetShadow(TDEditor_TD[6], 0);

	TDEditor_TD[7] = TextDrawCreate(428.000000, 380.750030, "Engine:");
	TextDrawLetterSize(TDEditor_TD[7], 0.248998, 1.063333);
	TextDrawAlignment(TDEditor_TD[7], 1);
	TextDrawColor(TDEditor_TD[7], -1);
	TextDrawSetShadow(TDEditor_TD[7], 0);
	TextDrawSetOutline(TDEditor_TD[7], 1);
	TextDrawBackgroundColor(TDEditor_TD[7], 255);
	TextDrawFont(TDEditor_TD[7], 1);
	TextDrawSetProportional(TDEditor_TD[7], 1);
	TextDrawSetShadow(TDEditor_TD[7], 0);

	TDEditor_TD[8] = TextDrawCreate(428.000000, 389.499969, "Speed:");
	TextDrawLetterSize(TDEditor_TD[8], 0.266499, 1.191666);
	TextDrawAlignment(TDEditor_TD[8], 1);
	TextDrawColor(TDEditor_TD[8], -1);
	TextDrawSetShadow(TDEditor_TD[8], 0);
	TextDrawSetOutline(TDEditor_TD[8], 1);
	TextDrawBackgroundColor(TDEditor_TD[8], 255);
	TextDrawFont(TDEditor_TD[8], 1);
	TextDrawSetProportional(TDEditor_TD[8], 1);
	TextDrawSetShadow(TDEditor_TD[8], 0);

	TDEditor_TD[9] = TextDrawCreate(437.000000, 411.083343, "");
	TextDrawLetterSize(TDEditor_TD[9], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[9], 13.000000, 18.000000);
	TextDrawAlignment(TDEditor_TD[9], 1);
	TextDrawColor(TDEditor_TD[9], -1);
	TextDrawSetShadow(TDEditor_TD[9], 0);
	TextDrawSetOutline(TDEditor_TD[9], 0);
	TextDrawBackgroundColor(TDEditor_TD[9], 0);
	TextDrawFont(TDEditor_TD[9], 5);
	TextDrawSetProportional(TDEditor_TD[9], 0);
	TextDrawSetShadow(TDEditor_TD[9], 0);
	TextDrawSetPreviewModel(TDEditor_TD[9], 1240);
	TextDrawSetPreviewRot(TDEditor_TD[9], 0.000000, 0.000000, 0.000000, 1.000000);

	TDEditor_TD[10] = TextDrawCreate(434.500000, 425.666595, "");
	TextDrawLetterSize(TDEditor_TD[10], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[10], 20.000000, 21.000000);
	TextDrawAlignment(TDEditor_TD[10], 1);
	TextDrawColor(TDEditor_TD[10], -1);
	TextDrawSetShadow(TDEditor_TD[10], 0);
	TextDrawSetOutline(TDEditor_TD[10], 0);
	TextDrawBackgroundColor(TDEditor_TD[10], 0);
	TextDrawFont(TDEditor_TD[10], 5);
	TextDrawSetProportional(TDEditor_TD[10], 0);
	TextDrawSetShadow(TDEditor_TD[10], 0);
	TextDrawSetPreviewModel(TDEditor_TD[10], 1650);
	TextDrawSetPreviewRot(TDEditor_TD[10], 0.000000, 0.000000, 0.000000, 1.000000);
	
	TDEditor_TD[11] = TextDrawCreate(427.000000, 400.583374, "Fare:");
	TextDrawLetterSize(TDEditor_TD[11], 0.360498, 1.022500);
	TextDrawAlignment(TDEditor_TD[11], 1);
	TextDrawColor(TDEditor_TD[11], -1);
	TextDrawSetShadow(TDEditor_TD[11], 0);
	TextDrawSetOutline(TDEditor_TD[11], 1);
	TextDrawBackgroundColor(TDEditor_TD[11], 255);
	TextDrawFont(TDEditor_TD[11], 1);
	TextDrawSetProportional(TDEditor_TD[11], 1);
	TextDrawSetShadow(TDEditor_TD[11], 0);
	
	//HBE textdraw Simple
	TDEditor_TD[12] = TextDrawCreate(450.500000, 428.000091, "LD_SPAC:white");
	TextDrawLetterSize(TDEditor_TD[12], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[12], 191.000000, 27.000000);
	TextDrawAlignment(TDEditor_TD[12], 1);
	TextDrawColor(TDEditor_TD[12], 175);
	TextDrawSetShadow(TDEditor_TD[12], 0);
	TextDrawSetOutline(TDEditor_TD[12], 0);
	TextDrawBackgroundColor(TDEditor_TD[12], 255);
	TextDrawFont(TDEditor_TD[12], 4);
	TextDrawSetProportional(TDEditor_TD[12], 0);
	TextDrawSetShadow(TDEditor_TD[12], 0);

	TDEditor_TD[13] = TextDrawCreate(450.000000, 422.166778, "");
	TextDrawLetterSize(TDEditor_TD[13], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[13], 17.000000, 34.000000);
	TextDrawAlignment(TDEditor_TD[13], 1);
	TextDrawColor(TDEditor_TD[13], -1);
	TextDrawSetShadow(TDEditor_TD[13], 0);
	TextDrawSetOutline(TDEditor_TD[13], 0);
	TextDrawBackgroundColor(TDEditor_TD[13], 0);
	TextDrawFont(TDEditor_TD[13], 5);
	TextDrawSetProportional(TDEditor_TD[13], 0);
	TextDrawSetShadow(TDEditor_TD[13], 0);
	TextDrawSetPreviewModel(TDEditor_TD[13], 2703);
	TextDrawSetPreviewRot(TDEditor_TD[13], 100.000000, 0.000000, -10.000000, 1.000000);

	TDEditor_TD[14] = TextDrawCreate(507.500000, 429.166748, "");
	TextDrawLetterSize(TDEditor_TD[14], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[14], 25.000000, 20.000000);
	TextDrawAlignment(TDEditor_TD[14], 1);
	TextDrawColor(TDEditor_TD[14], -1);
	TextDrawSetShadow(TDEditor_TD[14], 0);
	TextDrawSetOutline(TDEditor_TD[14], 0);
	TextDrawBackgroundColor(TDEditor_TD[14], 0);
	TextDrawFont(TDEditor_TD[14], 5);
	TextDrawSetProportional(TDEditor_TD[14], 0);
	TextDrawSetShadow(TDEditor_TD[14], 0);
	TextDrawSetPreviewModel(TDEditor_TD[14], 1546);
	TextDrawSetPreviewRot(TDEditor_TD[14], 0.000000, 0.000000, 100.000000, 1.000000);

	TDEditor_TD[15] = TextDrawCreate(574.500000, 427.999969, "");
	TextDrawLetterSize(TDEditor_TD[15], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[15], 20.000000, 19.000000);
	TextDrawAlignment(TDEditor_TD[15], 1);
	TextDrawColor(TDEditor_TD[15], -1);
	TextDrawSetShadow(TDEditor_TD[15], 0);
	TextDrawSetOutline(TDEditor_TD[15], 0);
	TextDrawBackgroundColor(TDEditor_TD[15], 0);
	TextDrawFont(TDEditor_TD[15], 5);
	TextDrawSetProportional(TDEditor_TD[15], 0);
	TextDrawSetShadow(TDEditor_TD[15], 0);
	TextDrawSetPreviewModel(TDEditor_TD[15], 2738);
	TextDrawSetPreviewRot(TDEditor_TD[15], 0.000000, 0.000000, 100.000000, 1.000000);

	TDEditor_TD[16] = TextDrawCreate(533.000000, 365.000061, "LD_SPAC:white");
	TextDrawLetterSize(TDEditor_TD[16], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[16], 105.000000, 62.000000);
	TextDrawAlignment(TDEditor_TD[16], 1);
	TextDrawColor(TDEditor_TD[16], 175);
	TextDrawSetShadow(TDEditor_TD[16], 0);
	TextDrawSetOutline(TDEditor_TD[16], 0);
	TextDrawBackgroundColor(TDEditor_TD[16], 255);
	TextDrawFont(TDEditor_TD[16], 4);
	TextDrawSetProportional(TDEditor_TD[16], 0);
	TextDrawSetShadow(TDEditor_TD[16], 0);

	TDEditor_TD[17] = TextDrawCreate(550.000000, 378.999938, "");
	TextDrawLetterSize(TDEditor_TD[17], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[17], 11.000000, 14.000000);
	TextDrawAlignment(TDEditor_TD[17], 1);
	TextDrawColor(TDEditor_TD[17], -1);
	TextDrawSetShadow(TDEditor_TD[17], 0);
	TextDrawSetOutline(TDEditor_TD[17], 0);
	TextDrawBackgroundColor(TDEditor_TD[17], 0);
	TextDrawFont(TDEditor_TD[17], 5);
	TextDrawSetProportional(TDEditor_TD[17], 0);
	TextDrawSetShadow(TDEditor_TD[17], 0);
	TextDrawSetPreviewModel(TDEditor_TD[17], 1240);
	TextDrawSetPreviewRot(TDEditor_TD[17], 0.000000, 0.000000, 0.000000, 1.000000);

	TDEditor_TD[18] = TextDrawCreate(546.500000, 391.249938, "");
	TextDrawLetterSize(TDEditor_TD[18], 0.000000, 0.000000);
	TextDrawTextSize(TDEditor_TD[18], 18.000000, 19.000000);
	TextDrawAlignment(TDEditor_TD[18], 1);
	TextDrawColor(TDEditor_TD[18], -1);
	TextDrawSetShadow(TDEditor_TD[18], 0);
	TextDrawSetOutline(TDEditor_TD[18], 0);
	TextDrawBackgroundColor(TDEditor_TD[18], 0);
	TextDrawFont(TDEditor_TD[18], 5);
	TextDrawSetProportional(TDEditor_TD[18], 0);
	TextDrawSetShadow(TDEditor_TD[18], 0);
	TextDrawSetPreviewModel(TDEditor_TD[18], 1650);
	TextDrawSetPreviewRot(TDEditor_TD[18], 0.000000, 0.000000, 0.000000, 1.000000);

	//Modshop Textdraw
	ModTD[0] = TextDrawCreate(151.000000, 131.000000, "LD_BEAT:right");
	TextDrawFont(ModTD[0], 4);
	TextDrawLetterSize(ModTD[0], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[0], 32.000000, 32.000000);
	TextDrawSetOutline(ModTD[0], 1);
	TextDrawSetShadow(ModTD[0], 0);
	TextDrawAlignment(ModTD[0], 1);
	TextDrawColor(ModTD[0], -1);
	TextDrawBackgroundColor(ModTD[0], 255);
	TextDrawBoxColor(ModTD[0], 50);
	TextDrawUseBox(ModTD[0], 1);
	TextDrawSetProportional(ModTD[0], 1);
	TextDrawSetSelectable(ModTD[0], 1);

	ModTD[1] = TextDrawCreate(76.000000, 131.000000, "LD_BEAT:left");
	TextDrawFont(ModTD[1], 4);
	TextDrawLetterSize(ModTD[1], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[1], 32.000000, 32.000000);
	TextDrawSetOutline(ModTD[1], 1);
	TextDrawSetShadow(ModTD[1], 0);
	TextDrawAlignment(ModTD[1], 1);
	TextDrawColor(ModTD[1], -1);
	TextDrawBackgroundColor(ModTD[1], 255);
	TextDrawBoxColor(ModTD[1], 50);
	TextDrawUseBox(ModTD[1], 1);
	TextDrawSetProportional(ModTD[1], 1);
	TextDrawSetSelectable(ModTD[1], 1);

	ModTD[2] = TextDrawCreate(151.000000, 191.000000, "LD_BEAT:right");
	TextDrawFont(ModTD[2], 4);
	TextDrawLetterSize(ModTD[2], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[2], 32.000000, 32.000000);
	TextDrawSetOutline(ModTD[2], 1);
	TextDrawSetShadow(ModTD[2], 0);
	TextDrawAlignment(ModTD[2], 1);
	TextDrawColor(ModTD[2], -1);
	TextDrawBackgroundColor(ModTD[2], 255);
	TextDrawBoxColor(ModTD[2], 50);
	TextDrawUseBox(ModTD[2], 1);
	TextDrawSetProportional(ModTD[2], 1);
	TextDrawSetSelectable(ModTD[2], 1);

	ModTD[3] = TextDrawCreate(76.000000, 191.000000, "LD_BEAT:left");
	TextDrawFont(ModTD[3], 4);
	TextDrawLetterSize(ModTD[3], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[3], 32.000000, 32.000000);
	TextDrawSetOutline(ModTD[3], 1);
	TextDrawSetShadow(ModTD[3], 0);
	TextDrawAlignment(ModTD[3], 1);
	TextDrawColor(ModTD[3], -1);
	TextDrawBackgroundColor(ModTD[3], 255);
	TextDrawBoxColor(ModTD[3], 50);
	TextDrawUseBox(ModTD[3], 1);
	TextDrawSetProportional(ModTD[3], 1);
	TextDrawSetSelectable(ModTD[3], 1);

	ModTD[4] = TextDrawCreate(151.000000, 251.000000, "LD_BEAT:right");
	TextDrawFont(ModTD[4], 4);
	TextDrawLetterSize(ModTD[4], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[4], 32.000000, 32.000000);
	TextDrawSetOutline(ModTD[4], 1);
	TextDrawSetShadow(ModTD[4], 0);
	TextDrawAlignment(ModTD[4], 1);
	TextDrawColor(ModTD[4], -1);
	TextDrawBackgroundColor(ModTD[4], 255);
	TextDrawBoxColor(ModTD[4], 50);
	TextDrawUseBox(ModTD[4], 1);
	TextDrawSetProportional(ModTD[4], 1);
	TextDrawSetSelectable(ModTD[4], 1);

	ModTD[5] = TextDrawCreate(76.000000, 251.000000, "LD_BEAT:left");
	TextDrawFont(ModTD[5], 4);
	TextDrawLetterSize(ModTD[5], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[5], 32.000000, 32.000000);
	TextDrawSetOutline(ModTD[5], 1);
	TextDrawSetShadow(ModTD[5], 0);
	TextDrawAlignment(ModTD[5], 1);
	TextDrawColor(ModTD[5], -1);
	TextDrawBackgroundColor(ModTD[5], 255);
	TextDrawBoxColor(ModTD[5], 50);
	TextDrawUseBox(ModTD[5], 1);
	TextDrawSetProportional(ModTD[5], 1);
	TextDrawSetSelectable(ModTD[5], 1);

	ModTD[6] = TextDrawCreate(541.000000, 131.000000, "LD_BEAT:right");
	TextDrawFont(ModTD[6], 4);
	TextDrawLetterSize(ModTD[6], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[6], 32.000000, 32.000000);
	TextDrawSetOutline(ModTD[6], 1);
	TextDrawSetShadow(ModTD[6], 0);
	TextDrawAlignment(ModTD[6], 1);
	TextDrawColor(ModTD[6], -1);
	TextDrawBackgroundColor(ModTD[6], 255);
	TextDrawBoxColor(ModTD[6], 50);
	TextDrawUseBox(ModTD[6], 1);
	TextDrawSetProportional(ModTD[6], 1);
	TextDrawSetSelectable(ModTD[6], 1);

	ModTD[7] = TextDrawCreate(466.000000, 131.000000, "LD_BEAT:left");
	TextDrawFont(ModTD[7], 4);
	TextDrawLetterSize(ModTD[7], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[7], 32.000000, 32.000000);
	TextDrawSetOutline(ModTD[7], 1);
	TextDrawSetShadow(ModTD[7], 0);
	TextDrawAlignment(ModTD[7], 1);
	TextDrawColor(ModTD[7], -1);
	TextDrawBackgroundColor(ModTD[7], 255);
	TextDrawBoxColor(ModTD[7], 50);
	TextDrawUseBox(ModTD[7], 1);
	TextDrawSetProportional(ModTD[7], 1);
	TextDrawSetSelectable(ModTD[7], 1);

	ModTD[8] = TextDrawCreate(541.000000, 191.000000, "LD_BEAT:right");
	TextDrawFont(ModTD[8], 4);
	TextDrawLetterSize(ModTD[8], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[8], 32.000000, 32.000000);
	TextDrawSetOutline(ModTD[8], 1);
	TextDrawSetShadow(ModTD[8], 0);
	TextDrawAlignment(ModTD[8], 1);
	TextDrawColor(ModTD[8], -1);
	TextDrawBackgroundColor(ModTD[8], 255);
	TextDrawBoxColor(ModTD[8], 50);
	TextDrawUseBox(ModTD[8], 1);
	TextDrawSetProportional(ModTD[8], 1);
	TextDrawSetSelectable(ModTD[8], 1);

	ModTD[9] = TextDrawCreate(466.000000, 191.000000, "LD_BEAT:left");
	TextDrawFont(ModTD[9], 4);
	TextDrawLetterSize(ModTD[9], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[9], 32.000000, 32.000000);
	TextDrawSetOutline(ModTD[9], 1);
	TextDrawSetShadow(ModTD[9], 0);
	TextDrawAlignment(ModTD[9], 1);
	TextDrawColor(ModTD[9], -1);
	TextDrawBackgroundColor(ModTD[9], 255);
	TextDrawBoxColor(ModTD[9], 50);
	TextDrawUseBox(ModTD[9], 1);
	TextDrawSetProportional(ModTD[9], 1);
	TextDrawSetSelectable(ModTD[9], 1);

	ModTD[10] = TextDrawCreate(541.000000, 251.000000, "LD_BEAT:right");
	TextDrawFont(ModTD[10], 4);
	TextDrawLetterSize(ModTD[10], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[10], 32.000000, 32.000000);
	TextDrawSetOutline(ModTD[10], 1);
	TextDrawSetShadow(ModTD[10], 0);
	TextDrawAlignment(ModTD[10], 1);
	TextDrawColor(ModTD[10], -1);
	TextDrawBackgroundColor(ModTD[10], 255);
	TextDrawBoxColor(ModTD[10], 50);
	TextDrawUseBox(ModTD[10], 1);
	TextDrawSetProportional(ModTD[10], 1);
	TextDrawSetSelectable(ModTD[10], 1);

	ModTD[11] = TextDrawCreate(466.000000, 251.000000, "LD_BEAT:left");
	TextDrawFont(ModTD[11], 4);
	TextDrawLetterSize(ModTD[11], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[11], 32.000000, 32.000000);
	TextDrawSetOutline(ModTD[11], 1);
	TextDrawSetShadow(ModTD[11], 0);
	TextDrawAlignment(ModTD[11], 1);
	TextDrawColor(ModTD[11], -1);
	TextDrawBackgroundColor(ModTD[11], 255);
	TextDrawBoxColor(ModTD[11], 50);
	TextDrawUseBox(ModTD[11], 1);
	TextDrawSetProportional(ModTD[11], 1);
	TextDrawSetSelectable(ModTD[11], 1);

	ModTD[12] = TextDrawCreate(123.000000, 125.000000, "X");
	TextDrawFont(ModTD[12], 1);
	TextDrawLetterSize(ModTD[12], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[12], 400.000000, 17.000000);
	TextDrawSetOutline(ModTD[12], 1);
	TextDrawSetShadow(ModTD[12], 0);
	TextDrawAlignment(ModTD[12], 1);
	TextDrawColor(ModTD[12], -1);
	TextDrawBackgroundColor(ModTD[12], 255);
	TextDrawBoxColor(ModTD[12], 50);
	TextDrawUseBox(ModTD[12], 0);
	TextDrawSetProportional(ModTD[12], 1);
	TextDrawSetSelectable(ModTD[12], 0);

	ModTD[13] = TextDrawCreate(123.000000, 185.000000, "Y");
	TextDrawFont(ModTD[13], 1);
	TextDrawLetterSize(ModTD[13], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[13], 400.000000, 17.000000);
	TextDrawSetOutline(ModTD[13], 1);
	TextDrawSetShadow(ModTD[13], 0);
	TextDrawAlignment(ModTD[13], 1);
	TextDrawColor(ModTD[13], -1);
	TextDrawBackgroundColor(ModTD[13], 255);
	TextDrawBoxColor(ModTD[13], 50);
	TextDrawUseBox(ModTD[13], 0);
	TextDrawSetProportional(ModTD[13], 1);
	TextDrawSetSelectable(ModTD[13], 0);

	ModTD[14] = TextDrawCreate(123.000000, 245.000000, "Z");
	TextDrawFont(ModTD[14], 1);
	TextDrawLetterSize(ModTD[14], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[14], 400.000000, 17.000000);
	TextDrawSetOutline(ModTD[14], 1);
	TextDrawSetShadow(ModTD[14], 0);
	TextDrawAlignment(ModTD[14], 1);
	TextDrawColor(ModTD[14], -1);
	TextDrawBackgroundColor(ModTD[14], 255);
	TextDrawBoxColor(ModTD[14], 50);
	TextDrawUseBox(ModTD[14], 0);
	TextDrawSetProportional(ModTD[14], 1);
	TextDrawSetSelectable(ModTD[14], 0);

	ModTD[15] = TextDrawCreate(505.000000, 125.000000, "RX");
	TextDrawFont(ModTD[15], 1);
	TextDrawLetterSize(ModTD[15], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[15], 400.000000, 17.000000);
	TextDrawSetOutline(ModTD[15], 1);
	TextDrawSetShadow(ModTD[15], 0);
	TextDrawAlignment(ModTD[15], 1);
	TextDrawColor(ModTD[15], -1);
	TextDrawBackgroundColor(ModTD[15], 255);
	TextDrawBoxColor(ModTD[15], 50);
	TextDrawUseBox(ModTD[15], 0);
	TextDrawSetProportional(ModTD[15], 1);
	TextDrawSetSelectable(ModTD[15], 0);

	ModTD[16] = TextDrawCreate(506.000000, 185.000000, "RY");
	TextDrawFont(ModTD[16], 1);
	TextDrawLetterSize(ModTD[16], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[16], 400.000000, 17.000000);
	TextDrawSetOutline(ModTD[16], 1);
	TextDrawSetShadow(ModTD[16], 0);
	TextDrawAlignment(ModTD[16], 1);
	TextDrawColor(ModTD[16], -1);
	TextDrawBackgroundColor(ModTD[16], 255);
	TextDrawBoxColor(ModTD[16], 50);
	TextDrawUseBox(ModTD[16], 0);
	TextDrawSetProportional(ModTD[16], 1);
	TextDrawSetSelectable(ModTD[16], 0);

	ModTD[17] = TextDrawCreate(506.000000, 245.000000, "RZ");
	TextDrawFont(ModTD[17], 1);
	TextDrawLetterSize(ModTD[17], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[17], 400.000000, 17.000000);
	TextDrawSetOutline(ModTD[17], 1);
	TextDrawSetShadow(ModTD[17], 0);
	TextDrawAlignment(ModTD[17], 1);
	TextDrawColor(ModTD[17], -1);
	TextDrawBackgroundColor(ModTD[17], 255);
	TextDrawBoxColor(ModTD[17], 50);
	TextDrawUseBox(ModTD[17], 0);
	TextDrawSetProportional(ModTD[17], 1);
	TextDrawSetSelectable(ModTD[17], 0);

	ModTD[18] = TextDrawCreate(483.000000, 315.000000, "CLOSE");
	TextDrawFont(ModTD[18], 1);
	TextDrawLetterSize(ModTD[18], 0.600000, 2.000000);
	TextDrawTextSize(ModTD[18], 545.500000, 5.000000);
	TextDrawSetOutline(ModTD[18], 1);
	TextDrawSetShadow(ModTD[18], 0);
	TextDrawAlignment(ModTD[18], 1);
	TextDrawColor(ModTD[18], -1);
	TextDrawBackgroundColor(ModTD[18], 255);
	TextDrawBoxColor(ModTD[18], 50);
	TextDrawUseBox(ModTD[18], 1);
	TextDrawSetProportional(ModTD[18], 1);
	TextDrawSetSelectable(ModTD[18], 1);

	//TD MODERN
	waktu = TextDrawCreate(131.000000, 389.000000, "23:59");
	TextDrawFont(waktu, 1);
	TextDrawLetterSize(waktu, 0.154164, 1.000000);
	TextDrawTextSize(waktu, 407.500000, 59.500000);
	TextDrawSetOutline(waktu, 0);
	TextDrawSetShadow(waktu, 0);
	TextDrawAlignment(waktu, 2);
	TextDrawColor(waktu, -1);
	TextDrawBackgroundColor(waktu, 255);
	TextDrawBoxColor(waktu, 50);
	TextDrawUseBox(waktu, 0);
	TextDrawSetProportional(waktu, 1);
	TextDrawSetSelectable(waktu, 0);
	//NAME SERVER
	REALITYTD[0] = TextDrawCreate(458.000000, 3.000000, "A");
	TextDrawFont(REALITYTD[0], 1);
	TextDrawLetterSize(REALITYTD[0], 0.654166, 2.699999);
	TextDrawTextSize(REALITYTD[0], 400.000000, 17.000000);
	TextDrawSetOutline(REALITYTD[0], 0);
	TextDrawSetShadow(REALITYTD[0], 0);
	TextDrawAlignment(REALITYTD[0], 1);
	TextDrawColor(REALITYTD[0], 1687547391);
	TextDrawBackgroundColor(REALITYTD[0], 255);
	TextDrawBoxColor(REALITYTD[0], 50);
	TextDrawUseBox(REALITYTD[0], 0);
	TextDrawSetProportional(REALITYTD[0], 1);
	TextDrawSetSelectable(REALITYTD[0], 0);

	REALITYTD[1] = TextDrawCreate(456.000000, 3.000000, "A");
	TextDrawFont(REALITYTD[1], 1);
	TextDrawLetterSize(REALITYTD[1], 0.654166, 2.699999);
	TextDrawTextSize(REALITYTD[1], 400.000000, 17.000000);
	TextDrawSetOutline(REALITYTD[1], 0);
	TextDrawSetShadow(REALITYTD[1], 0);
	TextDrawAlignment(REALITYTD[1], 1);
	TextDrawColor(REALITYTD[1], 255);
	TextDrawBackgroundColor(REALITYTD[1], 255);
	TextDrawBoxColor(REALITYTD[1], 50);
	TextDrawUseBox(REALITYTD[1], 0);
	TextDrawSetProportional(REALITYTD[1], 1);
	TextDrawSetSelectable(REALITYTD[1], 0);

	REALITYTD[2] = TextDrawCreate(457.000000, 3.000000, "A");
	TextDrawFont(REALITYTD[2], 1);
	TextDrawLetterSize(REALITYTD[2], 0.654166, 2.699999);
	TextDrawTextSize(REALITYTD[2], 400.000000, 17.000000);
	TextDrawSetOutline(REALITYTD[2], 0);
	TextDrawSetShadow(REALITYTD[2], 0);
	TextDrawAlignment(REALITYTD[2], 1);
	TextDrawColor(REALITYTD[2], -1);
	TextDrawBackgroundColor(REALITYTD[2], 255);
	TextDrawBoxColor(REALITYTD[2], 50);
	TextDrawUseBox(REALITYTD[2], 0);
	TextDrawSetProportional(REALITYTD[2], 1);
	TextDrawSetSelectable(REALITYTD[2], 0);

	REALITYTD[3] = TextDrawCreate(470.000000, 9.000000, "Rchantum Roleplay");
	TextDrawFont(REALITYTD[3], 1);
	TextDrawLetterSize(REALITYTD[3], 0.266666, 1.400000);
	TextDrawTextSize(REALITYTD[3], 620.500000, 17.000000);
	TextDrawSetOutline(REALITYTD[3], 0);
	TextDrawSetShadow(REALITYTD[3], 0);
	TextDrawAlignment(REALITYTD[3], 1);
	TextDrawColor(REALITYTD[3], -1);
	TextDrawBackgroundColor(REALITYTD[3], 255);
	TextDrawBoxColor(REALITYTD[3], 50);
	TextDrawUseBox(REALITYTD[3], 0);
	TextDrawSetProportional(REALITYTD[3], 1);
	TextDrawSetSelectable(REALITYTD[3], 0);
	//TD MODERN BY GIMZZ
	ModernHBE[0] = TextDrawCreate(540.000000, 387.000, "ld_drv:blkdot");
	TextDrawFont(ModernHBE[0], 4);
	TextDrawLetterSize(ModernHBE[0], 0.600000, 2.000000);
	TextDrawTextSize(ModernHBE[0], 91.000000, 20.000000);
	TextDrawSetOutline(ModernHBE[0], 1);
	TextDrawSetShadow(ModernHBE[0], 0);
	TextDrawAlignment(ModernHBE[0], 1);
	TextDrawColor(ModernHBE[0], -1094795570);
	TextDrawBackgroundColor(ModernHBE[0], 255);
	TextDrawBoxColor(ModernHBE[0], 50);
	TextDrawUseBox(ModernHBE[0], 1);
	TextDrawSetProportional(ModernHBE[0], 1);
	TextDrawSetSelectable(ModernHBE[0], 0);

	ModernHBE[1] = TextDrawCreate(540.000000, 366.000, "ld_drv:blkdot");
	TextDrawFont(ModernHBE[1], 4);
	TextDrawLetterSize(ModernHBE[1], 0.600000, 2.000000);
	TextDrawTextSize(ModernHBE[1], 91.000000, 20.000000);
	TextDrawSetOutline(ModernHBE[1], 1);
	TextDrawSetShadow(ModernHBE[1], 0);
	TextDrawAlignment(ModernHBE[1], 1);
	TextDrawColor(ModernHBE[1], -1094795570);
	TextDrawBackgroundColor(ModernHBE[1], 255);
	TextDrawBoxColor(ModernHBE[1], 50);
	TextDrawUseBox(ModernHBE[1], 1);
	TextDrawSetProportional(ModernHBE[1], 1);
	TextDrawSetSelectable(ModernHBE[1], 0);

	ModernHBE[2] = TextDrawCreate(521.000000, 387.000, "ld_drv:blkdot");
	TextDrawFont(ModernHBE[2], 4);
	TextDrawLetterSize(ModernHBE[2], 0.600000, 2.000000);
	TextDrawTextSize(ModernHBE[2], 18.000000, 20.000000);
	TextDrawSetOutline(ModernHBE[2], 1);
	TextDrawSetShadow(ModernHBE[2], 0);
	TextDrawAlignment(ModernHBE[2], 1);
	TextDrawColor(ModernHBE[2], -1094795570);
	TextDrawBackgroundColor(ModernHBE[2], 255);
	TextDrawBoxColor(ModernHBE[2], 50);
	TextDrawUseBox(ModernHBE[2], 1);
	TextDrawSetProportional(ModernHBE[2], 1);
	TextDrawSetSelectable(ModernHBE[2], 0);

	ModernHBE[3] = TextDrawCreate(521.000000, 366.000, "ld_drv:blkdot");
	TextDrawFont(ModernHBE[3], 4);
	TextDrawLetterSize(ModernHBE[3], 0.600000, 2.000000);
	TextDrawTextSize(ModernHBE[3], 18.000000, 20.000000);
	TextDrawSetOutline(ModernHBE[3], 1);
	TextDrawSetShadow(ModernHBE[3], 0);
	TextDrawAlignment(ModernHBE[3], 1);
	TextDrawColor(ModernHBE[3], -1094795570);
	TextDrawBackgroundColor(ModernHBE[3], 255);
	TextDrawBoxColor(ModernHBE[3], 50);
	TextDrawUseBox(ModernHBE[3], 1);
	TextDrawSetProportional(ModernHBE[3], 1);
	TextDrawSetSelectable(ModernHBE[3], 0);

	ModernHBE[4] = TextDrawCreate(521.000000, 355.000, "ld_drv:blkdot");
	TextDrawFont(ModernHBE[4], 4);
	TextDrawLetterSize(ModernHBE[4], 0.600000, 2.000000);
	TextDrawTextSize(ModernHBE[4], 18.000000, 10.000000);
	TextDrawSetOutline(ModernHBE[4], 1);
	TextDrawSetShadow(ModernHBE[4], 0);
	TextDrawAlignment(ModernHBE[4], 1);
	TextDrawColor(ModernHBE[4], -1094795570);
	TextDrawBackgroundColor(ModernHBE[4], 255);
	TextDrawBoxColor(ModernHBE[4], 50);
	TextDrawUseBox(ModernHBE[4], 1);
	TextDrawSetProportional(ModernHBE[4], 1);
	TextDrawSetSelectable(ModernHBE[4], 0);

	ModernHBE[5] = TextDrawCreate(540.000000, 355.000, "ld_drv:blkdot");
	TextDrawFont(ModernHBE[5], 4);
	TextDrawLetterSize(ModernHBE[5], 0.600000, 2.000000);
	TextDrawTextSize(ModernHBE[5], 45.000000, 10.000000);
	TextDrawSetOutline(ModernHBE[5], 1);
	TextDrawSetShadow(ModernHBE[5], 0);
	TextDrawAlignment(ModernHBE[5], 1);
	TextDrawColor(ModernHBE[5], -1094795570);
	TextDrawBackgroundColor(ModernHBE[5], 255);
	TextDrawBoxColor(ModernHBE[5], 50);
	TextDrawUseBox(ModernHBE[5], 1);
	TextDrawSetProportional(ModernHBE[5], 1);
	TextDrawSetSelectable(ModernHBE[5], 0);

	ModernHBE[6] = TextDrawCreate(521.000000, 341.000, "ld_drv:blkdot");
	TextDrawFont(ModernHBE[6], 4);
	TextDrawLetterSize(ModernHBE[6], 0.600000, 2.000000);
	TextDrawTextSize(ModernHBE[6], 110.000000, 13.000000);
	TextDrawSetOutline(ModernHBE[6], 1);
	TextDrawSetShadow(ModernHBE[6], 0);
	TextDrawAlignment(ModernHBE[6], 1);
	TextDrawColor(ModernHBE[6], -1094795570);
	TextDrawBackgroundColor(ModernHBE[6], 255);
	TextDrawBoxColor(ModernHBE[6], 50);
	TextDrawUseBox(ModernHBE[6], 1);
	TextDrawSetProportional(ModernHBE[6], 1);
	TextDrawSetSelectable(ModernHBE[6], 0);

	ModernHBE[7] = TextDrawCreate(542.000000, 390.000, "ld_drv:blkdot");
	TextDrawFont(ModernHBE[7], 4);
	TextDrawLetterSize(ModernHBE[7], 0.600000, 2.000000);
	TextDrawTextSize(ModernHBE[7], 87.000000, 14.000000);
	TextDrawSetOutline(ModernHBE[7], 1);
	TextDrawSetShadow(ModernHBE[7], 0);
	TextDrawAlignment(ModernHBE[7], 1);
	TextDrawColor(ModernHBE[7], 1296911750);
	TextDrawBackgroundColor(ModernHBE[7], 255);
	TextDrawBoxColor(ModernHBE[7], 50);
	TextDrawUseBox(ModernHBE[7], 1);
	TextDrawSetProportional(ModernHBE[7], 1);
	TextDrawSetSelectable(ModernHBE[7], 0);

	ModernHBE[8] = TextDrawCreate(542.000000, 369.000, "ld_drv:blkdot");
	TextDrawFont(ModernHBE[8], 4);
	TextDrawLetterSize(ModernHBE[8], 0.600000, 2.000000);
	TextDrawTextSize(ModernHBE[8], 87.000000, 14.000000);
	TextDrawSetOutline(ModernHBE[8], 1);
	TextDrawSetShadow(ModernHBE[8], 0);
	TextDrawAlignment(ModernHBE[8], 1);
	TextDrawColor(ModernHBE[8], 1296911750);
	TextDrawBackgroundColor(ModernHBE[8], 255);
	TextDrawBoxColor(ModernHBE[8], 50);
	TextDrawUseBox(ModernHBE[8], 1);
	TextDrawSetProportional(ModernHBE[8], 1);
	TextDrawSetSelectable(ModernHBE[8], 0);

	ModernHBE[9] = TextDrawCreate(586.000000, 355.000, "ld_drv:blkdot");
	TextDrawFont(ModernHBE[9], 4);
	TextDrawLetterSize(ModernHBE[9], 0.600000, 2.000000);
	TextDrawTextSize(ModernHBE[9], 45.000000, 10.000000);
	TextDrawSetOutline(ModernHBE[9], 1);
	TextDrawSetShadow(ModernHBE[9], 0);
	TextDrawAlignment(ModernHBE[9], 1);
	TextDrawColor(ModernHBE[9], -1094795570);
	TextDrawBackgroundColor(ModernHBE[9], 255);
	TextDrawBoxColor(ModernHBE[9], 50);
	TextDrawUseBox(ModernHBE[9], 1);
	TextDrawSetProportional(ModernHBE[9], 1);
	TextDrawSetSelectable(ModernHBE[9], 0);

	ModernHBE[10] = TextDrawCreate(524.000000, 370.000, "HUD:radar_pizza");
	TextDrawFont(ModernHBE[10], 4);
	TextDrawLetterSize(ModernHBE[10], 0.600000, 2.000000);
	TextDrawTextSize(ModernHBE[10], 12.000000, 13.000000);
	TextDrawSetOutline(ModernHBE[10], 1);
	TextDrawSetShadow(ModernHBE[10], 0);
	TextDrawAlignment(ModernHBE[10], 1);
	TextDrawColor(ModernHBE[10], -33);
	TextDrawBackgroundColor(ModernHBE[10], 255);
	TextDrawBoxColor(ModernHBE[10], 50);
	TextDrawUseBox(ModernHBE[10], 1);
	TextDrawSetProportional(ModernHBE[10], 1);
	TextDrawSetSelectable(ModernHBE[10], 0);

	ModernHBE[11] = TextDrawCreate(525.000000, 391.000, "HUD:radar_diner");
	TextDrawFont(ModernHBE[11], 4);
	TextDrawLetterSize(ModernHBE[11], 0.600000, 2.000000);
	TextDrawTextSize(ModernHBE[11], 11.000000, 12.500000);
	TextDrawSetOutline(ModernHBE[11], 1);
	TextDrawSetShadow(ModernHBE[11], 0);
	TextDrawAlignment(ModernHBE[11], 1);
	TextDrawColor(ModernHBE[11], -33);
	TextDrawBackgroundColor(ModernHBE[11], 255);
	TextDrawBoxColor(ModernHBE[11], 50);
	TextDrawUseBox(ModernHBE[11], 1);
	TextDrawSetProportional(ModernHBE[11], 1);
	TextDrawSetSelectable(ModernHBE[11], 0);

	// BACKGROUND HITAM HUD STRESS BAR
	ModernHBE[14] = TextDrawCreate(540.0, 408.0, "ld_drv:blkdot");
	TextDrawFont(ModernHBE[14], 4);
	TextDrawLetterSize(ModernHBE[14], 0.6, 2.0);
	TextDrawTextSize(ModernHBE[14], 91.0, 20.0);
	TextDrawSetOutline(ModernHBE[14], 1);
	TextDrawSetShadow(ModernHBE[14], 0);
	TextDrawAlignment(ModernHBE[14], 1);
	TextDrawColor(ModernHBE[14], -1094795570);
	TextDrawBackgroundColor(ModernHBE[14], 255);
	TextDrawBoxColor(ModernHBE[14], 50);
	TextDrawUseBox(ModernHBE[14], 1);
	TextDrawSetProportional(ModernHBE[14], 1);
	TextDrawSetSelectable(ModernHBE[14], 0);

	// MODERN HUD STRESS PANEL
	ModernHBE[13] = TextDrawCreate(521.0, 408.0, "ld_drv:blkdot");
	TextDrawFont(ModernHBE[13], 4);
	TextDrawLetterSize(ModernHBE[13], 0.6, 2.0);
	TextDrawTextSize(ModernHBE[13], 18.0, 20.0);
	TextDrawSetOutline(ModernHBE[13], 0);
	TextDrawSetShadow(ModernHBE[13], 0);
	TextDrawAlignment(ModernHBE[13], 1);
	TextDrawColor(ModernHBE[13], -1094795570);
	TextDrawBackgroundColor(ModernHBE[13], 255);
	TextDrawUseBox(ModernHBE[13], 1);
	TextDrawSetProportional(ModernHBE[13], 1);
	TextDrawSetSelectable(ModernHBE[13], 0);

	ModernHBE[12] = TextDrawCreate(524.0, 412.0, "HUD:radar_LocoSyndicate");
	TextDrawFont(ModernHBE[12], 4);
	TextDrawLetterSize(ModernHBE[12], 0.6, 2.0);
	TextDrawTextSize(ModernHBE[12], 12.0, 12.0);
	TextDrawSetOutline(ModernHBE[12], 0);
	TextDrawSetShadow(ModernHBE[12], 0);
	TextDrawAlignment(ModernHBE[12], 1);
	TextDrawColor(ModernHBE[12], -1);
	TextDrawBackgroundColor(ModernHBE[12], 255);
	TextDrawSetProportional(ModernHBE[12], 1);
	TextDrawSetSelectable(ModernHBE[12], 0);


	//Speedometer modern
	MVehicleSpd[0] = TextDrawCreate(429.000000, 417.000000, "ld_drv:blkdot");
	TextDrawFont(MVehicleSpd[0], 4);
	TextDrawLetterSize(MVehicleSpd[0], 0.600000, 2.000000);
	TextDrawTextSize(MVehicleSpd[0], 91.000000, 20.000000);
	TextDrawSetOutline(MVehicleSpd[0], 1);
	TextDrawSetShadow(MVehicleSpd[0], 0);
	TextDrawAlignment(MVehicleSpd[0], 1);
	TextDrawColor(MVehicleSpd[0], -1094795570);
	TextDrawBackgroundColor(MVehicleSpd[0], 255);
	TextDrawBoxColor(MVehicleSpd[0], 50);
	TextDrawUseBox(MVehicleSpd[0], 1);
	TextDrawSetProportional(MVehicleSpd[0], 1);
	TextDrawSetSelectable(MVehicleSpd[0], 0);

	MVehicleSpd[1] = TextDrawCreate(429.000000, 396.000000, "ld_drv:blkdot");
	TextDrawFont(MVehicleSpd[1], 4);
	TextDrawLetterSize(MVehicleSpd[1], 0.600000, 2.000000);
	TextDrawTextSize(MVehicleSpd[1], 91.000000, 20.000000);
	TextDrawSetOutline(MVehicleSpd[1], 1);
	TextDrawSetShadow(MVehicleSpd[1], 0);
	TextDrawAlignment(MVehicleSpd[1], 1);
	TextDrawColor(MVehicleSpd[1], -1094795570);
	TextDrawBackgroundColor(MVehicleSpd[1], 255);
	TextDrawBoxColor(MVehicleSpd[1], 50);
	TextDrawUseBox(MVehicleSpd[1], 1);
	TextDrawSetProportional(MVehicleSpd[1], 1);
	TextDrawSetSelectable(MVehicleSpd[1], 0);

	MVehicleSpd[2] = TextDrawCreate(410.000000, 417.000000, "ld_drv:blkdot");
	TextDrawFont(MVehicleSpd[2], 4);
	TextDrawLetterSize(MVehicleSpd[2], 0.600000, 2.000000);
	TextDrawTextSize(MVehicleSpd[2], 18.000000, 20.000000);
	TextDrawSetOutline(MVehicleSpd[2], 1);
	TextDrawSetShadow(MVehicleSpd[2], 0);
	TextDrawAlignment(MVehicleSpd[2], 1);
	TextDrawColor(MVehicleSpd[2], -1094795570);
	TextDrawBackgroundColor(MVehicleSpd[2], 255);
	TextDrawBoxColor(MVehicleSpd[2], 50);
	TextDrawUseBox(MVehicleSpd[2], 1);
	TextDrawSetProportional(MVehicleSpd[2], 1);
	TextDrawSetSelectable(MVehicleSpd[2], 0);

	MVehicleSpd[3] = TextDrawCreate(410.000000, 396.000000, "ld_drv:blkdot");
	TextDrawFont(MVehicleSpd[3], 4);
	TextDrawLetterSize(MVehicleSpd[3], 0.600000, 2.000000);
	TextDrawTextSize(MVehicleSpd[3], 18.000000, 20.000000);
	TextDrawSetOutline(MVehicleSpd[3], 1);
	TextDrawSetShadow(MVehicleSpd[3], 0);
	TextDrawAlignment(MVehicleSpd[3], 1);
	TextDrawColor(MVehicleSpd[3], -1094795570);
	TextDrawBackgroundColor(MVehicleSpd[3], 255);
	TextDrawBoxColor(MVehicleSpd[3], 50);
	TextDrawUseBox(MVehicleSpd[3], 1);
	TextDrawSetProportional(MVehicleSpd[3], 1);
	TextDrawSetSelectable(MVehicleSpd[3], 0);

	MVehicleSpd[4] = TextDrawCreate(410.000000, 371.000000, "ld_drv:blkdot");
	TextDrawFont(MVehicleSpd[4], 4);
	TextDrawLetterSize(MVehicleSpd[4], 0.600000, 2.000000);
	TextDrawTextSize(MVehicleSpd[4], 22.000000, 24.000000);
	TextDrawSetOutline(MVehicleSpd[4], 1);
	TextDrawSetShadow(MVehicleSpd[4], 0);
	TextDrawAlignment(MVehicleSpd[4], 1);
	TextDrawColor(MVehicleSpd[4], -1094795570);
	TextDrawBackgroundColor(MVehicleSpd[4], 255);
	TextDrawBoxColor(MVehicleSpd[4], 50);
	TextDrawUseBox(MVehicleSpd[4], 1);
	TextDrawSetProportional(MVehicleSpd[4], 1);
	TextDrawSetSelectable(MVehicleSpd[4], 0);

	MVehicleSpd[5] = TextDrawCreate(433.000000, 385.000000, "ld_drv:blkdot");
	TextDrawFont(MVehicleSpd[5], 4);
	TextDrawLetterSize(MVehicleSpd[5], 0.600000, 2.000000);
	TextDrawTextSize(MVehicleSpd[5], 23.500000, 10.000000);
	TextDrawSetOutline(MVehicleSpd[5], 1);
	TextDrawSetShadow(MVehicleSpd[5], 0);
	TextDrawAlignment(MVehicleSpd[5], 1);
	TextDrawColor(MVehicleSpd[5], -1094795570);
	TextDrawBackgroundColor(MVehicleSpd[5], 255);
	TextDrawBoxColor(MVehicleSpd[5], 50);
	TextDrawUseBox(MVehicleSpd[5], 1);
	TextDrawSetProportional(MVehicleSpd[5], 1);
	TextDrawSetSelectable(MVehicleSpd[5], 0);

	MVehicleSpd[6] = TextDrawCreate(433.000000, 371.000000, "ld_drv:blkdot");
	TextDrawFont(MVehicleSpd[6], 4);
	TextDrawLetterSize(MVehicleSpd[6], 0.600000, 2.000000);
	TextDrawTextSize(MVehicleSpd[6], 87.000000, 13.000000);
	TextDrawSetOutline(MVehicleSpd[6], 1);
	TextDrawSetShadow(MVehicleSpd[6], 0);
	TextDrawAlignment(MVehicleSpd[6], 1);
	TextDrawColor(MVehicleSpd[6], -1094795570);
	TextDrawBackgroundColor(MVehicleSpd[6], 255);
	TextDrawBoxColor(MVehicleSpd[6], 50);
	TextDrawUseBox(MVehicleSpd[6], 1);
	TextDrawSetProportional(MVehicleSpd[6], 1);
	TextDrawSetSelectable(MVehicleSpd[6], 0);

	MVehicleSpd[7] = TextDrawCreate(431.000000, 399.000000, "ld_drv:blkdot");
	TextDrawFont(MVehicleSpd[7], 4);
	TextDrawLetterSize(MVehicleSpd[7], 0.600000, 2.000000);
	TextDrawTextSize(MVehicleSpd[7], 87.000000, 14.000000);
	TextDrawSetOutline(MVehicleSpd[7], 1);
	TextDrawSetShadow(MVehicleSpd[7], 0);
	TextDrawAlignment(MVehicleSpd[7], 1);
	TextDrawColor(MVehicleSpd[7], 1296911750);
	TextDrawBackgroundColor(MVehicleSpd[7], 255);
	TextDrawBoxColor(MVehicleSpd[7], 50);
	TextDrawUseBox(MVehicleSpd[7], 1);
	TextDrawSetProportional(MVehicleSpd[7], 1);
	TextDrawSetSelectable(MVehicleSpd[7], 0);

	MVehicleSpd[8] = TextDrawCreate(431.000000, 420.000000, "ld_drv:blkdot");
	TextDrawFont(MVehicleSpd[8], 4);
	TextDrawLetterSize(MVehicleSpd[8], 0.600000, 2.000000);
	TextDrawTextSize(MVehicleSpd[8], 87.000000, 14.000000);
	TextDrawSetOutline(MVehicleSpd[8], 1);
	TextDrawSetShadow(MVehicleSpd[8], 0);
	TextDrawAlignment(MVehicleSpd[8], 1);
	TextDrawColor(MVehicleSpd[8], 1296911750);
	TextDrawBackgroundColor(MVehicleSpd[8], 255);
	TextDrawBoxColor(MVehicleSpd[8], 50);
	TextDrawUseBox(MVehicleSpd[8], 1);
	TextDrawSetProportional(MVehicleSpd[8], 1);
	TextDrawSetSelectable(MVehicleSpd[8], 0);

	MVehicleSpd[9] = TextDrawCreate(413.000000, 400.000000, "HUD:radar_centre");
	TextDrawFont(MVehicleSpd[9], 4);
	TextDrawLetterSize(MVehicleSpd[9], 0.600000, 2.000000);
	TextDrawTextSize(MVehicleSpd[9], 12.000000, 13.000000);
	TextDrawSetOutline(MVehicleSpd[9], 1);
	TextDrawSetShadow(MVehicleSpd[9], 0);
	TextDrawAlignment(MVehicleSpd[9], 1);
	TextDrawColor(MVehicleSpd[9], -764862753);
	TextDrawBackgroundColor(MVehicleSpd[9], 255);
	TextDrawBoxColor(MVehicleSpd[9], 50);
	TextDrawUseBox(MVehicleSpd[9], 1);
	TextDrawSetProportional(MVehicleSpd[9], 1);
	TextDrawSetSelectable(MVehicleSpd[9], 0);

	MVehicleSpd[10] = TextDrawCreate(414.000000, 421.000000, "HUD:radar_girlfriend");
	TextDrawFont(MVehicleSpd[10], 4);
	TextDrawLetterSize(MVehicleSpd[10], 0.600000, 2.000000);
	TextDrawTextSize(MVehicleSpd[10], 10.500000, 12.500000);
	TextDrawSetOutline(MVehicleSpd[10], 1);
	TextDrawSetShadow(MVehicleSpd[10], 0);
	TextDrawAlignment(MVehicleSpd[10], 1);
	TextDrawColor(MVehicleSpd[10], -16776993);
	TextDrawBackgroundColor(MVehicleSpd[10], 255);
	TextDrawBoxColor(MVehicleSpd[10], 50);
	TextDrawUseBox(MVehicleSpd[10], 1);
	TextDrawSetProportional(MVehicleSpd[10], 1);
	TextDrawSetSelectable(MVehicleSpd[10], 0);

	MVehicleSpd[11] = TextDrawCreate(434.000000, 386.000000, "Engine:");
	TextDrawFont(MVehicleSpd[11], 1);
	TextDrawLetterSize(MVehicleSpd[11], 0.129167, 0.850000);
	TextDrawTextSize(MVehicleSpd[11], 582.500000, 17.000000);
	TextDrawSetOutline(MVehicleSpd[11], 0);
	TextDrawSetShadow(MVehicleSpd[11], 0);
	TextDrawAlignment(MVehicleSpd[11], 1);
	TextDrawColor(MVehicleSpd[11], -1);
	TextDrawBackgroundColor(MVehicleSpd[11], 255);
	TextDrawBoxColor(MVehicleSpd[11], 50);
	TextDrawUseBox(MVehicleSpd[11], 0);
	TextDrawSetProportional(MVehicleSpd[11], 1);
	TextDrawSetSelectable(MVehicleSpd[11], 0);

	MVehicleSpd[12] = TextDrawCreate(496.000000, 385.000000, "ld_drv:blkdot");
	TextDrawFont(MVehicleSpd[12], 4);
	TextDrawLetterSize(MVehicleSpd[12], 0.600000, 2.000000);
	TextDrawTextSize(MVehicleSpd[12], 24.000000, 10.000000);
	TextDrawSetOutline(MVehicleSpd[12], 1);
	TextDrawSetShadow(MVehicleSpd[12], 0);
	TextDrawAlignment(MVehicleSpd[12], 1);
	TextDrawColor(MVehicleSpd[12], -1094795570);
	TextDrawBackgroundColor(MVehicleSpd[12], 255);
	TextDrawBoxColor(MVehicleSpd[12], 50);
	TextDrawUseBox(MVehicleSpd[12], 1);
	TextDrawSetProportional(MVehicleSpd[12], 1);
	TextDrawSetSelectable(MVehicleSpd[12], 0);

	MVehicleSpd[13] = TextDrawCreate(458.000000, 385.000000, "ld_drv:blkdot");
	TextDrawFont(MVehicleSpd[13], 4);
	TextDrawLetterSize(MVehicleSpd[13], 0.600000, 2.000000);
	TextDrawTextSize(MVehicleSpd[13], 37.000000, 10.000000);
	TextDrawSetOutline(MVehicleSpd[13], 1);
	TextDrawSetShadow(MVehicleSpd[13], 0);
	TextDrawAlignment(MVehicleSpd[13], 1);
	TextDrawColor(MVehicleSpd[13], -1094795570);
	TextDrawBackgroundColor(MVehicleSpd[13], 255);
	TextDrawBoxColor(MVehicleSpd[13], 50);
	TextDrawUseBox(MVehicleSpd[13], 1);
	TextDrawSetProportional(MVehicleSpd[13], 1);
	TextDrawSetSelectable(MVehicleSpd[13], 0);

	MVehicleSpd[14] = TextDrawCreate(421.000000, 385.000000, "KM/H");
	TextDrawFont(MVehicleSpd[14], 1);
	TextDrawLetterSize(MVehicleSpd[14], 0.137500, 0.850000);
	TextDrawTextSize(MVehicleSpd[14], 400.000000, 18.000000);
	TextDrawSetOutline(MVehicleSpd[14], 0);
	TextDrawSetShadow(MVehicleSpd[14], 0);
	TextDrawAlignment(MVehicleSpd[14], 2);
	TextDrawColor(MVehicleSpd[14], -1);
	TextDrawBackgroundColor(MVehicleSpd[14], 255);
	TextDrawBoxColor(MVehicleSpd[14], 50);
	TextDrawUseBox(MVehicleSpd[14], 0);
	TextDrawSetProportional(MVehicleSpd[14], 1);
	TextDrawSetSelectable(MVehicleSpd[14], 0);
}
