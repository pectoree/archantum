// Archantum Phone launcher, persistent installs and SMS inbox.
#define PHONE_UI_MAIN 0x7E30
#define PHONE_UI_CALL_NUMBER 0x7E31
#define PHONE_UI_SMS_LIST 0x7E32
#define PHONE_UI_SMS_DETAIL 0x7E33
#define PHONE_UI_SMS_NUMBER 0x7E34
#define PHONE_UI_SMS_BODY 0x7E35
#define PHONE_UI_STORE 0x7E36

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

forward PhoneUI_OnAppsLoaded(playerid,playerdbid);
forward PhoneUI_OnInstall(playerid,playerdbid,appid);
forward PhoneUI_OnInboxLoaded(playerid,playerdbid);

stock PhoneUI_Init()
{
    mysql_tquery(g_SQL,
        "CREATE TABLE IF NOT EXISTS arch_phone_apps (owner_id INT NOT NULL,app_key VARCHAR(24) NOT NULL,installed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,PRIMARY KEY(owner_id,app_key),KEY idx_phone_app_key(app_key))");
    mysql_tquery(g_SQL,
        "CREATE TABLE IF NOT EXISTS arch_phone_sms (id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,owner_id INT NOT NULL,peer_phone BIGINT NOT NULL,body VARCHAR(50) NOT NULL,direction TINYINT NOT NULL,created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,PRIMARY KEY(id),KEY idx_phone_sms_owner(owner_id,id),KEY idx_phone_sms_peer(peer_phone))");
    print("[PHONE UI] app and SMS tables initialization queued.");
    return 1;
}
stock PhoneUI_DeviceCheck(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn])
        return Error(playerid,"Kamu harus login untuk menggunakan Phone.");
    if(Inventory_Count(playerid,"Phone")<1)
        return Error(playerid,"Kamu tidak memiliki Phone di inventory.");
    if(!pData[playerid][pUsePhone])
        return Error(playerid,"Handphone kamu sedang dimatikan.");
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
    if(mysql_errno(g_SQL)) return Error(playerid,"Aplikasi Phone gagal dimuat dari database.");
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
    if(pData[playerid][pID]<1) return Error(playerid,"Data karakter belum siap untuk membuka Phone.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT app_key FROM arch_phone_apps WHERE owner_id=%d",pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"PhoneUI_OnAppsLoaded","dd",playerid,pData[playerid][pID]);
    return 1;
}
stock PhoneUI_AddMain(playerid,appid,const label[],list[])
{
    if(PhoneUIAppCount[playerid]>=16) return 0;
    PhoneUIAppMap[playerid][PhoneUIAppCount[playerid]++]=appid;
    new line[96];
    format(line,sizeof(line),"%s\n",label);
    strcat(list,line,2048);
    return 1;
}
stock PhoneUI_ShowMain(playerid)
{
    if(!PhoneUI_DeviceCheck(playerid)) return 1;
    new list[2048];
    PhoneUIAppCount[playerid]=0;
    PhoneUI_AddMain(playerid,PUI_MAIN_CALL,"Calling",list);
    PhoneUI_AddMain(playerid,PUI_MAIN_SMS,"SMS",list);
    PhoneUI_AddMain(playerid,PUI_MAIN_CONTACTS,"Contacts",list);
    PhoneUI_AddMain(playerid,PUI_MAIN_SELFIE,"Selfie",list);
    PhoneUI_AddMain(playerid,PUI_MAIN_STORE,"App Store",list);
    if(PhoneUIInstalled[playerid][PUI_INST_DANA]&&pData[playerid][pBankRek]>0)
        PhoneUI_AddMain(playerid,PUI_MAIN_DANA,"Arch Dana",list);
    if(PhoneUIInstalled[playerid][PUI_INST_INVOICE])
        PhoneUI_AddMain(playerid,PUI_MAIN_INVOICE,"Invoice",list);
    if(PhoneUIInstalled[playerid][PUI_INST_MYTAX])
        PhoneUI_AddMain(playerid,PUI_MAIN_MYTAX,"MyTax",list);
    if(PhoneUIInstalled[playerid][PUI_INST_SERVICE])
        PhoneUI_AddMain(playerid,PUI_MAIN_SERVICE,"Service",list);
    if(PhoneUIInstalled[playerid][PUI_INST_MYFACTION]&&pData[playerid][pFaction]>0)
        PhoneUI_AddMain(playerid,PUI_MAIN_MYFACTION,"MyFaction",list);
    if(pData[playerid][pGpsIns]>0)
        PhoneUI_AddMain(playerid,PUI_MAIN_GPS,"GPS",list);
    if(pData[playerid][pTwtIns]>0)
        PhoneUI_AddMain(playerid,PUI_MAIN_TWITTER,"Archwitter",list);
    if(pData[playerid][pAonaIns]>0)
        PhoneUI_AddMain(playerid,PUI_MAIN_NEWS,"News Agency",list);
    if(pData[playerid][pRadarIns]>0)
        PhoneUI_AddMain(playerid,PUI_MAIN_FISHING,"Fishing Radar",list);
    return ShowPlayerDialog(playerid,PHONE_UI_MAIN,DIALOG_STYLE_LIST,"Archantum Phone",list,"Open","Close");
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
        return Error(playerid,"Arch Dana memerlukan rekening bank aktif.");
    if(appid==PUI_STORE_MYFACTION&&pData[playerid][pFaction]<1)
        return Error(playerid,"MyFaction hanya dapat diunduh oleh anggota faction.");
    if(appid<0||appid>=5) return Error(playerid,"Aplikasi tidak valid.");
    if(PhoneUIInstalled[playerid][appid]) return Error(playerid,"Aplikasi sudah terpasang.");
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
    if(mysql_errno(g_SQL)) return Error(playerid,"Aplikasi gagal dipasang ke database.");
    if(appid<0||appid>=5) return 1;
    PhoneUIInstalled[playerid][appid]=true;
    Info(playerid,"Aplikasi berhasil dipasang.");
    return PhoneUI_ShowMain(playerid);
}
stock PhoneUI_OpenBank(playerid)
{
    if(pData[playerid][pBankRek]<1) return Error(playerid,"Arch Dana memerlukan rekening bank aktif.");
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
    if(pData[playerid][pPhone]<=0) return Error(playerid,"Pasang SIM card terlebih dahulu untuk membuka SMS.");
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
    if(mysql_errno(g_SQL)) return Error(playerid,"SMS Inbox gagal dimuat dari database.");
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
    if(pData[playerid][pPhone]<=0) return Error(playerid,"Pasang SIM card terlebih dahulu.");
    if(pData[playerid][pPhoneCredit]<=0) return Error(playerid,"Kredit telepon tidak cukup.");
    if(pData[playerid][pInjured]!=0) return Error(playerid,"Kamu tidak dapat mengirim SMS saat injured.");
    if(IsPlayerInRangeOfPoint(playerid,50,2184.32,-1023.32,1018.68))
        return Error(playerid,"Kamu tidak dapat mengirim SMS dari OOC Zone.");
    if(GetSignalNearest(playerid)==0)
        return Error(playerid,"Perangkat kamu tidak mendapatkan sinyal di wilayah ini.");
    new ph,text[51];
    if(sscanf(params,"dS()[50]",ph,text))
        return Usage(playerid,"/sms [phone number] [message max 50 characters]");
    if(ph<1||ph>999999999||isnull(text)||strlen(text)>50)
        return Error(playerid,"Nomor tidak valid atau pesan kosong / lebih dari 50 karakter.");
    if(ph==pData[playerid][pPhone]) return Error(playerid,"Kamu tidak dapat mengirim SMS ke nomor sendiri.");
    foreach(new ii:Player)
    {
        if(pData[ii][pPhone]!=ph) continue;
        if(!pData[ii][IsLoggedIn]||pData[ii][pUsePhone]==0||Inventory_Count(ii,"Phone")<1)
            return Error(playerid,"Ponsel penerima sedang offline.");
        if(GetSignalNearest(ii)==0)
            return Error(playerid,"Ponsel penerima sedang mengalami gangguan sinyal.");
        if(IsPlayerInRangeOfPoint(ii,20,2179.9531,-1009.7586,1021.6880))
            return Error(playerid,"Penerima sedang berada di OOC Zone.");
        SendClientMessageEx(playerid,COLOR_YELLOW,"[SMS to %d]"WHITE_E" %s",ph,text);
        SendClientMessageEx(ii,COLOR_YELLOW,"[SMS from %d]"WHITE_E" %s",pData[playerid][pPhone],text);
        Info(ii,"Pesan tersimpan di aplikasi SMS. Buka Phone > SMS untuk melihat riwayat.");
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
    return Error(playerid,"Nomor telepon tersebut tidak sedang aktif.");
}
stock PhoneUI_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==PHONE_UI_MAIN)
    {
        if(!response) return 1;
        if(listitem<0||listitem>=PhoneUIAppCount[playerid]) return 1;
        switch(PhoneUIAppMap[playerid][listitem])
        {
            case PUI_MAIN_CALL:
            {
                return ShowPlayerDialog(playerid,PHONE_UI_CALL_NUMBER,DIALOG_STYLE_INPUT,"Phone | Calling","Masukkan nomor telepon tujuan:","Call","Back");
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
                if(pData[playerid][pFaction]<1) return Error(playerid,"MyFaction hanya tersedia untuk anggota faction.");
                return PhoneApps_FactionMenu(playerid);
            }
            case PUI_MAIN_GPS:
            {
                if(pData[playerid][pGpsIns]<1) return Error(playerid,"GPS belum terpasang.");
                return PhoneUI_OpenGPS(playerid);
            }
            case PUI_MAIN_TWITTER:
            {
                if(pData[playerid][pTwtIns]<1) return Error(playerid,"Archwitter belum terpasang.");
                return PhoneUI_OpenArchwitter(playerid);
            }
            case PUI_MAIN_NEWS:
            {
                if(pData[playerid][pAonaIns]<1) return Error(playerid,"News Agency belum terpasang.");
                return ShowAdsLog(playerid);
            }
            case PUI_MAIN_FISHING:
            {
                if(pData[playerid][pRadarIns]<1) return Error(playerid,"Fishing Radar belum terpasang.");
                return ShowPlayerDialog(playerid,0x7F54,DIALOG_STYLE_LIST,"Fishing Radar","High Radar\\nCek Radar\\nFishing Point","Select","Back");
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
            return Error(playerid,"Nomor telepon tidak valid.");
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
            return ShowPlayerDialog(playerid,PHONE_UI_SMS_NUMBER,DIALOG_STYLE_INPUT,"SMS | New Message","Masukkan nomor penerima:","Next","Cancel");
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
        return ShowPlayerDialog(playerid,PHONE_UI_SMS_BODY,DIALOG_STYLE_INPUT,"SMS | Reply","Tulis pesan (maksimal 50 karakter):","Send","Cancel");
    }
    if(dialogid==PHONE_UI_SMS_NUMBER)
    {
        if(!response) return PhoneUI_ShowInbox(playerid);
        new number;
        if(sscanf(inputtext,"d",number)||number<1||number>999999999)
            return Error(playerid,"Nomor telepon tidak valid.");
        PhoneUISmsReplyPhone[playerid]=number;
        return ShowPlayerDialog(playerid,PHONE_UI_SMS_BODY,DIALOG_STYLE_INPUT,"SMS | New Message","Tulis pesan (maksimal 50 karakter):","Send","Cancel");
    }
    if(dialogid==PHONE_UI_SMS_BODY)
    {
        if(!response) return PhoneUI_ShowInbox(playerid);
        if(isnull(inputtext)||strlen(inputtext)>50)
            return Error(playerid,"Pesan harus berisi 1-50 karakter.");
        new params[128];
        format(params,sizeof(params),"%d %s",PhoneUISmsReplyPhone[playerid],inputtext);
        PhoneUI_SendSMS(playerid,params);
        return PhoneUI_ShowInbox(playerid);
    }
    return 0;
}
