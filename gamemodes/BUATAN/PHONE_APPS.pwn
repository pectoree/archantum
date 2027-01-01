// Archantum public Service and internal MyFaction inbox.
#define PAPP_PUBLIC_LIST 0x7E10
#define PAPP_PUBLIC_KIND 0x7E11
#define PAPP_PUBLIC_INPUT 0x7E12
#define PAPP_FACTION_MENU 0x7E13
#define PAPP_INBOX_LIST 0x7E14
#define PAPP_INBOX_DETAIL 0x7E15
#define PAPP_REPLY_INPUT 0x7E16
#define PAPP_PUBLIC_HISTORY 0x7E17
#define PAPP_PUBLIC_DETAIL 0x7E18
#define PAPP_MAX_FACTIONS 40
#define PAPP_MAX_INBOX 30
#define PAPP_MAX_HISTORY 20
forward PhoneApps_OnFactionList(playerid,playerdbid);
forward PhoneApps_OnOwnerHistory(playerid,playerdbid);
forward PhoneApps_OnInbox(playerid,playerdbid);
forward PhoneApps_OnSubmit(playerid,playerdbid,factionid,kind);
forward PhoneApps_OnReplyPermission(playerid,playerdbid,recordid);
forward PhoneApps_OnReplySaved(playerid,playerdbid,recordid,ownerdb,factionid);
forward FactionServices_OpenPoint(playerid);
forward FactionServices_OpenStaff(playerid);
new PhoneAppsFactionIds[MAX_PLAYERS][PAPP_MAX_FACTIONS];
new PhoneAppsFactionCount[MAX_PLAYERS],PhoneAppsSelectedFaction[MAX_PLAYERS],PhoneAppsSelectedKind[MAX_PLAYERS];
new PhoneAppsInboxIds[MAX_PLAYERS][PAPP_MAX_INBOX],PhoneAppsInboxOwner[MAX_PLAYERS][PAPP_MAX_INBOX];
new PhoneAppsInboxPhone[MAX_PLAYERS][PAPP_MAX_INBOX],PhoneAppsInboxKind[MAX_PLAYERS][PAPP_MAX_INBOX][8];
new PhoneAppsInboxName[MAX_PLAYERS][PAPP_MAX_INBOX][48],PhoneAppsInboxBody[MAX_PLAYERS][PAPP_MAX_INBOX][301];
new PhoneAppsInboxCount[MAX_PLAYERS],PhoneAppsInboxSelected[MAX_PLAYERS],PhoneAppsReplyRecord[MAX_PLAYERS];
new PhoneAppsOwnerIds[MAX_PLAYERS][PAPP_MAX_HISTORY];
new PhoneAppsOwnerFaction[MAX_PLAYERS][PAPP_MAX_HISTORY][48];
new PhoneAppsOwnerKind[MAX_PLAYERS][PAPP_MAX_HISTORY][8];
new PhoneAppsOwnerBody[MAX_PLAYERS][PAPP_MAX_HISTORY][301];
new PhoneAppsOwnerReply[MAX_PLAYERS][PAPP_MAX_HISTORY][301];
new PhoneAppsOwnerRepliedBy[MAX_PLAYERS][PAPP_MAX_HISTORY][48];
new PhoneAppsOwnerDate[MAX_PLAYERS][PAPP_MAX_HISTORY][32];
new PhoneAppsOwnerStatus[MAX_PLAYERS][PAPP_MAX_HISTORY];
new PhoneAppsOwnerCount[MAX_PLAYERS],PhoneAppsOwnerSelected[MAX_PLAYERS];

stock PhoneApps_Init()
{
    new query[1024];
    format(query,sizeof(query),"CREATE TABLE IF NOT EXISTS arch_faction_inbox (id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,owner_id INT NOT NULL,");
    strcat(query,"owner_name VARCHAR(48) NOT NULL,phone_number BIGINT NOT NULL,faction_id INT NOT NULL,");
    strcat(query,"kind ENUM('report','ask') NOT NULL,body VARCHAR(300) NOT NULL,status TINYINT NOT NULL DEFAULT 0,");
    strcat(query,"reply VARCHAR(300) NULL,replied_by VARCHAR(48) NULL,");
    strcat(query,"created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,replied_at TIMESTAMP NULL DEFAULT NULL,");
    strcat(query,"PRIMARY KEY (id),KEY idx_faction_status (faction_id,status,created_at),KEY idx_owner (owner_id,created_at)");
    strcat(query,") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");
    mysql_tquery(g_SQL,query);
    printf("[PHONE APPS] faction inbox table initialization queued.");
    return 1;
}
stock PhoneApps_CheckDevice(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]) return Error(playerid,"Kamu harus login untuk menggunakan Service.");
    if(Inventory_Count(playerid,"Phone")<1||!pData[playerid][pUsePhone]) return Error(playerid,"Nyalakan ponsel dan pastikan kamu memiliki Phone.");
    if(pData[playerid][pPhone]<=0) return Error(playerid,"Kamu harus memasang SIM card terlebih dahulu.");
    if(GetSignalNearest(playerid)==0) return Error(playerid,"Ponsel tidak mendapatkan sinyal di wilayah ini.");
    return 1;
}
stock PhoneApps_CheckPublicAccess(playerid)
{
    if(!PhoneApps_CheckDevice(playerid)) return 0;
    if(pData[playerid][pPhoneCredit]<=0) return Error(playerid,"Kredit telepon tidak cukup.");
    return 1;
}
stock PhoneApps_PublicOpen(playerid)
{
    if(!PhoneApps_CheckDevice(playerid)) return 1;
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"SELECT id,name FROM factions WHERE is_active=1 ORDER BY name ASC LIMIT %d",PAPP_MAX_FACTIONS);
    mysql_tquery(g_SQL,query,"PhoneApps_OnFactionList","dd",playerid,pData[playerid][pID]);
    return 1;
}
public PhoneApps_OnFactionList(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Daftar faction gagal dimuat dari database.");
    PhoneAppsFactionCount[playerid]=0;
    new rows=cache_num_rows(),list[2048],name[48],factionid;
    if(rows>PAPP_MAX_FACTIONS) rows=PAPP_MAX_FACTIONS;
    for(new i;i<rows;i++)
    {
        cache_get_value_name_int(i,"id",factionid); cache_get_value_name(i,"name",name,sizeof(name));
        PhoneAppsFactionIds[playerid][i]=factionid;
        format(list,sizeof(list),"%s%s\n",list,name); PhoneAppsFactionCount[playerid]++;
    }
    format(list,sizeof(list),"%sNearby service transactions\nMy Reports / Replies\n",list);
    return ShowPlayerDialog(playerid,PAPP_PUBLIC_LIST,DIALOG_STYLE_LIST,"Service | Faction Directory",list,"Select","Close");
}
stock PhoneApps_LoadOwnerHistory(playerid)
{
    if(!PhoneApps_CheckDevice(playerid)) return 1;
    new query[768];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT r.id,COALESCE(f.name,'Faction') AS faction_name,r.kind,r.body,r.status,COALESCE(r.reply,'') AS reply,COALESCE(r.replied_by,'') AS replied_by,r.created_at FROM arch_faction_inbox r LEFT JOIN factions f ON f.id=r.faction_id WHERE r.owner_id=%d ORDER BY r.id DESC LIMIT %d",
        pData[playerid][pID],PAPP_MAX_HISTORY);
    mysql_tquery(g_SQL,query,"PhoneApps_OnOwnerHistory","dd",playerid,pData[playerid][pID]);
    return 1;
}
public PhoneApps_OnOwnerHistory(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Riwayat Service gagal dimuat.");
    PhoneAppsOwnerCount[playerid]=0;
    new rows=cache_num_rows(),list[4096],line[192],statusText[20];
    if(rows>PAPP_MAX_HISTORY) rows=PAPP_MAX_HISTORY;
    for(new i;i<rows;i++)
    {
        cache_get_value_name_int(i,"id",PhoneAppsOwnerIds[playerid][i]);
        cache_get_value_name(i,"faction_name",PhoneAppsOwnerFaction[playerid][i],48);
        cache_get_value_name(i,"kind",PhoneAppsOwnerKind[playerid][i],8);
        cache_get_value_name(i,"body",PhoneAppsOwnerBody[playerid][i],301);
        cache_get_value_name_int(i,"status",PhoneAppsOwnerStatus[playerid][i]);
        cache_get_value_name(i,"reply",PhoneAppsOwnerReply[playerid][i],301);
        cache_get_value_name(i,"replied_by",PhoneAppsOwnerRepliedBy[playerid][i],48);
        cache_get_value_name(i,"created_at",PhoneAppsOwnerDate[playerid][i],32);
        if(PhoneAppsOwnerStatus[playerid][i]==0) format(statusText,sizeof(statusText),"Waiting");
        else format(statusText,sizeof(statusText),"Replied");
        format(line,sizeof(line),"%s\\t%s\\t%s\\t%s\\n",
            PhoneAppsOwnerKind[playerid][i],PhoneAppsOwnerFaction[playerid][i],statusText,PhoneAppsOwnerDate[playerid][i]);
        strcat(list,line);
        PhoneAppsOwnerCount[playerid]++;
    }
    if(!PhoneAppsOwnerCount[playerid])
        return ShowPlayerDialog(playerid,PAPP_PUBLIC_HISTORY,DIALOG_STYLE_MSGBOX,"Service | My Reports","Belum ada Report atau Ask yang pernah kamu kirim.","Refresh","Close");
    format(line,sizeof(line),"Type\\tFaction\\tStatus\\tDate\\n%s",list);
    return ShowPlayerDialog(playerid,PAPP_PUBLIC_HISTORY,DIALOG_STYLE_TABLIST_HEADERS,"Service | My Reports",line,"Detail","Close");
}
stock PhoneApps_ShowOwnerDetail(playerid,index)
{
    if(index<0||index>=PhoneAppsOwnerCount[playerid]) return PhoneApps_LoadOwnerHistory(playerid);
    PhoneAppsOwnerSelected[playerid]=index;
    new body[1400],statusText[24];
    if(PhoneAppsOwnerStatus[playerid][index]==0) format(statusText,sizeof(statusText),"Waiting for reply");
    else format(statusText,sizeof(statusText),"Replied");
    format(body,sizeof(body),"Type: %s\\nFaction: %s\\nDate: %s\\nStatus: %s\\n\\nYour message:\\n%s",
        PhoneAppsOwnerKind[playerid][index],PhoneAppsOwnerFaction[playerid][index],
        PhoneAppsOwnerDate[playerid][index],statusText,PhoneAppsOwnerBody[playerid][index]);
    if(PhoneAppsOwnerStatus[playerid][index]>0)
    {
        strcat(body,"\\n\\nReply by: ");
        strcat(body,PhoneAppsOwnerRepliedBy[playerid][index]);
        strcat(body,"\\nReply:\\n");
        strcat(body,PhoneAppsOwnerReply[playerid][index]);
    }
    else strcat(body,"\\n\\nFaction belum mengirim balasan.");
    return ShowPlayerDialog(playerid,PAPP_PUBLIC_DETAIL,DIALOG_STYLE_MSGBOX,"Service | Report Detail",body,"Back","Close");
}

stock PhoneApps_FactionMenu(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]) return Error(playerid,"Kamu harus login untuk membuka MyFaction.");
    if(pData[playerid][pFaction]<1) return Error(playerid,"MyFaction hanya tersedia untuk anggota faction.");
    return ShowPlayerDialog(playerid,PAPP_FACTION_MENU,DIALOG_STYLE_LIST,"MyFaction","Reports & Questions Inbox\nFaction service transactions","Open","Close");
}
stock PhoneApps_LoadInbox(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pFaction]<1) return Error(playerid,"Akses MyFaction tidak valid.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"SELECT id,owner_id,owner_name,phone_number,kind,body FROM arch_faction_inbox WHERE faction_id=%d AND status=0 ORDER BY created_at DESC LIMIT %d",pData[playerid][pFaction],PAPP_MAX_INBOX);
    mysql_tquery(g_SQL,query,"PhoneApps_OnInbox","dd",playerid,pData[playerid][pID]);
    return 1;
}
public PhoneApps_OnInbox(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Inbox MyFaction gagal dimuat.");
    PhoneAppsInboxCount[playerid]=0;
    new rows=cache_num_rows(),list[4096],kind[8],name[48],body[301],recordid,ownerdb,phone;
    if(rows>PAPP_MAX_INBOX) rows=PAPP_MAX_INBOX;
    for(new i;i<rows;i++)
    {
        cache_get_value_name_int(i,"id",recordid); cache_get_value_name_int(i,"owner_id",ownerdb);
        cache_get_value_name_int(i,"phone_number",phone); cache_get_value_name(i,"kind",kind,sizeof(kind));
        cache_get_value_name(i,"owner_name",name,sizeof(name)); cache_get_value_name(i,"body",body,sizeof(body));
        PhoneAppsInboxIds[playerid][i]=recordid; PhoneAppsInboxOwner[playerid][i]=ownerdb; PhoneAppsInboxPhone[playerid][i]=phone;
        format(PhoneAppsInboxKind[playerid][i],8,"%s",kind); format(PhoneAppsInboxName[playerid][i],48,"%s",name);
        format(PhoneAppsInboxBody[playerid][i],301,"%s",body);
        format(list,sizeof(list),"%s%s | %s | %d\n",list,!strcmp(kind,"report",true)?("REPORT"):("ASK"),name,phone);
        PhoneAppsInboxCount[playerid]++;
    }
    if(!PhoneAppsInboxCount[playerid]) return ShowPlayerDialog(playerid,PAPP_INBOX_LIST,DIALOG_STYLE_MSGBOX,"MyFaction Inbox","Tidak ada Report atau Ask baru untuk faction ini.","Refresh","Close");
    return ShowPlayerDialog(playerid,PAPP_INBOX_LIST,DIALOG_STYLE_LIST,"MyFaction Inbox",list,"Detail","Refresh");
}
stock PhoneApps_NotifyFaction(factionid,const ownername[],const kind[])
{
    foreach(new i:Player) if(IsPlayerConnected(i)&&pData[i][IsLoggedIn]&&pData[i][pFaction]==factionid&&pData[i][pOnDuty])
        Info(i,"MyFaction: %s mengirim %s baru. Buka /fservice atau aplikasi MyFaction.",ownername,!strcmp(kind,"report",true)?("Report"):("Ask"));
    return 1;
}
public PhoneApps_OnSubmit(playerid,playerdbid,factionid,kind)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Report/Ask gagal dikirim. Kredit telepon tidak dipotong.");
    if(pData[playerid][pPhoneCredit]>0) pData[playerid][pPhoneCredit]--;
    PhoneApps_NotifyFaction(factionid,pData[playerid][pName],kind==1?("report"):("ask"));
    Info(playerid,"%s berhasil dikirim ke faction. Kredit telepon tersisa: %d.",kind==1?("Report"):("Ask"),pData[playerid][pPhoneCredit]);
    return 1;
}
stock PhoneApps_ReplyAuth(playerid,recordid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pFaction]<1||!pData[playerid][pOnDuty])
        return Error(playerid,"Untuk membalas, kamu harus anggota faction dan sedang On Duty.");
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),"SELECT owner_id,faction_id,Faction_HasPermission(%d,%d,'service.staff') AS allowed FROM arch_faction_inbox WHERE id=%d AND faction_id=%d AND status=0 LIMIT 1",pData[playerid][pFaction],pData[playerid][pFactionRank],recordid,pData[playerid][pFaction]);
    mysql_tquery(g_SQL,query,"PhoneApps_OnReplyPermission","ddd",playerid,pData[playerid][pID],recordid);
    return 1;
}
public PhoneApps_OnReplyPermission(playerid,playerdbid,recordid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows()) return Error(playerid,"Laporan sudah ditutup, tidak ditemukan, atau bukan milik faction kamu.");
    new allowed,factionid; cache_get_value_name_int(0,"allowed",allowed); cache_get_value_name_int(0,"faction_id",factionid);
    if(!allowed||factionid!=pData[playerid][pFaction]) return Error(playerid,"Rank kamu tidak memiliki izin service.staff untuk membalas.");
    PhoneAppsReplyRecord[playerid]=recordid;
    return ShowPlayerDialog(playerid,PAPP_REPLY_INPUT,DIALOG_STYLE_INPUT,"MyFaction | Reply","Tulis balasan untuk Report/Ask ini (maksimal 300 karakter):","Send","Cancel");
}
public PhoneApps_OnReplySaved(playerid,playerdbid,recordid,ownerdb,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)||cache_affected_rows()<1) return Error(playerid,"Balasan gagal disimpan. Periksa apakah laporan sudah ditutup.");
    Info(playerid,"Balasan MyFaction berhasil dikirim.");
    foreach(new i:Player) if(IsPlayerConnected(i)&&pData[i][IsLoggedIn]&&pData[i][pID]==ownerdb)
    {
        Info(i,"Faction telah membalas Report/Ask kamu. Buka kembali Service untuk melihat balasan."); break;
    }
    #pragma unused recordid
    #pragma unused factionid
    return 1;
}
stock PhoneApps_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==PAPP_PUBLIC_LIST)
    {
        if(!response) return 1;
        if(listitem==PhoneAppsFactionCount[playerid]) return FactionServices_OpenPoint(playerid);
        if(listitem==PhoneAppsFactionCount[playerid]+1) return PhoneApps_LoadOwnerHistory(playerid);
        if(listitem<0||listitem>=PhoneAppsFactionCount[playerid]) return Error(playerid,"Pilihan faction tidak valid.");
        if(!PhoneApps_CheckDevice(playerid)) return 1;
        PhoneAppsSelectedFaction[playerid]=PhoneAppsFactionIds[playerid][listitem];
        return ShowPlayerDialog(playerid,PAPP_PUBLIC_KIND,DIALOG_STYLE_LIST,"Service | Select Type","Report\nAsk","Continue","Back");
    }
    if(dialogid==PAPP_PUBLIC_KIND)
    {
        if(!response) return PhoneApps_PublicOpen(playerid);
        if(listitem<0||listitem>1) return 1;
        if(!PhoneApps_CheckPublicAccess(playerid)) return 1;
        PhoneAppsSelectedKind[playerid]=listitem+1;
        return ShowPlayerDialog(playerid,PAPP_PUBLIC_INPUT,DIALOG_STYLE_INPUT,listitem==0?("Service | Report"):("Service | Ask"),"Tulis isi Report/Ask (6-300 karakter):","Send","Cancel");
    }
    if(dialogid==PAPP_PUBLIC_HISTORY)
    {
        if(!response) return 1;
        if(!PhoneAppsOwnerCount[playerid]) return PhoneApps_LoadOwnerHistory(playerid);
        if(listitem<0||listitem>=PhoneAppsOwnerCount[playerid]) return PhoneApps_LoadOwnerHistory(playerid);
        return PhoneApps_ShowOwnerDetail(playerid,listitem);
    }
    if(dialogid==PAPP_PUBLIC_DETAIL)
    {
        if(!response) return 1;
        return PhoneApps_LoadOwnerHistory(playerid);
    }
    if(dialogid==PAPP_PUBLIC_INPUT)
    {
        if(!response) return 1;
        if(!PhoneApps_CheckPublicAccess(playerid)) return 1;
        if(strlen(inputtext)<6||strlen(inputtext)>300) return Error(playerid,"Isi Report/Ask harus 6 sampai 300 karakter.");
        new query[1024];
        mysql_format(g_SQL,query,sizeof(query),"INSERT INTO arch_faction_inbox (owner_id,owner_name,phone_number,faction_id,kind,body) VALUES (%d,'%e',%d,%d,'%s','%e')",pData[playerid][pID],pData[playerid][pName],pData[playerid][pPhone],PhoneAppsSelectedFaction[playerid],PhoneAppsSelectedKind[playerid]==1?("report"):("ask"),inputtext);
        mysql_tquery(g_SQL,query,"PhoneApps_OnSubmit","dddd",playerid,pData[playerid][pID],PhoneAppsSelectedFaction[playerid],PhoneAppsSelectedKind[playerid]);
        return 1;
    }
    if(dialogid==PAPP_FACTION_MENU)
    {
        if(!response) return 1;
        if(pData[playerid][pFaction]<1) return Error(playerid,"Akses MyFaction tidak valid.");
        if(listitem==0) return PhoneApps_LoadInbox(playerid);
        if(listitem==1) return FactionServices_OpenStaff(playerid);
        return 1;
    }
    if(dialogid==PAPP_INBOX_LIST)
    {
        if(!response) return PhoneApps_LoadInbox(playerid);
        if(listitem<0||listitem>=PhoneAppsInboxCount[playerid]) return PhoneApps_LoadInbox(playerid);
        PhoneAppsInboxSelected[playerid]=listitem;
        new body[512]; format(body,sizeof(body),"Type: %s\nFrom: %s\nPhone: %d\n\n%s",PhoneAppsInboxKind[playerid][listitem],PhoneAppsInboxName[playerid][listitem],PhoneAppsInboxPhone[playerid][listitem],PhoneAppsInboxBody[playerid][listitem]);
        return ShowPlayerDialog(playerid,PAPP_INBOX_DETAIL,DIALOG_STYLE_MSGBOX,"MyFaction | Detail",body,"Reply","Back");
    }
    if(dialogid==PAPP_INBOX_DETAIL)
    {
        if(!response) return PhoneApps_LoadInbox(playerid);
        new selected=PhoneAppsInboxSelected[playerid];
        if(selected<0||selected>=PhoneAppsInboxCount[playerid]) return PhoneApps_LoadInbox(playerid);
        return PhoneApps_ReplyAuth(playerid,PhoneAppsInboxIds[playerid][selected]);
    }
    if(dialogid==PAPP_REPLY_INPUT)
    {
        if(!response) return PhoneApps_LoadInbox(playerid);
        if(strlen(inputtext)<2||strlen(inputtext)>300) return Error(playerid,"Balasan harus 2 sampai 300 karakter.");
        if(!pData[playerid][pOnDuty]||pData[playerid][pFaction]<1) return Error(playerid,"Status faction berubah. Balasan dibatalkan.");
        new selected=PhoneAppsInboxSelected[playerid];
        if(selected<0||selected>=PhoneAppsInboxCount[playerid]) return Error(playerid,"Sesi inbox sudah kedaluwarsa. Buka ulang MyFaction.");
        new query[1024];
        mysql_format(g_SQL,query,sizeof(query),"UPDATE arch_faction_inbox SET status=1,reply='%e',replied_by='%e',replied_at=CURRENT_TIMESTAMP() WHERE id=%d AND faction_id=%d AND status=0",inputtext,pData[playerid][pName],PhoneAppsReplyRecord[playerid],pData[playerid][pFaction]);
        mysql_tquery(g_SQL,query,"PhoneApps_OnReplySaved","ddddd",playerid,pData[playerid][pID],PhoneAppsReplyRecord[playerid],PhoneAppsInboxOwner[playerid][selected],pData[playerid][pFaction]);
        return 1;
    }
    return 0;
}
