// Persistent, faction-ID based garage layer.
#define FG_DLG_MAIN 30040
#define FG_DLG_BROKE 30041
#define FG_DLG_BROKE_MENU 30042
#define FG_DLG_COMPONENT_AMOUNT 30043
#define FG_DLG_INFO 30044
#define FG_DLG_ADMIN_VEHICLES 30045
#define FG_DLG_ADMIN_ACTIONS 30046
#define FG_DLG_ADMIN_COLOR 30047
#define FG_DLG_ADMIN_DELETE 30048
#define FG_MAX_CHOICES 40

new FG_ChoiceIds[MAX_PLAYERS][FG_MAX_CHOICES];
new FG_ChoiceCount[MAX_PLAYERS];
new FG_AddGarageId[MAX_PLAYERS],FG_AddColor1[MAX_PLAYERS],FG_AddColor2[MAX_PLAYERS],FG_AddPlayerDbId[MAX_PLAYERS];
new FG_SelectedGarage[MAX_PLAYERS];
new FG_AdminGarageId[MAX_PLAYERS],FG_AdminDbId[MAX_PLAYERS],FG_AdminVehicleCount[MAX_PLAYERS];
new FG_AdminVehicleIds[MAX_PLAYERS][FG_MAX_CHOICES],FG_AdminVehicleFaction[MAX_PLAYERS][FG_MAX_CHOICES];
new FG_AdminVehicleSpawned[MAX_PLAYERS][FG_MAX_CHOICES],FG_AdminSelectedVehicle[MAX_PLAYERS];
new FG_AdminSelectedFaction[MAX_PLAYERS],FG_AdminSelectedSpawned[MAX_PLAYERS],FG_AdminRank[MAX_PLAYERS];
new FG_RepairPoint[MAX_PLAYERS];
new Float:FG_RepairX[MAX_PLAYERS], Float:FG_RepairY[MAX_PLAYERS], Float:FG_RepairZ[MAX_PLAYERS], Float:FG_RepairA[MAX_PLAYERS];
new FG_RepairWorld[MAX_PLAYERS], FG_RepairInterior[MAX_PLAYERS];
new FG_VehicleDbId[MAX_VEHICLES];
new FG_VehicleFaction[MAX_VEHICLES];
new FG_VehicleHome[MAX_VEHICLES];
new bool:FG_DespawnPending[MAX_PLAYERS];
new bool:FG_RepairPending[MAX_PLAYERS];
new FG_PendingVehicle[MAX_PLAYERS],FG_PendingAsset[MAX_PLAYERS],FG_PendingFaction[MAX_PLAYERS],FG_PendingDbId[MAX_PLAYERS];

public FactionGarage_IsFactionVehicle(vehicleid,factionid)
{
    if(vehicleid<1||vehicleid>=MAX_VEHICLES||factionid<1||!IsValidVehicle(vehicleid)) return 0;
    return (FG_VehicleDbId[vehicleid]>0 && FG_VehicleFaction[vehicleid]==factionid && FG_VehicleHome[vehicleid]>0);
}


new Text3D:FG_GarageLabels[128];
new FG_GaragePickups[128],FG_GarageLabelCount;
stock FactionGarage_LoadPoints()
{
    mysql_tquery(g_SQL,"SELECT g.id,g.garage_type,g.name,g.posx,g.posy,g.posz,g.world,g.interior,f.name AS faction_name FROM faction_garages g JOIN factions f ON f.id=g.faction_id WHERE g.active=1 AND f.is_active=1 ORDER BY g.faction_id,g.id","FactionGarage_OnPointsLoaded");
    return 1;
}
forward FactionGarage_OnPointsLoaded();
public FactionGarage_OnPointsLoaded()
{
    for(new i;i<FG_GarageLabelCount;i++)
    {
        if(IsValidDynamic3DTextLabel(FG_GarageLabels[i])) DestroyDynamic3DTextLabel(FG_GarageLabels[i]);
        if(FG_GaragePickups[i]>0) DestroyDynamicPickup(FG_GaragePickups[i]);
    }
    FG_GarageLabelCount=0;
    new rows=cache_num_rows();
    for(new i;i<rows&&FG_GarageLabelCount<sizeof(FG_GarageLabels);i++)
    {
        new id,world,interior,type[8],name[48],faction[48],label[192],color;
        new Float:x,Float:y,Float:z;
        cache_get_value_name_int(i,"id",id);
        cache_get_value_name_int(i,"world",world);
        cache_get_value_name_int(i,"interior",interior);
        cache_get_value_name(i,"garage_type",type,sizeof(type));
        cache_get_value_name(i,"name",name,sizeof(name));
        cache_get_value_name(i,"faction_name",faction,sizeof(faction));
        cache_get_value_name_float(i,"posx",x);
        cache_get_value_name_float(i,"posy",y);
        cache_get_value_name_float(i,"posz",z);
        if(!strcmp(type,"BROKE",true))
        {
            color=COLOR_RED;
            format(label,sizeof(label),"[FACTION BROKE GARAGE]\n%s - %s\nID %d | /fbroke",faction,name,id);
        }
        else
        {
            color=COLOR_LBLUE;
            format(label,sizeof(label),"[FACTION MAIN GARAGE]\n%s - %s\nID %d | /fgarage",faction,name,id);
        }
        new slot=FG_GarageLabelCount++;
        FG_GarageLabels[slot]=CreateDynamic3DTextLabel(label,color,x,y,z+0.25,15.0,INVALID_PLAYER_ID,INVALID_VEHICLE_ID,0,world,interior,-1,20.0);
        FG_GaragePickups[slot]=CreateDynamicPickup(1239,23,x,y,z,world,interior,-1,20.0);
    }
    printf("[FACTION GARAGE] Loaded %d garage markers.",FG_GarageLabelCount);
    return 1;
}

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
    SendClientMessageEx(playerid,COLOR_WHITEP,"Garage berhasil dibuat. ID Garage: %d",id);
    FactionGarage_LoadPoints();
    return 1;
}

alias:editgarage("editfgarage")
CMD:editgarage(playerid,params[])
{
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    new id,action[16],rest[64],query[768];
    if(sscanf(params,"ds[16]S()[64]",id,action,rest))
        return Usage(playerid,"/editfgarage [idgarage] [add/listveh/spawnveh/brokeveh/save/component]");
    if(!strcmp(action,"listveh",true))
    {
        if(id<1) return Error(playerid,"ID garage tidak valid.");
        FG_AdminGarageId[playerid]=id;
        FG_AdminDbId[playerid]=pData[playerid][pID];
        FG_AdminSelectedFaction[playerid]=0;
        FG_AdminRank[playerid]=pData[playerid][pFactionRank];
        FG_AdminVehicleCount[playerid]=0;
        mysql_format(g_SQL,query,sizeof(query),
            "SELECT v.id,v.faction_id,v.model_id,v.color1,v.color2,v.broke,v.is_spawned,v.vehicle_health FROM faction_vehicles v JOIN faction_garages g ON g.id=v.home_garage_id AND g.active=1 WHERE v.home_garage_id=%d AND v.active=1 ORDER BY v.id LIMIT %d",
            id,FG_MAX_CHOICES);
        mysql_tquery(g_SQL,query,"FactionGarage_OnListVehicles","ddd",playerid,pData[playerid][pID],id);
        return 1;
    }
    if(!strcmp(action,"add",true))
    {
        new color1,color2;
        if(sscanf(rest,"dd",color1,color2))
            return Usage(playerid,"/editfgarage [idgarage] add [color1] [color2] - model dipilih melalui menu 2D");
        if(color1<0||color1>255||color2<0||color2>255)
            return Error(playerid,"Warna kendaraan harus 0 sampai 255.");
        FG_AddGarageId[playerid]=id;
        FG_AddColor1[playerid]=color1;
        FG_AddColor2[playerid]=color2;
        FG_AddPlayerDbId[playerid]=pData[playerid][pID];
        return FactionUI_Open(playerid,FUI_GARAGE,212,
            "Faction Garage - Select Vehicle","Choose a vehicle model (ID 400-611).");
    }
    if(!strcmp(action,"component",true))
    {
        new assetid,cost;
        if(sscanf(rest,"dd",assetid,cost)) return Usage(playerid,"/editgarage [idgarage] component [assetid] [jumlah]");
        if(cost<1||cost>10000) return Error(playerid,"Biaya Component harus 1 sampai 10000.");
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_vehicles SET component_cost=%d WHERE id=%d AND home_garage_id=%d AND faction_id=(SELECT faction_id FROM faction_garages WHERE id=%d) AND active=1",
            cost,assetid,id,id);
        mysql_tquery(g_SQL,query,"FactionGarage_OnEdited","dd",playerid,pData[playerid][pID]);
        return 1;
    }
    if(!strcmp(action,"spawnveh",true)||!strcmp(action,"brokeveh",true))
    {
        new Float:x,Float:y,Float:z,Float:a;
        GetPlayerPos(playerid,x,y,z); GetPlayerFacingAngle(playerid,a);
        new garageType[8];
        format(garageType,sizeof(garageType),!strcmp(action,"spawnveh",true)?"MAIN":"BROKE");
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_garages SET spawnx=%f,spawny=%f,spawnz=%f,spawna=%f,world=%d,interior=%d WHERE id=%d AND garage_type='%e' AND active=1",
            x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),id,garageType);
        mysql_tquery(g_SQL,query,"FactionGarage_OnEdited","dd",playerid,pData[playerid][pID]);
        return 1;
    }
    if(!strcmp(action,"save",true))
    {
        if(GetPlayerState(playerid)!=PLAYER_STATE_DRIVER) return Error(playerid,"Kamu harus mengemudikan kendaraan yang akan disimpan.");
        new vehicleid=GetPlayerVehicleID(playerid);
        if(pData[playerid][pFaction]<1) return Error(playerid,"Kamu bukan anggota faction.");
        if(FG_VehicleDbId[vehicleid]>0)
        {
            if(FG_VehicleFaction[vehicleid]!=pData[playerid][pFaction])
                return Error(playerid,"Kendaraan ini milik faction lain.");
            return FactionGarage_DespawnVehicle(playerid,vehicleid);
        }
        foreach(new pv:PVehicles)
            if(pvData[pv][cVeh]==vehicleid)
                return Error(playerid,"Kendaraan pribadi/rental tidak dapat didaftarkan sebagai kendaraan faction.");
        new model=GetVehicleModel(vehicleid),color1,color2,Float:health,Float:x,Float:y,Float:z;
        if(model<400||model>611) return Error(playerid,"Model kendaraan tidak valid.");
        GetVehicleColor(vehicleid,color1,color2);
        GetVehicleHealth(vehicleid,health);
        GetVehiclePos(vehicleid,x,y,z);
        mysql_format(g_SQL,query,sizeof(query),
            "INSERT INTO faction_vehicles(faction_id,model_id,color1,color2,home_garage_id,responsible_id,component_cost,active,broke,is_spawned,vehicle_health) SELECT faction_id,%d,%d,%d,id,%d,10,1,0,0,%f FROM faction_garages WHERE id=%d AND faction_id=%d AND garage_type='MAIN' AND active=1 AND world=%d AND interior=%d AND POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2)<=36",
            model,color1,color2,pData[playerid][pID],health,id,pData[playerid][pFaction],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z);
        mysql_tquery(g_SQL,query,"FactionGarage_OnSavedNewVehicle","dddd",playerid,pData[playerid][pID],vehicleid,pData[playerid][pFaction]);
        return 1;
    }
    return Error(playerid,"Jenis edit garage tidak dikenal.");
}
forward FactionGarage_OnSavedNewVehicle(playerid,playerdbid,vehicleid,factionid);
public FactionGarage_OnSavedNewVehicle(playerid,playerdbid,vehicleid,factionid)
{
    if(cache_affected_rows()<1)
    {
        if(IsPlayerConnected(playerid)&&pData[playerid][pID]==playerdbid)
            return Error(playerid,"Save kendaraan gagal. Pastikan kamu berada di Main Garage yang benar.");
        return 1;
    }
    if(IsPlayerConnected(playerid)&&pData[playerid][pID]==playerdbid&&GetPlayerVehicleID(playerid)==vehicleid)
        RemovePlayerFromVehicle(playerid);
    if(IsValidVehicle(vehicleid)) DestroyVehicle(vehicleid);
    FactionGarage_Log(factionid,playerdbid,"VEHICLE_REGISTER","Kendaraan baru didaftarkan ke fleet faction");
    if(IsPlayerConnected(playerid)&&pData[playerid][pID]==playerdbid)
        Info(playerid,"Kendaraan berhasil didaftarkan ke Main Garage dan otomatis despawn.");
    return 1;
}
forward FactionGarage_OnVehicleAdded(playerid,playerdbid);
public FactionGarage_OnVehicleAdded(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(cache_affected_rows()>0) Info(playerid,"Kendaraan berhasil ditambahkan ke daftar garage.");
    else Error(playerid,"Garage utama tidak ditemukan.");
    return 1;
}
stock FactionGarage_ShowAdminVehicles(playerid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pAdmin]<5||
        pData[playerid][pID]!=FG_AdminDbId[playerid]||FG_AdminGarageId[playerid]<1)
        return Error(playerid,"Sesi daftar kendaraan faction sudah berakhir.");
    new query[384];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT v.id,v.faction_id,v.model_id,v.color1,v.color2,v.broke,v.is_spawned,v.vehicle_health FROM faction_vehicles v JOIN faction_garages g ON g.id=v.home_garage_id AND g.active=1 WHERE v.home_garage_id=%d AND v.active=1 ORDER BY v.id LIMIT %d",
        FG_AdminGarageId[playerid],FG_MAX_CHOICES);
    mysql_tquery(g_SQL,query,"FactionGarage_OnListVehicles","ddd",
        playerid,FG_AdminDbId[playerid],FG_AdminGarageId[playerid]);
    return 1;
}
forward FactionGarage_OnListVehicles(playerid,playerdbid,garageid);
public FactionGarage_OnListVehicles(playerid,playerdbid,garageid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FG_AdminDbId[playerid]!=playerdbid||FG_AdminGarageId[playerid]!=garageid||
        !FG_CanManageFleet(playerid)) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal membaca daftar kendaraan garage.");
    new rows=cache_num_rows(),list[3000],line[160];
    FG_AdminVehicleCount[playerid]=0;
    format(list,sizeof(list),"ASSET ID\tMODEL\tCOLOR\tSTATUS\tHEALTH\n");
    for(new i;i<rows&&i<FG_MAX_CHOICES;i++)
    {
        new id,factionid,model,color1,color2,broke,spawned;
        new Float:health;
        cache_get_value_name_int(i,"id",id);
        cache_get_value_name_int(i,"faction_id",factionid);
        cache_get_value_name_int(i,"model_id",model);
        cache_get_value_name_int(i,"color1",color1);
        cache_get_value_name_int(i,"color2",color2);
        cache_get_value_name_int(i,"broke",broke);
        cache_get_value_name_int(i,"is_spawned",spawned);
        cache_get_value_name_float(i,"vehicle_health",health);
        FG_AdminVehicleIds[playerid][i]=id;
        FG_AdminVehicleFaction[playerid][i]=factionid;
        FG_AdminVehicleSpawned[playerid][i]=spawned;
        format(line,sizeof(line),"%d\t%d\t%d/%d\t%s\t%.0f\n",
            id,model,color1,color2,broke?"Broke":(spawned?"Spawned":"Ready"),health);
        strcat(list,line,sizeof(list));
        FG_AdminVehicleCount[playerid]++;
    }
    if(!rows)
        return ShowPlayerDialog(playerid,FG_DLG_ADMIN_VEHICLES,DIALOG_STYLE_MSGBOX,
            "Faction Garage - Vehicle List","Belum ada kendaraan aktif di garage ini.",
            "Back","Close");
    return ShowPlayerDialog(playerid,FG_DLG_ADMIN_VEHICLES,DIALOG_STYLE_TABLIST_HEADERS,
        "Faction Garage - Vehicle List",list,"Manage","Close");
}
stock FG_CanManageFleet(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=FG_AdminDbId[playerid]) return 0;
    if(pData[playerid][pAdmin]>=5) return FG_AdminGarageId[playerid]>0;
    if(FG_AdminSelectedFaction[playerid]<1) return 0;
    return FG_AdminGarageId[playerid]==0&&
        pData[playerid][pFaction]==FG_AdminSelectedFaction[playerid]&&
        pData[playerid][pFactionRank]==FG_AdminRank[playerid];
}
stock FactionGarage_ShowFactionFleet(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pFaction]<1) return Error(playerid,"Faction fleet tidak valid.");
    FG_AdminDbId[playerid]=pData[playerid][pID];
    FG_AdminGarageId[playerid]=0;
    FG_AdminSelectedFaction[playerid]=pData[playerid][pFaction];
    FG_AdminRank[playerid]=pData[playerid][pFactionRank];
    FG_AdminVehicleCount[playerid]=0;
    new query[384];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,faction_id,model_id,color1,color2,broke,is_spawned,vehicle_health FROM faction_vehicles WHERE faction_id=%d AND active=1 ORDER BY id LIMIT %d",
        FG_AdminSelectedFaction[playerid],FG_MAX_CHOICES);
    mysql_tquery(g_SQL,query,"FG_OnFactionFleet","ddd",
        playerid,FG_AdminDbId[playerid],FG_AdminSelectedFaction[playerid]);
    return 1;
}
forward FG_OnFactionFleet(playerid,playerdbid,factionid);
public FG_OnFactionFleet(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        pData[playerid][pFaction]!=factionid||pData[playerid][pFactionRank]!=FG_AdminRank[playerid]||
        FG_AdminGarageId[playerid]!=0||FG_AdminSelectedFaction[playerid]!=factionid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat daftar kendaraan faction.");
    new rows=cache_num_rows(),list[3000],line[160];
    FG_AdminVehicleCount[playerid]=0;
    format(list,sizeof(list),"ASSET ID\tMODEL\tCOLOR\tSTATUS\tHEALTH\n");
    for(new i;i<rows&&i<FG_MAX_CHOICES;i++)
    {
        new id,model,color1,color2,broke,spawned;
        new Float:health;
        cache_get_value_name_int(i,"id",id);
        cache_get_value_name_int(i,"model_id",model);
        cache_get_value_name_int(i,"color1",color1);
        cache_get_value_name_int(i,"color2",color2);
        cache_get_value_name_int(i,"broke",broke);
        cache_get_value_name_int(i,"is_spawned",spawned);
        cache_get_value_name_float(i,"vehicle_health",health);
        FG_AdminVehicleIds[playerid][i]=id;
        FG_AdminVehicleFaction[playerid][i]=factionid;
        FG_AdminVehicleSpawned[playerid][i]=spawned;
        format(line,sizeof(line),"%d\t%d\t%d/%d\t%s\t%.0f\n",
            id,model,color1,color2,broke?"Broke":(spawned?"Spawned":"Ready"),health);
        strcat(list,line,sizeof(list));
        FG_AdminVehicleCount[playerid]++;
    }
    if(!rows)
        return ShowPlayerDialog(playerid,FG_DLG_ADMIN_VEHICLES,DIALOG_STYLE_MSGBOX,
            "Faction Fleet","Belum ada kendaraan aktif pada faction ini.","Back","Close");
    return ShowPlayerDialog(playerid,FG_DLG_ADMIN_VEHICLES,DIALOG_STYLE_TABLIST_HEADERS,
        "Faction Fleet",list,"Manage","Close");
}
stock FG_ReturnFleet(playerid)
{
    if(FG_AdminGarageId[playerid]>0) return FactionGarage_ShowAdminVehicles(playerid);
    return FactionGarage_ShowFactionFleet(playerid);
}
stock FG_ShowAdminVehicleActions(playerid)
{
    new title[64],vehicleIndex=-1;
    for(new i;i<FG_AdminVehicleCount[playerid];i++)
        if(FG_AdminVehicleIds[playerid][i]==FG_AdminSelectedVehicle[playerid]) vehicleIndex=i;
    if(vehicleIndex<0) return Error(playerid,"Kendaraan terpilih sudah tidak tersedia.");
    FG_AdminSelectedFaction[playerid]=FG_AdminVehicleFaction[playerid][vehicleIndex];
    FG_AdminSelectedSpawned[playerid]=FG_AdminVehicleSpawned[playerid][vehicleIndex];
    format(title,sizeof(title),"Vehicle Asset #%d",FG_AdminSelectedVehicle[playerid]);
    new menu[96];
    format(menu,sizeof(menu),"Edit Color\nDelete Vehicle");
    return ShowPlayerDialog(playerid,FG_DLG_ADMIN_ACTIONS,DIALOG_STYLE_LIST,title,menu,"Select","Back");
}
forward FG_OnAdminVehicleColorSaved(playerid,playerdbid,garageid,assetid,color1,color2);
public FG_OnAdminVehicleColorSaved(playerid,playerdbid,garageid,assetid,color1,color2)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FG_AdminDbId[playerid]!=playerdbid||FG_AdminGarageId[playerid]!=garageid||
        !FG_CanManageFleet(playerid)) return 1;
    if(mysql_errno(g_SQL)||cache_affected_rows()<1)
        return Error(playerid,"Warna kendaraan gagal disimpan. Periksa kembali asset dan garage.");
    for(new vehicleid=1;vehicleid<MAX_VEHICLES;vehicleid++)
    {
        if(IsValidVehicle(vehicleid)&&FG_VehicleDbId[vehicleid]==assetid)
            ChangeVehicleColor(vehicleid,color1,color2);
    }
    FactionGarage_Log(FG_AdminSelectedFaction[playerid],playerdbid,"VEHICLE_COLOR",
        "Warna kendaraan faction diperbarui melalui admin editor");
    Info(playerid,"Warna kendaraan #%d berhasil diperbarui. Kendaraan aktif ikut berubah.",assetid);
    return FG_ReturnFleet(playerid);
}
forward FG_OnAdminVehicleDeleted(playerid,playerdbid,garageid,assetid,factionid);
public FG_OnAdminVehicleDeleted(playerid,playerdbid,garageid,assetid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FG_AdminDbId[playerid]!=playerdbid||FG_AdminGarageId[playerid]!=garageid||
        !FG_CanManageFleet(playerid)) return 1;
    if(mysql_errno(g_SQL)||cache_affected_rows()<1)
        return Error(playerid,"Kendaraan tidak dapat dihapus. Pastikan kendaraan belum Spawned.");
    new detail[64];
    format(detail,sizeof(detail),"Asset #%d dihapus dari fleet",assetid);
    FactionGarage_Log(factionid,playerdbid,"VEHICLE_DELETE",detail);
    Info(playerid,"Kendaraan #%d dihapus dari daftar aktif garage.",assetid);
    return FG_ReturnFleet(playerid);
}
forward FactionGarage_OnEdited(playerid,playerdbid);
public FactionGarage_OnEdited(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(cache_affected_rows()>0) { Info(playerid,"Lokasi spawn garage berhasil diperbarui."); FactionGarage_LoadPoints(); }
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
    if(cache_affected_rows()>0) { Info(playerid,"Garage berhasil dinonaktifkan."); FactionGarage_LoadPoints(); }
    else Error(playerid,"Garage tidak ditemukan atau masih memiliki kendaraan.");
    return 1;
}

CMD:fgarage(playerid,params[])
{
    #pragma unused params
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]) return Error(playerid,"Kamu harus login untuk menggunakan Faction Garage.");
    if(pData[playerid][pFaction]<1) return Error(playerid,"Kamu bukan anggota faction.");
    printf("[FACTION GARAGE] main request player=%d dbid=%d faction=%d rank=%d world=%d interior=%d",playerid,pData[playerid][pID],pData[playerid][pFaction],pData[playerid][pFactionRank],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid));
    new query[512],Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,spawnx,spawny,spawnz,spawna,world,interior FROM faction_garages WHERE faction_id=%d AND garage_type='MAIN' AND active=1 AND world=%d AND interior=%d AND POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2)<=144.0 ORDER BY POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2) LIMIT 1",
        pData[playerid][pFaction],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z,x,y,z);
    mysql_tquery(g_SQL,query,"FactionGarage_OnMainNear","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionGarage_OnMainNear(playerid,playerdbid);
public FactionGarage_OnMainNear(playerid,playerdbid)
{
    printf("[FACTION GARAGE] main callback player=%d dbid=%d current=%d errno=%d rows=%d",playerid,playerdbid,IsPlayerConnected(playerid)?pData[playerid][pID]:0,mysql_errno(g_SQL),cache_num_rows());
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Database Main Garage gagal dibaca.");
    if(!cache_num_rows())
        return Error(playerid,"Main Garage faction tidak ditemukan dalam radius 12 meter. Datangi marker MAIN pada world dan interior yang sesuai.");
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
    if(mysql_errno(g_SQL)) return Error(playerid,"Database kendaraan faction gagal dibaca.");
    FG_ChoiceCount[playerid]=cache_num_rows();
    if(!FG_ChoiceCount[playerid])
        return Error(playerid,"Belum ada kendaraan aktif pada Main Garage ini. Admin dapat menambahkan melalui /editfgarage [idgarage] add.");
    if(FG_ChoiceCount[playerid]>FG_MAX_CHOICES) FG_ChoiceCount[playerid]=FG_MAX_CHOICES;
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

stock FactionGarage_ReleaseClaim(assetid,playerdbid)
{
    if(assetid<1||playerdbid<1) return 0;
    new query[192];
    mysql_format(g_SQL,query,sizeof(query),"UPDATE faction_vehicles SET is_spawned=0 WHERE id=%d AND responsible_id=%d AND is_spawned=1",assetid,playerdbid);
    mysql_tquery(g_SQL,query);
    return 1;
}
stock FactionGarage_SpawnVehicle(playerid,assetid,garageid,repair)
{
    if(pData[playerid][pFaction]<1) return Error(playerid,"Kamu bukan anggota faction.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_ClaimVehicle(%d,%d,%d,%d,%d)",
        pData[playerid][pFaction],assetid,garageid,pData[playerid][pID],repair);
    mysql_tquery(g_SQL,query,"FactionGarage_OnVehicleClaimed","ddddd",playerid,pData[playerid][pID],assetid,garageid,repair);
    return 1;
}
forward FactionGarage_OnVehicleClaimed(playerid,playerdbid,assetid,garageid,repair);
public FactionGarage_OnVehicleClaimed(playerid,playerdbid,assetid,garageid,repair)
{
    new success,reason;
    if(cache_num_rows())
    {
        cache_get_value_name_int(0,"success",success);
        cache_get_value_name_int(0,"reason",reason);
    }
    if(!success)
    {
        if(IsPlayerConnected(playerid)&&pData[playerid][pID]==playerdbid)
        {
            if(reason==2) return Error(playerid,"Masih ada satu kendaraan yang sedang aktif di Broke Garage.");
            if(reason==4) return Error(playerid,"Rank kamu tidak memiliki permission vehicle.access.");
            return Error(playerid,"Kendaraan tidak tersedia, sudah digunakan, atau bukan milik garage ini.");
        }
        return 1;
    }
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid)
    {
        FactionGarage_ReleaseClaim(assetid,playerdbid);
        return 1;
    }
    new query[768];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT v.id,v.faction_id,v.model_id,v.color1,v.color2,v.vehicle_health,v.home_garage_id,g.spawnx,g.spawny,g.spawnz,g.spawna,g.world,g.interior,g.posx,g.posy,g.posz FROM faction_vehicles v JOIN faction_garages g ON g.id=%d AND g.active=1 WHERE v.id=%d AND v.faction_id=%d AND v.active=1 AND v.is_spawned=1 AND v.responsible_id=%d LIMIT 1",
        garageid,assetid,pData[playerid][pFaction],playerdbid);
    mysql_tquery(g_SQL,query,"FactionGarage_OnSpawnData","dddd",playerid,playerdbid,assetid,repair);
    return 1;
}
forward FactionGarage_OnSpawnData(playerid,playerdbid,assetid,repair);
public FactionGarage_OnSpawnData(playerid,playerdbid,assetid,repair)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid)
    {
        FactionGarage_ReleaseClaim(assetid,playerdbid);
        return 1;
    }
    if(!cache_num_rows())
    {
        FactionGarage_ReleaseClaim(assetid,playerdbid);
        return Error(playerid,"Data kendaraan gagal dimuat. Klaim kendaraan dibatalkan.");
    }
    new factionid,model,color1,color2,home,world,interior;
    new Float:health,Float:x,Float:y,Float:z,Float:a,Float:px,Float:py,Float:pz;
    cache_get_value_name_int(0,"faction_id",factionid);
    cache_get_value_name_int(0,"model_id",model); cache_get_value_name_int(0,"color1",color1); cache_get_value_name_int(0,"color2",color2);
    cache_get_value_name_int(0,"home_garage_id",home); cache_get_value_name_float(0,"vehicle_health",health);
    cache_get_value_name_float(0,"spawnx",x); cache_get_value_name_float(0,"spawny",y); cache_get_value_name_float(0,"spawnz",z); cache_get_value_name_float(0,"spawna",a);
    cache_get_value_name_int(0,"world",world); cache_get_value_name_int(0,"interior",interior);
    cache_get_value_name_float(0,"posx",px); cache_get_value_name_float(0,"posy",py); cache_get_value_name_float(0,"posz",pz);
    if(GetPlayerVirtualWorld(playerid)!=world||GetPlayerInterior(playerid)!=interior||
       !IsPlayerInRangeOfPoint(playerid,6.0,px,py,pz))
    {
        FactionGarage_ReleaseClaim(assetid,playerdbid);
        return Error(playerid,"Kamu harus tetap berada di point garage saat mengambil kendaraan.");
    }
    return FactionGarage_CreateVehicle(playerid,playerdbid,assetid,factionid,home,model,color1,color2,health,x,y,z,a,world,interior,repair);
}
stock FactionGarage_CreateVehicle(playerid,playerdbid,assetid,factionid,home,model,color1,color2,Float:health,Float:x,Float:y,Float:z,Float:a,world,interior,repair)
{
    new vehicleid=CreateVehicle(model,x,y,z,a,color1,color2,-1);
    if(vehicleid==INVALID_VEHICLE_ID)
    {
        FactionGarage_ReleaseClaim(assetid,playerdbid);
        return Error(playerid,"Kendaraan gagal dimunculkan. Klaim kendaraan dibatalkan.");
    }
    SetVehicleVirtualWorld(vehicleid,world); LinkVehicleToInterior(vehicleid,interior); SetVehicleHealth(vehicleid,health);
    FG_VehicleDbId[vehicleid]=assetid; FG_VehicleFaction[vehicleid]=factionid; FG_VehicleHome[vehicleid]=home;
    PutPlayerInVehicle(playerid,vehicleid,0);
    if(repair) Info(playerid,"Kendaraan masuk ke Broke Garage. Perbaikan mesin memerlukan Component.");
    else Info(playerid,"Kendaraan faction berhasil diambil.");
    FactionGarage_Log(factionid,playerdbid,repair?"BROKE_TAKE":"VEHICLE_TAKE","Kendaraan dikeluarkan dari garage");
    return 1;
}

stock FactionGarage_DespawnVehicle(playerid,vehicleid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pFaction]<1)
        return Error(playerid,"Kamu bukan anggota faction.");
    if(vehicleid<1||vehicleid>=MAX_VEHICLES||!IsValidVehicle(vehicleid)||FG_VehicleDbId[vehicleid]<1)
        return Error(playerid,"Kendaraan ini bukan kendaraan faction terdaftar.");
    if(GetPlayerState(playerid)!=PLAYER_STATE_DRIVER||GetPlayerVehicleID(playerid)!=vehicleid)
        return Error(playerid,"Kamu harus menjadi pengemudi kendaraan faction.");
    if(FG_VehicleFaction[vehicleid]!=pData[playerid][pFaction])
        return Error(playerid,"Kamu tidak memiliki akses untuk menyimpan kendaraan faction ini.");
    if(FG_DespawnPending[playerid])
        return Error(playerid,"Permintaan despawn kendaraan sedang diproses.");
    FG_DespawnPending[playerid]=true;
    FG_PendingVehicle[playerid]=vehicleid;
    FG_PendingAsset[playerid]=FG_VehicleDbId[vehicleid];
    FG_PendingFaction[playerid]=FG_VehicleFaction[vehicleid];
    FG_PendingDbId[playerid]=pData[playerid][pID];
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT Faction_HasPermission(%d,%d,'vehicle.access') AS allowed",
        pData[playerid][pFaction],pData[playerid][pFactionRank]);
    if(!mysql_tquery(g_SQL,query,"FG_OnDespawnPermit","dd",playerid,pData[playerid][pID]))
    {
        FG_DespawnPending[playerid]=false;
        return Error(playerid,"Permission kendaraan gagal diperiksa.");
    }
    return 1;
}
forward FG_OnDespawnPermit(playerid,playerdbid);
public FG_OnDespawnPermit(playerid,playerdbid)
{
    if(playerid<0||playerid>=MAX_PLAYERS||!FG_DespawnPending[playerid]) return 1;
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
       FG_PendingDbId[playerid]!=playerdbid)
    {
        FG_DespawnPending[playerid]=false;
        return 1;
    }
    if(!cache_num_rows())
    {
        FG_DespawnPending[playerid]=false;
        return Error(playerid,"Rank kamu tidak memiliki permission vehicle.access.");
    }
    new allowed,vehicleid=FG_PendingVehicle[playerid],assetid=FG_PendingAsset[playerid];
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed)
    {
        FG_DespawnPending[playerid]=false;
        return Error(playerid,"Rank kamu tidak memiliki permission vehicle.access.");
    }
    if(!IsValidVehicle(vehicleid)||GetPlayerState(playerid)!=PLAYER_STATE_DRIVER||
       GetPlayerVehicleID(playerid)!=vehicleid||FG_VehicleDbId[vehicleid]!=assetid||
       FG_VehicleFaction[vehicleid]!=pData[playerid][pFaction])
    {
        FG_DespawnPending[playerid]=false;
        return Error(playerid,"Kendaraan berubah atau tidak lagi berada dalam kendalimu.");
    }
    new Float:health,query[512],factionid=FG_PendingFaction[playerid],broke;
    GetVehicleHealth(vehicleid,health);
    broke=(health<=350.0)?1:0;
    mysql_format(g_SQL,query,sizeof(query),
        "UPDATE faction_vehicles SET is_spawned=0,broke=%d,vehicle_health=%f,responsible_id=%d,broke_at=IF(%d=1,NOW(),NULL) WHERE id=%d AND faction_id=%d AND active=1 AND is_spawned=1",
        broke,health,playerdbid,broke,assetid,factionid);
    mysql_tquery(g_SQL,query,"FactionGarage_OnDespawnSaved","dddddd",
        playerid,playerdbid,vehicleid,assetid,factionid,broke);
    return 1;
}
forward FactionGarage_OnDespawnSaved(playerid,playerdbid,vehicleid,assetid,factionid,broke);
public FactionGarage_OnDespawnSaved(playerid,playerdbid,vehicleid,assetid,factionid,broke)
{
    if(playerid>=0&&playerid<MAX_PLAYERS) FG_DespawnPending[playerid]=false;
    if(cache_affected_rows()<1)
    {
        if(IsPlayerConnected(playerid)&&pData[playerid][pID]==playerdbid)
            Error(playerid,"Kendaraan gagal disimpan. Status database sudah berubah.");
        return 1;
    }
    if(vehicleid>0&&vehicleid<MAX_VEHICLES&&IsValidVehicle(vehicleid)&&FG_VehicleDbId[vehicleid]==assetid)
    {
        if(IsPlayerConnected(playerid)&&pData[playerid][pID]==playerdbid&&GetPlayerVehicleID(playerid)==vehicleid)
            RemovePlayerFromVehicle(playerid);
        DestroyVehicle(vehicleid);
        FG_VehicleDbId[vehicleid]=0;
        FG_VehicleFaction[vehicleid]=0;
        FG_VehicleHome[vehicleid]=0;
    }
    if(broke)
    {
        if(IsPlayerConnected(playerid)&&pData[playerid][pID]==playerdbid)
            Info(playerid,"Kendaraan rusak dan dipindahkan ke daftar Broke Garage dalam kondisi despawn.");
    }
    else if(IsPlayerConnected(playerid)&&pData[playerid][pID]==playerdbid)
        Info(playerid,"Kendaraan faction berhasil disimpan.");
    FactionGarage_Log(factionid,playerdbid,"VEHICLE_DESPAWN",broke?"Kendaraan masuk Broke Garage":"Kendaraan disimpan");
    return 1;
}
CMD:fdespawn(playerid,params[])
{
    if(GetPlayerState(playerid)!=PLAYER_STATE_DRIVER) return Error(playerid,"Kamu harus menjadi pengemudi kendaraan faction.");
    return FactionGarage_DespawnVehicle(playerid,GetPlayerVehicleID(playerid));
}


CMD:frepair(playerid,params[])
{
    #pragma unused params
    if(pData[playerid][pFaction]<1||!pData[playerid][pOnDuty]) return Error(playerid,"Hanya anggota faction On Duty yang dapat memperbaiki kendaraan.");
    if(GetPlayerState(playerid)!=PLAYER_STATE_DRIVER) return Error(playerid,"Kamu harus mengemudikan kendaraan yang sedang diperbaiki.");
    if(FG_RepairPending[playerid]) return Error(playerid,"Pemeriksaan perbaikan sedang diproses.");
    new vehicleid=GetPlayerVehicleID(playerid),assetid=FG_VehicleDbId[vehicleid],query[256];
    if(assetid<1||FG_VehicleFaction[vehicleid]!=pData[playerid][pFaction]) return Error(playerid,"Kendaraan ini bukan kendaraan faction kamu.");
    if(GetPlayerVirtualWorld(playerid)!=FG_RepairWorld[playerid]||
       GetPlayerInterior(playerid)!=FG_RepairInterior[playerid]||
       !IsPlayerInRangeOfPoint(playerid,6.0,FG_RepairX[playerid],FG_RepairY[playerid],FG_RepairZ[playerid]))
        return Error(playerid,"Perbaikan hanya dapat dilakukan di Broke Garage faction pada world dan interior yang benar.");
    FG_RepairPending[playerid]=true;
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT Faction_HasPermission(%d,%d,'vehicle.repair') AS allowed",
        pData[playerid][pFaction],pData[playerid][pFactionRank]);
    mysql_tquery(g_SQL,query,"FG_OnRepairPermission","ddddd",
        playerid,pData[playerid][pID],pData[playerid][pFaction],pData[playerid][pFactionRank],vehicleid);
    return 1;
}
forward FG_OnRepairPermission(playerid,playerdbid,factionid,ranklevel,vehicleid);
public FG_OnRepairPermission(playerid,playerdbid,factionid,ranklevel,vehicleid)
{
    if(playerid<0||playerid>=MAX_PLAYERS) return 1;
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        pData[playerid][pFaction]!=factionid||pData[playerid][pFactionRank]!=ranklevel||
        !pData[playerid][pOnDuty]||GetPlayerState(playerid)!=PLAYER_STATE_DRIVER||
        GetPlayerVehicleID(playerid)!=vehicleid||!FG_RepairPending[playerid]) 
    {
        FG_RepairPending[playerid]=false;
        return 1;
    }
    if(mysql_errno(g_SQL)||!cache_num_rows())
    {
        FG_RepairPending[playerid]=false;
        return Error(playerid,"Gagal memeriksa permission vehicle.repair.");
    }
    new allowed;
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed)
    {
        FG_RepairPending[playerid]=false;
        return Error(playerid,"Rank kamu tidak memiliki permission vehicle.repair.");
    }
    new assetid=FG_VehicleDbId[vehicleid],query[256];
    if(assetid<1||FG_VehicleFaction[vehicleid]!=factionid)
    {
        FG_RepairPending[playerid]=false;
        return Error(playerid,"Data kendaraan berubah sebelum perbaikan.");
    }
    mysql_format(g_SQL,query,sizeof(query),
        "CALL Faction_RepairVehicle(%d,%d,%d)",factionid,assetid,playerdbid);
    mysql_tquery(g_SQL,query,"FactionGarage_OnRepaired","ddd",playerid,playerdbid,vehicleid);
    return 1;
}
forward FactionGarage_OnRepaired(playerid,playerdbid,vehicleid);
public FactionGarage_OnRepaired(playerid,playerdbid,vehicleid)
{
    if(playerid>=0&&playerid<MAX_PLAYERS) FG_RepairPending[playerid]=false;
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    new success,reason;
    if(!cache_num_rows()) return Error(playerid,"Proses perbaikan gagal.");
    cache_get_value_name_int(0,"success",success);
    cache_get_value_name_int(0,"reason",reason);
    if(!success)
    {
        if(reason==1) Error(playerid,"Kendaraan tidak sedang dalam status Broke.");
        else if(reason==2) Error(playerid,"Component faction tidak mencukupi.");
        else if(reason==3) Error(playerid,"Rank kamu tidak memiliki permission vehicle.repair.");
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
    #pragma unused params
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]) return Error(playerid,"Kamu harus login untuk menggunakan Broke Garage.");
    if(pData[playerid][pFaction]<1) return Error(playerid,"Kamu bukan anggota faction.");
    printf("[FACTION GARAGE] broke request player=%d dbid=%d faction=%d rank=%d world=%d interior=%d",playerid,pData[playerid][pID],pData[playerid][pFaction],pData[playerid][pFactionRank],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid));
    new query[512],Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,spawnx,spawny,spawnz,spawna,world,interior FROM faction_garages WHERE faction_id=%d AND garage_type='BROKE' AND active=1 AND world=%d AND interior=%d AND POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2)<=144.0 ORDER BY POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2) LIMIT 1",
        pData[playerid][pFaction],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z,x,y,z);
    mysql_tquery(g_SQL,query,"FactionGarage_OnBrokeNear","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionGarage_OnBrokeNear(playerid,playerdbid);
public FactionGarage_OnBrokeNear(playerid,playerdbid)
{
    printf("[FACTION GARAGE] broke callback player=%d dbid=%d current=%d errno=%d rows=%d",playerid,playerdbid,IsPlayerConnected(playerid)?pData[playerid][pID]:0,mysql_errno(g_SQL),cache_num_rows());
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Database Broke Garage gagal dibaca.");
    if(!cache_num_rows())
        return Error(playerid,"Broke Garage faction tidak ditemukan dalam radius 12 meter. Datangi marker BROKE pada world dan interior yang sesuai.");
    cache_get_value_name_int(0,"id",FG_RepairPoint[playerid]);
    cache_get_value_name_float(0,"spawnx",FG_RepairX[playerid]); cache_get_value_name_float(0,"spawny",FG_RepairY[playerid]);
    cache_get_value_name_float(0,"spawnz",FG_RepairZ[playerid]); cache_get_value_name_float(0,"spawna",FG_RepairA[playerid]);
    cache_get_value_name_int(0,"world",FG_RepairWorld[playerid]); cache_get_value_name_int(0,"interior",FG_RepairInterior[playerid]);
    ShowPlayerDialog(playerid,FG_DLG_BROKE_MENU,DIALOG_STYLE_LIST,"Broke Garage","List Broke Vehicle\nComponent Storage\nDeposit Component","Select","Close");
    return 1;
}
stock FactionGarage_ShowBrokeList(playerid)
{
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),"SELECT v.id,v.model_id,v.color1,v.color2,v.vehicle_health,v.responsible_id,COALESCE(p.username,'Unknown') AS responsible_name,COALESCE(DATE_FORMAT(v.broke_at,'%%d-%%m-%%Y %%H:%%i'),'Unknown') AS broke_time FROM faction_vehicles v LEFT JOIN players p ON p.reg_id=v.responsible_id WHERE v.faction_id=%d AND v.broke=1 AND v.active=1 AND v.is_spawned=0 ORDER BY v.broke_at ASC,v.id ASC LIMIT %d",pData[playerid][pFaction],FG_MAX_CHOICES);
    mysql_tquery(g_SQL,query,"FactionGarage_OnBrokeList","dd",playerid,pData[playerid][pID]);
    return 1;
}
stock FG_ShowCompStock(playerid)
{
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"SELECT COALESCE(MAX(quantity),0) AS quantity FROM faction_storage WHERE faction_id=%d AND item_type='COMPONENT' AND item_key='COMPONENT'",pData[playerid][pFaction]);
    mysql_tquery(g_SQL,query,"FactionGarage_OnComponentStock","dd",playerid,pData[playerid][pID]);
    return 1;
}
stock FG_AskCompDeposit(playerid)
{
    if(!pData[playerid][pOnDuty]) return Error(playerid,"Kamu harus On Duty untuk deposit Component.");
    new amount=Inventory_Count(playerid,"Component"),prompt[160];
    if(amount<1) return Error(playerid,"Kamu tidak memiliki Component.");
    format(prompt,sizeof(prompt),"Component tersedia: %d\nMasukkan jumlah yang ingin disimpan ke faction:",amount);
    ShowPlayerDialog(playerid,FG_DLG_COMPONENT_AMOUNT,DIALOG_STYLE_INPUT,"Deposit Component",prompt,"Deposit","Cancel");
    return 1;
}
stock FactionGarage_DepositComponent(playerid,amount)
{
    if(!pData[playerid][pOnDuty]) return Error(playerid,"Kamu harus On Duty untuk deposit Component.");
    if(amount<1||Inventory_Count(playerid,"Component")<amount)
        return Error(playerid,"Jumlah Component tidak tersedia di inventory.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_DepositComponent(%d,%d,%d)",
        pData[playerid][pFaction],pData[playerid][pID],amount);
    mysql_tquery(g_SQL,query,"FG_OnCompDeposited","ddd",playerid,pData[playerid][pID],amount);
    return 1;
}
forward FG_OnCompDeposited(playerid,playerdbid,amount);
public FG_OnCompDeposited(playerid,playerdbid,amount)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    new success,remaining,slot;
    if(cache_num_rows())
    {
        cache_get_value_name_int(0,"success",success);
        cache_get_value_name_int(0,"remaining",remaining);
    }
    if(!success) return Error(playerid,"Deposit Component gagal. Pastikan jumlah cukup dan kamu On Duty.");
    slot=Inventory_GetItemID(playerid,"Component");
    if(slot!=-1)
    {
        if(remaining<1)
        {
            InventoryData[playerid][slot][invExists]=false;
            InventoryData[playerid][slot][invModel]=0;
            InventoryData[playerid][slot][invQuantity]=0;
            InventoryData[playerid][slot][invID]=0;
            strpack(InventoryData[playerid][slot][invItem],"",32 char);
        }
        else InventoryData[playerid][slot][invQuantity]=remaining;
    }
    FactionGarage_Log(pData[playerid][pFaction],playerdbid,"COMPONENT_DEPOSIT","Component faction storage");
    SendClientMessageEx(playerid,COLOR_WHITEP,"%d Component berhasil disimpan ke faction storage.",amount);
    return 1;
}

forward FactionGarage_OnComponentStock(playerid,playerdbid);
public FactionGarage_OnComponentStock(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    new stockCount=0,message[128];
    if(cache_num_rows()) cache_get_value_name_int(0,"quantity",stockCount);
    format(message,sizeof(message),"Component Storage faction: %d unit (%d g).\n\nComponent digunakan untuk memperbaiki mesin kendaraan Broke.",stockCount,stockCount*100);
    ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_MSGBOX,"Broke Garage - Component",message,"Close","");
    return 1;
}
forward FactionGarage_OnBrokeList(playerid,playerdbid);
public FactionGarage_OnBrokeList(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Database kendaraan faction gagal dibaca.");
    FG_ChoiceCount[playerid]=cache_num_rows();
    if(!FG_ChoiceCount[playerid])
        return ShowPlayerDialog(playerid,FG_DLG_INFO,DIALOG_STYLE_MSGBOX,"Broke Garage",
            "Tidak ada kendaraan yang menunggu perbaikan di Broke Garage.",
            "Tutup","");
    if(FG_ChoiceCount[playerid]>FG_MAX_CHOICES) FG_ChoiceCount[playerid]=FG_MAX_CHOICES;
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

forward FactionGarage_OnModelSelected(playerid, model);
public FactionGarage_OnModelSelected(playerid, model)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pAdmin]<5||
        FG_AddPlayerDbId[playerid]!=pData[playerid][pID]||
        model<400||model>611||FG_AddGarageId[playerid]<1)
        return Error(playerid,"Sesi pemilihan kendaraan Faction Garage sudah tidak valid.");

    new query[512],garageid=FG_AddGarageId[playerid];
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT INTO faction_vehicles(faction_id,model_id,color1,color2,home_garage_id,component_cost,active,broke,is_spawned,vehicle_health) SELECT faction_id,%d,%d,%d,id,10,1,0,0,1000 FROM faction_garages WHERE id=%d AND garage_type='MAIN' AND active=1",
        model,FG_AddColor1[playerid],FG_AddColor2[playerid],garageid);
    mysql_tquery(g_SQL,query,"FactionGarage_OnVehicleAdded","dd",playerid,pData[playerid][pID]);
    return 1;
}

stock FactionGarage_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==FG_DLG_ADMIN_VEHICLES)
    {
        if(!response) return 1;
        if(!FG_CanManageFleet(playerid))
            return Error(playerid,"Akses daftar kendaraan sudah kedaluwarsa atau vehicle.manage tidak tersedia.");
        if(FG_AdminVehicleCount[playerid]<1)
            return Error(playerid,"Tidak ada kendaraan untuk dikelola.");
        if(listitem<0||listitem>=FG_AdminVehicleCount[playerid])
            return Error(playerid,"Pilihan kendaraan tidak valid.");
        FG_AdminSelectedVehicle[playerid]=FG_AdminVehicleIds[playerid][listitem];
        return FG_ShowAdminVehicleActions(playerid);
    }
    if(dialogid==FG_DLG_ADMIN_ACTIONS)
    {
        if(!response) return FG_ReturnFleet(playerid);
        if(!FG_CanManageFleet(playerid)||FG_AdminSelectedVehicle[playerid]<1)
            return Error(playerid,"Sesi edit kendaraan sudah kedaluwarsa.");
        if(listitem==0)
        {
            new prompt[192];
            format(prompt,sizeof(prompt),"Asset ID: %d\nWarna saat ini mengikuti data garage.\nMasukkan format: [color1] [color2]\nNilai masing-masing 0-255.",
                FG_AdminSelectedVehicle[playerid]);
            return ShowPlayerDialog(playerid,FG_DLG_ADMIN_COLOR,DIALOG_STYLE_INPUT,
                "Edit Vehicle Color",prompt,"Save","Back");
        }
        if(listitem==1)
        {
            if(FG_AdminSelectedSpawned[playerid])
                return Error(playerid,"Kendaraan masih Spawned. Despawn kendaraan terlebih dahulu sebelum menghapusnya.");
            new prompt[192];
            format(prompt,sizeof(prompt),"Hapus asset kendaraan #%d dari daftar aktif garage?\nData akan dinonaktifkan, bukan dihapus permanen.",
                FG_AdminSelectedVehicle[playerid]);
            return ShowPlayerDialog(playerid,FG_DLG_ADMIN_DELETE,DIALOG_STYLE_MSGBOX,
                "Delete Faction Vehicle",prompt,"Delete","Cancel");
        }
        return Error(playerid,"Pilihan pengelolaan kendaraan tidak dikenal.");
    }
    if(dialogid==FG_DLG_ADMIN_COLOR)
    {
        if(!response) return FG_ShowAdminVehicleActions(playerid);
        if(!FG_CanManageFleet(playerid)||FG_AdminSelectedVehicle[playerid]<1)
            return Error(playerid,"Sesi ubah warna kendaraan sudah kedaluwarsa.");
        new color1,color2,query[384];
        if(sscanf(inputtext,"dd",color1,color2)||color1<0||color1>255||color2<0||color2>255)
            return Error(playerid,"Format warna harus dua angka 0-255. Contoh: 1 3");
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_vehicles SET color1=%d,color2=%d WHERE id=%d AND (%d=0 OR home_garage_id=%d) AND faction_id=%d AND active=1 AND (%d>=5 OR Faction_HasPermission(faction_id,%d,'vehicle.manage')=1)",
            color1,color2,FG_AdminSelectedVehicle[playerid],FG_AdminGarageId[playerid],FG_AdminGarageId[playerid],
            FG_AdminSelectedFaction[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
        mysql_tquery(g_SQL,query,"FG_OnAdminVehicleColorSaved","dddddd",
            playerid,FG_AdminDbId[playerid],FG_AdminGarageId[playerid],
            FG_AdminSelectedVehicle[playerid],color1,color2);
        return 1;
    }
    if(dialogid==FG_DLG_ADMIN_DELETE)
    {
        if(!response) return FG_ShowAdminVehicleActions(playerid);
        if(!FG_CanManageFleet(playerid)||FG_AdminSelectedVehicle[playerid]<1)
            return Error(playerid,"Sesi hapus kendaraan sudah kedaluwarsa.");
        new query[384];
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_vehicles SET active=0 WHERE id=%d AND (%d=0 OR home_garage_id=%d) AND faction_id=%d AND active=1 AND is_spawned=0 AND (%d>=5 OR Faction_HasPermission(faction_id,%d,'vehicle.manage')=1)",
            FG_AdminSelectedVehicle[playerid],FG_AdminGarageId[playerid],FG_AdminGarageId[playerid],
            FG_AdminSelectedFaction[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
        mysql_tquery(g_SQL,query,"FG_OnAdminVehicleDeleted","ddddd",
            playerid,FG_AdminDbId[playerid],FG_AdminGarageId[playerid],
            FG_AdminSelectedVehicle[playerid],FG_AdminSelectedFaction[playerid]);
        return 1;
    }
    if(dialogid==FG_DLG_INFO) return 1;
    if(dialogid==FG_DLG_BROKE_MENU)
    {
        if(!response) return 1;
        if(listitem==0) return FactionGarage_ShowBrokeList(playerid);
        if(listitem==1) return FG_ShowCompStock(playerid);
        if(listitem==2) return FG_AskCompDeposit(playerid);
        return 1;
    }
    if(dialogid==FG_DLG_COMPONENT_AMOUNT)
    {
        if(!response) return 1;
        if(!IsNumeric(inputtext)) return Error(playerid,"Jumlah harus berupa angka.");
        return FactionGarage_DepositComponent(playerid,strval(inputtext));
    }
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
        if(pData[i][pFaction]>0)
        {
            Info(i,"Pemberitahuan: refresh kendaraan faction dalam 30 detik. Kendaraan yang tidak sedang digunakan akan dipindahkan ke Broke Garage.");
            InfoTD_MSG(i,5000,"~y~FACTION VEHICLE REFRESH IN 30 SECONDS");
        }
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
    // Schedule relative to the completed refresh: 119m30s + 30s warning = 2 hours.
    SetTimer("FactionGarage_RefreshWarn",7170000,false);
    return 1;
}
stock FactionGarage_RespawnFaction(factionid)
{
    if(factionid<1||factionid>5) return 0;
    new count=0;
    for(new vehicleid=1;vehicleid<MAX_VEHICLES;vehicleid++)
    {
        if(FG_VehicleDbId[vehicleid]<1||FG_VehicleFaction[vehicleid]!=factionid||!IsValidVehicle(vehicleid)) continue;
        if(FactionGarage_IsOccupied(vehicleid)) continue;
        new Float:health,assetid=FG_VehicleDbId[vehicleid],query[256];
        GetVehicleHealth(vehicleid,health);
        new broke=(health<=350.0)?1:0;
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_vehicles SET is_spawned=0,broke=%d,vehicle_health=%f,broke_at=IF(%d=1,NOW(),NULL),responsible_id=0 WHERE id=%d AND faction_id=%d AND active=1 AND is_spawned=1",
            broke,health,broke,assetid,factionid);
        mysql_tquery(g_SQL,query);
        DestroyVehicle(vehicleid);
        FG_VehicleDbId[vehicleid]=0;
        FG_VehicleFaction[vehicleid]=0;
        FG_VehicleHome[vehicleid]=0;
        count++;
    }
    return count;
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


hook OnVehicleDeath(vehicleid,killerid)
{
    #pragma unused killerid
    if(vehicleid>0&&vehicleid<MAX_VEHICLES&&FG_VehicleDbId[vehicleid]>0)
    {
        new assetid=FG_VehicleDbId[vehicleid];
        new factionid=FG_VehicleFaction[vehicleid];
        new query[256];
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_vehicles SET is_spawned=0,broke=1,vehicle_health=0,broke_at=NOW() WHERE id=%d AND faction_id=%d AND active=1",
            assetid,factionid);
        mysql_tquery(g_SQL,query);
        FactionGarage_Log(factionid,0,"VEHICLE_DESTROYED","Kendaraan faction hancur dan masuk Broke Garage");
        FG_VehicleDbId[vehicleid]=0;
        FG_VehicleFaction[vehicleid]=0;
        FG_VehicleHome[vehicleid]=0;
    }
    return 1;
}
