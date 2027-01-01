// Archantum HUD: player-local HBE and speedometer.
new PlayerText:ArchHBE[MAX_PLAYERS][26];
new PlayerText:ArchSpeed[MAX_PLAYERS][15];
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

    ArchHBE[playerid][16] = CreatePlayerTextDraw(playerid, 186.000, 423.000, "HUD:radar_burgerShot");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][16], 7.000, 6.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][16], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][16], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][16], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][16], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][16], 4);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][16], 1);

    ArchHBE[playerid][17] = CreatePlayerTextDraw(playerid, 209.000, 422.000, "HUD:radar_diner");
    PlayerTextDrawTextSize(playerid, ArchHBE[playerid][17], 7.000, 8.000);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][17], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][17], 0xD69E36FF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][17], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][17], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][17], 4);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][17], 1);

    ArchHBE[playerid][18] = CreatePlayerTextDraw(playerid, 231.000, 422.000, "HUD:radar_waypoint");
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

    ArchHBE[playerid][23] = CreatePlayerTextDraw(playerid, 186.000, 438.000, "100");
    PlayerTextDrawLetterSize(playerid, ArchHBE[playerid][23], 0.150, 0.699);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][23], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][23], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][23], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][23], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][23], 1);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][23], 1);

    ArchHBE[playerid][24] = CreatePlayerTextDraw(playerid, 209.000, 439.000, "100");
    PlayerTextDrawLetterSize(playerid, ArchHBE[playerid][24], 0.150, 0.699);
    PlayerTextDrawAlignment(playerid, ArchHBE[playerid][24], 1);
    PlayerTextDrawColor(playerid, ArchHBE[playerid][24], 0xF5F7FAFF);
    PlayerTextDrawSetShadow(playerid, ArchHBE[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, ArchHBE[playerid][24], 0);
    PlayerTextDrawBackgroundColor(playerid, ArchHBE[playerid][24], 0x00000000);
    PlayerTextDrawFont(playerid, ArchHBE[playerid][24], 1);
    PlayerTextDrawSetProportional(playerid, ArchHBE[playerid][24], 1);

    ArchHBE[playerid][25] = CreatePlayerTextDraw(playerid, 231.000, 439.000, "100");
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
    TextDrawShowForPlayer(playerid,TextDate);
    TextDrawShowForPlayer(playerid,TextTime);
    ARHUD_Update(playerid);
    return 1;
}
stock ARHUD_Hide(playerid)
{
    if(ArchHUDCreated[playerid])
        for(new i;i<26;i++) PlayerTextDrawHide(playerid,ArchHBE[playerid][i]);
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
