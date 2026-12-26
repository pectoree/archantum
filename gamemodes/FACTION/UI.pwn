// Shared visual 2D tile selectors for faction skins, weapons and vehicles.
// Thumbnails use client-rendered GTA models; no custom TXD or client download is required.
#define FUI_SKIN 1
#define FUI_WEAPON 2
#define FUI_GARAGE 3
#define FUI_MAX_CELLS 25
#define FUI_MAX_ITEMS 312

forward FactionUI_OnClick(playerid, playertextid);

new bool:FUI_Created[MAX_PLAYERS];
new bool:FUI_Active[MAX_PLAYERS];
new FUI_Mode[MAX_PLAYERS];
new FUI_Count[MAX_PLAYERS];
new FUI_Page[MAX_PLAYERS];
new FUI_Values[MAX_PLAYERS][FUI_MAX_ITEMS];

new PlayerText:FUI_Background[MAX_PLAYERS];
new PlayerText:FUI_Header[MAX_PLAYERS];
new PlayerText:FUI_Description[MAX_PLAYERS];
new PlayerText:FUI_Cells[MAX_PLAYERS][FUI_MAX_CELLS];
new PlayerText:FUI_Prev[MAX_PLAYERS];
new PlayerText:FUI_Next[MAX_PLAYERS];
new PlayerText:FUI_PageText[MAX_PLAYERS];
new PlayerText:FUI_Close[MAX_PLAYERS];

new const FUI_WeaponIds[] = {
    3,16,17,18,22,23,24,25,26,27,28,29,30,31,32,33,34,
    35,36,37,38,39,40,41,42,43,44,45,46
};

stock FactionUI_WeaponName(weaponid, name[], len)
{
    switch(weaponid)
    {
        case 3: format(name,len,"Nightstick");
        case 16: format(name,len,"Grenade");
        case 17: format(name,len,"Tear Gas");
        case 18: format(name,len,"Molotov");
        case 22: format(name,len,"Pistol");
        case 23: format(name,len,"Silenced Pistol");
        case 24: format(name,len,"Desert Eagle");
        case 25: format(name,len,"Shotgun");
        case 26: format(name,len,"Sawn-Off");
        case 27: format(name,len,"Combat Shotgun");
        case 28: format(name,len,"Micro SMG");
        case 29: format(name,len,"MP5");
        case 30: format(name,len,"AK-47");
        case 31: format(name,len,"M4");
        case 32: format(name,len,"TEC-9");
        case 33: format(name,len,"Rifle");
        case 34: format(name,len,"Sniper Rifle");
        case 35: format(name,len,"Rocket Launcher");
        case 36: format(name,len,"Heat-Seeking");
        case 37: format(name,len,"Flamethrower");
        case 38: format(name,len,"Minigun");
        case 39: format(name,len,"Satchel");
        case 40: format(name,len,"Detonator");
        case 41: format(name,len,"Spray Can");
        case 42: format(name,len,"Fire Extinguisher");
        case 43: format(name,len,"Camera");
        case 44: format(name,len,"Night Vision");
        case 45: format(name,len,"Thermal Goggles");
        case 46: format(name,len,"Parachute");
        default: format(name,len,"Weapon");
    }
    return 1;
}

stock FactionUI_WeaponModel(weaponid)
{
    switch(weaponid)
    {
        case 3: return 334;
        case 16: return 342;
        case 17: return 343;
        case 18: return 344;
        case 22: return 346;
        case 23: return 347;
        case 24: return 348;
        case 25: return 349;
        case 26: return 350;
        case 27: return 351;
        case 28: return 352;
        case 29: return 353;
        case 30: return 355;
        case 31: return 356;
        case 32: return 372;
        case 33: return 357;
        case 34: return 358;
        case 35: return 359;
        case 36: return 360;
        case 37: return 361;
        case 38: return 362;
        case 39: return 363;
        case 40: return 364;
        case 41: return 365;
        case 42: return 366;
        case 43: return 367;
        case 44: return 368;
        case 45: return 369;
        case 46: return 371;
    }
    return 346;
}

stock FactionUI_PageSize(mode)
{
    #pragma unused mode
    return 25;                         // 5 x 5 cards for Android screens
}

stock FactionUI_Create(playerid, title[], description[])
{
    // Compact centered panel sized for Android's game viewport.
    FUI_Background[playerid]=CreatePlayerTextDraw(playerid,168.0,68.0,"_");
    PlayerTextDrawFont(playerid,FUI_Background[playerid],1);
    PlayerTextDrawLetterSize(playerid,FUI_Background[playerid],0.0,0.0);
    PlayerTextDrawTextSize(playerid,FUI_Background[playerid],304.0,309.0);
    PlayerTextDrawUseBox(playerid,FUI_Background[playerid],1);
    PlayerTextDrawBoxColor(playerid,FUI_Background[playerid],0x101820E8);
    PlayerTextDrawColor(playerid,FUI_Background[playerid],0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid,FUI_Background[playerid],0);
    PlayerTextDrawSetShadow(playerid,FUI_Background[playerid],0);
    PlayerTextDrawSetSelectable(playerid,FUI_Background[playerid],0);

    FUI_Header[playerid]=CreatePlayerTextDraw(playerid,190.0,81.0,title);
    PlayerTextDrawFont(playerid,FUI_Header[playerid],1);
    PlayerTextDrawLetterSize(playerid,FUI_Header[playerid],0.23,1.0);
    PlayerTextDrawTextSize(playerid,FUI_Header[playerid],260.0,18.0);
    PlayerTextDrawColor(playerid,FUI_Header[playerid],0xF5F7FAFF);
    PlayerTextDrawSetOutline(playerid,FUI_Header[playerid],1);
    PlayerTextDrawSetShadow(playerid,FUI_Header[playerid],0);
    PlayerTextDrawSetSelectable(playerid,FUI_Header[playerid],0);

    FUI_Description[playerid]=CreatePlayerTextDraw(playerid,190.0,98.0,description);
    PlayerTextDrawFont(playerid,FUI_Description[playerid],1);
    PlayerTextDrawLetterSize(playerid,FUI_Description[playerid],0.13,0.7);
    PlayerTextDrawTextSize(playerid,FUI_Description[playerid],260.0,14.0);
    PlayerTextDrawColor(playerid,FUI_Description[playerid],0xC9D2DCFF);
    PlayerTextDrawSetOutline(playerid,FUI_Description[playerid],0);
    PlayerTextDrawSetShadow(playerid,FUI_Description[playerid],0);
    PlayerTextDrawSetSelectable(playerid,FUI_Description[playerid],0);

    for(new i;i<FUI_MAX_CELLS;i++)
    {
        new col=i%5,row=i/5;
        FUI_Cells[playerid][i]=CreatePlayerTextDraw(playerid,
            194.0+(float(col)*50.0),
            120.0+(float(row)*39.0),"_");
        PlayerTextDrawFont(playerid,FUI_Cells[playerid][i],5);
        PlayerTextDrawLetterSize(playerid,FUI_Cells[playerid][i],0.0,0.0);
        PlayerTextDrawTextSize(playerid,FUI_Cells[playerid][i],45.0,35.0);
        PlayerTextDrawColor(playerid,FUI_Cells[playerid][i],0xFFFFFFFF);
        PlayerTextDrawBackgroundColor(playerid,FUI_Cells[playerid][i],0x000000FF);
        PlayerTextDrawBoxColor(playerid,FUI_Cells[playerid][i],0x8293A6D8);
        PlayerTextDrawUseBox(playerid,FUI_Cells[playerid][i],1);
        PlayerTextDrawSetOutline(playerid,FUI_Cells[playerid][i],0);
        PlayerTextDrawSetShadow(playerid,FUI_Cells[playerid][i],0);
        PlayerTextDrawSetSelectable(playerid,FUI_Cells[playerid][i],1);
    }

    FUI_Prev[playerid]=CreatePlayerTextDraw(playerid,190.0,337.0,"< PREV");
    FUI_PageText[playerid]=CreatePlayerTextDraw(playerid,350.0,339.0,"1/1");
    FUI_Next[playerid]=CreatePlayerTextDraw(playerid,272.0,337.0,"NEXT >");
    FUI_Close[playerid]=CreatePlayerTextDraw(playerid,404.0,337.0,"CLOSE");
    new PlayerText:buttons[3];
    buttons[0]=FUI_Prev[playerid];
    buttons[1]=FUI_Next[playerid];
    buttons[2]=FUI_Close[playerid];
    for(new i;i<3;i++)
    {
        PlayerTextDrawFont(playerid,buttons[i],1);
        PlayerTextDrawLetterSize(playerid,buttons[i],0.17,0.9);
        PlayerTextDrawTextSize(playerid,buttons[i],68.0,24.0);
        PlayerTextDrawColor(playerid,buttons[i],0xFFFFFFFF);
        PlayerTextDrawBackgroundColor(playerid,buttons[i],0x000000FF);
        PlayerTextDrawBoxColor(playerid,buttons[i],0x36495DFF);
        PlayerTextDrawUseBox(playerid,buttons[i],1);
        PlayerTextDrawSetOutline(playerid,buttons[i],0);
        PlayerTextDrawSetShadow(playerid,buttons[i],0);
        PlayerTextDrawSetSelectable(playerid,buttons[i],1);
    }
    PlayerTextDrawFont(playerid,FUI_PageText[playerid],1);
    PlayerTextDrawLetterSize(playerid,FUI_PageText[playerid],0.18,0.9);
    PlayerTextDrawTextSize(playerid,FUI_PageText[playerid],48.0,22.0);
    PlayerTextDrawAlignment(playerid,FUI_PageText[playerid],2);
    PlayerTextDrawColor(playerid,FUI_PageText[playerid],0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid,FUI_PageText[playerid],1);
    PlayerTextDrawSetShadow(playerid,FUI_PageText[playerid],0);
    PlayerTextDrawSetSelectable(playerid,FUI_PageText[playerid],0);

    FUI_Created[playerid]=true;
    PlayerTextDrawShow(playerid,FUI_Background[playerid]);
    PlayerTextDrawShow(playerid,FUI_Header[playerid]);
    PlayerTextDrawShow(playerid,FUI_Description[playerid]);
    PlayerTextDrawShow(playerid,FUI_Prev[playerid]);
    PlayerTextDrawShow(playerid,FUI_Next[playerid]);
    PlayerTextDrawShow(playerid,FUI_PageText[playerid]);
    PlayerTextDrawShow(playerid,FUI_Close[playerid]);
    return 1;
}

stock FactionUI_Render(playerid)
{
    new pages=(FUI_Count[playerid]+FactionUI_PageSize(FUI_Mode[playerid])-1)/FactionUI_PageSize(FUI_Mode[playerid]);
    if(pages<1) pages=1;
    new pageSize=FactionUI_PageSize(FUI_Mode[playerid]);
    for(new i;i<FUI_MAX_CELLS;i++)
    {
        new index=(FUI_Page[playerid]*pageSize)+i;
        if(i>=pageSize||index>=FUI_Count[playerid])
        {
            PlayerTextDrawHide(playerid,FUI_Cells[playerid][i]);
            continue;
        }
        new value=FUI_Values[playerid][index],modelid=value;
        if(FUI_Mode[playerid]==FUI_WEAPON) modelid=FactionUI_WeaponModel(value);
        PlayerTextDrawSetPreviewModel(playerid,FUI_Cells[playerid][i],modelid);
        if(FUI_Mode[playerid]==FUI_GARAGE)
        {
            PlayerTextDrawSetPreviewRot(playerid,FUI_Cells[playerid][i],-10.0,0.0,-25.0,1.0);
            PlayerTextDrawSetPreviewVehCol(playerid,FUI_Cells[playerid][i],1,1);
        }
        else if(FUI_Mode[playerid]==FUI_SKIN)
            PlayerTextDrawSetPreviewRot(playerid,FUI_Cells[playerid][i],0.0,0.0,180.0,1.0);
        else
            PlayerTextDrawSetPreviewRot(playerid,FUI_Cells[playerid][i],0.0,0.0,180.0,1.0);
        PlayerTextDrawShow(playerid,FUI_Cells[playerid][i]);
    }
    new pageText[24];
    format(pageText,sizeof(pageText),"%d/%d",FUI_Page[playerid]+1,pages);
    PlayerTextDrawSetString(playerid,FUI_PageText[playerid],pageText);
    return 1;
}

stock FactionUI_Reset(playerid, bool:cancel=true)
{
    if(playerid<0||playerid>=MAX_PLAYERS) return 0;
    if(FUI_Active[playerid]&&cancel) CancelSelectTextDraw(playerid);
    if(FUI_Created[playerid])
    {
        PlayerTextDrawDestroy(playerid,FUI_Background[playerid]);
        PlayerTextDrawDestroy(playerid,FUI_Header[playerid]);
        PlayerTextDrawDestroy(playerid,FUI_Description[playerid]);
        for(new i;i<FUI_MAX_CELLS;i++) PlayerTextDrawDestroy(playerid,FUI_Cells[playerid][i]);
        PlayerTextDrawDestroy(playerid,FUI_Prev[playerid]);
        PlayerTextDrawDestroy(playerid,FUI_Next[playerid]);
        PlayerTextDrawDestroy(playerid,FUI_PageText[playerid]);
        PlayerTextDrawDestroy(playerid,FUI_Close[playerid]);
    }
    FUI_Created[playerid]=false;
    FUI_Active[playerid]=false;
    FUI_Mode[playerid]=0;
    FUI_Count[playerid]=0;
    FUI_Page[playerid]=0;
    return 1;
}

stock FactionUI_OpenList(playerid, mode, const values[], count, title[], description[])
{
    if(playerid<0||playerid>=MAX_PLAYERS||!IsPlayerConnected(playerid)) return 0;
    if(mode!=FUI_SKIN||count<1||count>FUI_MAX_ITEMS) return 0;
    if(FUI_Created[playerid]) FactionUI_Reset(playerid);
    mS_DestroySelectionMenu(playerid);
    CancelSelectTextDraw(playerid);
    FUI_Mode[playerid]=mode;
    FUI_Count[playerid]=count;
    FUI_Page[playerid]=0;
    for(new i;i<count;i++) FUI_Values[playerid][i]=values[i];
    FUI_Active[playerid]=true;
    FactionUI_Create(playerid,title,description);
    FactionUI_Render(playerid);
    SelectTextDraw(playerid,0xEDBE66FF);
    return 1;
}

stock FactionUI_Open(playerid, mode, itemcount, title[], description[])
{
    if(playerid<0||playerid>=MAX_PLAYERS||!IsPlayerConnected(playerid)) return 0;
    if(mode<FUI_SKIN||mode>FUI_GARAGE||itemcount<1||itemcount>FUI_MAX_ITEMS) return 0;
    if(FUI_Created[playerid]) FactionUI_Reset(playerid);
    mS_DestroySelectionMenu(playerid);
    CancelSelectTextDraw(playerid);
    FUI_Mode[playerid]=mode;
    FUI_Count[playerid]=itemcount;
    FUI_Page[playerid]=0;
    for(new i;i<itemcount;i++)
    {
        if(mode==FUI_SKIN) FUI_Values[playerid][i]=i;
        else if(mode==FUI_WEAPON) FUI_Values[playerid][i]=FUI_WeaponIds[i];
        else FUI_Values[playerid][i]=400+i;
    }
    FUI_Active[playerid]=true;
    FactionUI_Create(playerid,title,description);
    FactionUI_Render(playerid);
    SelectTextDraw(playerid,0xEDBE66FF);
    return 1;
}

stock FactionUI_Cancel(playerid)
{
    if(playerid<0||playerid>=MAX_PLAYERS||!FUI_Active[playerid]) return 0;
    if(FUI_Mode[playerid]==FUI_SKIN)
        CallLocalFunction("FC_OnSkinClose","d",playerid);
    FactionUI_Reset(playerid,false);
    return 1;
}

public FactionUI_OnClick(playerid, playertextid)
{
    if(playerid<0||playerid>=MAX_PLAYERS||!FUI_Active[playerid]) return 0;
    if(playertextid==0xFFFF||playertextid==_:FUI_Close[playerid])
    {
        if(FUI_Mode[playerid]==FUI_SKIN)
            CallLocalFunction("FC_OnSkinClose","d",playerid);
        FactionUI_Reset(playerid);
        return 1;
    }
    if(playertextid==_:FUI_Prev[playerid])
    {
        if(FUI_Page[playerid]>0) FUI_Page[playerid]--;
        FactionUI_Render(playerid);
        return 1;
    }
    if(playertextid==_:FUI_Next[playerid])
    {
        new pages=(FUI_Count[playerid]+FactionUI_PageSize(FUI_Mode[playerid])-1)/FactionUI_PageSize(FUI_Mode[playerid]);
        if(FUI_Page[playerid]+1<pages) FUI_Page[playerid]++;
        FactionUI_Render(playerid);
        return 1;
    }
    new pageSize=FactionUI_PageSize(FUI_Mode[playerid]);
    for(new i;i<pageSize;i++)
    {
        if(playertextid==_:FUI_Cells[playerid][i])
        {
            new index=(FUI_Page[playerid]*pageSize)+i;
            if(index>=FUI_Count[playerid]) return 1;
            new mode=FUI_Mode[playerid],value=FUI_Values[playerid][index];
            FactionUI_Reset(playerid);
            switch(mode)
            {
                case FUI_SKIN: CallLocalFunction("FactionCore_OnSkinSelected","dd",playerid,value);
                case FUI_WEAPON: CallLocalFunction("FactionEditor_OnWeaponSelected","dd",playerid,value);
                case FUI_GARAGE: CallLocalFunction("FactionGarage_OnModelSelected","dd",playerid,value);
            }
            return 1;
        }
    }
    return 0;
}


hook OnPlayerDisconnect(playerid, reason)
{
    #pragma unused reason
    if(FUI_Created[playerid]) FactionUI_Reset(playerid,false);
    return 1;
}
