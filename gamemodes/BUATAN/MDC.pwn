#define MAX_FACTION_MDC_POINTS 128
new Text3D:FactionMDCLabels[MAX_FACTION_MDC_POINTS];
new FactionMDCPickups[MAX_FACTION_MDC_POINTS];
new FactionMDCLabelCount;

stock FactionMDC_LoadPoints()
{
    mysql_tquery(g_SQL,
        "SELECT m.id,m.posx,m.posy,m.posz,m.world,m.interior,f.name AS faction_name,f.type AS faction_type FROM faction_mdc_points m JOIN factions f ON f.id=m.faction_id WHERE m.active=1 AND f.is_active=1 AND f.type IN ('PD','MD') ORDER BY m.id LIMIT 128",
        "FactionMDC_OnPointsLoaded");
    return 1;
}
forward FactionMDC_OnPointsLoaded();
public FactionMDC_OnPointsLoaded()
{
    for(new i;i<FactionMDCLabelCount;i++)
    {
        if(IsValidDynamic3DTextLabel(FactionMDCLabels[i]))
            DestroyDynamic3DTextLabel(FactionMDCLabels[i]);
        if(IsValidDynamicPickup(FactionMDCPickups[i]))
            DestroyDynamicPickup(FactionMDCPickups[i]);
    }
    FactionMDCLabelCount=0;

    new rows=cache_num_rows();
    for(new i;i<rows && FactionMDCLabelCount<MAX_FACTION_MDC_POINTS;i++)
    {
        new faction[48],type[8],world,interior;
        new Float:x,Float:y,Float:z;
        cache_get_value_name(i,"faction_name",faction,sizeof(faction));
        cache_get_value_name(i,"faction_type",type,sizeof(type));
        cache_get_value_name_int(i,"world",world);
        cache_get_value_name_int(i,"interior",interior);
        cache_get_value_name_float(i,"posx",x);
        cache_get_value_name_float(i,"posy",y);
        cache_get_value_name_float(i,"posz",z);

        new label[160],color=COLOR_BLUE;
        if(!strcmp(type,"PD",true))
            format(label,sizeof(label),"[PD MDC - %s]\n/pmdc",faction);
        else
        {
            color=COLOR_PINK;
            format(label,sizeof(label),"[MD MDC - %s]\n/emdc",faction);
        }
        new slot=FactionMDCLabelCount++;
        FactionMDCLabels[slot]=CreateDynamic3DTextLabel(label,color,x,y,z+0.25,12.0,
            INVALID_PLAYER_ID,INVALID_VEHICLE_ID,0,world,interior,-1,15.0);
        FactionMDCPickups[slot]=CreateDynamicPickup(1239,23,x,y,z,world,interior,-1,15.0);
    }
    printf("[FACTION MDC] Loaded %d dynamic MDC points.",FactionMDCLabelCount);
    return 1;
}

stock FactionMDC_Open(playerid,type[])
{
    if(pData[playerid][pFaction]<1||!pData[playerid][pOnDuty])
        return ShowNotifError(playerid,"Kamu harus menjadi anggota faction dan sedang On Duty.",5000);
    SetPVarString(playerid,"MDC_TYPE",type);
    new query[512],Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT m.id FROM faction_mdc_points m JOIN factions f ON f.id=m.faction_id WHERE m.faction_id=%d AND f.type='%e' AND m.active=1 AND m.world=%d AND m.interior=%d AND POW(m.posx-(%f),2)+POW(m.posy-(%f),2)+POW(m.posz-(%f),2)<=12.25 ORDER BY m.id DESC LIMIT 1",
        pData[playerid][pFaction],type,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z);
    mysql_tquery(g_SQL,query,"FactionMDC_OnPoint","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionMDC_OnPoint(playerid,dbid);
public FactionMDC_OnPoint(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(mysql_errno(g_SQL)) return ShowNotifError(playerid,"Database MDC gagal dibaca. Periksa koneksi database.",5000);
    if(!cache_num_rows()) return ShowNotifError(playerid,"Kamu tidak berada di point MDC faction yang aktif. Periksa world, interior, dan jarak point.",5000);
    new type[8],list[256];
    GetPVarString(playerid,"MDC_TYPE",type,sizeof(type));
    if(!strcmp(type,"PD",true))
    {
        format(list,sizeof(list),"Vehicle Info\nBisnis Info\nHouse Info\nPhone Track\nRequest Backup\n911 Calls");
        ShowPlayerDialog(playerid,PMDC_MENU,DIALOG_STYLE_LIST,"MDC Menu",list,"Select","Cancel");
    }
    else
    {
        format(list,sizeof(list),"911 Calls");
        ShowPlayerDialog(playerid,EMDC_MENU,DIALOG_STYLE_LIST,"MDC Menu",list,"Select","Cancel");
    }
    return 1;
}

CMD:setmdc(playerid,params[])
{
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    new id,query[512],Float:x,Float:y,Float:z;
    if(sscanf(params,"d",id)) return Usage(playerid,"/setmdc [idfaction]");
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT INTO faction_mdc_points(faction_id,posx,posy,posz,world,interior,active) SELECT id,%f,%f,%f,%d,%d,1 FROM factions WHERE id=%d AND type IN ('PD','MD') AND is_active=1",
        x,y,z,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),id);
    mysql_tquery(g_SQL,query,"FactionMDC_OnEdit","dd",playerid,pData[playerid][pID]);
    return 1;
}
CMD:editmdc(playerid,params[])
{
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    new id,type[16],query[512],Float:x,Float:y,Float:z;
    if(sscanf(params,"ds[16]",id,type)) return Usage(playerid,"/editmdc [idmdc] location");
    if(strcmp(type,"location",true)) return Usage(playerid,"/editmdc [idmdc] location");
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "UPDATE faction_mdc_points SET posx=%f,posy=%f,posz=%f,world=%d,interior=%d WHERE id=%d AND active=1",
        x,y,z,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),id);
    mysql_tquery(g_SQL,query,"FactionMDC_OnEdit","dd",playerid,pData[playerid][pID]);
    return 1;
}
CMD:deletemdc(playerid,params[])
{
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    new id,query[256];
    if(sscanf(params,"d",id)) return Usage(playerid,"/deletemdc [idmdc]");
    mysql_format(g_SQL,query,sizeof(query),"UPDATE faction_mdc_points SET active=0 WHERE id=%d AND active=1",id);
    mysql_tquery(g_SQL,query,"FactionMDC_OnEdit","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionMDC_OnEdit(playerid,dbid);
public FactionMDC_OnEdit(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(cache_affected_rows()>0)
    {
        FactionMDC_LoadPoints();
        Info(playerid,"Faction MDC point berhasil diperbarui.");
    }
    else Error(playerid,"MDC point tidak ditemukan atau faction bukan PD/MD.");
    return 1;
}

CMD:pmdc(playerid,params[])
{
    return FactionMDC_Open(playerid,"PD");
}
CMD:emdc(playerid,params[])
{
    return FactionMDC_Open(playerid,"MD");
}

ReturnMdcVehicleID(playerid, hslot)
{
	if(hslot < 1 || hslot > LIMIT_PER_PLAYER) return -1;

	new tmpcount;
	foreach(new i : PVehicles)
	{
		if(IsValidVehicle(pvData[i][cVeh]))
		{
			if(!strcmp(pvData[i][cPlate], pData[playerid][pTargetMDC]))
			{
				tmpcount++;
	       		if(tmpcount == hslot)
	       		{
	        		return i;
	  			}
	  		}
		}
	}
	return -1;
}

ReturnMdcBisnisID(playerid, hslot)
{
	if(hslot < 1 || hslot > LIMIT_PER_PLAYER) return -1;

	new tmpcount;
	for(new i = 0; i < MAX_BISNIS; i++)
	{
		if(Iter_Contains(Bisnis, i))
		{
			if(!strcmp(bData[i][bOwner], pData[playerid][pTargetMDC]))
			{
	     		tmpcount++;
	       		if(tmpcount == hslot)
	       		{
	        		return i;
	  			}
	  		}
		}
	}
	return -1;
}

ReturnMdcHouseID(playerid, hslot)
{
	if(hslot < 1 || hslot > LIMIT_PER_PLAYER) return -1;

	new tmpcount;
	for(new i = 0; i < MAX_HOUSES; i++)
	{
		if(Iter_Contains(Houses, i))
		{
			if(!strcmp(hData[i][hOwner], pData[playerid][pTargetMDC]))
			{
	     		tmpcount++;
	       		if(tmpcount == hslot)
	       		{
	        		return i;
	  			}
	  		}
		}
	}
	return -1;
}



new MDCPhoneTimer[MAX_PLAYERS], MDCPhoneProgress[MAX_PLAYERS];
new MDCPhoneTarget[MAX_PLAYERS], MDCPhoneTargetDb[MAX_PLAYERS], MDCPhoneNumber[MAX_PLAYERS];

stock FactionMDC_StartPhoneTrack(playerid,targetid,phone)
{
    new type[8];
    GetPVarString(playerid,"MDC_TYPE",type,sizeof(type));
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        !pData[playerid][pOnDuty]||strcmp(type,"PD",true)!=0)
        return Error(playerid,"Phone Track hanya dapat digunakan petugas PD yang sedang On Duty.");
    if(playerid==targetid||!IsPlayerConnected(targetid)||!pData[targetid][IsLoggedIn]||
        pData[targetid][pPhone]!=phone)
        return Error(playerid,"Nomor telepon tidak valid atau pemiliknya sudah offline.");
    if(pData[targetid][pUsePhone]==0)
        return Error(playerid,"Ponsel tersebut sedang tidak aktif.");
    if(IsPlayerInRangeOfPoint(targetid,20.0,2179.9531,-1009.7586,1021.6880))
        return Error(playerid,"Pelacakan tidak dapat dilakukan saat target berada di OOC Zone.");
    if(pData[playerid][pLoading])
        return Error(playerid,"Kamu sedang menjalankan aktivitas lain.");
    if(MDCPhoneTimer[playerid]) KillTimer(MDCPhoneTimer[playerid]);
    MDCPhoneProgress[playerid]=0;
    MDCPhoneTarget[playerid]=targetid;
    MDCPhoneTargetDb[playerid]=pData[targetid][pID];
    MDCPhoneNumber[playerid]=phone;
    pData[playerid][pLoading]=true;
    MDCPhoneTimer[playerid]=SetTimerEx("MDC_PhoneTrackTick",1000,true,"ddd",
        playerid,pData[playerid][pID],pData[targetid][pID]);
    if(!MDCPhoneTimer[playerid])
    {
        pData[playerid][pLoading]=false;
        MDCPhoneTarget[playerid]=INVALID_PLAYER_ID;
        return Error(playerid,"Timer pelacakan gagal dimulai.");
    }
    Info(playerid,"Pelacakan nomor %d dimulai. Proses membutuhkan 20 detik.",phone);
    return 1;
}

stock FactionMDC_CancelPhoneTrack(playerid,bool:notify=false)
{
    if(MDCPhoneTimer[playerid])
    {
        KillTimer(MDCPhoneTimer[playerid]);
        MDCPhoneTimer[playerid]=0;
    }
    MDCPhoneProgress[playerid]=0;
    MDCPhoneTarget[playerid]=INVALID_PLAYER_ID;
    MDCPhoneTargetDb[playerid]=0;
    MDCPhoneNumber[playerid]=0;
    if(IsPlayerConnected(playerid)) pData[playerid][pLoading]=false;
    if(notify&&IsPlayerConnected(playerid))
        Error(playerid,"Pelacakan nomor telepon dibatalkan karena target tidak tersedia.");
    return 1;
}

forward MDC_PhoneTrackTick(playerid,playerdbid,targetdbid);
public MDC_PhoneTrackTick(playerid,playerdbid,targetdbid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid)
    {
        if(playerid>=0&&playerid<MAX_PLAYERS&&MDCPhoneTimer[playerid])
            KillTimer(MDCPhoneTimer[playerid]);
        MDCPhoneTimer[playerid]=0;
        MDCPhoneProgress[playerid]=0;
        MDCPhoneTarget[playerid]=INVALID_PLAYER_ID;
        return 1;
    }
    new type[8];
    GetPVarString(playerid,"MDC_TYPE",type,sizeof(type));
    if(!pData[playerid][pOnDuty]||strcmp(type,"PD",true)!=0)
    {
        FactionMDC_CancelPhoneTrack(playerid,true);
        return 1;
    }
    new targetid=MDCPhoneTarget[playerid];
    if(targetid==INVALID_PLAYER_ID||!IsPlayerConnected(targetid)||
        !pData[targetid][IsLoggedIn]||pData[targetid][pID]!=targetdbid||
        pData[targetid][pPhone]!=MDCPhoneNumber[playerid]||pData[targetid][pUsePhone]==0||
        IsPlayerInRangeOfPoint(targetid,20.0,2179.9531,-1009.7586,1021.6880))
    {
        FactionMDC_CancelPhoneTrack(playerid,true);
        return 1;
    }
    MDCPhoneProgress[playerid]++;
    if(MDCPhoneProgress[playerid]<20) return 1;
    if(MDCPhoneTimer[playerid]) KillTimer(MDCPhoneTimer[playerid]);
    MDCPhoneTimer[playerid]=0;
    MDCPhoneProgress[playerid]=0;
    pData[playerid][pLoading]=false;
    InfoTD_MSG(playerid,8000,"~g~SEARCHING DONE");
    return MDC_ShowPhoneInfo(playerid,targetid,MDCPhoneNumber[playerid]);
}

stock MDC_ShowPhoneInfo(playerid,targetid,number)
{
    if(!IsPlayerConnected(playerid)||!IsPlayerConnected(targetid)) return 0;
    new str[648],zone[MAX_ZONE_NAME],sext[16];
    new Float:x,Float:y,Float:z;
    GetPlayerPos(targetid,x,y,z);
    SetPlayerCheckpoint(playerid,x,y,z,5.0);
    pData[playerid][pSuspectTimer]=120;
    if(pData[targetid][pGender]==1) format(sext,sizeof(sext),"Male");
    else format(sext,sizeof(sext),"Female");
    GetPlayer3DZone(targetid,zone,sizeof(zone));
    format(str,sizeof(str),
        "{037bfc}Phone: {ffffff}%d\n{037bfc}Name: {ffffff}%s\n{037bfc}Gender: {ffffff}%s\n{037bfc}Birthday: {ffffff}%s\n\n{ffffff}Last Location: {037bfc}%s",
        number,ReturnName(targetid),sext,pData[targetid][pAge],zone);
    ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_MSGBOX,"Phone Track Result",str,"Close","");
    return 1;
}

hook OnPlayerDisconnect(playerid,reason)
{
    #pragma unused reason
    FactionMDC_CancelPhoneTrack(playerid,false);
    return 1;
}
