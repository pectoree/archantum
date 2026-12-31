forward FactionServicePoints_Award(playerid,const service[]);

// Dynamic faction public services. All fees are routed to the primary GOV treasury.
#define SVC_MENU 30050
#define SVC_NEARBY 30051
#define SVC_QUIZ 30052
#define SVC_NEWS_AD 30053
#define SVC_NEWS_BROADCAST_TEXT 30054
#define SVC_NEWS_LIVE_TEXT 30055
#define SVC_PAY_CONFIRM 30056
#define SVC_MAX_NEAR 20
#define SVC_QUIZ_COUNT 10
#define SVC_QUIZ_POOL_COUNT 30
#define SVC_QUIZ_CONFIRM 30057
#define SVC_STAFF_MAIN 30058
#define SVC_DRIVE_TYPE 30059
#define SVC_DRIVE_ACTION 30060
#define SVC_PHASE2_CONFIRM 30061
forward FactionServices_TargetNear(actorid,targetid);
forward FactionServices_StartQuiz(actorid,targetid,action);
forward FactionServices_PrintLicense(actorid,targetid,action);

#define SVC_ACT_WEAPON 1
#define SVC_ACT_DRIVER 2
#define SVC_ACT_LUMBER 3
#define SVC_ACT_IDCARD 4
#define SVC_ACT_TRUCK 5
#define SVC_ACT_PLATE 6
#define SVC_ACT_MEDICINE 7
#define SVC_ACT_ANTIDEPRESSANT 8
#define SVC_ACT_BANDAGE 9
#define SVC_ACT_NEWS_AD 10
#define SVC_ACT_HEALTH_CERT 11
#define SVC_ACT_CRIMINAL_CERT 12
#define SVC_ACT_RESTO_FOOD 13

forward FactionMD_GiveServiceItem(playerid,action);

new SVC_Faction[MAX_PLAYERS];
new SVC_Type[MAX_PLAYERS][12];
new SVC_Name[MAX_PLAYERS][48];
new SVC_StaffMode[MAX_PLAYERS];
new SVC_TargetId[MAX_PLAYERS];
new SVC_TargetIds[MAX_PLAYERS][SVC_MAX_NEAR];
new SVC_TargetCount[MAX_PLAYERS];
new SVC_PendingAction[MAX_PLAYERS];
new SVC_PendingCode[MAX_PLAYERS][40];
new SVC_PendingActor[MAX_PLAYERS];
new SVC_PendingActorDb[MAX_PLAYERS];
new SVC_AdText[MAX_PLAYERS][128];
new SVC_AdTarget[MAX_PLAYERS];
new SVC_QuizActor[MAX_PLAYERS];
new SVC_QuizActorDb[MAX_PLAYERS];
new SVC_QuizActorFaction[MAX_PLAYERS];
new SVC_QuizAction[MAX_PLAYERS];
new SVC_TruckVehicle[MAX_PLAYERS];
new SVC_DriverVehicle[MAX_PLAYERS];
new SVC_QuizStep[MAX_PLAYERS];
new SVC_QuizScore[MAX_PLAYERS];
new SVC_QuizIds[MAX_PLAYERS][SVC_QUIZ_COUNT];
new SVC_PendingPerm[MAX_PLAYERS][48];
new SVC_PendingPermDbId[MAX_PLAYERS],SVC_PendingPermFaction[MAX_PLAYERS],SVC_PendingPermRank[MAX_PLAYERS];
new SVC_PendingPermTarget[MAX_PLAYERS],SVC_PendingPermTargetDb[MAX_PLAYERS];
new bool:SVC_PayWaiting[MAX_PLAYERS];
new SVC_PayActor[MAX_PLAYERS],SVC_PayActorDb[MAX_PLAYERS],SVC_PayTarget[MAX_PLAYERS],SVC_PayTargetDb[MAX_PLAYERS];
new SVC_PayAction[MAX_PLAYERS],SVC_PayOverride[MAX_PLAYERS],SVC_PayFaction[MAX_PLAYERS],SVC_PayRank[MAX_PLAYERS];
new SVC_ConfirmActor[MAX_PLAYERS],SVC_ConfirmActorDb[MAX_PLAYERS],SVC_ConfirmTargetDb[MAX_PLAYERS];
new SVC_PayService[MAX_PLAYERS][40];
new SVC_NewsText[MAX_PLAYERS][128],SVC_NewsTarget[MAX_PLAYERS],SVC_NewsTargetDb[MAX_PLAYERS],SVC_NewsMode[MAX_PLAYERS];
new bool:SVC_InvoiceCreating[MAX_PLAYERS];
new SVC_InvoiceFaction[MAX_PLAYERS];
new SVC_InvoicePayload[MAX_PLAYERS][128];
new SVC_DriveMode[MAX_PLAYERS],SVC_DriveAction[MAX_PLAYERS];
new SVC_DriveActorDb[MAX_PLAYERS],SVC_DriveFaction[MAX_PLAYERS],SVC_DriveRank[MAX_PLAYERS],SVC_DriveTargetDb[MAX_PLAYERS];
new SVC_Phase2Actor[MAX_PLAYERS],SVC_Phase2ActorDb[MAX_PLAYERS],SVC_Phase2Faction[MAX_PLAYERS],SVC_Phase2Action[MAX_PLAYERS];
new SVC_ExamActor[MAX_PLAYERS],SVC_ExamActorDb[MAX_PLAYERS],SVC_ExamSavedDbId[MAX_PLAYERS];
new Float:SVC_ExamOriginX[MAX_PLAYERS],Float:SVC_ExamOriginY[MAX_PLAYERS],Float:SVC_ExamOriginZ[MAX_PLAYERS],Float:SVC_ExamOriginA[MAX_PLAYERS];
new SVC_ExamOriginWorld[MAX_PLAYERS],SVC_ExamOriginInterior[MAX_PLAYERS];
new SVC_ExamHitCount[MAX_PLAYERS];
new Float:SVC_ExamLastHealth[MAX_PLAYERS];
new SVC_ExamExitTimer[MAX_PLAYERS],SVC_ExamExitLeft[MAX_PLAYERS];
new PlayerText:SVC_ExamExitText[MAX_PLAYERS];
new bool:SVC_ExamExitCreated[MAX_PLAYERS],bool:SVC_ExamPublic[MAX_PLAYERS];
new SVC_TruckTrailer[MAX_PLAYERS];
new SVC_PracticalOwnerDb,SVC_PracticalReserved,SVC_PracticalQueueCount;
new SVC_PracticalQueuePlayer[MAX_PLAYERS],SVC_PracticalQueueDb[MAX_PLAYERS];

static const Float:FS_BasicRoute[15][3] =
{
    {1531.49,-1673.53,13.38},
    {1540.77,-1595.42,13.38},
    {1659.71,-1580.77,13.38},
    {1644.85,-1437.77,13.38},
    {1422.43,-1434.22,13.38},
    {1368.86,-1392.56,13.47},
    {1338.91,-1433.76,13.38},
    {1294.85,-1583.85,13.38},
    {1285.80,-1710.30,13.38},
    {1173.50,-1724.50,13.60},
    {1198.92,-1854.69,13.38},
    {1571.49,-1860.69,13.38},
    {1559.97,-1729.90,13.38},
    {1531.87,-1720.45,13.38},
    {1536.50,-1675.36,13.38}
};
static const Float:FS_CommercialRoute[19][3] =
{
    {584.76,1655.77,6.99},
    {478.63,1650.83,14.82},
    {391.37,1565.69,17.24},
    {341.47,1398.31,6.65},
    {262.10,1226.18,15.60},
    {178.00,1152.14,14.30},
    {102.70,1200.93,18.80},
    {-67.83,1187.90,19.59},
    {-77.69,1101.57,19.58},
    {-199.52,1088.18,19.58},
    {-169.33,1015.90,19.74},
    {-187.16,995.75,19.57},
    {-289.16,800.93,14.95},
    {-110.98,824.61,19.98},
    {74.01,883.37,23.49},
    {204.31,957.55,27.96},
    {235.53,970.09,28.19},
    {360.54,998.46,29.99},
    {320.00,868.44,20.40}
};

new SVC_PrintTarget[MAX_PLAYERS],SVC_PrintTargetDb[MAX_PLAYERS];
forward FactionResto_InvoiceDeliver(playerid,factionid,invoiceid,const recipe[]);

stock FactionServices_HasIDCard(playerid)
{
    return (pData[playerid][pIDCard] > 0 && pData[playerid][pIDCardTime] > gettime());
}

stock FactionServices_OpenPoint(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn])
        return Error(playerid,"Kamu harus login untuk menggunakan Public Service.");
    FS_ProcessPaidOrders(playerid);
    printf("[PUBLIC SERVICE] request player=%d dbid=%d faction=%d duty=%d world=%d interior=%d",playerid,pData[playerid][pID],pData[playerid][pFaction],pData[playerid][pOnDuty],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid));
    new query[768],Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT p.faction_id,f.type,f.name,p.posx,p.posy,p.posz,p.world,p.interior FROM faction_points p JOIN factions f ON f.id=p.faction_id WHERE p.point_type='public_service' AND f.is_active=1 AND p.world=%d AND p.interior=%d AND POW(p.posx-(%f),2)+POW(p.posy-(%f),2)+POW(p.posz-(%f),2)<=64.0 ORDER BY POW(p.posx-(%f),2)+POW(p.posy-(%f),2)+POW(p.posz-(%f),2),p.id LIMIT 1",
        GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z,x,y,z);
    mysql_tquery(g_SQL,query,"FactionServices_OnPoint","dd",playerid,pData[playerid][pID]);
    return 1;
}
CMD:pservice(playerid,params[])
{
    #pragma unused params
    return FactionServices_OpenPoint(playerid);
}
CMD:publicservice(playerid,params[])
{
    #pragma unused params
    return FactionServices_OpenPoint(playerid);
}
CMD:services(playerid,params[])
{
    #pragma unused params
    return FactionServices_OpenPoint(playerid);
}
CMD:fservice(playerid,params[])
{
    #pragma unused params
    return FactionServices_OpenStaff(playerid);
}
forward FactionServices_OnPoint(playerid,playerdbid);
public FactionServices_OnPoint(playerid,playerdbid)
{
    printf("[PUBLIC SERVICE] callback player=%d dbid=%d current=%d errno=%d rows=%d",playerid,playerdbid,IsPlayerConnected(playerid)?pData[playerid][pID]:0,mysql_errno(g_SQL),cache_num_rows());
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Database Public Service gagal dibaca.");
    if(!cache_num_rows()) return Error(playerid,"Point Public Service tidak ditemukan di lokasi ini. Pastikan kamu berada di titik Services faction.");
    new Float:x,Float:y,Float:z,world,interior;
    cache_get_value_name_int(0,"faction_id",SVC_Faction[playerid]);
    cache_get_value_name(0,"type",SVC_Type[playerid],sizeof(SVC_Type[]));
    cache_get_value_name(0,"name",SVC_Name[playerid],sizeof(SVC_Name[]));
    cache_get_value_name_float(0,"posx",x);
    cache_get_value_name_float(0,"posy",y);
    cache_get_value_name_float(0,"posz",z);
    cache_get_value_name_int(0,"world",world);
    cache_get_value_name_int(0,"interior",interior);
    if(GetPlayerVirtualWorld(playerid)!=world||GetPlayerInterior(playerid)!=interior||
       !IsPlayerInRangeOfPoint(playerid,8.0,x,y,z))
        return Error(playerid,"Kamu harus berada tepat di point Services faction.");
    SVC_StaffMode[playerid]=0;
    SVC_TargetId[playerid]=playerid;
    return FactionServices_ShowMenu(playerid);
}

stock FactionServices_ShowMenu(playerid)
{
    new list[256],title[96];
    format(title,sizeof(title),"Services - %s",SVC_Name[playerid]);
    if(!strcmp(SVC_Type[playerid],"PD",true))
    {
        if(SVC_StaffMode[playerid])
            format(list,sizeof(list),"Weapon License\nLumber License\nVehicle Plate\nCriminal Clearance Certificate (active status)");
        else
            format(list,sizeof(list),"Weapon License\nBasic Driver License\nLumber License\nCommercial Driver License\nVehicle Plate");
    }
    else if(!strcmp(SVC_Type[playerid],"GOV",true))
        format(list,sizeof(list),"Arch ID Card\nSell House to Government\nSell Business to Government\nSell Workshop to Government");
    else if(!strcmp(SVC_Type[playerid],"MD",true))
    {
        if(SVC_StaffMode[playerid])
            format(list,sizeof(list),"Health Certificate\nMedicine\nAntidepressant\nBandage");
        else
            format(list,sizeof(list),"Medicine\nAntidepressant\nBandage");
    }
    else if(!strcmp(SVC_Type[playerid],"NEWS",true))
    {
        if(SVC_StaffMode[playerid])
            format(list,sizeof(list),"Advertisement\nBroadcast On/Off\nSend Broadcast\nInvite Guest\nRemove Guest\nGuest LIVE");
        else
            format(list,sizeof(list),"Advertisement");
    }
    else if(!strcmp(SVC_Type[playerid],"RESTO",true))
        return FactionResto_ShowPublicMenu(playerid,SVC_Faction[playerid],SVC_TargetId[playerid]);
    else
        return Error(playerid,"Layanan mandiri untuk faction ini belum diaktifkan.");
    ShowPlayerDialog(playerid,SVC_MENU,DIALOG_STYLE_LIST,title,list,"Select","Close");
    return 1;
}

stock FactionServices_OpenStaff(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn])
        return Error(playerid,"Kamu harus login untuk menggunakan /fservice.");
    if(pData[playerid][pFaction]<1)
        return Error(playerid,"Kamu bukan anggota faction.");
    if(!pData[playerid][pOnDuty])
        return Error(playerid,"Kamu harus On Duty untuk memberikan layanan faction.");
    new query[768],Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT f.type,f.name,p.posx,p.posy,p.posz,p.world,p.interior FROM factions f JOIN faction_points p ON p.faction_id=f.id AND p.point_type='faction_service' WHERE f.id=%d AND f.is_active=1 AND Faction_HasPermission(f.id,%d,'service.staff')=1 AND p.world=%d AND p.interior=%d AND POW(p.posx-(%f),2)+POW(p.posy-(%f),2)+POW(p.posz-(%f),2)<=64.0 ORDER BY POW(p.posx-(%f),2)+POW(p.posy-(%f),2)+POW(p.posz-(%f),2),p.id LIMIT 1",
        pData[playerid][pFaction],pData[playerid][pFactionRank],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z,x,y,z);
    mysql_tquery(g_SQL,query,"FactionServices_OnStaff","dd",playerid,pData[playerid][pID]);
    return 1;
}
stock FactionServices_ShowNearby(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        !pData[playerid][pOnDuty]||pData[playerid][pFaction]!=SVC_Faction[playerid])
        return Error(playerid,"Status On Duty atau faction berubah.");
    SVC_TargetCount[playerid]=0;
    new list[2048],line[96];
    format(list,sizeof(list),"Player\tID\n");
    foreach(new i:Player)
    {
        if(i==playerid||!pData[i][IsLoggedIn]) continue;
        if(GetPlayerVirtualWorld(i)!=GetPlayerVirtualWorld(playerid)||
           GetPlayerInterior(i)!=GetPlayerInterior(playerid)) continue;
        new Float:px,Float:py,Float:pz;
        GetPlayerPos(i,px,py,pz);
        if(!IsPlayerInRangeOfPoint(playerid,5.0,px,py,pz)) continue;
        if(SVC_TargetCount[playerid]>=SVC_MAX_NEAR) break;
        SVC_TargetIds[playerid][SVC_TargetCount[playerid]]=i;
        format(line,sizeof(line),"%s\t%d\n",pData[i][pName],i);
        strcat(list,line);
        SVC_TargetCount[playerid]++;
    }
    if(!SVC_TargetCount[playerid]) return Error(playerid,"Tidak ada player di dekatmu.");
    return ShowPlayerDialog(playerid,SVC_NEARBY,DIALOG_STYLE_TABLIST_HEADERS,
        "Faction Service - Nearby Player",list,"Select","Close");
}

forward FactionServices_OnStaff(playerid,playerdbid);
public FactionServices_OnStaff(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||!pData[playerid][pOnDuty]) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat point Services atau permission petugas.");
    if(!cache_num_rows()) return Error(playerid,"Point Services faction belum dibuat atau rank kamu tidak memiliki permission service.staff.");
    cache_get_value_name(0,"type",SVC_Type[playerid],sizeof(SVC_Type[]));
    cache_get_value_name(0,"name",SVC_Name[playerid],sizeof(SVC_Name[]));
    SVC_Faction[playerid]=pData[playerid][pFaction];
    new Float:pointX,Float:pointY,Float:pointZ,pointWorld,pointInterior;
    cache_get_value_name_float(0,"posx",pointX);
    cache_get_value_name_float(0,"posy",pointY);
    cache_get_value_name_float(0,"posz",pointZ);
    cache_get_value_name_int(0,"world",pointWorld);
    cache_get_value_name_int(0,"interior",pointInterior);
    if(GetPlayerVirtualWorld(playerid)!=pointWorld||GetPlayerInterior(playerid)!=pointInterior||
       !IsPlayerInRangeOfPoint(playerid,8.0,pointX,pointY,pointZ))
        return Error(playerid,"Petugas harus berada di point Services faction.");
    SVC_StaffMode[playerid]=1;
    SVC_DriveMode[playerid]=0;
    SVC_DriveAction[playerid]=0;
    if(!strcmp(SVC_Type[playerid],"PD",true))
        return ShowPlayerDialog(playerid,SVC_STAFF_MAIN,DIALOG_STYLE_LIST,"PD Staff Service",
            "Drive Card\nOther Services","Select","Close");
    return FactionServices_ShowNearby(playerid);
}

stock FS_RequestDriveAction(actorid,targetid)
{
    if(!IsPlayerConnected(actorid)||!IsPlayerConnected(targetid)||
        !pData[actorid][pOnDuty]||!Faction_IsType(actorid,"PD")||
        !FactionServices_TargetNear(actorid,targetid))
        return Error(actorid,"Petugas PD dan target harus tetap berdekatan.");
    SVC_DriveActorDb[actorid]=pData[actorid][pID];
    SVC_DriveFaction[actorid]=pData[actorid][pFaction];
    SVC_DriveRank[actorid]=pData[actorid][pFactionRank];
    SVC_DriveTargetDb[actorid]=pData[targetid][pID];
    new permission[48],query[256];
    if(SVC_DriveAction[actorid]==SVC_ACT_DRIVER)
        format(permission,sizeof(permission),"service.driver_license");
    else
        format(permission,sizeof(permission),"service.truck_license");
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT Faction_HasPermission(%d,%d,'%e') AS allowed",
        pData[actorid][pFaction],pData[actorid][pFactionRank],permission);
    mysql_tquery(g_SQL,query,"SVC_OnDriveActionPermission","dddddddd",
        actorid,pData[actorid][pID],pData[actorid][pFaction],pData[actorid][pFactionRank],
        targetid,pData[targetid][pID],SVC_DriveMode[actorid],SVC_DriveAction[actorid]);
    return 1;
}
forward SVC_OnDriveActionPermission(actorid,actordb,factionid,rank,targetid,targetdb,mode,action);
public SVC_OnDriveActionPermission(actorid,actordb,factionid,rank,targetid,targetdb,mode,action)
{
    if(actorid<0||actorid>=MAX_PLAYERS||!IsPlayerConnected(actorid)||
        pData[actorid][pID]!=actordb||pData[actorid][pFaction]!=factionid||
        pData[actorid][pFactionRank]!=rank||!pData[actorid][pOnDuty]||
        !Faction_IsType(actorid,"PD")||SVC_DriveMode[actorid]!=mode||
        SVC_DriveAction[actorid]!=action||SVC_TargetId[actorid]!=targetid||
        !IsPlayerConnected(targetid)||pData[targetid][pID]!=targetdb||
        SVC_DriveTargetDb[actorid]!=targetdb||!FactionServices_TargetNear(actorid,targetid))
        return Error(actorid,"Sesi Drive Card berubah. Buka kembali /fservice.");
    if(mysql_errno(g_SQL)||!cache_num_rows())
        return Error(actorid,"Gagal memeriksa permission Drive Card.");
    new allowed;
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed) return Error(actorid,"Rank kamu tidak memiliki permission Drive Card yang diperlukan.");
    SVC_DriveMode[actorid]=0;
    if(mode==1) return FactionServices_StartQuiz(actorid,targetid,action);
    return FactionServices_PrintLicense(actorid,targetid,action);
}
stock FactionServices_PrintLicense(actorid,targetid,action)
{
    if(!IsPlayerConnected(actorid)||!IsPlayerConnected(targetid)||
        !pData[actorid][pOnDuty]||!FactionServices_TargetNear(actorid,targetid))
        return Error(actorid,"Petugas dan target harus tetap berdekatan.");
    if(action==SVC_ACT_DRIVER&&!GetPVarInt(targetid,"SVC_DRIVER_PASSED"))
        return Error(actorid,"Target belum lulus ujian praktik Basic Driver.");
    if(action==SVC_ACT_TRUCK&&!GetPVarInt(targetid,"SVC_TRUCK_PASSED"))
        return Error(actorid,"Target belum lulus ujian praktik Commercial Driver.");
    SVC_PrintTarget[actorid]=targetid;
    SVC_PrintTargetDb[actorid]=pData[targetid][pID];
    if(!FactionActivity_Start(actorid,"print loading","FactionServices_OnPrintComplete",action))
    {
        SVC_PrintTarget[actorid]=INVALID_PLAYER_ID;
        SVC_PrintTargetDb[actorid]=0;
        return Error(actorid,"TextDraw atau timer proses cetak gagal dibuat.");
    }
    Info(actorid,"Proses pencetakan Drive Card dimulai. Tunggu 10 detik.");
    Info(targetid,"Petugas sedang mencetak Drive Card kamu.");
    return 1;
}
forward FactionServices_OnPrintComplete(actorid,action);
public FactionServices_OnPrintComplete(actorid,action)
{
    if(actorid<0||actorid>=MAX_PLAYERS||!IsPlayerConnected(actorid)||
        !pData[actorid][IsLoggedIn]||!pData[actorid][pOnDuty]||!Faction_IsType(actorid,"PD"))
        return 1;
    new targetid=SVC_PrintTarget[actorid],targetdb=SVC_PrintTargetDb[actorid];
    SVC_PrintTarget[actorid]=INVALID_PLAYER_ID;
    SVC_PrintTargetDb[actorid]=0;
    if(targetid<0||targetid>=MAX_PLAYERS||!IsPlayerConnected(targetid)||
        !pData[targetid][IsLoggedIn]||pData[targetid][pID]!=targetdb||
        !FactionServices_TargetNear(actorid,targetid))
        return Error(actorid,"Pencetakan dibatalkan karena target sudah tidak berada di dekat petugas.");
    if(action==SVC_ACT_DRIVER)
    {
        pData[targetid][pDriveLic]=1;
        pData[targetid][pDriveLicTime]=gettime()+(86400*14);
        DeletePVar(targetid,"SVC_DRIVER_PASSED");
        UpdatePlayerData(targetid);
        Info(targetid,"Basic Driver Licence berhasil dicetak dan berlaku selama 14 hari.");
        Info(actorid,"Basic Driver Licence berhasil dicetak untuk %s.",pData[targetid][pName]);
        FactionCore_Log(pData[actorid][pFaction],targetdb,"DRIVER_CARD_PRINT","Basic Driver");
    }
    else if(action==SVC_ACT_TRUCK)
    {
        pData[targetid][pTruckLic]=1;
        pData[targetid][pTruckLicTime]=gettime()+(86400*14);
        DeletePVar(targetid,"SVC_TRUCK_PASSED");
        UpdatePlayerData(targetid);
        Info(targetid,"Commercial Driver Licence berhasil dicetak dan berlaku selama 14 hari.");
        Info(actorid,"Commercial Driver Licence berhasil dicetak untuk %s.",pData[targetid][pName]);
        FactionCore_Log(pData[actorid][pFaction],targetdb,"DRIVER_CARD_PRINT","Commercial Driver");
    }
    else return Error(actorid,"Jenis Drive Card tidak valid.");
    return 1;
}
stock FactionServices_ClearPhase2(playerid)
{
    SVC_Phase2Actor[playerid]=INVALID_PLAYER_ID;
    SVC_Phase2ActorDb[playerid]=0;
    SVC_Phase2Faction[playerid]=0;
    SVC_Phase2Action[playerid]=0;
    return 1;
}
forward FS_OnExamVehicleEnter(playerid,vehicleid);
public FS_OnExamVehicleEnter(playerid,vehicleid)
{
    if(FS_IsDriverExamCar(playerid,vehicleid))
    {
        SwitchVehicleEngine(vehicleid,false);
        SetPVarInt(playerid,"SVC_DRIVER_READY",0);
        Info(playerid,"Basic Driver: nyalakan mesin dengan /v engine. Checkpoint pertama muncul setelah mesin aktif.");
        return 1;
    }
    if(GetPVarInt(playerid,"SVC_TRUCK_TEST")&&SVC_TruckVehicle[playerid]==vehicleid)
    {
        SwitchVehicleEngine(vehicleid,false);
        SetPVarInt(playerid,"SVC_TRUCK_READY",0);
        Info(playerid,"Commercial Driver: nyalakan mesin dengan /v engine. Checkpoint pertama muncul setelah mesin aktif.");
        return 1;
    }
    return 0;
}
forward FactionServices_OnEngineStarted(playerid,vehicleid);
public FactionServices_OnEngineStarted(playerid,vehicleid)
{
    if(!IsPlayerConnected(playerid)||GetPlayerState(playerid)!=PLAYER_STATE_DRIVER||
        GetPlayerVehicleID(playerid)!=vehicleid||!GetEngineStatus(vehicleid)) return 0;
    if(FS_IsDriverExamCar(playerid,vehicleid))
    {
        if(!GetPVarInt(playerid,"SVC_DRIVER_READY"))
        {
            SetPVarInt(playerid,"SVC_DRIVER_READY",1);
            new step=GetPVarInt(playerid,"SVC_DRIVER_STEP");
            if(step<1) { step=1; SetPVarInt(playerid,"SVC_DRIVER_STEP",step); }
            FS_SetDriverCP(playerid,step);
            Info(playerid,"Mesin aktif. Rute Basic Driver dimulai dari titik 2; titik 1 adalah lokasi spawn.");
        }
        return 1;
    }
    if(GetPVarInt(playerid,"SVC_TRUCK_TEST")&&SVC_TruckVehicle[playerid]==vehicleid)
    {
        if(!GetPVarInt(playerid,"SVC_TRUCK_READY"))
        {
            SetPVarInt(playerid,"SVC_TRUCK_READY",1);
            new step=GetPVarInt(playerid,"SVC_TRUCK_STEP");
            if(step<1) { step=1; SetPVarInt(playerid,"SVC_TRUCK_STEP",step); }
            FS_SetTruckCP(playerid,step);
            Info(playerid,"Mesin Hauling aktif. Titik 1 adalah lokasi spawn; titik muatan berada di titik 11.");
        }
        return 1;
    }
    return 0;
}

stock FactionServices_TargetNear(actorid,targetid)
{
    if(!IsPlayerConnected(actorid)||!IsPlayerConnected(targetid)) return 0;
    if(GetPlayerVirtualWorld(actorid)!=GetPlayerVirtualWorld(targetid)||
       GetPlayerInterior(actorid)!=GetPlayerInterior(targetid)) return 0;
    new Float:x,Float:y,Float:z;
    GetPlayerPos(targetid,x,y,z);
    return IsPlayerInRangeOfPoint(actorid,5.0,x,y,z);
}

stock FactionServices_ClearQuiz(playerid)
{
    SVC_QuizActor[playerid]=INVALID_PLAYER_ID;
    SVC_QuizActorDb[playerid]=0;
    SVC_QuizActorFaction[playerid]=0;
    SVC_QuizAction[playerid]=0;
    SVC_QuizStep[playerid]=0;
    SVC_QuizScore[playerid]=0;
    return 1;
}

stock FactionServices_QuizActorValid(targetid)
{
    if(targetid<0||targetid>=MAX_PLAYERS||!IsPlayerConnected(targetid)||
        !pData[targetid][IsLoggedIn]) return 0;

    new actorid=SVC_QuizActor[targetid];
    if(actorid==targetid) return 1;
    if(actorid<0||actorid>=MAX_PLAYERS||!IsPlayerConnected(actorid)||
        !pData[actorid][IsLoggedIn]||pData[actorid][pID]!=SVC_QuizActorDb[targetid])
        return 0;
    if(!SVC_StaffMode[actorid]||!pData[actorid][pOnDuty]||
        pData[actorid][pFaction]!=SVC_QuizActorFaction[targetid]||
        SVC_TargetId[actorid]!=targetid||!FactionServices_TargetNear(actorid,targetid))
        return 0;
    return 1;
}

stock FactionServices_StartQuiz(actorid,targetid,action)
{
    if(actorid<0||actorid>=MAX_PLAYERS||targetid<0||targetid>=MAX_PLAYERS||
        !IsPlayerConnected(actorid)||!IsPlayerConnected(targetid)||
        !pData[actorid][IsLoggedIn]||!pData[targetid][IsLoggedIn]||
        (action!=SVC_ACT_DRIVER&&action!=SVC_ACT_TRUCK))
        return 0;
    if(SVC_QuizAction[targetid]!=0)
        return Error(actorid,"Player tersebut sedang menjalani ujian teori.");
    if(actorid!=targetid&&(!SVC_StaffMode[actorid]||!pData[actorid][pOnDuty]||
        !FactionServices_TargetNear(actorid,targetid)))
        return Error(actorid,"Petugas harus On Duty dan target berada di dekatnya.");

    SVC_QuizActor[targetid]=actorid;
    SVC_QuizActorDb[targetid]=pData[actorid][pID];
    SVC_QuizActorFaction[targetid]=(actorid==targetid)?0:pData[actorid][pFaction];
    SVC_QuizAction[targetid]=action;
    SVC_QuizStep[targetid]=0;
    SVC_QuizScore[targetid]=0;

    new title[64],message[256];
    if(action==SVC_ACT_TRUCK)
    {
        format(title,sizeof(title),"Commercial Driver Theory");
        format(message,sizeof(message),"Kamu akan memulai ujian Commercial Driver License.\n\nBank berisi 30 soal Commercial. Sistem memilih 10 soal secara acak untuk ujian ini.\nNilai minimal untuk lulus adalah 7 jawaban benar dari 10.\n\nSoal belum dimuat sebelum kamu menyetujui.\n\nApakah kamu bersedia memulai ujian?");
    }
    else
    {
        format(title,sizeof(title),"Basic Driving Theory");
        format(message,sizeof(message),"Kamu akan memulai ujian Basic Driver License.\n\nBank berisi 30 soal Basic. Sistem memilih 10 soal secara acak untuk ujian ini.\nNilai minimal untuk lulus adalah 7 jawaban benar dari 10.\n\nSoal belum dimuat sebelum kamu menyetujui.\n\nApakah kamu bersedia memulai ujian?");
    }
    if(actorid!=targetid)
        Info(actorid,"Menunggu persetujuan target untuk memulai ujian teori.");
    return ShowPlayerDialog(targetid,SVC_QUIZ_CONFIRM,DIALOG_STYLE_MSGBOX,
        title,message,"Yes","No");
}

stock FactionServices_LoadQuiz(targetid)
{
    new pool[SVC_QUIZ_POOL_COUNT];
    for(new i;i<SVC_QUIZ_POOL_COUNT;i++) pool[i]=i;

    // Partial Fisher-Yates: pick 10 unique questions from the 30-question bank.
    for(new i;i<SVC_QUIZ_COUNT;i++)
    {
        new pick=i+random(SVC_QUIZ_POOL_COUNT-i);
        new swap=pool[i];
        pool[i]=pool[pick];
        pool[pick]=swap;
        SVC_QuizIds[targetid][i]=pool[i];
    }
    SVC_QuizStep[targetid]=0;
    SVC_QuizScore[targetid]=0;
    Info(targetid,"Ujian dimulai. Jawab 10 soal acak dari bank 30 soal; minimal 7 jawaban benar untuk lulus.");
    return FactionServices_ShowQuiz(targetid);
}

stock FactionServices_GetQuestion(action,questionid,question[],questionlen,options[][64],&correct)
{
    if(questionid<0||questionid>=SVC_QUIZ_POOL_COUNT) return 0;
    if(action==SVC_ACT_TRUCK)
    {
        switch(questionid)
        {
        case 0:
        {
            format(question,questionlen,"Apa yang diperiksa sebelum mengoperasikan truck?");
            format(options[0],64,"Radio dan stiker saja");
            format(options[1],64,"Cat bodi saja");
            format(options[2],64,"Rem, ban, lampu, dan kemudi");
            format(options[3],64,"Klakson saja");
            correct=2;
        }
        case 1:
        {
            format(question,questionlen,"Bagaimana muatan truck harus ditempatkan?");
            format(options[0],64,"Dibiarkan bergerak bebas");
            format(options[1],64,"Hanya di sisi belakang");
            format(options[2],64,"Ditumpuk setinggi mungkin");
            format(options[3],64,"Diikat dan diamankan dengan benar");
            correct=3;
        }
        case 2:
        {
            format(question,questionlen,"Mengapa distribusi muatan harus seimbang?");
            format(options[0],64,"Menjaga kestabilan kendaraan");
            format(options[1],64,"Agar truck selalu miring");
            format(options[2],64,"Agar pengereman lebih sulit");
            format(options[3],64,"Supaya ban cepat aus");
            correct=0;
        }
        case 3:
        {
            format(question,questionlen,"Saat truck berbelok, pengemudi perlu...");
            format(options[0],64,"Memotong tikungan tajam");
            format(options[1],64,"Memperhitungkan ruang belok lebih lebar");
            format(options[2],64,"Mempercepat di tengah belokan");
            format(options[3],64,"Mengabaikan sisi belakang");
            correct=1;
        }
        case 4:
        {
            format(question,questionlen,"Apa risiko utama titik buta truck?");
            format(options[0],64,"Lampu menjadi redup");
            format(options[1],64,"Konsumsi bahan bakar turun");
            format(options[2],64,"Pengguna jalan tidak terlihat");
            format(options[3],64,"Klakson tidak berfungsi");
            correct=2;
        }
        case 5:
        {
            format(question,questionlen,"Mengapa truck butuh jarak berhenti lebih jauh?");
            format(options[0],64,"Karena kaca lebih tinggi");
            format(options[1],64,"Karena kursi lebih berat");
            format(options[2],64,"Karena warna kendaraan");
            format(options[3],64,"Karena massa kendaraan dan muatan");
            correct=3;
        }
        case 6:
        {
            format(question,questionlen,"Saat turunan panjang dengan muatan, gunakan...");
            format(options[0],64,"Gigi sesuai dan kendali kecepatan");
            format(options[1],64,"Gigi netral");
            format(options[2],64,"Kecepatan maksimum");
            format(options[3],64,"Mesin dimatikan");
            correct=0;
        }
        case 7:
        {
            format(question,questionlen,"Lampu indikator rem menyala. Kamu harus...");
            format(options[0],64,"Melanjutkan perjalanan cepat");
            format(options[1],64,"Berhenti di tempat aman dan periksa");
            format(options[2],64,"Mengabaikan indikator");
            format(options[3],64,"Menambah muatan");
            correct=1;
        }
        case 8:
        {
            format(question,questionlen,"Jika ban truck pecah saat berjalan, lakukan...");
            format(options[0],64,"Membanting setir");
            format(options[1],64,"Mengerem mendadak");
            format(options[2],64,"Pegang kendali dan kurangi laju bertahap");
            format(options[3],64,"Mempercepat kendaraan");
            correct=2;
        }
        case 9:
        {
            format(question,questionlen,"Sebelum melewati jembatan, periksa...");
            format(options[0],64,"Warna jembatan");
            format(options[1],64,"Jumlah kendaraan saja");
            format(options[2],64,"Panjang kendaraan saja");
            format(options[3],64,"Batas tinggi dan berat yang diizinkan");
            correct=3;
        }
        case 10:
        {
            format(question,questionlen,"Mengapa batas berat jembatan wajib dipatuhi?");
            format(options[0],64,"Mencegah beban berlebih pada struktur");
            format(options[1],64,"Agar truck melaju lebih cepat");
            format(options[2],64,"Supaya muatan berpindah");
            format(options[3],64,"Agar tidak perlu pemeriksaan");
            correct=0;
        }
        case 11:
        {
            format(question,questionlen,"Saat parkir di area bongkar muat, aktifkan...");
            format(options[0],64,"Lampu kabin saja");
            format(options[1],64,"Rem parkir dan amankan kendaraan");
            format(options[2],64,"Pedal gas");
            format(options[3],64,"Lampu jauh terus-menerus");
            correct=1;
        }
        case 12:
        {
            format(question,questionlen,"Apa cara paling aman saat mundur di area sempit?");
            format(options[0],64,"Mundur cepat tanpa berhenti");
            format(options[1],64,"Mengandalkan klakson saja");
            format(options[2],64,"Gunakan pemandu dan periksa sekitar");
            format(options[3],64,"Menutup spion");
            correct=2;
        }
        case 13:
        {
            format(question,questionlen,"Jika trailer mulai bergoyang, hindari...");
            format(options[0],64,"Menjaga arah dengan tenang");
            format(options[1],64,"Mengurangi kecepatan secara halus");
            format(options[2],64,"Memperhatikan ruang sekitar");
            format(options[3],64,"Gerakan setir atau pengereman mendadak");
            correct=3;
        }
        case 14:
        {
            format(question,questionlen,"Mengapa truck bermuatan perlu pelan di tikungan?");
            format(options[0],64,"Pusat gravitasi dan risiko terguling");
            format(options[1],64,"Agar muatan bergeser");
            format(options[2],64,"Agar rem menjadi dingin");
            format(options[3],64,"Supaya lampu lebih terang");
            correct=0;
        }
        case 15:
        {
            format(question,questionlen,"Apa arti tail swing pada truck panjang?");
            format(options[0],64,"Ban depan terkunci");
            format(options[1],64,"Bagian belakang melebar saat berbelok");
            format(options[2],64,"Lampu belakang berkedip");
            format(options[3],64,"Muatan menjadi lebih ringan");
            correct=1;
        }
        case 16:
        {
            format(question,questionlen,"Sebelum memilih rute truck, periksa...");
            format(options[0],64,"Tempat makan saja");
            format(options[1],64,"Warna jalan");
            format(options[2],64,"Batas tinggi, berat, dan larangan kendaraan");
            format(options[3],64,"Jumlah lampu lalu lintas");
            correct=2;
        }
        case 17:
        {
            format(question,questionlen,"Pemeriksaan lampu truck bertujuan untuk...");
            format(options[0],64,"Mempercantik kendaraan");
            format(options[1],64,"Menghemat klakson");
            format(options[2],64,"Mengubah berat muatan");
            format(options[3],64,"Memastikan terlihat dan memberi isyarat");
            correct=3;
        }
        case 18:
        {
            format(question,questionlen,"Mengapa jarak aman truck harus lebih panjang?");
            format(options[0],64,"Waktu dan jarak berhenti lebih besar");
            format(options[1],64,"Agar kendaraan lain tidak lewat");
            format(options[2],64,"Supaya muatan bergeser");
            format(options[3],64,"Karena spion lebih kecil");
            correct=0;
        }
        case 19:
        {
            format(question,questionlen,"Apa tindakan saat pengemudi truck kelelahan?");
            format(options[0],64,"Memaksakan perjalanan");
            format(options[1],64,"Berhenti aman dan beristirahat");
            format(options[2],64,"Menambah kecepatan");
            format(options[3],64,"Mengandalkan klakson");
            correct=1;
        }
        case 20:
        {
            format(question,questionlen,"Ban truck terlalu panas. Tindakan aman adalah...");
            format(options[0],64,"Menyiramnya saat melaju");
            format(options[1],64,"Melanjutkan dengan kecepatan tinggi");
            format(options[2],64,"Berhenti aman dan periksa kondisi");
            format(options[3],64,"Menambah muatan");
            correct=2;
        }
        case 21:
        {
            format(question,questionlen,"Saat hujan membawa muatan berat, lakukan...");
            format(options[0],64,"Mengerem mendadak");
            format(options[1],64,"Mengikuti kendaraan depan rapat");
            format(options[2],64,"Mempercepat di tikungan");
            format(options[3],64,"Kurangi kecepatan dan tambah jarak");
            correct=3;
        }
        case 22:
        {
            format(question,questionlen,"Di area konstruksi, truck harus...");
            format(options[0],64,"Mengurangi kecepatan dan perhatikan ruang");
            format(options[1],64,"Memaksa kendaraan lain menepi");
            format(options[2],64,"Menyalip tanpa melihat");
            format(options[3],64,"Mengabaikan petugas jalan");
            correct=0;
        }
        case 23:
        {
            format(question,questionlen,"Mengapa muatan dicek kembali setelah berhenti?");
            format(options[0],64,"Warna muatan dapat berubah");
            format(options[1],64,"Ikatannya bisa bergeser atau longgar");
            format(options[2],64,"Truck menjadi lebih pendek");
            format(options[3],64,"Lampu sein berubah");
            correct=1;
        }
        case 24:
        {
            format(question,questionlen,"Jika truck harus berhenti darurat di jalan...");
            format(options[0],64,"Berhenti di tikungan buta");
            format(options[1],64,"Membiarkan kendaraan tanpa tanda");
            format(options[2],64,"Pilih lokasi aman dan nyalakan tanda peringatan");
            format(options[3],64,"Berdiri di lajur lalu lintas");
            correct=2;
        }
        case 25:
        {
            format(question,questionlen,"Sebelum berpindah lajur dengan truck, periksa...");
            format(options[0],64,"Mengandalkan spion tengah saja");
            format(options[1],64,"Langsung berpindah");
            format(options[2],64,"Membunyikan klakson saja");
            format(options[3],64,"Periksa spion, titik buta, dan beri isyarat");
            correct=3;
        }
        case 26:
        {
            format(question,questionlen,"Saat angin samping kuat mengenai trailer...");
            format(options[0],64,"Kurangi kecepatan dan jaga kendali");
            format(options[1],64,"Melepas kemudi");
            format(options[2],64,"Mempercepat mendadak");
            format(options[3],64,"Berbelok tajam");
            correct=0;
        }
        case 27:
        {
            format(question,questionlen,"Saat truck berbelok kanan, perhatikan...");
            format(options[0],64,"Hanya kendaraan di depan");
            format(options[1],64,"Ruang sisi dalam dan belakang kendaraan");
            format(options[2],64,"Radio dan dashboard");
            format(options[3],64,"Kendaraan jauh di belakang saja");
            correct=1;
        }
        case 28:
        {
            format(question,questionlen,"Sebelum meninggalkan truck, pastikan...");
            format(options[0],64,"Muatan tidak perlu diamankan");
            format(options[1],64,"Mesin tetap digas");
            format(options[2],64,"Rem parkir aktif dan kendaraan aman");
            format(options[3],64,"Kunci ditinggal di kendaraan");
            correct=2;
        }
        case 29:
        {
            format(question,questionlen,"Kecepatan truck bermuatan mengikuti...");
            format(options[0],64,"Target waktu saja");
            format(options[1],64,"Kecepatan kendaraan lain");
            format(options[2],64,"Kondisi ban saja");
            format(options[3],64,"Muatan, cuaca, dan kondisi jalan");
            correct=3;
        }
        default: return 0;
        }
        return 1;
    }
    if(action==SVC_ACT_DRIVER)
    {
        switch(questionid)
        {
        case 0:
        {
            format(question,questionlen,"Apa tindakan saat lampu lalu lintas merah?");
            format(options[0],64,"Berhenti sebelum garis");
            format(options[1],64,"Tetap jalan jika sepi");
            format(options[2],64,"Mempercepat kendaraan");
            format(options[3],64,"Membunyikan klakson");
            correct=0;
        }
        case 1:
        {
            format(question,questionlen,"Apa arti rambu STOP?");
            format(options[0],64,"Dilarang parkir");
            format(options[1],64,"Wajib berhenti penuh");
            format(options[2],64,"Jalan satu arah");
            format(options[3],64,"Batas kecepatan minimum");
            correct=1;
        }
        case 2:
        {
            format(question,questionlen,"Ambulans bersirene mendekat. Kamu harus...");
            format(options[0],64,"Mengikuti dari belakang");
            format(options[1],64,"Menutup persimpangan");
            format(options[2],64,"Memberi jalan dengan aman");
            format(options[3],64,"Mempercepat kendaraan");
            correct=2;
        }
        case 3:
        {
            format(question,questionlen,"Kapan sabuk pengaman wajib dipakai?");
            format(options[0],64,"Hanya di jalan tol");
            format(options[1],64,"Hanya saat hujan");
            format(options[2],64,"Hanya pengemudi baru");
            format(options[3],64,"Setiap kali berkendara");
            correct=3;
        }
        case 4:
        {
            format(question,questionlen,"Apa arti garis tengah jalan utuh?");
            format(options[0],64,"Jangan melintasi atau menyalip");
            format(options[1],64,"Boleh menyalip kapan saja");
            format(options[2],64,"Wajib berhenti di garis");
            format(options[3],64,"Jalur khusus parkir");
            correct=0;
        }
        case 5:
        {
            format(question,questionlen,"Apa tindakan aman saat hujan deras?");
            format(options[0],64,"Menambah kecepatan");
            format(options[1],64,"Kurangi kecepatan dan jaga jarak");
            format(options[2],64,"Matikan lampu kendaraan");
            format(options[3],64,"Mengikuti kendaraan depan dekat");
            correct=1;
        }
        case 6:
        {
            format(question,questionlen,"Sebelum berbelok, pengemudi harus...");
            format(options[0],64,"Langsung memutar setir");
            format(options[1],64,"Mengerem mendadak");
            format(options[2],64,"Menyalakan lampu sein");
            format(options[3],64,"Menutup kaca kendaraan");
            correct=2;
        }
        case 7:
        {
            format(question,questionlen,"Mengapa jarak dengan kendaraan depan penting?");
            format(options[0],64,"Agar mudah menyalip");
            format(options[1],64,"Agar tidak perlu mengerem");
            format(options[2],64,"Agar bisa melaju lebih cepat");
            format(options[3],64,"Memberi ruang untuk berhenti");
            correct=3;
        }
        case 8:
        {
            format(question,questionlen,"Palang kereta mulai turun. Kamu harus...");
            format(options[0],64,"Berhenti dan menunggu");
            format(options[1],64,"Menerobos sebelum kereta");
            format(options[2],64,"Berhenti di atas rel");
            format(options[3],64,"Mendahului kendaraan lain");
            correct=0;
        }
        case 9:
        {
            format(question,questionlen,"Kendaraan bermasalah di jalan. Kamu harus...");
            format(options[0],64,"Berhenti di tikungan");
            format(options[1],64,"Menepi ke tempat aman");
            format(options[2],64,"Tetap melaju cepat");
            format(options[3],64,"Mematikan semua lampu");
            correct=1;
        }
        case 10:
        {
            format(question,questionlen,"Menggunakan ponsel saat mengemudi dapat...");
            format(options[0],64,"Meningkatkan konsentrasi");
            format(options[1],64,"Memperpendek jarak pengereman");
            format(options[2],64,"Mengalihkan perhatian");
            format(options[3],64,"Menstabilkan kendaraan");
            correct=2;
        }
        case 11:
        {
            format(question,questionlen,"Di mana kendaraan dilarang berhenti?");
            format(options[0],64,"Di area parkir resmi");
            format(options[1],64,"Di garasi pribadi");
            format(options[2],64,"Di tempat yang diizinkan");
            format(options[3],64,"Di depan akses darurat");
            correct=3;
        }
        case 12:
        {
            format(question,questionlen,"Sebelum berpindah jalur, periksa...");
            format(options[0],64,"Spion dan titik buta");
            format(options[1],64,"Radio kendaraan");
            format(options[2],64,"Klakson saja");
            format(options[3],64,"Kecepatan kendaraan lain saja");
            correct=0;
        }
        case 13:
        {
            format(question,questionlen,"Pejalan kaki menyeberang di zebra cross. Kamu...");
            format(options[0],64,"Membunyikan klakson terus");
            format(options[1],64,"Memberi kesempatan menyeberang");
            format(options[2],64,"Mempercepat kendaraan");
            format(options[3],64,"Menghalangi penyeberangan");
            correct=1;
        }
        case 14:
        {
            format(question,questionlen,"Kapan posisi spion sebaiknya diatur?");
            format(options[0],64,"Saat sedang menikung");
            format(options[1],64,"Setelah perjalanan selesai");
            format(options[2],64,"Sebelum mulai berkendara");
            format(options[3],64,"Hanya saat hujan");
            correct=2;
        }
        case 15:
        {
            format(question,questionlen,"Saat jarak pandang berkabut, kamu perlu...");
            format(options[0],64,"Mempercepat kendaraan");
            format(options[1],64,"Mengikuti lampu jauh mobil depan");
            format(options[2],64,"Berhenti di tengah jalan");
            format(options[3],64,"Mengurangi kecepatan dan menambah jarak");
            correct=3;
        }
        case 16:
        {
            format(question,questionlen,"Pemeriksaan ban sebelum berkendara meliputi...");
            format(options[0],64,"Tekanan dan kondisi tapak ban");
            format(options[1],64,"Warna velg saja");
            format(options[2],64,"Merek ban saja");
            format(options[3],64,"Jumlah baut audio");
            correct=0;
        }
        case 17:
        {
            format(question,questionlen,"Jika kendaraan mogok di lajur jalan, lakukan...");
            format(options[0],64,"Tinggalkan kendaraan di lajur");
            format(options[1],64,"Pindahkan ke tempat aman bila memungkinkan");
            format(options[2],64,"Berdiri di belakang kendaraan");
            format(options[3],64,"Mengabaikan pengemudi lain");
            correct=1;
        }
        case 18:
        {
            format(question,questionlen,"Saat mendekati persimpangan tanpa lampu, kamu...");
            format(options[0],64,"Langsung mempercepat");
            format(options[1],64,"Mengikuti kendaraan depan");
            format(options[2],64,"Kurangi kecepatan dan amati sekitar");
            format(options[3],64,"Menutup pandangan dengan klakson");
            correct=2;
        }
        case 19:
        {
            format(question,questionlen,"Kecepatan berkendara harus mengikuti...");
            format(options[0],64,"Kecepatan kendaraan tercepat");
            format(options[1],64,"Keinginan penumpang");
            format(options[2],64,"Kecepatan maksimum kendaraan");
            format(options[3],64,"Batas jalan dan kondisi sekitar");
            correct=3;
        }
        case 20:
        {
            format(question,questionlen,"Saat jalan menurun panjang, gunakan...");
            format(options[0],64,"Gigi rendah dan kendali kecepatan");
            format(options[1],64,"Gigi netral sepanjang turunan");
            format(options[2],64,"Akselerasi penuh");
            format(options[3],64,"Mesin dimatikan");
            correct=0;
        }
        case 21:
        {
            format(question,questionlen,"Saat parkir di tanjakan, kamu perlu...");
            format(options[0],64,"Membiarkan kendaraan netral");
            format(options[1],64,"Mengaktifkan rem parkir");
            format(options[2],64,"Meninggalkan mesin menyala");
            format(options[3],64,"Mengandalkan pedal gas");
            correct=1;
        }
        case 22:
        {
            format(question,questionlen,"Jika mulai mengantuk saat mengemudi...");
            format(options[0],64,"Menaikkan volume musik saja");
            format(options[1],64,"Mempercepat agar cepat tiba");
            format(options[2],64,"Berhenti di tempat aman untuk istirahat");
            format(options[3],64,"Membuka ponsel");
            correct=2;
        }
        case 23:
        {
            format(question,questionlen,"Ketika melewati kawasan sekolah, kamu harus...");
            format(options[0],64,"Membunyikan klakson terus");
            format(options[1],64,"Menyalip kendaraan lain");
            format(options[2],64,"Menjaga kecepatan tinggi");
            format(options[3],64,"Mengurangi kecepatan dan waspada");
            correct=3;
        }
        case 24:
        {
            format(question,questionlen,"Saat berbagi jalan dengan sepeda motor...");
            format(options[0],64,"Jaga jarak dan beri ruang aman");
            format(options[1],64,"Memepet agar cepat lewat");
            format(options[2],64,"Menutup jalurnya");
            format(options[3],64,"Mengabaikan spion");
            correct=0;
        }
        case 25:
        {
            format(question,questionlen,"Saat berkendara malam hari, pastikan...");
            format(options[0],64,"Lampu kabin selalu terang");
            format(options[1],64,"Lampu kendaraan berfungsi baik");
            format(options[2],64,"Lampu depan dimatikan");
            format(options[3],64,"Mengikuti kendaraan lain sangat dekat");
            correct=1;
        }
        case 26:
        {
            format(question,questionlen,"Klakson sebaiknya digunakan untuk...");
            format(options[0],64,"Menyuruh kendaraan lain ngebut");
            format(options[1],64,"Menggantikan lampu sein");
            format(options[2],64,"Memberi peringatan bila diperlukan");
            format(options[3],64,"Memaksa pejalan kaki berhenti");
            correct=2;
        }
        case 27:
        {
            format(question,questionlen,"Jika kendaraan selip di jalan licin...");
            format(options[0],64,"Membanting setir mendadak");
            format(options[1],64,"Menambah gas penuh");
            format(options[2],64,"Mengerem sekeras mungkin");
            format(options[3],64,"Kurangi laju secara halus dan kendalikan");
            correct=3;
        }
        case 28:
        {
            format(question,questionlen,"Tekanan ban yang tidak sesuai dapat...");
            format(options[0],64,"Mengurangi kendali dan keselamatan");
            format(options[1],64,"Selalu menghemat bahan bakar");
            format(options[2],64,"Membuat rem tidak diperlukan");
            format(options[3],64,"Menambah daya pandang");
            correct=0;
        }
        case 29:
        {
            format(question,questionlen,"Prinsip utama defensive driving adalah...");
            format(options[0],64,"Menganggap pengemudi lain selalu salah");
            format(options[1],64,"Antisipasi bahaya dan jaga ruang aman");
            format(options[2],64,"Selalu mendahului kendaraan lain");
            format(options[3],64,"Mengikuti kendaraan depan rapat");
            correct=1;
        }
        default: return 0;
        }
        return 1;
    }
    return 0;
}

stock FactionServices_ShowQuiz(playerid)
{
    if(SVC_QuizStep[playerid]>=SVC_QUIZ_COUNT) return 0;
    new question[96],options[4][64],correct,list[512],title[64],type[16];
    if(!FactionServices_GetQuestion(SVC_QuizAction[playerid],
        SVC_QuizIds[playerid][SVC_QuizStep[playerid]],question,sizeof(question),options,correct))
        return Error(playerid,"Bank soal ujian tidak valid. Silakan hubungi administrator.");

    if(SVC_QuizAction[playerid]==SVC_ACT_TRUCK)
        format(type,sizeof(type),"COMMERCIAL");
    else
        format(type,sizeof(type),"BASIC");
    format(title,sizeof(title),"PD THEORY | %s | %d/%d",
        type,SVC_QuizStep[playerid]+1,SVC_QUIZ_COUNT);

    // The question is in the dialog body/header row, not the 64-char dialog title.
    format(list,sizeof(list),
        "PERTANYAAN: %s\nA. %s\nB. %s\nC. %s\nD. %s",
        question,options[0],options[1],options[2],options[3]);
    return ShowPlayerDialog(playerid,SVC_QUIZ,DIALOG_STYLE_TABLIST_HEADERS,
        title,list,"Jawab","Keluar");
}

stock SVC_ShowPayConfirm(actorid,targetid)
{
    if(actorid<0||actorid>=MAX_PLAYERS||targetid<0||targetid>=MAX_PLAYERS||
        !IsPlayerConnected(actorid)||!IsPlayerConnected(targetid)||
        !pData[actorid][IsLoggedIn]||!pData[targetid][IsLoggedIn]) return 0;
    SVC_ConfirmActor[targetid]=actorid;
    SVC_ConfirmActorDb[targetid]=pData[actorid][pID];
    SVC_ConfirmTargetDb[targetid]=pData[targetid][pID];
    new message[256],title[72];
    if(actorid==targetid)
    {
        format(title,sizeof(title),"Konfirmasi Public Service");
        format(message,sizeof(message),"Layanan: %s\n\nPembayaran akan diproses dari uang cash kamu.\nPastikan layanan yang dipilih sudah benar.\n\nLanjutkan pembayaran?",SVC_PayService[actorid]);
    }
    else
    {
        format(title,sizeof(title),"Konfirmasi Layanan Faction");
        format(message,sizeof(message),"Petugas: %s\nLayanan: %s\n\nPembayaran akan diproses dari uang cash kamu.\n\nSetujui transaksi ini?",ReturnName(actorid),SVC_PayService[actorid]);
    }
    ShowPlayerDialog(targetid,SVC_PAY_CONFIRM,DIALOG_STYLE_MSGBOX,title,message,"Setuju","Tidak");
    return 1;
}
forward SVC_OnPayPermission(actorid,actordb,targetid,targetdb,action,overrideDb);
public SVC_OnPayPermission(actorid,actordb,targetid,targetdb,action,overrideDb)
{
    if(actorid<0||actorid>=MAX_PLAYERS) return 1;
    if(!IsPlayerConnected(actorid)||!pData[actorid][IsLoggedIn]||
        pData[actorid][pID]!=actordb||
        !IsPlayerConnected(targetid)||!pData[targetid][IsLoggedIn]||
        pData[targetid][pID]!=targetdb||
        SVC_PayActor[actorid]!=actorid||SVC_PayActorDb[actorid]!=actordb||
        SVC_PayTarget[actorid]!=targetid||SVC_PayTargetDb[actorid]!=targetdb||
        SVC_PayAction[actorid]!=action||SVC_PayOverride[actorid]!=overrideDb||
        pData[actorid][pFaction]!=SVC_PayFaction[actorid]||
        pData[actorid][pFactionRank]!=SVC_PayRank[actorid]||
        !pData[actorid][pOnDuty]||
        (actorid!=targetid&&!FactionServices_TargetNear(actorid,targetid)))
    {
        SVC_PayWaiting[actorid]=false;
        return 1;
    }
    if(mysql_errno(g_SQL)||!cache_num_rows())
    {
        SVC_PayWaiting[actorid]=false;
        return Error(actorid,"Gagal memvalidasi permission pembayaran layanan.");
    }
    new allowed;
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed)
    {
        SVC_PayWaiting[actorid]=false;
        return Error(actorid,"Rank kamu tidak memiliki permission %s.",SVC_PendingPerm[actorid]);
    }
    return SVC_ShowPayConfirm(actorid,targetid);
}
stock FactionServices_Pay(actorid,targetid,service[],action,actorDbOverride=0)
{
    if(!IsPlayerConnected(targetid)||!pData[targetid][IsLoggedIn]) return Error(actorid,"Player layanan tidak ditemukan.");
    if(!SVC_StaffMode[actorid]&&actorid!=targetid)
        return Error(actorid,"Sesi petugas layanan tidak aktif.");
    if(SVC_StaffMode[actorid])
    {
        if(!IsPlayerConnected(actorid)||!pData[actorid][IsLoggedIn]||!pData[actorid][pOnDuty]||
            pData[actorid][pFaction]!=SVC_Faction[actorid])
            return Error(actorid,"Petugas harus tetap On Duty di faction yang sama.");
        if(actorid!=targetid&&!FactionServices_TargetNear(actorid,targetid))
            return Error(actorid,"Player harus tetap berada di dekat petugas.");
        if(SVC_PayWaiting[actorid]||SVC_PendingAction[targetid])
            return Error(actorid,"Transaksi layanan player tersebut sedang diproses.");
        new permission[48],query[256];
        if(!strcmp(service,"news_advertisement",true))
            format(permission,sizeof(permission),"service.advertisement");
        else
            format(permission,sizeof(permission),"service.%s",service);
        format(SVC_PendingPerm[actorid],48,"%s",permission);
        SVC_PayWaiting[actorid]=true;
        SVC_PayActor[actorid]=actorid;
        SVC_PayActorDb[actorid]=pData[actorid][pID];
        SVC_PayTarget[actorid]=targetid;
        SVC_PayTargetDb[actorid]=pData[targetid][pID];
        SVC_PayAction[actorid]=action;
        SVC_PayOverride[actorid]=actorDbOverride;
        SVC_PayFaction[actorid]=pData[actorid][pFaction];
        SVC_PayRank[actorid]=pData[actorid][pFactionRank];
        format(SVC_PayService[actorid],40,"%s",service);
        mysql_format(g_SQL,query,sizeof(query),
            "SELECT Faction_HasPermission(%d,%d,'%e') AS allowed",
            pData[actorid][pFaction],pData[actorid][pFactionRank],permission);
        mysql_tquery(g_SQL,query,"SVC_OnPayPermission","dddddd",
            actorid,pData[actorid][pID],targetid,pData[targetid][pID],action,actorDbOverride);
        return 1;
    }
    SVC_PayWaiting[actorid]=true;
    SVC_PayActor[actorid]=actorid;
    SVC_PayActorDb[actorid]=pData[actorid][pID];
    SVC_PayTarget[actorid]=targetid;
    SVC_PayTargetDb[actorid]=pData[targetid][pID];
    SVC_PayAction[actorid]=action;
    SVC_PayOverride[actorid]=actorDbOverride;
    SVC_PayFaction[actorid]=pData[actorid][pFaction];
    SVC_PayRank[actorid]=pData[actorid][pFactionRank];
    format(SVC_PayService[actorid],40,"%s",service);
    return SVC_ShowPayConfirm(actorid,targetid);
}
stock FactionServices_PayNow(actorid,targetid,service[],action,actorDbOverride=0)
{
    if(!IsPlayerConnected(targetid)||!pData[targetid][IsLoggedIn]) return Error(actorid,"Player layanan tidak ditemukan.");
    if(actorid!=targetid)
    {
        if(!IsPlayerConnected(actorid)||!pData[actorid][IsLoggedIn]||!pData[actorid][pOnDuty]||
            pData[actorid][pFaction]!=SVC_Faction[actorid])
            return Error(actorid,"Petugas harus tetap On Duty di faction yang sama.");
        if(!FactionServices_TargetNear(actorid,targetid))
            return Error(actorid,"Player harus tetap berada di dekat petugas.");
    }
    else
    {
        foreach(new i:Player)
        {
            if(IsPlayerConnected(i)&&pData[i][IsLoggedIn]&&
                pData[i][pFaction]==SVC_Faction[actorid]&&pData[i][pOnDuty])
                return Error(actorid,"Petugas faction sudah On Duty. Silakan minta layanan langsung kepada petugas.");
        }
    }
    if(SVC_PendingAction[targetid]||SVC_InvoiceCreating[targetid])
        return Error(actorid,"Transaksi layanan atau penerbitan invoice player tersebut sedang diproses.");
    if(actorid==targetid&&!SVC_StaffMode[actorid])
    {
        new payload[128];
        if(action==SVC_ACT_NEWS_AD)
            format(payload,sizeof(payload),"%s",SVC_AdText[targetid]);
        return FS_CreatePublicInvoice(targetid,service,action,payload);
    }
    new actorDb=(actorDbOverride>0)?actorDbOverride:pData[actorid][pID];
    SVC_PendingAction[targetid]=action;
    SVC_PendingActor[targetid]=actorid;
    SVC_PendingActorDb[targetid]=actorDb;
    format(SVC_PendingCode[targetid],sizeof(SVC_PendingCode[]),"%s",service);
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_PayPublicService(%d,%d,'%e')",pData[targetid][pID],actorDb,service);
    mysql_tquery(g_SQL,query,"FactionServices_OnPaid","dddd",targetid,pData[targetid][pID],actorid,actorDb);
    return 1;
}
forward FactionServices_OnPaid(targetid,targetdbid,actorid,actordb);
public FactionServices_OnPaid(targetid,targetdbid,actorid,actordb)
{
    if(!cache_num_rows())
    {
        if(IsPlayerConnected(targetid)&&pData[targetid][pID]==targetdbid)
            SVC_PendingAction[targetid]=0;
        if(IsPlayerConnected(actorid)&&pData[actorid][pID]==actordb)
            Error(actorid,"Transaksi layanan gagal diproses oleh database.");
        return 1;
    }
    new success,reason,price,money;
    cache_get_value_name_int(0,"success",success);
    cache_get_value_name_int(0,"reason",reason);
    cache_get_value_name_int(0,"price",price);
    cache_get_value_name_int(0,"money",money);
    if(!success)
    {
        if(IsPlayerConnected(actorid)&&pData[actorid][pID]==actordb)
        {
            switch(reason)
            {
                case 1: Error(actorid,"Akun player tidak ditemukan.");
                case 2: Error(actorid,"Government Treasury belum tersedia.");
                case 3: Error(actorid,"Harga layanan belum diatur oleh GOV.");
                case 4: Error(actorid,"Uang cash player tidak mencukupi.");
                default: Error(actorid,"Pembayaran layanan gagal.");
            }
        }
        if(IsPlayerConnected(targetid)&&pData[targetid][pID]==targetdbid) SVC_PendingAction[targetid]=0;
        return 1;
    }
    if(!IsPlayerConnected(targetid)||pData[targetid][pID]!=targetdbid)
    {
        if(price>0)
        {
            new refund[256];
            mysql_format(g_SQL,refund,sizeof(refund),"CALL Faction_RefundPublicService(%d,%d,%d,'%e')",targetdbid,actordb,price,SVC_PendingCode[targetid]);
            mysql_tquery(g_SQL,refund);
        }
        return 1;
    }
    if(SVC_PendingAction[targetid]==SVC_ACT_PLATE&&!FactionServices_ApplyPlate(targetid))
    {
        if(price>0)
        {
            new refundPlate[256];
            mysql_format(g_SQL,refundPlate,sizeof(refundPlate),"CALL Faction_RefundPublicService(%d,%d,%d,'%e')",targetdbid,actordb,price,SVC_PendingCode[targetid]);
            mysql_tquery(g_SQL,refundPlate);
        }
        SVC_PendingAction[targetid]=0;
        return Error(targetid,"Kamu harus tetap mengendarai kendaraan pribadi milikmu. Biaya dikembalikan.");
    }
    if(SVC_PendingAction[targetid]==SVC_ACT_TRUCK&&!FactionServices_CreateTruckExam(targetid))
    {
        if(price>0)
        {
            new refund[256];
            mysql_format(g_SQL,refund,sizeof(refund),"CALL Faction_RefundPublicService(%d,%d,%d,'%e')",targetdbid,actordb,price,SVC_PendingCode[targetid]);
            mysql_tquery(g_SQL,refund);
        }
        SVC_PendingAction[targetid]=0;
        return Error(targetid,"Kendaraan ujian tidak dapat dibuat. Biaya telah dikembalikan.");
    }
    if(SVC_PendingAction[targetid]==SVC_ACT_NEWS_AD)
    {
        if(!SVC_AdText[targetid][0])
        {
            new refund[256];
            mysql_format(g_SQL,refund,sizeof(refund),"CALL Faction_RefundPublicService(%d,%d,%d,'%e')",targetdbid,actordb,price,SVC_PendingCode[targetid]);
            mysql_tquery(g_SQL,refund,"SVC_MedRefund","dddd",targetid,targetdbid,actorid,actordb);
            return Error(targetid,"Teks iklan kosong. Refund sedang diproses.");
        }
        foreach(new i:Player)
        {
            if(IsPlayerConnected(i)&&pData[i][pTogAds]==0)
                SendClientMessageEx(i,COLOR_ORANGE2,"[NEWS AD] %s: %s",pData[targetid][pName],SVC_AdText[targetid]);
        }
        SVC_AdText[targetid][0]=EOS;
    }
    else if(SVC_PendingAction[targetid]>=SVC_ACT_MEDICINE&&SVC_PendingAction[targetid]<=SVC_ACT_BANDAGE)
    {
        if(!FactionMD_GiveServiceItem(targetid,SVC_PendingAction[targetid]))
        {
            new refund[256];
            mysql_format(g_SQL,refund,sizeof(refund),"CALL Faction_RefundPublicService(%d,%d,%d,'%e')",targetdbid,actordb,price,SVC_PendingCode[targetid]);
            mysql_tquery(g_SQL,refund,"SVC_MedRefund","dddd",targetid,targetdbid,actorid,actordb);
            return Error(targetid,"Inventory tidak dapat menerima obat. Pengembalian pembayaran sedang diproses.");
        }
        Info(targetid,"Obat berhasil dibeli dari MD Services.");
    }
    ResetPlayerMoneyEx(targetid);
    GivePlayerMoneyEx(targetid,money);
    switch(SVC_PendingAction[targetid])
    {
        case SVC_ACT_WEAPON:
        {
            pData[targetid][pWeapLic]=1;
            pData[targetid][pWeapLicTime]=gettime()+(86400*14);
            Info(targetid,"Weapon License berhasil diterbitkan.");
        }
        case SVC_ACT_DRIVER:
        {
            if(!FactionServices_StartDriverExam(targetid))
            {
                new refund[256];
                mysql_format(g_SQL,refund,sizeof(refund),"CALL Faction_RefundPublicService(%d,%d,%d,'%e')",
                    targetdbid,actordb,price,SVC_PendingCode[targetid]);
                mysql_tquery(g_SQL,refund,"SVC_MedRefund","dddd",targetid,targetdbid,actorid,actordb);
                SVC_PendingAction[targetid]=0;
                return Error(targetid,"Kendaraan ujian sedang digunakan. Biaya dikembalikan, silakan daftar kembali.");
            }
        }
        case SVC_ACT_TRUCK:
        {
            SetPVarInt(targetid,"SVC_TRUCK_TEST",1);
            SetPVarInt(targetid,"SVC_TRUCK_STEP",0);
            FS_SetTruckCP(targetid,0);
            Info(targetid,"Teori Commercial Driver License lulus. Selesaikan rute dengan truck ujian.");
        }
        case SVC_ACT_LUMBER:
        {
            pData[targetid][pLumberLic]=1;
            pData[targetid][pLumberLicTime]=gettime()+(86400*14);
            Info(targetid,"Lumber License berhasil diterbitkan.");
        }
        case SVC_ACT_HEALTH_CERT:
        {
            pData[targetid][pHealthCertTime]=gettime()+(86400*14);
            Info(targetid,"Health Certificate berhasil diterbitkan oleh petugas MD.");
        }
        case SVC_ACT_CRIMINAL_CERT:
        {
            pData[targetid][pCriminalCertTime]=gettime()+(86400*14);
            Info(targetid,"Criminal Clearance Certificate berhasil diterbitkan petugas PD berdasarkan status kriminal aktif.");
        }
        case SVC_ACT_IDCARD:
        {
            pData[targetid][pIDCard]=1;
            pData[targetid][pIDCardTime]=gettime()+(86400*14);
            Info(targetid,"Arch ID Card berhasil diterbitkan.");
        }
    }
    UpdatePlayerData(targetid);
    if(actorid!=targetid&&IsPlayerConnected(actorid)&&pData[actorid][pID]==actordb&&
        pData[actorid][pFaction]==SVC_Faction[actorid]&&pData[actorid][pOnDuty])
    {
        if(SVC_PendingAction[targetid]==SVC_ACT_NEWS_AD)
            FactionServicePoints_Award(actorid,"advertisement");
        else
            FactionServicePoints_Award(actorid,"faction_service");
        Info(actorid,"Layanan berhasil diberikan kepada %s.",pData[targetid][pName]);
    }
    SVC_PendingAction[targetid]=0;
    return 1;
}


forward SVC_MedRefund(playerid,targetdbid,actorid,actordb);
public SVC_MedRefund(playerid,targetdbid,actorid,actordb)
{
    new success;
    if(cache_num_rows()) cache_get_value_name_int(0,"success",success);
    new query[160];
    mysql_format(g_SQL,query,sizeof(query),"SELECT money FROM players WHERE reg_id=%d LIMIT 1",targetdbid);
    mysql_tquery(g_SQL,query,"SVC_MedRefundBal","ddddd",playerid,targetdbid,actorid,actordb,success);
    return 1;
}
forward SVC_MedRefundBal(playerid,targetdbid,actorid,actordb,refunded);
public SVC_MedRefundBal(playerid,targetdbid,actorid,actordb,refunded)
{
    if(!cache_num_rows()) return 1;
    new money;
    cache_get_value_name_int(0,"money",money);
    if(IsPlayerConnected(playerid)&&pData[playerid][pID]==targetdbid)
    {
        ResetPlayerMoneyEx(playerid);
        GivePlayerMoneyEx(playerid,money);
        SVC_PendingAction[playerid]=0;
        if(refunded) Info(playerid,"Pembayaran obat dikembalikan penuh.");
        else Error(playerid,"Refund gagal. Kas GOV perlu diperiksa administrator.");
    }
    if(IsPlayerConnected(actorid)&&pData[actorid][pID]==actordb)
    {
        if(refunded) Info(actorid,"Pembelian obat gagal dan pembayaran target telah dikembalikan.");
        else Error(actorid,"Pembelian obat gagal dan refund belum berhasil. Periksa kas GOV.");
    }
    return 1;
}

stock FactionServices_ApplyPlate(playerid)
{
    if(!IsPlayerConnected(playerid)||GetPlayerState(playerid)!=PLAYER_STATE_DRIVER) return 0;
    new vehicleid=GetPlayerVehicleID(playerid),dbid=pData[playerid][pID];
    foreach(new i:PVehicles)
    {
        if(pvData[i][cVeh]!=vehicleid||pvData[i][cOwner]!=dbid) continue;
        Vehicle_GetStatus(i);
        new plate[32],query[256];
        format(plate,sizeof(plate),"R %d RP",RandomEx(1111,9999));
        format(pvData[i][cPlate],32,"%s",plate);
        pvData[i][cPlateTime]=gettime()+(15*86400);
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE vehicle SET plate='%e',plate_time=%d WHERE id=%d AND owner=%d",
            pvData[i][cPlate],pvData[i][cPlateTime],pvData[i][cID],dbid);
        mysql_tquery(g_SQL,query);
        RemoveVehicleToys(vehicleid);
        if(IsValidVehicle(vehicleid)) DestroyVehicle(vehicleid);
        pvData[i][cVeh]=0;
        OnPlayerVehicleRespawn(i);
        if(IsValidVehicle(pvData[i][cVeh]))
            PutPlayerInVehicle(playerid,pvData[i][cVeh],0);
        PlayerPlaySound(playerid,1145,0.0,0.0,0.0);
        Info(playerid,"Plat %s berhasil dipasang pada kendaraan %s.",pvData[i][cPlate],GetVehicleModelName(pvData[i][cModel]));
        return 1;
    }
    return 0;
}

stock FS_PracticalQueueRemove(playerid)
{
    for(new i;i<SVC_PracticalQueueCount;i++)
    {
        if(SVC_PracticalQueuePlayer[i]!=playerid) continue;
        for(new j=i;j<SVC_PracticalQueueCount-1;j++)
        {
            SVC_PracticalQueuePlayer[j]=SVC_PracticalQueuePlayer[j+1];
            SVC_PracticalQueueDb[j]=SVC_PracticalQueueDb[j+1];
        }
        SVC_PracticalQueueCount--;
        return 1;
    }
    return 0;
}
stock FS_Phase2ActorValid(playerid)
{
    new actorid=SVC_Phase2Actor[playerid],actordb=SVC_Phase2ActorDb[playerid];
    if(actorid==playerid)
        return IsPlayerConnected(playerid)&&pData[playerid][IsLoggedIn]&&pData[playerid][pID]==actordb;
    if(actorid<0||actorid>=MAX_PLAYERS||!IsPlayerConnected(actorid)||
        !pData[actorid][IsLoggedIn]||pData[actorid][pID]!=actordb)
        return 0;
    if(!pData[actorid][pOnDuty]||pData[actorid][pFaction]!=SVC_Phase2Faction[playerid]||
        SVC_TargetId[actorid]!=playerid||!FactionServices_TargetNear(actorid,playerid))
        return 0;
    return 1;
}
stock FS_PracticalQueueAdd(playerid)
{
    for(new i;i<SVC_PracticalQueueCount;i++)
        if(SVC_PracticalQueuePlayer[i]==playerid&&SVC_PracticalQueueDb[i]==pData[playerid][pID])
            return 1;
    if(SVC_PracticalQueueCount>=MAX_PLAYERS)
        return Error(playerid,"Antrean ujian praktik penuh. Coba kembali beberapa saat lagi.");
    SVC_PracticalQueuePlayer[SVC_PracticalQueueCount]=playerid;
    SVC_PracticalQueueDb[SVC_PracticalQueueCount]=pData[playerid][pID];
    SVC_PracticalQueueCount++;
    Info(playerid,"Slot ujian praktik sedang dipakai. Kamu masuk antrean dan akan diberi pemberitahuan saat giliran tersedia.");
    return 1;
}
stock FS_ShowPhase2Prompt(playerid,action)
{
    if(action==SVC_ACT_TRUCK)
        return ShowPlayerDialog(playerid,SVC_PHASE2_CONFIRM,DIALOG_STYLE_MSGBOX,
            "Commercial Driver - Phase 2",
            "Teori lulus. Mulai ujian praktik 19 titik menggunakan Hauling? Kendaraan dan muatan disiapkan otomatis.",
            "Mulai","Nanti");
    return ShowPlayerDialog(playerid,SVC_PHASE2_CONFIRM,DIALOG_STYLE_MSGBOX,
        "Basic Driver - Phase 2",
        "Teori lulus. Mulai ujian praktik 15 titik menggunakan kendaraan di Police Department?",
        "Mulai","Nanti");
}
stock FS_PracticalNotifyNext()
{
    if(SVC_PracticalOwnerDb!=0) return 0;
    while(SVC_PracticalQueueCount>0)
    {
        new playerid=SVC_PracticalQueuePlayer[0],dbid=SVC_PracticalQueueDb[0];
        for(new i;i<SVC_PracticalQueueCount-1;i++)
        {
            SVC_PracticalQueuePlayer[i]=SVC_PracticalQueuePlayer[i+1];
            SVC_PracticalQueueDb[i]=SVC_PracticalQueueDb[i+1];
        }
        SVC_PracticalQueueCount--;
        if(playerid<0||playerid>=MAX_PLAYERS||!IsPlayerConnected(playerid)||
            !pData[playerid][IsLoggedIn]||pData[playerid][pID]!=dbid||
            !SVC_Phase2Action[playerid])
            continue;
        if(!FS_Phase2ActorValid(playerid))
        {
            Error(playerid,"Antrean Phase 2 dibatalkan karena sesi petugas atau lokasi sudah tidak valid.");
            FactionServices_ClearPhase2(playerid);
            continue;
        }
        SVC_PracticalOwnerDb=dbid;
        SVC_PracticalReserved=1;
        Info(playerid,"Giliran ujian praktik tersedia. Konfirmasi untuk memulai Phase 2.");
        if(!FS_ShowPhase2Prompt(playerid,SVC_Phase2Action[playerid]))
        {
            SVC_PracticalOwnerDb=0;
            SVC_PracticalReserved=0;
            FactionServices_ClearPhase2(playerid);
            continue;
        }
        return 1;
    }
    return 1;
}
stock FS_PracticalReleaseReservation(playerid)
{
    if(playerid<0||playerid>=MAX_PLAYERS) return 0;
    if(SVC_PracticalReserved&&SVC_PracticalOwnerDb!=0&&
        SVC_PracticalOwnerDb==pData[playerid][pID])
    {
        SVC_PracticalOwnerDb=0;
        SVC_PracticalReserved=0;
        FS_PracticalNotifyNext();
        return 1;
    }
    return 0;
}
stock FS_PracticalAcquire(playerid,actorid,actordb)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]) return 0;
    new dbid=pData[playerid][pID];
    if(SVC_PracticalOwnerDb!=0&&SVC_PracticalOwnerDb!=dbid) return 0;
    if(SVC_PracticalOwnerDb==0)
    {
        SVC_PracticalOwnerDb=dbid;
        SVC_PracticalReserved=0;
    }
    else SVC_PracticalReserved=0;
    if(SVC_ExamSavedDbId[playerid]!=dbid)
    {
        GetPlayerPos(playerid,SVC_ExamOriginX[playerid],SVC_ExamOriginY[playerid],SVC_ExamOriginZ[playerid]);
        GetPlayerFacingAngle(playerid,SVC_ExamOriginA[playerid]);
        SVC_ExamOriginWorld[playerid]=GetPlayerVirtualWorld(playerid);
        SVC_ExamOriginInterior[playerid]=GetPlayerInterior(playerid);
        SVC_ExamSavedDbId[playerid]=dbid;
    }
    SVC_ExamActor[playerid]=actorid;
    SVC_ExamActorDb[playerid]=actordb;
    SVC_ExamPublic[playerid]=(actorid==playerid);
    SVC_ExamHitCount[playerid]=0;
    SVC_ExamLastHealth[playerid]=1000.0;
    return 1;
}
stock FS_PracticalRelease(playerid)
{
    FS_PracticalQueueRemove(playerid);
    if(SVC_PracticalOwnerDb!=0&&SVC_PracticalOwnerDb==SVC_ExamSavedDbId[playerid])
    {
        SVC_PracticalOwnerDb=0;
        SVC_PracticalReserved=0;
    }
    SVC_ExamSavedDbId[playerid]=0;
    SVC_ExamActor[playerid]=INVALID_PLAYER_ID;
    SVC_ExamActorDb[playerid]=0;
    SVC_ExamPublic[playerid]=false;
    SVC_ExamHitCount[playerid]=0;
    SVC_ExamLastHealth[playerid]=0.0;
    FS_PracticalNotifyNext();
    return 1;
}
stock FS_ExamReturnToOrigin(playerid)
{
    if(!IsPlayerConnected(playerid)||SVC_ExamSavedDbId[playerid]!=pData[playerid][pID]) return 0;
    SetPlayerVirtualWorld(playerid,SVC_ExamOriginWorld[playerid]);
    SetPlayerInterior(playerid,SVC_ExamOriginInterior[playerid]);
    SetPlayerPos(playerid,SVC_ExamOriginX[playerid],SVC_ExamOriginY[playerid],SVC_ExamOriginZ[playerid]);
    SetPlayerFacingAngle(playerid,SVC_ExamOriginA[playerid]);
    return 1;
}
stock FS_ExamExitStop(playerid)
{
    if(playerid<0||playerid>=MAX_PLAYERS) return 0;
    if(SVC_ExamExitTimer[playerid])
        KillTimer(SVC_ExamExitTimer[playerid]);
    SVC_ExamExitTimer[playerid]=0;
    SVC_ExamExitLeft[playerid]=0;
    if(SVC_ExamExitCreated[playerid]&&IsPlayerConnected(playerid))
        PlayerTextDrawDestroy(playerid,SVC_ExamExitText[playerid]);
    SVC_ExamExitCreated[playerid]=false;
    return 1;
}
stock FS_ExamExitStart(playerid)
{
    if(playerid<0||playerid>=MAX_PLAYERS||!IsPlayerConnected(playerid)) return 0;
    if(SVC_ExamExitTimer[playerid]) return 1;
    SVC_ExamExitLeft[playerid]=60;
    SVC_ExamExitText[playerid]=CreatePlayerTextDraw(playerid,320.0,386.0,"RETURN TO EXAM VEHICLE: 60s");
    PlayerTextDrawAlignment(playerid,SVC_ExamExitText[playerid],2);
    PlayerTextDrawFont(playerid,SVC_ExamExitText[playerid],2);
    PlayerTextDrawLetterSize(playerid,SVC_ExamExitText[playerid],0.22,1.1);
    PlayerTextDrawColor(playerid,SVC_ExamExitText[playerid],0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid,SVC_ExamExitText[playerid],1);
    PlayerTextDrawUseBox(playerid,SVC_ExamExitText[playerid],1);
    PlayerTextDrawBoxColor(playerid,SVC_ExamExitText[playerid],0x111A2AE8);
    PlayerTextDrawTextSize(playerid,SVC_ExamExitText[playerid],440.0,18.0);
    PlayerTextDrawShow(playerid,SVC_ExamExitText[playerid]);
    SVC_ExamExitCreated[playerid]=true;
    SVC_ExamExitTimer[playerid]=SetTimerEx("FS_ExamExitTick",1000,true,"dd",
        playerid,pData[playerid][pID]);
    if(!SVC_ExamExitTimer[playerid])
    {
        FS_ExamExitStop(playerid);
        return 0;
    }
    return 1;
}
forward FS_ExamExitTick(playerid,playerdbid);
public FS_ExamExitTick(playerid,playerdbid)
{
    if(playerid<0||playerid>=MAX_PLAYERS||!IsPlayerConnected(playerid)||
        !pData[playerid][IsLoggedIn]||pData[playerid][pID]!=playerdbid)
    {
        FS_ExamExitStop(playerid);
        return 1;
    }
    new vehicleid=GetPlayerVehicleID(playerid);
    if(GetPlayerState(playerid)==PLAYER_STATE_DRIVER&&
        ((pData[playerid][pGetSIM]&&vehicleid==SVC_DriverVehicle[playerid])||
        (GetPVarInt(playerid,"SVC_TRUCK_TEST")&&vehicleid==SVC_TruckVehicle[playerid])))
    {
        FS_ExamExitStop(playerid);
        return 1;
    }
    SVC_ExamExitLeft[playerid]--;
    if(SVC_ExamExitLeft[playerid]<=0)
    {
        FS_ExamExitStop(playerid);
        FactionServices_FailExam(playerid,2);
        return 1;
    }
    new text[64];
    format(text,sizeof(text),"RETURN TO EXAM VEHICLE: %ds",SVC_ExamExitLeft[playerid]);
    if(SVC_ExamExitCreated[playerid])
        PlayerTextDrawSetString(playerid,SVC_ExamExitText[playerid],text);
    return 1;
}
stock FS_SetDriverCP(playerid,step)
{
    if(step<1||step>14) return 0;
    SetPlayerCheckpoint(playerid,FS_BasicRoute[step][0],
        FS_BasicRoute[step][1],FS_BasicRoute[step][2],5.0);
    return 1;
}
stock FS_SetTruckCP(playerid,step)
{
    if(step<1||step>18) return 0;
    if(step>=11&&!GetPVarInt(playerid,"SVC_TRUCK_LOADED")) return 0;
    SetPlayerCheckpoint(playerid,FS_CommercialRoute[step][0],
        FS_CommercialRoute[step][1],FS_CommercialRoute[step][2],5.0);
    return 1;
}
stock FS_IsDriverExamCar(playerid,vehicleid)
{
    return IsPlayerConnected(playerid)&&pData[playerid][pGetSIM]&&
        vehicleid!=INVALID_VEHICLE_ID&&SVC_DriverVehicle[playerid]==vehicleid&&
        IsValidVehicle(vehicleid);
}
stock FS_ExamVehicle(playerid)
{
    if(pData[playerid][pGetSIM]&&IsValidVehicle(SVC_DriverVehicle[playerid]))
        return SVC_DriverVehicle[playerid];
    if(GetPVarInt(playerid,"SVC_TRUCK_TEST")&&IsValidVehicle(SVC_TruckVehicle[playerid]))
        return SVC_TruckVehicle[playerid];
    return INVALID_VEHICLE_ID;
}
stock FactionServices_FailExam(playerid,reason)
{
    if(playerid<0||playerid>=MAX_PLAYERS) return 0;
    if(!pData[playerid][pGetSIM]&&!GetPVarInt(playerid,"SVC_TRUCK_TEST")) return 0;
    FS_ExamExitStop(playerid);
    new vehicleid=FS_ExamVehicle(playerid),trailerid=SVC_TruckTrailer[playerid];
    pData[playerid][pGetSIM]=0;
    SVC_DriverVehicle[playerid]=INVALID_VEHICLE_ID;
    DeletePVar(playerid,"SVC_DRIVER_READY");
    DeletePVar(playerid,"SVC_DRIVER_STEP");
    DeletePVar(playerid,"SVC_TRUCK_TEST");
    DeletePVar(playerid,"SVC_TRUCK_STEP");
    DeletePVar(playerid,"SVC_TRUCK_READY");
    DeletePVar(playerid,"SVC_TRUCK_LOADED");
    DisablePlayerCheckpoint(playerid);
    if(IsPlayerConnected(playerid)&&GetPlayerVehicleID(playerid)==vehicleid)
        RemovePlayerFromVehicle(playerid);
    if(IsValidVehicle(trailerid)) DestroyVehicle(trailerid);
    SVC_TruckTrailer[playerid]=INVALID_VEHICLE_ID;
    if(IsValidVehicle(vehicleid)) DestroyVehicle(vehicleid);
    SVC_TruckVehicle[playerid]=INVALID_VEHICLE_ID;
    FS_ExamReturnToOrigin(playerid);
    if(IsPlayerConnected(playerid))
    {
        if(reason==1) Error(playerid,"Ujian gagal: batas 10 hit yang mengurangi health kendaraan tercapai. Kamu dikembalikan ke lokasi awal.");
        else if(reason==2) Error(playerid,"Ujian gagal: waktu 60 detik untuk kembali ke kendaraan habis. Kamu dikembalikan ke lokasi awal.");
        else if(reason==3) Error(playerid,"Ujian gagal: muatan hauling terlepas. Kamu dikembalikan ke lokasi awal.");
        else Error(playerid,"Ujian praktik dibatalkan. Kamu dikembalikan ke lokasi awal.");
    }
    FS_PracticalRelease(playerid);
    return 1;
}
stock FactionServices_OnVehicleDamage(vehicleid)
{
    new hitText[96];
    foreach(new playerid:Player)
    {
        if(!FS_IsDriverExamCar(playerid,vehicleid)&&
            !(GetPVarInt(playerid,"SVC_TRUCK_TEST")&&SVC_TruckVehicle[playerid]==vehicleid))
            continue;
        new Float:health;
        GetVehicleHealth(vehicleid,health);
        if(health+0.05<SVC_ExamLastHealth[playerid])
        {
            SVC_ExamLastHealth[playerid]=health;
            SVC_ExamHitCount[playerid]++;
            format(hitText,sizeof(hitText),"Hit kendaraan ujian: %d/10.",SVC_ExamHitCount[playerid]);
            SendClientMessage(playerid,0xFFFFFFFF,hitText);
            if(SVC_ExamHitCount[playerid]>=10)
            {
                FactionServices_FailExam(playerid,1);
                return 1;
            }
        }
        else if(health>SVC_ExamLastHealth[playerid])
            SVC_ExamLastHealth[playerid]=health;
        return 0;
    }
    return 0;
}

stock FactionServices_StartDriverExam(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pGetSIM]||GetPVarInt(playerid,"SVC_TRUCK_TEST")) return 0;
    if(SVC_PracticalOwnerDb==0&&!FS_PracticalAcquire(playerid,playerid,pData[playerid][pID])) return 0;
    if(SVC_PracticalOwnerDb!=pData[playerid][pID]) return 0;
    new Float:x=FS_BasicRoute[0][0],Float:y=FS_BasicRoute[0][1],Float:z=FS_BasicRoute[0][2];
    new vehicleid=CreateVehicle(445,x,y,z,90.0,1,1,-1);
    if(vehicleid==INVALID_VEHICLE_ID) return 0;
    SetPlayerVirtualWorld(playerid,0);
    SetPlayerInterior(playerid,0);
    SetVehicleVirtualWorld(vehicleid,0);
    LinkVehicleToInterior(vehicleid,0);
    SetVehicleHealth(vehicleid,1000.0);
    SetVehicleFuel(vehicleid,DEFAULT_VEHICLE_FUEL);
    SwitchVehicleEngine(vehicleid,false);
    SetPlayerPos(playerid,x,y,z);
    SVC_DriverVehicle[playerid]=vehicleid;
    pData[playerid][pGetSIM]=1;
    SetPVarInt(playerid,"SVC_DRIVER_READY",0);
    SetPVarInt(playerid,"SVC_DRIVER_STEP",1);
    SVC_ExamHitCount[playerid]=0;
    SVC_ExamLastHealth[playerid]=1000.0;
    DeletePVar(playerid,"SVC_DRIVER_PASSED");
    PutPlayerInVehicle(playerid,vehicleid,0);
    Info(playerid,"Basic Driver: spawn di checkpoint #1. Nyalakan mesin untuk memulai rute sampai checkpoint #15.");
    return 1;
}
stock FS_CancelDriverExam(playerid,bool:notify)
{
    if(!pData[playerid][pGetSIM]) return 0;
    if(notify) return FactionServices_FailExam(playerid,0);
    FS_ExamExitStop(playerid);
    new vehicleid=SVC_DriverVehicle[playerid];
    pData[playerid][pGetSIM]=0;
    SVC_DriverVehicle[playerid]=INVALID_VEHICLE_ID;
    DeletePVar(playerid,"SVC_DRIVER_READY");
    DeletePVar(playerid,"SVC_DRIVER_STEP");
    DisablePlayerCheckpoint(playerid);
    if(IsPlayerConnected(playerid)&&GetPlayerVehicleID(playerid)==vehicleid)
        RemovePlayerFromVehicle(playerid);
    if(IsValidVehicle(vehicleid)) DestroyVehicle(vehicleid);
    FS_PracticalRelease(playerid);
    return 1;
}
stock FS_FinishDriverExam(playerid,vehicleid)
{
    if(!FS_IsDriverExamCar(playerid,vehicleid)) return 0;
    FS_ExamExitStop(playerid);
    new actorid=SVC_ExamActor[playerid],actordb=SVC_ExamActorDb[playerid],bool:publicExam=SVC_ExamPublic[playerid];
    pData[playerid][pGetSIM]=0;
    SVC_DriverVehicle[playerid]=INVALID_VEHICLE_ID;
    DeletePVar(playerid,"SVC_DRIVER_READY");
    DeletePVar(playerid,"SVC_DRIVER_STEP");
    DisablePlayerCheckpoint(playerid);
    if(GetPlayerVehicleID(playerid)==vehicleid) RemovePlayerFromVehicle(playerid);
    if(IsValidVehicle(vehicleid)) DestroyVehicle(vehicleid);
    FS_ExamReturnToOrigin(playerid);
    if(publicExam)
    {
        pData[playerid][pDriveLic]=1;
        pData[playerid][pDriveLicTime]=gettime()+(86400*14);
        UpdatePlayerData(playerid);
        ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_MSGBOX,"Driving License",
            "Basic Driver License berhasil diterbitkan. Masa berlaku 14 hari.","Tutup","");
        Info(playerid,"Ujian Basic Driver berhasil. Lisensi otomatis diterbitkan.");
    }
    else
    {
        SetPVarInt(playerid,"SVC_DRIVER_PASSED",1);
        Info(playerid,"Ujian Basic Driver lulus. Hubungi petugas untuk mencetak Drive Card melalui /fservice.");
        if(actorid>=0&&actorid<MAX_PLAYERS&&IsPlayerConnected(actorid)&&pData[actorid][pID]==actordb)
            Info(actorid,"%s lulus ujian praktik Basic Driver. Lanjutkan pencetakan Drive Card melalui /fservice.",pData[playerid][pName]);
    }
    FS_PracticalRelease(playerid);
    return 1;
}
stock FactionServices_CreateTruckExam(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pGetSIM]||GetPVarInt(playerid,"SVC_TRUCK_TEST")) return 0;
    if(SVC_PracticalOwnerDb==0&&!FS_PracticalAcquire(playerid,playerid,pData[playerid][pID])) return 0;
    if(SVC_PracticalOwnerDb!=pData[playerid][pID]) return 0;
    new Float:x=FS_CommercialRoute[0][0],Float:y=FS_CommercialRoute[0][1],Float:z=FS_CommercialRoute[0][2];
    new vehicleid=CreateVehicle(515,x,y,z,180.0,1,1,-1);
    if(vehicleid==INVALID_VEHICLE_ID) return 0;
    new Float:loadX=FS_CommercialRoute[10][0],Float:loadY=FS_CommercialRoute[10][1],Float:loadZ=FS_CommercialRoute[10][2];
    new trailerid=CreateVehicle(435,loadX,loadY,loadZ,0.0,1,1,-1);
    if(trailerid==INVALID_VEHICLE_ID)
    {
        DestroyVehicle(vehicleid);
        return 0;
    }
    SetPlayerVirtualWorld(playerid,0);
    SetPlayerInterior(playerid,0);
    SetVehicleVirtualWorld(vehicleid,0);
    SetVehicleVirtualWorld(trailerid,0);
    LinkVehicleToInterior(vehicleid,0);
    LinkVehicleToInterior(trailerid,0);
    SetVehicleHealth(vehicleid,1000.0);
    SetVehicleHealth(trailerid,1000.0);
    SetVehicleFuel(vehicleid,DEFAULT_VEHICLE_FUEL);
    SwitchVehicleEngine(vehicleid,false);
    SetPlayerPos(playerid,x,y,z);
    SVC_TruckVehicle[playerid]=vehicleid;
    SVC_TruckTrailer[playerid]=trailerid;
    SetPVarInt(playerid,"SVC_TRUCK_TEST",1);
    SetPVarInt(playerid,"SVC_TRUCK_STEP",1);
    SetPVarInt(playerid,"SVC_TRUCK_READY",0);
    SetPVarInt(playerid,"SVC_TRUCK_LOADED",0);
    SVC_ExamHitCount[playerid]=0;
    SVC_ExamLastHealth[playerid]=1000.0;
    DeletePVar(playerid,"SVC_TRUCK_PASSED");
    PutPlayerInVehicle(playerid,vehicleid,0);
    Info(playerid,"Commercial Driver: spawn di titik #1. Muatan hauling disiapkan otomatis di titik #11; checkpoint #12-19 aktif setelah muatan terpasang.");
    return 1;
}
stock FactionServices_CancelTruckExam(playerid,bool:notify)
{
    if(!GetPVarInt(playerid,"SVC_TRUCK_TEST")) return 0;
    if(notify) return FactionServices_FailExam(playerid,0);
    FS_ExamExitStop(playerid);
    new vehicleid=SVC_TruckVehicle[playerid],trailerid=SVC_TruckTrailer[playerid];
    DeletePVar(playerid,"SVC_TRUCK_TEST");
    DeletePVar(playerid,"SVC_TRUCK_STEP");
    DeletePVar(playerid,"SVC_TRUCK_READY");
    DeletePVar(playerid,"SVC_TRUCK_LOADED");
    DisablePlayerCheckpoint(playerid);
    if(IsPlayerConnected(playerid)&&GetPlayerVehicleID(playerid)==vehicleid)
        RemovePlayerFromVehicle(playerid);
    if(IsValidVehicle(trailerid)) DestroyVehicle(trailerid);
    if(IsValidVehicle(vehicleid)) DestroyVehicle(vehicleid);
    SVC_TruckVehicle[playerid]=INVALID_VEHICLE_ID;
    SVC_TruckTrailer[playerid]=INVALID_VEHICLE_ID;
    FS_PracticalRelease(playerid);
    return 1;
}
stock FS_HandleDriverCP(playerid)
{
    if(!pData[playerid][pGetSIM]) return 0;
    if(GetPlayerState(playerid)!=PLAYER_STATE_DRIVER||
        GetPlayerVehicleID(playerid)!=SVC_DriverVehicle[playerid]) return 1;
    if(!GetPVarInt(playerid,"SVC_DRIVER_READY")) return 1;
    new step=GetPVarInt(playerid,"SVC_DRIVER_STEP");
    if(step<1||step>14) return 1;
    if(step>=14) return FS_FinishDriverExam(playerid,SVC_DriverVehicle[playerid]);
    step++;
    SetPVarInt(playerid,"SVC_DRIVER_STEP",step);
    FS_SetDriverCP(playerid,step);
    Info(playerid,"Checkpoint Basic Driver %d/15.",step+1);
    return 1;
}
stock FS_HandleTruckCP(playerid)
{
    if(!GetPVarInt(playerid,"SVC_TRUCK_TEST")) return 0;
    if(!GetPVarInt(playerid,"SVC_TRUCK_READY")) return 1;
    new vehicleid=GetPlayerVehicleID(playerid);
    if(GetPlayerState(playerid)!=PLAYER_STATE_DRIVER||vehicleid!=SVC_TruckVehicle[playerid])
        return 1;
    new step=GetPVarInt(playerid,"SVC_TRUCK_STEP");
    if(step<1||step>18) return 1;
    if(step==10&&!GetPVarInt(playerid,"SVC_TRUCK_LOADED"))
    {
        new trailerid=SVC_TruckTrailer[playerid];
        if(!IsValidVehicle(trailerid))
            return FactionServices_FailExam(playerid,3);
        AttachTrailerToVehicle(trailerid,vehicleid);
        if(!IsTrailerAttachedToVehicle(vehicleid))
            return FactionServices_FailExam(playerid,3);
        SetPVarInt(playerid,"SVC_TRUCK_LOADED",1);
        Info(playerid,"Muatan hauling berhasil dipasang di checkpoint #11. Lanjutkan rute #12-19 dengan trailer tetap terpasang.");
    }
    if(step>=11&&!IsTrailerAttachedToVehicle(vehicleid))
        return FactionServices_FailExam(playerid,3);
    if(step>=18)
    {
        FS_ExamExitStop(playerid);
        new actorid=SVC_ExamActor[playerid],actordb=SVC_ExamActorDb[playerid],bool:publicExam=SVC_ExamPublic[playerid];
        DeletePVar(playerid,"SVC_TRUCK_TEST");
        DeletePVar(playerid,"SVC_TRUCK_STEP");
        DeletePVar(playerid,"SVC_TRUCK_READY");
        DeletePVar(playerid,"SVC_TRUCK_LOADED");
        DisablePlayerCheckpoint(playerid);
        if(GetPlayerVehicleID(playerid)==vehicleid) RemovePlayerFromVehicle(playerid);
        if(IsValidVehicle(SVC_TruckTrailer[playerid])) DestroyVehicle(SVC_TruckTrailer[playerid]);
        if(IsValidVehicle(vehicleid)) DestroyVehicle(vehicleid);
        SVC_TruckVehicle[playerid]=INVALID_VEHICLE_ID;
        SVC_TruckTrailer[playerid]=INVALID_VEHICLE_ID;
        FS_ExamReturnToOrigin(playerid);
        if(publicExam)
        {
            pData[playerid][pTruckLic]=1;
            pData[playerid][pTruckLicTime]=gettime()+(86400*14);
            UpdatePlayerData(playerid);
            ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_MSGBOX,"Commercial Driver License",
                "Commercial Driver License berhasil diterbitkan. Masa berlaku 14 hari.","Tutup","");
            Info(playerid,"Ujian Commercial Driver berhasil. Lisensi otomatis diterbitkan.");
        }
        else
        {
            SetPVarInt(playerid,"SVC_TRUCK_PASSED",1);
            Info(playerid,"Ujian Commercial Driver lulus. Hubungi petugas untuk mencetak Drive Card melalui /fservice.");
            if(actorid>=0&&actorid<MAX_PLAYERS&&IsPlayerConnected(actorid)&&pData[actorid][pID]==actordb)
                Info(actorid,"%s lulus ujian praktik Commercial Driver. Lanjutkan pencetakan Drive Card melalui /fservice.",pData[playerid][pName]);
        }
        FS_PracticalRelease(playerid);
        return 1;
    }
    step++;
    SetPVarInt(playerid,"SVC_TRUCK_STEP",step);
    if(step>=11&&!GetPVarInt(playerid,"SVC_TRUCK_LOADED"))
        return Error(playerid,"Muatan hauling belum terpasang. Checkpoint berikutnya belum dibuka.");
    FS_SetTruckCP(playerid,step);
    Info(playerid,"Checkpoint Commercial Driver %d/19.",step+1);
    return 1;
}
stock FactionServices_OnVehicleExit(playerid,vehicleid)
{
    if((pData[playerid][pGetSIM]&&vehicleid==SVC_DriverVehicle[playerid])||
        (GetPVarInt(playerid,"SVC_TRUCK_TEST")&&vehicleid==SVC_TruckVehicle[playerid]))
    {
        if(!FS_ExamExitStart(playerid))
            return FactionServices_FailExam(playerid,2);
        Info(playerid,"Kamu turun dari kendaraan ujian. Kembali ke kendaraan dalam 60 detik.");
        return 1;
    }
    return 0;
}

stock FactionServices_OnDisconnect(playerid)
{
    FS_ExamExitStop(playerid);
    FS_PracticalQueueRemove(playerid);
    new bool:notifyPracticalQueue=false;
    if(SVC_PracticalOwnerDb!=0&&SVC_PracticalOwnerDb==pData[playerid][pID]&&SVC_PracticalReserved)
    {
        SVC_PracticalOwnerDb=0;
        SVC_PracticalReserved=0;
        notifyPracticalQueue=true;
    }
    for(new targetid;targetid<MAX_PLAYERS;targetid++)
    {
        if(targetid!=playerid&&SVC_QuizAction[targetid]!=0&&
            SVC_QuizActor[targetid]==playerid)
        {
            FactionServices_ClearQuiz(targetid);
            if(IsPlayerConnected(targetid))
                Error(targetid,"Ujian teori dibatalkan karena sesi petugas terputus.");
        }
        if(targetid!=playerid&&SVC_Phase2Action[targetid]!=0&&
            SVC_Phase2Actor[targetid]==playerid)
        {
            FS_PracticalQueueRemove(targetid);
            if(SVC_PracticalOwnerDb!=0&&SVC_PracticalOwnerDb==pData[targetid][pID]&&SVC_PracticalReserved)
            {
                SVC_PracticalOwnerDb=0;
                SVC_PracticalReserved=0;
                notifyPracticalQueue=true;
            }
            FactionServices_ClearPhase2(targetid);
            if(IsPlayerConnected(targetid))
                Error(targetid,"Phase 2 dibatalkan karena sesi petugas terputus.");
        }
    }
    FactionServices_ClearQuiz(playerid);
    FactionServices_ClearPhase2(playerid);
    SVC_PrintTarget[playerid]=INVALID_PLAYER_ID;
    SVC_PrintTargetDb[playerid]=0;
    SVC_DriveMode[playerid]=0;
    SVC_DriveAction[playerid]=0;

    FactionServices_CancelTruckExam(playerid,false);
    FS_CancelDriverExam(playerid,false);
    SVC_TruckVehicle[playerid]=INVALID_VEHICLE_ID;
    SVC_DriverVehicle[playerid]=INVALID_VEHICLE_ID;
    SVC_AdTarget[playerid]=INVALID_PLAYER_ID;
    FactionServices_ClearPhase2(playerid);
    if(pData[playerid][pGetSIM]||GetPVarInt(playerid,"SVC_TRUCK_TEST"))
        FS_PracticalRelease(playerid);
    else if(notifyPracticalQueue)
        FS_PracticalNotifyNext();
    SVC_AdText[playerid][0]=EOS;
    SVC_NewsText[playerid][0]=EOS;
    SVC_NewsTarget[playerid]=INVALID_PLAYER_ID;
    SVC_NewsTargetDb[playerid]=0;
    SVC_NewsMode[playerid]=0;
    SVC_PayWaiting[playerid]=false;
    if(SVC_ConfirmActorDb[playerid]>0)
    {
        new actorid=SVC_ConfirmActor[playerid];
        if(actorid>=0&&actorid<MAX_PLAYERS) SVC_PayWaiting[actorid]=false;
        SVC_ConfirmActorDb[playerid]=0;
        SVC_ConfirmTargetDb[playerid]=0;
    }
    SVC_PendingPermDbId[playerid]=0;
    SVC_TargetCount[playerid]=0;
    SVC_StaffMode[playerid]=0;
    return 1;
}

forward SVC_OnNewsPermission(playerid,playerdbid,factionid,ranklevel,mode);
public SVC_OnNewsPermission(playerid,playerdbid,factionid,ranklevel,mode)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||pData[playerid][pFaction]!=factionid||
        pData[playerid][pFactionRank]!=ranklevel||!pData[playerid][pOnDuty]||
        !Faction_IsType(playerid,"NEWS")||!SVC_StaffMode[playerid]||
        SVC_NewsMode[playerid]!=mode) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows())
        return Error(playerid,"Gagal memvalidasi permission NEWS.");
    new allowed;
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed)
        return Error(playerid,"Rank kamu tidak memiliki permission untuk tindakan NEWS ini.");
    if(mode==1)
        return News_Request(playerid,2,SVC_NewsText[playerid],INVALID_PLAYER_ID);
    if(mode==2)
    {
        new guest=SVC_NewsTarget[playerid];
        if(guest==INVALID_PLAYER_ID||!IsPlayerConnected(guest)||
            pData[guest][pID]!=SVC_NewsTargetDb[playerid]||
            pData[guest][pNewsGuest]!=playerid)
            return Error(playerid,"Undangan LIVE sudah tidak valid.");
        return News_Request(guest,5,SVC_NewsText[playerid],playerid);
    }
    return 1;
}
stock SVC_RequestNewsPermission(playerid,const permission[],mode,const text[],targetid=INVALID_PLAYER_ID)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        !pData[playerid][pOnDuty]||!Faction_IsType(playerid,"NEWS"))
        return Error(playerid,"Kamu harus On Duty di NEWS.");
    SVC_NewsMode[playerid]=mode;
    SVC_NewsTarget[playerid]=targetid;
    SVC_NewsTargetDb[playerid]=(targetid!=INVALID_PLAYER_ID&&IsPlayerConnected(targetid))?pData[targetid][pID]:0;
    format(SVC_NewsText[playerid],128,"%s",text);
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT Faction_HasPermission(%d,%d,'%e') AS allowed",
        pData[playerid][pFaction],pData[playerid][pFactionRank],permission);
    mysql_tquery(g_SQL,query,"SVC_OnNewsPermission","ddddd",
        playerid,pData[playerid][pID],pData[playerid][pFaction],pData[playerid][pFactionRank],mode);
    return 1;
}

stock SVC_GetPermKey(playerid,listitem,key[],size)
{
    if(!SVC_StaffMode[playerid]) return 0;
    if(!strcmp(SVC_Type[playerid],"PD",true))
    {
        if(SVC_StaffMode[playerid])
        {
            switch(listitem)
            {
                case 0: format(key,size,"service.weapon_license");
                case 1: format(key,size,"service.lumber_license");
                case 2: format(key,size,"service.vehicle_plate");
                case 3: format(key,size,"service.criminal_clearance");
                default: return 0;
            }
        }
        else
        {
            switch(listitem)
            {
                case 0: format(key,size,"service.weapon_license");
                case 1: format(key,size,"service.driver_license");
                case 2: format(key,size,"service.lumber_license");
                case 3: format(key,size,"service.truck_license");
                case 4: format(key,size,"service.vehicle_plate");
                default: return 0;
            }
        }
        return 1;
    }
    if(!strcmp(SVC_Type[playerid],"GOV",true))
    {
        switch(listitem)
        {
            case 0: format(key,size,"service.arch_id_card");
            case 1: format(key,size,"service.sell_house");
            case 2: format(key,size,"service.sell_business");
            case 3: format(key,size,"service.sell_workshop");
            default: return 0;
        }
        return 1;
    }
    if(!strcmp(SVC_Type[playerid],"MD",true))
    {
        switch(listitem)
        {
            case 0: format(key,size,"service.health_certificate");
            case 1: format(key,size,"service.medicine");
            case 2: format(key,size,"service.antidepressant");
            case 3: format(key,size,"service.bandage");
            default: return 0;
        }
        return 1;
    }
    if(!strcmp(SVC_Type[playerid],"NEWS",true))
    {
        switch(listitem)
        {
            case 0: format(key,size,"service.advertisement");
            case 1: format(key,size,"service.broadcast_toggle");
            case 2: format(key,size,"service.broadcast_send");
            case 3: format(key,size,"service.guest_invite");
            case 4: format(key,size,"service.guest_remove");
            case 5: format(key,size,"service.live_broadcast");
            default: return 0;
        }
        return 1;
    }
    return 0;
}
forward SVC_OnServicePermission(playerid,playerdbid,factionid,ranklevel,listitem);
public SVC_OnServicePermission(playerid,playerdbid,factionid,ranklevel,listitem)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||
        SVC_PendingPermDbId[playerid]!=playerdbid||
        SVC_PendingPermFaction[playerid]!=factionid||
        SVC_PendingPermRank[playerid]!=ranklevel||
        pData[playerid][pFaction]!=factionid||
        pData[playerid][pFactionRank]!=ranklevel||
        !pData[playerid][pOnDuty]||!SVC_StaffMode[playerid]||
        SVC_TargetId[playerid]!=SVC_PendingPermTarget[playerid]||
        !IsPlayerConnected(SVC_PendingPermTarget[playerid])||
        pData[SVC_PendingPermTarget[playerid]][pID]!=SVC_PendingPermTargetDb[playerid]) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows())
        return Error(playerid,"Gagal memeriksa permission layanan faction.");
    new allowed;
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed)
        return Error(playerid,"Rank kamu tidak memiliki permission %s.",SVC_PendingPerm[playerid]);
    return FactionServices_SelectAllowed(playerid,listitem);
}
stock FactionServices_Select(playerid,listitem)
{
    new targetid=SVC_StaffMode[playerid]?SVC_TargetId[playerid]:playerid;
    if(!IsPlayerConnected(targetid)||!pData[targetid][IsLoggedIn])
        return Error(playerid,"Player layanan tidak valid.");
    if(SVC_StaffMode[playerid])
    {
        if(!pData[playerid][pOnDuty]||pData[playerid][pFaction]<1||
            !FactionServices_TargetNear(playerid,targetid))
            return Error(playerid,"Petugas harus tetap On Duty dan target berada di dekatnya.");
        new permission[48],query[256];
        if(!SVC_GetPermKey(playerid,listitem,permission,sizeof(permission)))
            return Error(playerid,"Jenis layanan tidak valid untuk mode petugas.");
        format(SVC_PendingPerm[playerid],48,"%s",permission);
        SVC_PendingPermDbId[playerid]=pData[playerid][pID];
        SVC_PendingPermFaction[playerid]=pData[playerid][pFaction];
        SVC_PendingPermRank[playerid]=pData[playerid][pFactionRank];
        SVC_PendingPermTarget[playerid]=targetid;
        SVC_PendingPermTargetDb[playerid]=pData[targetid][pID];
        mysql_format(g_SQL,query,sizeof(query),
            "SELECT Faction_HasPermission(%d,%d,'%e') AS allowed",
            pData[playerid][pFaction],pData[playerid][pFactionRank],permission);
        mysql_tquery(g_SQL,query,"SVC_OnServicePermission","ddddd",
            playerid,pData[playerid][pID],pData[playerid][pFaction],
            pData[playerid][pFactionRank],listitem);
        return 1;
    }
    return FactionServices_SelectAllowed(playerid,listitem);
}
stock FactionServices_SelectAllowed(playerid,listitem)
{
    new targetid=SVC_StaffMode[playerid]?SVC_TargetId[playerid]:playerid;
    if(!IsPlayerConnected(targetid)||!pData[targetid][IsLoggedIn]) return Error(playerid,"Player layanan tidak valid.");
    if(SVC_StaffMode[playerid]&&!FactionServices_TargetNear(playerid,targetid))
        return Error(playerid,"Player sudah tidak berada di dekatmu.");
    new action=0,service[40];
    if(!strcmp(SVC_Type[playerid],"PD",true))
    {
        if(SVC_StaffMode[playerid])
        {
            switch(listitem)
            {
                case 0: { action=SVC_ACT_WEAPON; format(service,sizeof(service),"weapon_license"); }
                case 1: { action=SVC_ACT_LUMBER; format(service,sizeof(service),"lumber_license"); }
                case 2: { action=SVC_ACT_PLATE; format(service,sizeof(service),"vehicle_plate"); }
                case 3: { action=SVC_ACT_CRIMINAL_CERT; format(service,sizeof(service),"criminal_clearance"); }
                default: return 1;
            }
        }
        else
        {
            switch(listitem)
            {
                case 0: { action=SVC_ACT_WEAPON; format(service,sizeof(service),"weapon_license"); }
                case 1: { action=SVC_ACT_DRIVER; format(service,sizeof(service),"driver_license"); }
                case 2: { action=SVC_ACT_LUMBER; format(service,sizeof(service),"lumber_license"); }
                case 3: { action=SVC_ACT_TRUCK; format(service,sizeof(service),"truck_license"); }
                case 4: { action=SVC_ACT_PLATE; format(service,sizeof(service),"vehicle_plate"); }
                default: return 1;
            }
        }
    }
    else if(!strcmp(SVC_Type[playerid],"GOV",true))
    {
        switch(listitem)
        {
            case 0:
            {
                action=SVC_ACT_IDCARD;
                format(service,sizeof(service),"arch_id_card");
            }
            case 1: return FactionProperty_OpenSale(playerid,targetid,1,(SVC_StaffMode[playerid]!=0));
            case 2: return FactionProperty_OpenSale(playerid,targetid,2,(SVC_StaffMode[playerid]!=0));
            case 3: return FactionProperty_OpenSale(playerid,targetid,3,(SVC_StaffMode[playerid]!=0));
            default: return 1;
        }
    }
    else if(!strcmp(SVC_Type[playerid],"MD",true))
    {
        if(SVC_StaffMode[playerid])
        {
            switch(listitem)
            {
                case 0: { action=SVC_ACT_HEALTH_CERT; format(service,sizeof(service),"health_certificate"); }
                case 1: { action=SVC_ACT_MEDICINE; format(service,sizeof(service),"medicine"); }
                case 2: { action=SVC_ACT_ANTIDEPRESSANT; format(service,sizeof(service),"antidepressant"); }
                case 3: { action=SVC_ACT_BANDAGE; format(service,sizeof(service),"bandage"); }
                default: return 1;
            }
        }
        else
        {
            switch(listitem)
            {
                case 0: { action=SVC_ACT_MEDICINE; format(service,sizeof(service),"medicine"); }
                case 1: { action=SVC_ACT_ANTIDEPRESSANT; format(service,sizeof(service),"antidepressant"); }
                case 2: { action=SVC_ACT_BANDAGE; format(service,sizeof(service),"bandage"); }
                default: return 1;
            }
        }
    }
    else if(!strcmp(SVC_Type[playerid],"NEWS",true))
    {
        if(listitem==0)
        {
            if(SVC_PendingAction[targetid]) return Error(playerid,"Transaksi player tersebut sedang diproses.");
            SVC_AdTarget[playerid]=targetid;
            return ShowPlayerDialog(playerid,SVC_NEWS_AD,DIALOG_STYLE_INPUT,"NEWS Advertisement",
                "Masukkan isi iklan (maksimal 100 karakter). Harga mengikuti konfigurasi NEWS.",
                "Publish","Cancel");
        }
        if(!SVC_StaffMode[playerid]||!pData[playerid][pOnDuty]||!Faction_IsType(playerid,"NEWS"))
            return Error(playerid,"Fitur broadcast hanya tersedia untuk petugas NEWS On Duty.");
        switch(listitem)
        {
            case 1: return News_Request(playerid,1,"",INVALID_PLAYER_ID);
            case 2:
                return ShowPlayerDialog(playerid,SVC_NEWS_BROADCAST_TEXT,DIALOG_STYLE_INPUT,"NEWS Broadcast",
                    "Masukkan teks berita (maksimal 127 karakter):","Send","Cancel");
            case 3: return News_Request(playerid,3,"",targetid);
            case 4: return News_Request(playerid,4,"",targetid);
            case 5:
            {
                if(pData[targetid][pNewsGuest]!=playerid)
                    return Error(playerid,"Player tersebut belum menjadi guest siaranmu.");
                SVC_AdTarget[playerid]=targetid;
                return ShowPlayerDialog(playerid,SVC_NEWS_LIVE_TEXT,DIALOG_STYLE_INPUT,"NEWS LIVE",
                    "Masukkan teks LIVE (maksimal 127 karakter):","Send","Cancel");
            }
        }
        return 1;
    }
    else return Error(playerid,"Layanan ini belum tersedia pada faction tersebut.");

    if(action==SVC_ACT_CRIMINAL_CERT)
    {
        if(!SVC_StaffMode[playerid]||!pData[playerid][pOnDuty]||
            strcmp(SVC_Type[playerid],"PD",true)!=0)
            return Error(playerid,"Criminal Clearance Certificate hanya dapat diterbitkan petugas PD On Duty.");
        if(pData[targetid][pArrestTime]>0||pData[targetid][pJailTime]>0||
            GetPlayerWantedLevel(targetid)>0)
            return Error(playerid,"Status target belum bersih: masih memiliki arrest, jail, atau wanted aktif.");
    }
    if(action==SVC_ACT_HEALTH_CERT)
    {
        if(!SVC_StaffMode[playerid]||!pData[playerid][pOnDuty]||
            strcmp(SVC_Type[playerid],"MD",true)!=0)
            return Error(playerid,"Health Certificate hanya dapat diterbitkan petugas MD On Duty.");
        if(pData[targetid][pDrugTestTime]<=0||
            pData[targetid][pDrugTestValue]!=(pData[targetid][pUseDrug]+1))
            return Error(playerid,"Target harus menjalani urine drug test terlebih dahulu, lalu tidak boleh menggunakan drugs lagi sebelum sertifikat.");
        if(pData[targetid][pUseDrug]>0)
            return Error(playerid,"Hasil urine drug test positif. Health Certificate tidak dapat diterbitkan.");
    }
    if(action==SVC_ACT_PLATE)
    {
        if(!FactionServices_HasIDCard(targetid)) return Error(playerid,"Player harus memiliki Arch ID Card yang masih berlaku.");
        if(GetPlayerState(targetid)!=PLAYER_STATE_DRIVER) return Error(playerid,"Player harus mengendarai kendaraan pribadinya.");
        new vehicleid=GetPlayerVehicleID(targetid),owned=0;
        foreach(new i:PVehicles)
            if(pvData[i][cVeh]==vehicleid&&pvData[i][cOwner]==pData[targetid][pID]) owned=1;
        if(!owned) return Error(playerid,"Plate hanya dapat dipasang pada kendaraan pribadi milik player.");
    }
    if(action==SVC_ACT_WEAPON)
    {
        if(!FactionServices_HasIDCard(targetid)) return Error(playerid,"Player harus memiliki Arch ID Card yang masih berlaku.");
        if(pData[targetid][pLevel]<=5) return Error(playerid,"Weapon License hanya tersedia untuk player di atas level 5.");
    }
    else if(action==SVC_ACT_DRIVER)
    {
        if(!FactionServices_HasIDCard(targetid)) return Error(playerid,"Player harus memiliki Arch ID Card yang masih berlaku.");
        if(pData[targetid][pGetSIM]||GetPVarInt(targetid,"SVC_TRUCK_TEST")) return Error(playerid,"Player sedang menjalani ujian berkendara.");
        return FactionServices_StartQuiz(playerid,targetid,SVC_ACT_DRIVER);
    }
    else if(action==SVC_ACT_TRUCK)
    {
        if(!FactionServices_HasIDCard(targetid)) return Error(playerid,"Player harus memiliki Arch ID Card yang masih berlaku.");
        if(pData[targetid][pGetSIM]||GetPVarInt(targetid,"SVC_TRUCK_TEST")) return Error(playerid,"Player sedang menjalani ujian berkendara.");
        return FactionServices_StartQuiz(playerid,targetid,SVC_ACT_TRUCK);
    }
    else if(action==SVC_ACT_LUMBER)
    {
        if(!FactionServices_HasIDCard(targetid)) return Error(playerid,"Player harus memiliki Arch ID Card yang masih berlaku.");
    }
    return FactionServices_Pay(playerid,targetid,service,action);
}

stock FS_CreatePublicInvoice(playerid,service[],action,payload[])
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        !SVC_Faction[playerid]||SVC_Faction[playerid]<1)
        return Error(playerid,"Sesi Public Service tidak valid. Buka kembali /pservice.");
    if(pData[playerid][pBankCardExpiry]<=gettime())
        return Error(playerid,"Arch Bank Card harus aktif untuk menerima invoice Public Service.");
    if(SVC_InvoiceCreating[playerid]||SVC_PendingAction[playerid])
        return Error(playerid,"Penerbitan invoice atau transaksi lain masih diproses.");

    SVC_InvoiceCreating[playerid]=true;
    SVC_InvoiceFaction[playerid]=SVC_Faction[playerid];
    format(SVC_InvoicePayload[playerid],sizeof(SVC_InvoicePayload[]),"%s",payload);
    SVC_PendingAction[playerid]=action;

    new query[512];
    mysql_format(g_SQL,query,sizeof(query),
        "CALL Faction_CreatePublicServiceInvoice(%d,%d,'%e',%d,'%e')",
        pData[playerid][pID],SVC_InvoiceFaction[playerid],service,
        action,SVC_InvoicePayload[playerid]);
    if(!mysql_tquery(g_SQL,query,"FS_OnInvoiceCreated","ddd",
        playerid,pData[playerid][pID],SVC_InvoiceFaction[playerid]))
    {
        SVC_InvoiceCreating[playerid]=false;
        SVC_PendingAction[playerid]=0;
        return Error(playerid,"Query invoice Public Service gagal dijalankan.");
    }
    SendClientMessageEx(playerid,COLOR_WHITEP,"Membuat invoice otomatis untuk layanan %s...",service);
    return 1;
}
forward FS_OnInvoiceCreated(playerid,playerdbid,factionid);
public FS_OnInvoiceCreated(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid) return 1;
    new invoiceAction=SVC_PendingAction[playerid];
    SVC_InvoiceCreating[playerid]=false;
    SVC_PendingAction[playerid]=0;
    if(mysql_errno(g_SQL)||!cache_num_rows())
    {
        printf("[PUBLIC SERVICE INVOICE] create failed dbid=%d faction=%d errno=%d",
            playerdbid,factionid,mysql_errno(g_SQL));
        if(invoiceAction==SVC_ACT_DRIVER||invoiceAction==SVC_ACT_TRUCK)
            FactionServices_ClearQuiz(playerid);
        return Error(playerid,"Database gagal membuat invoice Public Service.");
    }

    new success,reason,invoiceid,amount,serviceName[64];
    cache_get_value_name_int(0,"success",success);
    cache_get_value_name_int(0,"reason",reason);
    cache_get_value_name_int(0,"invoice_id",invoiceid);
    cache_get_value_name_int(0,"amount",amount);
    cache_get_value_name(0,"service_name",serviceName,sizeof(serviceName));
    if(!success)
    {
        if(invoiceAction==SVC_ACT_DRIVER||invoiceAction==SVC_ACT_TRUCK)
            FactionServices_ClearQuiz(playerid);
        switch(reason)
        {
            case 1: return Error(playerid,"Akun penerima invoice tidak ditemukan.");
            case 2: return Error(playerid,"Arch Bank Card belum aktif. Aktifkan melalui /bankcard.");
            case 3: return Error(playerid,"Kamu sudah memiliki 3 invoice yang belum selesai dibayar.");
            case 4: return Error(playerid,"Invoice untuk layanan ini masih aktif atau layanan sebelumnya belum selesai diberikan.");
            case 5: return Error(playerid,"Menu RESTO tidak tersedia atau stok makanan habis.");
            case 6: return Error(playerid,"Layanan ini belum diaktifkan pada konfigurasi faction.");
            case 7: return Error(playerid,"Harga layanan belum ditentukan oleh faction.");
            default: return Error(playerid,"Invoice Public Service gagal diterbitkan.");
        }
    }
    SendClientMessageEx(playerid,COLOR_WHITEP,"Invoice #%d untuk %s berhasil dibuat sebesar %s.",
        invoiceid,serviceName,FormatMoney(amount));
    Info(playerid,"Bayar melalui /bank atau /atm > Bayar Invoice. Invoice sudah diterima otomatis; tidak perlu persetujuan pegawai.");
    InfoTD_MSG(playerid,3500,"~g~INVOICE CREATED");
    FactionCore_Log(factionid,playerdbid,"PUBLIC_INVOICE_CREATE",serviceName);
    if(invoiceAction==SVC_ACT_DRIVER||invoiceAction==SVC_ACT_TRUCK)
    {
        Info(playerid,"Invoice dibuat sebelum Phase 1. Pembayaran tidak diperlukan di tengah sesi untuk melanjutkan Phase 2.");
        return FactionServices_LoadQuiz(playerid);
    }
    return 1;
}

stock FactionServices_SetInvoiceOrder(playerid,invoiceid,factionid,service[],bool:completed,message[])
{
    new query[256];
    if(completed)
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_public_service_orders SET status=1,completed_at=NOW(),processing_at=NULL WHERE invoice_id=%d AND receiver_id=%d AND status=2",
            invoiceid,pData[playerid][pID]);
    else
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_public_service_orders SET status=0,completed_at=NULL,processing_at=NULL WHERE invoice_id=%d AND receiver_id=%d AND status=2",
            invoiceid,pData[playerid][pID]);
    mysql_tquery(g_SQL,query);
    if(completed)
    {
        FactionCore_Log(factionid,pData[playerid][pID],"PUBLIC_SERVICE_COMPLETE",service);
        if(message[0]) SendClientMessageEx(playerid,COLOR_WHITEP,"%s",message);
    }
    else
    {
        SendClientMessageEx(playerid,COLOR_GREY3,"Invoice sudah dibayar, tetapi layanan belum dapat diberikan: %s. Perbaiki kendala lalu buka kembali /pservice untuk mencoba lagi.",message);
        printf("[PUBLIC SERVICE INVOICE] delivery pending invoice=%d player=%d faction=%d service=%s",
            invoiceid,pData[playerid][pID],factionid,service);
    }
    return 1;
}

stock FS_ResetInvoiceClaim(invoiceid,playerdbid)
{
    new query[192];
    mysql_format(g_SQL,query,sizeof(query),
        "UPDATE faction_public_service_orders SET status=0,processing_at=NULL WHERE invoice_id=%d AND receiver_id=%d AND status=2",
        invoiceid,playerdbid);
    mysql_tquery(g_SQL,query);
    return 1;
}
stock FactionServices_InvoicePaid(playerid,invoiceid)
{
    if(playerid<0||playerid>=MAX_PLAYERS||!IsPlayerConnected(playerid)||
        !pData[playerid][IsLoggedIn]||invoiceid<1) return 0;
    new query[320];
    mysql_format(g_SQL,query,sizeof(query),
        "UPDATE faction_public_service_orders SET status=2,processing_at=NOW() WHERE invoice_id=%d AND receiver_id=%d AND status=0 AND EXISTS(SELECT 1 FROM faction_invoices WHERE id=%d AND receiver_id=%d AND status=2)",
        invoiceid,pData[playerid][pID],invoiceid,pData[playerid][pID]);
    if(!mysql_tquery(g_SQL,query,"FS_OnInvoiceClaimed","ddd",
        playerid,pData[playerid][pID],invoiceid))
        return 0;
    return 1;
}
forward FS_OnInvoiceClaimed(playerid,playerdbid,invoiceid);
public FS_OnInvoiceClaimed(playerid,playerdbid,invoiceid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid)
        return FS_ResetInvoiceClaim(invoiceid,playerdbid);
    if(mysql_errno(g_SQL))
        return FS_ResetInvoiceClaim(invoiceid,playerdbid);
    if(cache_affected_rows()<1) return 1;
    new query[320];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT faction_id,service_code,action,payload FROM faction_public_service_orders WHERE invoice_id=%d AND receiver_id=%d AND status=2 LIMIT 1",
        invoiceid,playerdbid);
    mysql_tquery(g_SQL,query,"FS_OnInvoiceOrder","ddd",
        playerid,playerdbid,invoiceid);
    return 1;
}
forward FS_OnInvoiceOrder(playerid,playerdbid,invoiceid);
public FS_OnInvoiceOrder(playerid,playerdbid,invoiceid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid)
        return FS_ResetInvoiceClaim(invoiceid,playerdbid);
    if(mysql_errno(g_SQL)||!cache_num_rows())
        return FS_ResetInvoiceClaim(invoiceid,playerdbid);
    new factionid,action,service[40],payload[128];
    cache_get_value_name_int(0,"faction_id",factionid);
    cache_get_value_name_int(0,"action",action);
    cache_get_value_name(0,"service_code",service,sizeof(service));
    cache_get_value_name(0,"payload",payload,sizeof(payload));
    new success=1,detail[128];
    switch(action)
    {
        case SVC_ACT_WEAPON:
        {
            {
                pData[playerid][pWeapLic]=1;
                pData[playerid][pWeapLicTime]=gettime()+(86400*14);
                format(detail,sizeof(detail),"Weapon License berhasil diterbitkan.");
            }
        }
        case SVC_ACT_DRIVER:
            format(detail,sizeof(detail),"Invoice Basic Driver License dibayar. Ujian praktik dimulai melalui persetujuan Phase 2.");
        case SVC_ACT_TRUCK:
            format(detail,sizeof(detail),"Invoice Commercial Driver License dibayar. Ujian praktik dimulai melalui persetujuan Phase 2.");
        case SVC_ACT_LUMBER:
        {
            {
                pData[playerid][pLumberLic]=1;
                pData[playerid][pLumberLicTime]=gettime()+(86400*14);
                format(detail,sizeof(detail),"Lumber License berhasil diterbitkan.");
            }
        }
        case SVC_ACT_IDCARD:
        {
            {
                pData[playerid][pIDCard]=1;
                pData[playerid][pIDCardTime]=gettime()+(86400*14);
                format(detail,sizeof(detail),"Arch ID Card berhasil diterbitkan.");
            }
        }
        case SVC_ACT_PLATE:
        {
            if(!FactionServices_ApplyPlate(playerid)) success=0;
            else format(detail,sizeof(detail),"Vehicle Plate berhasil dipasang.");
        }
        case SVC_ACT_MEDICINE,SVC_ACT_ANTIDEPRESSANT,SVC_ACT_BANDAGE:
        {
            if(!FactionMD_GiveServiceItem(playerid,action)) success=0;
            else format(detail,sizeof(detail),"Item layanan MD berhasil diterima.");
        }
        case SVC_ACT_NEWS_AD:
        {
            if(isnull(payload)) success=0;
            else
            {
                foreach(new i:Player)
                {
                    if(IsPlayerConnected(i)&&pData[i][pTogAds]==0)
                        SendClientMessageEx(i,COLOR_ORANGE2,"[NEWS AD] %s: %s",pData[playerid][pName],payload);
                }
                format(detail,sizeof(detail),"Advertisement berhasil dipublikasikan.");
            }
        }
        case SVC_ACT_RESTO_FOOD:
            return FactionResto_InvoiceDeliver(playerid,factionid,invoiceid,payload);
        default: success=0;
    }
    if(!success)
    {
        if(action==SVC_ACT_DRIVER)
            format(detail,sizeof(detail),"Kendaraan ujian belum tersedia atau lisensi sudah dimiliki. Coba lagi setelah kondisi diperbaiki.");
        else if(action==SVC_ACT_TRUCK)
            format(detail,sizeof(detail),"Kendaraan ujian truck belum tersedia atau lisensi sudah dimiliki. Coba lagi setelah kondisi diperbaiki.");
        else if(action==SVC_ACT_PLATE)
            format(detail,sizeof(detail),"Kamu harus mengendarai kendaraan pribadi yang valid untuk memasang plat.");
        else
            format(detail,sizeof(detail),"Persyaratan layanan belum terpenuhi atau inventory tidak dapat menerima item.");
        return FactionServices_SetInvoiceOrder(playerid,invoiceid,factionid,service,false,detail);
    }
    UpdatePlayerData(playerid);
    return FactionServices_SetInvoiceOrder(playerid,invoiceid,factionid,service,true,detail);
}

stock FS_ProcessPaidOrders(playerid)
{
    if(playerid<0||playerid>=MAX_PLAYERS||!IsPlayerConnected(playerid)||
        !pData[playerid][IsLoggedIn]) return 0;
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "UPDATE faction_public_service_orders SET status=0,processing_at=NULL WHERE receiver_id=%d AND status=2 AND processing_at IS NOT NULL AND processing_at<=DATE_SUB(NOW(),INTERVAL 2 MINUTE)",
        pData[playerid][pID]);
    if(!mysql_tquery(g_SQL,query,"FS_OnPaidOrderRecovery","dd",
        playerid,pData[playerid][pID]))
        return 0;
    return 1;
}
forward FS_OnPaidOrderRecovery(playerid,playerdbid);
public FS_OnPaidOrderRecovery(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid) return 1;
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT o.invoice_id FROM faction_public_service_orders o JOIN faction_invoices i ON i.id=o.invoice_id WHERE o.receiver_id=%d AND o.status=0 AND i.status=2 ORDER BY o.invoice_id ASC LIMIT 10",
        playerdbid);
    mysql_tquery(g_SQL,query,"FS_OnPaidOrders","dd",playerid,playerdbid);
    return 1;
}
forward FS_OnPaidOrders(playerid,playerdbid);
public FS_OnPaidOrders(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid) return 1;
    new ids[10],rows=cache_num_rows();
    if(rows>10) rows=10;
    for(new i;i<rows;i++) cache_get_value_name_int(i,"invoice_id",ids[i]);
    for(new i;i<rows;i++) FactionServices_InvoicePaid(playerid,ids[i]);
    return 1;
}

hook OnPlayerDisconnect(playerid,reason)
{
    #pragma unused reason
    SVC_InvoiceCreating[playerid]=false;
    SVC_PendingAction[playerid]=0;
    SVC_InvoiceFaction[playerid]=0;
    SVC_InvoicePayload[playerid][0]=EOS;
    SVC_AdText[playerid][0]=EOS;
    return 1;
}

stock FactionServices_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==SVC_PAY_CONFIRM)
    {
        new actorid=SVC_ConfirmActor[playerid];
        new actordb=SVC_ConfirmActorDb[playerid],targetdb=SVC_ConfirmTargetDb[playerid];
        SVC_ConfirmActorDb[playerid]=0;
        SVC_ConfirmTargetDb[playerid]=0;
        if(!response)
        {
            if(actorid>=0&&actorid<MAX_PLAYERS&&IsPlayerConnected(actorid)&&pData[actorid][pID]==actordb)
            {
                SVC_PayWaiting[actorid]=false;
                Info(actorid,"Target menolak pembayaran layanan.");
            }
            return 1;
        }
        if(actorid<0||actorid>=MAX_PLAYERS||!IsPlayerConnected(actorid)||
            !IsPlayerConnected(playerid)||pData[playerid][pID]!=targetdb||
            pData[actorid][pID]!=actordb||!SVC_PayWaiting[actorid]||
            SVC_PayActor[actorid]!=actorid||SVC_PayTarget[actorid]!=playerid||
            SVC_PayTargetDb[actorid]!=targetdb||SVC_PayActorDb[actorid]!=actordb)
            return Error(playerid,"Sesi pembayaran sudah kedaluwarsa. Buka kembali Public Service.");
        if(actorid!=playerid&&(!pData[actorid][pOnDuty]||
            pData[actorid][pFaction]!=SVC_PayFaction[actorid]||
            pData[actorid][pFactionRank]!=SVC_PayRank[actorid]||
            !FactionServices_TargetNear(actorid,playerid)))
        {
            SVC_PayWaiting[actorid]=false;
            return Error(playerid,"Petugas atau target sudah berpindah. Transaksi dibatalkan.");
        }
        SVC_PayWaiting[actorid]=false;
        return FactionServices_PayNow(actorid,playerid,SVC_PayService[actorid],
            SVC_PayAction[actorid],SVC_PayOverride[actorid]);
    }
    if(dialogid==SVC_STAFF_MAIN)
    {
        if(!response) return 1;
        if(!pData[playerid][pOnDuty]||pData[playerid][pFaction]!=SVC_Faction[playerid]||
            strcmp(SVC_Type[playerid],"PD",true)!=0)
            return Error(playerid,"Status petugas PD berubah.");
        if(listitem==0)
            return ShowPlayerDialog(playerid,SVC_DRIVE_TYPE,DIALOG_STYLE_LIST,"Drive Card",
                "Basic Driver\nCommercial Driver","Select","Close");
        if(listitem==1)
        {
            SVC_DriveMode[playerid]=0;
            SVC_DriveAction[playerid]=0;
            return FactionServices_ShowNearby(playerid);
        }
        return 1;
    }
    if(dialogid==SVC_DRIVE_TYPE)
    {
        if(!response) return 1;
        if(!pData[playerid][pOnDuty]||!Faction_IsType(playerid,"PD"))
            return Error(playerid,"Kamu harus On Duty di PD.");
        if(listitem==0) SVC_DriveAction[playerid]=SVC_ACT_DRIVER;
        else if(listitem==1) SVC_DriveAction[playerid]=SVC_ACT_TRUCK;
        else return 1;
        new menu[96];
        if(SVC_DriveAction[playerid]==SVC_ACT_DRIVER)
            format(menu,sizeof(menu),"Drive Test Quest\nPrint Basic Driver Licence");
        else
            format(menu,sizeof(menu),"Drive Test Quest\nPrint Commercial Driver Licence");
        return ShowPlayerDialog(playerid,SVC_DRIVE_ACTION,DIALOG_STYLE_LIST,"Drive Card - Action",menu,"Select","Back");
    }
    if(dialogid==SVC_DRIVE_ACTION)
    {
        if(!response) return ShowPlayerDialog(playerid,SVC_DRIVE_TYPE,DIALOG_STYLE_LIST,"Drive Card",
            "Basic Driver\nCommercial Driver","Select","Close");
        if(SVC_DriveAction[playerid]!=SVC_ACT_DRIVER&&SVC_DriveAction[playerid]!=SVC_ACT_TRUCK)
            return Error(playerid,"Jenis Drive Card tidak valid.");
        if(listitem<0||listitem>1) return 1;
        SVC_DriveMode[playerid]=(listitem==0)?1:2;
        return FactionServices_ShowNearby(playerid);
    }
    if(dialogid==SVC_NEARBY)
    {
        if(!response) { SVC_DriveMode[playerid]=0; SVC_DriveAction[playerid]=0; return 1; }
        if(!pData[playerid][pOnDuty]||pData[playerid][pFaction]!=SVC_Faction[playerid])
            return Error(playerid,"Status On Duty berubah. Buka kembali /fservice.");
        if(listitem<0||listitem>=SVC_TargetCount[playerid]) return Error(playerid,"Target layanan tidak valid.");
        SVC_TargetId[playerid]=SVC_TargetIds[playerid][listitem];
        if(SVC_DriveMode[playerid]>0)
            return FS_RequestDriveAction(playerid,SVC_TargetId[playerid]);
        return FactionServices_ShowMenu(playerid);
    }
    if(dialogid==SVC_MENU)
    {
        if(!response) return 1;
        return FactionServices_Select(playerid,listitem);
    }
    if(dialogid==SVC_PHASE2_CONFIRM)
    {
        new actorid=SVC_Phase2Actor[playerid],actordb=SVC_Phase2ActorDb[playerid];
        new action=SVC_Phase2Action[playerid];
        if(!response)
        {
            FS_PracticalQueueRemove(playerid);
            FS_PracticalReleaseReservation(playerid);
            if(actorid>=0&&actorid<MAX_PLAYERS&&actorid!=playerid&&IsPlayerConnected(actorid)&&pData[actorid][pID]==actordb)
                Info(actorid,"Target menunda Phase 2 ujian mengemudi.");
            FactionServices_ClearPhase2(playerid);
            Info(playerid,"Phase 2 ditunda. Tidak ada checkpoint yang diaktifkan.");
            return 1;
        }
        if(action!=SVC_ACT_DRIVER&&action!=SVC_ACT_TRUCK)
        {
            FS_PracticalReleaseReservation(playerid);
            FactionServices_ClearPhase2(playerid);
            return Error(playerid,"Jenis Phase 2 tidak valid.");
        }
        if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
            actorid<0||actorid>=MAX_PLAYERS||!IsPlayerConnected(actorid)||
            pData[actorid][pID]!=actordb||!FS_Phase2ActorValid(playerid))
        {
            FS_PracticalQueueRemove(playerid);
            FS_PracticalReleaseReservation(playerid);
            FactionServices_ClearPhase2(playerid);
            return Error(playerid,"Sesi petugas ujian atau target sudah tidak valid.");
        }
        if((action==SVC_ACT_DRIVER&&pData[playerid][pDriveLic])||
            (action==SVC_ACT_TRUCK&&pData[playerid][pTruckLic]))
        {
            FS_PracticalQueueRemove(playerid);
            FS_PracticalReleaseReservation(playerid);
            FactionServices_ClearPhase2(playerid);
            return Error(playerid,"Lisensi terkait sudah dimiliki.");
        }
        if(SVC_PracticalOwnerDb!=0&&SVC_PracticalOwnerDb!=pData[playerid][pID])
        {
            FS_PracticalQueueAdd(playerid);
            return 1;
        }
        if(!FS_PracticalAcquire(playerid,actorid,actordb))
        {
            FS_PracticalReleaseReservation(playerid);
            FactionServices_ClearPhase2(playerid);
            return Error(playerid,"Slot ujian praktik gagal diamankan. Coba ulang melalui Services PD.");
        }
        FactionServices_ClearPhase2(playerid);
        if(action==SVC_ACT_DRIVER)
        {
            if(!FactionServices_StartDriverExam(playerid))
            {
                FS_PracticalRelease(playerid);
                return Error(playerid,"Kendaraan ujian Basic Driver tidak tersedia.");
            }
            if(actorid!=playerid) Info(actorid,"Ujian praktik Basic Driver dimulai untuk %s.",pData[playerid][pName]);
            return 1;
        }
        if(!FactionServices_CreateTruckExam(playerid))
        {
            FS_PracticalRelease(playerid);
            return Error(playerid,"Kendaraan Hauling ujian Commercial Driver tidak tersedia.");
        }
        if(actorid!=playerid) Info(actorid,"Ujian praktik Commercial Driver dimulai untuk %s.",pData[playerid][pName]);
        return 1;
    }
    if(dialogid==SVC_NEWS_BROADCAST_TEXT)
    {
        if(!response) return 1;
        if(!pData[playerid][pOnDuty]||!Faction_IsType(playerid,"NEWS"))
            return Error(playerid,"Kamu harus On Duty di NEWS untuk mengirim broadcast.");
        if(isnull(inputtext)||strlen(inputtext)>127)
            return Error(playerid,"Teks broadcast wajib diisi dan maksimal 127 karakter.");
        return SVC_RequestNewsPermission(playerid,"service.broadcast_send",1,inputtext);
    }
    if(dialogid==SVC_NEWS_LIVE_TEXT)
    {
        if(!response) { SVC_AdTarget[playerid]=INVALID_PLAYER_ID; return 1; }
        new guest=SVC_AdTarget[playerid];
        if(guest==INVALID_PLAYER_ID||!IsPlayerConnected(guest)||pData[guest][pNewsGuest]!=playerid)
            return Error(playerid,"Undangan LIVE sudah tidak valid.");
        if(isnull(inputtext)||strlen(inputtext)>127)
            return Error(playerid,"Teks LIVE wajib diisi dan maksimal 127 karakter.");
        SVC_AdTarget[playerid]=INVALID_PLAYER_ID;
        return SVC_RequestNewsPermission(playerid,"service.live_broadcast",2,inputtext,guest);
    }
    if(dialogid==SVC_NEWS_AD)
    {
        if(!response) { SVC_AdTarget[playerid]=INVALID_PLAYER_ID; return 1; }
        new targetid=SVC_AdTarget[playerid];
        if(targetid==INVALID_PLAYER_ID||!IsPlayerConnected(targetid)||!pData[targetid][IsLoggedIn])
            return Error(playerid,"Target iklan tidak valid. Buka kembali Services.");
        if(isnull(inputtext)||strlen(inputtext)>100)
            return Error(playerid,"Isi iklan wajib diisi dan maksimal 100 karakter.");
        if(SVC_StaffMode[playerid])
        {
            if(!pData[playerid][pOnDuty]||pData[playerid][pFaction]!=SVC_Faction[playerid]||
                !FactionServices_TargetNear(playerid,targetid))
                return Error(playerid,"Status duty atau jarak target berubah. Buka kembali /service.");
        }
        else if(targetid!=playerid)
            return Error(playerid,"Target self-service tidak valid.");
        if(SVC_PendingAction[targetid])
            return Error(playerid,"Transaksi player tersebut sedang diproses.");
        format(SVC_AdText[targetid],sizeof(SVC_AdText[]),"%s",inputtext);
        SVC_AdTarget[playerid]=INVALID_PLAYER_ID;
        return FactionServices_Pay(playerid,targetid,"news_advertisement",SVC_ACT_NEWS_AD);
    }
    if(dialogid==SVC_QUIZ_CONFIRM)
    {
        if(!response)
        {
            new declinedActor=SVC_QuizActor[playerid];
            if(declinedActor>=0&&declinedActor<MAX_PLAYERS&&declinedActor!=playerid&&
                IsPlayerConnected(declinedActor)&&pData[declinedActor][pID]==SVC_QuizActorDb[playerid])
                Info(declinedActor,"Target menolak memulai ujian teori.");
            FactionServices_ClearQuiz(playerid);
            Info(playerid,"Ujian teori dibatalkan. Tidak ada biaya yang diproses.");
            return 1;
        }
        if(!FactionServices_QuizActorValid(playerid))
        {
            new invalidActor=SVC_QuizActor[playerid];
            FactionServices_ClearQuiz(playerid);
            if(invalidActor>=0&&invalidActor<MAX_PLAYERS&&IsPlayerConnected(invalidActor))
                Error(invalidActor,"Sesi petugas atau jarak target berubah. Ujian dibatalkan.");
            return Error(playerid,"Sesi petugas tidak valid atau target sudah berpindah. Ujian dibatalkan.");
        }
        if((SVC_QuizAction[playerid]==SVC_ACT_DRIVER&&pData[playerid][pDriveLic])||
            (SVC_QuizAction[playerid]==SVC_ACT_TRUCK&&pData[playerid][pTruckLic]))
        {
            FactionServices_ClearQuiz(playerid);
            return Error(playerid,"Lisensi terkait sudah dimiliki. Ujian dibatalkan.");
        }
        if(SVC_QuizActor[playerid]==playerid&&!SVC_StaffMode[playerid])
        {
            if(SVC_QuizAction[playerid]==SVC_ACT_DRIVER)
                return FS_CreatePublicInvoice(playerid,"driver_license",SVC_ACT_DRIVER,"");
            return FS_CreatePublicInvoice(playerid,"truck_license",SVC_ACT_TRUCK,"");
        }
        return FactionServices_LoadQuiz(playerid);
    }
    if(dialogid==SVC_QUIZ)
    {
        if(!response)
        {
            new cancelActor=SVC_QuizActor[playerid];
            if(cancelActor>=0&&cancelActor<MAX_PLAYERS&&cancelActor!=playerid&&
                IsPlayerConnected(cancelActor)&&pData[cancelActor][pID]==SVC_QuizActorDb[playerid])
                Info(cancelActor,"Target menghentikan ujian teori sebelum selesai.");
            FactionServices_ClearQuiz(playerid);
            Info(playerid,"Ujian teori dihentikan. Tidak ada lisensi yang diterbitkan.");
            return 1;
        }
        if(listitem<0||listitem>3||SVC_QuizAction[playerid]==0)
            return Error(playerid,"Jawaban atau sesi ujian tidak valid.");

        new question[96],options[4][64],correct;
        if(!FactionServices_GetQuestion(SVC_QuizAction[playerid],
            SVC_QuizIds[playerid][SVC_QuizStep[playerid]],question,sizeof(question),options,correct))
            return Error(playerid,"Soal ujian tidak valid.");
        if(listitem==correct) SVC_QuizScore[playerid]++;
        SVC_QuizStep[playerid]++;
        if(SVC_QuizStep[playerid]<SVC_QUIZ_COUNT)
            return FactionServices_ShowQuiz(playerid);

        new completedActor=SVC_QuizActor[playerid];
        new completedActorDb=SVC_QuizActorDb[playerid];
        new completedAction=SVC_QuizAction[playerid];
        new completedScore=SVC_QuizScore[playerid];

        if(completedScore<7)
        {
            FactionServices_ClearQuiz(playerid);
            Info(playerid,"Ujian teori belum lulus. Nilai kamu %d/10; minimal 7 jawaban benar.",completedScore);
            if(completedActor>=0&&completedActor<MAX_PLAYERS&&completedActor!=playerid&&
                IsPlayerConnected(completedActor)&&pData[completedActor][pID]==completedActorDb)
                Info(completedActor,"Target belum lulus ujian teori dengan nilai %d/10.",completedScore);
            return 1;
        }
        if(!FactionServices_QuizActorValid(playerid))
        {
            FactionServices_ClearQuiz(playerid);
            return Error(playerid,"Sesi petugas atau target berubah sebelum ujian selesai. Lisensi tidak diterbitkan.");
        }

        FactionServices_ClearQuiz(playerid);
        SVC_Phase2Actor[playerid]=completedActor;
        SVC_Phase2ActorDb[playerid]=completedActorDb;
        SVC_Phase2Faction[playerid]=IsPlayerConnected(completedActor)?pData[completedActor][pFaction]:0;
        SVC_Phase2Action[playerid]=completedAction;
        if(completedAction==SVC_ACT_TRUCK)
            return ShowPlayerDialog(playerid,SVC_PHASE2_CONFIRM,DIALOG_STYLE_MSGBOX,
                "Commercial Driver - Phase 2",
                "Teori lulus 7/10 atau lebih. Mulai ujian praktik menggunakan kendaraan Hauling di luar Los Santos?\nNyalakan mesin untuk menampilkan checkpoint.",
                "Mulai","Nanti");
        return ShowPlayerDialog(playerid,SVC_PHASE2_CONFIRM,DIALOG_STYLE_MSGBOX,
            "Basic Driver - Phase 2",
            "Teori lulus 7/10 atau lebih. Mulai ujian praktik menggunakan kendaraan di depan Police Department?\nNyalakan mesin untuk menampilkan checkpoint.",
            "Mulai","Nanti");
    }
    return 0;
}
