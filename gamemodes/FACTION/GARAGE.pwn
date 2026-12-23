// Persistent, faction-ID based garage layer.
#define FG_DLG_MAIN 61200
#define FG_DLG_BROKE 61201
#define FG_DLG_CONFIRM 61202
#define FG_MAX_CHOICES 40

new FG_ChoiceIds[MAX_PLAYERS][FG_MAX_CHOICES];
new FG_ChoiceCount[MAX_PLAYERS];
new FG_SelectedGarage[MAX_PLAYERS];
new FG_RepairPoint[MAX_PLAYERS];
new Float:FG_RepairX[MAX_PLAYERS], Float:FG_RepairY[MAX_PLAYERS], Float:FG_RepairZ[MAX_PLAYERS], Float:FG_RepairA[MAX_PLAYERS];
new FG_RepairWorld[MAX_PLAYERS], FG_RepairInterior[MAX_PLAYERS];
new FG_VehicleDbId[MAX_VEHICLES];
new FG_VehicleFaction[MAX_VEHICLES];
new FG_VehicleHome[MAX_VEHICLES];

stock FactionGarage_Log(factionid, actorid, action[], detail[])
{
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),"INSERT INTO faction_logs(faction_id,actor_id,action,detail,created_at) VALUES(%d,%d,'%e','%e',NOW())",factionid,actorid,action,detail);
    return mysql_tquery(g_SQL,query);
}

CMD:createfgarage(playerid,params[])
{
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    new factionid,type[12],query[512],Float:x,Float:y,Float:z,Float:a;
    if(sscanf(params,"ds[12]",factionid,type)) return Usage(playerid,"/createfgarage [idfaction] [MAIN/BROKE]");
    if(strcmp(type,"MAIN",true)&&strcmp(type,"BROKE",true)) return Error(playerid,"Type garage harus MAIN atau BROKE.");
    GetPlayerPos(playerid,x,y,z); GetPlayerFacingAngle(playerid,a);
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT INTO faction_garages(faction_id,garage_type,name,posx,posy,posz,posa,spawnx,spawny,spawnz,spawna,world,interior,active) SELECT id,'%e','%e',%f,%f,%f,%f,%f,%f,%f,%f,%d,%d,1 FROM factions WHERE id=%d AND is_active=1",
        type,type,x,y,z,a,x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),factionid);
    mysql_tquery(g_SQL,query,"FactionGarage_OnCreated","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionGarage_OnCreated(playerid,playerdbid);
public FactionGarage_OnCreated(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    new id=cache_insert_id();
    if(id<1) return Error(playerid,"Garage gagal dibuat. Pastikan ID faction aktif.");
    Info(playerid,"Garage berhasil dibuat. ID Garage: %d",id);
    return 1;
}

CMD:editgarage(playerid,params[])
{
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    new id,action[16],rest[64],query[768];
    if(sscanf(params,"ds[16]S()[64]",id,action,rest))
        return Usage(playerid,"/editgarage [idgarage] [add/spawnveh/brokeveh/save]");
    if(!strcmp(action,"add",true))
    {
        new modelText[32],model,color1,color2,component;
        if(sscanf(rest,"s[32]ddd",modelText,color1,color2,component))
            return Usage(playerid,"/editgarage [idgarage] add [modelid/nama] [color1] [color2] [component]");
        if(modelText[0]>='0'&&modelText[0]<='9') model=strval(modelText);
        else model=GetVehicleModelByName(modelText);
        if(model<400||model>611||color1<0||color1>255||color2<0||color2>255||component<1)
            return Error(playerid,"Model ID/nama, warna, atau biaya Component tidak valid.");
        mysql_format(g_SQL,query,sizeof(query),
            "INSERT INTO faction_vehicles(faction_id,model_id,color1,color2,home_garage_id,component_cost,active,broke,is_spawned,vehicle_health) SELECT faction_id,%d,%d,%d,id,%d,1,0,0,1000 FROM faction_garages WHERE id=%d AND garage_type='MAIN' AND active=1",
            model,color1,color2,component,id);
        mysql_tquery(g_SQL,query,"FactionGarage_OnVehicleAdded","dd",playerid,pData[playerid][pID]);
        return 1;
    }
    if(!strcmp(action,"spawnveh",true)||!strcmp(action,"brokeveh",true))
    {
        new Float:x,Float:y,Float:z,Float:a;
        GetPlayerPos(playerid,x,y,z); GetPlayerFacingAngle(playerid,a);
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_garages SET spawnx=%f,spawny=%f,spawnz=%f,spawna=%f,world=%d,interior=%d WHERE id=%d AND active=1",
            x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),id);
        mysql_tquery(g_SQL,query,"FactionGarage_OnEdited","dd",playerid,pData[playerid][pID]);
        return 1;
    }
    if(!strcmp(action,"save",true))
    {
        if(GetPlayerState(playerid)!=PLAYER_STATE_DRIVER) return Error(playerid,"Kamu harus mengemudikan kendaraan faction.");
        new vehicleid=GetPlayerVehicleID(playerid);
        if(FG_VehicleDbId[vehicleid]<1||FG_VehicleFaction[vehicleid]!=pData[playerid][pFaction])
            return Error(playerid,"Kendaraan ini tidak terdaftar pada faction kamu.");
        return FactionGarage_DespawnVehicle(playerid,vehicleid);
    }
    return Error(playerid,"Jenis edit garage tidak dikenal.");
}
forward FactionGarage_OnVehicleAdded(playerid,playerdbid);
public FactionGarage_OnVehicleAdded(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(cache_affected_rows()>0) Info(playerid,"Kendaraan berhasil ditambahkan ke daftar garage.");
    else Error(playerid,"Garage utama tidak ditemukan.");
    return 1;
}
forward FactionGarage_OnEdited(playerid,playerdbid);
public FactionGarage_OnEdited(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(cache_affected_rows()>0) Info(playerid,"Lokasi spawn garage berhasil diperbarui.");
    else Error(playerid,"Garage tidak ditemukan.");
    return 1;
}

CMD:deletefgarage(playerid,params[])
{
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    new id,query[512];
    if(sscanf(params,"d",id)) return Usage(playerid,"/deletefgarage [idgarage]");
    mysql_format(g_SQL,query,sizeof(query),
        "UPDATE faction_garages SET active=0 WHERE id=%d AND active=1 AND NOT EXISTS(SELECT 1 FROM faction_vehicles WHERE home_garage_id=%d AND active=1)",
        id,id);
    mysql_tquery(g_SQL,query,"FactionGarage_OnDeleted","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionGarage_OnDeleted(playerid,playerdbid);
public FactionGarage_OnDeleted(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(cache_affected_rows()>0) Info(playerid,"Garage berhasil dinonaktifkan.");
    else Error(playerid,"Garage tidak ditemukan atau masih memiliki kendaraan.");
    return 1;
}

CMD:fgarage(playerid,params[])
{
    if(pData[playerid][pFaction]<1) return Error(playerid,"Kamu bukan anggota faction.");
    new query[512],Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,spawnx,spawny,spawnz,spawna,world,interior FROM faction_garages WHERE faction_id=%d AND garage_type='MAIN' AND active=1 AND world=%d AND interior=%d AND POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2)<=20.25 ORDER BY POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2) LIMIT 1",
        pData[playerid][pFaction],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z,x,y,z);
    mysql_tquery(g_SQL,query,"FactionGarage_OnMainNear","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionGarage_OnMainNear(playerid,playerdbid);
public FactionGarage_OnMainNear(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(!cache_num_rows()) return Error(playerid,"Kamu tidak berada di point Main Garage faction.");
    cache_get_value_name_int(0,"id",FG_SelectedGarage[playerid]);
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,model_id,color1,color2,vehicle_health FROM faction_vehicles WHERE faction_id=%d AND home_garage_id=%d AND active=1 AND broke=0 AND is_spawned=0 ORDER BY model_id",
        pData[playerid][pFaction],FG_SelectedGarage[playerid]);
    mysql_tquery(g_SQL,query,"FactionGarage_OnVehicleList","dd",playerid,playerdbid);
    return 1;
}
forward FactionGarage_OnVehicleList(playerid,playerdbid);
public FactionGarage_OnVehicleList(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    FG_ChoiceCount[playerid]=cache_num_rows();
    if(!FG_ChoiceCount[playerid]) return Error(playerid,"Tidak ada kendaraan yang tersedia di garage ini.");
    new list[2048],line[128];
    format(list,sizeof(list),"Model\tStatus\n");
    for(new i;i<FG_ChoiceCount[playerid]&&i<FG_MAX_CHOICES;i++)
    {
        new model,health; cache_get_value_name_int(i,"id",FG_ChoiceIds[playerid][i]);
        cache_get_value_name_int(i,"model_id",model); cache_get_value_name_int(i,"vehicle_health",health);
        format(line,sizeof(line),"%s\tReady\n",GetVehicleModelName(model)); strcat(list,line);
    }
    ShowPlayerDialog(playerid,FG_DLG_MAIN,DIALOG_STYLE_TABLIST_HEADERS,"Faction Garage",list,"Spawn","Close");
    return 1;
}

stock FactionGarage_SpawnVehicle(playerid,assetid,garageid,repair)
{
    new query[768], filter[16];
    if(repair) format(filter,sizeof(filter),"v.broke=1");
    else format(filter,sizeof(filter),"v.broke=0");
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT v.id,v.faction_id,v.model_id,v.color1,v.color2,v.vehicle_health,v.home_garage_id,g.spawnx,g.spawny,g.spawnz,g.spawna,g.world,g.interior FROM faction_vehicles v JOIN faction_garages g ON g.id=%d AND g.active=1 WHERE v.id=%d AND v.faction_id=%d AND v.active=1 AND v.is_spawned=0 AND %s LIMIT 1",
        garageid,assetid,pData[playerid][pFaction],filter);
    mysql_tquery(g_SQL,query,"FactionGarage_OnSpawnData","dddd",playerid,pData[playerid][pID],assetid,repair);
    return 1;
}
forward FactionGarage_OnSpawnData(playerid,playerdbid,assetid,repair);
public FactionGarage_OnSpawnData(playerid,playerdbid,assetid,repair)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(!cache_num_rows()) return Error(playerid,"Kendaraan tidak tersedia atau sudah digunakan.");
    new factionid,model,color1,color2,home,world,interior;
    new Float:health,Float:x,Float:y,Float:z,Float:a;
    cache_get_value_name_int(0,"faction_id",factionid);
    cache_get_value_name_int(0,"model_id",model); cache_get_value_name_int(0,"color1",color1); cache_get_value_name_int(0,"color2",color2);
    cache_get_value_name_int(0,"home_garage_id",home); cache_get_value_name_float(0,"vehicle_health",health);
    cache_get_value_name_float(0,"spawnx",x); cache_get_value_name_float(0,"spawny",y); cache_get_value_name_float(0,"spawnz",z); cache_get_value_name_float(0,"spawna",a);
    cache_get_value_name_int(0,"world",world); cache_get_value_name_int(0,"interior",interior);
    if(repair)
    {
        new check[256];
        mysql_format(g_SQL,check,sizeof(check),"SELECT id FROM faction_vehicles WHERE faction_id=%d AND broke=1 AND is_spawned=1 LIMIT 1",factionid);
        mysql_tquery(g_SQL,check,"FactionGarage_OnRepairSlotCheck","ddddffffii",playerid,playerdbid,assetid,home,x,y,z,a,world,interior);
        return 1;
    }
    FactionGarage_CreateVehicle(playerid,playerdbid,assetid,factionid,home,model,color1,color2,health,x,y,z,a,world,interior,0);
    return 1;
}
forward FactionGarage_OnRepairSlotCheck(playerid,playerdbid,assetid,home,Float:x,Float:y,Float:z,Float:a,world,interior);
public FactionGarage_OnRepairSlotCheck(playerid,playerdbid,assetid,home,Float:x,Float:y,Float:z,Float:a,world,interior)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(cache_num_rows()) return Error(playerid,"Masih ada satu kendaraan yang sedang aktif di Broke Garage.");
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),"SELECT faction_id,model_id,color1,color2,vehicle_health FROM faction_vehicles WHERE id=%d AND faction_id=%d AND is_spawned=0 AND broke=1 LIMIT 1",assetid,pData[playerid][pFaction]);
    mysql_tquery(g_SQL,query,"FG_OnRepairData","ddddffffii",playerid,playerdbid,assetid,home,x,y,z,a,world,interior);
    return 1;
}
forward FG_OnRepairData(playerid,playerdbid,assetid,home,Float:x,Float:y,Float:z,Float:a,world,interior);
public FG_OnRepairData(playerid,playerdbid,assetid,home,Float:x,Float:y,Float:z,Float:a,world,interior)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||!cache_num_rows()) return 1;
    new factionid,model,color1,color2; new Float:health;
    cache_get_value_name_int(0,"faction_id",factionid); cache_get_value_name_int(0,"model_id",model);
    cache_get_value_name_int(0,"color1",color1); cache_get_value_name_int(0,"color2",color2); cache_get_value_name_float(0,"vehicle_health",health);
    FactionGarage_CreateVehicle(playerid,playerdbid,assetid,factionid,home,model,color1,color2,health,x,y,z,a,world,interior,1);
    return 1;
}
stock FactionGarage_CreateVehicle(playerid,playerdbid,assetid,factionid,home,model,color1,color2,Float:health,Float:x,Float:y,Float:z,Float:a,world,interior,repair)
{
    new vehicleid=CreateVehicle(model,x,y,z,a,color1,color2,-1);
    if(vehicleid==INVALID_VEHICLE_ID) return Error(playerid,"Kendaraan gagal dimunculkan.");
    SetVehicleVirtualWorld(vehicleid,world); LinkVehicleToInterior(vehicleid,interior); SetVehicleHealth(vehicleid,health);
    FG_VehicleDbId[vehicleid]=assetid; FG_VehicleFaction[vehicleid]=factionid; FG_VehicleHome[vehicleid]=home;
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"UPDATE faction_vehicles SET is_spawned=1,responsible_id=%d WHERE id=%d AND is_spawned=0",playerdbid,assetid);
    mysql_tquery(g_SQL,query);
    PutPlayerInVehicle(playerid,vehicleid,0);
    if(repair) Info(playerid,"Kendaraan masuk ke Broke Garage. Perbaikan mesin memerlukan Component.");
    else Info(playerid,"Kendaraan faction berhasil diambil.");
    FactionGarage_Log(factionid,playerdbid,repair?"BROKE_TAKE":"VEHICLE_TAKE","Kendaraan dikeluarkan dari garage");
    return 1;
}

stock FactionGarage_DespawnVehicle(playerid,vehicleid)
{
    if(vehicleid<1||FG_VehicleDbId[vehicleid]<1) return Error(playerid,"Kendaraan ini bukan kendaraan faction terdaftar.");
    new Float:health,query[512],assetid=FG_VehicleDbId[vehicleid],factionid=FG_VehicleFaction[vehicleid];
    GetVehicleHealth(vehicleid,health);
    new broke=(health<=350.0)?1:0;
    mysql_format(g_SQL,query,sizeof(query),"UPDATE faction_vehicles SET is_spawned=0,broke=%d,vehicle_health=%f,responsible_id=%d,broke_at=IF(%d=1,NOW(),NULL) WHERE id=%d",broke,health,pData[playerid][pID],broke,assetid);
    mysql_tquery(g_SQL,query);
    RemovePlayerFromVehicle(playerid);
    DestroyVehicle(vehicleid);
    FG_VehicleDbId[vehicleid]=0; FG_VehicleFaction[vehicleid]=0; FG_VehicleHome[vehicleid]=0;
    if(broke) Info(playerid,"Kendaraan rusak dan dipindahkan ke daftar Broke Garage dalam kondisi despawn.");
    else Info(playerid,"Kendaraan faction berhasil disimpan.");
    FactionGarage_Log(factionid,pData[playerid][pID],"VEHICLE_DESPAWN",broke?"Kendaraan masuk Broke Garage":"Kendaraan disimpan");
    return 1;
}
CMD:fdespawn(playerid,params[])
{
    if(GetPlayerState(playerid)!=PLAYER_STATE_DRIVER) return Error(playerid,"Kamu harus menjadi pengemudi kendaraan faction.");
    return FactionGarage_DespawnVehicle(playerid,GetPlayerVehicleID(playerid));
}


CMD:frepair(playerid,params[])
{
    if(GetPlayerState(playerid)!=PLAYER_STATE_DRIVER) return Error(playerid,"Kamu harus mengemudikan kendaraan yang sedang diperbaiki.");
    new vehicleid=GetPlayerVehicleID(playerid),assetid=FG_VehicleDbId[vehicleid],query[256];
    if(assetid<1||FG_VehicleFaction[vehicleid]!=pData[playerid][pFaction]) return Error(playerid,"Kendaraan ini bukan kendaraan faction kamu.");
    if(GetPlayerVirtualWorld(playerid)!=FG_RepairWorld[playerid]||
       GetPlayerInterior(playerid)!=FG_RepairInterior[playerid]||
       !IsPlayerInRangeOfPoint(playerid,6.0,FG_RepairX[playerid],FG_RepairY[playerid],FG_RepairZ[playerid]))
        return Error(playerid,"Perbaikan hanya dapat dilakukan di Broke Garage faction pada world dan interior yang benar.");
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_RepairVehicle(%d,%d,%d)",pData[playerid][pFaction],assetid,pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"FactionGarage_OnRepaired","ddd",playerid,pData[playerid][pID],vehicleid);
    return 1;
}
forward FactionGarage_OnRepaired(playerid,playerdbid,vehicleid);
public FactionGarage_OnRepaired(playerid,playerdbid,vehicleid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    new success,reason;
    if(!cache_num_rows()) return Error(playerid,"Proses perbaikan gagal.");
    cache_get_value_name_int(0,"success",success);
    cache_get_value_name_int(0,"reason",reason);
    if(!success)
    {
        if(reason==1) Error(playerid,"Kendaraan tidak sedang dalam status Broke.");
        else if(reason==2) Error(playerid,"Component faction tidak mencukupi.");
        else Error(playerid,"Perbaikan gagal diproses.");
        return 1;
    }
    RemovePlayerFromVehicle(playerid);
    if(IsValidVehicle(vehicleid)) DestroyVehicle(vehicleid);
    FG_VehicleDbId[vehicleid]=0; FG_VehicleFaction[vehicleid]=0; FG_VehicleHome[vehicleid]=0;
    Info(playerid,"Mesin berhasil diperbaiki. Kendaraan kembali tersedia di Main Garage asal.");
    InfoTD_MSG(playerid,3500,"~g~ENGINE REPAIRED");
    FactionGarage_Log(pData[playerid][pFaction],playerdbid,"VEHICLE_REPAIR","Mesin diperbaiki dengan Component");
    return 1;
}

CMD:fbroke(playerid,params[])
{
    if(pData[playerid][pFaction]<1) return Error(playerid,"Kamu bukan anggota faction.");
    new query[512],Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,spawnx,spawny,spawnz,spawna,world,interior FROM faction_garages WHERE faction_id=%d AND garage_type='BROKE' AND active=1 AND world=%d AND interior=%d AND POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2)<=20.25 ORDER BY POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2) LIMIT 1",
        pData[playerid][pFaction],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z,x,y,z);
    mysql_tquery(g_SQL,query,"FactionGarage_OnBrokeNear","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionGarage_OnBrokeNear(playerid,playerdbid);
public FactionGarage_OnBrokeNear(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(!cache_num_rows()) return Error(playerid,"Kamu tidak berada di point Broke Garage faction.");
    cache_get_value_name_int(0,"id",FG_RepairPoint[playerid]);
    cache_get_value_name_float(0,"spawnx",FG_RepairX[playerid]); cache_get_value_name_float(0,"spawny",FG_RepairY[playerid]);
    cache_get_value_name_float(0,"spawnz",FG_RepairZ[playerid]); cache_get_value_name_float(0,"spawna",FG_RepairA[playerid]);
    cache_get_value_name_int(0,"world",FG_RepairWorld[playerid]); cache_get_value_name_int(0,"interior",FG_RepairInterior[playerid]);
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),"SELECT v.id,v.model_id,v.color1,v.color2,v.vehicle_health,v.responsible_id,COALESCE(p.username,'Unknown') AS responsible_name,COALESCE(DATE_FORMAT(v.broke_at,'%%d-%%m-%%Y %%H:%%i'),'Unknown') AS broke_time FROM faction_vehicles v LEFT JOIN players p ON p.reg_id=v.responsible_id WHERE v.faction_id=%d AND v.broke=1 AND v.active=1 AND v.is_spawned=0 ORDER BY v.broke_at ASC,v.id ASC LIMIT %d",pData[playerid][pFaction],FG_MAX_CHOICES);
    mysql_tquery(g_SQL,query,"FactionGarage_OnBrokeList","dd",playerid,playerdbid);
    return 1;
}
forward FactionGarage_OnBrokeList(playerid,playerdbid);
public FactionGarage_OnBrokeList(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    FG_ChoiceCount[playerid]=cache_num_rows(); if(!FG_ChoiceCount[playerid]) return Error(playerid,"Tidak ada kendaraan di Broke Garage.");
    new list[4096],line[256],responsibleName[32],brokeTime[24];
    format(list,sizeof(list),"Model\tVehicle ID\tResponsible\tBroke Time\n");
    for(new i;i<FG_ChoiceCount[playerid]&&i<FG_MAX_CHOICES;i++)
    {
        new model;
        cache_get_value_name_int(i,"id",FG_ChoiceIds[playerid][i]);
        cache_get_value_name_int(i,"model_id",model);
        cache_get_value_name(i,"responsible_name",responsibleName,sizeof(responsibleName));
        cache_get_value_name(i,"broke_time",brokeTime,sizeof(brokeTime));
        format(line,sizeof(line),"%s\t%d\t%s\t%s\n",GetVehicleModelName(model),FG_ChoiceIds[playerid][i],responsibleName,brokeTime);
        strcat(list,line);
    }
    ShowPlayerDialog(playerid,FG_DLG_BROKE,DIALOG_STYLE_TABLIST_HEADERS,"Broke Garage",list,"Take","Close");
    return 1;
}

stock FactionGarage_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    #pragma unused inputtext
    if(dialogid==FG_DLG_MAIN||dialogid==FG_DLG_BROKE)
    {
        if(!response) return 1;
        if(listitem<0||listitem>=FG_ChoiceCount[playerid]||listitem>=FG_MAX_CHOICES) return Error(playerid,"Pilihan kendaraan tidak valid.");
        new assetid=FG_ChoiceIds[playerid][listitem];
        if(dialogid==FG_DLG_MAIN) return FactionGarage_SpawnVehicle(playerid,assetid,FG_SelectedGarage[playerid],0);
        return FactionGarage_SpawnVehicle(playerid,assetid,FG_RepairPoint[playerid],1);
    }
    return 0;
}

forward FactionGarage_RefreshWarn();
public FactionGarage_RefreshWarn()
{
    foreach(new i:Player)
    {
        if(pData[i][pFaction]>0) Info(i,"Pemberitahuan: refresh kendaraan faction dalam 30 detik. Kendaraan yang tidak sedang digunakan akan dipindahkan ke Broke Garage.");
    }
    SetTimer("FactionGarage_RefreshNow",30000,false);
    return 1;
}
forward FactionGarage_RefreshNow();
public FactionGarage_RefreshNow()
{
    for(new vehicleid=1;vehicleid<MAX_VEHICLES;vehicleid++)
    {
        if(FG_VehicleDbId[vehicleid]<1||!IsValidVehicle(vehicleid)) continue;
        if(FactionGarage_IsOccupied(vehicleid)) continue;
        new Float:health; GetVehicleHealth(vehicleid,health);
        new assetid=FG_VehicleDbId[vehicleid],factionid=FG_VehicleFaction[vehicleid],query[256];
        new broke=(health<=350.0)?1:0;
        mysql_format(g_SQL,query,sizeof(query),"UPDATE faction_vehicles SET is_spawned=0,broke=%d,vehicle_health=%f,broke_at=IF(%d=1,NOW(),NULL) WHERE id=%d",broke,health,broke,assetid);
        mysql_tquery(g_SQL,query);
        DestroyVehicle(vehicleid);
        FG_VehicleDbId[vehicleid]=0; FG_VehicleFaction[vehicleid]=0; FG_VehicleHome[vehicleid]=0;
        foreach(new playerid:Player) if(pData[playerid][pFaction]==factionid)
        {
            if(broke) Info(playerid,"Kendaraan faction mogok dan dipindahkan ke Broke Garage.");
            else Info(playerid,"Kendaraan faction dikembalikan ke daftar Main Garage.");
        }
    }
    return 1;
}
stock FactionGarage_IsOccupied(vehicleid)
{
    foreach(new i:Player)
    {
        if(IsPlayerInVehicle(i,vehicleid)) return 1;
    }
    return 0;
}

stock FactionGarage_HandleKey(playerid,newkeys)
{
    if((newkeys & KEY_SUBMISSION) && GetPlayerState(playerid)==PLAYER_STATE_DRIVER)
    {
        new vehicleid=GetPlayerVehicleID(playerid);
        if(FG_VehicleDbId[vehicleid]>0)
            return FactionGarage_DespawnVehicle(playerid,vehicleid);
    }
    return 1;
}
