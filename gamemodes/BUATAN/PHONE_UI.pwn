// Archantum Phone launcher, persistent installs and SMS inbox.
#define PHONE_UI_MAIN 0x7E37
#define PHONE_UI_CALL_NUMBER 0x7E31
#define PHONE_UI_SMS_LIST 0x7E32
#define PHONE_UI_SMS_DETAIL 0x7E33
#define PHONE_UI_SMS_NUMBER 0x7E34
#define PHONE_UI_SMS_BODY 0x7E35
#define PHONE_UI_STORE 0x7E36
#define PHONE_UI_SHARELOC 0x7E38
#define PHONE_UI_SETTINGS 0x7E39
#define PHONE_UI_YELLOW 0x7E3A
#define PHONE_UI_ABOUT 0x7E3B
#define PHONE_UI_POWER 0x7E3F
#define PHONE_UI_AIRDROP_TARGET 0x7E3C
#define PHONE_UI_AIRDROP_ITEMS 0x7E3D
#define PHONE_UI_AIRDROP_AMOUNT 0x7E3E
#define PUI_AIRDROP_TARGET_LIMIT 20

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
#define PUI_MAIN_AIRDROP 15
#define PUI_MAIN_SETTINGS 16
#define PUI_MAIN_GOJEK 17
#define PUI_MAIN_YELLOW 18

#define PUI_STORE_DANA 0
#define PUI_STORE_INVOICE 1
#define PUI_STORE_MYTAX 2
#define PUI_STORE_SERVICE 3
#define PUI_STORE_MYFACTION 4
#define PUI_STORE_TWITTER 5
#define PUI_STORE_GPS 6
#define PUI_STORE_NEWS 7
#define PUI_STORE_FISHING 8
#define PUI_INST_DANA 0
#define PUI_INST_INVOICE 1
#define PUI_INST_MYTAX 2
#define PUI_INST_SERVICE 3
#define PUI_INST_MYFACTION 4

#define PUI_SMS_LIMIT 20

new PhoneUIAppMap[MAX_PLAYERS][20],PhoneUIAppCount[MAX_PLAYERS];
new PhoneUIStoreMap[MAX_PLAYERS][9],PhoneUIStoreCount[MAX_PLAYERS];
new bool:PhoneUIInstalled[MAX_PLAYERS][5];
new PhoneUISmsCount[MAX_PLAYERS],PhoneUISmsSelected[MAX_PLAYERS];
new PhoneUISmsPhone[MAX_PLAYERS][PUI_SMS_LIMIT];
new PhoneUISmsDirection[MAX_PLAYERS][PUI_SMS_LIMIT];
new PhoneUISmsName[MAX_PLAYERS][PUI_SMS_LIMIT][40];
new PhoneUISmsBody[MAX_PLAYERS][PUI_SMS_LIMIT][51];
new PhoneUISmsDate[MAX_PLAYERS][PUI_SMS_LIMIT][24];
new PhoneUISmsReplyPhone[MAX_PLAYERS];
new PhoneUIWaterSince[MAX_PLAYERS],PhoneUIWaterDamaged[MAX_PLAYERS];
new PhoneUIAirdropTargets[MAX_PLAYERS][PUI_AIRDROP_TARGET_LIMIT];
new PhoneUIAirdropTargetCount[MAX_PLAYERS];
new PhoneUIAirdropSelectedTarget[MAX_PLAYERS];
new PhoneUIAirdropItemSlots[MAX_PLAYERS][MAX_INVENTORY];
new PhoneUIAirdropItemCount[MAX_PLAYERS];
new PhoneUIAirdropSelectedSlot[MAX_PLAYERS];
new PhoneUIWaterTimer;
new bool:PhoneUIMainOpen[MAX_PLAYERS];
new PhoneUIMainPage[MAX_PLAYERS];
new PhoneUIAppLabel[MAX_PLAYERS][20][24];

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
    PhoneUIMainOpen[playerid]=false;
    PhoneUIMainPage[playerid]=0;
    PhoneUIAppCount[playerid]=0;
    PhoneUIStoreCount[playerid]=0;
    PhoneUISmsCount[playerid]=0;
    PhoneUISmsSelected[playerid]=0;
    PhoneUISmsReplyPhone[playerid]=0;
    PhoneUIAirdropTargetCount[playerid]=0;
    PhoneUIAirdropSelectedTarget[playerid]=INVALID_PLAYER_ID;
    PhoneUIAirdropItemCount[playerid]=0;
    PhoneUIAirdropSelectedSlot[playerid]=-1;
    PhoneUI_ResetInstalled(playerid);
    return 1;
}

stock PhoneUI_BaseCheck(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn])
        return Error(playerid,"You must be logged in to use your phone.");
    if(pData[playerid][pInjured]!=0)
        return Error(playerid,"Kamu tidak dapat menggunakan Phone saat injured.");
    if(Inventory_Count(playerid,"Phone")<1)
        return Error(playerid,"You do not have a Phone in your inventory.");
    if(pData[playerid][pPhone]<=0)
        return Error(playerid,"Masukkan SIM card aktif sebelum menggunakan Phone.");
    return 1;
}
stock PhoneUI_DeviceCheck(playerid)
{
    if(!PhoneUI_BaseCheck(playerid)) return 0;
    if(!pData[playerid][pUsePhone])
        return Error(playerid,"Ponsel sedang mati. Tekan tombol Power pada perangkat.");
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
    if(PhoneUIMainOpen[playerid]) return PhoneDevice_Render(playerid);
    return 1;
}
stock PhoneUI_Open(playerid)
{
    if(!PhoneUI_BaseCheck(playerid)) return 1;
    if(pData[playerid][pID]<1) return Error(playerid,"Character data is not ready yet.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT app_key FROM arch_phone_apps WHERE owner_id=%d",pData[playerid][pID]);
    // Open the physical interface immediately; the database callback refreshes app states.
    PhoneUI_ShowMain(playerid);
    mysql_tquery(g_SQL,query,"PhoneUI_OnAppsLoaded","dd",playerid,pData[playerid][pID]);
    return 1;
}
stock PhoneUI_AddMain(playerid,appid,const label[])
{
    if(PhoneUIAppCount[playerid]>=20) return 0;
    new index=PhoneUIAppCount[playerid]++;
    PhoneUIAppMap[playerid][index]=appid;
    format(PhoneUIAppLabel[playerid][index],24,"%s",label);
    return 1;
}

stock PhoneUI_HideMain(playerid)
{
    return PhoneDevice_Hide(playerid);
}

stock PhoneUI_CloseMain(playerid)
{
    if(!PhoneUIMainOpen[playerid]) return 0;
    return PhoneDevice_Hide(playerid);
}

stock PhoneUI_ShowAirdrop(playerid)
{
    if(!PhoneUI_DeviceCheck(playerid)) return 1;
    if(IsAtEvent[playerid]) return Error(playerid,"Airdrop tidak tersedia saat event berlangsung.");

    PhoneUIAirdropTargetCount[playerid]=0;
    new list[1200],line[96];
    format(list,sizeof(list),"Nearby Player\n");
    foreach(new targetid:Player)
    {
        if(targetid==playerid || !IsPlayerConnected(targetid) || !pData[targetid][IsLoggedIn])
            continue;
        if(!IsPlayerNearPlayer(playerid,targetid,6.0))
            continue;
        if(PhoneUIAirdropTargetCount[playerid]>=PUI_AIRDROP_TARGET_LIMIT)
            break;
        PhoneUIAirdropTargets[playerid][PhoneUIAirdropTargetCount[playerid]++]=targetid;
        format(line,sizeof(line),"%s (ID: %d)\n",pData[targetid][pName],targetid);
        strcat(list,line,sizeof(list));
    }
    if(PhoneUIAirdropTargetCount[playerid]<1)
        return Error(playerid,"Tidak ada pemain dalam jarak 6 meter untuk Airdrop.");
    return ShowPlayerDialog(playerid,PHONE_UI_AIRDROP_TARGET,DIALOG_STYLE_LIST,
        "Phone | AidDrop - Select Player",list,"Next","Cancel");
}

stock PhoneUI_ShowAirdropItems(playerid)
{
    new target=PhoneUIAirdropSelectedTarget[playerid];
    if(target<0 || target>=MAX_PLAYERS || !IsPlayerConnected(target) ||
        !pData[target][IsLoggedIn] || target==playerid ||
        !IsPlayerNearPlayer(playerid,target,6.0))
        return Error(playerid,"Pemain tujuan sudah tidak berada di dekatmu.");

    PhoneUIAirdropItemCount[playerid]=0;
    new list[2048],line[112],itemName[32];
    format(list,sizeof(list),"Item\tAvailable\n");
    for(new slot;slot<MAX_INVENTORY;slot++)
    {
        if(!InventoryData[playerid][slot][invExists] ||
            InventoryData[playerid][slot][invQuantity]<1)
            continue;
        strunpack(itemName,InventoryData[playerid][slot][invItem]);
        if((!strcmp(itemName,"Backpack",true)||!strcmp(itemName,"Tas",true)) &&
            Inv_BagExtraUsed(playerid))
            continue;
        PhoneUIAirdropItemSlots[playerid][PhoneUIAirdropItemCount[playerid]++]=slot;
        format(line,sizeof(line),"%s\t%d\n",itemName,InventoryData[playerid][slot][invQuantity]);
        strcat(list,line,sizeof(list));
    }
    if(PhoneUIAirdropItemCount[playerid]<1)
        return Error(playerid,"Tidak ada item yang bisa dikirim melalui Airdrop.");
    return ShowPlayerDialog(playerid,PHONE_UI_AIRDROP_ITEMS,DIALOG_STYLE_TABLIST_HEADERS,
        "Phone | AidDrop - Select Item",list,"Select","Back");
}

stock PhoneUI_ShowMain(playerid)
{
    if(!PhoneUI_BaseCheck(playerid)) return 1;
    PhoneUIAppCount[playerid]=0;
    PhoneUIMainPage[playerid]=0;
    PhoneUI_AddMain(playerid,PUI_MAIN_AIRDROP,"Drop");
    PhoneUI_AddMain(playerid,PUI_MAIN_SERVICE,"Serv");
    PhoneUI_AddMain(playerid,PUI_MAIN_DANA,"Dana");
    PhoneUI_AddMain(playerid,PUI_MAIN_TWITTER,"Twit");
    PhoneUI_AddMain(playerid,PUI_MAIN_GOJEK,"Ride");
    PhoneUI_AddMain(playerid,PUI_MAIN_GPS,"Maps");
    PhoneUI_AddMain(playerid,PUI_MAIN_SETTINGS,"Set");
    PhoneUI_AddMain(playerid,PUI_MAIN_YELLOW,"Yell");
    PhoneUI_AddMain(playerid,PUI_MAIN_CALL,"Call");
    PhoneUI_AddMain(playerid,PUI_MAIN_CONTACTS,"Book");
    PhoneUI_AddMain(playerid,PUI_MAIN_SMS,"SMS");
    PhoneUI_AddMain(playerid,PUI_MAIN_SELFIE,"Self");
    PhoneUI_AddMain(playerid,PUI_MAIN_STORE,"Store");
    PhoneUI_AddMain(playerid,PUI_MAIN_INVOICE,"Bill");
    PhoneUI_AddMain(playerid,PUI_MAIN_MYTAX,"Tax");
    PhoneUI_AddMain(playerid,PUI_MAIN_MYFACTION,"Fact");
    PhoneUI_AddMain(playerid,PUI_MAIN_NEWS,"News");
    PhoneUI_AddMain(playerid,PUI_MAIN_FISHING,"Fish");
    PhoneUI_AddMain(playerid,PUI_MAIN_SHARELOC,"Share");
    return PhoneDevice_Show(playerid);
}
stock PhoneUI_AddStore(playerid,appid,const label[],bool:installed,list[])
{
    if(PhoneUIStoreCount[playerid]>=9) return 0;
    PhoneUIStoreMap[playerid][PhoneUIStoreCount[playerid]++]=appid;
    new status[20],line[128];
    if(installed) format(status,sizeof(status),"Installed");
    else format(status,sizeof(status),"Belum terinstal");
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
    PhoneUI_AddStore(playerid,PUI_STORE_TWITTER,"Archwitter",pData[playerid][pTwtIns]>0,list);
    PhoneUI_AddStore(playerid,PUI_STORE_GPS,"GPS",pData[playerid][pGpsIns]>0,list);
    PhoneUI_AddStore(playerid,PUI_STORE_NEWS,"News Agency",pData[playerid][pAonaIns]>0,list);
    PhoneUI_AddStore(playerid,PUI_STORE_FISHING,"Fishing Radar",pData[playerid][pRadarIns]>0,list);
    return ShowPlayerDialog(playerid,PHONE_UI_STORE,DIALOG_STYLE_TABLIST_HEADERS,"App Store",list,"Install","Back");
}
stock PhoneUI_Install(playerid,appid)
{
    if(appid==PUI_STORE_DANA&&pData[playerid][pBankRek]<1)
        return Error(playerid,"Arch Dana requires an active bank account.");
    if(appid==PUI_STORE_MYFACTION&&pData[playerid][pFaction]<1)
        return Error(playerid,"MyFaction is available to faction members only.");
    if(appid<0||appid>8) return Error(playerid,"Invalid application.");
    if(appid>=PUI_STORE_TWITTER)
    {
        new bool:installed=false,credit=0;
        switch(appid)
        {
            case PUI_STORE_TWITTER:
            {
                installed=pData[playerid][pTwtIns]>0;
                credit=6;
            }
            case PUI_STORE_GPS:
            {
                installed=pData[playerid][pGpsIns]>0;
                credit=8;
            }
            case PUI_STORE_NEWS:
            {
                installed=pData[playerid][pAonaIns]>0;
                credit=8;
            }
            case PUI_STORE_FISHING:
            {
                installed=pData[playerid][pRadarIns]>0;
                credit=5;
            }
        }
        if(installed) return Error(playerid,"Aplikasi sudah terinstal.");
        if(pData[playerid][pPhoneCredit]<credit)
            return Error(playerid,"Kredit telepon tidak cukup untuk mengunduh aplikasi.");
        switch(appid)
        {
            case PUI_STORE_TWITTER: SetTimerEx("DownloadTwitter",10000,false,"i",playerid);
            case PUI_STORE_GPS: SetTimerEx("DownloadGps",10000,false,"i",playerid);
            case PUI_STORE_NEWS: SetTimerEx("DownloadAona",10000,false,"i",playerid);
            case PUI_STORE_FISHING: SetTimerEx("DownloadRadar",10000,false,"dd",playerid,pData[playerid][pID]);
        }
        GameTextForPlayer(playerid,"Downloading...",10000,4);
        return 1;
    }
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
stock PhoneUI_ShowSettings(playerid)
{
    new powerLabel[24],list[96];
    if(pData[playerid][pUsePhone]) format(powerLabel,sizeof(powerLabel),"Power: ON");
    else format(powerLabel,sizeof(powerLabel),"Power: OFF");
    format(list,sizeof(list),"%s\nAbout Phone\nApp Store",powerLabel);
    return ShowPlayerDialog(playerid,PHONE_UI_SETTINGS,DIALOG_STYLE_LIST,
        "Phone | Settings",list,"Select","Back");
}
stock PhoneUI_ShowAbout(playerid)
{
    new power[8],sim[16],body[320],installed=0;
    if(pData[playerid][pUsePhone]) format(power,sizeof(power),"ON");
    else format(power,sizeof(power),"OFF");
    if(pData[playerid][pPhone]>0) format(sim,sizeof(sim),"ACTIVE");
    else format(sim,sizeof(sim),"NO SIM");
    for(new i;i<5;i++) if(PhoneUIInstalled[playerid][i]) installed++;
    format(body,sizeof(body),
        "Device: Archantum Phone\nPower: %s\nSIM: %s\nNumber: %d\nCredit: %d\nInstalled applications: %d",
        power,sim,pData[playerid][pPhone],pData[playerid][pPhoneCredit],installed);
    return ShowPlayerDialog(playerid,PHONE_UI_ABOUT,DIALOG_STYLE_MSGBOX,
        "Phone | About",body,"Back","");
}

stock PhoneUI_ShowYellow(playerid)
{
    return ShowPlayerDialog(playerid,PHONE_UI_YELLOW,DIALOG_STYLE_LIST,
        "Yellow | Service Directory",
        "Taxi / Gojek (933)\nEmergency Services (911)\nFaction Services",
        "Open","Back");
}

stock PhoneUI_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==PHONE_UI_AIRDROP_TARGET)
    {
        if(!response) return PhoneUI_ShowMain(playerid);
        if(listitem<0||listitem>=PhoneUIAirdropTargetCount[playerid])
            return PhoneUI_ShowAirdrop(playerid);
        PhoneUIAirdropSelectedTarget[playerid]=PhoneUIAirdropTargets[playerid][listitem];
        return PhoneUI_ShowAirdropItems(playerid);
    }
    if(dialogid==PHONE_UI_AIRDROP_ITEMS)
    {
        if(!response) return PhoneUI_ShowAirdrop(playerid);
        if(listitem<0||listitem>=PhoneUIAirdropItemCount[playerid])
            return PhoneUI_ShowAirdropItems(playerid);
        new target=PhoneUIAirdropSelectedTarget[playerid];
        if(target<0||target>=MAX_PLAYERS||!IsPlayerConnected(target)||
            target==playerid||!pData[target][IsLoggedIn]||
            !IsPlayerNearPlayer(playerid,target,6.0))
            return Error(playerid,"Pemain tujuan sudah tidak berada di dekatmu.");
        new slot=PhoneUIAirdropItemSlots[playerid][listitem];
        if(slot<0||slot>=MAX_INVENTORY||!InventoryData[playerid][slot][invExists]||
            InventoryData[playerid][slot][invQuantity]<1)
            return Error(playerid,"Item berubah atau sudah tidak tersedia di inventory.");
        PhoneUIAirdropSelectedSlot[playerid]=slot;
        pData[playerid][pTarget]=target;
        pData[playerid][pListitem]=slot;
        new itemName[32],prompt[256];
        strunpack(itemName,InventoryData[playerid][slot][invItem]);
        format(prompt,sizeof(prompt),
            "Item: %s (Available: %d)\n\nEnter the amount to give %s:",
            itemName,InventoryData[playerid][slot][invQuantity],ReturnName(target));
        return ShowPlayerDialog(playerid,PHONE_UI_AIRDROP_AMOUNT,DIALOG_STYLE_INPUT,
            "Phone | AidDrop - Amount",prompt,"Send","Back");
    }
    if(dialogid==PHONE_UI_AIRDROP_AMOUNT)
    {
        if(!response) return PhoneUI_ShowAirdropItems(playerid);
        new target=PhoneUIAirdropSelectedTarget[playerid];
        new slot=PhoneUIAirdropSelectedSlot[playerid],amount;
        if(target<0||target>=MAX_PLAYERS||!IsPlayerConnected(target)||
            target==playerid||!pData[target][IsLoggedIn]||
            !IsPlayerNearPlayer(playerid,target,6.0))
            return Error(playerid,"Pemain tujuan sudah tidak berada di dekatmu.");
        if(slot<0||slot>=MAX_INVENTORY||!InventoryData[playerid][slot][invExists]||
            InventoryData[playerid][slot][invQuantity]<1)
            return Error(playerid,"Item berubah atau sudah tidak tersedia di inventory.");
        if(sscanf(inputtext,"d",amount)||amount<1||
            amount>InventoryData[playerid][slot][invQuantity])
        {
            new itemName[32],prompt[256];
            strunpack(itemName,InventoryData[playerid][slot][invItem]);
            format(prompt,sizeof(prompt),
                "Jumlah tidak valid.\nItem: %s (Available: %d)\n\nEnter the amount to give %s:",
                itemName,InventoryData[playerid][slot][invQuantity],ReturnName(target));
            return ShowPlayerDialog(playerid,PHONE_UI_AIRDROP_AMOUNT,DIALOG_STYLE_INPUT,
                "Phone | AidDrop - Amount",prompt,"Send","Back");
        }
        new transferName[32];
        strunpack(transferName,InventoryData[playerid][slot][invItem]);
        if((!strcmp(transferName,"Backpack",true)||!strcmp(transferName,"Tas",true)) &&
            Inv_BagExtraUsed(playerid))
            return Error(playerid,"Kosongkan slot 31-35 sebelum memberikan Backpack.");
        if(Inventory_Add(target,transferName,InventoryData[playerid][slot][invModel],amount)==-1)
            return Error(playerid,"Inventory pemain tujuan tidak memiliki slot kosong.");
        if(!Inventory_Remove(playerid,transferName,amount))
            return Error(playerid,"Transfer gagal karena item sumber berubah. Hubungi admin jika item tujuan sudah bertambah.");
        SendNearbyMessage(playerid,30.0,COLOR_PURPLE,
            "* %s mengeluarkan \"%s\" dan memberikannya kepada %s.",
            ReturnName(playerid),transferName,ReturnName(target));
        Servers(target,"%s memberikan \"%s\" x%d melalui Airdrop.",ReturnName(playerid),transferName,amount);
        ApplyAnimation(playerid,"DEALER","shop_pay",4.0,0,0,0,0,0);
        ApplyAnimation(target,"DEALER","shop_pay",4.0,0,0,0,0,0);
        PhoneUIAirdropSelectedTarget[playerid]=INVALID_PLAYER_ID;
        PhoneUIAirdropSelectedSlot[playerid]=-1;
        PhoneUIAirdropItemCount[playerid]=0;
        return PhoneUI_ShowMain(playerid);
    }
    if(dialogid==PHONE_UI_SETTINGS)
    {
        if(!response) return PhoneUI_ShowMain(playerid);
        switch(listitem)
        {
            case 0:
            {
                pData[playerid][pUsePhone]=!pData[playerid][pUsePhone];
                if(pData[playerid][pUsePhone])
                {
                    Info(playerid,"Ponsel berhasil dinyalakan melalui Settings.");
                    return PhoneUI_ShowMain(playerid);
                }
                Info(playerid,"Ponsel dimatikan. Settings tetap tersedia.");
                PhoneDevice_Render(playerid);
                return PhoneUI_ShowSettings(playerid);
            }
            case 1: return PhoneUI_ShowAbout(playerid);
            case 2: return PhoneUI_ShowStore(playerid);
        }
        return PhoneUI_ShowSettings(playerid);
    }
    if(dialogid==PHONE_UI_ABOUT)
    {
        if(response) return PhoneUI_ShowSettings(playerid);
        return PhoneUI_ShowMain(playerid);
    }
    if(dialogid==PHONE_UI_YELLOW)
    {
        if(!response) return PhoneUI_ShowMain(playerid);
        switch(listitem)
        {
            case 0: return callcmd::call(playerid,"933");
            case 1: return callcmd::call(playerid,"911");
            case 2:
            {
                if(!PhoneUIInstalled[playerid][PUI_INST_SERVICE])
                    return Info(playerid,"APK Service belum terinstal. Buka App Store untuk memasangnya.");
                return PhoneApps_PublicOpen(playerid);
            }
        }
        return PhoneUI_ShowYellow(playerid);
    }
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
        new shareMessage[128];
        format(shareMessage,sizeof(shareMessage),"Lokasi berhasil dibagikan kepada %s.",ReturnName(otherid));
        SendClientMessageEx(playerid,COLOR_WHITEP,shareMessage);
        return 1;
    }
    if(dialogid==PHONE_UI_MAIN)
    {
        if(!response) return 1;
        if(listitem<0||listitem>=PhoneUIAppCount[playerid]) return 1;
        if(!pData[playerid][pUsePhone] && PhoneUIAppMap[playerid][listitem]!=PUI_MAIN_SETTINGS)
            return Info(playerid,"Ponsel sedang mati. Gunakan tombol Power pada sisi perangkat.");
        switch(PhoneUIAppMap[playerid][listitem])
        {
            case PUI_MAIN_AIRDROP:
            {
                return PhoneUI_ShowAirdrop(playerid);
            }
            case PUI_MAIN_GOJEK:
            {
                return callcmd::call(playerid,"933");
            }
            case PUI_MAIN_YELLOW:
            {
                return PhoneUI_ShowYellow(playerid);
            }
            case PUI_MAIN_SETTINGS:
            {
                return PhoneUI_ShowSettings(playerid);
            }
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
                if(pData[playerid][pBankRek]<1)
                    return Error(playerid,"Arch Dana requires an active bank account.");
                if(!PhoneUIInstalled[playerid][PUI_INST_DANA])
                    return Info(playerid,"APK Arch Dana belum terinstal. Buka App Store untuk memasangnya.");
                return PhoneUI_OpenBank(playerid);
            }
            case PUI_MAIN_INVOICE:
            {
                if(!PhoneUIInstalled[playerid][PUI_INST_INVOICE])
                    return Info(playerid,"APK Invoice belum terinstal. Buka App Store untuk memasangnya.");
                return FactionCore_ShowInvoices(playerid);
            }
            case PUI_MAIN_MYTAX:
            {
                if(!PhoneUIInstalled[playerid][PUI_INST_MYTAX])
                    return Info(playerid,"APK MyTax belum terinstal. Buka App Store untuk memasangnya.");
                return ShowPlayerDialog(playerid,MYTAX_MENU,DIALOG_STYLE_LIST,"MyTax Application","Business Tax\nHouse Tax\nDealer Tax\nVending Tax","Select","Back");
            }
            case PUI_MAIN_SERVICE:
            {
                if(!PhoneUIInstalled[playerid][PUI_INST_SERVICE])
                    return Info(playerid,"APK Service belum terinstal. Buka App Store untuk memasangnya.");
                return PhoneApps_PublicOpen(playerid);
            }
            case PUI_MAIN_MYFACTION:
            {
                if(pData[playerid][pFaction]<1)
                    return Error(playerid,"MyFaction is only available to faction members.");
                if(!PhoneUIInstalled[playerid][PUI_INST_MYFACTION])
                    return Info(playerid,"APK MyFaction belum terinstal. Buka App Store untuk memasangnya.");
                return PhoneApps_FactionMenu(playerid);
            }
            case PUI_MAIN_GPS:
            {
                if(pData[playerid][pGpsIns]<1) return Info(playerid,"APK GPS belum terinstal. Buka App Store untuk memasangnya.");
                return callcmd::gps(playerid,"");
            }
            case PUI_MAIN_TWITTER:
            {
                if(pData[playerid][pTwtIns]<1) return Info(playerid,"APK Archwitter belum terinstal. Buka App Store untuk memasangnya.");
                return PhoneUI_OpenArchwitter(playerid);
            }
            case PUI_MAIN_NEWS:
            {
                if(pData[playerid][pAonaIns]<1) return Info(playerid,"APK News Agency belum terinstal. Buka App Store untuk memasangnya.");
                return ShowAdsLog(playerid);
            }
            case PUI_MAIN_FISHING:
            {
                if(pData[playerid][pRadarIns]<1) return Info(playerid,"APK Fishing Radar belum terinstal. Buka App Store untuk memasangnya.");
                return ShowPlayerDialog(playerid,0x7F54,DIALOG_STYLE_LIST,"Fishing Radar","High Radar\nCek Radar\nFishing Point","Select","Back");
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
