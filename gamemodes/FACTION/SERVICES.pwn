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
            format(list,sizeof(list),"Weapon License\nBasic Driver License\nLumber License\nCommercial Driver License\nVehicle Plate\nCriminal Clearance Certificate (active status)");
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
    SVC_TargetCount[playerid]=0;
    new Float:x,Float:y,Float:z,list[2048],line[96];
    GetPlayerPos(playerid,x,y,z);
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
    SVC_StaffMode[playerid]=1;
    ShowPlayerDialog(playerid,SVC_NEARBY,DIALOG_STYLE_TABLIST_HEADERS,"Faction Service - Nearby Player",list,"Select","Close");
    return 1;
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

stock FactionServices_StartQuiz(actorid,targetid,action)
{
    if(!IsPlayerConnected(targetid)) return 0;
    SVC_QuizActor[targetid]=actorid;
    SVC_QuizActorDb[targetid]=IsPlayerConnected(actorid)?pData[actorid][pID]:0;
    SVC_QuizAction[targetid]=action;
    SVC_QuizStep[targetid]=0;
    SVC_QuizScore[targetid]=0;
    for(new i;i<SVC_QUIZ_COUNT;i++)
    {
        new pick,duplicate;
        do
        {
            pick=random(15);
            duplicate=0;
            for(new j;j<i;j++) if(SVC_QuizIds[targetid][j]==pick) duplicate=1;
        }
        while(duplicate);
        SVC_QuizIds[targetid][i]=pick;
    }
    Info(targetid,"Jawab 10 soal teori keselamatan berkendara. Minimal 7 jawaban benar untuk lanjut ke ujian praktik.");
    return FactionServices_ShowQuiz(targetid);
}

stock FactionServices_GetQuestion(questionid,question[],questionlen,options[][64],&correct)
{
    switch(questionid)
    {
        case 0:
        {
            format(question,questionlen,"Apa yang harus dilakukan saat lampu lalu lintas merah?");
            format(options[0],64,"Tetap jalan jika sepi"); format(options[1],64,"Berhenti sebelum garis"); format(options[2],64,"Mempercepat kendaraan"); format(options[3],64,"Membunyikan klakson");
            correct=1;
        }
        case 1:
        {
            format(question,questionlen,"Apa arti rambu STOP?");
            format(options[0],64,"Wajib berhenti penuh"); format(options[1],64,"Dilarang parkir"); format(options[2],64,"Jalan satu arah"); format(options[3],64,"Kecepatan minimum");
            correct=0;
        }
        case 2:
        {
            format(question,questionlen,"Saat ambulans dengan sirene mendekat, pengemudi harus...");
            format(options[0],64,"Menghalangi jalurnya"); format(options[1],64,"Mengikuti dari belakang"); format(options[2],64,"Memberi jalan dengan aman"); format(options[3],64,"Berhenti di tengah jalan");
            correct=2;
        }
        case 3:
        {
            format(question,questionlen,"Kapan sabuk pengaman digunakan?");
            format(options[0],64,"Hanya saat hujan"); format(options[1],64,"Hanya di jalan tol"); format(options[2],64,"Hanya pengemudi baru"); format(options[3],64,"Setiap kali berkendara");
            correct=3;
        }
        case 4:
        {
            format(question,questionlen,"Jika marka jalan berupa garis utuh, pengemudi sebaiknya...");
            format(options[0],64,"Tidak melintasi atau menyalip"); format(options[1],64,"Menyalip dengan cepat"); format(options[2],64,"Berputar balik"); format(options[3],64,"Berhenti di atas garis");
            correct=0;
        }
        case 5:
        {
            format(question,questionlen,"Apa tindakan aman saat hujan deras?");
            format(options[0],64,"Mempercepat kendaraan"); format(options[1],64,"Mengurangi kecepatan"); format(options[2],64,"Menutup lampu"); format(options[3],64,"Menjaga jarak lebih dekat");
            correct=1;
        }
        case 6:
        {
            format(question,questionlen,"Sebelum berbelok, pengemudi harus...");
            format(options[0],64,"Langsung memutar setir"); format(options[1],64,"Menutup kaca"); format(options[2],64,"Menyalakan lampu sein"); format(options[3],64,"Mengerem mendadak");
            correct=2;
        }
        case 7:
        {
            format(question,questionlen,"Mengapa jarak aman dengan kendaraan depan penting?");
            format(options[0],64,"Agar bisa menyalip terus"); format(options[1],64,"Agar kendaraan cepat panas"); format(options[2],64,"Agar tidak perlu mengerem"); format(options[3],64,"Memberi ruang untuk berhenti");
            correct=3;
        }
        case 8:
        {
            format(question,questionlen,"Saat palang perlintasan kereta mulai turun, pengemudi harus...");
            format(options[0],64,"Berhenti dan menunggu"); format(options[1],64,"Menerobos sebelum kereta"); format(options[2],64,"Berhenti di rel"); format(options[3],64,"Mendahului kendaraan lain");
            correct=0;
        }
        case 9:
        {
            format(question,questionlen,"Apa yang harus dilakukan jika kendaraan mengalami gangguan?");
            format(options[0],64,"Terus melaju secepatnya"); format(options[1],64,"Menepi di tempat aman"); format(options[2],64,"Berhenti di tikungan"); format(options[3],64,"Menutup semua lampu");
            correct=1;
        }
        case 10:
        {
            format(question,questionlen,"Penggunaan ponsel saat mengemudi dapat...");
            format(options[0],64,"Meningkatkan fokus"); format(options[1],64,"Mengurangi jarak pengereman"); format(options[2],64,"Mengalihkan perhatian"); format(options[3],64,"Membuat kendaraan stabil");
            correct=2;
        }
        case 11:
        {
            format(question,questionlen,"Di mana kendaraan sebaiknya tidak diparkir?");
            format(options[0],64,"Di tempat parkir resmi"); format(options[1],64,"Di garasi sendiri"); format(options[2],64,"Di area parkir khusus"); format(options[3],64,"Di depan akses darurat");
            correct=3;
        }
        case 12:
        {
            format(question,questionlen,"Apa yang dilakukan sebelum berpindah jalur?");
            format(options[0],64,"Periksa spion dan titik buta"); format(options[1],64,"Langsung berpindah"); format(options[2],64,"Matikan lampu"); format(options[3],64,"Berhenti mendadak");
            correct=0;
        }
        case 13:
        {
            format(question,questionlen,"Jika pejalan kaki sedang menyeberang di tempatnya, pengemudi harus...");
            format(options[0],64,"Membunyikan klakson terus"); format(options[1],64,"Memberi kesempatan menyeberang"); format(options[2],64,"Mempercepat kendaraan"); format(options[3],64,"Menghalangi penyeberangan");
            correct=1;
        }
        default:
        {
            format(question,questionlen,"Apa yang harus dilakukan sebelum mulai berkendara?");
            format(options[0],64,"Memeriksa kondisi kendaraan"); format(options[1],64,"Melepas sabuk pengaman"); format(options[2],64,"Mengabaikan lampu indikator"); format(options[3],64,"Menutup kaca depan");
            correct=0;
        }
    }
    return 1;
}

stock FactionServices_ShowQuiz(playerid)
{
    if(SVC_QuizStep[playerid]>=SVC_QUIZ_COUNT) return 0;
    new question[144],options[4][64],correct,list[320],title[64];
    FactionServices_GetQuestion(SVC_QuizIds[playerid][SVC_QuizStep[playerid]],question,sizeof(question),options,correct);
    format(list,sizeof(list),"%s\n%s\n%s\n%s",options[0],options[1],options[2],options[3]);
    format(title,sizeof(title),"SIM Theory - %d/%d: %s",SVC_QuizStep[playerid]+1,SVC_QUIZ_COUNT,question);
    ShowPlayerDialog(playerid,SVC_QUIZ,DIALOG_STYLE_LIST,title,list,"Jawab","Keluar");
    return 1;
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
            pData[targetid][pWeapLicTime]=gettime()+(86400*8);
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
            pData[targetid][pLumberLicTime]=gettime()+(86400*15);
            Info(targetid,"Lumber License berhasil diterbitkan.");
        }
        case SVC_ACT_HEALTH_CERT:
        {
            pData[targetid][pHealthCertTime]=gettime();
            Info(targetid,"Health Certificate berhasil diterbitkan oleh petugas MD.");
        }
        case SVC_ACT_CRIMINAL_CERT:
        {
            pData[targetid][pCriminalCertTime]=gettime();
            Info(targetid,"Criminal Clearance Certificate berhasil diterbitkan petugas PD berdasarkan status kriminal aktif.");
        }
        case SVC_ACT_IDCARD:
        {
            pData[targetid][pIDCard]=1;
            pData[targetid][pIDCardTime]=gettime()+(86400*15);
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

stock FactionServices_StartDriverExam(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
       pData[playerid][pGetSIM]||GetPVarInt(playerid,"SVC_TRUCK_TEST"))
        return 0;
    new Float:x,Float:y,Float:z,Float:a;
    GetPlayerPos(playerid,x,y,z);
    GetPlayerFacingAngle(playerid,a);
    x+=3.5;
    new vehicleid=CreateVehicle(445,x,y,z+0.35,a,1,1,-1);
    if(vehicleid==INVALID_VEHICLE_ID) return 0;
    SetVehicleVirtualWorld(vehicleid,GetPlayerVirtualWorld(playerid));
    LinkVehicleToInterior(vehicleid,GetPlayerInterior(playerid));
    SVC_DriverVehicle[playerid]=vehicleid;
    pData[playerid][pGetSIM]=1;
    PutPlayerInVehicle(playerid,vehicleid,0);
    SetPlayerCheckpoint(playerid,getsimpoint1,3.0);
    Info(playerid,"Teori SIM lulus. Kendaraan ujian dibuat di lokasi pendaftaran. Ikuti seluruh checkpoint praktik.");
    return 1;
}
stock FS_IsDriverExamCar(playerid,vehicleid)
{
    return IsPlayerConnected(playerid)&&pData[playerid][pGetSIM]&&
        vehicleid!=INVALID_VEHICLE_ID&&SVC_DriverVehicle[playerid]==vehicleid&&
        IsValidVehicle(vehicleid);
}
stock FS_CancelDriverExam(playerid,bool:notify)
{
    new vehicleid=SVC_DriverVehicle[playerid];
    if(!pData[playerid][pGetSIM]&&vehicleid==INVALID_VEHICLE_ID) return 0;
    pData[playerid][pGetSIM]=0;
    SVC_DriverVehicle[playerid]=INVALID_VEHICLE_ID;
    DisablePlayerCheckpoint(playerid);
    if(IsPlayerConnected(playerid)&&GetPlayerVehicleID(playerid)==vehicleid)
        RemovePlayerFromVehicle(playerid);
    if(vehicleid!=INVALID_VEHICLE_ID&&IsValidVehicle(vehicleid))
        DestroyVehicle(vehicleid);
    if(notify&&IsPlayerConnected(playerid))
        Error(playerid,"Ujian Basic Driver License dibatalkan. Silakan daftar kembali melalui Services PD.");
    return 1;
}
stock FS_FinishDriverExam(playerid,vehicleid)
{
    if(!FS_IsDriverExamCar(playerid,vehicleid)) return 0;
    pData[playerid][pGetSIM]=0;
    SVC_DriverVehicle[playerid]=INVALID_VEHICLE_ID;
    DisablePlayerCheckpoint(playerid);
    RemovePlayerFromVehicle(playerid);
    if(IsValidVehicle(vehicleid)) DestroyVehicle(vehicleid);
    return 1;
}

stock FactionServices_CreateTruckExam(playerid)
{
    new Float:x,Float:y,Float:z,Float:a;
    GetPlayerPos(playerid,x,y,z);
    GetPlayerFacingAngle(playerid,a);
    x+=5.5;
    new vehicleid=CreateVehicle(515,x,y,z+0.35,a,1,1,-1);
    if(vehicleid==INVALID_VEHICLE_ID) return 0;
    SVC_TruckVehicle[playerid]=vehicleid;
    SetVehicleVirtualWorld(vehicleid,GetPlayerVirtualWorld(playerid));
    LinkVehicleToInterior(vehicleid,GetPlayerInterior(playerid));
    PutPlayerInVehicle(playerid,vehicleid,0);
    return 1;
}

stock FS_SetTruckCP(playerid,step)
{
    switch(step)
    {
        case 0: SetPlayerCheckpoint(playerid,getsimpoint1,3.0);
        case 1: SetPlayerCheckpoint(playerid,getsimpoint2,3.0);
        case 2: SetPlayerCheckpoint(playerid,getsimpoint3,3.0);
        case 3: SetPlayerCheckpoint(playerid,getsimpoint4,3.0);
        case 4: SetPlayerCheckpoint(playerid,getsimpoint5,3.0);
        case 5: SetPlayerCheckpoint(playerid,getsimpoint6,3.0);
        case 6: SetPlayerCheckpoint(playerid,getsimpoint7,3.0);
        case 7: SetPlayerCheckpoint(playerid,getsimpoint8,3.0);
        case 8: SetPlayerCheckpoint(playerid,getsimpoint9,3.0);
        case 9: SetPlayerCheckpoint(playerid,getsimpoint10,3.0);
        case 10: SetPlayerCheckpoint(playerid,getsimpoint11,3.0);
        case 11: SetPlayerCheckpoint(playerid,getsimpoint12,3.0);
    }
    return 1;
}

stock FactionServices_CancelTruckExam(playerid,bool:notify)
{
    if(!GetPVarInt(playerid,"SVC_TRUCK_TEST")) return 0;
    DeletePVar(playerid,"SVC_TRUCK_TEST");
    DeletePVar(playerid,"SVC_TRUCK_STEP");
    DisablePlayerCheckpoint(playerid);
    if(IsValidVehicle(SVC_TruckVehicle[playerid])) DestroyVehicle(SVC_TruckVehicle[playerid]);
    SVC_TruckVehicle[playerid]=INVALID_VEHICLE_ID;
    if(notify&&IsPlayerConnected(playerid))
        Error(playerid,"Ujian Commercial Driver License dibatalkan. Silakan daftar ulang di Services PD.");
    return 1;
}
stock FS_HandleTruckCP(playerid)
{
    if(!GetPVarInt(playerid,"SVC_TRUCK_TEST")) return 0;
    new vehicleid=GetPlayerVehicleID(playerid);
    if(GetPlayerState(playerid)!=PLAYER_STATE_DRIVER||vehicleid!=SVC_TruckVehicle[playerid])
    {
        FactionServices_CancelTruckExam(playerid,true);
        return 1;
    }
    new step=GetPVarInt(playerid,"SVC_TRUCK_STEP")+1;
    if(step>=12)
    {
        pData[playerid][pTruckLic]=1;
        pData[playerid][pTruckLicTime]=gettime()+(86400*15);
        UpdatePlayerData(playerid);
        DeletePVar(playerid,"SVC_TRUCK_TEST");
        DeletePVar(playerid,"SVC_TRUCK_STEP");
        DisablePlayerCheckpoint(playerid);
        RemovePlayerFromVehicle(playerid);
        if(IsValidVehicle(SVC_TruckVehicle[playerid])) DestroyVehicle(SVC_TruckVehicle[playerid]);
        SVC_TruckVehicle[playerid]=INVALID_VEHICLE_ID;
        Info(playerid,"Commercial Driver License berhasil diterbitkan setelah ujian praktik.");
        return 1;
    }
    SetPVarInt(playerid,"SVC_TRUCK_STEP",step);
    FS_SetTruckCP(playerid,step);
    return 1;
}
stock FactionServices_OnVehicleExit(playerid,vehicleid)
{
    if(GetPVarInt(playerid,"SVC_TRUCK_TEST")&&vehicleid==SVC_TruckVehicle[playerid])
        return FactionServices_CancelTruckExam(playerid,true);
    if(pData[playerid][pGetSIM]&&SVC_DriverVehicle[playerid]==vehicleid)
        return FS_CancelDriverExam(playerid,true);
    return 0;
}
stock FactionServices_OnDisconnect(playerid)
{
    FactionServices_CancelTruckExam(playerid,false);
    FS_CancelDriverExam(playerid,false);
    SVC_TruckVehicle[playerid]=INVALID_VEHICLE_ID;
    SVC_DriverVehicle[playerid]=INVALID_VEHICLE_ID;
    SVC_AdTarget[playerid]=INVALID_PLAYER_ID;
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
        switch(listitem)
        {
            case 0: format(key,size,"service.weapon_license");
            case 1: format(key,size,"service.driver_license");
            case 2: format(key,size,"service.lumber_license");
            case 3: format(key,size,"service.truck_license");
            case 4: format(key,size,"service.vehicle_plate");
            case 5: format(key,size,"service.criminal_clearance");
            default: return 0;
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
        switch(listitem)
        {
            case 0: { action=SVC_ACT_WEAPON; format(service,sizeof(service),"weapon_license"); }
            case 1: { action=SVC_ACT_DRIVER; format(service,sizeof(service),"driver_license"); }
            case 2: { action=SVC_ACT_LUMBER; format(service,sizeof(service),"lumber_license"); }
            case 3: { action=SVC_ACT_TRUCK; format(service,sizeof(service),"truck_license"); }
            case 4: { action=SVC_ACT_PLATE; format(service,sizeof(service),"vehicle_plate"); }
            case 5:
            {
                if(!SVC_StaffMode[playerid]) return 1;
                action=SVC_ACT_CRIMINAL_CERT;
                format(service,sizeof(service),"criminal_clearance");
            }
            default: return 1;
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
        if(pData[targetid][pHealthCertTime]>0)
            return Error(playerid,"Target sudah memiliki Health Certificate aktif.");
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
        if(pData[targetid][pWeapLic]) return Error(playerid,"Player sudah memiliki Weapon License.");
    }
    else if(action==SVC_ACT_DRIVER)
    {
        if(!FactionServices_HasIDCard(targetid)) return Error(playerid,"Player harus memiliki Arch ID Card yang masih berlaku.");
        if(pData[targetid][pDriveLic]) return Error(playerid,"Player sudah memiliki Basic Driver License.");
        if(pData[targetid][pGetSIM]||GetPVarInt(targetid,"SVC_TRUCK_TEST")) return Error(playerid,"Player sedang menjalani ujian berkendara.");
        return FactionServices_StartQuiz(playerid,targetid,SVC_ACT_DRIVER);
    }
    else if(action==SVC_ACT_TRUCK)
    {
        if(!FactionServices_HasIDCard(targetid)) return Error(playerid,"Player harus memiliki Arch ID Card yang masih berlaku.");
        if(pData[targetid][pTruckLic]) return Error(playerid,"Player sudah memiliki Commercial Driver License.");
        if(pData[targetid][pGetSIM]||GetPVarInt(targetid,"SVC_TRUCK_TEST")) return Error(playerid,"Player sedang menjalani ujian berkendara.");
        return FactionServices_StartQuiz(playerid,targetid,SVC_ACT_TRUCK);
    }
    else if(action==SVC_ACT_LUMBER)
    {
        if(!FactionServices_HasIDCard(targetid)) return Error(playerid,"Player harus memiliki Arch ID Card yang masih berlaku.");
        if(pData[targetid][pLumberLic]) return Error(playerid,"Player sudah memiliki Lumber License.");
    }
    else if(action==SVC_ACT_IDCARD)
    {
        if(pData[targetid][pIDCard]) return Error(playerid,"Player sudah memiliki Arch ID Card.");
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
    SVC_InvoiceCreating[playerid]=false;
    SVC_PendingAction[playerid]=0;
    if(mysql_errno(g_SQL)||!cache_num_rows())
    {
        printf("[PUBLIC SERVICE INVOICE] create failed dbid=%d faction=%d errno=%d",
            playerdbid,factionid,mysql_errno(g_SQL));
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
            if(pData[playerid][pWeapLic]) success=0;
            else
            {
                pData[playerid][pWeapLic]=1;
                pData[playerid][pWeapLicTime]=gettime()+(86400*8);
                format(detail,sizeof(detail),"Weapon License berhasil diterbitkan.");
            }
        }
        case SVC_ACT_DRIVER:
        {
            if(pData[playerid][pDriveLic]||!FactionServices_StartDriverExam(playerid)) success=0;
            else format(detail,sizeof(detail),"Invoice Basic Driver License telah dibayar. Selesaikan ujian mengemudi.");
        }
        case SVC_ACT_TRUCK:
        {
            if(pData[playerid][pTruckLic]||!FactionServices_CreateTruckExam(playerid)) success=0;
            else
            {
                SetPVarInt(playerid,"SVC_TRUCK_TEST",1);
                SetPVarInt(playerid,"SVC_TRUCK_STEP",0);
                FS_SetTruckCP(playerid,0);
                format(detail,sizeof(detail),"Invoice Commercial Driver License telah dibayar. Selesaikan rute ujian truck.");
            }
        }
        case SVC_ACT_LUMBER:
        {
            if(pData[playerid][pLumberLic]) success=0;
            else
            {
                pData[playerid][pLumberLic]=1;
                pData[playerid][pLumberLicTime]=gettime()+(86400*15);
                format(detail,sizeof(detail),"Lumber License berhasil diterbitkan.");
            }
        }
        case SVC_ACT_IDCARD:
        {
            if(pData[playerid][pIDCard]&&pData[playerid][pIDCardTime]>gettime()) success=0;
            else
            {
                pData[playerid][pIDCard]=1;
                pData[playerid][pIDCardTime]=gettime()+(86400*15);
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
    if(dialogid==SVC_NEARBY)
    {
        if(!response) return 1;
        if(!pData[playerid][pOnDuty]||pData[playerid][pFaction]!=SVC_Faction[playerid])
            return Error(playerid,"Status On Duty berubah. Buka kembali /service.");
        if(listitem<0||listitem>=SVC_TargetCount[playerid]) return Error(playerid,"Target layanan tidak valid.");
        SVC_TargetId[playerid]=SVC_TargetIds[playerid][listitem];
        return FactionServices_ShowMenu(playerid);
    }
    if(dialogid==SVC_MENU)
    {
        if(!response) return 1;
        return FactionServices_Select(playerid,listitem);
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
    if(dialogid==SVC_QUIZ)
    {
        if(!response)
        {
            SVC_QuizStep[playerid]=0;
            SVC_QuizScore[playerid]=0;
            SVC_QuizActor[playerid]=INVALID_PLAYER_ID;
            return 1;
        }
        if(listitem<0||listitem>3) return Error(playerid,"Jawaban tidak valid.");
        new question[144],options[4][64],correct;
        FactionServices_GetQuestion(SVC_QuizIds[playerid][SVC_QuizStep[playerid]],question,sizeof(question),options,correct);
        if(listitem==correct) SVC_QuizScore[playerid]++;
        SVC_QuizStep[playerid]++;
        if(SVC_QuizStep[playerid]<SVC_QUIZ_COUNT) return FactionServices_ShowQuiz(playerid);
        new actorid=SVC_QuizActor[playerid],actordb=SVC_QuizActorDb[playerid],quizAction=SVC_QuizAction[playerid];
        SVC_QuizStep[playerid]=0;
        if(SVC_QuizScore[playerid]<7)
        {
            Info(playerid,"Ujian teori belum lulus. Nilai kamu %d/10; minimal 7 jawaban benar.",SVC_QuizScore[playerid]);
            SVC_QuizScore[playerid]=0;
            SVC_QuizActor[playerid]=INVALID_PLAYER_ID;
            SVC_QuizAction[playerid]=0;
            return 1;
        }
        SVC_QuizScore[playerid]=0;
        SVC_QuizActor[playerid]=INVALID_PLAYER_ID;
        SVC_QuizAction[playerid]=0;
        if(quizAction==SVC_ACT_TRUCK)
            return FactionServices_Pay(actorid,playerid,"truck_license",SVC_ACT_TRUCK,actordb);
        return FactionServices_Pay(actorid,playerid,"driver_license",SVC_ACT_DRIVER,actordb);
    }
    return 0;
}
