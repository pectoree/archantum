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
    if(!cache_num_rows()) return ShowNotifError(playerid,"Kamu tidak berada di point MDC faction.",5000);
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
    if(cache_affected_rows()>0) Info(playerid,"Faction MDC point berhasil diperbarui.");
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
	if(hslot < 1 && hslot > LIMIT_PER_PLAYER) return -1;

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
	if(hslot < 1 && hslot > LIMIT_PER_PLAYER) return -1;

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
	if(hslot < 1 && hslot > LIMIT_PER_PLAYER) return -1;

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


forward trackph(playerid, to_player);
public trackph(playerid, to_player)
{

	{
	   	if(pData[playerid][pActivityTime] >= 100)
	   	{
	    	InfoTD_MSG(playerid, 8000, "Searching done!");
			KillTimer(pData[playerid][pActivityTime]);
			pData[playerid][pLoading] = false;
			pData[playerid][pActivityTime] = 0;
			ShowPhone(playerid);
		}
 		else if(pData[playerid][pActivityTime] < 100)
		{
  			pData[playerid][pActivityTime] += 5;
 			PlayerPlaySound(playerid, 1053, 0.0, 0.0, 0.0);
	   	}
	}
	return 1;
}

forward ShowPhone(playerid);
public ShowPhone(playerid)
{
	new number;
	new str[648];
	new otherid;
	new zone[MAX_ZONE_NAME];
	new sext[40];
	new Float:sX, Float:sY, Float:sZ;
	GetPlayerPos(otherid, sX, sY, sZ);
	SetPlayerCheckpoint(playerid, sX, sY, sZ, 5.0);
	pData[playerid][pSuspectTimer] = 120;
	Info(playerid, "You Has Succesfull Track Ph Number %d", number);
	if(pData[otherid][pGender] == 1) { sext = "Male"; } else { sext = "Female"; }

	GetPlayer3DZone(otherid, zone, sizeof(zone));

	format(str, sizeof(str), "{037bfc}Name: {ffffff}%s\n{037bfc}Gender: {ffffff}%s\n{037bfc}Brithday Date: {ffffff}%s\n\n{ffffff}Last Location At {037bfc}%s", ReturnName(otherid), sext, pData[otherid][pAge], zone);
	ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_MSGBOX, "{ffffff}Phone Info", str, "Close","");
	return 1;
}