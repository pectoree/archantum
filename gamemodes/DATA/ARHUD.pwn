// Archantum HUD: player-local HBE and speedometer.
new PlayerText:ArchHBE[MAX_PLAYERS][26];
new PlayerText:ArchSpeed[MAX_PLAYERS][15];
new PlayerText:Sanbabee1[MAX_PLAYERS][5];
new PlayerText:UI_STATSSAMBA[MAX_PLAYERS][32];
new bool:ArchHUDCreated[MAX_PLAYERS];
new bool:ArchSpeedVisible[MAX_PLAYERS];

forward ARHUD_Show(playerid);
forward ARHUD_Hide(playerid);
forward ARHUD_HideSpeed(playerid);
forward ARHUD_Update(playerid);
forward ARHUD_UpdateSpeed(playerid);

stock ARHUD_Reset(playerid)
{
    ArchHUDCreated[playerid]=false;
    ArchSpeedVisible[playerid]=false;
    return 1;
}
stock ARHUD_HideLegacySpeed(playerid)
{
    for(new i;i<3;i++) TextDrawHideForPlayer(playerid,FivemVehicle[i]);
    for(new i;i<15;i++) TextDrawHideForPlayer(playerid,MVehicleSpd[i]);
    TextDrawHideForPlayer(playerid,FVTimeStr);
    return 1;
}
stock ARHUD_HideLegacy(playerid)
{
    for(new i;i<14;i++) TextDrawHideForPlayer(playerid,ModernHBE[i]);
    for(new i;i<11;i++) TextDrawHideForPlayer(playerid,FivemHBEV2[i]);
    ARHUD_HideLegacySpeed(playerid);
    return 1;
}

stock ARHUD_DestroyLegacy(playerid)
{
    // Obsolete HBE: 66 player TextDraws are freed; StressRedScreen stays for sickness feedback.
    PlayerTextDrawDestroy(playerid,StressHudBox[playerid]);
    PlayerTextDrawDestroy(playerid,StressHudSTR[playerid]);
    PlayerTextDrawDestroy(playerid,StressHudLabel[playerid]);
    PlayerTextDrawDestroy(playerid,StressHudIcon[playerid]);
    PlayerTextDrawDestroy(playerid,FHStressBG[playerid]);
    PlayerTextDrawDestroy(playerid,FHStressBar[playerid]);
    PlayerTextDrawDestroy(playerid,FHStressIcon[playerid]);
    PlayerTextDrawDestroy(playerid,FHHealthBar[playerid]);
    PlayerTextDrawDestroy(playerid,FHArmorBar[playerid]);
    PlayerTextDrawDestroy(playerid,FHHungerBar[playerid]);
    PlayerTextDrawDestroy(playerid,FHThirstBar[playerid]);
    PlayerTextDrawDestroy(playerid,FHBurgerIcon[playerid]);
    PlayerTextDrawDestroy(playerid,FHDrinkIcon[playerid]);
    PlayerTextDrawDestroy(playerid,FHHealthIcon[playerid]);
    PlayerTextDrawDestroy(playerid,FHArmorIcon[playerid]);
    PlayerTextDrawDestroy(playerid,FVLocationStr[playerid]);
    PlayerTextDrawDestroy(playerid,FVDamageStr[playerid]);
    PlayerTextDrawDestroy(playerid,FVFuelStr[playerid]);
    PlayerTextDrawDestroy(playerid,FVSpeedStr[playerid]);
    PlayerTextDrawDestroy(playerid,MthirstBOX[playerid]);
    PlayerTextDrawDestroy(playerid,MhungerBOX[playerid]);
    PlayerTextDrawDestroy(playerid,MhungerSTR[playerid]);
    PlayerTextDrawDestroy(playerid,MthirstSTR[playerid]);
    PlayerTextDrawDestroy(playerid,MpidSTR[playerid]);
    PlayerTextDrawDestroy(playerid,MpmoneySTR[playerid]);
    PlayerTextDrawDestroy(playerid,MpgoldSTR[playerid]);
    PlayerTextDrawDestroy(playerid,MpnameSTR[playerid]);
    PlayerTextDrawDestroy(playerid,MVhealthTD[playerid]);
    PlayerTextDrawDestroy(playerid,MVfuelTD[playerid]);
    PlayerTextDrawDestroy(playerid,MVfuelStr[playerid]);
    PlayerTextDrawDestroy(playerid,MVhealthStr[playerid]);
    PlayerTextDrawDestroy(playerid,MVEngineOnTD[playerid]);
    PlayerTextDrawDestroy(playerid,MVEngineOffTD[playerid]);
    PlayerTextDrawDestroy(playerid,MVkompasTD[playerid]);
    PlayerTextDrawDestroy(playerid,MVlockTD[playerid]);
    PlayerTextDrawDestroy(playerid,MVnameTD[playerid]);
    PlayerTextDrawDestroy(playerid,MVspeedTD[playerid]);
    PlayerTextDrawDestroy(playerid,darah[playerid]);
    PlayerTextDrawDestroy(playerid,vest[playerid]);
    PlayerTextDrawDestroy(playerid,lapar_stats[playerid]);
    PlayerTextDrawDestroy(playerid,haus_stats[playerid]);
    for(new i;i<23;i++) PlayerTextDrawDestroy(playerid,TdByRulay[playerid][i]);
    PlayerTextDrawDestroy(playerid,bensin_stats[playerid]);
    PlayerTextDrawDestroy(playerid,km_stats[playerid]);
    return 1;
}

stock ARHUD_Create(playerid)
{
    if(ArchHUDCreated[playerid]) return 1;
    // HBE template, 26 player TextDraws.
    ArchHBE[playerid][0] = CreatePlayerTextDraw(playerid, 164.000, 353.000, "_");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][0], 26.000, 37.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][0], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][0], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][0], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][0], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][0], 5);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][0], 0);
    PlayerTextDrawSetPreviewModel(playerid, ArchHBE[playerid][0], 2751);
    PlayerTextDrawSetPreviewRot(playerid, ArchHBE[playerid][0], -85.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehCol(playerid, ArchHBE[playerid][0], 0, 0);

    ArchHBE[playerid][1] = CreatePlayerTextDraw(playerid, 167.000, 357.000, "_");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][1], 20.000, 30.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][1], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][1], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][1], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][1], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][1], 5);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][1], 0);
    PlayerTextDrawSetPreviewModel(playerid, ArchHBE[playerid][1], 2751);
    PlayerTextDrawSetPreviewRot(playerid, ArchHBE[playerid][1], -85.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehCol(playerid, ArchHBE[playerid][1], 0, 0);

    ArchHBE[playerid][2] = CreatePlayerTextDraw(playerid, 185.000, 379.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][2], 57.000, 3.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][2], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][2], 0x1A2430FF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][2], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][2], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][2], 4);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][2], 1);

    ArchHBE[playerid][3] = CreatePlayerTextDraw(playerid, 185.000, 379.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][3], 57.000, 3.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][3], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][3], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][3], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][3], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][3], 4);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][3], 1);

    ArchHBE[playerid][4] = CreatePlayerTextDraw(playerid, 164.000, 376.000, "_");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][4], 26.000, 37.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][4], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][4], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][4], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][4], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][4], 5);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][4], 0);
    PlayerTextDrawSetPreviewModel(playerid, ArchHBE[playerid][4], 2751);
    PlayerTextDrawSetPreviewRot(playerid, ArchHBE[playerid][4], -85.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehCol(playerid, ArchHBE[playerid][4], 0, 0);

    ArchHBE[playerid][5] = CreatePlayerTextDraw(playerid, 167.000, 380.000, "_");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][5], 20.000, 30.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][5], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][5], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][5], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][5], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][5], 5);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][5], 0);
    PlayerTextDrawSetPreviewModel(playerid, ArchHBE[playerid][5], 2751);
    PlayerTextDrawSetPreviewRot(playerid, ArchHBE[playerid][5], -85.000, 0.000, 0.000, 1.000);
    PlayerTextDrawSetPreviewVehCol(playerid, ArchHBE[playerid][5], 0, 0);

    ArchHBE[playerid][6] = CreatePlayerTextDraw(playerid, 185.000, 404.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][6], 57.000, 3.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][6], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][6], 0x1A2430FF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][6], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][6], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][6], 4);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][6], 1);

    ArchHBE[playerid][7] = CreatePlayerTextDraw(playerid, 185.000, 404.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][7], 57.000, 3.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][7], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][7], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][7], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][7], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][7], 4);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][7], 1);

    ArchHBE[playerid][8] = CreatePlayerTextDraw(playerid, 176.000, 405.000, "_");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][8], 26.000, 37.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][8], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][8], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][8], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][8], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][8], 5);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][8], 0);
    PlayerTextDrawSetPreviewModel(playerid, ArchHBE[playerid][8], 2751);
    PlayerTextDrawSetPreviewRot(playerid, ArchHBE[playerid][8], -85.000, 0.000, 31.000, 1.000);
    PlayerTextDrawSetPreviewVehCol(playerid, ArchHBE[playerid][8], 0, 0);

    ArchHBE[playerid][9] = CreatePlayerTextDraw(playerid, 179.000, 409.000, "_");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][9], 20.000, 30.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][9], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][9], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][9], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][9], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][9], 5);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][9], 0);
    PlayerTextDrawSetPreviewModel(playerid, ArchHBE[playerid][9], 2751);
    PlayerTextDrawSetPreviewRot(playerid, ArchHBE[playerid][9], -85.000, 0.000, 31.000, 1.000);
    PlayerTextDrawSetPreviewVehCol(playerid, ArchHBE[playerid][9], 0, 0);

    ArchHBE[playerid][10] = CreatePlayerTextDraw(playerid, 199.000, 405.000, "_");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][10], 26.000, 37.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][10], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][10], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][10], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][10], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][10], 5);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][10], 0);
    PlayerTextDrawSetPreviewModel(playerid, ArchHBE[playerid][10], 2751);
    PlayerTextDrawSetPreviewRot(playerid, ArchHBE[playerid][10], -85.000, 0.000, 31.000, 1.000);
    PlayerTextDrawSetPreviewVehCol(playerid, ArchHBE[playerid][10], 0, 0);

    ArchHBE[playerid][11] = CreatePlayerTextDraw(playerid, 202.000, 409.000, "_");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][11], 20.000, 30.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][11], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][11], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][11], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][11], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][11], 5);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][11], 0);
    PlayerTextDrawSetPreviewModel(playerid, ArchHBE[playerid][11], 2751);
    PlayerTextDrawSetPreviewRot(playerid, ArchHBE[playerid][11], -85.000, 0.000, 31.000, 1.000);
    PlayerTextDrawSetPreviewVehCol(playerid, ArchHBE[playerid][11], 0, 0);

    ArchHBE[playerid][12] = CreatePlayerTextDraw(playerid, 221.000, 406.000, "_");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][12], 26.000, 37.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][12], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][12], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][12], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][12], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][12], 5);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][12], 0);
    PlayerTextDrawSetPreviewModel(playerid, ArchHBE[playerid][12], 2751);
    PlayerTextDrawSetPreviewRot(playerid, ArchHBE[playerid][12], -85.000, 0.000, 31.000, 1.000);
    PlayerTextDrawSetPreviewVehCol(playerid, ArchHBE[playerid][12], 0, 0);

    ArchHBE[playerid][13] = CreatePlayerTextDraw(playerid, 224.000, 410.000, "_");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][13], 20.000, 30.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][13], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][13], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][13], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][13], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][13], 5);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][13], 0);
    PlayerTextDrawSetPreviewModel(playerid, ArchHBE[playerid][13], 2751);
    PlayerTextDrawSetPreviewRot(playerid, ArchHBE[playerid][13], -85.000, 0.000, 31.000, 1.000);
    PlayerTextDrawSetPreviewVehCol(playerid, ArchHBE[playerid][13], 0, 0);

    ArchHBE[playerid][14] = CreatePlayerTextDraw(playerid, 173.000, 370.000, "HUD:radar_girlfriend");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][14], 8.000, 9.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][14], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][14], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][14], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][14], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][14], 4);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][14], 1);

    ArchHBE[playerid][15] = CreatePlayerTextDraw(playerid, 173.000, 391.000, "HUD:radar_tshirt");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][15], 8.000, 10.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][15], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][15], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][15], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][15], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][15], 4);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][15], 1);

    ArchHBE[playerid][16] = CreatePlayerTextDraw(playerid, 186.000, 400.000, "HUD:radar_burgerShot");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][16], 7.000, 6.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][16], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][16], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][16], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][16], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][16], 4);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][16], 1);

    ArchHBE[playerid][17] = CreatePlayerTextDraw(playerid, 209.000, 399.000, "HUD:radar_diner");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][17], 7.000, 8.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][17], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][17], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][17], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][17], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][17], 4);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][17], 1);

    ArchHBE[playerid][18] = CreatePlayerTextDraw(playerid, 231.000, 399.000, "HUD:radar_waypoint");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][18], 8.000, 11.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][18], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][18], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][18], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][18], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][18], 4);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][18], 1);

    ArchHBE[playerid][19] = CreatePlayerTextDraw(playerid, 187.000, 369.000, "Health");
    PlayerTextDrawLetterSize(playerid, ArchHBE[playerid][19], 0.170, 0.899);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][19], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][19], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][19], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][19], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][19], 1);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][19], 1);

    ArchHBE[playerid][20] = CreatePlayerTextDraw(playerid, 186.000, 395.000, "Armor");
    PlayerTextDrawLetterSize(playerid, ArchHBE[playerid][20], 0.170, 0.899);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][20], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][20], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][20], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][20], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][20], 1);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][20], 1);

    ArchHBE[playerid][21] = CreatePlayerTextDraw(playerid, 234.000, 371.000, "100");
    PlayerTextDrawLetterSize(playerid, ArchHBE[playerid][21], 0.150, 0.699);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][21], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][21], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][21], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][21], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][21], 1);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][21], 1);

    ArchHBE[playerid][22] = CreatePlayerTextDraw(playerid, 234.000, 397.000, "100");
    PlayerTextDrawLetterSize(playerid, ArchHBE[playerid][22], 0.150, 0.699);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][22], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][22], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][22], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][22], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][22], 1);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][22], 1);

    ArchHBE[playerid][23] = CreatePlayerTextDraw(playerid, 186.000, 421.000, "100");
    PlayerTextDrawLetterSize(playerid, ArchHBE[playerid][23], 0.150, 0.699);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][23], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][23], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][23], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][23], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][23], 1);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][23], 1);

    ArchHBE[playerid][24] = CreatePlayerTextDraw(playerid, 209.000, 422.000, "100");
    PlayerTextDrawLetterSize(playerid, ArchHBE[playerid][24], 0.150, 0.699);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][24], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][24], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][24], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][24], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][24], 1);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][24], 1);

    ArchHBE[playerid][25] = CreatePlayerTextDraw(playerid, 231.000, 422.000, "100");
    PlayerTextDrawLetterSize(playerid, ArchHBE[playerid][25], 0.150, 0.699);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][25], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][25], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][25], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][25], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][25], 1);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][25], 1);
// Speedometer template, 15 player TextDraws.
    ArchSpeed[playerid][0] = CreatePlayerTextDraw(playerid, 483.000, 367.000, "0");
    PlayerTextDrawLetterSize(playerid, ArchSpeed[playerid][0], 0.418, 3.198);
    PlayerTextDrawAlignment(playerid, ArchSpeed[playerid][0], 1);
    PlayerTextDrawColor(playerid, ArchSpeed[playerid][0], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchSpeed[playerid][0], 1);
    PlayerTextDrawSetOutline(playerid, ArchSpeed[playerid][0], 1);
    PlayerTextDrawBackgroundColor(playerid, ArchSpeed[playerid][0], 14147363);
    PlayerTextDrawFont(playerid, ArchSpeed[playerid][0], 1);
    PlayerTextDrawSetProportional(playerid, ArchSpeed[playerid][0], 1);
    ArchSpeed[playerid][1] = CreatePlayerTextDraw(playerid, 505.000, 355.000, "KM/H");
    PlayerTextDrawLetterSize(playerid, ArchSpeed[playerid][1], 0.319, 1.498);
    PlayerTextDrawAlignment(playerid, ArchSpeed[playerid][1], 1);
    PlayerTextDrawColor(playerid, ArchSpeed[playerid][1], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchSpeed[playerid][1], 1);
    PlayerTextDrawSetOutline(playerid, ArchSpeed[playerid][1], 1);
    PlayerTextDrawBackgroundColor(playerid, ArchSpeed[playerid][1], 14147363);
    PlayerTextDrawFont(playerid, ArchSpeed[playerid][1], 1);
    PlayerTextDrawSetProportional(playerid, ArchSpeed[playerid][1], 1);
    ArchSpeed[playerid][2] = CreatePlayerTextDraw(playerid, 561.000, 407.000, "F");
    PlayerTextDrawLetterSize(playerid, ArchSpeed[playerid][2], 0.609, 3.299);
    PlayerTextDrawTextSize(playerid, ArchSpeed[playerid][2], -4.000, -4.000);
    PlayerTextDrawAlignment(playerid, ArchSpeed[playerid][2], 1);
    PlayerTextDrawColor(playerid, ArchSpeed[playerid][2], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchSpeed[playerid][2], 1);
    PlayerTextDrawSetOutline(playerid, ArchSpeed[playerid][2], 1);
    PlayerTextDrawBackgroundColor(playerid, ArchSpeed[playerid][2], 14147363);
    PlayerTextDrawFont(playerid, ArchSpeed[playerid][2], 1);
    PlayerTextDrawSetProportional(playerid, ArchSpeed[playerid][2], 1);
    ArchSpeed[playerid][3] = CreatePlayerTextDraw(playerid, 584.000, 408.000, "H");
    PlayerTextDrawLetterSize(playerid, ArchSpeed[playerid][3], 0.539, 2.999);
    PlayerTextDrawAlignment(playerid, ArchSpeed[playerid][3], 1);
    PlayerTextDrawColor(playerid, ArchSpeed[playerid][3], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchSpeed[playerid][3], 1);
    PlayerTextDrawSetOutline(playerid, ArchSpeed[playerid][3], 1);
    PlayerTextDrawBackgroundColor(playerid, ArchSpeed[playerid][3], 14147363);
    PlayerTextDrawFont(playerid, ArchSpeed[playerid][3], 1);
    PlayerTextDrawSetProportional(playerid, ArchSpeed[playerid][3], 1);
    ArchSpeed[playerid][4] = CreatePlayerTextDraw(playerid, 555.000, 352.000, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, ArchSpeed[playerid][4], 20.000, 86.000);
    PlayerTextDrawAlignment(playerid, ArchSpeed[playerid][4], 1);
    PlayerTextDrawColor(playerid, ArchSpeed[playerid][4], 0x101720FF);
    PlayerTextDrawSetShadow(playerid, ArchSpeed[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, ArchSpeed[playerid][4], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchSpeed[playerid][4], 255);
    PlayerTextDrawFont(playerid, ArchSpeed[playerid][4], 4);
    PlayerTextDrawSetProportional(playerid, ArchSpeed[playerid][4], 1);
    ArchSpeed[playerid][5] = CreatePlayerTextDraw(playerid, 579.000, 358.000, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, ArchSpeed[playerid][5], 20.000, 80.000);
    PlayerTextDrawAlignment(playerid, ArchSpeed[playerid][5], 1);
    PlayerTextDrawColor(playerid, ArchSpeed[playerid][5], 0x101720FF);
    PlayerTextDrawSetShadow(playerid, ArchSpeed[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, ArchSpeed[playerid][5], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchSpeed[playerid][5], 255);
    PlayerTextDrawFont(playerid, ArchSpeed[playerid][5], 4);
    PlayerTextDrawSetProportional(playerid, ArchSpeed[playerid][5], 1);
    ArchSpeed[playerid][6] = CreatePlayerTextDraw(playerid, 557.000, 355.000, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, ArchSpeed[playerid][6], 16.000, 80.000);
    PlayerTextDrawAlignment(playerid, ArchSpeed[playerid][6], 1);
    PlayerTextDrawColor(playerid, ArchSpeed[playerid][6], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchSpeed[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, ArchSpeed[playerid][6], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchSpeed[playerid][6], 255);
    PlayerTextDrawFont(playerid, ArchSpeed[playerid][6], 4);
    PlayerTextDrawSetProportional(playerid, ArchSpeed[playerid][6], 1);
    ArchSpeed[playerid][7] = CreatePlayerTextDraw(playerid, 581.000, 360.000, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, ArchSpeed[playerid][7], 16.000, 75.000);
    PlayerTextDrawAlignment(playerid, ArchSpeed[playerid][7], 1);
    PlayerTextDrawColor(playerid, ArchSpeed[playerid][7], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchSpeed[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, ArchSpeed[playerid][7], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchSpeed[playerid][7], 255);
    PlayerTextDrawFont(playerid, ArchSpeed[playerid][7], 4);
    PlayerTextDrawSetProportional(playerid, ArchSpeed[playerid][7], 1);
    ArchSpeed[playerid][8] = CreatePlayerTextDraw(playerid, 584.000, 331.000, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, ArchSpeed[playerid][8], 8.000, 24.000);
    PlayerTextDrawAlignment(playerid, ArchSpeed[playerid][8], 1);
    PlayerTextDrawColor(playerid, ArchSpeed[playerid][8], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchSpeed[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, ArchSpeed[playerid][8], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchSpeed[playerid][8], 255);
    PlayerTextDrawFont(playerid, ArchSpeed[playerid][8], 4);
    PlayerTextDrawSetProportional(playerid, ArchSpeed[playerid][8], 1);
    ArchSpeed[playerid][9] = CreatePlayerTextDraw(playerid, 586.000, 334.000, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, ArchSpeed[playerid][9], 5.000, 7.000);
    PlayerTextDrawAlignment(playerid, ArchSpeed[playerid][9], 1);
    PlayerTextDrawColor(playerid, ArchSpeed[playerid][9], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchSpeed[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, ArchSpeed[playerid][9], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchSpeed[playerid][9], 255);
    PlayerTextDrawFont(playerid, ArchSpeed[playerid][9], 4);
    PlayerTextDrawSetProportional(playerid, ArchSpeed[playerid][9], 1);
    ArchSpeed[playerid][10] = CreatePlayerTextDraw(playerid, 584.000, 328.000, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, ArchSpeed[playerid][10], 2.000, 12.000);
    PlayerTextDrawAlignment(playerid, ArchSpeed[playerid][10], 1);
    PlayerTextDrawColor(playerid, ArchSpeed[playerid][10], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchSpeed[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, ArchSpeed[playerid][10], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchSpeed[playerid][10], 255);
    PlayerTextDrawFont(playerid, ArchSpeed[playerid][10], 4);
    PlayerTextDrawSetProportional(playerid, ArchSpeed[playerid][10], 1);
    ArchSpeed[playerid][11] = CreatePlayerTextDraw(playerid, 592.000, 336.000, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, ArchSpeed[playerid][11], 2.000, 11.000);
    PlayerTextDrawAlignment(playerid, ArchSpeed[playerid][11], 1);
    PlayerTextDrawColor(playerid, ArchSpeed[playerid][11], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchSpeed[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, ArchSpeed[playerid][11], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchSpeed[playerid][11], 255);
    PlayerTextDrawFont(playerid, ArchSpeed[playerid][11], 4);
    PlayerTextDrawSetProportional(playerid, ArchSpeed[playerid][11], 1);
    ArchSpeed[playerid][12] = CreatePlayerTextDraw(playerid, 479.000, 427.000, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, ArchSpeed[playerid][12], 69.000, 4.000);
    PlayerTextDrawAlignment(playerid, ArchSpeed[playerid][12], 1);
    PlayerTextDrawColor(playerid, ArchSpeed[playerid][12], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchSpeed[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, ArchSpeed[playerid][12], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchSpeed[playerid][12], 255);
    PlayerTextDrawFont(playerid, ArchSpeed[playerid][12], 4);
    PlayerTextDrawSetProportional(playerid, ArchSpeed[playerid][12], 1);
    ArchSpeed[playerid][13] = CreatePlayerTextDraw(playerid, 479.000, 414.000, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, ArchSpeed[playerid][13], 58.000, 4.000);
    PlayerTextDrawAlignment(playerid, ArchSpeed[playerid][13], 1);
    PlayerTextDrawColor(playerid, ArchSpeed[playerid][13], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchSpeed[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, ArchSpeed[playerid][13], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchSpeed[playerid][13], 255);
    PlayerTextDrawFont(playerid, ArchSpeed[playerid][13], 4);
    PlayerTextDrawSetProportional(playerid, ArchSpeed[playerid][13], 1);
    ArchSpeed[playerid][14] = CreatePlayerTextDraw(playerid, 479.000, 398.000, "LD_BUM:blkdot");
    PlayerTextDrawTextSize(playerid, ArchSpeed[playerid][14], 42.000, 4.000);
    PlayerTextDrawAlignment(playerid, ArchSpeed[playerid][14], 1);
    PlayerTextDrawColor(playerid, ArchSpeed[playerid][14], 0x101720FF);
    PlayerTextDrawSetShadow(playerid, ArchSpeed[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, ArchSpeed[playerid][14], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchSpeed[playerid][14], 255);
    PlayerTextDrawFont(playerid, ArchSpeed[playerid][14], 4);
    PlayerTextDrawSetProportional(playerid, ArchSpeed[playerid][14], 1);
    Sanbabee1[playerid][0] = CreatePlayerTextDraw(playerid, 318.000, 21.000, "-");
    PlayerTextDrawLetterSize(playerid, Sanbabee1[playerid][0], 2.119, 3.799);
    PlayerTextDrawAlignment(playerid, Sanbabee1[playerid][0], 2);
    PlayerTextDrawColor(playerid, Sanbabee1[playerid][0], 12582911);
    PlayerTextDrawSetShadow(playerid, Sanbabee1[playerid][0], 1);
    PlayerTextDrawSetOutline(playerid, Sanbabee1[playerid][0], 1);
    PlayerTextDrawBackgroundColor(playerid, Sanbabee1[playerid][0], 12582911);
    PlayerTextDrawFont(playerid, Sanbabee1[playerid][0], 1);
    PlayerTextDrawSetProportional(playerid, Sanbabee1[playerid][0], 1);

    Sanbabee1[playerid][1] = CreatePlayerTextDraw(playerid, 330.000, 51.000, "A L T E R");
    PlayerTextDrawLetterSize(playerid, Sanbabee1[playerid][1], 0.329, 1.799);
    PlayerTextDrawAlignment(playerid, Sanbabee1[playerid][1], 2);
    PlayerTextDrawColor(playerid, Sanbabee1[playerid][1], 12582911);
    PlayerTextDrawSetShadow(playerid, Sanbabee1[playerid][1], 1);
    PlayerTextDrawSetOutline(playerid, Sanbabee1[playerid][1], 1);
    PlayerTextDrawBackgroundColor(playerid, Sanbabee1[playerid][1], 384101601);
    PlayerTextDrawFont(playerid, Sanbabee1[playerid][1], 2);
    PlayerTextDrawSetProportional(playerid, Sanbabee1[playerid][1], 1);

    Sanbabee1[playerid][2] = CreatePlayerTextDraw(playerid, 341.000, 13.000, "\\");
    PlayerTextDrawLetterSize(playerid, Sanbabee1[playerid][2], 1.369, 2.399);
    PlayerTextDrawAlignment(playerid, Sanbabee1[playerid][2], 2);
    PlayerTextDrawColor(playerid, Sanbabee1[playerid][2], 12582911);
    PlayerTextDrawSetShadow(playerid, Sanbabee1[playerid][2], 1);
    PlayerTextDrawSetOutline(playerid, Sanbabee1[playerid][2], 1);
    PlayerTextDrawBackgroundColor(playerid, Sanbabee1[playerid][2], 12582911);
    PlayerTextDrawFont(playerid, Sanbabee1[playerid][2], 1);
    PlayerTextDrawSetProportional(playerid, Sanbabee1[playerid][2], 1);

    Sanbabee1[playerid][3] = CreatePlayerTextDraw(playerid, 332.000, 15.000, "/");
    PlayerTextDrawLetterSize(playerid, Sanbabee1[playerid][3], 0.879, 1.999);
    PlayerTextDrawAlignment(playerid, Sanbabee1[playerid][3], 2);
    PlayerTextDrawColor(playerid, Sanbabee1[playerid][3], 12582911);
    PlayerTextDrawSetShadow(playerid, Sanbabee1[playerid][3], 1);
    PlayerTextDrawSetOutline(playerid, Sanbabee1[playerid][3], 1);
    PlayerTextDrawBackgroundColor(playerid, Sanbabee1[playerid][3], 12582911);
    PlayerTextDrawFont(playerid, Sanbabee1[playerid][3], 1);
    PlayerTextDrawSetProportional(playerid, Sanbabee1[playerid][3], 1);

    Sanbabee1[playerid][4] = CreatePlayerTextDraw(playerid, 319.000, 7.000, "/");
    PlayerTextDrawLetterSize(playerid, Sanbabee1[playerid][4], 1.399, 4.799);
    PlayerTextDrawAlignment(playerid, Sanbabee1[playerid][4], 2);
    PlayerTextDrawColor(playerid, Sanbabee1[playerid][4], 12582911);
    PlayerTextDrawSetShadow(playerid, Sanbabee1[playerid][4], 1);
    PlayerTextDrawSetOutline(playerid, Sanbabee1[playerid][4], 1);
    PlayerTextDrawBackgroundColor(playerid, Sanbabee1[playerid][4], 12582911);
    PlayerTextDrawFont(playerid, Sanbabee1[playerid][4], 2);
    PlayerTextDrawSetProportional(playerid, Sanbabee1[playerid][4], 1);

    UI_STATSSAMBA[playerid][0] = CreatePlayerTextDraw(playerid, 534.000000, 152.000000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][0], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][0], 88.000000, 21.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][0], 0x0A1118D0);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][0], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][0], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][0], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][0], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][0], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][0], 0);

    UI_STATSSAMBA[playerid][1] = CreatePlayerTextDraw(playerid, 534.000000, 152.000000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][1], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][1], 2.500000, 21.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][1], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][1], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][1], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][1], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][1], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][1], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][1], 0);

    UI_STATSSAMBA[playerid][2] = CreatePlayerTextDraw(playerid, 540.000000, 153.500000, "Nama");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][2], 1);
    PlayerTextDrawLetterSize(playerid, UI_STATSSAMBA[playerid][2], 0.145000, 0.780000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][2], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][2], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][2], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][2], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][2], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][2], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][2], 0);

    UI_STATSSAMBA[playerid][3] = CreatePlayerTextDraw(playerid, 540.000000, 161.500000, "Babe_Elboseng");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][3], 1);
    PlayerTextDrawLetterSize(playerid, UI_STATSSAMBA[playerid][3], 0.165000, 0.880000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][3], 0xFFFFFFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][3], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][3], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][3], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][3], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][3], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][3], 0);

    UI_STATSSAMBA[playerid][4] = CreatePlayerTextDraw(playerid, 610.500000, 154.000000, "LD_BEAT:chit");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][4], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][4], 7.000000, 7.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][4], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][4], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][4], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][4], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][4], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][4], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][4], 0);

    UI_STATSSAMBA[playerid][5] = CreatePlayerTextDraw(playerid, 607.500000, 160.500000, "LD_BEAT:chit");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][5], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][5], 13.000000, 11.500000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][5], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][5], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][5], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][5], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][5], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][5], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][5], 0);

    UI_STATSSAMBA[playerid][6] = CreatePlayerTextDraw(playerid, 606.500000, 167.500000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][6], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][6], 15.000000, 5.500000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][6], 0x0A1118FF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][6], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][6], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][6], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][6], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][6], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][6], 0);

    UI_STATSSAMBA[playerid][7] = CreatePlayerTextDraw(playerid, 623.500000, 155.000000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][7], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][7], 1.500000, 15.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][7], 0x00E5FF66);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][7], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][7], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][7], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][7], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][7], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][7], 0);


    UI_STATSSAMBA[playerid][8] = CreatePlayerTextDraw(playerid, 534.000000, 177.000000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][8], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][8], 88.000000, 21.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][8], 0x0A1118D0);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][8], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][8], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][8], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][8], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][8], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][8], 0);

    UI_STATSSAMBA[playerid][9] = CreatePlayerTextDraw(playerid, 534.000000, 177.000000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][9], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][9], 2.500000, 21.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][9], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][9], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][9], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][9], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][9], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][9], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][9], 0);

    UI_STATSSAMBA[playerid][10] = CreatePlayerTextDraw(playerid, 540.000000, 178.500000, "Jobs");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][10], 1);
    PlayerTextDrawLetterSize(playerid, UI_STATSSAMBA[playerid][10], 0.145000, 0.780000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][10], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][10], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][10], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][10], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][10], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][10], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][10], 0);

    UI_STATSSAMBA[playerid][11] = CreatePlayerTextDraw(playerid, 540.000000, 186.500000, "Pengangguran");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][11], 1);
    PlayerTextDrawLetterSize(playerid, UI_STATSSAMBA[playerid][11], 0.165000, 0.880000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][11], 0xFFFFFFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][11], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][11], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][11], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][11], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][11], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][11], 0);

    UI_STATSSAMBA[playerid][12] = CreatePlayerTextDraw(playerid, 610.500000, 180.500000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][12], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][12], 6.000000, 2.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][12], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][12], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][12], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][12], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][12], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][12], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][12], 0);

    UI_STATSSAMBA[playerid][13] = CreatePlayerTextDraw(playerid, 606.500000, 182.500000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][13], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][13], 14.000000, 11.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][13], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][13], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][13], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][13], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][13], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][13], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][13], 0);

    UI_STATSSAMBA[playerid][14] = CreatePlayerTextDraw(playerid, 613.500000, 180.500000, "v");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][14], 1);
    PlayerTextDrawLetterSize(playerid, UI_STATSSAMBA[playerid][14], 0.360000, 1.050000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][14], 0x0A1118FF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][14], 2);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][14], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][14], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][14], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][14], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][14], 0);

    UI_STATSSAMBA[playerid][15] = CreatePlayerTextDraw(playerid, 623.500000, 180.000000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][15], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][15], 1.500000, 15.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][15], 0x00E5FF66);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][15], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][15], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][15], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][15], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][15], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][15], 0);


    UI_STATSSAMBA[playerid][16] = CreatePlayerTextDraw(playerid, 534.000000, 202.000000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][16], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][16], 88.000000, 21.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][16], 0x0A1118D0);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][16], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][16], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][16], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][16], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][16], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][16], 0);

    UI_STATSSAMBA[playerid][17] = CreatePlayerTextDraw(playerid, 534.000000, 202.000000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][17], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][17], 2.500000, 21.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][17], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][17], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][17], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][17], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][17], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][17], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][17], 0);

    UI_STATSSAMBA[playerid][18] = CreatePlayerTextDraw(playerid, 540.000000, 203.500000, "Ping");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][18], 1);
    PlayerTextDrawLetterSize(playerid, UI_STATSSAMBA[playerid][18], 0.145000, 0.780000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][18], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][18], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][18], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][18], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][18], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][18], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][18], 0);

    UI_STATSSAMBA[playerid][19] = CreatePlayerTextDraw(playerid, 540.000000, 211.500000, "18");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][19], 1);
    PlayerTextDrawLetterSize(playerid, UI_STATSSAMBA[playerid][19], 0.165000, 0.880000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][19], 0xFFFFFFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][19], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][19], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][19], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][19], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][19], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][19], 0);

    UI_STATSSAMBA[playerid][20] = CreatePlayerTextDraw(playerid, 607.500000, 214.000000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][20], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][20], 3.000000, 5.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][20], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][20], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][20], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][20], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][20], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][20], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][20], 0);

    UI_STATSSAMBA[playerid][21] = CreatePlayerTextDraw(playerid, 612.000000, 210.500000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][21], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][21], 3.000000, 8.500000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][21], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][21], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][21], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][21], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][21], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][21], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][21], 0);

    UI_STATSSAMBA[playerid][22] = CreatePlayerTextDraw(playerid, 616.500000, 206.500000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][22], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][22], 3.000000, 12.500000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][22], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][22], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][22], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][22], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][22], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][22], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][22], 0);

    UI_STATSSAMBA[playerid][23] = CreatePlayerTextDraw(playerid, 623.500000, 205.000000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][23], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][23], 1.500000, 15.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][23], 0x00E5FF66);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][23], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][23], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][23], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][23], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][23], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][23], 0);


    UI_STATSSAMBA[playerid][24] = CreatePlayerTextDraw(playerid, 534.000000, 227.000000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][24], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][24], 88.000000, 21.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][24], 0x0A1118D0);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][24], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][24], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][24], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][24], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][24], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][24], 0);

    UI_STATSSAMBA[playerid][25] = CreatePlayerTextDraw(playerid, 534.000000, 227.000000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][25], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][25], 2.500000, 21.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][25], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][25], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][25], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][25], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][25], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][25], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][25], 0);

    UI_STATSSAMBA[playerid][26] = CreatePlayerTextDraw(playerid, 540.000000, 228.500000, "Time");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][26], 1);
    PlayerTextDrawLetterSize(playerid, UI_STATSSAMBA[playerid][26], 0.145000, 0.780000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][26], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][26], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][26], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][26], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][26], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][26], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][26], 0);

    UI_STATSSAMBA[playerid][27] = CreatePlayerTextDraw(playerid, 540.000000, 236.500000, "20:28");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][27], 1);
    PlayerTextDrawLetterSize(playerid, UI_STATSSAMBA[playerid][27], 0.165000, 0.880000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][27], 0xFFFFFFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][27], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][27], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][27], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][27], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][27], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][27], 0);

    UI_STATSSAMBA[playerid][28] = CreatePlayerTextDraw(playerid, 606.500000, 230.500000, "LD_BEAT:chit");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][28], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][28], 14.000000, 14.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][28], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][28], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][28], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][28], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][28], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][28], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][28], 0);

    UI_STATSSAMBA[playerid][29] = CreatePlayerTextDraw(playerid, 608.500000, 232.500000, "LD_BEAT:chit");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][29], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][29], 10.000000, 10.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][29], 0x0A1118FF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][29], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][29], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][29], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][29], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][29], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][29], 0);

    UI_STATSSAMBA[playerid][30] = CreatePlayerTextDraw(playerid, 611.500000, 232.500000, "/");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][30], 1);
    PlayerTextDrawLetterSize(playerid, UI_STATSSAMBA[playerid][30], 0.260000, 0.900000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][30], 0x00E5FFFF);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][30], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][30], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][30], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][30], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][30], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][30], 0);

    UI_STATSSAMBA[playerid][31] = CreatePlayerTextDraw(playerid, 623.500000, 230.000000, "LD_SPAC:white");
    PlayerTextDrawFont(playerid, UI_STATSSAMBA[playerid][31], 4);
    PlayerTextDrawTextSize(playerid, UI_STATSSAMBA[playerid][31], 1.500000, 15.000000);
    PlayerTextDrawColor(playerid, UI_STATSSAMBA[playerid][31], 0x00E5FF66);
    PlayerTextDrawAlignment(playerid, UI_STATSSAMBA[playerid][31], 1);
    PlayerTextDrawSetOutline(playerid, UI_STATSSAMBA[playerid][31], 0);
    PlayerTextDrawSetShadow(playerid, UI_STATSSAMBA[playerid][31], 0);
    PlayerTextDrawBackgroundColor(playerid, UI_STATSSAMBA[playerid][31], 255);
    PlayerTextDrawSetProportional(playerid, UI_STATSSAMBA[playerid][31], 1);
    PlayerTextDrawSetSelectable(playerid, UI_STATSSAMBA[playerid][31], 0);
    ArchHUDCreated[playerid]=true;
    ARHUD_HideLegacy(playerid);
    ARHUD_DestroyLegacy(playerid);
    for(new i;i<26;i++) PlayerTextDrawHide(playerid,ArchHBE[playerid][i]);
    for(new i;i<15;i++) PlayerTextDrawHide(playerid,ArchSpeed[playerid][i]);
    return 1;
}
stock ARHUD_Show(playerid)
{
    if(!ArchHUDCreated[playerid]) return 0;
    if(pData[playerid][pHBEMode]<=0) return ARHUD_Hide(playerid);
    ARHUD_HideLegacy(playerid);
    for(new i;i<26;i++) PlayerTextDrawShow(playerid,ArchHBE[playerid][i]);
    for(new i;i<5;i++) PlayerTextDrawShow(playerid,Sanbabee1[playerid][i]);
    for(new i;i<32;i++) PlayerTextDrawShow(playerid,UI_STATSSAMBA[playerid][i]);
    TextDrawShowForPlayer(playerid,TextDate);
    TextDrawShowForPlayer(playerid,TextTime);
    ARHUD_Update(playerid);
    return 1;
}
stock ARHUD_Hide(playerid)
{
    if(ArchHUDCreated[playerid])
    {
        for(new i;i<26;i++) PlayerTextDrawHide(playerid,ArchHBE[playerid][i]);
        for(new i;i<5;i++) PlayerTextDrawHide(playerid,Sanbabee1[playerid][i]);
        for(new i;i<32;i++) PlayerTextDrawHide(playerid,UI_STATSSAMBA[playerid][i]);
    }
    ARHUD_HideSpeed(playerid);
    TextDrawHideForPlayer(playerid,TextDate);
    TextDrawHideForPlayer(playerid,TextTime);
    return 1;
}
stock ARHUD_Update(playerid)
{
    if(!ArchHUDCreated[playerid] || !IsPlayerConnected(playerid)) return 0;
    if(!pData[playerid][IsLoggedIn] || pData[playerid][pHBEMode]<=0) return ARHUD_Hide(playerid);
    new Float:health,Float:armour;
    GetPlayerHealth(playerid,health);
    GetPlayerArmour(playerid,armour);
    if(health<0.0) health=0.0;
    if(health>100.0) health=100.0;
    if(armour<0.0) armour=0.0;
    if(armour>100.0) armour=100.0;
    new hp=floatround(health),ap=floatround(armour);
    new hunger=pData[playerid][pHunger],thirst=pData[playerid][pEnergy],stress=pData[playerid][pStress];
    if(hunger<0) hunger=0; else if(hunger>100) hunger=100;
    if(thirst<0) thirst=0; else if(thirst>100) thirst=100;
    if(stress<0) stress=0; else if(stress>100) stress=100;
    new value[8];
    format(value,sizeof(value),"%d",hp);
    PlayerTextDrawSetString(playerid,ArchHBE[playerid][21],value);
    format(value,sizeof(value),"%d",ap);
    PlayerTextDrawSetString(playerid,ArchHBE[playerid][22],value);
    format(value,sizeof(value),"%d",hunger);
    PlayerTextDrawSetString(playerid,ArchHBE[playerid][23],value);
    format(value,sizeof(value),"%d",thirst);
    PlayerTextDrawSetString(playerid,ArchHBE[playerid][24],value);
    format(value,sizeof(value),"%d",stress);
    PlayerTextDrawSetString(playerid,ArchHBE[playerid][25],value);
    PlayerTextDrawTextSize(playerid,ArchHBE[playerid][3],57.0*float(hp)/100.0,3.0);
    PlayerTextDrawSetString(playerid,UI_STATSSAMBA[playerid][3],pData[playerid][pName]);
    new statsValue[64], jobLabel[32], hour, minute, second;
    if(pData[playerid][pJob] > 0)
        format(jobLabel,sizeof(jobLabel),"Pekerjaan #%d",pData[playerid][pJob]);
    else if(pData[playerid][pJob2] > 0)
        format(jobLabel,sizeof(jobLabel),"Pekerjaan #%d",pData[playerid][pJob2]);
    else
        format(jobLabel,sizeof(jobLabel),"Pengangguran");
    PlayerTextDrawSetString(playerid,UI_STATSSAMBA[playerid][11],jobLabel);
    format(statsValue,sizeof(statsValue),"%d",GetPlayerPing(playerid));
    PlayerTextDrawSetString(playerid,UI_STATSSAMBA[playerid][19],statsValue);
    gettime(hour,minute,second);
    format(statsValue,sizeof(statsValue),"%02d:%02d",hour,minute);
    PlayerTextDrawSetString(playerid,UI_STATSSAMBA[playerid][27],statsValue);
    PlayerTextDrawTextSize(playerid,ArchHBE[playerid][7],57.0*float(ap)/100.0,3.0);
    return 1;
}
stock ARHUD_ShowSpeed(playerid)
{
    if(!ArchHUDCreated[playerid] || pData[playerid][pHBEMode]<=0) return 0;
    ARHUD_HideLegacySpeed(playerid);
    for(new i;i<15;i++) PlayerTextDrawShow(playerid,ArchSpeed[playerid][i]);
    ArchSpeedVisible[playerid]=true;
    ARHUD_UpdateSpeed(playerid);
    return 1;
}
stock ARHUD_HideSpeed(playerid)
{
    if(ArchHUDCreated[playerid])
        for(new i;i<15;i++) PlayerTextDrawHide(playerid,ArchSpeed[playerid][i]);
    ArchSpeedVisible[playerid]=false;
    return 1;
}
stock ARHUD_UpdateSpeed(playerid)
{
    if(!ArchSpeedVisible[playerid] || GetPlayerState(playerid)!=PLAYER_STATE_DRIVER) return 0;
    new vehicleid=GetPlayerVehicleID(playerid);
    if(!IsValidVehicle(vehicleid)) return ARHUD_HideSpeed(playerid);
    new speedText[8];
    format(speedText,sizeof(speedText),"%d",GetVehicleSpeed(vehicleid));
    PlayerTextDrawSetString(playerid,ArchSpeed[playerid][0],speedText);
    PlayerTextDrawSetString(playerid,ArchSpeed[playerid][1],"KM/H");
    return 1;
}
