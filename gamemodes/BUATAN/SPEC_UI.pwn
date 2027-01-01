// Archantum spectator overlay: target identity, live stats, navigation and exit.
new PlayerText:SpecUI_TD[MAX_PLAYERS][24];
new bool:SpecUI_Created[MAX_PLAYERS], bool:SpecUI_Open[MAX_PLAYERS];
new SpecUI_Timer[MAX_PLAYERS];

stock SpecUI_Create(playerid)
{
    if(SpecUI_Created[playerid]) return 1;
    SpecUI_TD[playerid][0] = CreatePlayerTextDraw(playerid, 320.000000, 344.000000, "_");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][0], 2);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][0], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][0], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][0], 0.500000, 9.750000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][0], -1);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][0], 0);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][0], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][0], 0);
    PlayerTextDrawUseBox(playerid, SpecUI_TD[playerid][0], 1);
    PlayerTextDrawBoxColor(playerid, SpecUI_TD[playerid][0], 0x0E1117F2);
    PlayerTextDrawTextSize(playerid, SpecUI_TD[playerid][0], 0.000000, 232.000000);

    SpecUI_TD[playerid][1] = CreatePlayerTextDraw(playerid, 320.000000, 343.000000, "_");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][1], 2);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][1], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][1], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][1], 0.500000, 0.220000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][1], -1);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][1], 0);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][1], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][1], 0);
    PlayerTextDrawUseBox(playerid, SpecUI_TD[playerid][1], 1);
    PlayerTextDrawBoxColor(playerid, SpecUI_TD[playerid][1], 0xD69E36FF);
    PlayerTextDrawTextSize(playerid, SpecUI_TD[playerid][1], 0.000000, 232.000000);

    SpecUI_TD[playerid][2] = CreatePlayerTextDraw(playerid, 320.000000, 363.000000, "_");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][2], 2);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][2], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][2], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][2], 0.500000, 0.080000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][2], -1);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][2], 0);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][2], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][2], 0);
    PlayerTextDrawUseBox(playerid, SpecUI_TD[playerid][2], 1);
    PlayerTextDrawBoxColor(playerid, SpecUI_TD[playerid][2], 0xD69E3680);
    PlayerTextDrawTextSize(playerid, SpecUI_TD[playerid][2], 0.000000, 218.000000);

    SpecUI_TD[playerid][3] = CreatePlayerTextDraw(playerid, 212.000000, 348.000000, "SPECTATE");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][3], 1);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][3], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][3], 2);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][3], 0.200000, 0.960000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][3], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][3], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][3], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][3], 0);

    SpecUI_TD[playerid][4] = CreatePlayerTextDraw(playerid, 428.000000, 348.000000, "ID: 0");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][4], 3);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][4], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][4], 2);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][4], 0.190000, 0.950000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][4], 0xD69E36FF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][4], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][4], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][4], 0);

    SpecUI_TD[playerid][5] = CreatePlayerTextDraw(playerid, 212.000000, 368.000000, "_");
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][5], 0);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][5], 5);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][5], 0.500000, 1.000000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][5], -1);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][5], 0);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][5], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][5], 0);
    PlayerTextDrawUseBox(playerid, SpecUI_TD[playerid][5], 0);
    PlayerTextDrawTextSize(playerid, SpecUI_TD[playerid][5], 52.000000, 52.000000);
    PlayerTextDrawSetPreviewModel(playerid, SpecUI_TD[playerid][5], 0);
    PlayerTextDrawSetPreviewRot(playerid, SpecUI_TD[playerid][5], 0.000000, 0.000000, 0.000000, 1.000000);

    SpecUI_TD[playerid][6] = CreatePlayerTextDraw(playerid, 274.000000, 372.000000, "Nama");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][6], 1);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][6], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][6], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][6], 0.210000, 1.080000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][6], 0xD69E36FF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][6], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][6], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][6], 0);

    SpecUI_TD[playerid][7] = CreatePlayerTextDraw(playerid, 316.000000, 372.000000, ":");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][7], 1);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][7], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][7], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][7], 0.210000, 1.080000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][7], 0xD7DDE6FF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][7], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][7], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][7], 0);

    SpecUI_TD[playerid][8] = CreatePlayerTextDraw(playerid, 325.000000, 372.000000, "Babe_Elboseng");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][8], 1);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][8], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][8], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][8], 0.210000, 1.080000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][8], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][8], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][8], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][8], 0);

    SpecUI_TD[playerid][9] = CreatePlayerTextDraw(playerid, 274.000000, 384.000000, "Level");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][9], 1);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][9], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][9], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][9], 0.210000, 1.080000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][9], 0xD69E36FF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][9], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][9], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][9], 0);

    SpecUI_TD[playerid][10] = CreatePlayerTextDraw(playerid, 316.000000, 384.000000, ":");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][10], 1);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][10], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][10], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][10], 0.210000, 1.080000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][10], 0xD7DDE6FF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][10], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][10], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][10], 0);

    SpecUI_TD[playerid][11] = CreatePlayerTextDraw(playerid, 325.000000, 384.000000, "1");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][11], 1);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][11], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][11], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][11], 0.210000, 1.080000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][11], 0xD69E36FF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][11], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][11], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][11], 0);

    SpecUI_TD[playerid][12] = CreatePlayerTextDraw(playerid, 274.000000, 396.000000, "Health");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][12], 1);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][12], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][12], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][12], 0.210000, 1.080000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][12], 0xD69E36FF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][12], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][12], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][12], 0);

    SpecUI_TD[playerid][13] = CreatePlayerTextDraw(playerid, 316.000000, 396.000000, ":");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][13], 1);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][13], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][13], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][13], 0.210000, 1.080000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][13], 0xD7DDE6FF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][13], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][13], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][13], 0);

    SpecUI_TD[playerid][14] = CreatePlayerTextDraw(playerid, 325.000000, 396.000000, "100");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][14], 1);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][14], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][14], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][14], 0.210000, 1.080000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][14], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][14], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][14], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][14], 0);

    SpecUI_TD[playerid][15] = CreatePlayerTextDraw(playerid, 274.000000, 408.000000, "Armour");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][15], 1);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][15], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][15], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][15], 0.210000, 1.080000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][15], 0xD69E36FF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][15], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][15], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][15], 0);

    SpecUI_TD[playerid][16] = CreatePlayerTextDraw(playerid, 316.000000, 408.000000, ":");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][16], 1);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][16], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][16], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][16], 0.210000, 1.080000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][16], 0xD7DDE6FF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][16], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][16], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][16], 0);

    SpecUI_TD[playerid][17] = CreatePlayerTextDraw(playerid, 325.000000, 408.000000, "100");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][17], 1);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][17], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][17], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][17], 0.210000, 1.080000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][17], 0xD69E36FF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][17], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][17], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][17], 0);

    SpecUI_TD[playerid][18] = CreatePlayerTextDraw(playerid, 320.000000, 322.000000, "_");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][18], 2);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][18], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][18], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][18], 0.500000, 1.700000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][18], -1);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][18], 0);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][18], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][18], 0);
    PlayerTextDrawUseBox(playerid, SpecUI_TD[playerid][18], 1);
    PlayerTextDrawBoxColor(playerid, SpecUI_TD[playerid][18], 0x1A2430EE);
    PlayerTextDrawTextSize(playerid, SpecUI_TD[playerid][18], 0.000000, 86.000000);

    SpecUI_TD[playerid][19] = CreatePlayerTextDraw(playerid, 320.000000, 326.000000, "X");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][19], 2);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][19], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][19], 2);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][19], 0.175000, 0.850000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][19], 0xD69E36FF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][19], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][19], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][19], 0);

    SpecUI_TD[playerid][20] = CreatePlayerTextDraw(playerid, 252.000000, 322.000000, "_");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][20], 2);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][20], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][20], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][20], 0.500000, 1.700000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][20], -1);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][20], 0);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][20], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][20], 0);
    PlayerTextDrawUseBox(playerid, SpecUI_TD[playerid][20], 1);
    PlayerTextDrawBoxColor(playerid, SpecUI_TD[playerid][20], 0x202A36EE);
    PlayerTextDrawTextSize(playerid, SpecUI_TD[playerid][20], 18.000000, 30.000000);
    PlayerTextDrawSetSelectable(playerid, SpecUI_TD[playerid][20], 1);

    SpecUI_TD[playerid][21] = CreatePlayerTextDraw(playerid, 252.000000, 323.000000, "<");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][21], 2);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][21], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][21], 2);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][21], 0.340000, 1.400000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][21], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][21], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][21], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][21], 0);

    SpecUI_TD[playerid][22] = CreatePlayerTextDraw(playerid, 388.000000, 322.000000, "_");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][22], 2);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][22], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][22], 1);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][22], 0.500000, 1.700000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][22], -1);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][22], 0);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][22], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][22], 0);
    PlayerTextDrawUseBox(playerid, SpecUI_TD[playerid][22], 1);
    PlayerTextDrawBoxColor(playerid, SpecUI_TD[playerid][22], 0x202A36EE);
    PlayerTextDrawTextSize(playerid, SpecUI_TD[playerid][22], 18.000000, 30.000000);
    PlayerTextDrawSetSelectable(playerid, SpecUI_TD[playerid][22], 1);

    SpecUI_TD[playerid][23] = CreatePlayerTextDraw(playerid, 388.000000, 323.000000, ">");
    PlayerTextDrawAlignment(playerid, SpecUI_TD[playerid][23], 2);
    PlayerTextDrawBackgroundColor(playerid, SpecUI_TD[playerid][23], 255);
    PlayerTextDrawFont(playerid, SpecUI_TD[playerid][23], 2);
    PlayerTextDrawLetterSize(playerid, SpecUI_TD[playerid][23], 0.340000, 1.400000);
    PlayerTextDrawColor(playerid, SpecUI_TD[playerid][23], 0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid, SpecUI_TD[playerid][23], 1);
    PlayerTextDrawSetProportional(playerid, SpecUI_TD[playerid][23], 1);
    PlayerTextDrawSetShadow(playerid, SpecUI_TD[playerid][23], 0);
    PlayerTextDrawSetSelectable(playerid, SpecUI_TD[playerid][19], 1);
    PlayerTextDrawTextSize(playerid, SpecUI_TD[playerid][19], 18.0, 12.0);
    SpecUI_Created[playerid] = true;
    return 1;
}

stock SpecUI_Update(playerid,targetid)
{
    if(!IsPlayerConnected(playerid)||!IsPlayerConnected(targetid)||!SpecUI_Created[playerid]) return 0;
    new value[64];
    new Float:health,Float:armour;
    format(value,sizeof(value),"ID: %d",targetid);
    PlayerTextDrawSetString(playerid,SpecUI_TD[playerid][4],value);
    PlayerTextDrawSetString(playerid,SpecUI_TD[playerid][8],pData[targetid][pName]);
    format(value,sizeof(value),"%d",GetPlayerScore(targetid));
    PlayerTextDrawSetString(playerid,SpecUI_TD[playerid][11],value);
    GetPlayerHealth(targetid,health);
    GetPlayerArmour(targetid,armour);
    format(value,sizeof(value),"%.0f",health);
    PlayerTextDrawSetString(playerid,SpecUI_TD[playerid][14],value);
    format(value,sizeof(value),"%.0f",armour);
    PlayerTextDrawSetString(playerid,SpecUI_TD[playerid][17],value);
    PlayerTextDrawSetPreviewModel(playerid,SpecUI_TD[playerid][5],GetPlayerSkin(targetid));
    return 1;
}

stock SpecUI_Show(playerid)
{
    if(!IsPlayerConnected(playerid)) return 0;
    SpecUI_Create(playerid);
    for(new i;i<24;i++) PlayerTextDrawShow(playerid,SpecUI_TD[playerid][i]);
    SelectTextDraw(playerid,0xD69E36FF);
    SpecUI_Open[playerid]=true;
    if(SpecUI_Timer[playerid]>0) KillTimer(SpecUI_Timer[playerid]);
    SpecUI_Timer[playerid]=SetTimerEx("SpecUI_Tick",1000,true,"d",playerid);
    new targetid=pData[playerid][pSpec];
    if(targetid>=0&&targetid<MAX_PLAYERS&&IsPlayerConnected(targetid))
        SpecUI_Update(playerid,targetid);
    return 1;
}

stock SpecUI_Hide(playerid)
{
    if(SpecUI_Timer[playerid]>0)
    {
        KillTimer(SpecUI_Timer[playerid]);
        SpecUI_Timer[playerid]=0;
    }
    if(SpecUI_Created[playerid])
        for(new i;i<24;i++) PlayerTextDrawHide(playerid,SpecUI_TD[playerid][i]);
    if(SpecUI_Open[playerid]) CancelSelectTextDraw(playerid);
    SpecUI_Open[playerid]=false;
    return 1;
}

stock SpecUI_SetTarget(playerid,targetid)
{
    if(!IsPlayerConnected(playerid)||!IsPlayerConnected(targetid)||targetid==playerid)
        return Error(playerid,"Target spectate tidak valid.");
    if(!pData[targetid][pSpawned])
        return Error(playerid,"Target belum spawn.");
    if(pData[playerid][pAdmin]<pData[targetid][pAdmin])
        return Error(playerid,"Kamu tidak dapat spectate admin dengan level lebih tinggi.");

    new bool:wasSpectating=(GetPlayerState(playerid)==PLAYER_STATE_SPECTATING);
    new oldtarget=pData[playerid][pSpec];
    if(!wasSpectating)
    {
        GetPlayerPos(playerid,pData[playerid][pPosX],pData[playerid][pPosY],pData[playerid][pPosZ]);
        GetPlayerFacingAngle(playerid,pData[playerid][pPosA]);
        pData[playerid][pInt]=GetPlayerInterior(playerid);
        pData[playerid][pWorld]=GetPlayerVirtualWorld(playerid);
    }
    else if(oldtarget>=0&&oldtarget<MAX_PLAYERS&&oldtarget!=targetid&&
        IsPlayerConnected(oldtarget)&&pData[oldtarget][playerSpectated]>0)
    {
        pData[oldtarget][playerSpectated]--;
    }

    SetPlayerInterior(playerid,GetPlayerInterior(targetid));
    SetPlayerVirtualWorld(playerid,GetPlayerVirtualWorld(targetid));
    TogglePlayerSpectating(playerid,1);
    if(IsPlayerInAnyVehicle(targetid))
        PlayerSpectateVehicle(playerid,GetPlayerVehicleID(targetid));
    else
        PlayerSpectatePlayer(playerid,targetid);

    if(!wasSpectating||oldtarget!=targetid)
        pData[targetid][playerSpectated]++;
    pData[playerid][pSpec]=targetid;
    SpecUI_Show(playerid);
    SpecUI_Update(playerid,targetid);
    Servers(playerid,"You are now spectating %s (ID: %d).",pData[targetid][pName],targetid);
    return 1;
}

stock SpecUI_Stop(playerid)
{
    if(!IsPlayerConnected(playerid)) return 0;
    if(GetPlayerState(playerid)!=PLAYER_STATE_SPECTATING)
    {
        SpecUI_Hide(playerid);
        pData[playerid][pSpec]=-1;
        return Error(playerid,"You are not spectating any player.");
    }
    new targetid=pData[playerid][pSpec];
    if(targetid>=0&&targetid<MAX_PLAYERS&&IsPlayerConnected(targetid)&&pData[targetid][playerSpectated]>0)
        pData[targetid][playerSpectated]--;
    PlayerSpectatePlayer(playerid,INVALID_PLAYER_ID);
    PlayerSpectateVehicle(playerid,INVALID_VEHICLE_ID);
    SetPlayerInterior(playerid,pData[playerid][pInt]);
    SetPlayerVirtualWorld(playerid,pData[playerid][pWorld]);
    SetSpawnInfo(playerid,0,pData[playerid][pSkin],pData[playerid][pPosX],pData[playerid][pPosY],pData[playerid][pPosZ],pData[playerid][pPosA],0,0,0,0,0,0);
    TogglePlayerSpectating(playerid,false);
    pData[playerid][pSpec]=-1;
    SpecUI_Hide(playerid);
    Servers(playerid,"You are no longer in spectator mode.");
    return 1;
}

stock SpecUI_Switch(playerid,direction)
{
    if(!IsPlayerConnected(playerid)||GetPlayerState(playerid)!=PLAYER_STATE_SPECTATING)
        return Error(playerid,"Kamu belum berada dalam spectator mode.");
    new base=pData[playerid][pSpec];
    if(base<0||base>=MAX_PLAYERS) base=playerid;
    new candidate;
    for(new step=1;step<=MAX_PLAYERS;step++)
    {
        candidate=base+(direction*step);
        while(candidate<0) candidate+=MAX_PLAYERS;
        while(candidate>=MAX_PLAYERS) candidate-=MAX_PLAYERS;
        if(candidate==playerid||!IsPlayerConnected(candidate)||!pData[candidate][pSpawned]) continue;
        if(pData[playerid][pAdmin]<pData[candidate][pAdmin]) continue;
        return SpecUI_SetTarget(playerid,candidate);
    }
    return Error(playerid,"Tidak ada pemain lain yang bisa di-spectate.");
}

public SpecUI_Tick(playerid)
{
    if(!IsPlayerConnected(playerid)||!SpecUI_Open[playerid]) return 0;
    new targetid=pData[playerid][pSpec];
    if(targetid<0||targetid>=MAX_PLAYERS||!IsPlayerConnected(targetid)||!pData[targetid][pSpawned])
    {
        SpecUI_Stop(playerid);
        return 0;
    }
    return SpecUI_Update(playerid,targetid);
}

stock SpecUI_HandleClick(playerid,PlayerText:clicked)
{
    if(!SpecUI_Open[playerid]) return 0;
    if(clicked==SpecUI_TD[playerid][19]) return SpecUI_Stop(playerid);
    if(clicked==SpecUI_TD[playerid][20]||clicked==SpecUI_TD[playerid][21])
        return SpecUI_Switch(playerid,-1);
    if(clicked==SpecUI_TD[playerid][22]||clicked==SpecUI_TD[playerid][23])
        return SpecUI_Switch(playerid,1);
    return 0;
}



stock SpecUI_Disconnect(playerid)
{
    foreach(new viewer:Player)
    {
        if(viewer!=playerid&&pData[viewer][pSpec]==playerid)
            SpecUI_Stop(viewer);
    }
    new targetid=pData[playerid][pSpec];
    if(targetid>=0&&targetid<MAX_PLAYERS&&IsPlayerConnected(targetid)&&pData[targetid][playerSpectated]>0)
        pData[targetid][playerSpectated]--;
    if(SpecUI_Timer[playerid]>0) KillTimer(SpecUI_Timer[playerid]);
    SpecUI_Timer[playerid]=0;
    SpecUI_Open[playerid]=false;
    SpecUI_Created[playerid]=false;
    pData[playerid][pSpec]=-1;
    pData[playerid][playerSpectated]=0;
    return 1;
}
