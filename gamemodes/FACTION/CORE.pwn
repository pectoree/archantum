// Dynamic faction and invoice core. Apply database/migrations before enabling.
// Consolidated faction branch: includes faction-bridge and faction-system updates.
forward FactionServices_InvoicePaid(playerid,invoiceid);
#define FC_MANAGE 30000
#define FC_MEMBERS 30001
#define FC_MEMBER_ACTION 30002
#define FC_MEMBER_RANK 30003
#define FC_RANK_EDIT 30004
#define FC_INV_TARGET 30005
#define FC_INV_AMOUNT 30006
#define FC_INV_SERVICE 30007
#define FC_INV_ACCEPT 30008
#define FC_INV_PAY 30009
#define FC_INV_CONFIRM 30010
#define FC_INV_LIST 30011
#define FC_LOCKER 30023
#define FC_UNIFORM 30024
#define FC_GOV_PRICES 30012
#define FC_GOV_PRICE_EDIT 30013
#define FC_LOG_LIST 30016
#define FC_MONEY_MENU 30017
#define FC_MONEY_AMOUNT 30018
#define FC_INVITE_LIST 30019
#define FC_RANK_LIST 30020
#define FC_MEMBER_CARD 30022
#define FC_GPS_LIST 30025
#define FC_EDIT_MENU 30026
#define FC_EDIT_INPUT 30027
#define FC_EDIT_LOCKER 30028
#define FC_EDIT_FACTION_LIST 30029
#define FC_LOCKER_POINTS 30030
#define FC_LOCKER_DELETE 30031
#define FC_LOCKER_CONTENTS 30032
#define FC_UNIFORM_CONFIRM 30034
#define FC_CONFIG_MENU 30035
#define FC_SKIN_RANK_LIST 31230
#define FC_MAX_LOCKER_POINTS 32
#define FC_RANK_ACTIONS 31026
#define FC_RANK_DELETE_CONFIRM 31027
#define FC_LOG_CATEGORIES 31100
#define FC_LOG_ENTRIES 31101
#define FC_LOG_DETAIL 31102
#define FC_LOG_ACTIONS 31103
#define FC_LOG_CLEAR_CONFIRM 31104
#define FC_SERVICE_POINTS_MENU 31220
#define FC_SERVICE_POINTS_EDIT 31221
#define FC_MAX_SERVICE_POINTS 3

forward FactionTable_AdminEdit(playerid,factionid);
forward FactionPerm_ShowTiersForFaction(playerid,factionid);
forward FactionPerm_ShowRankPermissions(playerid,factionid,ranklevel);
forward FC_OnMemberRankSaved(playerid,actorDbId,targetDbId,factionid,ranklevel);
forward FactionCore_ShowMembers(playerid);
forward FactionCore_ShowMemberActions(playerid);
forward FactionEditor_SetPermission(playerid,const permission[]);
forward FactionEditor_SetReturnToEdit(playerid,bool:enabled);
forward FE_ShowArmorStock(playerid);
forward FE_ShowManageTable(playerid);
forward FactionGarage_ShowFactionFleet(playerid);
#define FC_MAX_GPS 64
#define FC_LACT_OPEN 0
#define FC_LACT_DUTY 1
#define FC_LACT_UNIFORM 2
#define FC_LACT_WEAPON 3
#define FC_LACT_ARMOR 4
#define FC_LACT_MEDICAL 5
#define FC_LACT_ITEMS 6
#define FC_MAX_RANKS 20
#define FC_MAX_UNIFORM_OPTIONS 312
#define FC_MAX_LIST 20
#define FC_MAX_MEMBERS 50
new FC_Target[MAX_PLAYERS], FC_Amount[MAX_PLAYERS], FC_Service[MAX_PLAYERS][64];
new FC_EditFaction[MAX_PLAYERS], FC_EditMode[MAX_PLAYERS];
new FC_PendingSkinRank[MAX_PLAYERS];
new FC_SkinRankIds[MAX_PLAYERS][FC_MAX_RANKS],FC_SkinRankCount[MAX_PLAYERS];
new FC_PendingUniformSkin[MAX_PLAYERS], FC_PendingUniformDbId[MAX_PLAYERS];
new FC_PendingUniformFaction[MAX_PLAYERS], FC_PendingUniformRank[MAX_PLAYERS];
new FC_UniformOptionCount[MAX_PLAYERS], FC_UniformOptions[MAX_PLAYERS][FC_MAX_UNIFORM_OPTIONS];
new FC_EditFactionIds[MAX_PLAYERS][FC_MAX_LIST], FC_EditFactionCount[MAX_PLAYERS], FC_EditFactionDbId[MAX_PLAYERS];
new FC_LockerPointIds[MAX_PLAYERS][FC_MAX_LOCKER_POINTS], FC_LockerPointCount[MAX_PLAYERS];
new FC_LockerEditFaction[MAX_PLAYERS], FC_LockerEditPlayerDbId[MAX_PLAYERS], FC_LockerEditAction[MAX_PLAYERS], FC_LockerDeleteId[MAX_PLAYERS];
new FC_AddLockerFaction[MAX_PLAYERS], FC_AddLockerDbId[MAX_PLAYERS];
new Float:FC_AddLockerX[MAX_PLAYERS], Float:FC_AddLockerY[MAX_PLAYERS], Float:FC_AddLockerZ[MAX_PLAYERS], Float:FC_AddLockerA[MAX_PLAYERS];
new FC_AddLockerWorld[MAX_PLAYERS], FC_AddLockerInterior[MAX_PLAYERS];
new Text3D:FC_PointLabels[256];
new FC_PointPickups[256], FC_PointLabelCount;
new FC_InvoiceIds[MAX_PLAYERS][FC_MAX_LIST], FC_InvoiceCount[MAX_PLAYERS];
new FC_InvoiceHistoryIds[MAX_PLAYERS][FC_MAX_LIST],FC_InvoiceHistoryCount[MAX_PLAYERS];
new FC_PayId[MAX_PLAYERS], FC_PayAmount[MAX_PLAYERS];
new FC_MemberIds[MAX_PLAYERS][FC_MAX_MEMBERS], FC_MemberCount[MAX_PLAYERS], FC_MemberTarget[MAX_PLAYERS];
new FC_MemberActionIds[MAX_PLAYERS][3],FC_MemberActionCount[MAX_PLAYERS];
new FC_ServiceIds[MAX_PLAYERS][FC_MAX_LIST], FC_ServiceCount[MAX_PLAYERS], FC_ServiceSelected[MAX_PLAYERS];
new FC_ServiceFactionId[MAX_PLAYERS],FC_ServiceSelectedPrice[MAX_PLAYERS];
new FC_ServicePrices[MAX_PLAYERS][FC_MAX_LIST];
new bool:FC_ServicePriceAdmin[MAX_PLAYERS];
new bool:FC_IsGovManage[MAX_PLAYERS];
new FC_ConfigAction[MAX_PLAYERS],FC_ConfigDbId[MAX_PLAYERS],FC_ConfigFaction[MAX_PLAYERS],FC_ConfigRank[MAX_PLAYERS];
new FC_ConfigMenuActions[MAX_PLAYERS][9],FC_ConfigMenuCount[MAX_PLAYERS];
new FC_ConfigMenuDbId[MAX_PLAYERS],FC_ConfigMenuFaction[MAX_PLAYERS],FC_ConfigMenuRank[MAX_PLAYERS];
new FC_RankReturnSource[MAX_PLAYERS];
new FC_ManageFactionName[MAX_PLAYERS][48];
new FC_ServicePointCount[MAX_PLAYERS],FC_ServicePointFaction[MAX_PLAYERS];
new FC_ServicePointCodes[MAX_PLAYERS][FC_MAX_SERVICE_POINTS][32];
new FC_ServicePointLabels[MAX_PLAYERS][FC_MAX_SERVICE_POINTS][40];
new FC_ServicePointAmounts[MAX_PLAYERS][FC_MAX_SERVICE_POINTS],FC_ServicePointEnabled[MAX_PLAYERS][FC_MAX_SERVICE_POINTS];
new FC_ServicePointSelected[MAX_PLAYERS];
#define FC_MAX_LOGS 30
new FC_LogCount[MAX_PLAYERS],FC_LogCategory[MAX_PLAYERS];
new FC_LogActor[MAX_PLAYERS][FC_MAX_LOGS],FC_LogAction[MAX_PLAYERS][FC_MAX_LOGS][32];
new FC_LogActorName[MAX_PLAYERS][FC_MAX_LOGS][32],FC_LogDetail[MAX_PLAYERS][FC_MAX_LOGS][128];
new FC_LogTime[MAX_PLAYERS][FC_MAX_LOGS][32];
new FC_LockerType[MAX_PLAYERS][12];
new FC_LockerAction[MAX_PLAYERS];
new FC_LockerMenuAction[MAX_PLAYERS][6], FC_LockerMenuCount[MAX_PLAYERS];
forward FactionStorage_OpenItems(playerid);
stock FactionCore_ShowLockerMenu(playerid)
{
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT category_key FROM faction_locker_access WHERE faction_id=%d AND enabled=1 ORDER BY FIELD(category_key,'ITEMS','WEAPONS','ARMOR','MEDICAL')",
        pData[playerid][pFaction]);
    mysql_tquery(g_SQL,query,"FC_OnLockerCats","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FC_OnLockerCats(playerid,playerdbid);
public FC_OnLockerCats(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||pData[playerid][pFaction]<1) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat kategori locker faction.");
    new list[512],line[96],title[64],category[16];
    FC_LockerMenuCount[playerid]=0;
    format(title,sizeof(title),"Faction Locker - %s",FC_LockerType[playerid]);
    FC_LockerMenuAction[playerid][FC_LockerMenuCount[playerid]++]=FC_LACT_DUTY;
    format(list,sizeof(list),"%s\n",pData[playerid][pOnDuty]?"Off Duty":"On Duty");
    FC_LockerMenuAction[playerid][FC_LockerMenuCount[playerid]++]=FC_LACT_UNIFORM;
    strcat(list,"Select Uniform\n",sizeof(list));
    for(new i;i<cache_num_rows()&&FC_LockerMenuCount[playerid]<6;i++)
    {
        cache_get_value_name(i,"category_key",category,sizeof(category));
        if(!strcmp(category,"ITEMS",true))
        {
            format(line,sizeof(line),"Deposit Items\n");
            FC_LockerMenuAction[playerid][FC_LockerMenuCount[playerid]++]=FC_LACT_ITEMS;
        }
        else if(!strcmp(category,"WEAPONS",true))
        {
            format(line,sizeof(line),"Faction Weapons\n");
            FC_LockerMenuAction[playerid][FC_LockerMenuCount[playerid]++]=FC_LACT_WEAPON;
        }
        else if(!strcmp(category,"ARMOR",true))
        {
            format(line,sizeof(line),"Faction Armor Value\n");
            FC_LockerMenuAction[playerid][FC_LockerMenuCount[playerid]++]=FC_LACT_ARMOR;
        }
        else if(!strcmp(category,"MEDICAL",true))
        {
            format(line,sizeof(line),"Medical Supplies\n");
            FC_LockerMenuAction[playerid][FC_LockerMenuCount[playerid]++]=FC_LACT_MEDICAL;
        }
        else continue;
        strcat(list,line,sizeof(list));
    }
    return ShowPlayerDialog(playerid,FC_LOCKER,DIALOG_STYLE_LIST,title,list,"Select","Close");
}

new FactionDutyTimer[MAX_PLAYERS];
new FC_BankFaction[MAX_PLAYERS], FC_BankDirection[MAX_PLAYERS];
new FC_InviteTargets[MAX_PLAYERS][FC_MAX_LIST], FC_InviteCount[MAX_PLAYERS];
new FC_RankLevels[MAX_PLAYERS][FC_MAX_RANKS], FC_RankCount[MAX_PLAYERS];
new FC_GpsIds[MAX_PLAYERS][FC_MAX_GPS], FC_GpsCount[MAX_PLAYERS], FC_GpsPlayerDbId[MAX_PLAYERS];
new FC_CreateGpsDbId[MAX_PLAYERS], FC_GpsEditDbId[MAX_PLAYERS], FC_GpsEditFaction[MAX_PLAYERS], FC_GpsEditMode[MAX_PLAYERS];
new FC_GpsEditName[MAX_PLAYERS][48];
new Float:FC_CreateGpsX[MAX_PLAYERS], Float:FC_CreateGpsY[MAX_PLAYERS], Float:FC_CreateGpsZ[MAX_PLAYERS], Float:FC_CreateGpsA[MAX_PLAYERS];
new FC_CreateGpsWorld[MAX_PLAYERS], FC_CreateGpsInterior[MAX_PLAYERS];
new Float:FC_GpsEditX[MAX_PLAYERS], Float:FC_GpsEditY[MAX_PLAYERS], Float:FC_GpsEditZ[MAX_PLAYERS], Float:FC_GpsEditA[MAX_PLAYERS];
new FC_GpsEditWorld[MAX_PLAYERS], FC_GpsEditInterior[MAX_PLAYERS];


stock FactionCore_RemovePresence(playerid)
{
    if(pData[playerid][pID]<1) return 0;
    new query[160];
    mysql_format(g_SQL,query,sizeof(query),
        "DELETE FROM faction_permission_presence WHERE player_id=%d",pData[playerid][pID]);
    mysql_tquery(g_SQL,query);
    return 1;
}
stock FactionCore_UpdatePresence(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pID]<1) return 0;
    new query[512];
    if(pData[playerid][pFaction]<1)
    {
        mysql_format(g_SQL,query,sizeof(query),
            "DELETE FROM faction_permission_presence WHERE player_id=%d",pData[playerid][pID]);
    }
    else
    {
        mysql_format(g_SQL,query,sizeof(query),
            "INSERT INTO faction_permission_presence(player_id,faction_id,rank_level,tier_id,updated_at) SELECT %d,%d,%d,permission_tier_id,NOW() FROM faction_ranks WHERE faction_id=%d AND rank_level=%d ON DUPLICATE KEY UPDATE faction_id=VALUES(faction_id),rank_level=VALUES(rank_level),tier_id=VALUES(tier_id),updated_at=NOW()",
            pData[playerid][pID],pData[playerid][pFaction],pData[playerid][pFactionRank],
            pData[playerid][pFaction],pData[playerid][pFactionRank]);
    }
    mysql_tquery(g_SQL,query);
    return 1;
}
stock FactionCore_CreditGovTreasury(amount,actorid,source[])
{
    if(amount<1) return 0;
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_CreditGovTreasury(%d,%d,'%e')",amount,actorid,source);
    mysql_tquery(g_SQL,query);
    return 1;
}


stock FactionCore_OpenLocker(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]) return Error(playerid,"Kamu harus login untuk menggunakan faction locker.");
    if(pData[playerid][pFaction]<1) return Error(playerid,"Kamu bukan anggota faction.");
    printf("[FACTION LOCKER] request player=%d dbid=%d faction=%d rank=%d world=%d interior=%d",playerid,pData[playerid][pID],pData[playerid][pFaction],pData[playerid][pFactionRank],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid));
    ItemStorage_ClearFactionPoint(playerid);
    new query[768],Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT f.type,p.posx,p.posy,p.posz,p.world,p.interior,f.storage_slots,f.storage_max,p.point_type FROM faction_points p JOIN factions f ON f.id=p.faction_id WHERE p.faction_id=%d AND p.point_type IN ('locker','storage') AND f.is_active=1 AND p.world=%d AND p.interior=%d AND POW(p.posx-(%f),2)+POW(p.posy-(%f),2)+POW(p.posz-(%f),2)<=64.0 ORDER BY CASE p.point_type WHEN 'locker' THEN 0 ELSE 1 END,POW(p.posx-(%f),2)+POW(p.posy-(%f),2)+POW(p.posz-(%f),2) LIMIT 1",
        pData[playerid][pFaction],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z,x,y,z);
    mysql_tquery(g_SQL,query,"FactionCore_OnLockerPoint","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionCore_OnLockerPoint(playerid,playerdbid);
public FactionCore_OnLockerPoint(playerid,playerdbid)
{
    printf("[FACTION LOCKER] point callback player=%d dbid=%d errno=%d rows=%d",playerid,playerdbid,mysql_errno(g_SQL),cache_num_rows());
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Database faction locker gagal dibaca.");
    if(!cache_num_rows()) return Error(playerid,"Locker/Storage faction tidak ditemukan. Pastikan kamu berada dalam radius 8 meter dan interior/world yang benar.");
    cache_get_value_name(0,"type",FC_LockerType[playerid],12);
    format(pData[playerid][pFactionType],12,"%s",FC_LockerType[playerid]);
    new Float:px,Float:py,Float:pz,world,interior,slots,capacity;
    cache_get_value_name_float(0,"posx",px);
    cache_get_value_name_float(0,"posy",py);
    cache_get_value_name_float(0,"posz",pz);
    cache_get_value_name_int(0,"world",world);
    cache_get_value_name_int(0,"interior",interior);
    cache_get_value_name_int(0,"storage_slots",slots);
    cache_get_value_name_int(0,"storage_max",capacity);
    ItemStorage_SetFactionPoint(playerid,pData[playerid][pFaction],px,py,pz,world,interior,slots,capacity);
    return FC_RequestLockerPerm(playerid,"locker.access",FC_LACT_OPEN);
}

stock FC_RequestLockerPerm(playerid,const permission[],action)
{
    FC_LockerAction[playerid]=action;
    new query[384];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT Faction_HasPermission(%d,%d,'%e') AS allowed",
        pData[playerid][pFaction],pData[playerid][pFactionRank],permission);
    mysql_tquery(g_SQL,query,"FC_OnLockerPermission","ddddd",
        playerid,pData[playerid][pID],pData[playerid][pFaction],pData[playerid][pFactionRank],action);
    return 1;
}
forward FC_OnLockerPermission(playerid,playerdbid,factionid,ranklevel,action);
public FC_OnLockerPermission(playerid,playerdbid,factionid,ranklevel,action)
{
    printf("[FACTION LOCKER] permission callback player=%d dbid=%d faction=%d rank=%d action=%d errno=%d rows=%d",playerid,playerdbid,factionid,ranklevel,action,mysql_errno(g_SQL),cache_num_rows());
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
       pData[playerid][pFaction]!=factionid||pData[playerid][pFactionRank]!=ranklevel||
       FC_LockerAction[playerid]!=action) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Database permission faction locker gagal dibaca.");
    new allowed;
    if(!cache_num_rows()) return Error(playerid,"Permission locker belum disetel untuk rank kamu.");
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed) return Error(playerid,"Rank kamu tidak memiliki akses ke fitur locker ini.");
    switch(action)
    {
        case FC_LACT_OPEN:
        {
            return FactionCore_ShowLockerMenu(playerid);
        }
        case FC_LACT_DUTY:
            return FactionCore_SetDuty(playerid,!pData[playerid][pOnDuty]);
        case FC_LACT_UNIFORM:
        {
            new query[512];
            mysql_format(g_SQL,query,sizeof(query),
                "SELECT skin_id FROM faction_uniform_options WHERE faction_id=%d AND rank_level<=%d UNION SELECT skin_id FROM faction_uniforms WHERE faction_id=%d AND rank_level<=%d ORDER BY skin_id LIMIT %d",
                factionid,ranklevel,factionid,ranklevel,FC_MAX_UNIFORM_OPTIONS);
            mysql_tquery(g_SQL,query,"FC_OnUniformLoaded","dddd",playerid,playerdbid,factionid,ranklevel);
        }
        case FC_LACT_WEAPON:
        {
            if(!pData[playerid][pOnDuty]) return Error(playerid,"Kamu harus On Duty untuk mengambil perlengkapan.");
            return FT_ShowLockerWeapons(playerid);
        }
        case FC_LACT_ARMOR:
        {
            if(!pData[playerid][pOnDuty]) return Error(playerid,"Kamu harus On Duty untuk mengambil armor.");
            return FT_AskArmor(playerid);
        }
        case FC_LACT_MEDICAL:
        {
            if(!pData[playerid][pOnDuty]) return Error(playerid,"Kamu harus On Duty untuk mengambil obat MD.");
            return MD_ShowLocker(playerid);
        }
        case FC_LACT_ITEMS:
            return FactionStorage_OpenItems(playerid);
    }
    return 1;
}
forward FC_OnUniformLoaded(playerid,playerdbid,factionid,ranklevel);
public FC_OnUniformLoaded(playerid,playerdbid,factionid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        pData[playerid][pFaction]!=factionid||pData[playerid][pFactionRank]!=ranklevel) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat pilihan uniform faction.");
    FC_UniformOptionCount[playerid]=0;
    for(new i;i<cache_num_rows()&&i<FC_MAX_UNIFORM_OPTIONS;i++)
    {
        new skin;
        cache_get_value_name_int(i,"skin_id",skin);
        if(skin<0||skin>311) continue;
        FC_UniformOptions[playerid][FC_UniformOptionCount[playerid]++]=skin;
    }
    if(!FC_UniformOptionCount[playerid])
        return Error(playerid,"Belum ada gambar uniform untuk rank ini. Hubungi management faction.");
    FC_PendingUniformSkin[playerid]=-1;
    FC_PendingUniformDbId[playerid]=playerdbid;
    FC_PendingUniformFaction[playerid]=factionid;
    FC_PendingUniformRank[playerid]=ranklevel;
    new title[64],description[96];
    format(title,sizeof(title),"Uniform - Rank %d",ranklevel);
    format(description,sizeof(description),"Pilih uniform yang telah disediakan untuk rank kamu.");
    #pragma unused title,description
    return FactionCatalog_ShowSkinOptions(playerid,FC_UniformOptions[playerid],
        FC_UniformOptionCount[playerid]);
}

stock FT_ReturnArmor(playerid)
{
    if(!pData[playerid][pFactionArmor]) return 0;
    new Float:armor,amount,issued,query[256];
    GetPlayerArmour(playerid,armor);
    amount=floatround(armor);
    issued=pData[playerid][pFactionArmorIssued];
    pData[playerid][pFactionArmor]=0;
    pData[playerid][pFactionArmorIssued]=0;
    SetPlayerArmourEx(playerid,0.0);
    if(pData[playerid][pFaction]>0)
    {
        mysql_format(g_SQL,query,sizeof(query),
            "CALL Faction_ReturnArmor(%d,%d,%d,%d)",
            pData[playerid][pFaction],amount,issued,pData[playerid][pID]);
        mysql_tquery(g_SQL,query);
    }
    return 1;
}

stock FactionCore_SetDuty(playerid,bool:enable)
{
    if(enable)
    {
        if(pData[playerid][pOnDuty]) return Error(playerid,"Kamu sudah On Duty.");
        pData[playerid][pOnDuty]=1;
        if(pData[playerid][pFacSkin]>0) SetPlayerSkin(playerid,pData[playerid][pFacSkin]);
        SetFactionColor(playerid);
        if(FactionDutyTimer[playerid]) KillTimer(FactionDutyTimer[playerid]);
        FactionDutyTimer[playerid]=SetTimerEx("FactionCore_DutyTick",60000,true,"d",playerid);
        FactionCore_Log(pData[playerid][pFaction],pData[playerid][pID],"ON_DUTY","Member mulai duty");
        Info(playerid,"Kamu sekarang On Duty.");
        InfoTD_MSG(playerid,3000,"~g~ON DUTY");
    }
    else
    {
        if(!pData[playerid][pOnDuty]) return Error(playerid,"Kamu belum On Duty.");
        pData[playerid][pOnDuty]=0;
        if(FactionDutyTimer[playerid]) KillTimer(FactionDutyTimer[playerid]);
        FactionDutyTimer[playerid]=0;
        SetPlayerColor(playerid,COLOR_WHITE);
        SetPlayerSkin(playerid,pData[playerid][pSkin]);
        FT_ReturnArmor(playerid);
        FactionCore_Log(pData[playerid][pFaction],pData[playerid][pID],"OFF_DUTY","Member mengakhiri duty");
        Info(playerid,"Kamu sekarang Off Duty. Armor faction telah dikembalikan.");
        InfoTD_MSG(playerid,3000,"~r~OFF DUTY");
    }
    UpdatePlayerData(playerid);
    return 1;
}
forward FactionCore_DutyTick(playerid);
public FactionCore_DutyTick(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||!pData[playerid][pOnDuty]||pData[playerid][pFaction]<1)
    {
        if(playerid>=0&&playerid<MAX_PLAYERS&&FactionDutyTimer[playerid])
        {
            KillTimer(FactionDutyTimer[playerid]);
            FactionDutyTimer[playerid]=0;
        }
        return 1;
    }
    pData[playerid][pFactionDutyMinutes]++;
    pData[playerid][pOnDutyTime]+=60;
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"SELECT paycheck_interval,paycheck_amount FROM factions WHERE id=%d AND is_active=1 LIMIT 1",pData[playerid][pFaction]);
    mysql_tquery(g_SQL,query,"FactionCore_OnDutyPaycheck","ddd",playerid,pData[playerid][pID],pData[playerid][pFaction]);
    return 1;
}
forward FactionCore_OnDutyPaycheck(playerid,playerdbid,factionid);
public FactionCore_OnDutyPaycheck(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||pData[playerid][pFaction]!=factionid||!pData[playerid][pOnDuty]) return 1;
    new interval,amount,query[256];
    if(!cache_num_rows()) return 1;
    cache_get_value_name_int(0,"paycheck_interval",interval);
    cache_get_value_name_int(0,"paycheck_amount",amount);
    if(interval<1) interval=60;
    if(pData[playerid][pFactionDutyMinutes]>=interval)
    {
        if(amount>0) AddPlayerSalary(playerid,"Faction Duty",amount);
        pData[playerid][pFactionDutyMinutes]-=interval;
        Info(playerid,"Paycheck duty otomatis masuk ke Paycheck App: %s.",FormatMoney(amount));
        FactionCore_Log(factionid,playerdbid,"DUTY_PAYCHECK","Paycheck duty ditambahkan");
    }
    mysql_format(g_SQL,query,sizeof(query),"UPDATE players SET faction_duty_minutes=%d,dutytime=%d,duty=%d WHERE reg_id=%d",
        pData[playerid][pFactionDutyMinutes],pData[playerid][pOnDutyTime],pData[playerid][pOnDuty],playerdbid);
    mysql_tquery(g_SQL,query);
    return 1;
}
stock FactionCore_StopDuty(playerid,bool:disconnect=false)
{
    if(FactionDutyTimer[playerid])
    {
        KillTimer(FactionDutyTimer[playerid]);
        FactionDutyTimer[playerid]=0;
    }
    if(disconnect)
    {
        // Keep the stored duty flag. UpdatePlayerData runs after this callback.
        FT_ReturnArmor(playerid);
        return 1;
    }
    if(pData[playerid][pOnDuty])
    {
        pData[playerid][pOnDuty]=0;
        SetPlayerColor(playerid,COLOR_WHITE);
        SetPlayerSkin(playerid,pData[playerid][pSkin]);
        FT_ReturnArmor(playerid);
        new query[160];
        mysql_format(g_SQL,query,sizeof(query),"UPDATE players SET duty=0 WHERE reg_id=%d",pData[playerid][pID]);
        mysql_tquery(g_SQL,query);
        if(pData[playerid][pFaction]>0)
            FactionCore_Log(pData[playerid][pFaction],pData[playerid][pID],"OFF_DUTY","Duty ditutup otomatis");
    }
    return 1;
}
stock FactionCore_RestoreDuty(playerid)
{
    if(playerid<0||playerid>=MAX_PLAYERS||!IsPlayerConnected(playerid)||
        !pData[playerid][IsLoggedIn]||!pData[playerid][pOnDuty]) return 0;
    if(pData[playerid][pFaction]<1)
    {
        pData[playerid][pOnDuty]=0;
        new resetQuery[128];
        mysql_format(g_SQL,resetQuery,sizeof(resetQuery),"UPDATE players SET duty=0 WHERE reg_id=%d",pData[playerid][pID]);
        mysql_tquery(g_SQL,resetQuery);
        return 0;
    }
    if(FactionDutyTimer[playerid]) KillTimer(FactionDutyTimer[playerid]);
    if(pData[playerid][pFacSkin]>0) SetPlayerSkin(playerid,pData[playerid][pFacSkin]);
    SetFactionColor(playerid);
    FactionDutyTimer[playerid]=SetTimerEx("FactionCore_DutyTick",60000,true,"d",playerid);
    printf("[FACTION DUTY] restored player=%d dbid=%d faction=%d timer=%d",
        playerid,pData[playerid][pID],pData[playerid][pFaction],FactionDutyTimer[playerid]);
    return 1;
}

stock FactionCore_HasCard(playerid) return pData[playerid][pBankCardExpiry] > gettime();

stock FactionCore_Log(factionid, actorid, action[], detail[])
{
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),"INSERT INTO faction_logs (faction_id,actor_id,action,detail,created_at) VALUES (%d,%d,'%e','%e',NOW())",factionid,actorid,action,detail);
    return mysql_tquery(g_SQL,query);
}

stock FactionCore_ParseColor(const value[],&color)
{
    new len=strlen(value),start=0,digit;
    new bool:isHexColor=false;
    if((value[0]=='I'||value[0]=='i')&&(value[1]=='D'||value[1]=='d')&&value[2]==':')
    {
        new paletteid=0,idlength=len-3;
        if(idlength<1||idlength>2) return 0;
        for(new i=3;i<len;i++)
        {
            if(value[i]<'0'||value[i]>'9') return 0;
            paletteid=(paletteid*10)+(value[i]-'0');
            if(paletteid>=36) return 0;
        }
        return FactionCore_ColorIdToRGB(paletteid,color);
    }
    if(value[0]=='#')
    {
        start=1;
        isHexColor=true;
    }
    else if(len>=2&&value[0]=='0'&&(value[1]=='x'||value[1]=='X'))
    {
        start=2;
        isHexColor=true;
    }
    color=0;
    if(isHexColor)
    {
        if(len-start!=6) return 0;
        for(new i=start;i<len;i++)
        {
            new ch=value[i];
            if(ch>='0'&&ch<='9') digit=ch-'0';
            else if(ch>='a'&&ch<='f') digit=ch-'a'+10;
            else if(ch>='A'&&ch<='F') digit=ch-'A'+10;
            else return 0;
            color=(color<<4)|digit;
        }
        return 1;
    }
    if(len<1||len>8) return 0;
    for(new i;i<len;i++)
    {
        if(value[i]<'0'||value[i]>'9') return 0;
        color=(color*10)+(value[i]-'0');
        if(color>16777215) return 0;
    }
    return 1;
}


forward FactionCore_ColorIdToRGB(id,&color);
stock FactionCore_LoadPoints()
{
    mysql_tquery(g_SQL,
        "SELECT p.point_type,p.point_code,p.posx,p.posy,p.posz,p.world,p.interior,f.name AS faction_name FROM faction_points p JOIN factions f ON f.id=p.faction_id WHERE f.is_active=1 AND p.point_type IN ('locker','management','gun_table','drug_table','food_table','storage','arrest','public_service','faction_service') ORDER BY p.faction_id,p.point_type,p.point_code",
        "FactionCore_OnPointsLoaded");
    return 1;
}
forward FactionCore_OnPointsLoaded();
public FactionCore_OnPointsLoaded()
{
    for(new i;i<FC_PointLabelCount;i++)
    {
        if(IsValidDynamic3DTextLabel(FC_PointLabels[i])) DestroyDynamic3DTextLabel(FC_PointLabels[i]);
        if(FC_PointPickups[i]>0) DestroyDynamicPickup(FC_PointPickups[i]);
    }
    FC_PointLabelCount=0;
    new rows=cache_num_rows();
    for(new i;i<rows && FC_PointLabelCount<sizeof(FC_PointLabels);i++)
    {
        new type[24],faction[48],code,world,interior;
        new Float:x,Float:y,Float:z;
        cache_get_value_name(i,"point_type",type,sizeof(type));
        cache_get_value_name(i,"faction_name",faction,sizeof(faction));
        cache_get_value_name_int(i,"point_code",code);
        cache_get_value_name_int(i,"world",world);
        cache_get_value_name_int(i,"interior",interior);
        cache_get_value_name_float(i,"posx",x);
        cache_get_value_name_float(i,"posy",y);
        cache_get_value_name_float(i,"posz",z);
        new label[192],color=COLOR_WHITE;
        if(!strcmp(type,"locker",true))
        {
            color=COLOR_LBLUE;
            format(label,sizeof(label),"[FACTION LOCKER - %s]\nLocation %d | /locker",faction,code+1);
        }
        else if(!strcmp(type,"public_service",true))
        {
            color=COLOR_YELLOW;
            format(label,sizeof(label),"[PUBLIC SERVICE - %s]\n/pservice",faction);
        }
        else if(!strcmp(type,"faction_service",true))
        {
            color=COLOR_LBLUE;
            format(label,sizeof(label),"[FACTION SERVICE - %s]\n/fservice",faction);
        }
        else if(!strcmp(type,"arrest",true))
        {
            color=COLOR_RED;
            format(label,sizeof(label),"[ARREST POINT - %s]",faction);
        }
        else if(!strcmp(type,"food_table",true))
        {
            color=COLOR_GREEN;
            format(label,sizeof(label),"[FOOD TABLE - %s]\n/foodtable",faction);
        }
        else if(!strcmp(type,"storage",true))
        {
            color=COLOR_LBLUE;
            format(label,sizeof(label),"[FACTION STORAGE - %s]\n/fstorage",faction);
        }
        else if(!strcmp(type,"management",true))
        {
            color=COLOR_GOLD;
            format(label,sizeof(label),"[MANAGEMENT LOCKER - %s]\n/management",faction);
        }
        else if(!strcmp(type,"gun_table",true))
        {
            color=COLOR_BLUE;
            format(label,sizeof(label),"[PD GUN TABLE - %s]\n/fguntable",faction);
        }
        else if(!strcmp(type,"drug_table",true))
        {
            color=COLOR_PINK;
            format(label,sizeof(label),"[MD DRUG TABLE - %s]\n/fdrugtable",faction);
        }
        else
        {
            color=COLOR_YELLOW;
            format(label,sizeof(label),"[FACTION SERVICE - %s]",faction);
        }
        new slot=FC_PointLabelCount++;
        FC_PointLabels[slot]=CreateDynamic3DTextLabel(label,color,x,y,z+0.25,12.0,INVALID_PLAYER_ID,INVALID_VEHICLE_ID,0,world,interior,-1,15.0);
        FC_PointPickups[slot]=CreateDynamicPickup(1239,23,x,y,z,world,interior,-1,15.0);
    }
    printf("[FACTION] Loaded %d dynamic faction points.",FC_PointLabelCount);
    return 1;
}
forward FactionCore_OnPointSaved(playerid,factionid,playerdbid);
public FactionCore_OnPointSaved(playerid,factionid,playerdbid)
{
    FactionCore_LoadPoints();
    if(IsPlayerConnected(playerid)&&pData[playerid][pID]==playerdbid)
        Info(playerid,"Faction point lokasi berhasil diperbarui.");
    return 1;
}
stock FactionCore_AddLockerPoint(playerid,factionid)
{
    GetPlayerPos(playerid,FC_AddLockerX[playerid],FC_AddLockerY[playerid],FC_AddLockerZ[playerid]);
    GetPlayerFacingAngle(playerid,FC_AddLockerA[playerid]);
    FC_AddLockerWorld[playerid]=GetPlayerVirtualWorld(playerid);
    FC_AddLockerInterior[playerid]=GetPlayerInterior(playerid);
    FC_AddLockerFaction[playerid]=factionid;
    FC_AddLockerDbId[playerid]=pData[playerid][pID];
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT COALESCE(MAX(point_code),-1)+1 AS next_code FROM faction_points WHERE faction_id=%d AND point_type='locker'",
        factionid);
    mysql_tquery(g_SQL,query,"FactionCore_OnNextLockerPoint","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionCore_OnNextLockerPoint(playerid,playerdbid);
public FactionCore_OnNextLockerPoint(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||FC_AddLockerDbId[playerid]!=playerdbid) return 1;
    if(!cache_num_rows()) return Error(playerid,"Gagal membaca nomor lokasi locker.");
    new code,query[512];
    cache_get_value_name_int(0,"next_code",code);
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT INTO faction_points(faction_id,point_type,point_code,posx,posy,posz,posa,world,interior,created_at) SELECT id,'locker',%d,%f,%f,%f,%f,%d,%d,NOW() FROM factions WHERE id=%d AND is_active=1",
        code,FC_AddLockerX[playerid],FC_AddLockerY[playerid],FC_AddLockerZ[playerid],FC_AddLockerA[playerid],
        FC_AddLockerWorld[playerid],FC_AddLockerInterior[playerid],FC_AddLockerFaction[playerid]);
    mysql_tquery(g_SQL,query,"FactionCore_OnPointSaved","ddd",playerid,FC_AddLockerFaction[playerid],playerdbid);
    FactionCore_Log(FC_AddLockerFaction[playerid],playerdbid,"LOCKER_ADD","Lokasi locker baru ditambahkan");
    return 1;
}
stock FactionCore_ShowFactionList(playerid)
{
    printf("[FACTION EDIT] load list player=%d dbid=%d admin=%d",playerid,pData[playerid][pID],pData[playerid][pAdmin]);
    FC_EditFactionCount[playerid]=0;
    FC_EditFactionDbId[playerid]=pData[playerid][pID];
    new query[192];
    mysql_format(g_SQL,query,sizeof(query),"SELECT id,type,name FROM factions WHERE is_active=1 ORDER BY id LIMIT %d",FC_MAX_LIST);
    mysql_tquery(g_SQL,query,"FactionCore_OnFactionList","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionCore_OnFactionList(playerid,playerdbid);
public FactionCore_OnFactionList(playerid,playerdbid)
{
    printf("[FACTION EDIT] list callback player=%d dbid=%d current=%d admin=%d errno=%d rows=%d",playerid,playerdbid,IsPlayerConnected(playerid)?pData[playerid][pID]:0,IsPlayerConnected(playerid)?pData[playerid][pAdmin]:0,mysql_errno(g_SQL),cache_num_rows());
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||pData[playerid][pAdmin]<5||FC_EditFactionDbId[playerid]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat daftar faction dari database.");
    new rows=cache_num_rows(),list[2048],line[112],name[48],type[12];
    FC_EditFactionCount[playerid]=0;
    if(!rows) return Error(playerid,"Belum ada faction aktif.");
    format(list,sizeof(list),"ID\tTYPE\tFACTION\n");
    for(new i;i<rows&&i<FC_MAX_LIST;i++)
    {
        new id;
        cache_get_value_name_int(i,"id",id);
        cache_get_value_name(i,"type",type,sizeof(type));
        cache_get_value_name(i,"name",name,sizeof(name));
        FC_EditFactionIds[playerid][FC_EditFactionCount[playerid]++]=id;
        format(line,sizeof(line),"%d\t%s\t%s\n",id,type,name);
        strcat(list,line,sizeof(list));
    }
    return ShowPlayerDialog(playerid,FC_EDIT_FACTION_LIST,DIALOG_STYLE_TABLIST_HEADERS,"Pilih Faction",list,"Pilih","Tutup");
}
forward FactionEditor_ShowPointTypes(playerid,factionid);
forward FactionEditor_ShowStorageMenu(playerid,factionid);
forward FE_ShowRecipeMenu(playerid,factionid);
forward FE_ShowLockerCats(playerid,factionid);

stock FactionCore_ShowEditMenu(playerid,factionid)
{
    FactionEditor_SetReturnToEdit(playerid,true);
    FC_EditFaction[playerid]=factionid;
    FC_EditFactionDbId[playerid]=pData[playerid][pID];
    SetPVarInt(playerid,"FC_EDIT_FACTION",factionid);
    return ShowPlayerDialog(playerid,FC_EDIT_MENU,DIALOG_STYLE_LIST,"Edit Faction",
        "Nama Faction\nWarna Faction\nNama GPS\nLokasi GPS\nRank Management\nPaycheck Configuration\nFaction Storage Capacity\nFaction Locker Settings\nFaction Point Management\nFaction Storage Settings\nTable Recipe Settings\nFaction Short Name",
        "Pilih","Tutup");
}
stock FactionCore_ShowConfigMenu(playerid)
{
    FactionEditor_SetReturnToEdit(playerid,false);
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pFaction]<1)
        return Error(playerid,"Kamu harus menjadi anggota faction untuk membuka konfigurasi.");
    FC_ConfigMenuDbId[playerid]=pData[playerid][pID];
    FC_ConfigMenuFaction[playerid]=pData[playerid][pFaction];
    FC_ConfigMenuRank[playerid]=pData[playerid][pFactionRank];
    if(pData[playerid][pAdmin]>=5)
    {
        FC_ConfigMenuCount[playerid]=0;
        new adminList[192];
        FC_ConfigMenuActions[playerid][FC_ConfigMenuCount[playerid]++]=0;
        strcat(adminList,"Faction Points\n",sizeof(adminList));
        FC_ConfigMenuActions[playerid][FC_ConfigMenuCount[playerid]++]=1;
        strcat(adminList,"Locker Skin Settings\n",sizeof(adminList));
        FC_ConfigMenuActions[playerid][FC_ConfigMenuCount[playerid]++]=7;
        strcat(adminList,"Vehicle Fleet",sizeof(adminList));
        printf("[FACTION CONFIG] admin menu opened player=%d faction=%d options=%d",
            playerid,FC_ConfigMenuFaction[playerid],FC_ConfigMenuCount[playerid]);
        return ShowPlayerDialog(playerid,FC_CONFIG_MENU,DIALOG_STYLE_LIST,
            "Faction Configuration",adminList,"Open","Close");
    }
    new query[768];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT Faction_HasPermission(f.id,r.rank_level,'point.manage') AS point_perm,Faction_HasPermission(f.id,r.rank_level,'locker.manage') AS skin_perm,Faction_HasPermission(f.id,r.rank_level,'storage.manage') AS storage_perm,Faction_HasPermission(f.id,r.rank_level,'locker.category.manage') AS category_perm,Faction_HasPermission(f.id,r.rank_level,'weapon.manage') AS weapon_perm,Faction_HasPermission(f.id,r.rank_level,'armor.manage') AS armor_perm,Faction_HasPermission(f.id,r.rank_level,'table.manage') AS table_perm,Faction_HasPermission(f.id,r.rank_level,'vehicle.manage') AS vehicle_perm,Faction_HasPermission(f.id,r.rank_level,'rank.manage') AS rank_perm FROM factions f JOIN faction_ranks r ON r.faction_id=f.id AND r.rank_level=%d WHERE f.id=%d AND f.is_active=1 LIMIT 1",
        FC_ConfigMenuRank[playerid],FC_ConfigMenuFaction[playerid]);
    if(!mysql_tquery(g_SQL,query,"FC_OnConfigMenuLoaded","dddd",playerid,
        FC_ConfigMenuDbId[playerid],FC_ConfigMenuFaction[playerid],FC_ConfigMenuRank[playerid]))
        return Error(playerid,"Query Faction Configuration gagal dijalankan.");
    printf("[FACTION CONFIG] requested player=%d faction=%d rank=%d",
        playerid,FC_ConfigMenuFaction[playerid],FC_ConfigMenuRank[playerid]);
    return 1;
}
forward FC_OnConfigMenuLoaded(playerid,playerdbid,factionid,ranklevel);
public FC_OnConfigMenuLoaded(playerid,playerdbid,factionid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||pData[playerid][pFaction]!=factionid||
        pData[playerid][pFactionRank]!=ranklevel||
        FC_ConfigMenuDbId[playerid]!=playerdbid||
        FC_ConfigMenuFaction[playerid]!=factionid||
        FC_ConfigMenuRank[playerid]!=ranklevel) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows())
    {
        printf("[FACTION CONFIG] load failed player=%d errno=%d rows=%d",
            playerid,mysql_errno(g_SQL),cache_num_rows());
        return Error(playerid,"Faction atau konfigurasi rank tidak ditemukan. Periksa log [FACTION CONFIG].");
    }
    new list[512],allowed;
    FC_ConfigMenuCount[playerid]=0;
    cache_get_value_name_int(0,"point_perm",allowed);
    if(allowed)
    {
        FC_ConfigMenuActions[playerid][FC_ConfigMenuCount[playerid]++]=0;
        strcat(list,"Faction Points\n",sizeof(list));
    }
    cache_get_value_name_int(0,"skin_perm",allowed);
    if(allowed)
    {
        FC_ConfigMenuActions[playerid][FC_ConfigMenuCount[playerid]++]=1;
        strcat(list,"Locker Skin Settings\n",sizeof(list));
    }
    cache_get_value_name_int(0,"storage_perm",allowed);
    if(allowed)
    {
        FC_ConfigMenuActions[playerid][FC_ConfigMenuCount[playerid]++]=2;
        strcat(list,"Storage Catalog\n",sizeof(list));
    }
    cache_get_value_name_int(0,"category_perm",allowed);
    if(allowed)
    {
        FC_ConfigMenuActions[playerid][FC_ConfigMenuCount[playerid]++]=3;
        strcat(list,"Locker Categories\n",sizeof(list));
    }
    cache_get_value_name_int(0,"weapon_perm",allowed);
    if(allowed)
    {
        FC_ConfigMenuActions[playerid][FC_ConfigMenuCount[playerid]++]=4;
        strcat(list,"Weapon Configuration\n",sizeof(list));
    }
    cache_get_value_name_int(0,"armor_perm",allowed);
    if(allowed)
    {
        FC_ConfigMenuActions[playerid][FC_ConfigMenuCount[playerid]++]=5;
        strcat(list,"Armor Stock\n",sizeof(list));
    }
    cache_get_value_name_int(0,"table_perm",allowed);
    if(allowed)
    {
        FC_ConfigMenuActions[playerid][FC_ConfigMenuCount[playerid]++]=6;
        strcat(list,"Table Recipes\n",sizeof(list));
    }
    cache_get_value_name_int(0,"vehicle_perm",allowed);
    if(allowed)
    {
        FC_ConfigMenuActions[playerid][FC_ConfigMenuCount[playerid]++]=7;
        strcat(list,"Vehicle Fleet\n",sizeof(list));
    }
    cache_get_value_name_int(0,"rank_perm",allowed);
    if(allowed)
    {
        FC_ConfigMenuActions[playerid][FC_ConfigMenuCount[playerid]++]=8;
        strcat(list,"Rank Management",sizeof(list));
    }
    if(!FC_ConfigMenuCount[playerid])
        return Error(playerid,"Rank kamu belum memiliki permission konfigurasi faction.");
    printf("[FACTION CONFIG] menu opened player=%d options=%d",
        playerid,FC_ConfigMenuCount[playerid]);
    return ShowPlayerDialog(playerid,FC_CONFIG_MENU,DIALOG_STYLE_LIST,
        "Faction Configuration",list,"Open","Close");
}
CMD:fconfig(playerid,params[])
{
    #pragma unused params
    return FactionCore_ShowConfigMenu(playerid);
}
stock FC_RequestConfigAccess(playerid,action)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pFaction]<1||action<0||action>8)
        return Error(playerid,"Faction configuration tidak valid.");
    FactionEditor_SetReturnToEdit(playerid,false);
    FC_ConfigAction[playerid]=action;
    FC_ConfigDbId[playerid]=pData[playerid][pID];
    FC_ConfigFaction[playerid]=pData[playerid][pFaction];
    FC_ConfigRank[playerid]=pData[playerid][pFactionRank];
    new permission[48],query[256],bypass=0;
    if(pData[playerid][pAdmin]>=5&&(action==0||action==1||action==7)) bypass=1;
    switch(action)
    {
        case 0: format(permission,sizeof(permission),"point.manage");
        case 1: format(permission,sizeof(permission),"locker.manage");
        case 2: format(permission,sizeof(permission),"storage.manage");
        case 3: format(permission,sizeof(permission),"locker.category.manage");
        case 4: format(permission,sizeof(permission),"weapon.manage");
        case 5: format(permission,sizeof(permission),"armor.manage");
        case 6: format(permission,sizeof(permission),"table.manage");
        case 7: format(permission,sizeof(permission),"vehicle.manage");
        case 8: format(permission,sizeof(permission),"rank.manage");
    }
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT (%d=1 OR Faction_HasPermission(%d,%d,'%e')=1) AS allowed",
        bypass,FC_ConfigFaction[playerid],FC_ConfigRank[playerid],permission);
    if(!mysql_tquery(g_SQL,query,"FC_OnConfigAccess","dddd",playerid,
        FC_ConfigDbId[playerid],FC_ConfigFaction[playerid],FC_ConfigRank[playerid]))
        return Error(playerid,"Query permission Faction Configuration gagal dijalankan.");
    return 1;
}
forward FC_OnConfigAccess(playerid,playerdbid,factionid,ranklevel);
public FC_OnConfigAccess(playerid,playerdbid,factionid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||pData[playerid][pFaction]!=factionid||
        pData[playerid][pFactionRank]!=ranklevel||
        FC_ConfigDbId[playerid]!=playerdbid||FC_ConfigFaction[playerid]!=factionid||
        FC_ConfigRank[playerid]!=ranklevel) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows())
    {
        printf("[FACTION CONFIG] permission query failed player=%d action=%d errno=%d rows=%d",
            playerid,FC_ConfigAction[playerid],mysql_errno(g_SQL),cache_num_rows());
        return Error(playerid,"Gagal memeriksa permission konfigurasi faction.");
    }
    new allowed,permission[48];
    cache_get_value_name_int(0,"allowed",allowed);
    switch(FC_ConfigAction[playerid])
    {
        case 0: format(permission,sizeof(permission),"point.manage");
        case 1: format(permission,sizeof(permission),"locker.manage");
        case 2: format(permission,sizeof(permission),"storage.manage");
        case 3: format(permission,sizeof(permission),"locker.category.manage");
        case 4: format(permission,sizeof(permission),"weapon.manage");
        case 5: format(permission,sizeof(permission),"armor.manage");
        case 6: format(permission,sizeof(permission),"table.manage");
        case 7: format(permission,sizeof(permission),"vehicle.manage");
        case 8: format(permission,sizeof(permission),"rank.manage");
        default: return Error(playerid,"Aksi konfigurasi faction tidak valid.");
    }
    if(!allowed) return Error(playerid,"Rank kamu tidak memiliki permission %s.",permission);
    printf("[FACTION CONFIG] access granted player=%d action=%d permission=%s",
        playerid,FC_ConfigAction[playerid],permission);
    switch(FC_ConfigAction[playerid])
    {
        case 0:
        {
            FactionEditor_SetPermission(playerid,permission);
            return FactionEditor_ShowPointTypes(playerid,factionid);
        }
        case 1:
        {
            FC_EditFaction[playerid]=factionid;
            FC_EditFactionDbId[playerid]=playerdbid;
            SetPVarInt(playerid,"FC_EDIT_FACTION",factionid);
            return FactionCore_ShowLockerContents(playerid,factionid);
        }
        case 2,4:
        {
            FactionEditor_SetPermission(playerid,permission);
            return FactionEditor_ShowStorageMenu(playerid,factionid);
        }
        case 3:
        {
            FactionEditor_SetPermission(playerid,permission);
            return FE_ShowLockerCats(playerid,factionid);
        }
        case 5:
        {
            FactionEditor_SetPermission(playerid,permission);
            return FE_ShowArmorStock(playerid);
        }
        case 6:
        {
            FactionEditor_SetPermission(playerid,permission);
            return FE_ShowRecipeMenu(playerid,factionid);
        }
        case 7:
            return FactionGarage_ShowFactionFleet(playerid);
        case 8:
        {
            FC_RankReturnSource[playerid]=3;
            SetPVarInt(playerid,"FC_EDIT_FACTION",factionid);
            SetPVarInt(playerid,"FC_RANK_UI",1);
            return FactionCore_ShowRankEditor(playerid);
        }
    }
    return 1;
}

stock FactionCore_ShowLockerEditor(playerid,factionid)
{
    FC_EditFaction[playerid]=factionid;
    SetPVarInt(playerid,"FC_EDIT_FACTION",factionid);
    return ShowPlayerDialog(playerid,FC_EDIT_LOCKER,DIALOG_STYLE_LIST,"Faction Locker Management",
        "Set - Tambah lokasi locker\nLocation - Pindahkan lokasi locker\nIsi - Kelola skin dan kategori\nDelete - Hapus lokasi locker",
        "Pilih","Kembali");
}
stock FactionCore_ShowSkinRankList(playerid,factionid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        factionid<1||(pData[playerid][pAdmin]<5&&pData[playerid][pFaction]!=factionid))
        return Error(playerid,"Akses pengaturan skin rank tidak valid.");
    FC_EditFaction[playerid]=factionid;
    FC_EditFactionDbId[playerid]=pData[playerid][pID];
    FC_SkinRankCount[playerid]=0;
    new query[384];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT rank_level,rank_name FROM faction_ranks WHERE faction_id=%d AND (%d>=5 OR Faction_HasPermission(%d,%d,'locker.manage')=1) ORDER BY rank_level LIMIT %d",
        factionid,pData[playerid][pAdmin],factionid,pData[playerid][pFactionRank],FC_MAX_RANKS);
    mysql_tquery(g_SQL,query,"FC_OnSkinRankList","ddd",
        playerid,pData[playerid][pID],factionid);
    return 1;
}
forward FC_OnSkinRankList(playerid,playerdbid,factionid);
public FC_OnSkinRankList(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||FC_EditFactionDbId[playerid]!=playerdbid||
        FC_EditFaction[playerid]!=factionid)
        return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal membaca daftar rank faction.");
    FC_SkinRankCount[playerid]=0;
    new list[2048],line[96],rankName[48],rank;
    format(list,sizeof(list),"Rank\tNama Rank\n");
    for(new i;i<cache_num_rows()&&i<FC_MAX_RANKS;i++)
    {
        cache_get_value_name_int(i,"rank_level",rank);
        cache_get_value_name(i,"rank_name",rankName,sizeof(rankName));
        FC_SkinRankIds[playerid][FC_SkinRankCount[playerid]++]=rank;
        format(line,sizeof(line),"%d\t%s\n",rank,rankName);
        strcat(list,line,sizeof(list));
    }
    if(!FC_SkinRankCount[playerid])
        return Error(playerid,"Belum ada rank yang dapat diatur untuk faction ini.");
    return ShowPlayerDialog(playerid,FC_SKIN_RANK_LIST,DIALOG_STYLE_TABLIST_HEADERS,
        "Faction Locker - Select Rank",list,"Pilih","Kembali");
}

stock FactionCore_ShowLockerContents(playerid,factionid)
{
    if(pData[playerid][pAdmin]<5&&pData[playerid][pFaction]!=factionid)
        return Error(playerid,"Locker skin hanya dapat diatur untuk faction sendiri.");
    FC_EditFaction[playerid]=factionid;
    FC_EditFactionDbId[playerid]=pData[playerid][pID];
    SetPVarInt(playerid,"FC_EDIT_FACTION",factionid);
    return ShowPlayerDialog(playerid,FC_LOCKER_CONTENTS,DIALOG_STYLE_LIST,"Faction Locker - Skins Only",
        "Manage Skin per Rank","Pilih","Kembali");
}
stock FactionCore_ShowLockerPoints(playerid,factionid,action)
{
    FC_LockerEditFaction[playerid]=factionid;
    FC_LockerEditPlayerDbId[playerid]=pData[playerid][pID];
    FC_LockerEditAction[playerid]=action;
    FC_LockerPointCount[playerid]=0;
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,point_code FROM faction_points WHERE faction_id=%d AND point_type='locker' ORDER BY point_code LIMIT %d",
        factionid,FC_MAX_LOCKER_POINTS);
    mysql_tquery(g_SQL,query,"FactionCore_OnLockerPoints","ddd",playerid,pData[playerid][pID],factionid);
    return 1;
}
forward FactionCore_OnLockerPoints(playerid,playerdbid,factionid);
public FactionCore_OnLockerPoints(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||pData[playerid][pAdmin]<5||FC_LockerEditPlayerDbId[playerid]!=playerdbid||FC_LockerEditFaction[playerid]!=factionid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat daftar lokasi locker.");
    new rows=cache_num_rows(),list[2048],line[96];
    FC_LockerPointCount[playerid]=0;
    if(!rows)
    {
        Error(playerid,"Faction ini belum memiliki lokasi locker. Gunakan Set terlebih dahulu.");
        return FactionCore_ShowLockerEditor(playerid,factionid);
    }
    format(list,sizeof(list),"LOCATION\tCODE\tDB ID\n");
    for(new i;i<rows&&i<FC_MAX_LOCKER_POINTS;i++)
    {
        new id,code;
        cache_get_value_name_int(i,"id",id);
        cache_get_value_name_int(i,"point_code",code);
        FC_LockerPointIds[playerid][FC_LockerPointCount[playerid]++]=id;
        format(line,sizeof(line),"Locker %d\t%d\t%d\n",code+1,code,id);
        strcat(list,line,sizeof(list));
    }
    return ShowPlayerDialog(playerid,FC_LOCKER_POINTS,DIALOG_STYLE_TABLIST_HEADERS,
        (FC_LockerEditAction[playerid]==1)?"Pilih Locker untuk Dipindah":"Pilih Locker untuk Dihapus",
        list,"Pilih","Kembali");
}
forward FactionCore_OnLockerPointMoved(playerid,playerdbid,factionid,pointid);
public FactionCore_OnLockerPointMoved(playerid,playerdbid,factionid,pointid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||FC_LockerEditFaction[playerid]!=factionid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memindahkan lokasi locker. Periksa MySQL log.");
    new detail[48];
    format(detail,sizeof(detail),"Point ID %d dipindahkan",pointid);
    FactionCore_Log(factionid,playerdbid,"LOCKER_MOVE",detail);
    FactionCore_LoadPoints();
    Info(playerid,"Lokasi locker ID %d berhasil dipindahkan.",pointid);
    return FactionCore_ShowLockerEditor(playerid,factionid);
}
forward FC_OnLockerPointDel(playerid,playerdbid,factionid,pointid);
public FC_OnLockerPointDel(playerid,playerdbid,factionid,pointid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||FC_LockerEditFaction[playerid]!=factionid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal menghapus lokasi locker. Periksa MySQL log.");
    if(cache_affected_rows()<1) return Error(playerid,"Lokasi locker tidak ditemukan atau sudah dihapus.");
    new detail[48];
    format(detail,sizeof(detail),"Point ID %d dihapus",pointid);
    FactionCore_Log(factionid,playerdbid,"LOCKER_DELETE",detail);
    FactionCore_LoadPoints();
    Info(playerid,"Lokasi locker ID %d berhasil dihapus. Isi storage faction tetap dipertahankan.",pointid);
    return FactionCore_ShowLockerEditor(playerid,factionid);
}
stock FactionCore_AutoPayTick()
{
    mysql_tquery(g_SQL,"SELECT id FROM faction_invoices WHERE status IN (0,1) AND due_at<=NOW() ORDER BY due_at,id LIMIT 25","FactionCore_OnDueInvoices");
    return 1;
}
forward FactionCore_OnDueInvoices();
public FactionCore_OnDueInvoices()
{
    new rows=cache_num_rows();
    for(new i;i<rows;i++)
    {
        new invoiceid,query[128];
        cache_get_value_name_int(i,"id",invoiceid);
        mysql_format(g_SQL,query,sizeof(query),"CALL Faction_AutoPayInvoice(%d)",invoiceid);
        mysql_tquery(g_SQL,query,"FactionCore_OnAutoInvoicePaid","d",invoiceid);
    }
    return 1;
}
forward FactionCore_OnAutoInvoicePaid(invoiceid);
public FactionCore_OnAutoInvoicePaid(invoiceid)
{
    if(!cache_num_rows()) return 1;
    new success,reason,amount,balance,receiver;
    cache_get_value_name_int(0,"success",success);
    cache_get_value_name_int(0,"reason",reason);
    cache_get_value_name_int(0,"amount",amount);
    cache_get_value_name_int(0,"balance",balance);
    cache_get_value_name_int(0,"receiver",receiver);
    foreach(new i:Player)
    {
        if(pData[i][pID]!=receiver) continue;
        if(!success)
        {
            if((reason==2||reason==3) && gettime()-GetPVarInt(i,"FC_INVOICE_WARN")>=1800)
            {
                SetPVarInt(i,"FC_INVOICE_WARN",gettime());
                if(reason==2)
                    Error(i,"Invoice #%d jatuh tempo, tetapi saldo rekening belum mencukupi. Sistem akan mencoba kembali otomatis.",invoiceid);
                else
                    Error(i,"Invoice #%d jatuh tempo, tetapi rekening bank belum tersedia. Sistem akan mencoba kembali otomatis.",invoiceid);
            }
            break;
        }
        pData[i][pBankMoney]=balance;
        Info(i,"Invoice #%d jatuh tempo dan otomatis dibayar sebesar %s.",invoiceid,FormatMoney(amount));
        FactionServices_InvoicePaid(i,invoiceid);
        break;
    }
    return 1;
}

stock FactionCore_SavePoint(playerid,factionid,pointtype[])
{
    new query[768],Float:x,Float:y,Float:z,Float:a;
    GetPlayerPos(playerid,x,y,z); GetPlayerFacingAngle(playerid,a);
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT INTO faction_points (faction_id,point_type,point_code,posx,posy,posz,posa,world,interior,created_at) VALUES (%d,'%e',0,%f,%f,%f,%f,%d,%d,NOW()) ON DUPLICATE KEY UPDATE posx=VALUES(posx),posy=VALUES(posy),posz=VALUES(posz),posa=VALUES(posa),world=VALUES(world),interior=VALUES(interior)",
        factionid,pointtype,x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid));
    mysql_tquery(g_SQL,query,"FactionCore_OnPointSaved","ddd",playerid,factionid,pData[playerid][pID]);
    FactionCore_Log(factionid,pData[playerid][pID],"POINT_EDIT",pointtype);
    return 1;}

CMD:createfaction(playerid,params[])
{
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    new type[12],fname[48],query[512];
    GetPlayerPos(playerid,FC_CreateGpsX[playerid],FC_CreateGpsY[playerid],FC_CreateGpsZ[playerid]);
    GetPlayerFacingAngle(playerid,FC_CreateGpsA[playerid]);
    FC_CreateGpsWorld[playerid]=GetPlayerVirtualWorld(playerid);
    FC_CreateGpsInterior[playerid]=GetPlayerInterior(playerid);
    FC_CreateGpsDbId[playerid]=pData[playerid][pID];
    if(sscanf(params,"s[12]",type)) return Usage(playerid,"/createfaction [PD/MD/GOV/NEWS/RESTO]");
    if(!strcmp(type,"PD",true)) format(fname,sizeof(fname),"San Andreas Police Department");
    else if(!strcmp(type,"MD",true)) format(fname,sizeof(fname),"San Andreas Medical Department");
    else if(!strcmp(type,"GOV",true)) format(fname,sizeof(fname),"San Andreas Government");
    else if(!strcmp(type,"NEWS",true)) format(fname,sizeof(fname),"San Andreas News Agency");
    else if(!strcmp(type,"RESTO",true)) format(fname,sizeof(fname),"San Andreas Restaurant");
    else return Error(playerid,"Type faction tidak valid.");
    mysql_format(g_SQL,query,sizeof(query),"INSERT INTO factions (type,name,color,paycheck_interval,paycheck_amount,bank_balance,is_active,created_by,created_at) VALUES ('%e','%e',16777215,60,0,0,1,%d,NOW())",type,fname,pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"FactionCore_OnCreate","d",playerid);
    return 1;
}
forward FactionCore_OnCreate(playerid);
public FactionCore_OnCreate(playerid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=FC_CreateGpsDbId[playerid]) return 1;
    new factionid=cache_insert_id(),query[2048];
    if(factionid<1) return Error(playerid,"Faction gagal dibuat. Periksa database.");
    mysql_format(g_SQL,query,sizeof(query),"INSERT INTO faction_points (faction_id,point_type,point_code,posx,posy,posz,posa,world,interior,created_at) SELECT %d,'gps',0,%f,%f,%f,%f,%d,%d,NOW() FROM factions WHERE id=%d AND is_active=1 ON DUPLICATE KEY UPDATE posx=VALUES(posx),posy=VALUES(posy),posz=VALUES(posz),posa=VALUES(posa),world=VALUES(world),interior=VALUES(interior)",factionid,FC_CreateGpsX[playerid],FC_CreateGpsY[playerid],FC_CreateGpsZ[playerid],FC_CreateGpsA[playerid],FC_CreateGpsWorld[playerid],FC_CreateGpsInterior[playerid],factionid);
    mysql_tquery(g_SQL,query);
    format(query,sizeof(query),"INSERT INTO faction_ranks (faction_id,rank_level,rank_name) VALUES (%d,1,'Trainee'),(%d,2,'Junior'),(%d,3,'Senior'),(%d,4,'Supervisor'),(%d,5,'Manager'),(%d,6,'Director'),(%d,7,'Deputy Manager'),(%d,8,'Assistant Director'),(%d,9,'Deputy Chief'),(%d,10,'Chief')",factionid,factionid,factionid,factionid,factionid,factionid,factionid,factionid,factionid,factionid);
    mysql_tquery(g_SQL,query);
    format(query,sizeof(query),"INSERT IGNORE INTO faction_locker_access(faction_id,category_key,enabled) SELECT id,c.category_key,CASE WHEN c.category_key='ITEMS' THEN 1 WHEN c.category_key IN ('WEAPONS','ARMOR') AND type='PD' THEN 1 WHEN c.category_key='MEDICAL' AND type='MD' THEN 1 ELSE 0 END FROM factions CROSS JOIN (SELECT 'ITEMS' AS category_key UNION ALL SELECT 'WEAPONS' UNION ALL SELECT 'ARMOR' UNION ALL SELECT 'MEDICAL') c WHERE id=%d AND is_active=1",factionid);
    mysql_tquery(g_SQL,query);
    format(query,sizeof(query),"INSERT IGNORE INTO faction_recipes(faction_id,recipe_key,output_item,component_cost,material_cost,batch_size,cooldown_seconds) SELECT %d,r.weapon_id,r.weapon_id,0,0,1,3600 FROM factions f CROSS JOIN (SELECT '3' AS weapon_id UNION ALL SELECT '24' UNION ALL SELECT '22' UNION ALL SELECT '29' UNION ALL SELECT '31' UNION ALL SELECT '34') r WHERE f.id=%d AND f.type='PD'",factionid,factionid);
    mysql_tquery(g_SQL,query);
    format(query,sizeof(query),"INSERT IGNORE INTO faction_recipes(faction_id,recipe_key,output_item,component_cost,material_cost,batch_size,cooldown_seconds) SELECT %d,r.key_name,r.key_name,0,0,1,3600 FROM factions f CROSS JOIN (SELECT '3' AS key_name UNION ALL SELECT '24' UNION ALL SELECT '22' UNION ALL SELECT '29' UNION ALL SELECT '31' UNION ALL SELECT '34') r WHERE f.id=%d AND f.type='PD'",factionid,factionid);
    mysql_tquery(g_SQL,query);
    format(query,sizeof(query),"INSERT IGNORE INTO faction_recipes(faction_id,recipe_key,output_item,marijuana_cost,batch_size,cooldown_seconds) SELECT %d,r.key_name,r.output_name,0,5,1 FROM factions f CROSS JOIN (SELECT 'MEDICINE' AS key_name,'Medicine' AS output_name UNION ALL SELECT 'ANTIDEPRESSANT','Antidepressant' UNION ALL SELECT 'BANDAGE','Bandage') r WHERE f.id=%d AND f.type='MD'",factionid,factionid);
    mysql_tquery(g_SQL,query);
    format(query,sizeof(query),"INSERT IGNORE INTO faction_services(faction_id,service_code,service_name,price,enabled) SELECT %d,'import_marijuana','Import Marijuana',0,1 FROM factions WHERE id=%d AND type='MD'",factionid,factionid);
    mysql_tquery(g_SQL,query);
    format(query,sizeof(query),"INSERT IGNORE INTO faction_permissions(faction_id,rank_level,permission_key,allowed) SELECT %d,r.rank_level,p.permission_key,IF(p.permission_key IN ('service.staff','locker.access','locker.duty','locker.uniform','locker.weapon','locker.armor','locker.medical','locker.items','vehicle.access','vehicle.repair','arrest.use'),1,IF(r.rank_level=(SELECT MAX(rx.rank_level) FROM faction_ranks rx WHERE rx.faction_id=r.faction_id),1,0)) FROM faction_ranks r CROSS JOIN (SELECT 'management.access' AS permission_key UNION ALL SELECT 'member.manage' UNION ALL SELECT 'finance.manage' UNION ALL SELECT 'rank.manage' UNION ALL SELECT 'logs.view' UNION ALL SELECT 'logs.clear' UNION ALL SELECT 'service.manage' UNION ALL SELECT 'service.staff' UNION ALL SELECT 'locker.manage' UNION ALL SELECT 'locker.access' UNION ALL SELECT 'locker.duty' UNION ALL SELECT 'locker.uniform' UNION ALL SELECT 'locker.weapon' UNION ALL SELECT 'locker.armor' UNION ALL SELECT 'locker.medical' UNION ALL SELECT 'locker.items' UNION ALL SELECT 'vehicle.manage' UNION ALL SELECT 'vehicle.access' UNION ALL SELECT 'vehicle.repair' UNION ALL SELECT 'arrest.use') p WHERE r.faction_id=%d",factionid,factionid);
    mysql_tquery(g_SQL,query);
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_SyncRankTiers(%d,0)",factionid);
    mysql_tquery(g_SQL,query);
    FactionCore_Log(factionid,pData[playerid][pID],"FACTION_CREATE","Faction baru dibuat");
    Info(playerid,"Faction baru berhasil dibuat dengan ID %d. Lokasi GPS otomatis disimpan.",factionid);
    return 1;
}

CMD:editfaction(playerid,params[])
{
    printf("[FACTION EDIT] command player=%d dbid=%d admin=%d params=%s",playerid,pData[playerid][pID],pData[playerid][pAdmin],params);
    if(pData[playerid][pAdmin]<5) return Error(playerid,"/editfaction memerlukan Admin Level 5 atau lebih tinggi.");
    if(isnull(params))
    {
        return FactionCore_ShowFactionList(playerid);
    }
    new id,type[24],value[128],query[1024];
    if(sscanf(params,"dS()[24]S()[128]",id,type,value)) return Usage(playerid,"/editfaction [id] [name/color/gps/paycheck/management/locker/point/rank]");
    if(id<1) return Error(playerid,"ID faction tidak valid.");
    if(isnull(type)) return FactionCore_ShowEditMenu(playerid,id);
    if(!strcmp(type,"name",true))
    {
        if(!strlen(value)) return Usage(playerid,"/editfaction [id] name [nama]");
        mysql_format(g_SQL,query,sizeof(query),"UPDATE factions SET name='%e' WHERE id=%d AND is_active=1",value,id);
        mysql_tquery(g_SQL,query); FactionCore_Log(id,pData[playerid][pID],"FACTION_NAME",value);
        return Info(playerid,"Nama faction diperbarui.");
    }
    if(!strcmp(type,"gps",true))
    {
        new mode[16],gpsname[48];
        if(sscanf(value,"s[16]S()[48]",mode,gpsname))
            return Usage(playerid,"/editfaction [id] gps [name [nama] / checkpoint]");
        if(!strcmp(mode,"name",true))
        {
            if(isnull(gpsname)) return Usage(playerid,"/editfaction [id] gps name [nama]");
            if(strlen(gpsname)>47) return Error(playerid,"Nama GPS maksimal 47 karakter.");
            return FactionCore_SaveGpsName(playerid,id,gpsname);
        }
        if(!strcmp(mode,"checkpoint",true))
        {
            if(!isnull(gpsname)) return Usage(playerid,"/editfaction [id] gps checkpoint");
            return FactionCore_SaveGpsCheckpoint(playerid,id);
        }
        return Usage(playerid,"/editfaction [id] gps [name [nama] / checkpoint]");
    }
    if(!strcmp(type,"color",true))
    {
        new color;
        if(!FactionCore_ParseColor(value,color))
            return Usage(playerid,"/editfaction [id] color [#RRGGBB / 0xRRGGBB / angka]");
        mysql_format(g_SQL,query,sizeof(query),"UPDATE factions SET color=%d WHERE id=%d AND is_active=1",color,id);
        mysql_tquery(g_SQL,query); FactionCore_Log(id,pData[playerid][pID],"FACTION_COLOR",value);
        return Info(playerid,"Warna faction diperbarui.");
    }
    if(!strcmp(type,"paycheck",true))
    {
        new minutes,amount;
        if(sscanf(value,"dd",minutes,amount)) return Usage(playerid,"/editfaction [id] paycheck [menit] [nominal]");
        if(minutes<1||minutes>1440||amount<0) return Error(playerid,"Interval 1-1440 menit dan nominal tidak boleh negatif.");
        mysql_format(g_SQL,query,sizeof(query),"UPDATE factions SET paycheck_interval=%d,paycheck_amount=%d WHERE id=%d AND is_active=1",minutes,amount,id);
        mysql_tquery(g_SQL,query); FactionCore_Log(id,pData[playerid][pID],"PAYCHECK_EDIT",value);
        return Info(playerid,"Konfigurasi paycheck diperbarui.");
    }
    if(!strcmp(type,"storage",true))
    {
        new slots,kg;
        if(sscanf(value,"dd",slots,kg))
            return Usage(playerid,"/editfaction [id] storage [slot 1-30] [kapasitas kg]");
        if(slots<1||slots>30||kg<1||kg>1000)
            return Error(playerid,"Slot harus 1-30 dan kapasitas 1-1000 kg.");
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE factions SET storage_slots=%d,storage_max=%d WHERE id=%d AND is_active=1",
            slots,kg*1000,id);
        mysql_tquery(g_SQL,query);
        FactionCore_Log(id,pData[playerid][pID],"FACTION_STORAGE",value);
        return Info(playerid,"Kapasitas Item Storage faction diperbarui: %d slot / %d kg.",slots,kg);
    }
    if(!strcmp(type,"management",true)) return FactionCore_SavePoint(playerid,id,"management");
    if(!strcmp(type,"locker",true))
    {
        if(isnull(value)) return FactionCore_ShowLockerEditor(playerid,id);
        new action[20],rank;
        if(sscanf(value,"s[20]D(0)",action,rank)) return Usage(playerid,"/editfaction [id] locker [location / add / skin / weapon]");
        if(!strcmp(action,"add",true)) return FactionCore_AddLockerPoint(playerid,id);
        if(!strcmp(action,"skin",true))
        {
            FC_EditFaction[playerid]=id;
            FC_EditFactionDbId[playerid]=pData[playerid][pID];
            FC_PendingSkinRank[playerid]=0;
            return FactionCore_ShowSkinRankList(playerid,id);
        }
        if(!strcmp(action,"weapon",true)) return FactionEditor_ShowStorageMenu(playerid,id);
        if(isnull(action)||!strcmp(action,"location",true)) return FactionCore_SavePoint(playerid,id,"locker");
        return Usage(playerid,"/editfaction [id] locker [location / add / skin / weapon]");
    }
    if(!strcmp(type,"point",true))
    {
        new subtype[24];
        if(sscanf(value,"s[24]",subtype)) return Usage(playerid,"/editfaction [id] point [service/type]");
        return FactionCore_SavePoint(playerid,id,subtype);
    }
    if(!strcmp(type,"rank",true))
    {
        SetPVarInt(playerid,"FC_EDIT_FACTION",id);
        SetPVarInt(playerid,"FC_RANK_UI",1);
        return FactionCore_ShowRankEditor(playerid);
    }
    return Error(playerid,"Pilihan edit faction tidak dikenal.");
}

CMD:listfaction(playerid,params[])
{
    if(pData[playerid][pAdmin]<2) return PermissionError(playerid);
    new query[192];
    mysql_format(g_SQL,query,sizeof(query),"SELECT id,name FROM factions WHERE is_active=1 ORDER BY id ASC");
    mysql_tquery(g_SQL,query,"FactionCore_OnList","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionCore_OnList(playerid,playerdbid);
public FactionCore_OnList(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||pData[playerid][pAdmin]<2) return 1;
    new rows=cache_num_rows(),list[4096],line[96],name[48];
    if(!rows) return Error(playerid,"Belum ada faction aktif.");
    format(list,sizeof(list),"ID\tNAME\n");
    for(new i;i<rows;i++)
    {
        new id;
        cache_get_value_name_int(i,"id",id);
        cache_get_value_name(i,"name",name,sizeof(name));
        format(line,sizeof(line),"%d\t%s\n",id,name);
        if(strlen(list)+strlen(line)>=sizeof(list)-1) break;
        strcat(list,line,sizeof(list));
    }
    ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_TABLIST_HEADERS,"Faction List",list,"Close","");
    return 1;
}

stock FactionCore_ShowGpsList(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]) return 0;
    FC_GpsCount[playerid]=0;
    FC_GpsPlayerDbId[playerid]=pData[playerid][pID];
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),"SELECT f.id,COALESCE(NULLIF(f.gps_name,''),f.name) AS gps_name FROM factions f INNER JOIN faction_points p ON p.faction_id=f.id AND p.point_type='gps' AND p.point_code=0 WHERE f.is_active=1 ORDER BY f.id ASC LIMIT %d",FC_MAX_GPS);
    mysql_tquery(g_SQL,query,"FactionCore_OnGpsList","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionCore_OnGpsList(playerid,playerdbid);
public FactionCore_OnGpsList(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pID]!=playerdbid||FC_GpsPlayerDbId[playerid]!=playerdbid) return 1;
    new rows=cache_num_rows(),list[4096],line[96],gpsname[48];
    FC_GpsCount[playerid]=0;
    if(!rows) return Error(playerid,"Belum ada lokasi faction yang tersedia di GPS.");
    format(list,sizeof(list),"ID\tFACTION\n");
    for(new i;i<rows&&i<FC_MAX_GPS;i++)
    {
        new id;
        cache_get_value_name_int(i,"id",id);
        cache_get_value_name(i,"gps_name",gpsname,sizeof(gpsname));
        format(line,sizeof(line),"%d\t%s\n",id,gpsname);
        if(strlen(list)+strlen(line)>=sizeof(list)-1) break;
        FC_GpsIds[playerid][FC_GpsCount[playerid]++]=id;
        strcat(list,line,sizeof(list));
    }
    if(!FC_GpsCount[playerid]) return Error(playerid,"Belum ada lokasi faction yang tersedia di GPS.");
    ShowPlayerDialog(playerid,FC_GPS_LIST,DIALOG_STYLE_TABLIST_HEADERS,"Faction GPS",list,"Select","Back");
    return 1;
}

stock FactionCore_SaveGpsName(playerid,factionid,const gpsname[])
{
    FC_GpsEditDbId[playerid]=pData[playerid][pID];
    FC_GpsEditFaction[playerid]=factionid;
    FC_GpsEditMode[playerid]=1;
    format(FC_GpsEditName[playerid],sizeof(FC_GpsEditName[]),"%s",gpsname);
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"SELECT id FROM factions WHERE id=%d AND is_active=1 LIMIT 1",factionid);
    mysql_tquery(g_SQL,query,"FactionCore_OnGpsEditCheck","ddd",playerid,FC_GpsEditDbId[playerid],factionid);
    return 1;
}

stock FactionCore_SaveGpsCheckpoint(playerid,factionid)
{
    FC_GpsEditDbId[playerid]=pData[playerid][pID];
    FC_GpsEditFaction[playerid]=factionid;
    FC_GpsEditMode[playerid]=2;
    GetPlayerPos(playerid,FC_GpsEditX[playerid],FC_GpsEditY[playerid],FC_GpsEditZ[playerid]);
    GetPlayerFacingAngle(playerid,FC_GpsEditA[playerid]);
    FC_GpsEditWorld[playerid]=GetPlayerVirtualWorld(playerid);
    FC_GpsEditInterior[playerid]=GetPlayerInterior(playerid);
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"SELECT id FROM factions WHERE id=%d AND is_active=1 LIMIT 1",factionid);
    mysql_tquery(g_SQL,query,"FactionCore_OnGpsEditCheck","ddd",playerid,FC_GpsEditDbId[playerid],factionid);
    return 1;
}
forward FactionCore_OnGpsEditCheck(playerid,playerdbid,factionid);
public FactionCore_OnGpsEditCheck(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||FC_GpsEditDbId[playerid]!=playerdbid||FC_GpsEditFaction[playerid]!=factionid) return 1;
    if(!cache_num_rows()) return Error(playerid,"Faction tidak ditemukan atau sudah diarsipkan.");
    new query[768];
    if(FC_GpsEditMode[playerid]==1)
    {
        mysql_format(g_SQL,query,sizeof(query),"UPDATE factions SET gps_name='%e' WHERE id=%d AND is_active=1",FC_GpsEditName[playerid],factionid);
        mysql_tquery(g_SQL,query,"FactionCore_OnGpsNameSaved","ddd",playerid,playerdbid,factionid);
    }
    else if(FC_GpsEditMode[playerid]==2)
    {
        mysql_format(g_SQL,query,sizeof(query),"INSERT INTO faction_points (faction_id,point_type,point_code,posx,posy,posz,posa,world,interior,created_at) SELECT %d,'gps',0,%f,%f,%f,%f,%d,%d,NOW() FROM factions WHERE id=%d AND is_active=1 ON DUPLICATE KEY UPDATE posx=VALUES(posx),posy=VALUES(posy),posz=VALUES(posz),posa=VALUES(posa),world=VALUES(world),interior=VALUES(interior)",factionid,FC_GpsEditX[playerid],FC_GpsEditY[playerid],FC_GpsEditZ[playerid],FC_GpsEditA[playerid],FC_GpsEditWorld[playerid],FC_GpsEditInterior[playerid],factionid);
        mysql_tquery(g_SQL,query,"FactionCore_OnGpsPointSaved","ddd",playerid,playerdbid,factionid);
    }
    return 1;
}
forward FactionCore_OnGpsNameSaved(playerid,playerdbid,factionid);
public FactionCore_OnGpsNameSaved(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    FactionCore_Log(factionid,playerdbid,"GPS_NAME_EDIT",FC_GpsEditName[playerid]);
    Info(playerid,"Nama GPS faction ID %d berhasil diperbarui.",factionid);
    FC_GpsEditMode[playerid]=0;
    return 1;
}
forward FactionCore_OnGpsPointSaved(playerid,playerdbid,factionid);
public FactionCore_OnGpsPointSaved(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    FactionCore_Log(factionid,playerdbid,"GPS_CHECKPOINT_EDIT","Lokasi checkpoint GPS faction diperbarui");
    Info(playerid,"Checkpoint GPS faction ID %d berhasil diperbarui.",factionid);
    FC_GpsEditMode[playerid]=0;
    return 1;
}

forward FactionCore_OnGpsTarget(playerid,playerdbid,factionid);
public FactionCore_OnGpsTarget(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pID]!=playerdbid) return 1;
    if(!cache_num_rows()) return Error(playerid,"Lokasi GPS faction tidak ditemukan atau faction sudah diarsipkan.");
    new gpsname[48];
    new Float:x,Float:y,Float:z;
    cache_get_value_name(0,"gps_name",gpsname,sizeof(gpsname));
    cache_get_value_name_float(0,"posx",x);
    cache_get_value_name_float(0,"posy",y);
    cache_get_value_name_float(0,"posz",z);
    DisablePlayerRaceCheckpoint(playerid);
    SetPlayerRaceCheckpoint(playerid,1,x,y,z,0.0,0.0,0.0,3.5);
    Info(playerid,"GPS %s aktif. Lokasi %s telah ditandai.",gpsname,GetLocation(x,y,z));
    return 1;
}

CMD:deletefaction(playerid,params[])
{
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    new id,query[512];
    if(sscanf(params,"d",id)) return Usage(playerid,"/deletefaction [id]");
    mysql_format(g_SQL,query,sizeof(query),"UPDATE factions SET is_active=0,deleted_at=NOW() WHERE id=%d AND is_active=1 AND NOT EXISTS (SELECT 1 FROM players WHERE faction=%d)",id,id);
    mysql_tquery(g_SQL,query,"FactionCore_OnDelete","dd",playerid,id);
    return 1;
}
forward FactionCore_OnDelete(playerid,id);
public FactionCore_OnDelete(playerid,id)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(cache_affected_rows()>0) { FactionCore_Log(id,pData[playerid][pID],"FACTION_ARCHIVE","Faction diarsipkan"); Info(playerid,"Faction ID %d berhasil diarsipkan.",id); }
    else Error(playerid,"Faction tidak ditemukan, nonaktif, atau masih memiliki anggota.");
    return 1;
}

CMD:management(playerid,params[])
{
    #pragma unused params
    if(pData[playerid][pFaction]<1) return Error(playerid,"Kamu tidak tergabung dalam faction.");
    new query[768];
    if(pData[playerid][pAdmin]>=5)
    {
        mysql_format(g_SQL,query,sizeof(query),
            "SELECT name,type FROM factions WHERE id=%d AND is_active=1 LIMIT 1",
            pData[playerid][pFaction]);
        printf("[MANAGEMENT] admin request player=%d dbid=%d faction=%d admin=%d",
            playerid,pData[playerid][pID],pData[playerid][pFaction],pData[playerid][pAdmin]);
        if(!mysql_tquery(g_SQL,query,"FC_OnManageAdmin","dd",playerid,pData[playerid][pID]))
            return Error(playerid,"Query Admin Management gagal dijalankan.");
        return 1;
    }
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT f.id,f.name,f.type,p.posx,p.posy,p.posz,p.world,p.interior FROM factions f JOIN faction_ranks r ON r.faction_id=f.id AND r.rank_level=%d JOIN faction_points p ON p.faction_id=f.id AND p.point_type='management' WHERE f.id=%d AND f.is_active=1 AND Faction_HasPermission(f.id,r.rank_level,'management.access')=1 LIMIT 1",
        pData[playerid][pFactionRank],pData[playerid][pFaction]);
    printf("[MANAGEMENT] member request player=%d dbid=%d faction=%d rank=%d world=%d interior=%d",
        playerid,pData[playerid][pID],pData[playerid][pFaction],pData[playerid][pFactionRank],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid));
    if(!mysql_tquery(g_SQL,query,"FactionCore_OnManage","dd",playerid,pData[playerid][pID]))
        return Error(playerid,"Query Management Locker gagal dijalankan.");
    return 1;
}
forward FC_OnManageAdmin(playerid,dbid);
public FC_OnManageAdmin(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=dbid||pData[playerid][pAdmin]<5) return 1;
    if(mysql_errno(g_SQL))
        return Error(playerid,"Database gagal memuat Admin Management.");
    if(!cache_num_rows())
        return Error(playerid,"Faction aktif untuk akun ini tidak ditemukan.");
    new factiontype[12];
    cache_get_value_name(0,"name",FC_ManageFactionName[playerid],sizeof(FC_ManageFactionName[]));
    cache_get_value_name(0,"type",factiontype,sizeof(factiontype));
    FC_IsGovManage[playerid]=!strcmp(factiontype,"GOV",true);
    printf("[MANAGEMENT] admin menu opened player=%d faction=%d type=%s",
        playerid,pData[playerid][pFaction],factiontype);
    return FactionCore_ShowManagementMenu(playerid);
}
stock FC_ServicePointAddCategory(playerid,const code[],const label[])
{
    new i=FC_ServicePointCount[playerid]++;
    format(FC_ServicePointCodes[playerid][i],32,"%s",code);
    format(FC_ServicePointLabels[playerid][i],40,"%s",label);
    FC_ServicePointAmounts[playerid][i]=0;
    FC_ServicePointEnabled[playerid][i]=0;
    return 1;
}
stock FactionCore_ShowServicePoints(playerid)
{
    if(pData[playerid][pFaction]<1) return Error(playerid,"Kamu bukan anggota faction.");
    FC_ServicePointFaction[playerid]=pData[playerid][pFaction];
    new query[384];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT f.type,Faction_HasPermission(f.id,%d,'service.points.manage') AS allowed,s.service_code,s.point_amount,s.enabled FROM factions f LEFT JOIN faction_service_point_settings s ON s.faction_id=f.id WHERE f.id=%d AND f.is_active=1 ORDER BY s.service_code",
        pData[playerid][pFactionRank],pData[playerid][pFaction]);
    mysql_tquery(g_SQL,query,"FC_OnServicePointsLoaded","dddd",
        playerid,pData[playerid][pID],pData[playerid][pFaction],pData[playerid][pAdmin]);
    return 1;
}
forward FC_OnServicePointsLoaded(playerid,playerdbid,factionid,adminlevel);
public FC_OnServicePointsLoaded(playerid,playerdbid,factionid,adminlevel)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||pData[playerid][pFaction]!=factionid) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows()) return Error(playerid,"Gagal memuat pengaturan Service Points.");
    new allowed,type[12],code[32],amount,enabled;
    cache_get_value_name_int(0,"allowed",allowed);
    cache_get_value_name(0,"type",type,sizeof(type));
    if(adminlevel<5&&!allowed) return PermissionError(playerid);
    FC_ServicePointCount[playerid]=0;
    if(!strcmp(type,"PD",true))
    {
        FC_ServicePointAddCategory(playerid,"impound","Impound (belum terhubung)");
        FC_ServicePointAddCategory(playerid,"arrest","Arrest");
        FC_ServicePointAddCategory(playerid,"faction_service","Faction Service");
    }
    else if(!strcmp(type,"MD",true))
    {
        FC_ServicePointAddCategory(playerid,"revive","Revive");
        FC_ServicePointAddCategory(playerid,"salve","Public Salve (self-service)");
        FC_ServicePointAddCategory(playerid,"faction_service","Faction Service");
    }
    else if(!strcmp(type,"NEWS",true))
    {
        FC_ServicePointAddCategory(playerid,"advertisement","Advertisement");
        FC_ServicePointAddCategory(playerid,"faction_service","Faction Service");
    }
    else if(!strcmp(type,"GOV",true)||!strcmp(type,"RESTO",true))
        FC_ServicePointAddCategory(playerid,"faction_service","Faction Service");
    else return Error(playerid,"Tipe faction belum memiliki kategori Service Points.");
    for(new row;row<cache_num_rows();row++)
    {
        cache_get_value_name(row,"service_code",code,sizeof(code));
        cache_get_value_name_int(row,"point_amount",amount);
        cache_get_value_name_int(row,"enabled",enabled);
        for(new i;i<FC_ServicePointCount[playerid];i++)
        {
            if(!strcmp(code,FC_ServicePointCodes[playerid][i],true))
            {
                FC_ServicePointAmounts[playerid][i]=amount;
                FC_ServicePointEnabled[playerid][i]=enabled;
            }
        }
    }
    new list[1024],line[112];
    format(list,sizeof(list),"SERVICE\tPOINTS\tSTATUS\n");
    for(new i;i<FC_ServicePointCount[playerid];i++)
    {
        format(line,sizeof(line),"%s\t%d\t%s\n",
            FC_ServicePointLabels[playerid][i],FC_ServicePointAmounts[playerid][i],
            FC_ServicePointEnabled[playerid][i]?"ON":"OFF");
        strcat(list,line,sizeof(list));
    }
    return ShowPlayerDialog(playerid,FC_SERVICE_POINTS_MENU,DIALOG_STYLE_TABLIST_HEADERS,
        "Management - Service Points",list,"Edit","Back");
}
forward FC_OnServicePointSaved(playerid,playerdbid,factionid);
public FC_OnServicePointSaved(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        pData[playerid][pFaction]!=factionid) return 1;
    if(mysql_errno(g_SQL)||cache_affected_rows()<1)
        return Error(playerid,"Service Point gagal disimpan. Periksa permission atau database.");
    FactionCore_Log(factionid,playerdbid,"SERVICE_POINT_EDIT",FC_ServicePointCodes[playerid][FC_ServicePointSelected[playerid]]);
    SendClientMessageEx(playerid,COLOR_WHITE,"Reward %s diperbarui: %d point per layanan.",
        FC_ServicePointLabels[playerid][FC_ServicePointSelected[playerid]],
        FC_ServicePointAmounts[playerid][FC_ServicePointSelected[playerid]]);
    return FactionCore_ShowServicePoints(playerid);
}
stock FactionServicePoints_Award(playerid,const service[])
{
    if(playerid<0||playerid>=MAX_PLAYERS||!IsPlayerConnected(playerid)||
        !pData[playerid][IsLoggedIn]||pData[playerid][pFaction]<1||!pData[playerid][pOnDuty]) return 0;
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_AwardServicePoints(%d,%d,'%e')",
        pData[playerid][pFaction],pData[playerid][pID],service);
    return mysql_tquery(g_SQL,query,"FC_OnServicePointsAwarded","ddd",
        playerid,pData[playerid][pID],pData[playerid][pFaction]);
}
forward FC_OnServicePointsAwarded(playerid,playerdbid,factionid);
public FC_OnServicePointsAwarded(playerid,playerdbid,factionid)
{
    if(!cache_num_rows()) return 1;
    new success,awarded,total;
    cache_get_value_name_int(0,"success",success);
    cache_get_value_name_int(0,"awarded",awarded);
    cache_get_value_name_int(0,"total_points",total);
    if(success&&IsPlayerConnected(playerid)&&pData[playerid][pID]==playerdbid&&
        pData[playerid][pFaction]==factionid)
        SendClientMessageEx(playerid,COLOR_WHITE,"Service Points +%d. Total faction points kamu: %d.",awarded,total);
    return 1;
}
stock FactionCore_ShowManagementMenu(playerid)
{
    new title[96];
    format(title,sizeof(title),"Management Locker - %s",FC_ManageFactionName[playerid]);
    if(FC_IsGovManage[playerid]||pData[playerid][pAdmin]>=5)
        return ShowPlayerDialog(playerid,FC_MANAGE,DIALOG_STYLE_LIST,title,
            "Data Player\nPaycheck Configuration\nFaction Rank\nAccess Permission\nFaction Logs\nMoney Management\nPublic Service Prices\nManage Table\nManage Points","Select","Close");
    return ShowPlayerDialog(playerid,FC_MANAGE,DIALOG_STYLE_LIST,title,
        "Data Player\nPaycheck Configuration\nFaction Rank\nAccess Permission\nFaction Logs\nMoney Management\nPublic Service Prices\nManage Table\nManage Points","Select","Close");
}
forward FactionCore_OnManage(playerid,dbid);
public FactionCore_OnManage(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pID]!=dbid) return 1;
    if(mysql_errno(g_SQL))
    {
        printf("[MANAGEMENT] query error player=%d errno=%d",playerid,mysql_errno(g_SQL));
        return Error(playerid,"Database gagal memeriksa Management Locker. Lihat log [MANAGEMENT].");
    }
    if(!cache_num_rows())
    {
        printf("[MANAGEMENT] no management point/permission player=%d faction=%d",playerid,pData[playerid][pFaction]);
        return Error(playerid,"Management Point belum dibuat, atau akses management.access belum diberikan. Pastikan kamu berada di faction yang benar.");
    }
    new Float:x,Float:y,Float:z,world,interior;
    cache_get_value_name_float(0,"posx",x); cache_get_value_name_float(0,"posy",y); cache_get_value_name_float(0,"posz",z);
    cache_get_value_name_int(0,"world",world); cache_get_value_name_int(0,"interior",interior);
    cache_get_value_name(0,"name",FC_ManageFactionName[playerid],sizeof(FC_ManageFactionName[]));
    new factiontype[12]; cache_get_value_name(0,"type",factiontype,sizeof(factiontype));
    FC_IsGovManage[playerid]=!strcmp(factiontype,"GOV",true);
    if(GetPlayerVirtualWorld(playerid)!=world||GetPlayerInterior(playerid)!=interior||!IsPlayerInRangeOfPoint(playerid,3.5,x,y,z))
    {
        printf("[MANAGEMENT] out of range player=%d current_world=%d expected_world=%d current_int=%d expected_int=%d",
            playerid,GetPlayerVirtualWorld(playerid),world,GetPlayerInterior(playerid),interior);
        return Error(playerid,"Kamu harus berada maksimal 3.5 meter dari Management Locker pada world/interior yang sama.");
    }
    printf("[MANAGEMENT] opened player=%d faction=%d type=%s",playerid,pData[playerid][pFaction],factiontype);
    return FactionCore_ShowManagementMenu(playerid);
}


stock FactionCore_IssueBankCard(playerid)
{
    if(pData[playerid][pBankRek]<1) return Error(playerid,"Buat rekening bank terlebih dahulu dengan /newrek.");
    pData[playerid][pBankCardExpiry]=gettime()+2592000;
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"UPDATE players SET bankcard_expiry=%d WHERE reg_id=%d",pData[playerid][pBankCardExpiry],pData[playerid][pID]);
    mysql_tquery(g_SQL,query);
    Info(playerid,"Arch Bank Card aktif selama 1 bulan.");
    InfoTD_MSG(playerid,3500,"~g~ARCH BANK CARD ACTIVE");
    return 1;
}
stock FactionCore_CreateBankAccount(playerid)
{
    if(pData[playerid][pBankRek]>0) return Error(playerid,"Kamu sudah memiliki rekening bank.");
    if(pData[playerid][pMoney]<500) return Error(playerid,"Biaya pembuatan rekening adalah $500.");
    new query[192],rek=RandomEx(111111,999999)+pData[playerid][pID];
    mysql_format(g_SQL,query,sizeof(query),"SELECT brek FROM players WHERE brek='%d' LIMIT 1",rek);
    mysql_tquery(g_SQL,query,"BankRek","dd",playerid,rek);
    GivePlayerMoneyEx(playerid,-500);
    Info(playerid,"Pembuatan rekening diproses. Biaya $500 dibayarkan.");
    return 1;
}

stock FactionCore_OpenBankDialog(playerid)
{
    if(pData[playerid][pBankRek]<1) return Error(playerid,"Kamu belum memiliki rekening bank. Gunakan /newrek.");
    new title[128];
    format(title,sizeof(title),""ORANGE_E"No Rek: "LB_E"%d",pData[playerid][pBankRek]);
    ShowPlayerDialog(playerid,DIALOG_BANK,DIALOG_STYLE_LIST,title,"Deposit Money\nWithdraw Money\nCheck Balance\nTransfer Money\nSign Paycheck\nPay Invoice","Select","Cancel");
    return 1;
}
stock FactionCore_CheckPublicBank(playerid,action)
{
    if(!IsPlayerConnected(playerid)) return 0;
    if(action==0 && GetPVarInt(playerid,"FC_BANK_KEY_CD")>gettime()) return 0;
    if(action==0) SetPVarInt(playerid,"FC_BANK_KEY_CD",gettime()+1);
    new query[512],Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id FROM faction_bank_points WHERE point_type='PUBLIC' AND active=1 AND world=%d AND interior=%d AND POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2)<=12.25 ORDER BY POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2) LIMIT 1",
        GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z,x,y,z);
    mysql_tquery(g_SQL,query,"FactionCore_OnPublicBankNear","ddd",playerid,pData[playerid][pID],action);
    return 1;
}
forward FactionCore_OnPublicBankNear(playerid,playerdbid,action);
public FactionCore_OnPublicBankNear(playerid,playerdbid,action)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(cache_num_rows())
    {
        if(action==2) return FactionCore_IssueBankCard(playerid);
        if(action==3) return FactionCore_CreateBankAccount(playerid);
        return FactionCore_OpenBankDialog(playerid);
    }
    if(action==1) Error(playerid,"Kamu harus berada di point Bank publik.");
    else if(action==2) Error(playerid,"Arch Bank Card hanya dapat dibuat di point Bank.");
    else if(action==3) Error(playerid,"Pembuatan rekening hanya dapat dilakukan di point Bank publik.");
    return 1;
}
stock FactionCore_RequestGovAction(playerid,action,bankid=0)
{
    if(pData[playerid][pFaction]<1)
        return Error(playerid,"Kamu harus menjadi anggota faction GOV.");
    SetPVarInt(playerid,"FC_BANK_ACTION",action);
    SetPVarInt(playerid,"FC_BANK_ID",bankid);
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT f.type,Faction_HasPermission(f.id,%d,'finance.manage') AS allowed FROM factions f WHERE f.id=%d AND f.is_active=1 LIMIT 1",
        pData[playerid][pFactionRank],pData[playerid][pFaction]);
    mysql_tquery(g_SQL,query,"FactionCore_OnGovActionCheck","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionCore_OnGovActionCheck(playerid,playerdbid);
public FactionCore_OnGovActionCheck(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    new type[12],allowed;
    if(!cache_num_rows()) return Error(playerid,"Faction GOV tidak ditemukan.");
    cache_get_value_name(0,"type",type,sizeof(type));
    cache_get_value_name_int(0,"allowed",allowed);
    if(strcmp(type,"GOV",true)) return Error(playerid,"Fitur ini hanya dapat digunakan faction GOV.");
    if(!allowed) return Error(playerid,"Rank kamu tidak memiliki permission finance.manage.");
    new action=GetPVarInt(playerid,"FC_BANK_ACTION"),bankid=GetPVarInt(playerid,"FC_BANK_ID");
    new query[768],Float:x,Float:y,Float:z,Float:a;
    GetPlayerPos(playerid,x,y,z); GetPlayerFacingAngle(playerid,a);
    if(action==1)
    {
        mysql_format(g_SQL,query,sizeof(query),"INSERT INTO faction_bank_points(faction_id,point_type,posx,posy,posz,posa,world,interior,active) SELECT id,'TREASURY',%f,%f,%f,%f,%d,%d,1 FROM factions WHERE type='GOV' AND is_active=1 ORDER BY id LIMIT 1",x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid));
        mysql_tquery(g_SQL,query,"FactionCore_OnBankPointCreated","dd",playerid,playerdbid);
    }
    else if(action==4)
    {
        mysql_format(g_SQL,query,sizeof(query),"INSERT INTO faction_bank_points(faction_id,point_type,posx,posy,posz,posa,world,interior,active) SELECT id,'PUBLIC',%f,%f,%f,%f,%d,%d,1 FROM factions WHERE type='GOV' AND is_active=1 ORDER BY id LIMIT 1",x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid));
        mysql_tquery(g_SQL,query,"FactionCore_OnBankPointCreated","dd",playerid,playerdbid);
    }
    else if(action==2)
    {
        mysql_format(g_SQL,query,sizeof(query),"UPDATE faction_bank_points SET posx=%f,posy=%f,posz=%f,posa=%f,world=%d,interior=%d WHERE id=%d AND point_type='TREASURY' AND faction_id=(SELECT id FROM (SELECT MIN(id) AS id FROM factions WHERE type='GOV' AND is_active=1) q)",x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),bankid);
        mysql_tquery(g_SQL,query,"FactionCore_OnBankPointEdited","ddd",playerid,playerdbid,bankid);
    }
    else if(action==5)
    {
        mysql_format(g_SQL,query,sizeof(query),"UPDATE faction_bank_points SET posx=%f,posy=%f,posz=%f,posa=%f,world=%d,interior=%d WHERE id=%d AND point_type='PUBLIC' AND faction_id=(SELECT id FROM (SELECT MIN(id) AS id FROM factions WHERE type='GOV' AND is_active=1) q)",x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),bankid);
        mysql_tquery(g_SQL,query,"FactionCore_OnBankPointEdited","ddd",playerid,playerdbid,bankid);
    }
    else if(action==3)
    {
        mysql_format(g_SQL,query,sizeof(query),"UPDATE faction_bank_points SET active=0 WHERE id=%d AND point_type='TREASURY' AND faction_id=(SELECT id FROM (SELECT MIN(id) AS id FROM factions WHERE type='GOV' AND is_active=1) q)",bankid);
        mysql_tquery(g_SQL,query,"FactionCore_OnBankPointEdited","ddd",playerid,playerdbid,bankid);
    }
    else if(action==6)
    {
        mysql_format(g_SQL,query,sizeof(query),"UPDATE faction_bank_points SET active=0 WHERE id=%d AND point_type='PUBLIC' AND faction_id=(SELECT id FROM (SELECT MIN(id) AS id FROM factions WHERE type='GOV' AND is_active=1) q)",bankid);
        mysql_tquery(g_SQL,query,"FactionCore_OnBankPointEdited","ddd",playerid,playerdbid,bankid);
    }
    else if(action==7)
    {
        mysql_format(g_SQL,query,sizeof(query),"SELECT bank_balance FROM factions WHERE type='GOV' AND is_active=1 ORDER BY id LIMIT 1");
        mysql_tquery(g_SQL,query,"FactionCore_OnTreasuryBalance","dd",playerid,playerdbid);
    }
    return 1;
}
forward FactionCore_OnBankPointCreated(playerid,playerdbid);
public FactionCore_OnBankPointCreated(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    new id=cache_insert_id();
    if(id<1) return Error(playerid,"Point Bank gagal dibuat.");
    Info(playerid,"Point Bank berhasil dibuat dengan ID %d.",id);
    FactionCore_Log(pData[playerid][pFaction],playerdbid,"BANK_POINT_CREATE","Point Bank dibuat");
    return 1;
}
forward FactionCore_OnBankPointEdited(playerid,playerdbid,bankid);
public FactionCore_OnBankPointEdited(playerid,playerdbid,bankid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(cache_affected_rows()>0) Info(playerid,"Point Bank ID %d berhasil diperbarui.",bankid);
    else Error(playerid,"Point Bank tidak ditemukan atau bukan milik Treasury GOV utama.");
    FactionCore_Log(pData[playerid][pFaction],playerdbid,"BANK_POINT_EDIT","Point Bank diperbarui");
    return 1;
}
forward FactionCore_OnTreasuryBalance(playerid,playerdbid);
public FactionCore_OnTreasuryBalance(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(!cache_num_rows()) return Error(playerid,"Treasury GOV belum tersedia.");
    new balance,message[128];
    cache_get_value_name_int(0,"bank_balance",balance);
    format(message,sizeof(message),"Government Treasury Balance: %s",FormatMoney(balance));
    ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_MSGBOX,"Government Treasury",message,"Close","");
    return 1;
}
CMD:setbank(playerid,params[])
{
    return FactionCore_RequestGovAction(playerid,1);
}
CMD:editbank(playerid,params[])
{
    new id,type[16];
    if(sscanf(params,"ds[16]",id,type)) return Usage(playerid,"/editbank [id] [location/isi]");
    if(!strcmp(type,"location",true)) return FactionCore_RequestGovAction(playerid,2,id);
    if(!strcmp(type,"isi",true)) return FactionCore_RequestGovAction(playerid,7,id);
    return Usage(playerid,"/editbank [id] [location/isi]");
}
CMD:deletebank(playerid,params[])
{
    new id;
    if(sscanf(params,"d",id)) return Usage(playerid,"/deletebank [id]");
    return FactionCore_RequestGovAction(playerid,3,id);
}
CMD:createpbank(playerid,params[])
{
    return FactionCore_RequestGovAction(playerid,4);
}
CMD:editpbank(playerid,params[])
{
    new id,type[16];
    if(sscanf(params,"ds[16]",id,type)) return Usage(playerid,"/editpbank [id] location");
    if(!strcmp(type,"location",true)) return FactionCore_RequestGovAction(playerid,5,id);
    return Usage(playerid,"/editpbank [id] location");
}
CMD:deletepbank(playerid,params[])
{
    new id;
    if(sscanf(params,"d",id)) return Usage(playerid,"/deletepbank [id]");
    return FactionCore_RequestGovAction(playerid,6,id);
}

CMD:finvoice(playerid,params[])
{
    if(pData[playerid][pFaction]<1||!pData[playerid][pOnDuty]) return Error(playerid,"Kamu harus menjadi anggota faction dan sedang On Duty.");
    ShowPlayerDialog(playerid,FC_INV_TARGET,DIALOG_STYLE_INPUT,"Buat Invoice","Masukkan ID atau nama pemain terdekat:","Next","Cancel");
    return 1;
}
CMD:myinvoice(playerid,params[])
{
    return FactionCore_ShowInvoices(playerid);
}
CMD:bankcard(playerid,params[])
{
    #pragma unused params
    if(pData[playerid][pBankRek]<1) return Error(playerid,"Buat rekening bank terlebih dahulu dengan /newrek.");
    return FactionCore_CheckPublicBank(playerid,2);
}

stock FactionCore_ShowInvoices(playerid)
{
    if(pData[playerid][pBankCardExpiry]<=gettime()) return Error(playerid,"Arch Bank Card belum aktif. Gunakan /bankcard.");
    new query[768];
    mysql_format(g_SQL,query,sizeof(query),"SELECT i.id,i.amount,i.service,i.status,i.created_at,f.name AS faction_name,COALESCE(NULLIF(s.username,''),'Public Service System') AS employee FROM faction_invoices i JOIN factions f ON f.id=i.faction_id LEFT JOIN players s ON s.reg_id=i.sender_id WHERE i.receiver_id=%d ORDER BY i.id DESC LIMIT 20",pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"FactionCore_OnInvoiceList","dd",playerid,pData[playerid][pID]); return 1;
}
forward FactionCore_OnInvoiceList(playerid,dbid);
public FactionCore_OnInvoiceList(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Daftar invoice gagal dimuat.");
    FC_InvoiceHistoryCount[playerid]=0;
    new rows=cache_num_rows(),list[4096],line[256],fac[48],employee[32],service[64],stateText[20];
    if(!rows) return Error(playerid,"Belum ada invoice.");
    format(list,sizeof(list),"ID\tFaction\tStatus\tAmount\n");
    for(new i;i<rows&&i<FC_MAX_LIST;i++)
    {
        new id,amount,status;
        cache_get_value_name_int(i,"id",id);
        cache_get_value_name_int(i,"amount",amount);
        cache_get_value_name_int(i,"status",status);
        cache_get_value_name(i,"faction_name",fac,sizeof(fac));
        cache_get_value_name(i,"employee",employee,sizeof(employee));
        cache_get_value_name(i,"service",service,sizeof(service));
        FC_InvoiceHistoryIds[playerid][i]=id;
        if(status==0) format(stateText,sizeof(stateText),"Pending");
        else if(status==1) format(stateText,sizeof(stateText),"Accepted");
        else if(status==2) format(stateText,sizeof(stateText),"Paid");
        else format(stateText,sizeof(stateText),"Cancelled");
        format(line,sizeof(line),"%d\t%s\t%s\t%s\n",id,fac,stateText,FormatMoney(amount));
        strcat(list,line);
        FC_InvoiceHistoryCount[playerid]++;
    }
    return ShowPlayerDialog(playerid,FC_INV_LIST,DIALOG_STYLE_TABLIST_HEADERS,"MyInvoice",list,"Detail","Close");
}

stock FactionCore_ShowPendingInvoices(playerid)
{
    if(pData[playerid][pBankCardExpiry]<=gettime()) return Error(playerid,"Arch Bank Card belum aktif. Gunakan /bankcard.");
    new query[768];
    mysql_format(g_SQL,query,sizeof(query),"SELECT i.id,i.amount,i.service,f.name AS faction_name,COALESCE(NULLIF(s.username,''),'Public Service System') AS employee FROM faction_invoices i JOIN factions f ON f.id=i.faction_id LEFT JOIN players s ON s.reg_id=i.sender_id WHERE i.receiver_id=%d AND i.status=0 ORDER BY i.id ASC LIMIT 20",pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"FactionCore_OnPending","dd",playerid,pData[playerid][pID]); return 1;
}
forward FactionCore_OnPending(playerid,dbid);
public FactionCore_OnPending(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    FC_InvoiceCount[playerid]=cache_num_rows(); if(!FC_InvoiceCount[playerid]) return Error(playerid,"Tidak ada invoice menunggu persetujuan.");
    new list[4096],line[256],fac[48],employee[32],service[64];
    format(list,sizeof(list),"ID\tFaction\tIssuer\tService\tAmount\n");
    for(new i;i<FC_InvoiceCount[playerid]&&i<FC_MAX_LIST;i++)
    {
        new amount;
        cache_get_value_name_int(i,"id",FC_InvoiceIds[playerid][i]); cache_get_value_name_int(i,"amount",amount);
        cache_get_value_name(i,"faction_name",fac,sizeof(fac)); cache_get_value_name(i,"employee",employee,sizeof(employee)); cache_get_value_name(i,"service",service,sizeof(service));
        format(line,sizeof(line),"%d\t%s\t%s\t%s\t%s\n",FC_InvoiceIds[playerid][i],fac,employee,service,FormatMoney(amount)); strcat(list,line);
    }
    ShowPlayerDialog(playerid,FC_INV_ACCEPT,DIALOG_STYLE_TABLIST_HEADERS,"Invoice Masuk",list,"Accept","Close"); return 1;
}

stock FactionCore_ShowPayableInvoices(playerid)
{
    if(pData[playerid][pBankCardExpiry]<=gettime()) return Error(playerid,"Arch Bank Card belum aktif.");
    new query[768];
    mysql_format(g_SQL,query,sizeof(query),"SELECT i.id,i.amount,i.service,f.name AS faction_name,COALESCE(NULLIF(s.username,''),'Public Service System') AS employee FROM faction_invoices i JOIN factions f ON f.id=i.faction_id LEFT JOIN players s ON s.reg_id=i.sender_id WHERE i.receiver_id=%d AND i.status=1 ORDER BY i.id ASC LIMIT 20",pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"FactionCore_OnPayable","dd",playerid,pData[playerid][pID]); return 1;
}
forward FactionCore_OnPayable(playerid,dbid);
public FactionCore_OnPayable(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    FC_InvoiceCount[playerid]=cache_num_rows(); if(!FC_InvoiceCount[playerid]) return Error(playerid,"Tidak ada invoice diterima yang perlu dibayar.");
    new list[4096],line[256],fac[48],employee[32],service[64];
    format(list,sizeof(list),"ID\tFaction\tIssuer\tService\tAmount\n");
    for(new i;i<FC_InvoiceCount[playerid]&&i<FC_MAX_LIST;i++)
    {
        new amount;
        cache_get_value_name_int(i,"id",FC_InvoiceIds[playerid][i]); cache_get_value_name_int(i,"amount",amount);
        cache_get_value_name(i,"faction_name",fac,sizeof(fac)); cache_get_value_name(i,"employee",employee,sizeof(employee)); cache_get_value_name(i,"service",service,sizeof(service));
        format(line,sizeof(line),"%d\t%s\t%s\t%s\t%s\n",FC_InvoiceIds[playerid][i],fac,employee,service,FormatMoney(amount)); strcat(list,line);
    }
    ShowPlayerDialog(playerid,FC_INV_PAY,DIALOG_STYLE_TABLIST_HEADERS,"Bayar Invoice",list,"Pilih","Close"); return 1;
}

forward FactionCore_OnCreateInvoice(playerid,targetid,senderdbid,targetdbid);
public FactionCore_OnCreateInvoice(playerid,targetid,senderdbid,targetdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=senderdbid) return 1;
    if(!cache_num_rows()) return Error(playerid,"Gagal membuat invoice.");
    new ok,reason,id;
    cache_get_value_name_int(0,"success",ok); cache_get_value_name_int(0,"reason",reason); cache_get_value_name_int(0,"invoice_id",id);
    if(!ok)
    {
        if(reason==1) Error(playerid,"Penerima belum mempunyai Arch Bank Card aktif.");
        else if(reason==2) Error(playerid,"Invoice penerima sudah mencapai batas 3 yang belum dibayar.");
        else Error(playerid,"Invoice tidak dapat dibuat.");
        return 1;
    }
    Info(playerid,"Invoice #%d berhasil dikirim kepada %s.",id,ReturnName(targetid)); InfoTD_MSG(playerid,3500,"~g~INVOICE SENT");
    if(IsPlayerConnected(targetid)&&pData[targetid][pID]==targetdbid)
    {
        Info(targetid,"%s mengirim invoice baru. Gunakan /accept invoice.",ReturnName(playerid));
        InfoTD_MSG(targetid,3500,"~y~NEW INVOICE");
        PlayerPlaySound(targetid,6003,0.0,0.0,0.0);
    }
    FactionCore_Log(pData[playerid][pFaction],senderdbid,"INVOICE_CREATE","Invoice baru dibuat"); return 1;
}
forward FactionCore_OnAcceptInvoice(playerid,invoiceid);
public FactionCore_OnAcceptInvoice(playerid,invoiceid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    new accepted; if(cache_num_rows()) cache_get_value_name_int(0,"accepted",accepted);
    if(accepted)
    {
        Info(playerid,"Invoice #%d diterima. Bayar melalui Bank atau ATM.",invoiceid);
        InfoTD_MSG(playerid,3500,"~g~INVOICE ACCEPTED");
        InvoiceUI_Open(playerid,invoiceid);
    }
    else Error(playerid,"Invoice sudah tidak tersedia atau bukan milikmu.");
    return 1;
}
forward FactionCore_OnPayInvoice(playerid,invoiceid);
public FactionCore_OnPayInvoice(playerid,invoiceid)
{
    if(!IsPlayerConnected(playerid)||!cache_num_rows()) return Error(playerid,"Pembayaran invoice gagal.");
    new ok,reason,amount;
    cache_get_value_name_int(0,"success",ok); cache_get_value_name_int(0,"reason",reason); cache_get_value_name_int(0,"amount",amount);
    if(!ok)
    {
        if(reason==1) Error(playerid,"Invoice belum diterima atau sudah dibayar.");
        else if(reason==2) Error(playerid,"Saldo rekening tidak mencukupi.");
        else if(reason==3) Error(playerid,"Arch Bank Card sudah expired.");
        else Error(playerid,"Pembayaran invoice gagal.");
        return 1;
    }
    pData[playerid][pBankMoney]-=amount;
    Info(playerid,"Invoice #%d berhasil dibayar sebesar %s.",invoiceid,FormatMoney(amount));
    InfoTD_MSG(playerid,3500,"~g~INVOICE PAID");
    FactionServices_InvoicePaid(playerid,invoiceid);
    return 1;
}
forward FactionCore_OnPayConfirm(playerid,invoiceid);
public FactionCore_OnPayConfirm(playerid,invoiceid)
{
    if(!IsPlayerConnected(playerid)||!cache_num_rows()) return Error(playerid,"Invoice tidak ditemukan.");
    cache_get_value_name_int(0,"amount",FC_PayAmount[playerid]);
    new msg[128]; format(msg,sizeof(msg),"Bayar invoice #%d sebesar %s?",invoiceid,FormatMoney(FC_PayAmount[playerid]));
    ShowPlayerDialog(playerid,FC_INV_CONFIRM,DIALOG_STYLE_MSGBOX,"Konfirmasi Pembayaran",msg,"Bayar","Batal"); return 1;
}

stock FactionCore_StartInvoice(playerid,targetid)
{
    if(targetid==playerid||!IsPlayerConnected(targetid)||!NearPlayer(playerid,targetid,5.0)) return Error(playerid,"Pemain tidak valid atau berada di luar jangkauan.");
    if(pData[targetid][pBankCardExpiry]<=gettime()) return Error(playerid,"Pemain tersebut belum memiliki Arch Bank Card aktif.");
    FC_Target[playerid]=targetid;
    ShowPlayerDialog(playerid,FC_INV_AMOUNT,DIALOG_STYLE_INPUT,"Invoice - Harga","Masukkan nominal invoice:","Next","Cancel"); return 1;
}

forward FC_OnUniformOptionSaved(playerid,playerdbid,factionid,ranklevel,skinid);
public FC_OnUniformOptionSaved(playerid,playerdbid,factionid,ranklevel,skinid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FC_EditFactionDbId[playerid]!=playerdbid||FC_EditFaction[playerid]!=factionid||
        (pData[playerid][pAdmin]<5&&pData[playerid][pFaction]!=factionid)) return 1;
    if(mysql_errno(g_SQL)||cache_affected_rows()<1)
        return Error(playerid,"Skin uniform gagal ditambahkan. Periksa rank, izin locker.manage, dan database.");
    Info(playerid,"Skin %d berhasil ditambahkan sebagai pilihan rank %d.",skinid,ranklevel);
    return FactionCore_ShowLockerContents(playerid,factionid);
}
forward FactionCore_OnSkinSelected(playerid, skin);
public FactionCore_OnSkinSelected(playerid, skin)
{
    if(!IsPlayerConnected(playerid)||skin<0||skin>311)
        return Error(playerid,"Pilihan skin tidak valid.");

    if(FC_PendingSkinRank[playerid]>0)
    {
        if(FC_EditFactionDbId[playerid]!=pData[playerid][pID]||
            FC_EditFaction[playerid]<1||
            (pData[playerid][pAdmin]<5&&pData[playerid][pFaction]!=FC_EditFaction[playerid]))
            return Error(playerid,"Sesi edit skin rank tidak valid. Buka kembali Faction Configuration.");
        new query[512],factionid=FC_EditFaction[playerid],rank=FC_PendingSkinRank[playerid];
        mysql_format(g_SQL,query,sizeof(query),
            "INSERT IGNORE INTO faction_uniform_options(faction_id,rank_level,skin_id) SELECT %d,%d,%d WHERE (%d>=5 OR Faction_HasPermission(%d,%d,'locker.manage')=1) AND EXISTS(SELECT 1 FROM faction_ranks WHERE faction_id=%d AND rank_level=%d)",
            factionid,rank,skin,pData[playerid][pAdmin],factionid,pData[playerid][pFactionRank],factionid,rank);
        mysql_tquery(g_SQL,query,"FC_OnUniformOptionSaved","ddddd",
            playerid,pData[playerid][pID],factionid,rank,skin);
        FC_PendingSkinRank[playerid]=0;
        return 1;
    }

    if(FC_PendingUniformDbId[playerid]!=pData[playerid][pID]||
        FC_PendingUniformFaction[playerid]!=pData[playerid][pFaction]||
        FC_PendingUniformRank[playerid]!=pData[playerid][pFactionRank])
        return Error(playerid,"Sesi pemilihan uniform sudah kedaluwarsa. Buka kembali locker.");

    new bool:found=false;
    for(new i;i<FC_UniformOptionCount[playerid];i++)
        if(FC_UniformOptions[playerid][i]==skin) found=true;
    if(!found) return Error(playerid,"Skin tersebut tidak tersedia untuk rank kamu.");

    FC_PendingUniformSkin[playerid]=skin;
    new title[64],message[160];
    format(title,sizeof(title),"Uniform - Rank %d",FC_PendingUniformRank[playerid]);
    format(message,sizeof(message),"Rank faction: %d\nSkin terpilih: %d\n\nTerapkan uniform ini?",
        FC_PendingUniformRank[playerid],skin);
    return ShowPlayerDialog(playerid,FC_UNIFORM_CONFIRM,DIALOG_STYLE_MSGBOX,
        title,message,"Pakai","Kembali");
}
forward FC_OnSkinClose(playerid);
public FC_OnSkinClose(playerid)
{
    if(playerid<0||playerid>=MAX_PLAYERS) return 1;
    if(FC_PendingSkinRank[playerid]>0) FC_PendingSkinRank[playerid]=0;
    else
    {
        FC_PendingUniformSkin[playerid]=-1;
        FC_PendingUniformDbId[playerid]=0;
        FC_PendingUniformFaction[playerid]=0;
        FC_PendingUniformRank[playerid]=0;
    }
    return 1;
}

stock FactionCore_ShowRankActions(playerid,rank)
{
    if(rank<1||rank>FC_MAX_RANKS) return Error(playerid,"Rank yang dipilih tidak valid.");
    SetPVarInt(playerid,"FC_RANK_EDIT_LEVEL",rank);
    return ShowPlayerDialog(playerid,FC_RANK_ACTIONS,DIALOG_STYLE_LIST,"Rank Management",
        "Rename Rank\nSet Permission Tier\nManage Tier Permissions\nDelete Rank","Select","Back");
}

stock FactionCore_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==FC_EDIT_FACTION_LIST)
    {
        if(!response) return 1;
        if(pData[playerid][pAdmin]<5||FC_EditFactionDbId[playerid]!=pData[playerid][pID])
            return Error(playerid,"Daftar faction sudah kedaluwarsa.");
        if(listitem<0||listitem>=FC_EditFactionCount[playerid])
            return Error(playerid,"Pilihan faction tidak valid. Buka ulang /editfaction.");
        return FactionCore_ShowEditMenu(playerid,FC_EditFactionIds[playerid][listitem]);
    }
    if(dialogid==FC_EDIT_LOCKER)
    {
        if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
        new id=FC_EditFaction[playerid];
        if(id<1) return Error(playerid,"Faction locker tidak valid.");
        if(!response) return FactionCore_ShowEditMenu(playerid,id);
        if(listitem==0) return FactionCore_AddLockerPoint(playerid,id);
        if(listitem==1) return FactionCore_ShowLockerPoints(playerid,id,1);
        if(listitem==2) return FactionCore_ShowLockerContents(playerid,id);
        if(listitem==3) return FactionCore_ShowLockerPoints(playerid,id,2);
        return 1;
    }
    if(dialogid==FC_SKIN_RANK_LIST)
    {
        new factionid=FC_EditFaction[playerid];
        if(!response) return FactionCore_ShowLockerContents(playerid,factionid);
        if(FC_EditFactionDbId[playerid]!=pData[playerid][pID]||
            factionid<1||(pData[playerid][pAdmin]<5&&pData[playerid][pFaction]!=factionid)||
            listitem<0||listitem>=FC_SkinRankCount[playerid])
            return Error(playerid,"Pilihan rank tidak valid. Buka kembali menu skin faction.");
        FC_PendingSkinRank[playerid]=FC_SkinRankIds[playerid][listitem];
        return FactionCatalog_ShowAllSkins(playerid,1);
    }
    if(dialogid==FC_LOCKER_CONTENTS)
    {
        new id=FC_EditFaction[playerid];
        if(id<1) return Error(playerid,"Faction locker tidak valid.");
        if(pData[playerid][pAdmin]<5&&pData[playerid][pFaction]!=id)
            return Error(playerid,"Locker skin hanya dapat diatur untuk faction sendiri.");
        if(!response)
        {
            if(pData[playerid][pAdmin]>=5) return FactionCore_ShowLockerEditor(playerid,id);
            return FactionCore_ShowConfigMenu(playerid);
        }
        if(listitem==0) return FactionCore_ShowSkinRankList(playerid,id);
        return 1;
    }
    if(dialogid==FC_LOCKER_POINTS)
    {
        new factionid=FC_LockerEditFaction[playerid];
        if(!response) return FactionCore_ShowLockerEditor(playerid,factionid);
        if(pData[playerid][pAdmin]<5||FC_LockerEditPlayerDbId[playerid]!=pData[playerid][pID]||
           factionid<1||listitem<0||listitem>=FC_LockerPointCount[playerid])
            return Error(playerid,"Pilihan lokasi locker tidak valid. Buka kembali menu locker.");
        new pointid=FC_LockerPointIds[playerid][listitem];
        if(FC_LockerEditAction[playerid]==2)
        {
            FC_LockerDeleteId[playerid]=pointid;
            return ShowPlayerDialog(playerid,FC_LOCKER_DELETE,DIALOG_STYLE_MSGBOX,"Hapus Locker",
                "Hapus lokasi locker yang dipilih?\nIsi Item Storage faction tidak ikut dihapus.","Hapus","Batal");
        }
        if(FC_LockerEditAction[playerid]!=1) return Error(playerid,"Aksi lokasi locker tidak valid.");
        new query[512],Float:x,Float:y,Float:z,Float:a;
        GetPlayerPos(playerid,x,y,z);
        GetPlayerFacingAngle(playerid,a);
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_points SET posx=%f,posy=%f,posz=%f,posa=%f,world=%d,interior=%d WHERE id=%d AND faction_id=%d AND point_type='locker'",
            x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),pointid,factionid);
        mysql_tquery(g_SQL,query,"FactionCore_OnLockerPointMoved","dddd",playerid,pData[playerid][pID],factionid,pointid);
        return 1;
    }
    if(dialogid==FC_LOCKER_DELETE)
    {
        new factionid=FC_LockerEditFaction[playerid],pointid=FC_LockerDeleteId[playerid];
        if(!response) return FactionCore_ShowLockerEditor(playerid,factionid);
        if(pData[playerid][pAdmin]<5||FC_LockerEditPlayerDbId[playerid]!=pData[playerid][pID]||factionid<1||pointid<1)
            return Error(playerid,"Permintaan hapus locker tidak valid.");
        new query[256];
        mysql_format(g_SQL,query,sizeof(query),
            "DELETE FROM faction_points WHERE id=%d AND faction_id=%d AND point_type='locker'",
            pointid,factionid);
        mysql_tquery(g_SQL,query,"FC_OnLockerPointDel","dddd",playerid,pData[playerid][pID],factionid,pointid);
        return 1;
    }
    if(dialogid==FC_EDIT_MENU)
    {
        if(!response) return 1;
        new id=FC_EditFaction[playerid];
        if(id<1) return Error(playerid,"Faction edit tidak valid.");
        if(listitem==0) { FC_EditMode[playerid]=1; return ShowPlayerDialog(playerid,FC_EDIT_INPUT,DIALOG_STYLE_INPUT,"Nama Faction","Masukkan nama baru faction (maksimal 47 karakter).","Simpan","Batal"); }
        if(listitem==1) { FC_EditMode[playerid]=2; return ShowPlayerDialog(playerid,FC_EDIT_INPUT,DIALOG_STYLE_INPUT,"Warna Faction","Masukkan #RRGGBB, 0xRRGGBB, ID:<0-35>, atau angka RGB.","Simpan","Batal"); }
        if(listitem==2) { FC_EditMode[playerid]=3; return ShowPlayerDialog(playerid,FC_EDIT_INPUT,DIALOG_STYLE_INPUT,"Nama GPS","Masukkan nama GPS faction.","Simpan","Batal"); }
        if(listitem==3) return FactionCore_SaveGpsCheckpoint(playerid,id);
        if(listitem==4)
        {
            FC_RankReturnSource[playerid]=2;
            SetPVarInt(playerid,"FC_RANK_UI",1);
            SetPVarInt(playerid,"FP_RETURN_RANK",1);
            return FactionCore_ShowRankEditor(playerid);
        }
        if(listitem==5) { FC_EditMode[playerid]=5; return ShowPlayerDialog(playerid,FC_EDIT_INPUT,DIALOG_STYLE_INPUT,"Paycheck Faction","Masukkan format [interval menit] [nominal]. Contoh: 60 500","Simpan","Batal"); }
        if(listitem==6) { FC_EditMode[playerid]=6; return ShowPlayerDialog(playerid,FC_EDIT_INPUT,DIALOG_STYLE_INPUT,"Faction Storage Capacity","Masukkan format [slot 1-30] [kapasitas kg 1-1000]. Contoh: 30 80","Simpan","Batal"); }
        if(listitem==7) return FactionCore_ShowLockerEditor(playerid,id);
        if(listitem==8) return FactionEditor_ShowPointTypes(playerid,id);
        if(listitem==9) return FactionEditor_ShowStorageMenu(playerid,id);
        if(listitem==10) return FE_ShowRecipeMenu(playerid,id);
        if(listitem==11) { FC_EditMode[playerid]=7; return ShowPlayerDialog(playerid,FC_EDIT_INPUT,DIALOG_STYLE_INPUT,"Faction Short Name","Masukkan singkatan unik faction (2-12 karakter: A-Z, 0-9, _ atau -). Contoh: SAPD, SAGS, SAMD.","Simpan","Batal"); }
        return 1;
    }
    if(dialogid==FC_EDIT_INPUT)
    {
        if(!response) return 1;
        new id=FC_EditFaction[playerid],query[768],color;
        if(id<1||isnull(inputtext)) return Error(playerid,"Data edit faction tidak valid.");
        switch(FC_EditMode[playerid])
        {
            case 1:
            {
                if(strlen(inputtext)>47) return Error(playerid,"Nama faction maksimal 47 karakter.");
                mysql_format(g_SQL,query,sizeof(query),"UPDATE factions SET name='%e' WHERE id=%d AND is_active=1",inputtext,id);
            }
            case 2:
            {
                if(!FactionCore_ParseColor(inputtext,color)) return Error(playerid,"Format warna tidak valid. Lihat /listcolor.");
                mysql_format(g_SQL,query,sizeof(query),"UPDATE factions SET color=%d WHERE id=%d AND is_active=1",color,id);
            }
            case 3:
            {
                if(strlen(inputtext)>47) return Error(playerid,"Nama GPS maksimal 47 karakter.");
                return FactionCore_SaveGpsName(playerid,id,inputtext);
            }
            case 4:
            {
                return FactionCore_ShowSkinRankList(playerid,id);
            }
            case 5:
            {
                new minutes,amount;
                if(sscanf(inputtext,"dd",minutes,amount)||minutes<1||minutes>1440||amount<0)
                    return Error(playerid,"Format harus [interval 1-1440 menit] [nominal >= 0].");
                mysql_format(g_SQL,query,sizeof(query),"UPDATE factions SET paycheck_interval=%d,paycheck_amount=%d WHERE id=%d AND is_active=1",minutes,amount,id);
            }
            case 6:
            {
                new slots,kg;
                if(sscanf(inputtext,"dd",slots,kg)||slots<1||slots>30||kg<1||kg>1000)
                    return Error(playerid,"Format harus [slot 1-30] [kapasitas 1-1000 kg].");
                mysql_format(g_SQL,query,sizeof(query),"UPDATE factions SET storage_slots=%d,storage_max=%d WHERE id=%d AND is_active=1",slots,kg*1000,id);
            }
            case 7:
            {
                new len=strlen(inputtext),valid=1;
                if(len<2||len>12) return Error(playerid,"Short Name harus 2 sampai 12 karakter.");
                for(new i;i<len;i++)
                {
                    new ch=inputtext[i];
                    if(!((ch>='A'&&ch<='Z')||(ch>='a'&&ch<='z')||(ch>='0'&&ch<='9')||ch=='_'||ch=='-')) valid=0;
                }
                if(!valid) return Error(playerid,"Short Name hanya boleh huruf, angka, underscore, atau tanda minus.");
                mysql_format(g_SQL,query,sizeof(query),"UPDATE factions SET shortname=UPPER('%e') WHERE id=%d AND is_active=1",inputtext,id);
            }
            default: return 1;
        }
        mysql_tquery(g_SQL,query);
        FactionCore_Log(id,pData[playerid][pID],"FACTION_EDIT",inputtext);
        Info(playerid,"Pengaturan faction berhasil disimpan.");
        return 1;
    }
    if(dialogid==FC_GPS_LIST)
    {
        if(!response) return ShowPlayerDialog(playerid,DIALOG_GPS,DIALOG_STYLE_LIST,"GPS Menu","Disable GPS\nPublic GPS\nFaction GPS\nPersonal GPS\nNearest GPS\nCity Hall\nDriving School\nBank Central\nValet Apartement\nJobs Location\nCmd Job","Select","Close");
        if(listitem<0||listitem>=FC_GpsCount[playerid]||FC_GpsPlayerDbId[playerid]!=pData[playerid][pID])
            return Error(playerid,"Pilihan GPS faction tidak valid. Buka kembali daftar GPS.");
        new factionid=FC_GpsIds[playerid][listitem],query[512];
        mysql_format(g_SQL,query,sizeof(query),"SELECT COALESCE(NULLIF(f.gps_name,''),f.name) AS gps_name,p.posx,p.posy,p.posz FROM factions f INNER JOIN faction_points p ON p.faction_id=f.id AND p.point_type='gps' AND p.point_code=0 WHERE f.id=%d AND f.is_active=1 LIMIT 1",factionid);
        mysql_tquery(g_SQL,query,"FactionCore_OnGpsTarget","ddd",playerid,pData[playerid][pID],factionid);
        return 1;
    }
    if(dialogid==FC_LOCKER)
    {
        if(!response) return 1;
        if(listitem<0||listitem>=FC_LockerMenuCount[playerid])
            return Error(playerid,"Kategori locker tidak valid. Buka kembali /locker.");
        switch(FC_LockerMenuAction[playerid][listitem])
        {
            case FC_LACT_DUTY: return FC_RequestLockerPerm(playerid,"locker.duty",FC_LACT_DUTY);
            case FC_LACT_UNIFORM: return FC_RequestLockerPerm(playerid,"locker.uniform",FC_LACT_UNIFORM);
            case FC_LACT_WEAPON: return FC_RequestLockerPerm(playerid,"locker.weapon",FC_LACT_WEAPON);
            case FC_LACT_ARMOR: return FC_RequestLockerPerm(playerid,"locker.armor",FC_LACT_ARMOR);
            case FC_LACT_MEDICAL: return FC_RequestLockerPerm(playerid,"locker.medical",FC_LACT_MEDICAL);
            case FC_LACT_ITEMS: return FC_RequestLockerPerm(playerid,"locker.items",FC_LACT_ITEMS);
        }
        return 1;
    }
    if(dialogid==FC_UNIFORM_CONFIRM)
    {
        if(!response)
        {
            FC_PendingUniformSkin[playerid]=0;
            FC_PendingUniformDbId[playerid]=0;
            FC_PendingUniformFaction[playerid]=0;
            FC_PendingUniformRank[playerid]=0;
            return FactionCore_ShowLockerMenu(playerid);
        }
        if(FC_PendingUniformSkin[playerid]<0||FC_PendingUniformSkin[playerid]>311||
            FC_PendingUniformDbId[playerid]!=pData[playerid][pID]||
            FC_PendingUniformFaction[playerid]!=pData[playerid][pFaction]||
            FC_PendingUniformRank[playerid]!=pData[playerid][pFactionRank])
        {
            FC_PendingUniformSkin[playerid]=0;
            FC_PendingUniformDbId[playerid]=0;
            FC_PendingUniformFaction[playerid]=0;
            FC_PendingUniformRank[playerid]=0;
            return Error(playerid,"Sesi konfirmasi uniform berubah. Buka kembali Faction Locker.");
        }
        new bool:allowed=false;
        for(new i;i<FC_UniformOptionCount[playerid];i++)
            if(FC_UniformOptions[playerid][i]==FC_PendingUniformSkin[playerid]) allowed=true;
        if(!allowed)
            return Error(playerid,"Skin ini tidak lagi tersedia untuk rank kamu.");

        new skin=FC_PendingUniformSkin[playerid],detail[32];
        pData[playerid][pFacSkin]=skin;
        if(pData[playerid][pOnDuty]) SetPlayerSkin(playerid,skin);
        UpdatePlayerData(playerid);
        format(detail,sizeof(detail),"Rank %d Skin %d",FC_PendingUniformRank[playerid],skin);
        FactionCore_Log(pData[playerid][pFaction],pData[playerid][pID],"UNIFORM_SET",detail);
        Info(playerid,"Uniform rank berhasil diterapkan.");
        FC_PendingUniformSkin[playerid]=0;
        FC_PendingUniformDbId[playerid]=0;
        FC_PendingUniformFaction[playerid]=0;
        FC_PendingUniformRank[playerid]=0;
        return 1;
    }
    if(dialogid==FC_UNIFORM)
    {
        if(!response) return 1;
        new skin=strval(inputtext);
        if(skin<0||skin>311) return Error(playerid,"Skin ID harus 0 sampai 311.");
        pData[playerid][pFacSkin]=skin;
        if(pData[playerid][pOnDuty]) SetPlayerSkin(playerid,skin);
        UpdatePlayerData(playerid);
        FactionCore_Log(pData[playerid][pFaction],pData[playerid][pID],"UNIFORM_SET",inputtext);
        Info(playerid,"Faction Uniform berhasil disimpan.");
        return 1;
    }
    if(dialogid==FC_INVITE_LIST)
    {
        if(!response) return 1;
        if(listitem<0||listitem>=FC_InviteCount[playerid]||listitem>=FC_MAX_LIST)
            return Error(playerid,"Pilihan pemain tidak valid.");
        return FactionCore_SendInvite(playerid,FC_InviteTargets[playerid][listitem]);
    }
    if(dialogid==FC_MONEY_MENU)
    {
        if(!response) return 1;
        if(listitem==1 || listitem==2)
        {
            FC_BankDirection[playerid]=(listitem==1)?1:2;
            ShowPlayerDialog(playerid,FC_MONEY_AMOUNT,DIALOG_STYLE_INPUT,
                (FC_BankDirection[playerid]==1)?"Faction Deposit":"Faction Withdraw",
                "Masukkan jumlah uang cash:", "Confirm","Cancel");
        }
        return 1;
    }
    if(dialogid==FC_MONEY_AMOUNT)
    {
        if(!response) return 1;
        new amount=strval(inputtext),query[256];
        if(amount<1) return Error(playerid,"Jumlah harus lebih dari 0.");
        mysql_format(g_SQL,query,sizeof(query),"CALL Faction_BankTransfer(%d,%d,%d,%d)",
            FC_BankFaction[playerid],pData[playerid][pID],amount,FC_BankDirection[playerid]);
        mysql_tquery(g_SQL,query,"FC_OnBankTransfer","dddd",playerid,pData[playerid][pID],amount,FC_BankDirection[playerid]);
        return 1;
    }
    if(dialogid==FC_GOV_PRICES)
    {
        if(!response) return FactionCore_ShowManagementMenu(playerid);
        if(listitem<0||listitem>=FC_ServiceCount[playerid]||listitem>=FC_MAX_LIST) return Error(playerid,"Layanan tidak valid.");
        FC_ServiceSelected[playerid]=FC_ServiceIds[playerid][listitem];
        FC_ServiceSelectedPrice[playerid]=FC_ServicePrices[playerid][listitem];
        ShowPlayerDialog(playerid,FC_GOV_PRICE_EDIT,DIALOG_STYLE_INPUT,"Harga Layanan Publik","Masukkan harga baru:","Save","Cancel");
        return 1;
    }
    if(dialogid==FC_GOV_PRICE_EDIT)
    {
        if(!response) return FactionCore_ShowGovPrices(playerid);
        if(isnull(inputtext)||!IsNumeric(inputtext))
            return Error(playerid,"Masukkan harga berupa angka tanpa tanda atau huruf.");
        new price=strval(inputtext),query[512];
        if(price<0||price>2000000000) return Error(playerid,"Harga harus antara 0 sampai 2.000.000.000.");
        if(price==FC_ServiceSelectedPrice[playerid])
        {
            Info(playerid,"Harga tidak berubah.");
            return FactionCore_ShowGovPrices(playerid);
        }
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_services s SET price=%d WHERE s.id=%d AND s.faction_id=%d AND s.enabled=1 AND (%d>=5 OR Faction_HasPermission(s.faction_id,%d,'service.manage')=1)",
            price,FC_ServiceSelected[playerid],FC_ServiceFactionId[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
        if(!mysql_tquery(g_SQL,query,"FC_OnGovPriceSaved","dd",playerid,pData[playerid][pID]))
            return Error(playerid,"Query harga layanan gagal dijalankan.");
        return 1;
    }
    if(dialogid==FC_INV_TARGET)
    {
        if(!response) return 1;
        new targetid; if(sscanf(inputtext,"u",targetid)) return Error(playerid,"Masukkan ID atau nama pemain yang valid.");
        return FactionCore_StartInvoice(playerid,targetid);
    }
    if(dialogid==FC_INV_AMOUNT)
    {
        if(!response) return 1;
        FC_Amount[playerid]=strval(inputtext); if(FC_Amount[playerid]<1) return Error(playerid,"Nominal invoice harus lebih dari 0.");
        ShowPlayerDialog(playerid,FC_INV_SERVICE,DIALOG_STYLE_INPUT,"Invoice - Layanan","Masukkan nama layanan:","Send","Cancel"); return 1;
    }
    if(dialogid==FC_INV_SERVICE)
    {
        if(!response) return 1;
        if(!strlen(inputtext)||strlen(inputtext)>60) return Error(playerid,"Nama layanan wajib diisi, maksimal 60 karakter.");
        format(FC_Service[playerid],64,"%s",inputtext);
        new query[1024],targetid=FC_Target[playerid];
        mysql_format(g_SQL,query,sizeof(query),"CALL Faction_CreateInvoice(%d,%d,%d,%d,'%e')",pData[playerid][pID],pData[targetid][pID],pData[playerid][pFaction],FC_Amount[playerid],FC_Service[playerid]);
        mysql_tquery(g_SQL,query,"FactionCore_OnCreateInvoice","dddd",playerid,targetid,pData[playerid][pID],pData[targetid][pID]); return 1;
    }
    if(dialogid==FC_INV_LIST)
    {
        if(!response) return 1;
        if(listitem<0||listitem>=FC_InvoiceHistoryCount[playerid]||listitem>=FC_MAX_LIST)
            return Error(playerid,"Pilihan invoice tidak valid.");
        return InvoiceUI_Open(playerid,FC_InvoiceHistoryIds[playerid][listitem]);
    }
    if(dialogid==FC_INV_ACCEPT)
    {
        if(!response) return 1;
        if(listitem<0||listitem>=FC_InvoiceCount[playerid]||listitem>=FC_MAX_LIST)
            return Error(playerid,"Pilihan invoice tidak valid.");
        return InvoiceUI_Open(playerid,FC_InvoiceIds[playerid][listitem]);
    }
    if(dialogid==FC_INV_PAY)
    {
        if(!response) return 1;
        if(listitem<0||listitem>=FC_InvoiceCount[playerid]||listitem>=FC_MAX_LIST)
            return Error(playerid,"Pilihan invoice tidak valid.");
        return InvoiceUI_Open(playerid,FC_InvoiceIds[playerid][listitem]);
    }
    if(dialogid==FC_INV_CONFIRM)
    {
        if(!response) return 1;
        new query[256]; mysql_format(g_SQL,query,sizeof(query),"CALL Faction_PayInvoice(%d,%d)",pData[playerid][pID],FC_PayId[playerid]);
        mysql_tquery(g_SQL,query,"FactionCore_OnPayInvoice","dd",playerid,FC_PayId[playerid]); return 1;
    }
    if(dialogid==FC_LOG_CATEGORIES)
    {
        if(!response) return FactionCore_ShowManagementMenu(playerid);
        if(listitem<0||listitem>7) return Error(playerid,"Kategori log tidak valid.");
        FC_LogCategory[playerid]=listitem;
        return FactionCore_ShowLogActions(playerid,listitem);
    }
    if(dialogid==FC_LOG_ACTIONS)
    {
        if(!response) return FactionCore_ShowLogs(playerid);
        if(listitem==0) return FactionCore_LoadLogs(playerid,FC_LogCategory[playerid]);
        if(listitem==1) return FactionCore_RequestLogClear(playerid,FC_LogCategory[playerid],0);
        return Error(playerid,"Pilihan Faction Logs tidak valid.");
    }
    if(dialogid==FC_LOG_CLEAR_CONFIRM)
    {
        if(!response) return FactionCore_ShowLogActions(playerid,FC_LogCategory[playerid]);
        return FactionCore_RequestLogClear(playerid,FC_LogCategory[playerid],1);
    }
    if(dialogid==FC_LOG_ENTRIES)
    {
        if(!response) return FactionCore_ShowLogActions(playerid,FC_LogCategory[playerid]);
        if(!FC_LogCount[playerid]) return FactionCore_ShowLogActions(playerid,FC_LogCategory[playerid]);
        if(listitem<0||listitem>=FC_LogCount[playerid]||listitem>=FC_MAX_LOGS)
            return Error(playerid,"Log yang dipilih tidak valid.");
        new detail[512];
        format(detail,sizeof(detail),"Player: %s (ID %d)\nAction: %s\nDetail: %s\nTime: %s",
            FC_LogActorName[playerid][listitem],FC_LogActor[playerid][listitem],
            FC_LogAction[playerid][listitem],FC_LogDetail[playerid][listitem],
            FC_LogTime[playerid][listitem]);
        return ShowPlayerDialog(playerid,FC_LOG_DETAIL,DIALOG_STYLE_MSGBOX,
            "Faction Log Detail",detail,"Back","Close");
    }
    if(dialogid==FC_LOG_DETAIL)
    {
        if(!response) return FactionCore_ShowManagementMenu(playerid);
        return FactionCore_LoadLogs(playerid,FC_LogCategory[playerid]);
    }
    if(dialogid==FC_MANAGE)
    {
        if(!response) return 1;
        if(listitem==0)
        {
            new query[256];
            mysql_format(g_SQL,query,sizeof(query),
                "SELECT Faction_HasPermission(%d,%d,'member.manage') AS member_allowed,Faction_HasPermission(%d,%d,'rank.manage') AS rank_allowed",
                pData[playerid][pFaction],pData[playerid][pFactionRank],
                pData[playerid][pFaction],pData[playerid][pFactionRank]);
            if(!mysql_tquery(g_SQL,query,"FC_OnMemberManageAccess","dd",playerid,pData[playerid][pID]))
                return Error(playerid,"Query akses Data Player gagal dijalankan.");
        }
        else if(listitem==1)
        {
            new query[256]; mysql_format(g_SQL,query,sizeof(query),"SELECT paycheck_interval,paycheck_amount FROM factions WHERE id=%d",pData[playerid][pFaction]);
            mysql_tquery(g_SQL,query,"FactionCore_OnPaycheck","d",playerid);
        }
        else if(listitem==2)
        {
            FC_RankReturnSource[playerid]=1;
            SetPVarInt(playerid,"FC_RANK_UI",1);
            SetPVarInt(playerid,"FC_EDIT_FACTION",pData[playerid][pFaction]);
            return FactionCore_ShowRankEditor(playerid);
        }
        else if(listitem==3) FactionCore_ShowAccess(playerid);
        else if(listitem==4) FactionCore_ShowLogs(playerid);
        else if(listitem==5) FactionCore_ShowMoneyMenu(playerid);
        else if(listitem==6) FactionCore_ShowGovPrices(playerid);
        else if(listitem==7)
        {
            FactionEditor_SetPermission(playerid,"table.manage");
            return FE_ShowManageTable(playerid);
        }
        else if(listitem==8) return FactionCore_ShowServicePoints(playerid);
        return 1;
    }
    if(dialogid==FC_SERVICE_POINTS_MENU)
    {
        if(!response) return FactionCore_ShowManagementMenu(playerid);
        if(pData[playerid][pFaction]!=FC_ServicePointFaction[playerid]||
            listitem<0||listitem>=FC_ServicePointCount[playerid])
            return Error(playerid,"Sesi Service Points sudah berubah.");
        FC_ServicePointSelected[playerid]=listitem;
        new prompt[192];
        format(prompt,sizeof(prompt),"Layanan: %s\nPoint saat ini: %d\n\nMasukkan reward point (0-100000). Isi 0 untuk menonaktifkan reward.",
            FC_ServicePointLabels[playerid][listitem],FC_ServicePointAmounts[playerid][listitem]);
        return ShowPlayerDialog(playerid,FC_SERVICE_POINTS_EDIT,DIALOG_STYLE_INPUT,
            "Edit Service Point",prompt,"Save","Back");
    }
    if(dialogid==FC_SERVICE_POINTS_EDIT)
    {
        if(!response) return FactionCore_ShowServicePoints(playerid);
        if(!IsNumeric(inputtext)) return Error(playerid,"Jumlah point harus berupa angka.");
        new points=strval(inputtext),query[512];
        if(points<0||points>100000) return Error(playerid,"Reward point harus 0 sampai 100000.");
        if(pData[playerid][pFaction]!=FC_ServicePointFaction[playerid]||
            FC_ServicePointSelected[playerid]<0||
            FC_ServicePointSelected[playerid]>=FC_ServicePointCount[playerid])
            return Error(playerid,"Sesi Service Points sudah berubah.");
        new enabled=(points>0);
        if(points==FC_ServicePointAmounts[playerid][FC_ServicePointSelected[playerid]]&&
            enabled==FC_ServicePointEnabled[playerid][FC_ServicePointSelected[playerid]])
            return FactionCore_ShowServicePoints(playerid);
        FC_ServicePointAmounts[playerid][FC_ServicePointSelected[playerid]]=points;
        FC_ServicePointEnabled[playerid][FC_ServicePointSelected[playerid]]=enabled;
        mysql_format(g_SQL,query,sizeof(query),
            "INSERT INTO faction_service_point_settings(faction_id,service_code,point_amount,enabled,updated_at) SELECT f.id,'%e',%d,%d,NOW() FROM factions f WHERE f.id=%d AND f.is_active=1 AND (%d>=5 OR Faction_HasPermission(f.id,%d,'service.points.manage')=1) ON DUPLICATE KEY UPDATE point_amount=VALUES(point_amount),enabled=VALUES(enabled),updated_at=NOW()",
            FC_ServicePointCodes[playerid][FC_ServicePointSelected[playerid]],points,enabled,
            FC_ServicePointFaction[playerid],pData[playerid][pAdmin],
            pData[playerid][pFactionRank]);
        mysql_tquery(g_SQL,query,"FC_OnServicePointSaved","ddd",
            playerid,pData[playerid][pID],FC_ServicePointFaction[playerid]);
        return 1;
    }
    if(dialogid==FC_CONFIG_MENU)
    {
        if(!response)
        {
            if(GetPVarInt(playerid,"FC_CONFIG_RETURN_MANAGE"))
            {
                DeletePVar(playerid,"FC_CONFIG_RETURN_MANAGE");
                return FactionCore_ShowManagementMenu(playerid);
            }
            return 1;
        }
        if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
            pData[playerid][pID]!=FC_ConfigMenuDbId[playerid]||
            pData[playerid][pFaction]!=FC_ConfigMenuFaction[playerid]||
            pData[playerid][pFactionRank]!=FC_ConfigMenuRank[playerid]||
            listitem<0||listitem>=FC_ConfigMenuCount[playerid])
            return Error(playerid,"Sesi Faction Configuration sudah berubah. Jalankan /fconfig kembali.");
        return FC_RequestConfigAccess(playerid,FC_ConfigMenuActions[playerid][listitem]);
    }
    if(dialogid==FC_MEMBERS)
    {
        if(!response) return FactionCore_ShowManagementMenu(playerid);
        if(listitem<0||listitem>=FC_MemberCount[playerid]||listitem>=FC_MAX_MEMBERS) return Error(playerid,"Anggota tidak valid.");
        FC_MemberTarget[playerid]=FC_MemberIds[playerid][listitem];
        return FactionCore_ShowMemberCard(playerid,FC_MemberTarget[playerid]);
    }
    if(dialogid==FC_MEMBER_CARD)
    {
        if(!response) return FactionCore_ShowMembers(playerid);
        return FactionCore_ShowMemberActions(playerid);
    }
    if(dialogid==FC_MEMBER_ACTION)
    {
        if(!response) return FactionCore_ShowMemberCard(playerid,FC_MemberTarget[playerid]);
        if(listitem<0||listitem>=FC_MemberActionCount[playerid])
            return Error(playerid,"Pilihan pengelolaan anggota tidak valid.");
        switch(FC_MemberActionIds[playerid][listitem])
        {
            case 0:
                return ShowPlayerDialog(playerid,FC_MEMBER_RANK,DIALOG_STYLE_INPUT,
                    "Manage Member Rank","Masukkan level rank yang akan diberikan:","Save","Back");
            case 1:
            {
                new query[256];
                mysql_format(g_SQL,query,sizeof(query),
                    "UPDATE players SET duty=0,dutytime=0,faction_duty_minutes=0 WHERE reg_id=%d AND faction=%d",
                    FC_MemberTarget[playerid],pData[playerid][pFaction]);
                if(!mysql_tquery(g_SQL,query))
                    return Error(playerid,"Gagal memasukkan query reset member ke database.");
                foreach(new i:Player)
                {
                    if(pData[i][pID]!=FC_MemberTarget[playerid]) continue;
                    FactionCore_StopDuty(i,false);
                    pData[i][pOnDutyTime]=0;
                    pData[i][pFactionDutyMinutes]=0;
                    UpdatePlayerData(i);
                    Info(i,"Duty duration dan faction points kamu telah direset oleh Management.");
                }
                FactionCore_Log(pData[playerid][pFaction],pData[playerid][pID],"MEMBER_RESET","Duty time dan point direset");
                Info(playerid,"Duty duration dan faction points anggota berhasil direset.");
                return FactionCore_ShowMemberCard(playerid,FC_MemberTarget[playerid]);
            }
            case 2:
            {
                new query[256];
                mysql_format(g_SQL,query,sizeof(query),
                    "UPDATE players SET faction=0,factionrank=0,factionlead=0,duty=0,dutytime=0,faction_duty_minutes=0 WHERE reg_id=%d AND faction=%d",
                    FC_MemberTarget[playerid],pData[playerid][pFaction]);
                if(!mysql_tquery(g_SQL,query))
                    return Error(playerid,"Gagal memasukkan query uninvite ke database.");
                mysql_format(g_SQL,query,sizeof(query),
                    "DELETE FROM faction_permission_presence WHERE player_id=%d",FC_MemberTarget[playerid]);
                mysql_tquery(g_SQL,query);
                foreach(new i:Player)
                {
                    if(pData[i][pID]!=FC_MemberTarget[playerid]) continue;
                    FactionCore_StopDuty(i,false);
                    pData[i][pFaction]=0; pData[i][pFactionRank]=0; pData[i][pFactionLead]=0;
                    pData[i][pFactionType][0]=EOS;
                    pData[i][pOnDutyTime]=0; pData[i][pFactionDutyMinutes]=0;
                    SetPlayerColor(i,COLOR_WHITE);
                    Info(i,"Keanggotaan faction kamu telah dicabut.");
                }
                FactionCore_Log(pData[playerid][pFaction],pData[playerid][pID],"MEMBER_UNINVITE","Anggota dikeluarkan");
                Info(playerid,"Anggota telah dikeluarkan dari faction.");
                return FactionCore_ShowMembers(playerid);
            }
        }
        return 1;
    }
    if(dialogid==FC_MEMBER_RANK)
    {
        if(!response) return FactionCore_ShowMemberActions(playerid);
        new rank=strval(inputtext),query[768],factionid=pData[playerid][pFaction];
        if(!IsNumeric(inputtext)||rank<1||rank>20)
            return Error(playerid,"Rank tidak valid (1-20).");
        if(factionid<1||FC_MemberTarget[playerid]<1||FC_MemberTarget[playerid]==pData[playerid][pID])
            return Error(playerid,"Target atau faction untuk perubahan rank tidak valid.");

        // A non-admin manager may only assign a rank below their own rank.
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE players AS target JOIN faction_ranks AS r ON r.faction_id=%d AND r.rank_level=%d SET target.factionrank=%d WHERE target.reg_id=%d AND target.faction=%d AND (%d>=5 OR (r.rank_level<%d AND Faction_HasPermission(%d,%d,'rank.manage')=1))",
            factionid,rank,rank,FC_MemberTarget[playerid],factionid,pData[playerid][pAdmin],
            pData[playerid][pFactionRank],factionid,pData[playerid][pFactionRank]);
        if(!mysql_tquery(g_SQL,query,"FC_OnMemberRankSaved","ddddd",
            playerid,pData[playerid][pID],FC_MemberTarget[playerid],factionid,rank))
            return Error(playerid,"Query perubahan rank anggota gagal dimasukkan ke database.");
        return 1;
    }

    if(dialogid==FC_RANK_LIST)
    {
        if(!response)
        {
            new factionid=GetPVarInt(playerid,"FC_EDIT_FACTION");
            DeletePVar(playerid,"FC_RANK_UI");
            DeletePVar(playerid,"FC_RANK_EDIT_LEVEL");
            DeletePVar(playerid,"FC_RANK_NEW_LEVEL");
            DeletePVar(playerid,"FP_RETURN_RANK");
            DeletePVar(playerid,"FP_ASSIGN_TARGET_MODE");
            DeletePVar(playerid,"FP_ASSIGN_TARGET_RANK");
            new returnSource=FC_RankReturnSource[playerid];
            FC_RankReturnSource[playerid]=0;
            if(returnSource==2 && pData[playerid][pAdmin]>=5 && factionid>0)
                return FactionCore_ShowEditMenu(playerid,factionid);
            if(returnSource==3)
                return FactionCore_ShowConfigMenu(playerid);
            if(returnSource==1)
                return FactionCore_ShowManagementMenu(playerid);
            if(pData[playerid][pAdmin]>=5 && factionid>0)
                return FactionCore_ShowEditMenu(playerid,factionid);
            DeletePVar(playerid,"FC_EDIT_FACTION");
            return 1;
        }
        if(listitem<0||listitem>FC_RankCount[playerid]+1) return Error(playerid,"Pilihan rank tidak valid.");
        if(GetPVarInt(playerid,"FC_EDIT_FACTION")<1) SetPVarInt(playerid,"FC_EDIT_FACTION",pData[playerid][pFaction]);
        if(listitem==FC_RankCount[playerid])
        {
            SetPVarInt(playerid,"FP_RETURN_RANK",1);
            DeletePVar(playerid,"FP_ASSIGN_TARGET_MODE");
            return FactionPerm_ShowTiersForFaction(playerid,GetPVarInt(playerid,"FC_EDIT_FACTION"));
        }
        if(listitem==FC_RankCount[playerid]+1)
        {
            SetPVarInt(playerid,"FC_RANK_EDIT_LEVEL",0);
            return ShowPlayerDialog(playerid,FC_RANK_EDIT,DIALOG_STYLE_INPUT,"Tambah Rank","Masukkan level dan nama rank. Contoh: 7 Commissioner","Save","Cancel");
        }
        return FactionCore_ShowRankActions(playerid,FC_RankLevels[playerid][listitem]);
    }
    if(dialogid==FC_RANK_ACTIONS)
    {
        if(!response) return FactionCore_ShowRankEditor(playerid);
        new rank=GetPVarInt(playerid,"FC_RANK_EDIT_LEVEL"),factionid=GetPVarInt(playerid,"FC_EDIT_FACTION");
        if(rank<1||rank>20||factionid<1) return Error(playerid,"Rank yang dipilih tidak valid.");
        if(listitem==0)
        {
            new prompt[128];
            format(prompt,sizeof(prompt),"Masukkan nama baru untuk rank level %d:",rank);
            return ShowPlayerDialog(playerid,FC_RANK_EDIT,DIALOG_STYLE_INPUT,"Rename Rank",prompt,"Save","Cancel");
        }
        if(listitem==1)
        {
            SetPVarInt(playerid,"FP_RETURN_RANK",1);
            SetPVarInt(playerid,"FP_ASSIGN_TARGET_MODE",1);
            SetPVarInt(playerid,"FP_ASSIGN_TARGET_RANK",rank);
            return FactionPerm_ShowTiersForFaction(playerid,factionid);
        }
        if(listitem==2)
        {
            SetPVarInt(playerid,"FP_RETURN_RANK_ACTION",1);
            SetPVarInt(playerid,"FP_RETURN_RANK_ACTION_LEVEL",rank);
            return FactionPerm_ShowRankPermissions(playerid,factionid,rank);
        }
        if(listitem==3)
        {
            new prompt[192];
            format(prompt,sizeof(prompt),"Hapus rank level %d? Rank hanya bisa dihapus jika tidak sedang dimiliki pemain.",rank);
            return ShowPlayerDialog(playerid,FC_RANK_DELETE_CONFIRM,DIALOG_STYLE_MSGBOX,"Delete Faction Rank",prompt,"Delete","Cancel");
        }
        return Error(playerid,"Aksi Rank Management tidak valid.");
    }
    if(dialogid==FC_RANK_DELETE_CONFIRM)
    {
        if(!response) return FactionCore_ShowRankEditor(playerid);
        new factionid=GetPVarInt(playerid,"FC_EDIT_FACTION"),rank=GetPVarInt(playerid,"FC_RANK_EDIT_LEVEL"),query[768];
        if(factionid<1||rank<1||rank>20) return Error(playerid,"Permintaan hapus rank tidak valid.");
        if(pData[playerid][pID]<1||GetPVarInt(playerid,"FC_EDIT_FACTION")!=factionid)
            return Error(playerid,"Sesi rank sudah berubah. Buka kembali Rank Management.");
        mysql_format(g_SQL,query,sizeof(query),
            "DELETE FROM faction_ranks WHERE faction_id=%d AND rank_level=%d AND NOT EXISTS(SELECT 1 FROM players p WHERE p.faction=%d AND p.factionrank=%d) AND (%d>=5 OR (%d=%d AND %d<%d AND Faction_HasPermission(%d,%d,'rank.manage')=1))",
            factionid,rank,factionid,rank,pData[playerid][pAdmin],factionid,pData[playerid][pFaction],rank,pData[playerid][pFactionRank],factionid,pData[playerid][pFactionRank]);
        mysql_tquery(g_SQL,query,"FC_OnRankDeleted","dddd",playerid,pData[playerid][pID],factionid,rank);
        return 1;
    }
    if(dialogid==FC_RANK_EDIT)
    {
        if(!response) return FactionCore_ShowRankEditor(playerid);
        new rank=GetPVarInt(playerid,"FC_RANK_EDIT_LEVEL"),id=GetPVarInt(playerid,"FC_EDIT_FACTION"),query[768],rankname[32];
        if(id<1) return Error(playerid,"Faction rank tidak valid.");
        SetPVarInt(playerid,"FC_RANK_NEW_LEVEL",0);
        if(rank>0)
        {
            if(isnull(inputtext)||strlen(inputtext)>31) return Error(playerid,"Nama rank wajib diisi, maksimal 31 karakter.");
            format(rankname,sizeof(rankname),"%s",inputtext);
            if(pData[playerid][pAdmin]>=5)
                mysql_format(g_SQL,query,sizeof(query),"UPDATE faction_ranks SET rank_name='%e' WHERE faction_id=%d AND rank_level=%d",rankname,id,rank);
            else
                mysql_format(g_SQL,query,sizeof(query),"UPDATE faction_ranks r SET r.rank_name='%e' WHERE r.faction_id=%d AND r.rank_level=%d AND Faction_HasPermission(r.faction_id,%d,'rank.manage')=1 AND r.rank_level<%d AND %d=%d",rankname,id,rank,pData[playerid][pFactionRank],pData[playerid][pFactionRank],id,pData[playerid][pFaction]);
        }
        else
        {
            if(sscanf(inputtext,"dS()[32]",rank,rankname)||rank<1||rank>20||isnull(rankname))
                return Error(playerid,"Format salah. Contoh: 7 Commissioner");
            SetPVarInt(playerid,"FC_RANK_NEW_LEVEL",rank);
            if(pData[playerid][pAdmin]>=5)
                mysql_format(g_SQL,query,sizeof(query),"INSERT INTO faction_ranks(faction_id,rank_level,rank_name) VALUES(%d,%d,'%e') ON DUPLICATE KEY UPDATE rank_name=VALUES(rank_name)",id,rank,rankname);
            else
                mysql_format(g_SQL,query,sizeof(query),"INSERT INTO faction_ranks(faction_id,rank_level,rank_name) SELECT f.id,%d,'%e' FROM factions f WHERE f.id=%d AND f.is_active=1 AND Faction_HasPermission(f.id,%d,'rank.manage')=1 AND %d<%d ON DUPLICATE KEY UPDATE rank_name=VALUES(rank_name)",rank,rankname,id,pData[playerid][pFactionRank],rank,pData[playerid][pFactionRank]);
        }
        mysql_tquery(g_SQL,query,"FC_OnRankSaved","dd",playerid,pData[playerid][pID]);
        return 1;
    }
    if(dialogid==DIALOG_BANK&&response&&listitem==5) return FactionCore_ShowPayableInvoices(playerid);
    if(dialogid==DIALOG_ATM&&response&&listitem==4) return FactionCore_ShowPayableInvoices(playerid);
    return 0;
}


public FC_OnMemberRankSaved(playerid,actorDbId,targetDbId,factionid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=actorDbId) return 1;
    if(mysql_errno(g_SQL)||cache_affected_rows()<1)
        return Error(playerid,"Perubahan rank gagal. Pastikan target masih di faction, rank tersedia, dan permission rank.manage valid.");

    foreach(new i:Player)
    {
        if(pData[i][pID]!=targetDbId||pData[i][pFaction]!=factionid) continue;
        pData[i][pFactionRank]=ranklevel;
        FactionCore_UpdatePresence(i);
        Info(i,"Rank faction kamu diperbarui menjadi level %d.",ranklevel);
    }

    new detail[48];
    format(detail,sizeof(detail),"Target %d Rank %d",targetDbId,ranklevel);
    FactionCore_Log(factionid,actorDbId,"MEMBER_RANK",detail);
    Info(playerid,"Rank anggota berhasil diperbarui ke level %d.",ranklevel);
    return FactionCore_ShowMemberCard(playerid,targetDbId);
}

forward FC_OnGovPriceSaved(playerid,playerdbid);
public FC_OnGovPriceSaved(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL))
        return Error(playerid,"Database gagal menyimpan harga layanan publik.");
    if(cache_affected_rows()<1)
        return Error(playerid,"Harga tidak berubah atau izin service.manage tidak lagi valid.");
    FactionCore_Log(FC_ServiceFactionId[playerid],playerdbid,"PUBLIC_PRICE_EDIT","Harga layanan publik diperbarui");
    Info(playerid,"Harga layanan publik diperbarui.");
    return FactionCore_ShowGovPrices(playerid);
}

stock FactionCore_ShowGovPrices(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pFaction]<1)
        return Error(playerid,"Kamu harus tergabung dalam faction untuk mengatur harga layanan.");
    FC_ServicePriceAdmin[playerid]=(pData[playerid][pAdmin]>=5);
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,faction_id,service_name,price FROM faction_services s WHERE s.faction_id=%d AND s.enabled=1 AND s.service_code<>'restaurant_food' AND (%d>=5 OR Faction_HasPermission(s.faction_id,%d,'service.manage')=1) ORDER BY service_name ASC LIMIT %d",
        pData[playerid][pFaction],pData[playerid][pAdmin],pData[playerid][pFactionRank],FC_MAX_LIST);
    if(!mysql_tquery(g_SQL,query,"FactionCore_OnGovPrices","dd",playerid,pData[playerid][pID]))
        return Error(playerid,"Query daftar harga layanan gagal dijalankan.");
    return 1;
}
forward FactionCore_OnGovPrices(playerid,playerdbid);
public FactionCore_OnGovPrices(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL))
        return Error(playerid,"Gagal membaca harga layanan publik dari faction_services.");
    FC_ServiceCount[playerid]=cache_num_rows();
    if(!FC_ServiceCount[playerid]) return Error(playerid,"Tidak ada layanan yang bisa diatur. Pastikan data faction_services tersedia dan rank memiliki service.manage.");
    FC_ServiceFactionId[playerid]=0;
    new list[2048],line[128],service[64];
    format(list,sizeof(list),"Layanan\tHarga\n");
    for(new i;i<FC_ServiceCount[playerid]&&i<FC_MAX_LIST;i++)
    {
        new price;
        cache_get_value_name_int(i,"id",FC_ServiceIds[playerid][i]);
        cache_get_value_name_int(i,"price",price);
        cache_get_value_name(i,"service_name",service,sizeof(service));
        cache_get_value_name_int(i,"faction_id",FC_ServiceFactionId[playerid]);
        FC_ServicePrices[playerid][i]=price;
        format(line,sizeof(line),"%s\t%s\n",service,FormatMoney(price));
        strcat(list,line);
    }
    ShowPlayerDialog(playerid,FC_GOV_PRICES,DIALOG_STYLE_TABLIST_HEADERS,"Public Service Prices",list,"Edit","Back");
    return 1;
}


stock FactionCore_ShowRankEditor(playerid)
{
    new query[512],factionid=GetPVarInt(playerid,"FC_EDIT_FACTION");
    if(pData[playerid][pAdmin]<5) factionid=pData[playerid][pFaction];
    else if(factionid<1) factionid=pData[playerid][pFaction];
    if(factionid<1) return Error(playerid,"Faction rank tidak valid.");
    FC_EditFaction[playerid]=factionid;
    SetPVarInt(playerid,"FC_EDIT_FACTION",factionid);
    SetPVarInt(playerid,"FP_RETURN_RANK",1);
    if(pData[playerid][pAdmin]>=5)
        mysql_format(g_SQL,query,sizeof(query),"SELECT r.rank_level,r.rank_name,COALESCE(t.tier_name,'Unassigned') AS tier_name FROM faction_ranks r LEFT JOIN faction_permission_tiers t ON t.id=r.permission_tier_id WHERE r.faction_id=%d ORDER BY r.rank_level LIMIT %d",factionid,FC_MAX_RANKS);
    else
        mysql_format(g_SQL,query,sizeof(query),"SELECT r.rank_level,r.rank_name,COALESCE(t.tier_name,'Unassigned') AS tier_name FROM faction_ranks r LEFT JOIN faction_permission_tiers t ON t.id=r.permission_tier_id WHERE r.faction_id=%d AND r.rank_level<%d AND Faction_HasPermission(r.faction_id,%d,'rank.manage')=1 ORDER BY r.rank_level LIMIT %d",factionid,pData[playerid][pFactionRank],pData[playerid][pFactionRank],FC_MAX_RANKS);
    mysql_tquery(g_SQL,query,"FC_OnRankList","ddd",playerid,pData[playerid][pID],factionid);
    return 1;
}
forward FC_OnEmptyRankManageCheck(playerid,playerdbid);
public FC_OnEmptyRankManageCheck(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Permission rank.manage gagal diperiksa.");
    new allowed;
    if(cache_num_rows()) cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed) return Error(playerid,"Rank kamu belum memiliki izin rank.manage.");
    new list[256];
    format(list,sizeof(list),"TIER MANAGER\tPermission Tiers\tOpen\nNEW\tAdd Rank\t-\n");
    SetPVarInt(playerid,"FC_RANK_UI",1);
    return ShowPlayerDialog(playerid,FC_RANK_LIST,DIALOG_STYLE_TABLIST_HEADERS,"Rank Management",list,"Select","Close");
}

forward FC_OnRankList(playerid,playerdbid,factionid);
public FC_OnRankList(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||GetPVarInt(playerid,"FC_EDIT_FACTION")!=factionid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Query daftar rank gagal dijalankan. Periksa MySQL log.");
    FC_RankCount[playerid]=cache_num_rows();
    if(!FC_RankCount[playerid]&&pData[playerid][pAdmin]<5)
    {
        new check[256];
        mysql_format(g_SQL,check,sizeof(check),
            "SELECT Faction_HasPermission(%d,%d,'rank.manage') AS allowed",
            factionid,pData[playerid][pFactionRank]);
        mysql_tquery(g_SQL,check,"FC_OnEmptyRankManageCheck","dd",playerid,playerdbid);
        return 1;
    }
    new list[2048],line[128],rankname[32];
    format(list,sizeof(list),"Level\tRank\tTier\n");
    for(new i;i<FC_RankCount[playerid]&&i<FC_MAX_RANKS;i++)
    {
        new level,tiername[32];
        cache_get_value_name_int(i,"rank_level",level);
        cache_get_value_name(i,"tier_name",tiername,sizeof(tiername));
        cache_get_value_name(i,"rank_name",rankname,sizeof(rankname));
        FC_RankLevels[playerid][i]=level;
        format(line,sizeof(line),"%d\t%s\t%s\n",level,rankname,tiername);
        strcat(list,line);
    }
    strcat(list,"MANAGE TIERS\tPermission Tiers\tOpen\n");
    strcat(list,"NEW\tAdd Rank\t-\n");
    SetPVarInt(playerid,"FC_RANK_UI",1);
    ShowPlayerDialog(playerid,FC_RANK_LIST,DIALOG_STYLE_TABLIST_HEADERS,"Rank Management",list,"Edit","Close");
    return 1;
}

forward FactionPerm_ShowTiers(playerid);
stock FactionCore_ShowAccess(playerid)
{
    return FactionPerm_ShowTiers(playerid);
}
stock FactionCore_ShowLogs(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pFaction]<1)
        return Error(playerid,"Faction logs tidak valid.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT Faction_HasPermission(%d,%d,'logs.view') AS allowed",
        pData[playerid][pFaction],pData[playerid][pFactionRank]);
    mysql_tquery(g_SQL,query,"FC_OnLogsAccess","dddd",
        playerid,pData[playerid][pID],pData[playerid][pFaction],pData[playerid][pFactionRank]);
    return 1;
}
forward FC_OnLogsAccess(playerid,playerdbid,factionid,ranklevel);
public FC_OnLogsAccess(playerid,playerdbid,factionid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||pData[playerid][pFaction]!=factionid||
        pData[playerid][pFactionRank]!=ranklevel) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows())
        return Error(playerid,"Gagal memvalidasi akses Faction Logs.");
    new allowed;
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed) return Error(playerid,"Rank kamu tidak memiliki permission logs.view.");
    return ShowPlayerDialog(playerid,FC_LOG_CATEGORIES,DIALOG_STYLE_LIST,"Faction Log Categories",
        "All Logs\nMembers & Ranks\nFaction & Points\nFinance\nServices & Tables\nVehicles & Garage\nPermission & Storage\nOther / Unclassified",
        "Open","Back");
}
stock FactionCore_LogFilter(filter[],filterSize,category)
{
    switch(category)
    {
        case 0: format(filter,filterSize,"(h.action NOT LIKE '%%DNA%%')");
        case 1: format(filter,filterSize,"(h.action LIKE 'MEMBER_%%' OR h.action LIKE 'RANK_%%' OR h.action LIKE 'SETFACTION%%' OR h.action LIKE 'SETLEADER%%' OR h.action IN ('ON_DUTY','OFF_DUTY'))");
        case 2: format(filter,filterSize,"(h.action LIKE 'FACTION_%%' OR h.action LIKE 'POINT_%%' OR h.action LIKE 'BANK_POINT_%%' OR h.action LIKE 'PAYCHECK_%%' OR h.action LIKE 'GPS_%%')");
        case 3: format(filter,filterSize,"(h.action LIKE 'MONEY_%%' OR h.action LIKE 'INVOICE_%%' OR h.action LIKE 'TREASURY_%%' OR h.action IN ('BANK_DEPOSIT','BANK_WITHDRAW','DUTY_PAYCHECK'))");
        case 4: format(filter,filterSize,"(h.action LIKE 'SERVICE_%%' OR h.action LIKE 'TABLE_%%' OR h.action LIKE 'GUN_%%' OR h.action LIKE 'DRUG_%%' OR h.action LIKE 'RESTO_%%' OR h.action LIKE 'PUBLIC_%%' OR h.action LIKE 'ARREST_%%' OR h.action='MARIJUANA_IMPORT' OR h.action IN ('WEAPON_TAKE','ARMOR_TAKE'))");
        case 5: format(filter,filterSize,"(h.action LIKE 'VEHICLE_%%' OR h.action LIKE 'GARAGE_%%' OR h.action LIKE 'REPAIR_%%' OR h.action LIKE 'BROKE_%%' OR h.action='COMPONENT_DEPOSIT')");
        case 6: format(filter,filterSize,"(h.action LIKE 'PERMISSION_%%' OR h.action LIKE 'TIER_%%' OR h.action LIKE 'STORAGE_%%' OR h.action LIKE 'LOCKER_%%' OR h.action LIKE 'UNIFORM_%%')");
        case 7: format(filter,filterSize,"(h.action NOT LIKE 'MEMBER_%%' AND h.action NOT LIKE 'RANK_%%' AND h.action NOT LIKE 'SETFACTION%%' AND h.action NOT LIKE 'SETLEADER%%' AND h.action NOT IN ('ON_DUTY','OFF_DUTY','BANK_DEPOSIT','BANK_WITHDRAW','DUTY_PAYCHECK','WEAPON_TAKE','ARMOR_TAKE','MARIJUANA_IMPORT','COMPONENT_DEPOSIT') AND h.action NOT LIKE 'FACTION_%%' AND h.action NOT LIKE 'POINT_%%' AND h.action NOT LIKE 'BANK_POINT_%%' AND h.action NOT LIKE 'PAYCHECK_%%' AND h.action NOT LIKE 'GPS_%%' AND h.action NOT LIKE 'MONEY_%%' AND h.action NOT LIKE 'INVOICE_%%' AND h.action NOT LIKE 'TREASURY_%%' AND h.action NOT LIKE 'SERVICE_%%' AND h.action NOT LIKE 'TABLE_%%' AND h.action NOT LIKE 'GUN_%%' AND h.action NOT LIKE 'DRUG_%%' AND h.action NOT LIKE 'RESTO_%%' AND h.action NOT LIKE 'PUBLIC_%%' AND h.action NOT LIKE 'ARREST_%%' AND h.action NOT LIKE 'VEHICLE_%%' AND h.action NOT LIKE 'GARAGE_%%' AND h.action NOT LIKE 'REPAIR_%%' AND h.action NOT LIKE 'BROKE_%%' AND h.action NOT LIKE 'PERMISSION_%%' AND h.action NOT LIKE 'TIER_%%' AND h.action NOT LIKE 'STORAGE_%%' AND h.action NOT LIKE 'LOCKER_%%' AND h.action NOT LIKE 'UNIFORM_%%' AND h.action NOT LIKE '%%DNA%%')");
    }
    return 1;
}
stock FactionCore_LogCategoryName(category,name[],nameSize)
{
    switch(category)
    {
        case 0: format(name,nameSize,"All Logs");
        case 1: format(name,nameSize,"Members & Ranks");
        case 2: format(name,nameSize,"Faction & Points");
        case 3: format(name,nameSize,"Finance");
        case 4: format(name,nameSize,"Services & Tables");
        case 5: format(name,nameSize,"Vehicles & Garage");
        case 6: format(name,nameSize,"Permission & Storage");
        case 7: format(name,nameSize,"Other / Unclassified");
        default: format(name,nameSize,"Unknown");
    }
    return 1;
}
stock FactionCore_ShowLogActions(playerid,category)
{
    if(category<0||category>7) return Error(playerid,"Kategori log tidak valid.");
    FC_LogCategory[playerid]=category;
    new title[96];
    FactionCore_LogCategoryName(category,title,sizeof(title));
    return ShowPlayerDialog(playerid,FC_LOG_ACTIONS,DIALOG_STYLE_LIST,title,
        "View Entries\nClear This Category","Select","Back");
}
stock FactionCore_RequestLogClear(playerid,category,execute)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pFaction]<1||category<0||category>7)
        return Error(playerid,"Permintaan clear faction log tidak valid.");
    FC_LogCategory[playerid]=category;
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT Faction_HasPermission(%d,%d,'logs.clear') AS allowed",
        pData[playerid][pFaction],pData[playerid][pFactionRank]);
    if(!mysql_tquery(g_SQL,query,"FC_OnLogClearAccess","dddddd",
        playerid,pData[playerid][pID],pData[playerid][pFaction],
        pData[playerid][pFactionRank],category,execute))
        return Error(playerid,"Query permission logs.clear gagal dijalankan.");
    return 1;
}
forward FC_OnLogClearAccess(playerid,playerdbid,factionid,ranklevel,category,execute);
public FC_OnLogClearAccess(playerid,playerdbid,factionid,ranklevel,category,execute)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||pData[playerid][pFaction]!=factionid||
        pData[playerid][pFactionRank]!=ranklevel||category<0||category>7) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows())
        return Error(playerid,"Gagal memvalidasi permission clear logs.");
    new allowed;
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed) return Error(playerid,"Rank kamu tidak memiliki permission logs.clear.");
    if(!execute)
    {
        new name[48],message[256];
        FactionCore_LogCategoryName(category,name,sizeof(name));
        format(message,sizeof(message),
            "Hapus semua riwayat kategori %s untuk faction ini?\nTindakan ini tidak dapat dibatalkan. Aksi penghapusan tetap dicatat.",
            name);
        return ShowPlayerDialog(playerid,FC_LOG_CLEAR_CONFIRM,DIALOG_STYLE_MSGBOX,
            "Confirm Clear Faction Logs",message,"Clear","Cancel");
    }
    new filter[1536],query[3072];
    if(category==0)
        mysql_format(g_SQL,query,sizeof(query),
            "DELETE FROM faction_logs WHERE faction_id=%d",factionid);
    else
    {
        FactionCore_LogFilter(filter,sizeof(filter),category);
        mysql_format(g_SQL,query,sizeof(query),
            "DELETE h FROM faction_logs AS h WHERE h.faction_id=%d AND %s",
            factionid,filter);
    }
    if(!mysql_tquery(g_SQL,query,"FC_OnFactionLogsCleared","dddd",
        playerid,playerdbid,factionid,category))
        return Error(playerid,"Query penghapusan faction logs gagal dijalankan.");
    return 1;
}
forward FC_OnFactionLogsCleared(playerid,playerdbid,factionid,category);
public FC_OnFactionLogsCleared(playerid,playerdbid,factionid,category)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        pData[playerid][pFaction]!=factionid) return 1;
    if(mysql_errno(g_SQL))
        return Error(playerid,"Faction logs gagal dihapus. Periksa MySQL log.");
    if(category==0||category==3)
    {
        new query[256];
        mysql_format(g_SQL,query,sizeof(query),
            "DELETE FROM faction_finance WHERE faction_id=%d",factionid);
        if(!mysql_tquery(g_SQL,query,"FC_OnFinanceLogsCleared","dddd",
            playerid,playerdbid,factionid,category))
            return Error(playerid,"Query penghapusan finance log gagal dijalankan.");
        return 1;
    }
    return FactionCore_SaveLogClearAudit(playerid,playerdbid,factionid,category);
}
forward FC_OnFinanceLogsCleared(playerid,playerdbid,factionid,category);
public FC_OnFinanceLogsCleared(playerid,playerdbid,factionid,category)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        pData[playerid][pFaction]!=factionid) return 1;
    if(mysql_errno(g_SQL))
        return Error(playerid,"Riwayat finance faction belum berhasil dibersihkan.");
    return FactionCore_SaveLogClearAudit(playerid,playerdbid,factionid,category);
}
stock FactionCore_SaveLogClearAudit(playerid,playerdbid,factionid,category)
{
    new name[48],query[256];
    FactionCore_LogCategoryName(category,name,sizeof(name));
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT INTO faction_logs (faction_id,actor_id,action,detail,created_at) VALUES (%d,%d,'LOG_CLEAR','%e',NOW())",
        factionid,playerdbid,name);
    if(!mysql_tquery(g_SQL,query,"FC_OnLogClearAuditSaved","dddd",
        playerid,playerdbid,factionid,category))
        return Error(playerid,"Gagal menyimpan audit clear logs.");
    return 1;
}
forward FC_OnLogClearAuditSaved(playerid,playerdbid,factionid,category);
public FC_OnLogClearAuditSaved(playerid,playerdbid,factionid,category)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        pData[playerid][pFaction]!=factionid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Log clear selesai, tetapi audit record gagal disimpan.");
    new name[48];
    FactionCore_LogCategoryName(category,name,sizeof(name));
    Info(playerid,"Log kategori %s berhasil dibersihkan. Riwayat tindakan clear tetap disimpan.",name);
    return FactionCore_LoadLogs(playerid,category);
}
stock FactionCore_LoadLogs(playerid,category)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pFaction]<1||category<0||category>7)
        return Error(playerid,"Kategori Faction Logs tidak valid.");
    FC_LogCategory[playerid]=category;
    new filter[1536],query[3072];
    FactionCore_LogFilter(filter,sizeof(filter),category);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT h.actor_id,COALESCE(p.username,CONCAT('ID ',h.actor_id)) AS actor_name,h.action,h.detail,h.created_at,h.sort_id FROM (SELECT actor_id,action,detail,created_at,id AS sort_id FROM faction_logs WHERE faction_id=%d UNION ALL SELECT actor_id,CONCAT('MONEY_',direction) AS action,CONCAT(source,':',CAST(amount AS CHAR)) AS detail,created_at,id AS sort_id FROM faction_finance WHERE faction_id=%d) AS h LEFT JOIN players p ON p.reg_id=h.actor_id WHERE %s ORDER BY h.created_at DESC,h.sort_id DESC LIMIT %d",
        pData[playerid][pFaction],pData[playerid][pFaction],filter,FC_MAX_LOGS);
    mysql_tquery(g_SQL,query,"FC_OnLogs","dddd",
        playerid,pData[playerid][pID],pData[playerid][pFaction],pData[playerid][pFactionRank]);
    return 1;
}
forward FC_OnLogs(playerid,playerdbid,factionid,ranklevel);
public FC_OnLogs(playerid,playerdbid,factionid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||pData[playerid][pFaction]!=factionid||
        pData[playerid][pFactionRank]!=ranklevel) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal membaca log faction.");
    new rows=cache_num_rows(),list[8192],line[320],action[32],detail[128],created[32],actorName[32];
    FC_LogCount[playerid]=0;
    format(list,sizeof(list),"PLAYER\tACTION\tDETAIL\tTIME\n");
    for(new i;i<rows&&i<FC_MAX_LOGS;i++)
    {
        cache_get_value_name(i,"actor_name",actorName,sizeof(actorName));
        cache_get_value_name(i,"action",action,sizeof(action));
        cache_get_value_name(i,"detail",detail,sizeof(detail));
        cache_get_value_name(i,"created_at",created,sizeof(created));
        cache_get_value_name_int(i,"actor_id",FC_LogActor[playerid][i]);
        format(FC_LogActorName[playerid][i],32,"%s",actorName);
        format(FC_LogAction[playerid][i],32,"%s",action);
        format(FC_LogDetail[playerid][i],128,"%s",detail);
        format(FC_LogTime[playerid][i],32,"%s",created);
        format(line,sizeof(line),"%s\t%s\t%s\t%s\n",actorName,action,detail,created);
        strcat(list,line,sizeof(list));
        FC_LogCount[playerid]++;
    }
    if(!FC_LogCount[playerid])
        return ShowPlayerDialog(playerid,FC_LOG_ENTRIES,DIALOG_STYLE_MSGBOX,
            "Faction Logs","Tidak ada catatan pada kategori ini.","Back","");
    return ShowPlayerDialog(playerid,FC_LOG_ENTRIES,DIALOG_STYLE_TABLIST_HEADERS,
        "Faction Logs",list,"Detail","Back");
}

stock FactionCore_ShowMoneyMenu(playerid)
{
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT f.id,f.type FROM factions f WHERE f.id=%d AND f.is_active=1 AND Faction_HasPermission(f.id,%d,'finance.manage')=1 LIMIT 1",
        pData[playerid][pFaction],pData[playerid][pFactionRank]);
    mysql_tquery(g_SQL,query,"FC_OnMoneyAccess","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FC_OnMoneyAccess(playerid,dbid);
public FC_OnMoneyAccess(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(!cache_num_rows()) return Error(playerid,"Rank kamu tidak memiliki akses finance.manage.");
    new factiontype[12],query[256];
    cache_get_value_name(0,"type",factiontype,sizeof(factiontype));
    if(!strcmp(factiontype,"GOV",true))
    {
        mysql_format(g_SQL,query,sizeof(query),"SELECT MIN(id) AS bank_id FROM factions WHERE type='GOV' AND is_active=1");
        mysql_tquery(g_SQL,query,"FC_OnPrimaryGovBank","dd",playerid,dbid);
        return 1;
    }
    FC_BankFaction[playerid]=pData[playerid][pFaction];
    return FactionCore_ShowMoneyActions(playerid);
}
forward FC_OnPrimaryGovBank(playerid,dbid);
public FC_OnPrimaryGovBank(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid||!cache_num_rows()) return 1;
    cache_get_value_name_int(0,"bank_id",FC_BankFaction[playerid]);
    if(FC_BankFaction[playerid]<1) return Error(playerid,"Government Treasury belum tersedia.");
    return FactionCore_ShowMoneyActions(playerid);
}
stock FactionCore_ShowMoneyActions(playerid)
{
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"SELECT bank_balance FROM factions WHERE id=%d AND is_active=1",FC_BankFaction[playerid]);
    mysql_tquery(g_SQL,query,"FC_OnMoneyBalance","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FC_OnMoneyBalance(playerid,dbid);
public FC_OnMoneyBalance(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid||!cache_num_rows()) return 1;
    new balance,list[256];
    cache_get_value_name_int(0,"bank_balance",balance);
    format(list,sizeof(list),"Balance: %s\nDeposit Cash\nWithdraw Cash",FormatMoney(balance));
    ShowPlayerDialog(playerid,FC_MONEY_MENU,DIALOG_STYLE_LIST,"Faction Money",list,"Select","Back");
    return 1;
}
forward FC_OnBankTransfer(playerid,dbid,amount,direction);
public FC_OnBankTransfer(playerid,dbid,amount,direction)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    new ok,reason,balance;
    if(cache_num_rows())
    {
        cache_get_value_name_int(0,"success",ok);
        cache_get_value_name_int(0,"reason",reason);
        cache_get_value_name_int(0,"bank_balance",balance);
    }
    if(!ok)
    {
        if(reason==1) Error(playerid,"Uang cash kamu tidak mencukupi.");
        else if(reason==2) Error(playerid,"Saldo faction tidak mencukupi.");
        else Error(playerid,"Transaksi faction gagal.");
        return FactionCore_ShowMoneyActions(playerid);
    }
    if(direction==1) pData[playerid][pMoney]-=amount;
    else pData[playerid][pMoney]+=amount;
    if(direction==1) Info(playerid,"Berhasil deposit %s ke faction.",FormatMoney(amount));
    else Info(playerid,"Berhasil withdraw %s dari faction.",FormatMoney(amount));
    Info(playerid,"Saldo faction sekarang: %s.",FormatMoney(balance));
    FactionCore_Log(FC_BankFaction[playerid],dbid,(direction==1)?"BANK_DEPOSIT":"BANK_WITHDRAW","Money management");
    return FactionCore_ShowMoneyActions(playerid);
}


stock FactionCore_OpenInvite(playerid)
{
    if(pData[playerid][pFaction]<1) return Error(playerid,"Kamu bukan anggota faction.");
    new query[512],tail[160];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT p.posx,p.posy,p.posz,p.world,p.interior FROM faction_points p WHERE Faction_HasPermission(p.faction_id,%d,'member.manage')=1",
        pData[playerid][pFactionRank]);
    mysql_format(g_SQL,tail,sizeof(tail),
        " WHERE p.faction_id=%d AND p.point_type='management' LIMIT 1",
        pData[playerid][pFaction]);
    strcat(query,tail);
    mysql_tquery(g_SQL,query,"FC_OnInvitePoint","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FC_OnInvitePoint(playerid,dbid);
public FC_OnInvitePoint(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(!cache_num_rows()) return Error(playerid,"Rank kamu tidak memiliki member.manage atau Management Locker belum dibuat.");
    new Float:x,Float:y,Float:z,world,interior;
    cache_get_value_name_float(0,"posx",x); cache_get_value_name_float(0,"posy",y); cache_get_value_name_float(0,"posz",z);
    cache_get_value_name_int(0,"world",world); cache_get_value_name_int(0,"interior",interior);
    if(GetPlayerVirtualWorld(playerid)!=world||GetPlayerInterior(playerid)!=interior||!IsPlayerInRangeOfPoint(playerid,4.0,x,y,z))
        return Error(playerid,"/invite hanya dapat digunakan di Management Locker.");
    FC_InviteCount[playerid]=0;
    new list[2048],line[96],name[MAX_PLAYER_NAME];
    format(list,sizeof(list),"Nama\tID\n");
    foreach(new targetid:Player)
    {
        if(targetid==playerid||!IsPlayerConnected(targetid)||!NearPlayer(playerid,targetid,5.0)) continue;
        if(pData[targetid][pFamily]!=-1||pData[targetid][pFaction]!=0) continue;
        if(FC_InviteCount[playerid]>=FC_MAX_LIST) break;
        GetPlayerName(targetid,name,sizeof(name));
        FC_InviteTargets[playerid][FC_InviteCount[playerid]]=targetid;
        format(line,sizeof(line),"%s\t%d\n",name,targetid);
        strcat(list,line);
        FC_InviteCount[playerid]++;
    }
    if(!FC_InviteCount[playerid]) return Error(playerid,"Tidak ada pemain yang dapat diundang di sekitar Management Locker.");
    ShowPlayerDialog(playerid,FC_INVITE_LIST,DIALOG_STYLE_TABLIST_HEADERS,"Invite Faction",list,"Invite","Close");
    return 1;
}
stock FactionCore_SendInvite(playerid,targetid)
{
    if(!IsPlayerConnected(targetid)||targetid==playerid||!NearPlayer(playerid,targetid,5.0))
        return Error(playerid,"Target invite tidak valid atau sudah menjauh.");
    if(pData[targetid][pFamily]!=-1||pData[targetid][pFaction]!=0)
        return Error(playerid,"Pemain tersebut sudah tergabung family/faction.");
    pData[targetid][pFacInvite]=pData[playerid][pFaction];
    pData[targetid][pFacOffer]=playerid;
    Servers(playerid,"Kamu mengundang %s ke faction.",pData[targetid][pName]);
    Servers(targetid,"%s mengundang kamu ke faction. Gunakan /accept faction untuk menerima.",pData[playerid][pName]);
    FactionCore_Log(pData[playerid][pFaction],pData[playerid][pID],"MEMBER_INVITE",pData[targetid][pName]);
    return 1;
}
CMD:gotopoint(playerid,params[])
{
    if(pData[playerid][pFaction]<1) return Error(playerid,"Kamu bukan anggota faction.");
    new pointid,query[256];
    if(sscanf(params,"d",pointid)) return Usage(playerid,"/gotopoint [idpoint]");
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT posx,posy,posz,posa,world,interior,point_type FROM faction_points WHERE id=%d AND faction_id=%d LIMIT 1",
        pointid,pData[playerid][pFaction]);
    mysql_tquery(g_SQL,query,"FC_OnGotoPoint","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FC_OnGotoPoint(playerid,dbid);
public FC_OnGotoPoint(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(!cache_num_rows()) return Error(playerid,"Point tidak ditemukan pada faction kamu.");
    new Float:x,Float:y,Float:z,Float:a,world,interior,type[24];
    cache_get_value_name_float(0,"posx",x); cache_get_value_name_float(0,"posy",y); cache_get_value_name_float(0,"posz",z); cache_get_value_name_float(0,"posa",a);
    cache_get_value_name_int(0,"world",world); cache_get_value_name_int(0,"interior",interior); cache_get_value_name(0,"point_type",type,sizeof(type));
    SetPlayerInterior(playerid,interior); SetPlayerVirtualWorld(playerid,world);
    SetPlayerPos(playerid,x,y,z+0.5); SetPlayerFacingAngle(playerid,a); SetCameraBehindPlayer(playerid);
    Info(playerid,"Kamu dipindahkan ke faction point: %s.",type);
    return 1;
}

stock FactionCore_ShowBalance(playerid)
{
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"SELECT name,bank_balance FROM factions WHERE id=%d AND is_active=1",pData[playerid][pFaction]);
    mysql_tquery(g_SQL,query,"FC_OnBalance","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FC_OnBalance(playerid,playerdbid);
public FC_OnBalance(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||!cache_num_rows()) return 1;
    new name[48],balance,message[128];
    cache_get_value_name(0,"name",name,sizeof(name));
    cache_get_value_name_int(0,"bank_balance",balance);
    format(message,sizeof(message),"%s\nBalance: %s",name,FormatMoney(balance));
    ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_MSGBOX,"Faction Balance",message,"Close","");
    return 1;
}

stock FC_OpenMemberMgmt(playerid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pFaction]<1)
        return Error(playerid,"Kamu bukan anggota faction.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT Faction_HasPermission(%d,%d,'member.manage') AS allowed",
        pData[playerid][pFaction],pData[playerid][pFactionRank]);
    mysql_tquery(g_SQL,query,"FC_OnMemberManageAccess","dd",playerid,pData[playerid][pID]);
    return 1;
}

forward FC_OnMemberManageAccess(playerid,playerdbid);
public FC_OnMemberManageAccess(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||pData[playerid][pFaction]<1) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows())
        return Error(playerid,"Gagal memeriksa member.manage dan rank.manage.");
    new memberAllowed,rankAllowed,query[512];
    cache_get_value_name_int(0,"member_allowed",memberAllowed);
    cache_get_value_name_int(0,"rank_allowed",rankAllowed);
    if(pData[playerid][pAdmin]>=5)
    {
        memberAllowed=1;
        rankAllowed=1;
    }
    if(!memberAllowed&&!rankAllowed)
        return Error(playerid,"Rank kamu memerlukan member.manage atau rank.manage untuk membuka Data Player.");
    SetPVarInt(playerid,"FC_MEMBER_CAN_MANAGE",memberAllowed);
    SetPVarInt(playerid,"FC_MEMBER_CAN_RANK",rankAllowed);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT reg_id,username,factionrank,dutytime FROM players WHERE faction=%d ORDER BY factionrank DESC,username ASC LIMIT %d",
        pData[playerid][pFaction],FC_MAX_MEMBERS);
    if(!mysql_tquery(g_SQL,query,"FactionCore_OnMembers","dd",playerid,pData[playerid][pFaction]))
        return Error(playerid,"Query daftar member gagal dimasukkan ke database.");
    return 1;
}

stock FactionCore_ShowMembers(playerid)
{
    new query[512];
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pFaction]<1)
        return Error(playerid,"Faction member list tidak valid.");
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT reg_id,username,factionrank,dutytime FROM players WHERE faction=%d ORDER BY factionrank DESC,username ASC LIMIT %d",
        pData[playerid][pFaction],FC_MAX_MEMBERS);
    return mysql_tquery(g_SQL,query,"FactionCore_OnMembers","dd",playerid,pData[playerid][pFaction]) ?
        1 : Error(playerid,"Gagal memuat ulang daftar anggota faction.");
}
stock FactionCore_ShowMemberActions(playerid)
{
    new list[128];
    FC_MemberActionCount[playerid]=0;
    format(list,sizeof(list),"");
    if(pData[playerid][pAdmin]>=5 || GetPVarInt(playerid,"FC_MEMBER_CAN_RANK"))
    {
        FC_MemberActionIds[playerid][FC_MemberActionCount[playerid]++]=0;
        strcat(list,"Set Rank\n");
    }
    if(GetPVarInt(playerid,"FC_MEMBER_CAN_MANAGE"))
    {
        FC_MemberActionIds[playerid][FC_MemberActionCount[playerid]++]=1;
        strcat(list,"Reset Duty/Point\n");
        FC_MemberActionIds[playerid][FC_MemberActionCount[playerid]++]=2;
        strcat(list,"Uninvite");
    }
    if(!FC_MemberActionCount[playerid]) return Error(playerid,"Kamu tidak memiliki izin mengelola data anggota.");
    return ShowPlayerDialog(playerid,FC_MEMBER_ACTION,DIALOG_STYLE_LIST,"Manage Faction Member",list,"Select","Back");
}

stock FactionCore_ShowMemberCard(playerid,memberdbid)
{
    if(memberdbid<1) return Error(playerid,"Data anggota tidak valid.");
    new query[768];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT p.username,p.factionrank,COALESCE(r.rank_name,'Unknown') AS rank_name,p.dutytime,p.idcard,p.idcard_time,p.drivelic,p.drivelic_time,p.trucklic,p.trucklic_time,p.lumberlic,p.lumberlic_time,p.weaponlic,p.weaponlic_time FROM players p LEFT JOIN faction_ranks r ON r.faction_id=p.faction AND r.rank_level=p.factionrank WHERE p.reg_id=%d AND p.faction=%d LIMIT 1",
        memberdbid,pData[playerid][pFaction]);
    mysql_tquery(g_SQL,query,"FC_OnMemberCard","ddd",playerid,pData[playerid][pID],memberdbid);
    return 1;
}
forward FC_OnMemberCard(playerid,playerdbid,memberdbid);
public FC_OnMemberCard(playerid,playerdbid,memberdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||FC_MemberTarget[playerid]!=memberdbid) return 1;
    if(!cache_num_rows()) return Error(playerid,"Data anggota tidak ditemukan.");
    new username[32],rankname[32],rank,dutytime;
    new idcard,idcardTime,driver,driverTime,truck,truckTime,lumber,lumberTime,weapon,weaponTime;
    cache_get_value_name(0,"username",username,sizeof(username));
    cache_get_value_name(0,"rank_name",rankname,sizeof(rankname));
    cache_get_value_name_int(0,"factionrank",rank);
    cache_get_value_name_int(0,"dutytime",dutytime);
    cache_get_value_name_int(0,"idcard",idcard); cache_get_value_name_int(0,"idcard_time",idcardTime);
    cache_get_value_name_int(0,"drivelic",driver); cache_get_value_name_int(0,"drivelic_time",driverTime);
    cache_get_value_name_int(0,"trucklic",truck); cache_get_value_name_int(0,"trucklic_time",truckTime);
    cache_get_value_name_int(0,"lumberlic",lumber); cache_get_value_name_int(0,"lumberlic_time",lumberTime);
    cache_get_value_name_int(0,"weaponlic",weapon); cache_get_value_name_int(0,"weaponlic_time",weaponTime);
    new card[1024],line[160];
    format(card,sizeof(card),"Name: %s\nFaction ID: %d\nRank: %s (%d)\nDuty Duration: %d minutes\n\nCARD & LICENSES\n",
        username,pData[playerid][pFaction],rankname,rank,dutytime/60);
    format(line,sizeof(line),"Arch ID Card: %s | Expire: %d\n",(idcard>0&&idcardTime>gettime())?"Active":"Inactive",idcardTime); strcat(card,line);
    format(line,sizeof(line),"Basic Driver License: %s | Expire: %d\n",(driver>0&&driverTime>gettime())?"Active":"Inactive",driverTime); strcat(card,line);
    format(line,sizeof(line),"Commercial Driver License: %s | Expire: %d\n",(truck>0&&truckTime>gettime())?"Active":"Inactive",truckTime); strcat(card,line);
    format(line,sizeof(line),"Lumber License: %s | Expire: %d\n",(lumber>0&&lumberTime>gettime())?"Active":"Inactive",lumberTime); strcat(card,line);
    format(line,sizeof(line),"Weapon License: %s | Expire: %d",(weapon>0&&weaponTime>gettime())?"Active":"Inactive",weaponTime); strcat(card,line);
    ShowPlayerDialog(playerid,FC_MEMBER_CARD,DIALOG_STYLE_MSGBOX,"Faction Member Data",card,"Manage","Close");
    return 1;
}

forward FactionCore_OnMembers(playerid,factionid);
public FactionCore_OnMembers(playerid,factionid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pFaction]!=factionid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal membaca daftar anggota faction.");
    FC_MemberCount[playerid]=cache_num_rows();
    if(!FC_MemberCount[playerid]) return Error(playerid,"Belum ada anggota faction.");
    new list[2048],line[128],username[32]; format(list,sizeof(list),"Nama\tID\tRank\tDuty Time\n");
    for(new i;i<FC_MemberCount[playerid]&&i<FC_MAX_MEMBERS;i++)
    {
        new dbid,rank,dutytime;
        cache_get_value_name_int(i,"reg_id",dbid); cache_get_value_name_int(i,"factionrank",rank); cache_get_value_name_int(i,"dutytime",dutytime);
        cache_get_value_name(i,"username",username,sizeof(username)); FC_MemberIds[playerid][i]=dbid;
        format(line,sizeof(line),"%s\t%d\t%d\t%d min\n",username,dbid,rank,dutytime); strcat(list,line);
    }
    ShowPlayerDialog(playerid,FC_MEMBERS,DIALOG_STYLE_TABLIST_HEADERS,"Faction Member Data",list,"Manage","Back"); return 1;
}
forward FactionCore_OnPaycheck(playerid);
public FactionCore_OnPaycheck(playerid)
{
    if(!IsPlayerConnected(playerid)||!cache_num_rows()) return 1;
    new minutes,amount,line[256]; cache_get_value_name_int(0,"paycheck_interval",minutes); cache_get_value_name_int(0,"paycheck_amount",amount);
    format(line,sizeof(line),"Interval: %d menit\nNominal: %s\n\nUbah melalui /editfaction [id] paycheck [menit] [nominal].",minutes,FormatMoney(amount));
    ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_MSGBOX,"Faction Paycheck",line,"Close",""); return 1;
}
forward FC_OnRankDeleted(playerid,playerdbid,factionid,ranklevel);
public FC_OnRankDeleted(playerid,playerdbid,factionid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)||cache_affected_rows()<1)
        return Error(playerid,"Rank tidak terhapus. Pastikan tidak ada pemain yang masih memakai rank ini dan akses rank.manage valid.");
    new q[256];
    mysql_format(g_SQL,q,sizeof(q),
        "DELETE FROM faction_permission_presence WHERE faction_id=%d AND rank_level=%d",
        factionid,ranklevel);
    mysql_tquery(g_SQL,q,"FC_OnRankPresenceCleaned","dddd",playerid,playerdbid,factionid,ranklevel);
    return 1;
}
forward FC_OnRankPresenceCleaned(playerid,playerdbid,factionid,ranklevel);
public FC_OnRankPresenceCleaned(playerid,playerdbid,factionid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Rank terhapus, tetapi presence lama gagal dibersihkan.");
    new q[256];
    mysql_format(g_SQL,q,sizeof(q),
        "DELETE FROM faction_permissions WHERE faction_id=%d AND rank_level=%d",
        factionid,ranklevel);
    mysql_tquery(g_SQL,q,"FC_OnRankCleanup","dddd",playerid,playerdbid,factionid,ranklevel);
    return 1;
}
forward FC_OnRankCleanup(playerid,playerdbid,factionid,ranklevel);
public FC_OnRankCleanup(playerid,playerdbid,factionid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Rank terhapus, tetapi permission legacy gagal dibersihkan.");
    new q[512];
    mysql_format(g_SQL,q,sizeof(q),
        "DELETE tp FROM faction_tier_permissions tp JOIN faction_permission_tiers t ON t.id=tp.tier_id LEFT JOIN faction_ranks r ON r.faction_id=t.faction_id AND r.permission_tier_id=t.id WHERE t.faction_id=%d AND t.tier_name=CONCAT('Rank ',%d) AND r.id IS NULL",
        factionid,ranklevel);
    mysql_tquery(g_SQL,q,"FC_OnRankTierPermCleaned","dddd",
        playerid,playerdbid,factionid,ranklevel);
    return 1;
}
forward FC_OnRankTierPermCleaned(playerid,playerdbid,factionid,ranklevel);
public FC_OnRankTierPermCleaned(playerid,playerdbid,factionid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Rank terhapus, tetapi permission tier yatim gagal dibersihkan.");
    new q[384];
    mysql_format(g_SQL,q,sizeof(q),
        "DELETE t FROM faction_permission_tiers t LEFT JOIN faction_ranks r ON r.faction_id=t.faction_id AND r.permission_tier_id=t.id WHERE t.faction_id=%d AND t.tier_name=CONCAT('Rank ',%d) AND r.id IS NULL",
        factionid,ranklevel);
    mysql_tquery(g_SQL,q,"FC_OnRankTierDeleted","dddd",
        playerid,playerdbid,factionid,ranklevel);
    return 1;
}
forward FC_OnRankTierDeleted(playerid,playerdbid,factionid,ranklevel);
public FC_OnRankTierDeleted(playerid,playerdbid,factionid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Rank terhapus, tetapi tier default gagal dibersihkan.");
    new detail[24];
    format(detail,sizeof(detail),"Rank %d",ranklevel);
    FactionCore_Log(factionid,playerdbid,"RANK_DELETE",detail);
    Faction_LoadRankCache();
    Info(playerid,"Rank, permission legacy, dan tier default berhasil dibersihkan.");
    DeletePVar(playerid,"FC_RANK_EDIT_LEVEL");
    return FactionCore_ShowRankEditor(playerid);
}

stock FactionCore_RankSaveFinish(playerid,playerdbid)
{
    new factionid=GetPVarInt(playerid,"FC_EDIT_FACTION");
    if(factionid<1) factionid=pData[playerid][pFaction];
    FactionCore_Log(factionid,playerdbid,"RANK_EDIT","Konfigurasi rank diperbarui");
    Faction_LoadRankCache();
    Info(playerid,"Rank berhasil disimpan.");
    DeletePVar(playerid,"FC_RANK_EDIT_LEVEL");
    DeletePVar(playerid,"FC_RANK_NEW_LEVEL");
    if(GetPVarInt(playerid,"FC_RANK_UI")) return FactionCore_ShowRankEditor(playerid);
    DeletePVar(playerid,"FC_EDIT_FACTION");
    return 1;
}
forward FC_OnRankSaved(playerid,playerdbid);
public FC_OnRankSaved(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)!=0)
    {
        Error(playerid,"Rank gagal disimpan atau izin rank.manage tidak aktif.");
        DeletePVar(playerid,"FC_EDIT_FACTION");
        DeletePVar(playerid,"FC_RANK_EDIT_LEVEL");
        DeletePVar(playerid,"FC_RANK_NEW_LEVEL");
        return 1;
    }
    new added=GetPVarInt(playerid,"FC_RANK_NEW_LEVEL");
    if(added>0)
    {
        new query[1024],factionid=GetPVarInt(playerid,"FC_EDIT_FACTION");
        mysql_format(g_SQL,query,sizeof(query),
            "INSERT IGNORE INTO faction_permissions(faction_id,rank_level,permission_key,allowed) SELECT r.faction_id,r.rank_level,p.permission_key,IF(p.permission_key IN ('service.staff','locker.access','locker.duty','locker.uniform','locker.weapon','locker.armor','locker.medical','locker.items','vehicle.access','vehicle.repair','arrest.use'),1,IF(r.rank_level=(SELECT MAX(rx.rank_level) FROM faction_ranks rx WHERE rx.faction_id=r.faction_id),1,0)) FROM faction_ranks r CROSS JOIN (SELECT 'management.access' AS permission_key UNION ALL SELECT 'member.manage' UNION ALL SELECT 'finance.manage' UNION ALL SELECT 'rank.manage' UNION ALL SELECT 'logs.view' UNION ALL SELECT 'logs.clear' UNION ALL SELECT 'service.manage' UNION ALL SELECT 'service.staff' UNION ALL SELECT 'locker.manage' UNION ALL SELECT 'locker.access' UNION ALL SELECT 'locker.duty' UNION ALL SELECT 'locker.uniform' UNION ALL SELECT 'locker.weapon' UNION ALL SELECT 'locker.armor' UNION ALL SELECT 'locker.medical' UNION ALL SELECT 'locker.items' UNION ALL SELECT 'vehicle.manage' UNION ALL SELECT 'vehicle.access' UNION ALL SELECT 'vehicle.repair' UNION ALL SELECT 'arrest.use') p WHERE r.faction_id=%d AND r.rank_level=%d",
            factionid,added);
        mysql_tquery(g_SQL,query,"FC_OnRankPermSeed","dd",playerid,playerdbid);
        return 1;
    }
    return FactionCore_RankSaveFinish(playerid,playerdbid);
}
forward FC_OnRankPermSeed(playerid,playerdbid);
public FC_OnRankPermSeed(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL))
        return Error(playerid,"Rank sudah dibuat, tetapi permission legacy gagal disiapkan. Periksa tabel faction_permissions.");
    new query[128],factionid=GetPVarInt(playerid,"FC_EDIT_FACTION"),rank=GetPVarInt(playerid,"FC_RANK_NEW_LEVEL");
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_SyncRankTiers(%d,%d)",factionid,rank);
    mysql_tquery(g_SQL,query,"FC_OnRankTierSync","dd",playerid,playerdbid);
    return 1;
}
forward FC_OnRankTierSync(playerid,playerdbid);
public FC_OnRankTierSync(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL))
        return Error(playerid,"Rank sudah dibuat, tetapi tier default gagal dibuat. Import migration 20261225_faction_permission_sync.sql.");
    return FactionCore_RankSaveFinish(playerid,playerdbid);
}

forward FactionCore_OnRanks(playerid);
public FactionCore_OnRanks(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    new rows=cache_num_rows(),list[1024],line[128],rankname[32],tiername[32];
    if(!rows) return Error(playerid,"Daftar rank belum tersedia.");
    format(list,sizeof(list),"Level\tRank\tPermission Tier\n");
    for(new i;i<rows;i++)
    {
        new rank;
        cache_get_value_name_int(i,"rank_level",rank);
        cache_get_value_name(i,"rank_name",rankname,sizeof(rankname));
        cache_get_value_name(i,"tier_name",tiername,sizeof(tiername));
        format(line,sizeof(line),"%d\t%s\t%s\n",rank,rankname,tiername);
        strcat(list,line,sizeof(list));
    }
    ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_TABLIST_HEADERS,"Faction Rank",list,"Close","");
    return 1;
}
