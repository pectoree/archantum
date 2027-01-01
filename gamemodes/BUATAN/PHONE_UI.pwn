// Archantum Phone launcher, persistent installs and SMS inbox.
#define PHONE_UI_MAIN 0x7E37
#define PHONE_UI_CALL_NUMBER 0x7E31
#define PHONE_UI_SMS_LIST 0x7E32
#define PHONE_UI_SMS_DETAIL 0x7E33
#define PHONE_UI_SMS_NUMBER 0x7E34
#define PHONE_UI_SMS_BODY 0x7E35
#define PHONE_UI_STORE 0x7E36
#define PHONE_UI_SHARELOC 0x7E38

#define PUI_MAIN_CALL 0
#define PUI_MAIN_SMS 1
#define PUI_MAIN_CONTACTS 2
#define PUI_MAIN_SELFIE 3
#define PUI_MAIN_STORE 4
#define PUI_MAIN_DANA 5
#define PUI_MAIN_INVOICE 6
#define PUI_MAIN_MYTAX 7
#define PUI_MAIN_SERVICE 8
#define PUI_MAIN_MYFACTION 9
#define PUI_MAIN_GPS 10
#define PUI_MAIN_TWITTER 11
#define PUI_MAIN_NEWS 12
#define PUI_MAIN_FISHING 13
#define PUI_MAIN_SHARELOC 14

#define PUI_STORE_DANA 0
#define PUI_STORE_INVOICE 1
#define PUI_STORE_MYTAX 2
#define PUI_STORE_SERVICE 3
#define PUI_STORE_MYFACTION 4
#define PUI_STORE_LEGACY 5
#define PUI_INST_DANA 0
#define PUI_INST_INVOICE 1
#define PUI_INST_MYTAX 2
#define PUI_INST_SERVICE 3
#define PUI_INST_MYFACTION 4

#define PUI_SMS_LIMIT 20

new PhoneUIAppMap[MAX_PLAYERS][16],PhoneUIAppCount[MAX_PLAYERS];
new PhoneUIStoreMap[MAX_PLAYERS][6],PhoneUIStoreCount[MAX_PLAYERS];
new bool:PhoneUIInstalled[MAX_PLAYERS][5];
new PhoneUISmsCount[MAX_PLAYERS],PhoneUISmsSelected[MAX_PLAYERS];
new PhoneUISmsPhone[MAX_PLAYERS][PUI_SMS_LIMIT];
new PhoneUISmsDirection[MAX_PLAYERS][PUI_SMS_LIMIT];
new PhoneUISmsName[MAX_PLAYERS][PUI_SMS_LIMIT][40];
new PhoneUISmsBody[MAX_PLAYERS][PUI_SMS_LIMIT][51];
new PhoneUISmsDate[MAX_PLAYERS][PUI_SMS_LIMIT][24];
new PhoneUISmsReplyPhone[MAX_PLAYERS];
new PhoneUIWaterSince[MAX_PLAYERS],PhoneUIWaterDamaged[MAX_PLAYERS];
new PhoneUIWaterTimer;
new bool:PhoneUIMainCreated[MAX_PLAYERS],bool:PhoneUIMainOpen[MAX_PLAYERS];
new PhoneUIMainPage[MAX_PLAYERS];
new PhoneUIAppLabel[MAX_PLAYERS][16][24];
new PlayerText:PhoneUIBackground[MAX_PLAYERS],PlayerText:PhoneUITitle[MAX_PLAYERS];
new PlayerText:PhoneUIAppButton[MAX_PLAYERS][12];
new PlayerText:PhoneUIPageLabel[MAX_PLAYERS],PlayerText:PhoneUIPagePrev[MAX_PLAYERS];
new PlayerText:PhoneUIPageNext[MAX_PLAYERS],PlayerText:PhoneUIClose[MAX_PLAYERS];

forward PhoneUI_OnAppsLoaded(playerid,playerdbid);
forward PhoneUI_OnInstall(playerid,playerdbid,appid);
forward PhoneUI_OnInboxLoaded(playerid,playerdbid);
forward PhoneUI_ResetInstalled(playerid);
forward PhoneUI_WaterTick();
forward PhoneUI_HideMain(playerid);

stock PhoneUI_Init()
{
    PhoneDevice_Init();
    mysql_tquery(g_SQL,
        "CREATE TABLE IF NOT EXISTS arch_phone_apps (owner_id INT NOT NULL,app_key VARCHAR(24) NOT NULL,installed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,PRIMARY KEY(owner_id,app_key),KEY idx_phone_app_key(app_key))");
    mysql_tquery(g_SQL,
        "CREATE TABLE IF NOT EXISTS arch_phone_sms (id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,owner_id INT NOT NULL,peer_phone BIGINT NOT NULL,body VARCHAR(50) NOT NULL,direction TINYINT NOT NULL,created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,PRIMARY KEY(id),KEY idx_phone_sms_owner(owner_id,id),KEY idx_phone_sms_peer(peer_phone))");
    mysql_tquery(g_SQL,
        "ALTER TABLE players ADD COLUMN IF NOT EXISTS togtwitter TINYINT(1) UNSIGNED NOT NULL DEFAULT 1");
    if(!PhoneUIWaterTimer)
        PhoneUIWaterTimer=SetTimer("PhoneUI_WaterTick",1000,true);
    print("[PHONE UI] app, SMS and preferences initialized; water monitor started.");
    return 1;
}

stock PhoneUI_WaterDamage(playerid)
{
    if(PhoneUIWaterDamaged[playerid]) return 0;
    PhoneUIWaterDamaged[playerid]=1;
    PhoneUI_ResetInstalled(playerid);
    PhoneUIAppCount[playerid]=0;
    PhoneUIStoreCount[playerid]=0;
    PhoneUISmsCount[playerid]=0;
    PhoneUISmsSelected[playerid]=0;
    pData[playerid][pTwtIns]=0;
    pData[playerid][pGpsIns]=0;
    pData[playerid][pAonaIns]=0;
    pData[playerid][pRadarIns]=0;
    pData[playerid][pSMS]=0;

    new query[320];
    mysql_format(g_SQL,query,sizeof(query),"DELETE FROM arch_phone_apps WHERE owner_id=%d",pData[playerid][pID]);
    mysql_tquery(g_SQL,query);
    mysql_format(g_SQL,query,sizeof(query),"DELETE FROM arch_phone_sms WHERE owner_id=%d",pData[playerid][pID]);
    mysql_tquery(g_SQL,query);
    mysql_format(g_SQL,query,sizeof(query),
        "UPDATE players SET twtins=0,gpsins=0,aonains=0,radarin=0 WHERE reg_id=%d",
        pData[playerid][pID]);
    mysql_tquery(g_SQL,query);

    Info(playerid,"Water damaged your phone. Installed apps and SMS history were erased; Contacts were kept.");
    printf("[PHONE UI] Water damage wipe: player=%d dbid=%d; contacts preserved.",playerid,pData[playerid][pID]);
    return 1;
}
public PhoneUI_WaterTick()
{
    foreach(new playerid:Player)
    {
        if(!pData[playerid][IsLoggedIn] || Inventory_Count(playerid,"Phone")<1)
        {
            PhoneUIWaterSince[playerid]=0;
            PhoneUIWaterDamaged[playerid]=0;
            continue;
        }
        if(Fish_IsSwimming(playerid))
        {
            if(PhoneUIWaterSince[playerid]==0)
                PhoneUIWaterSince[playerid]=gettime();
            if(!PhoneUIWaterDamaged[playerid] &&
                gettime()-PhoneUIWaterSince[playerid]>=15)
                PhoneUI_WaterDamage(playerid);
        }
        else
        {
            PhoneUIWaterSince[playerid]=0;
            PhoneUIWaterDamaged[playerid]=0;
        }
    }
    return 1;
}
stock PhoneUI_Disconnect(playerid)
{
    PhoneDevice_Reset(playerid);
    PhoneUIWaterSince[playerid]=0;
    PhoneUIWaterDamaged[playerid]=0;
    PhoneUI_HideMain(playerid);
    PhoneUIMainCreated[playerid]=false;
    PhoneUIMainOpen[playerid]=false;
    PhoneUIMainPage[playerid]=0;
    PhoneUIAppCount[playerid]=0;
    PhoneUIStoreCount[playerid]=0;
    PhoneUISmsCount[playerid]=0;
    PhoneUISmsSelected[playerid]=0;
    PhoneUISmsReplyPhone[playerid]=0;
    PhoneUI_ResetInstalled(playerid);
    return 1;
}

stock PhoneUI_DeviceCheck(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn])
        return Error(playerid,"You must be logged in to use your phone.");
    if(Inventory_Count(playerid,"Phone")<1)
        return Error(playerid,"You do not have a Phone in your inventory.");
    if(!pData[playerid][pUsePhone])
        return Error(playerid,"Your phone is turned off.");
    return 1;
}
stock PhoneUI_ResetInstalled(playerid)
{
    for(new i;i<5;i++) PhoneUIInstalled[playerid][i]=false;
    return 1;
}
public PhoneUI_OnAppsLoaded(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Phone apps could not be loaded from the database.");
    PhoneUI_ResetInstalled(playerid);
    new rows=cache_num_rows(),key[32];
    for(new i;i<rows;i++)
    {
        cache_get_value_name(i,"app_key",key,sizeof(key));
        if(!strcmp(key,"arch_dana",true)) PhoneUIInstalled[playerid][PUI_INST_DANA]=true;
        else if(!strcmp(key,"invoice",true)) PhoneUIInstalled[playerid][PUI_INST_INVOICE]=true;
        else if(!strcmp(key,"mytax",true)) PhoneUIInstalled[playerid][PUI_INST_MYTAX]=true;
        else if(!strcmp(key,"service",true)) PhoneUIInstalled[playerid][PUI_INST_SERVICE]=true;
        else if(!strcmp(key,"myfaction",true)) PhoneUIInstalled[playerid][PUI_INST_MYFACTION]=true;
    }
    return PhoneUI_ShowMain(playerid);
}
stock PhoneUI_Open(playerid)
{
    if(!PhoneUI_DeviceCheck(playerid)) return 1;
    if(pData[playerid][pID]<1) return Error(playerid,"Character data is not ready yet.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT app_key FROM arch_phone_apps WHERE owner_id=%d",pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"PhoneUI_OnAppsLoaded","dd",playerid,pData[playerid][pID]);
    return 1;
}
stock PhoneUI_AddMain(playerid,appid,const label[])
{
    if(PhoneUIAppCount[playerid]>=16) return 0;
    new index=PhoneUIAppCount[playerid]++;
    PhoneUIAppMap[playerid][index]=appid;
    format(PhoneUIAppLabel[playerid][index],24,"%s",label);
    return 1;
}

stock PhoneUI_CreateMain(playerid)
{
    if(PhoneUIMainCreated[playerid]) return 1;

    PhoneUIBackground[playerid]=CreatePlayerTextDraw(playerid,184.0,82.0,"_");
    PlayerTextDrawFont(playerid,PhoneUIBackground[playerid],1);
    PlayerTextDrawLetterSize(playerid,PhoneUIBackground[playerid],0.0,35.0);
    PlayerTextDrawTextSize(playerid,PhoneUIBackground[playerid],456.0,397.0);
    PlayerTextDrawUseBox(playerid,PhoneUIBackground[playerid],1);
    PlayerTextDrawBoxColor(playerid,PhoneUIBackground[playerid],0x0E1117F2);
    PlayerTextDrawSetShadow(playerid,PhoneUIBackground[playerid],0);

    PhoneUITitle[playerid]=CreatePlayerTextDraw(playerid,202.0,99.0,"ARCHANTUM PHONE");
    PlayerTextDrawFont(playerid,PhoneUITitle[playerid],2);
    PlayerTextDrawLetterSize(playerid,PhoneUITitle[playerid],0.22,1.0);
    PlayerTextDrawColor(playerid,PhoneUITitle[playerid],0xD69E36FF);
    PlayerTextDrawSetShadow(playerid,PhoneUITitle[playerid],0);

    for(new i;i<12;i++)
    {
        new Float:x=204.0+(float(i%3)*84.0);
        new Float:y=132.0+(float(i/3)*62.0);
        PhoneUIAppButton[playerid][i]=CreatePlayerTextDraw(playerid,x+5.0,y+10.0,"APP");
        PlayerTextDrawFont(playerid,PhoneUIAppButton[playerid][i],1);
        PlayerTextDrawLetterSize(playerid,PhoneUIAppButton[playerid][i],0.15,0.95);
        PlayerTextDrawTextSize(playerid,PhoneUIAppButton[playerid][i],x+76.0,y+49.0);
        PlayerTextDrawUseBox(playerid,PhoneUIAppButton[playerid][i],1);
        PlayerTextDrawBoxColor(playerid,PhoneUIAppButton[playerid][i],0x202A36FF);
        PlayerTextDrawColor(playerid,PhoneUIAppButton[playerid][i],0xF5F7FAFF);
        PlayerTextDrawSetShadow(playerid,PhoneUIAppButton[playerid][i],0);
        PlayerTextDrawSetSelectable(playerid,PhoneUIAppButton[playerid][i],1);
    }

    PhoneUIPagePrev[playerid]=CreatePlayerTextDraw(playerid,228.0,380.0,"<");
    PlayerTextDrawFont(playerid,PhoneUIPagePrev[playerid],2);
    PlayerTextDrawLetterSize(playerid,PhoneUIPagePrev[playerid],0.22,1.0);
    PlayerTextDrawTextSize(playerid,PhoneUIPagePrev[playerid],244.0,397.0);
    PlayerTextDrawColor(playerid,PhoneUIPagePrev[playerid],0xD69E36FF);
    PlayerTextDrawSetSelectable(playerid,PhoneUIPagePrev[playerid],1);

    PhoneUIPageLabel[playerid]=CreatePlayerTextDraw(playerid,320.0,382.0,"PAGE 1 / 1");
    PlayerTextDrawAlignment(playerid,PhoneUIPageLabel[playerid],2);
    PlayerTextDrawFont(playerid,PhoneUIPageLabel[playerid],1);
    PlayerTextDrawLetterSize(playerid,PhoneUIPageLabel[playerid],0.15,0.8);
    PlayerTextDrawColor(playerid,PhoneUIPageLabel[playerid],0xD7DDE6FF);
    PlayerTextDrawSetShadow(playerid,PhoneUIPageLabel[playerid],0);

    PhoneUIPageNext[playerid]=CreatePlayerTextDraw(playerid,396.0,380.0,">");
    PlayerTextDrawFont(playerid,PhoneUIPageNext[playerid],2);
    PlayerTextDrawLetterSize(playerid,PhoneUIPageNext[playerid],0.22,1.0);
    PlayerTextDrawTextSize(playerid,PhoneUIPageNext[playerid],412.0,397.0);
    PlayerTextDrawColor(playerid,PhoneUIPageNext[playerid],0xD69E36FF);
    PlayerTextDrawSetSelectable(playerid,PhoneUIPageNext[playerid],1);

    PhoneUIClose[playerid]=CreatePlayerTextDraw(playerid,434.0,98.0,"X");
    PlayerTextDrawFont(playerid,PhoneUIClose[playerid],2);
    PlayerTextDrawLetterSize(playerid,PhoneUIClose[playerid],0.18,0.85);
    PlayerTextDrawTextSize(playerid,PhoneUIClose[playerid],450.0,115.0);
    PlayerTextDrawColor(playerid,PhoneUIClose[playerid],0xD69E36FF);
    PlayerTextDrawSetSelectable(playerid,PhoneUIClose[playerid],1);

    PhoneUIMainCreated[playerid]=true;
    return 1;
}

stock PhoneUI_HideMain(playerid)
{
    if(!PhoneUIMainCreated[playerid]) return 0;
    if(PhoneUIMainOpen[playerid]) CancelSelectTextDraw(playerid);
    PlayerTextDrawDestroy(playerid,PhoneUIBackground[playerid]);
    PlayerTextDrawDestroy(playerid,PhoneUITitle[playerid]);
    for(new i;i<12;i++) PlayerTextDrawDestroy(playerid,PhoneUIAppButton[playerid][i]);
    PlayerTextDrawDestroy(playerid,PhoneUIPagePrev[playerid]);
    PlayerTextDrawDestroy(playerid,PhoneUIPageNext[playerid]);
    PlayerTextDrawDestroy(playerid,PhoneUIPageLabel[playerid]);
    PlayerTextDrawDestroy(playerid,PhoneUIClose[playerid]);
    PhoneUIMainCreated[playerid]=false;
    PhoneUIMainOpen[playerid]=false;
    return 1;
}

stock PhoneUI_RenderMain(playerid)
{
    if(!PhoneUI_DeviceCheck(playerid)) return 1;
    PhoneUI_CreateMain(playerid);
    new pageCount=(PhoneUIAppCount[playerid]+11)/12;
    if(pageCount<1) pageCount=1;
    if(PhoneUIMainPage[playerid]>=pageCount) PhoneUIMainPage[playerid]=pageCount-1;
    if(PhoneUIMainPage[playerid]<0) PhoneUIMainPage[playerid]=0;

    for(new i;i<12;i++)
    {
        PlayerTextDrawHide(playerid,PhoneUIAppButton[playerid][i]);
        new appIndex=(PhoneUIMainPage[playerid]*12)+i;
        if(appIndex<PhoneUIAppCount[playerid])
        {
            PlayerTextDrawSetString(playerid,PhoneUIAppButton[playerid][i],PhoneUIAppLabel[playerid][appIndex]);
            PlayerTextDrawShow(playerid,PhoneUIAppButton[playerid][i]);
        }
    }
    new pageText[24];
    format(pageText,sizeof(pageText),"PAGE %d / %d",PhoneUIMainPage[playerid]+1,pageCount);
    PlayerTextDrawSetString(playerid,PhoneUIPageLabel[playerid],pageText);
    PlayerTextDrawShow(playerid,PhoneUIBackground[playerid]);
    PlayerTextDrawShow(playerid,PhoneUITitle[playerid]);
    PlayerTextDrawShow(playerid,PhoneUIPagePrev[playerid]);
    PlayerTextDrawShow(playerid,PhoneUIPageNext[playerid]);
    PlayerTextDrawShow(playerid,PhoneUIPageLabel[playerid]);
    PlayerTextDrawShow(playerid,PhoneUIClose[playerid]);
    PhoneUIMainOpen[playerid]=true;
    SelectTextDraw(playerid,0xD69E36FF);
    return 1;
}

stock PhoneUI_CloseMain(playerid)
{
    if(!PhoneUIMainOpen[playerid]) return 0;
    return PhoneDevice_Hide(playerid);
}

stock PhoneUI_HandleClick(playerid,PlayerText:clicked)
{
    if(!PhoneUIMainOpen[playerid]) return 0;
    if(clicked==PhoneUIClose[playerid]) return PhoneUI_HideMain(playerid);
    if(clicked==PhoneUIPagePrev[playerid])
    {
        if(PhoneUIMainPage[playerid]>0) PhoneUIMainPage[playerid]--;
        return PhoneUI_RenderMain(playerid);
    }
    if(clicked==PhoneUIPageNext[playerid])
    {
        new pageCount=(PhoneUIAppCount[playerid]+11)/12;
        if(PhoneUIMainPage[playerid]<pageCount-1) PhoneUIMainPage[playerid]++;
        return PhoneUI_RenderMain(playerid);
    }
    for(new i;i<12;i++)
    {
        if(clicked==PhoneUIAppButton[playerid][i])
        {
            new appIndex=(PhoneUIMainPage[playerid]*12)+i;
            if(appIndex>=PhoneUIAppCount[playerid]) return 1;
            PhoneUI_HideMain(playerid);
            return PhoneUI_HandleDialog(playerid,PHONE_UI_MAIN,1,appIndex,"");
        }
    }
    return 0;
}

stock PhoneUI_ShowMain(playerid)
{
    if(!PhoneUI_DeviceCheck(playerid)) return 1;
    PhoneUIAppCount[playerid]=0;
    PhoneUIMainPage[playerid]=0;
    PhoneUI_AddMain(playerid,PUI_MAIN_CALL,"Calling");
    PhoneUI_AddMain(playerid,PUI_MAIN_SMS,"SMS");
    PhoneUI_AddMain(playerid,PUI_MAIN_CONTACTS,"Contacts");
    PhoneUI_AddMain(playerid,PUI_MAIN_SELFIE,"Selfie");
    PhoneUI_AddMain(playerid,PUI_MAIN_STORE,"App Store");
    if(PhoneUIInstalled[playerid][PUI_INST_DANA]&&pData[playerid][pBankRek]>0)
        PhoneUI_AddMain(playerid,PUI_MAIN_DANA,"Arch Dana");
    if(PhoneUIInstalled[playerid][PUI_INST_INVOICE])
        PhoneUI_AddMain(playerid,PUI_MAIN_INVOICE,"Invoice");
    if(PhoneUIInstalled[playerid][PUI_INST_MYTAX])
        PhoneUI_AddMain(playerid,PUI_MAIN_MYTAX,"MyTax");
    if(PhoneUIInstalled[playerid][PUI_INST_SERVICE])
        PhoneUI_AddMain(playerid,PUI_MAIN_SERVICE,"Service");
    if(PhoneUIInstalled[playerid][PUI_INST_MYFACTION]&&pData[playerid][pFaction]>0)
        PhoneUI_AddMain(playerid,PUI_MAIN_MYFACTION,"MyFaction");
    if(pData[playerid][pGpsIns]>0)
        PhoneUI_AddMain(playerid,PUI_MAIN_GPS,"GPS");
    if(pData[playerid][pTwtIns]>0)
        PhoneUI_AddMain(playerid,PUI_MAIN_TWITTER,"Archwitter");
    if(pData[playerid][pAonaIns]>0)
        PhoneUI_AddMain(playerid,PUI_MAIN_NEWS,"News Agency");
    if(pData[playerid][pRadarIns]>0)
        PhoneUI_AddMain(playerid,PUI_MAIN_FISHING,"Fishing Radar");
    PhoneUI_AddMain(playerid,PUI_MAIN_SHARELOC,"Share Location");
    return PhoneDevice_Show(playerid);
}
stock PhoneUI_AddStore(playerid,appid,const label[],bool:installed,list[])
{
    if(PhoneUIStoreCount[playerid]>=6) return 0;
    PhoneUIStoreMap[playerid][PhoneUIStoreCount[playerid]++]=appid;
    new status[20],line[128];
    if(installed) format(status,sizeof(status),"Installed");
    else format(status,sizeof(status),"Download");
    format(line,sizeof(line),"%s\t%s\n",label,status);
    strcat(list,line,1024);
    return 1;
}
stock PhoneUI_ShowStore(playerid)
{
    new list[1024];
    PhoneUIStoreCount[playerid]=0;
    format(list,sizeof(list),"Application\tStatus\n");
    if(pData[playerid][pBankRek]>0)
        PhoneUI_AddStore(playerid,PUI_STORE_DANA,"Arch Dana",PhoneUIInstalled[playerid][PUI_INST_DANA],list);
    PhoneUI_AddStore(playerid,PUI_STORE_INVOICE,"Invoice",PhoneUIInstalled[playerid][PUI_INST_INVOICE],list);
    PhoneUI_AddStore(playerid,PUI_STORE_MYTAX,"MyTax",PhoneUIInstalled[playerid][PUI_INST_MYTAX],list);
    PhoneUI_AddStore(playerid,PUI_STORE_SERVICE,"Service",PhoneUIInstalled[playerid][PUI_INST_SERVICE],list);
    if(pData[playerid][pFaction]>0)
        PhoneUI_AddStore(playerid,PUI_STORE_MYFACTION,"MyFaction",PhoneUIInstalled[playerid][PUI_INST_MYFACTION],list);
    PhoneUI_AddStore(playerid,PUI_STORE_LEGACY,"Legacy Apps (GPS / Archwitter / News / Fishing)",false,list);
    return ShowPlayerDialog(playerid,PHONE_UI_STORE,DIALOG_STYLE_TABLIST_HEADERS,"App Store",list,"Install","Back");
}
stock PhoneUI_ShowLegacyStore(playerid)
{
    new list[512],twt[24],gps[24],ads[24],radar[24];
    if(pData[playerid][pTwtIns]>0) format(twt,sizeof(twt),"Installed");
    else format(twt,sizeof(twt),"Download");
    if(pData[playerid][pGpsIns]>0) format(gps,sizeof(gps),"Installed");
    else format(gps,sizeof(gps),"Download");
    if(pData[playerid][pAonaIns]>0) format(ads,sizeof(ads),"Installed");
    else format(ads,sizeof(ads),"Download");
    if(pData[playerid][pRadarIns]>0) format(radar,sizeof(radar),"Installed");
    else format(radar,sizeof(radar),"Download");
    format(list,sizeof(list),
        "Application\tStatus\nArchwitter (6 credits)\t%s\nGPS (8 credits)\t%s\nNews Agency (8 credits)\t%s\nFishing Radar (5 credits)\t%s",
        twt,gps,ads,radar);
    return ShowPlayerDialog(playerid,DIALOG_APPSTORE,DIALOG_STYLE_TABLIST_HEADERS,"Legacy App Store",list,"Download","Back");
}
stock PhoneUI_Install(playerid,appid)
{
    if(appid==PUI_STORE_LEGACY) return PhoneUI_ShowLegacyStore(playerid);
    if(appid==PUI_STORE_DANA&&pData[playerid][pBankRek]<1)
        return Error(playerid,"Arch Dana requires an active bank account.");
    if(appid==PUI_STORE_MYFACTION&&pData[playerid][pFaction]<1)
        return Error(playerid,"MyFaction is available to faction members only.");
    if(appid<0||appid>=5) return Error(playerid,"Invalid application.");
    if(PhoneUIInstalled[playerid][appid]) return Error(playerid,"This app is already installed.");
    new key[24],query[256];
    switch(appid)
    {
        case PUI_STORE_DANA: format(key,sizeof(key),"arch_dana");
        case PUI_STORE_INVOICE: format(key,sizeof(key),"invoice");
        case PUI_STORE_MYTAX: format(key,sizeof(key),"mytax");
        case PUI_STORE_SERVICE: format(key,sizeof(key),"service");
        case PUI_STORE_MYFACTION: format(key,sizeof(key),"myfaction");
    }
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT IGNORE INTO arch_phone_apps (owner_id,app_key) VALUES (%d,'%s')",
        pData[playerid][pID],key);
    mysql_tquery(g_SQL,query,"PhoneUI_OnInstall","ddd",playerid,pData[playerid][pID],appid);
    GameTextForPlayer(playerid,"Installing...",2000,4);
    return 1;
}
public PhoneUI_OnInstall(playerid,playerdbid,appid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"The app could not be installed.");
    if(appid<0||appid>=5) return 1;
    PhoneUIInstalled[playerid][appid]=true;
    Info(playerid,"App installed successfully.");
    return PhoneUI_ShowMain(playerid);
}
stock PhoneUI_OpenBank(playerid)
{
    if(pData[playerid][pBankRek]<1) return Error(playerid,"Arch Dana requires an active bank account.");
    new bankMenu[96];
    format(bankMenu,sizeof(bankMenu),"Check Balance\nTransfer Money\nPaycheck App");
    return ShowPlayerDialog(playerid,DIALOG_MBANK,DIALOG_STYLE_LIST,"Archantum | Arch Dana",bankMenu,"Select","Back");
}
stock PhoneUI_OpenGPS(playerid)
{
    return ShowPlayerDialog(playerid,DIALOG_GPS,DIALOG_STYLE_LIST,"GPS Menu",
        "Disable GPS\nPublic GPS\nFaction GPS\nPersonal GPS\nNearest GPS\nCity Hall\nDriving School\nBank Central\nValet Apartement\nJobs Location\nCmd Job","Select","Close");
}
stock PhoneUI_OpenArchwitter(playerid)
{
    return ShowPlayerDialog(playerid,TWITTER_MENU,DIALOG_STYLE_LIST,"Archwitter","Set Username\nPost Message","Select","Back");
}
stock PhoneUI_ShowInbox(playerid)
{
    if(!PhoneUI_DeviceCheck(playerid)) return 1;
    if(pData[playerid][pPhone]<=0) return Error(playerid,"Insert a SIM card before opening SMS.");
    new query[768];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT s.peer_phone,s.body,s.direction,s.created_at,COALESCE(NULLIF(pb.cname,''),CAST(s.peer_phone AS CHAR)) AS peer_name FROM arch_phone_sms s LEFT JOIN phonebook pb ON pb.owner=s.owner_id AND pb.cnumber=s.peer_phone WHERE s.owner_id=%d ORDER BY s.id DESC LIMIT %d",
        pData[playerid][pID],PUI_SMS_LIMIT);
    mysql_tquery(g_SQL,query,"PhoneUI_OnInboxLoaded","dd",playerid,pData[playerid][pID]);
    return 1;
}
public PhoneUI_OnInboxLoaded(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"SMS Inbox could not be loaded.");
    PhoneUISmsCount[playerid]=0;
    new rows=cache_num_rows(),list[4096],line[192],direction[8];
    if(rows>PUI_SMS_LIMIT) rows=PUI_SMS_LIMIT;
    format(list,sizeof(list),"Type\tContact\tDate\nNew SMS\t-\t-\n");
    for(new i;i<rows;i++)
    {
        cache_get_value_name_int(i,"peer_phone",PhoneUISmsPhone[playerid][i]);
        cache_get_value_name_int(i,"direction",PhoneUISmsDirection[playerid][i]);
        cache_get_value_name(i,"peer_name",PhoneUISmsName[playerid][i],40);
        cache_get_value_name(i,"body",PhoneUISmsBody[playerid][i],51);
        cache_get_value_name(i,"created_at",PhoneUISmsDate[playerid][i],24);
        if(PhoneUISmsDirection[playerid][i]==0) format(direction,sizeof(direction),"IN");
        else format(direction,sizeof(direction),"OUT");
        format(line,sizeof(line),"%s\t%s\t%s\n",direction,PhoneUISmsName[playerid][i],PhoneUISmsDate[playerid][i]);
        strcat(list,line,sizeof(list));
        PhoneUISmsCount[playerid]++;
    }
    return ShowPlayerDialog(playerid,PHONE_UI_SMS_LIST,DIALOG_STYLE_TABLIST_HEADERS,"SMS | Inbox",list,"Open","Close");
}
stock PhoneUI_SendSMS(playerid,params[])
{
    if(!PhoneUI_DeviceCheck(playerid)) return 1;
    if(pData[playerid][pPhone]<=0) return Error(playerid,"Insert a SIM card first.");
    if(pData[playerid][pPhoneCredit]<=0) return Error(playerid,"You do not have enough phone credit.");
    if(pData[playerid][pInjured]!=0) return Error(playerid,"You cannot send SMS while injured.");
    if(IsPlayerInRangeOfPoint(playerid,50,2184.32,-1023.32,1018.68))
        return Error(playerid,"You cannot send SMS from the OOC Zone.");
    if(GetSignalNearest(playerid)==0)
        return Error(playerid,"Your phone has no signal in this area.");
    new ph,text[51];
    if(sscanf(params,"dS()[50]",ph,text))
        return Usage(playerid,"/sms [phone number] [message max 50 characters]");
    if(ph<1||ph>999999999||isnull(text)||strlen(text)>50)
        return Error(playerid,"Invalid phone number, empty message, or message exceeds 50 characters.");
    if(ph==pData[playerid][pPhone]) return Error(playerid,"You cannot send an SMS to your own number.");
    foreach(new ii:Player)
    {
        if(pData[ii][pPhone]!=ph) continue;
        if(!pData[ii][IsLoggedIn]||pData[ii][pUsePhone]==0||Inventory_Count(ii,"Phone")<1)
            return Error(playerid,"The recipient's phone is offline.");
        if(GetSignalNearest(ii)==0)
            return Error(playerid,"The recipient's phone has no signal.");
        if(IsPlayerInRangeOfPoint(ii,20,2179.9531,-1009.7586,1021.6880))
            return Error(playerid,"The recipient is in the OOC Zone.");
        SendClientMessageEx(playerid,COLOR_YELLOW,"[SMS to %d]"WHITE_E" %s",ph,text);
        SendClientMessageEx(ii,COLOR_YELLOW,"[SMS from %d]"WHITE_E" %s",pData[playerid][pPhone],text);
        Info(ii,"Message saved to your SMS Inbox. Open Phone > SMS to view the conversation.");
        PlayerPlaySound(ii,6003,0,0,0);
        pData[ii][pSMS]=pData[playerid][pPhone];
        pData[playerid][pPhoneCredit]--;
        new query[512];
        mysql_format(g_SQL,query,sizeof(query),
            "INSERT INTO arch_phone_sms (owner_id,peer_phone,body,direction) VALUES (%d,%d,'%e',1),(%d,%d,'%e',0)",
            pData[playerid][pID],ph,text,pData[ii][pID],pData[playerid][pPhone],text);
        mysql_tquery(g_SQL,query);
        return 1;
    }
    return Error(playerid,"That phone number is not active.");
}
stock PhoneUI_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==PHONE_UI_SHARELOC)
    {
        if(!response) return PhoneUI_ShowMain(playerid);
        if(!PhoneUI_DeviceCheck(playerid)) return 1;
        if(pData[playerid][pPhone]<=0) return Error(playerid,"Masukkan SIM card terlebih dahulu.");
        if(GetSignalNearest(playerid)==0) return Error(playerid,"Ponsel tidak mendapatkan sinyal di wilayah ini.");
        new otherid;
        if(sscanf(inputtext,"u",otherid)) return ShowPlayerDialog(playerid,PHONE_UI_SHARELOC,DIALOG_STYLE_INPUT,
            "Phone | Share Location","ID/nama pemain tidak valid. Masukkan tujuan lagi:","Share","Back");
        if(otherid==INVALID_PLAYER_ID||!IsPlayerConnected(otherid)||!pData[otherid][IsLoggedIn])
            return Error(playerid,"Pemain tujuan tidak online atau belum spawn.");
        if(otherid==playerid) return Error(playerid,"Kamu tidak bisa membagikan lokasi ke diri sendiri.");
        if(pData[otherid][pPhone]<=0||!pData[otherid][pUsePhone])
            return Error(playerid,"Pemain tujuan tidak memiliki ponsel aktif.");
        new Float:x,Float:y,Float:z;
        GetPlayerPos(playerid,x,y,z);
        SetPlayerRaceCheckpoint(otherid,1,x,y,z,0.0,0.0,0.0,3.5);
        Info(otherid,"%s telah membagikan lokasi kepadamu.",ReturnName(playerid));
        Info(playerid,"Lokasi berhasil dibagikan kepada %s.",ReturnName(otherid));
        return 1;
    }
    if(dialogid==PHONE_UI_MAIN)
    {
        if(!response) return 1;
        if(listitem<0||listitem>=PhoneUIAppCount[playerid]) return 1;
        switch(PhoneUIAppMap[playerid][listitem])
        {
            case PUI_MAIN_CALL:
            {
                return ShowPlayerDialog(playerid,PHONE_UI_CALL_NUMBER,DIALOG_STYLE_INPUT,"Phone | Calling","Enter the recipient's phone number:","Call","Back");
            }
            case PUI_MAIN_SMS:
            {
                return PhoneUI_ShowInbox(playerid);
            }
            case PUI_MAIN_CONTACTS:
            {
                return DisplayContact(playerid);
            }
            case PUI_MAIN_SELFIE:
            {
                return callcmd::camera(playerid,"14");
            }
            case PUI_MAIN_STORE:
            {
                return PhoneUI_ShowStore(playerid);
            }
            case PUI_MAIN_DANA:
            {
                return PhoneUI_OpenBank(playerid);
            }
            case PUI_MAIN_INVOICE:
            {
                return FactionCore_ShowInvoices(playerid);
            }
            case PUI_MAIN_MYTAX:
            {
                return ShowPlayerDialog(playerid,MYTAX_MENU,DIALOG_STYLE_LIST,"MyTax Application","Business Tax\\nHouse Tax\\nDealer Tax\\nVending Tax","Select","Back");
            }
            case PUI_MAIN_SERVICE:
            {
                return PhoneApps_PublicOpen(playerid);
            }
            case PUI_MAIN_MYFACTION:
            {
                if(pData[playerid][pFaction]<1) return Error(playerid,"MyFaction is only available to faction members.");
                return PhoneApps_FactionMenu(playerid);
            }
            case PUI_MAIN_GPS:
            {
                if(pData[playerid][pGpsIns]<1) return Error(playerid,"GPS is not installed.");
                return callcmd::gps(playerid,"");
            }
            case PUI_MAIN_TWITTER:
            {
                if(pData[playerid][pTwtIns]<1) return Error(playerid,"Archwitter is not installed.");
                return PhoneUI_OpenArchwitter(playerid);
            }
            case PUI_MAIN_NEWS:
            {
                if(pData[playerid][pAonaIns]<1) return Error(playerid,"News Agency is not installed.");
                return ShowAdsLog(playerid);
            }
            case PUI_MAIN_FISHING:
            {
                if(pData[playerid][pRadarIns]<1) return Error(playerid,"Fishing Radar is not installed.");
                return ShowPlayerDialog(playerid,0x7F54,DIALOG_STYLE_LIST,"Fishing Radar","High Radar\\nCek Radar\\nFishing Point","Select","Back");
            }
            case PUI_MAIN_SHARELOC:
            {
                return ShowPlayerDialog(playerid,PHONE_UI_SHARELOC,DIALOG_STYLE_INPUT,
                    "Phone | Share Location","Masukkan ID atau nama pemain tujuan:","Share","Back");
            }
        }
        return 1;
    }
    if(dialogid==PHONE_UI_STORE)
    {
        if(!response) return PhoneUI_ShowMain(playerid);
        if(listitem<0||listitem>=PhoneUIStoreCount[playerid]) return PhoneUI_ShowStore(playerid);
        return PhoneUI_Install(playerid,PhoneUIStoreMap[playerid][listitem]);
    }
    if(dialogid==PHONE_UI_CALL_NUMBER)
    {
        if(!response) return PhoneUI_ShowMain(playerid);
        new number;
        if(sscanf(inputtext,"d",number)||number<1||number>999999999)
            return Error(playerid,"Invalid phone number.");
        new params[24];
        format(params,sizeof(params),"%d",number);
        return callcmd::call(playerid,params);
    }
    if(dialogid==PHONE_UI_SMS_LIST)
    {
        if(!response) return PhoneUI_ShowMain(playerid);
        if(listitem==0)
        {
            PhoneUISmsReplyPhone[playerid]=0;
            return ShowPlayerDialog(playerid,PHONE_UI_SMS_NUMBER,DIALOG_STYLE_INPUT,"SMS | New Message","Enter the recipient's phone number:","Next","Cancel");
        }
        if(listitem<1||listitem>PhoneUISmsCount[playerid]) return 1;
        PhoneUISmsSelected[playerid]=listitem-1;
        new index=PhoneUISmsSelected[playerid],detail[512],direction[12];
        if(PhoneUISmsDirection[playerid][index]==0) format(direction,sizeof(direction),"Received");
        else format(direction,sizeof(direction),"Sent");
        format(detail,sizeof(detail),"%s | %s\nPhone: %d\nDate: %s\n\n%s",
            direction,PhoneUISmsName[playerid][index],PhoneUISmsPhone[playerid][index],
            PhoneUISmsDate[playerid][index],PhoneUISmsBody[playerid][index]);
        PhoneUISmsReplyPhone[playerid]=PhoneUISmsPhone[playerid][index];
        return ShowPlayerDialog(playerid,PHONE_UI_SMS_DETAIL,DIALOG_STYLE_MSGBOX,"SMS | Detail",detail,"Reply","Back");
    }
    if(dialogid==PHONE_UI_SMS_DETAIL)
    {
        if(!response) return PhoneUI_ShowInbox(playerid);
        if(PhoneUISmsReplyPhone[playerid]<1) return PhoneUI_ShowInbox(playerid);
        return ShowPlayerDialog(playerid,PHONE_UI_SMS_BODY,DIALOG_STYLE_INPUT,"SMS | Reply","Write a message (up to 50 characters):","Send","Cancel");
    }
    if(dialogid==PHONE_UI_SMS_NUMBER)
    {
        if(!response) return PhoneUI_ShowInbox(playerid);
        new number;
        if(sscanf(inputtext,"d",number)||number<1||number>999999999)
            return Error(playerid,"Invalid phone number.");
        PhoneUISmsReplyPhone[playerid]=number;
        return ShowPlayerDialog(playerid,PHONE_UI_SMS_BODY,DIALOG_STYLE_INPUT,"SMS | New Message","Write a message (up to 50 characters):","Send","Cancel");
    }
    if(dialogid==PHONE_UI_SMS_BODY)
    {
        if(!response) return PhoneUI_ShowInbox(playerid);
        if(isnull(inputtext)||strlen(inputtext)>50)
            return Error(playerid,"Message must contain 1-50 characters.");
        new params[128];
        format(params,sizeof(params),"%d %s",PhoneUISmsReplyPhone[playerid],inputtext);
        PhoneUI_SendSMS(playerid,params);
        return 1;
    }
    return 0;
}
