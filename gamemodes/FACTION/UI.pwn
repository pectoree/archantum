// Shared plain 2D TextDraw selector for faction administration.
// Uses only standard text, colors and boxes. No sprite, TXD or model preview.

#define FUI_SKIN 1
#define FUI_WEAPON 2
#define FUI_GARAGE 3
#define FUI_ROWS 7

forward FactionUI_OnClick(playerid, playertextid);

new bool:FUI_Created[MAX_PLAYERS];
new bool:FUI_Active[MAX_PLAYERS];
new FUI_Mode[MAX_PLAYERS];
new FUI_Count[MAX_PLAYERS];
new FUI_Page[MAX_PLAYERS];

new PlayerText:FUI_Background[MAX_PLAYERS];
new PlayerText:FUI_Header[MAX_PLAYERS];
new PlayerText:FUI_Description[MAX_PLAYERS];
new PlayerText:FUI_RowsTD[MAX_PLAYERS][FUI_ROWS];
new PlayerText:FUI_Prev[MAX_PLAYERS];
new PlayerText:FUI_Next[MAX_PLAYERS];
new PlayerText:FUI_PageText[MAX_PLAYERS];
new PlayerText:FUI_Close[MAX_PLAYERS];

new const FUI_WeaponIds[] = {
    22,23,24,25,26,27,28,29,30,31,32,33,34,
    16,17,18,35,36,37,38,39,40,41,42,43,44,45,46
};

stock FactionUI_WeaponName(weaponid, name[], len)
{
    switch(weaponid)
    {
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

stock FactionUI_Create(playerid, title[], description[])
{
    FUI_Background[playerid] = CreatePlayerTextDraw(playerid,145.0,78.0,"_");
    PlayerTextDrawFont(playerid,FUI_Background[playerid],1);
    PlayerTextDrawLetterSize(playerid,FUI_Background[playerid],0.0,0.0);
    PlayerTextDrawTextSize(playerid,FUI_Background[playerid],350.0,292.0);
    PlayerTextDrawUseBox(playerid,FUI_Background[playerid],1);
    PlayerTextDrawBoxColor(playerid,FUI_Background[playerid],0x101820EE);
    PlayerTextDrawColor(playerid,FUI_Background[playerid],0x101820FF);
    PlayerTextDrawSetOutline(playerid,FUI_Background[playerid],0);
    PlayerTextDrawSetShadow(playerid,FUI_Background[playerid],0);
    PlayerTextDrawSetSelectable(playerid,FUI_Background[playerid],0);

    FUI_Header[playerid] = CreatePlayerTextDraw(playerid,164.0,94.0,title);
    PlayerTextDrawFont(playerid,FUI_Header[playerid],1);
    PlayerTextDrawLetterSize(playerid,FUI_Header[playerid],0.28,1.35);
    PlayerTextDrawTextSize(playerid,FUI_Header[playerid],320.0,18.0);
    PlayerTextDrawColor(playerid,FUI_Header[playerid],0xEDBE66FF);
    PlayerTextDrawSetOutline(playerid,FUI_Header[playerid],0);
    PlayerTextDrawSetShadow(playerid,FUI_Header[playerid],0);
    PlayerTextDrawSetSelectable(playerid,FUI_Header[playerid],0);

    FUI_Description[playerid] = CreatePlayerTextDraw(playerid,164.0,117.0,description);
    PlayerTextDrawFont(playerid,FUI_Description[playerid],1);
    PlayerTextDrawLetterSize(playerid,FUI_Description[playerid],0.18,0.95);
    PlayerTextDrawTextSize(playerid,FUI_Description[playerid],320.0,18.0);
    PlayerTextDrawColor(playerid,FUI_Description[playerid],0xC9D2DCFF);
    PlayerTextDrawSetOutline(playerid,FUI_Description[playerid],0);
    PlayerTextDrawSetShadow(playerid,FUI_Description[playerid],0);
    PlayerTextDrawSetSelectable(playerid,FUI_Description[playerid],0);

    for(new i;i<FUI_ROWS;i++)
    {
        FUI_RowsTD[playerid][i] = CreatePlayerTextDraw(playerid,164.0,145.0+(i*24.0),"");
        PlayerTextDrawFont(playerid,FUI_RowsTD[playerid][i],1);
        PlayerTextDrawLetterSize(playerid,FUI_RowsTD[playerid][i],0.20,1.0);
        PlayerTextDrawTextSize(playerid,FUI_RowsTD[playerid][i],316.0,20.0);
        PlayerTextDrawAlignment(playerid,FUI_RowsTD[playerid][i],1);
        PlayerTextDrawColor(playerid,FUI_RowsTD[playerid][i],0xF4F6F8FF);
        PlayerTextDrawBackgroundColor(playerid,FUI_RowsTD[playerid][i],0x000000FF);
        PlayerTextDrawBoxColor(playerid,FUI_RowsTD[playerid][i],0x293746FF);
        PlayerTextDrawUseBox(playerid,FUI_RowsTD[playerid][i],1);
        PlayerTextDrawSetOutline(playerid,FUI_RowsTD[playerid][i],0);
        PlayerTextDrawSetShadow(playerid,FUI_RowsTD[playerid][i],0);
        PlayerTextDrawSetProportional(playerid,FUI_RowsTD[playerid][i],1);
        PlayerTextDrawSetSelectable(playerid,FUI_RowsTD[playerid][i],1);
    }

    FUI_Prev[playerid] = CreatePlayerTextDraw(playerid,164.0,330.0,"< PREV");
    FUI_Next[playerid] = CreatePlayerTextDraw(playerid,365.0,330.0,"NEXT >");
    FUI_Close[playerid] = CreatePlayerTextDraw(playerid,430.0,330.0,"CLOSE");
    FUI_PageText[playerid] = CreatePlayerTextDraw(playerid,272.0,331.0,"Page 1/1");

    new PlayerText:buttons[3];
    buttons[0]=FUI_Prev[playerid];
    buttons[1]=FUI_Next[playerid];
    buttons[2]=FUI_Close[playerid];
    for(new i;i<3;i++)
    {
        PlayerTextDrawFont(playerid,buttons[i],1);
        PlayerTextDrawLetterSize(playerid,buttons[i],0.18,1.0);
        PlayerTextDrawTextSize(playerid,buttons[i],58.0,20.0);
        PlayerTextDrawColor(playerid,buttons[i],0xFFFFFFFF);
        PlayerTextDrawBackgroundColor(playerid,buttons[i],0x000000FF);
        PlayerTextDrawBoxColor(playerid,buttons[i],0x36495DFF);
        PlayerTextDrawUseBox(playerid,buttons[i],1);
        PlayerTextDrawSetOutline(playerid,buttons[i],0);
        PlayerTextDrawSetShadow(playerid,buttons[i],0);
        PlayerTextDrawSetProportional(playerid,buttons[i],1);
        PlayerTextDrawSetSelectable(playerid,buttons[i],1);
    }

    PlayerTextDrawFont(playerid,FUI_PageText[playerid],1);
    PlayerTextDrawLetterSize(playerid,FUI_PageText[playerid],0.17,0.95);
    PlayerTextDrawTextSize(playerid,FUI_PageText[playerid],80.0,18.0);
    PlayerTextDrawAlignment(playerid,FUI_PageText[playerid],2);
    PlayerTextDrawColor(playerid,FUI_PageText[playerid],0xC9D2DCFF);
    PlayerTextDrawSetOutline(playerid,FUI_PageText[playerid],0);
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
    new index,weaponid,modelid,label[64],name[32],pages,pageText[32];
    pages=(FUI_Count[playerid]+FUI_ROWS-1)/FUI_ROWS;
    if(pages<1) pages=1;

    for(new i;i<FUI_ROWS;i++)
    {
        index=(FUI_Page[playerid]*FUI_ROWS)+i;
        if(index>=FUI_Count[playerid])
        {
            PlayerTextDrawHide(playerid,FUI_RowsTD[playerid][i]);
            continue;
        }
        switch(FUI_Mode[playerid])
        {
            case FUI_SKIN:
                format(label,sizeof(label),"Skin ID %d",index);
            case FUI_WEAPON:
            {
                weaponid=FUI_WeaponIds[index];
                FactionUI_WeaponName(weaponid,name,sizeof(name));
                format(label,sizeof(label),"Weapon ID %d - %s",weaponid,name);
            }
            case FUI_GARAGE:
            {
                modelid=400+index;
                format(name,sizeof(name),"%s",GetVehicleModelName(modelid));
                format(label,sizeof(label),"Model %d - %s",modelid,name);
            }
            default:
                format(label,sizeof(label),"Item %d",index+1);
        }
        PlayerTextDrawSetString(playerid,FUI_RowsTD[playerid][i],label);
        PlayerTextDrawShow(playerid,FUI_RowsTD[playerid][i]);
    }
    format(pageText,sizeof(pageText),"Page %d/%d",FUI_Page[playerid]+1,pages);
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
        for(new i;i<FUI_ROWS;i++) PlayerTextDrawDestroy(playerid,FUI_RowsTD[playerid][i]);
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

stock FactionUI_Open(playerid, mode, itemcount, title[], description[])
{
    if(playerid<0||playerid>=MAX_PLAYERS||!IsPlayerConnected(playerid)) return 0;
    if(mode<FUI_SKIN||mode>FUI_GARAGE||itemcount<1) return 0;
    if(FUI_Created[playerid]) FactionUI_Reset(playerid);

    FUI_Mode[playerid]=mode;
    FUI_Count[playerid]=itemcount;
    FUI_Page[playerid]=0;
    FUI_Active[playerid]=true;
    FactionUI_Create(playerid,title,description);
    FactionUI_Render(playerid);
    SelectTextDraw(playerid,0xEDBE66FF);
    return 1;
}

public FactionUI_OnClick(playerid, playertextid)
{
    if(playerid<0||playerid>=MAX_PLAYERS||!FUI_Active[playerid]) return 0;

    if(playertextid==0xFFFF||playertextid==_:FUI_Close[playerid])
    {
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
        new pages=(FUI_Count[playerid]+FUI_ROWS-1)/FUI_ROWS;
        if(FUI_Page[playerid]+1<pages) FUI_Page[playerid]++;
        FactionUI_Render(playerid);
        return 1;
    }
    for(new i;i<FUI_ROWS;i++)
    {
        if(playertextid==_:FUI_RowsTD[playerid][i])
        {
            new index=(FUI_Page[playerid]*FUI_ROWS)+i;
            if(index>=FUI_Count[playerid]) return 1;

            new mode=FUI_Mode[playerid],value=index;
            if(mode==FUI_WEAPON) value=FUI_WeaponIds[index];
            else if(mode==FUI_GARAGE) value=400+index;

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
