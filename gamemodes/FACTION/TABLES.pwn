// PD Gun Table, weapon/ammo inventory and shared armor stock.
#define FT_GUN_LIST 31050
#define FT_EDIT_MENU 31051
#define FT_RECIPE_LIST 31052
#define FT_RECIPE_COST 31053
#define FT_ARMOR_AMOUNT 31054
#define FT_MAX_GUNS 32
#define FT_MAX_CONFIG_RECIPES 32
#define FT_CONFIG_LIST 31055
#define FT_ARMOR_UNIT 80
new FT_ConfigIds[MAX_PLAYERS][FT_MAX_CONFIG_RECIPES],FT_ConfigCount[MAX_PLAYERS];
new FT_ConfigFaction[MAX_PLAYERS],FT_ConfigDbId[MAX_PLAYERS];
new FT_LockerFaction[MAX_PLAYERS],FT_LockerRank[MAX_PLAYERS],FT_LockerDbId[MAX_PLAYERS];
new Float:FT_PointX[MAX_PLAYERS],Float:FT_PointY[MAX_PLAYERS],Float:FT_PointZ[MAX_PLAYERS];
new FT_PointWorld[MAX_PLAYERS],FT_PointInterior[MAX_PLAYERS];
new FT_Weapons[MAX_PLAYERS][FT_MAX_GUNS], FT_WeaponCount[MAX_PLAYERS], FT_SelectedWeapon[MAX_PLAYERS];

stock FT_WeaponName(weaponid,name[],len)
{
    switch(weaponid)
    {
        case 3: format(name,len,"Nightstick");
        case 24: format(name,len,"Deagle");
        case 22: format(name,len,"Colt45");
        case 29: format(name,len,"MP5");
        case 31: format(name,len,"M4");
        case 34: format(name,len,"Sniper");
        default: format(name,len,"Weapon %d",weaponid);
    }
    return 1;
}

CMD:setfguntable(playerid,params[])
{
    #pragma unused params
    return Error(playerid,"Pengaturan point dan resep sekarang hanya melalui /editfaction.");
}
forward FT_OnPointSaved(playerid,dbid);
public FT_OnPointSaved(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(cache_affected_rows()) { Info(playerid,"PD Gun Table berhasil dibuat."); FactionCore_LoadPoints(); }
    else Error(playerid,"Faction PD tidak ditemukan atau Gun Table sudah ada.");
    return 1;
}
CMD:deletefguntable(playerid,params[])
{
    #pragma unused params
    return Error(playerid,"Pengaturan point dan resep sekarang hanya melalui /editfaction.");
}
forward FT_OnPointDeleted(playerid,dbid);
public FT_OnPointDeleted(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(cache_affected_rows()) { Info(playerid,"PD Gun Table berhasil dihapus."); FactionCore_LoadPoints(); }
    else Error(playerid,"Gun Table tidak ditemukan.");
    return 1;
}
stock FactionTable_AdminEdit(playerid,factionid)
{
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    if(factionid<1) return Error(playerid,"ID faction tidak valid.");
    new query[192];
    mysql_format(g_SQL,query,sizeof(query),"SELECT type FROM factions WHERE id=%d AND is_active=1 LIMIT 1",factionid);
    mysql_tquery(g_SQL,query,"FT_OnAdminEditAccess","ddd",playerid,pData[playerid][pID],factionid);
    return 1;
}
forward FT_OnAdminEditAccess(playerid,playerdbid,factionid);
public FT_OnAdminEditAccess(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||pData[playerid][pAdmin]<5) return 1;
    if(!cache_num_rows()) return Error(playerid,"Faction tidak ditemukan atau tidak aktif.");
    new type[12];
    cache_get_value_name(0,"type",type,sizeof(type));
    if(strcmp(type,"PD",true)) return Error(playerid,"Gun Table hanya dapat dikelola faction tipe PD.");
    SetPVarInt(playerid,"FT_EDIT_FACTION",factionid);
    return ShowPlayerDialog(playerid,FT_EDIT_MENU,DIALOG_STYLE_LIST,"Edit PD Gun Table",
        "Move Gun Table Location\nWeapon Recipe Cost\nArmor Stock Status","Select","Close");
}
CMD:editfguntable(playerid,params[])
{
    #pragma unused params
    return Error(playerid,"Pengaturan point dan resep sekarang hanya melalui /editfaction.");
}
forward FT_OnEditAccess(playerid,playerdbid,factionid);
public FT_OnEditAccess(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||pData[playerid][pFaction]!=factionid) return 1;
    new allowed;
    if(!cache_num_rows()) return Error(playerid,"Permission locker belum tersedia.");
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed) return Error(playerid,"Rank kamu tidak memiliki permission locker.manage.");
    SetPVarInt(playerid,"FT_EDIT_FACTION",factionid);
    ShowPlayerDialog(playerid,FT_EDIT_MENU,DIALOG_STYLE_LIST,"Edit PD Gun Table",
        "Move Gun Table Location\nWeapon Recipe Cost\nArmor Stock Status","Select","Close");
    return 1;
}

CMD:fguntable(playerid,params[])
{
    #pragma unused params
    if(!Faction_IsType(playerid,"PD")||!pData[playerid][pOnDuty])
        return Error(playerid,"Kamu harus menjadi anggota PD dan On Duty.");
    new query[512],Float:x,Float:y,Float:z,factionid=pData[playerid][pFaction];
    GetPlayerPos(playerid,x,y,z);
    FT_ConfigCount[playerid]=0;
    FT_ConfigFaction[playerid]=factionid;
    FT_ConfigDbId[playerid]=pData[playerid][pID];
    printf("[GUN TABLE] request player=%d dbid=%d faction=%d world=%d interior=%d pos=%.3f,%.3f,%.3f",
        playerid,pData[playerid][pID],factionid,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,posx,posy,posz,world,interior FROM faction_points WHERE faction_id=%d AND point_type='gun_table' AND world=%d AND interior=%d AND POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2)<=64.0 ORDER BY POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2) LIMIT 1",
        factionid,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z,x,y,z);
    mysql_tquery(g_SQL,query,"FT_OnGunPoint","ddd",playerid,pData[playerid][pID],factionid);
    return 1;
}
forward FT_OnGunPoint(playerid,dbid,factionid);
public FT_OnGunPoint(playerid,dbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid||
        pData[playerid][pFaction]!=factionid||FT_ConfigFaction[playerid]!=factionid||
        FT_ConfigDbId[playerid]!=dbid) return 1;
    if(!Faction_IsType(playerid,"PD")||!pData[playerid][pOnDuty])
        return Error(playerid,"Status PD atau On Duty berubah. Buka kembali /fguntable.");
    if(mysql_errno(g_SQL))
    {
        printf("[GUN TABLE] point query failed player=%d faction=%d errno=%d",playerid,factionid,mysql_errno(g_SQL));
        return Error(playerid,"Database Gun Table gagal dibaca. Hubungi admin dan periksa server log.");
    }
    if(!cache_num_rows())
    {
        printf("[GUN TABLE] point missing player=%d faction=%d world=%d interior=%d",
            playerid,factionid,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid));
        return Error(playerid,"Gun Table tidak ditemukan. Pastikan point faction dibuat pada world/interior ini dan kamu berada dalam radius 8 meter.");
    }
    cache_get_value_name_float(0,"posx",FT_PointX[playerid]);
    cache_get_value_name_float(0,"posy",FT_PointY[playerid]);
    cache_get_value_name_float(0,"posz",FT_PointZ[playerid]);
    cache_get_value_name_int(0,"world",FT_PointWorld[playerid]);
    cache_get_value_name_int(0,"interior",FT_PointInterior[playerid]);
    new query[2048];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT r.id,r.output_kind,r.storage_type,r.output_key,r.output_quantity,COALESCE(s.quantity,0) AS stock,COALESCE(c.cooldown_until,0) AS cooldown_until,COALESCE(GROUP_CONCAT(CONCAT(i.item_key,' x',i.quantity,' (stock ',COALESCE(ing.quantity,0),')') ORDER BY i.item_key SEPARATOR ', '),'No ingredients') AS ingredients FROM faction_craft_recipes r LEFT JOIN faction_storage s ON s.faction_id=r.faction_id AND s.item_type=CASE r.output_kind WHEN 'ITEM' THEN r.storage_type WHEN 'WEAPON' THEN 'WEAPON' ELSE 'ARMOR' END AND s.item_key=CASE r.output_kind WHEN 'ITEM' THEN r.output_key WHEN 'WEAPON' THEN r.output_key ELSE 'ARMOR' END LEFT JOIN faction_crafting c ON c.faction_id=r.faction_id AND c.recipe_key=CONCAT('CFG',r.id) LEFT JOIN faction_craft_ingredients i ON i.recipe_id=r.id LEFT JOIN faction_storage ing ON ing.faction_id=r.faction_id AND ing.item_type=i.item_type AND ing.item_key=i.item_key WHERE r.faction_id=%d AND r.table_type='GUN' AND r.enabled=1 GROUP BY r.id,r.output_kind,r.storage_type,r.output_key,r.output_quantity,s.quantity,c.cooldown_until ORDER BY r.id LIMIT %d",
        pData[playerid][pFaction],FT_MAX_CONFIG_RECIPES);
    if(!mysql_tquery(g_SQL,query,"FT_OnConfigList","ddd",playerid,dbid,factionid))
        return Error(playerid,"Query Gun Table gagal dimasukkan ke database.");
    return 1;
}
forward FT_OnConfigList(playerid,dbid,factionid);
public FT_OnConfigList(playerid,dbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid||
        pData[playerid][pFaction]!=factionid||FT_ConfigFaction[playerid]!=factionid||
        FT_ConfigDbId[playerid]!=dbid) return 1;
    if(!Faction_IsType(playerid,"PD")||!pData[playerid][pOnDuty])
        return Error(playerid,"Status PD atau On Duty berubah. Buka kembali /fguntable.");
    if(mysql_errno(g_SQL))
    {
        printf("[GUN TABLE] recipe query failed player=%d faction=%d errno=%d",playerid,factionid,mysql_errno(g_SQL));
        return Error(playerid,"Gagal membaca recipe Gun Table. Periksa migrasi crafting dan server log.");
    }
    FT_ConfigCount[playerid]=cache_num_rows();
    if(!FT_ConfigCount[playerid]) return Error(playerid,"Recipe Gun Table belum diatur melalui /editfaction.");
    new list[24576],line[768],kind[12],key[48],storage[32],ingredients[512],output[96];
    format(list,sizeof(list),"OUTPUT\tSTOCK\tMATERIALS REQUIRED\tCOOLDOWN\n");
    for(new i;i<FT_ConfigCount[playerid]&&i<FT_MAX_CONFIG_RECIPES;i++)
    {
        new id,qty,stockCount,cooldown,itemid;
        cache_get_value_name_int(i,"id",id);
        cache_get_value_name(i,"output_kind",kind,sizeof(kind));
        cache_get_value_name(i,"storage_type",storage,sizeof(storage));
        cache_get_value_name(i,"output_key",key,sizeof(key));
        cache_get_value_name(i,"ingredients",ingredients,sizeof(ingredients));
        cache_get_value_name_int(i,"output_quantity",qty);
        cache_get_value_name_int(i,"stock",stockCount);
        cache_get_value_name_int(i,"cooldown_until",cooldown);
        if(!strcmp(kind,"WEAPON",true))
        {
            new weaponName[32],weaponid=strval(key);
            FT_WeaponName(weaponid,weaponName,sizeof(weaponName));
            format(output,sizeof(output),"%s (ID %d) x%d",weaponName,weaponid,qty);
        }
        else if(!strcmp(kind,"ITEM",true))
        {
            itemid=Inventory_GetRegistryIndex(key);
            if(itemid>=0) format(output,sizeof(output),"%s (ID %d) x%d",key,itemid,qty);
            else format(output,sizeof(output),"%s x%d",key,qty);
        }
        else format(output,sizeof(output),"%s x%d",kind,qty);
        FT_ConfigIds[playerid][i]=id;
        if(cooldown>gettime())
            format(line,sizeof(line),"%s\t%d\t%s\t%d min\n",
                output,stockCount,ingredients,(cooldown-gettime()+59)/60);
        else
            format(line,sizeof(line),"%s\t%d\t%s\tReady\n",
                output,stockCount,ingredients);
        strcat(list,line,sizeof(list));
    }
    return ShowPlayerDialog(playerid,FT_CONFIG_LIST,DIALOG_STYLE_TABLIST_HEADERS,"Faction Gun Table",list,"Craft","Close");
}
stock FT_CraftConfigured(playerid,recipeid)
{
    if(!Faction_IsType(playerid,"PD")||!pData[playerid][pOnDuty]||
        pData[playerid][pFaction]!=FT_ConfigFaction[playerid]||
        pData[playerid][pID]!=FT_ConfigDbId[playerid])
        return Error(playerid,"Sesi Gun Table tidak valid. Buka kembali /fguntable.");
    if(GetPlayerVirtualWorld(playerid)!=FT_PointWorld[playerid]||GetPlayerInterior(playerid)!=FT_PointInterior[playerid]||
        !IsPlayerInRangeOfPoint(playerid,8.0,FT_PointX[playerid],FT_PointY[playerid],FT_PointZ[playerid]))
        return Error(playerid,"Kamu harus tetap berada di Gun Table faction.");
    if(!FactionActivity_Start(playerid,"Creating Proccess","FT_CraftConfiguredAfter",recipeid))
        return Error(playerid,"Animasi proses Gun Table gagal dimulai. Coba kembali.");
    Info(playerid,"Proses pembuatan dimulai. Tunggu 10 detik.");
    return 1;
}
forward FT_CraftConfiguredAfter(playerid,recipeid);
public FT_CraftConfiguredAfter(playerid,recipeid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        !Faction_IsType(playerid,"PD")||!pData[playerid][pOnDuty]||
        pData[playerid][pFaction]!=FT_ConfigFaction[playerid]||
        pData[playerid][pID]!=FT_ConfigDbId[playerid])
        return Error(playerid,"Proses Gun Table dibatalkan karena status faction berubah.");
    if(GetPlayerVirtualWorld(playerid)!=FT_PointWorld[playerid]||GetPlayerInterior(playerid)!=FT_PointInterior[playerid]||
        !IsPlayerInRangeOfPoint(playerid,8.0,FT_PointX[playerid],FT_PointY[playerid],FT_PointZ[playerid]))
        return Error(playerid,"Proses Gun Table dibatalkan karena kamu meninggalkan lokasi.");
    new query[256],factionid=FT_ConfigFaction[playerid],dbid=FT_ConfigDbId[playerid];
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_CraftConfigured(%d,%d,%d)",
        factionid,recipeid,dbid);
    mysql_tquery(g_SQL,query,"FT_OnConfiguredCraft","ddd",playerid,dbid,factionid);
    return 1;
}
forward FT_OnConfiguredCraft(playerid,dbid,factionid);
public FT_OnConfiguredCraft(playerid,dbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid||
        pData[playerid][pFaction]!=factionid) return 1;
    if(mysql_errno(g_SQL))
    {
        printf("[GUN TABLE] craft procedure failed player=%d faction=%d errno=%d",playerid,factionid,mysql_errno(g_SQL));
        return Error(playerid,"Transaksi Gun Table gagal diproses database. Periksa server log.");
    }
    new ok,reason,kind[12],key[48],qty;
    if(cache_num_rows())
    {
        cache_get_value_name_int(0,"success",ok);
        cache_get_value_name_int(0,"reason",reason);
        cache_get_value_name(0,"output_kind",kind,sizeof(kind));
        cache_get_value_name(0,"output_key",key,sizeof(key));
        cache_get_value_name_int(0,"output_quantity",qty);
    }
    if(!ok)
    {
        if(reason==1) return Error(playerid,"Recipe ini masih cooldown.");
        if(reason==2) return Error(playerid,"Bahan pada Storage faction tidak mencukupi.");
        return Error(playerid,"Recipe tidak aktif atau tidak sesuai dengan faction ini.");
    }
    Info(playerid,"Output %s x%d berhasil dibuat dan otomatis masuk Faction Storage.",key,qty);
    FactionCore_Log(pData[playerid][pFaction],dbid,"TABLE_CRAFT",key);
    return 1;
}

stock FT_CraftGun(playerid,weaponid)
{
    if(weaponid<1) return Info(playerid,"Armor diambil melalui PD Locker.");
    new query[256],key[12];
    format(key,sizeof(key),"%d",weaponid);
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_CraftGun(%d,'%e',%d)",
        pData[playerid][pFaction],key,pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"FT_OnGunCraft","ddd",playerid,pData[playerid][pID],weaponid);
    return 1;
}
forward FT_OnGunCraft(playerid,dbid,weaponid);
public FT_OnGunCraft(playerid,dbid,weaponid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    new ok,reason;
    if(cache_num_rows()){cache_get_value_name_int(0,"success",ok);cache_get_value_name_int(0,"reason",reason);}
    if(!ok)
    {
        if(reason==1) Error(playerid,"Jenis senjata masih cooldown faction.");
        else if(reason==2) Error(playerid,"Component atau Material faction tidak mencukupi.");
        else Error(playerid,"Recipe senjata belum tersedia.");
        return 1;
    }
    new name[24]; FT_WeaponName(weaponid,name,sizeof(name));
    Info(playerid,"%s berhasil dibuat dan masuk ke PD Locker.",name);
    FactionCore_Log(pData[playerid][pFaction],dbid,"GUN_CRAFT",name);
    return 1;
}

stock FT_ShowLockerWeapons(playerid)
{
    FT_LockerFaction[playerid]=pData[playerid][pFaction];
    FT_LockerRank[playerid]=pData[playerid][pFactionRank];
    FT_LockerDbId[playerid]=pData[playerid][pID];
    if(!Faction_IsType(playerid,"PD")||!pData[playerid][pOnDuty])
        return Error(playerid,"Kamu harus menjadi anggota PD dan On Duty.");
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT w.item_key,w.quantity,s.ammo_per_take AS ammo FROM faction_storage w JOIN faction_weapon_settings s ON s.faction_id=w.faction_id AND s.weapon_id=CAST(w.item_key AS UNSIGNED) AND s.enabled=1 WHERE w.faction_id=%d AND w.item_type='WEAPON' AND w.quantity>0 ORDER BY CAST(w.item_key AS UNSIGNED)",
        FT_LockerFaction[playerid]);
    mysql_tquery(g_SQL,query,"FT_OnLockerWeapons","dd",playerid,FT_LockerDbId[playerid]);
    return 1;
}
forward FT_OnLockerWeapons(playerid,dbid);
public FT_OnLockerWeapons(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid||
        FT_LockerDbId[playerid]!=dbid||pData[playerid][pFaction]!=FT_LockerFaction[playerid]||
        pData[playerid][pFactionRank]!=FT_LockerRank[playerid]||!pData[playerid][pOnDuty]) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat senjata faction.");
    FT_WeaponCount[playerid]=cache_num_rows();
    if(FT_WeaponCount[playerid]>FT_MAX_GUNS) FT_WeaponCount[playerid]=FT_MAX_GUNS;
    if(!FT_WeaponCount[playerid]) return Error(playerid,"Stok senjata faction kosong.");
    new list[1400],line[128],key[12],name[24];
    format(list,sizeof(list),"Senjata\tStock\tAmmo\n");
    for(new i;i<FT_WeaponCount[playerid]&&i<FT_MAX_GUNS;i++)
    {
        new id,stockCount,ammoCount;
        cache_get_value_name(i,"item_key",key,sizeof(key)); id=strval(key);
        cache_get_value_name_int(i,"quantity",stockCount); cache_get_value_name_int(i,"ammo",ammoCount);
        FT_Weapons[playerid][i]=id; FT_WeaponName(id,name,sizeof(name));
        format(line,sizeof(line),"%s\t%d\t%d\n",name,stockCount,ammoCount); strcat(list,line,sizeof(list));
    }
    ShowPlayerDialog(playerid,FT_GUN_LIST,DIALOG_STYLE_TABLIST_HEADERS,"PD Locker - Weapon",list,"Take","Close");
    SetPVarInt(playerid,"FT_TAKE_FROM_LOCKER",1);
    return 1;
}
stock FT_TakeWeapon(playerid,weaponid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=FT_LockerDbId[playerid]||
        pData[playerid][pFaction]!=FT_LockerFaction[playerid]||
        pData[playerid][pFactionRank]!=FT_LockerRank[playerid]||
        !Faction_IsType(playerid,"PD")||!pData[playerid][pOnDuty])
        return Error(playerid,"Sesi PD Locker berubah. Buka kembali /locker.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT Faction_HasPermission(%d,%d,'locker.weapon') AS allowed",
        FT_LockerFaction[playerid],FT_LockerRank[playerid]);
    mysql_tquery(g_SQL,query,"FT_OnWeaponPermission","dddd",
        playerid,FT_LockerDbId[playerid],FT_LockerFaction[playerid],weaponid);
    return 1;
}
forward FT_OnWeaponPermission(playerid,dbid,factionid,weaponid);
public FT_OnWeaponPermission(playerid,dbid,factionid,weaponid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid||
        pData[playerid][pFaction]!=factionid||pData[playerid][pFactionRank]!=FT_LockerRank[playerid]||
        !pData[playerid][pOnDuty]) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows()) return Error(playerid,"Gagal memvalidasi akses senjata faction.");
    new allowed;
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed) return Error(playerid,"Permission locker.weapon tidak tersedia.");
    new query[256],key[12];
    format(key,sizeof(key),"%d",weaponid);
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_TakeWeapon(%d,'%e',%d)",factionid,key,dbid);
    mysql_tquery(g_SQL,query,"FT_OnWeaponTaken","dddd",playerid,dbid,factionid,weaponid);
    return 1;
}
forward FT_OnWeaponTaken(playerid,dbid,factionid,weaponid);
public FT_OnWeaponTaken(playerid,dbid,factionid,weaponid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid||
        pData[playerid][pFaction]!=factionid||pData[playerid][pFactionRank]!=FT_LockerRank[playerid]||
        !pData[playerid][pOnDuty])
    {
        if(!mysql_errno(g_SQL))
        {
            new refund[192],key[12];
            format(key,sizeof(key),"%d",weaponid);
            mysql_format(g_SQL,refund,sizeof(refund),
                "UPDATE faction_storage SET quantity=quantity+1 WHERE faction_id=%d AND item_type='WEAPON' AND item_key='%e'",
                factionid,key);
            mysql_tquery(g_SQL,refund);
        }
        return 1;
    }
    if(mysql_errno(g_SQL)) return Error(playerid,"Pengambilan senjata gagal. Periksa MySQL log.");
    new ok,ammo;
    if(cache_num_rows()){cache_get_value_name_int(0,"success",ok);cache_get_value_name_int(0,"ammo",ammo);}
    if(!ok) return Error(playerid,"Stok senjata atau peluru faction tidak mencukupi.");
    GivePlayerWeaponEx(playerid,weaponid,ammo);
    new name[24]; FT_WeaponName(weaponid,name,sizeof(name));
    Info(playerid,"%s berhasil diambil dari locker.",name);
    FactionCore_Log(factionid,dbid,"WEAPON_TAKE",name);
    return 1;
}
stock FT_AskArmor(playerid)
{
    FT_LockerFaction[playerid]=pData[playerid][pFaction];
    FT_LockerRank[playerid]=pData[playerid][pFactionRank];
    FT_LockerDbId[playerid]=pData[playerid][pID];
    ShowPlayerDialog(playerid,FT_ARMOR_AMOUNT,DIALOG_STYLE_MSGBOX,"Faction Armor",
        "Ambil 1 unit armor faction?\n\n1 unit armor = 80 armor value.\nStorage akan berkurang 80 value dan kamu menerima 80 armor.",
        "Take","Cancel");
    return 1;
}
stock FT_TakeArmor(playerid,amount)
{
    if(amount!=FT_ARMOR_UNIT) return Error(playerid,"Pengambilan armor faction ditetapkan 80 value per unit.");
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=FT_LockerDbId[playerid]||
        pData[playerid][pFaction]!=FT_LockerFaction[playerid]||
        pData[playerid][pFactionRank]!=FT_LockerRank[playerid]||
        !Faction_IsType(playerid,"PD")||!pData[playerid][pOnDuty])
        return Error(playerid,"Sesi PD Locker berubah. Buka kembali /locker.");
    if(pData[playerid][pFactionArmor]) return Error(playerid,"Kamu masih membawa armor faction.");
    new Float:current; GetPlayerArmour(playerid,current);
    if(current>0.0) return Error(playerid,"Lepas armor lain terlebih dahulu.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT Faction_HasPermission(%d,%d,'locker.armor') AS allowed",
        FT_LockerFaction[playerid],FT_LockerRank[playerid]);
    mysql_tquery(g_SQL,query,"FT_OnArmorPermission","ddd",playerid,FT_LockerDbId[playerid],amount);
    return 1;
}
forward FT_OnArmorPermission(playerid,dbid,amount);
public FT_OnArmorPermission(playerid,dbid,amount)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid||
        pData[playerid][pFaction]!=FT_LockerFaction[playerid]||
        pData[playerid][pFactionRank]!=FT_LockerRank[playerid]||!pData[playerid][pOnDuty]) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows()) return Error(playerid,"Gagal memvalidasi akses armor faction.");
    new allowed;
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed) return Error(playerid,"Permission locker.armor tidak tersedia.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_TakeArmor(%d,%d,%d)",
        FT_LockerFaction[playerid],amount,dbid);
    mysql_tquery(g_SQL,query,"FT_OnArmorTaken","dddd",
        playerid,dbid,amount,FT_LockerFaction[playerid]);
    return 1;
}
forward FT_OnArmorTaken(playerid,dbid,amount,factionid);
public FT_OnArmorTaken(playerid,dbid,amount,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid||
        pData[playerid][pFaction]!=factionid||pData[playerid][pFactionRank]!=FT_LockerRank[playerid]||
        !pData[playerid][pOnDuty])
    {
        if(!mysql_errno(g_SQL))
        {
            new refund[192];
            mysql_format(g_SQL,refund,sizeof(refund),
                "UPDATE faction_storage SET quantity=quantity+%d WHERE faction_id=%d AND item_type='ARMOR' AND item_key='ARMOR'",
                amount,factionid);
            mysql_tquery(g_SQL,refund);
        }
        return 1;
    }
    if(mysql_errno(g_SQL)) return Error(playerid,"Pengambilan armor gagal. Periksa MySQL log.");
    new ok,stockCount;
    if(cache_num_rows()){cache_get_value_name_int(0,"success",ok);cache_get_value_name_int(0,"stock",stockCount);}
    if(!ok) return Error(playerid,"Stok armor faction tidak mencukupi.");
    pData[playerid][pFactionArmor]=1;
    pData[playerid][pFactionArmorIssued]=amount;
    SetPlayerArmourEx(playerid,float(amount));
    Info(playerid,"Armor faction %d berhasil diambil. Sisa stok: %d.",amount,stockCount);
    FactionCore_Log(factionid,dbid,"ARMOR_TAKE","Armor diambil dari locker");
    return 1;
}

stock FactionTable_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==FT_CONFIG_LIST)
    {
        if(!response) return 1;
        if(listitem<0||listitem>=FT_ConfigCount[playerid]) return Error(playerid,"Output Gun Table tidak valid.");
        if(!Faction_IsType(playerid,"PD")||!pData[playerid][pOnDuty]||
            pData[playerid][pFaction]!=FT_ConfigFaction[playerid]||
            pData[playerid][pID]!=FT_ConfigDbId[playerid])
            return Error(playerid,"Sesi Gun Table tidak valid. Buka kembali /fguntable.");
        return FT_CraftConfigured(playerid,FT_ConfigIds[playerid][listitem]);
    }
    if(dialogid==FT_GUN_LIST)
    {
        if(!response) { DeletePVar(playerid,"FT_TAKE_FROM_LOCKER"); return 1; }
        if(GetPVarInt(playerid,"FT_TAKE_FROM_LOCKER"))
        {
            DeletePVar(playerid,"FT_TAKE_FROM_LOCKER");
            if(listitem<0||listitem>=FT_WeaponCount[playerid]) return Error(playerid,"Pilihan senjata tidak valid.");
            return FT_TakeWeapon(playerid,FT_Weapons[playerid][listitem]);
        }
        if(listitem<0||listitem>FT_WeaponCount[playerid]) return Error(playerid,"Pilihan tidak valid.");
        if(listitem==FT_WeaponCount[playerid]) return FT_AskArmor(playerid);
        return FT_CraftGun(playerid,FT_Weapons[playerid][listitem]);
    }
    if(dialogid==FT_EDIT_MENU)
    {
        if(!response) { DeletePVar(playerid,"FT_EDIT_FACTION"); return 1; }
        if(listitem==0)
        {
            new query[512],id=GetPVarInt(playerid,"FT_EDIT_FACTION"),Float:x,Float:y,Float:z,Float:a;
            GetPlayerPos(playerid,x,y,z); GetPlayerFacingAngle(playerid,a);
            mysql_format(g_SQL,query,sizeof(query),"UPDATE faction_points SET posx=%f,posy=%f,posz=%f,posa=%f,world=%d,interior=%d WHERE faction_id=%d AND point_type='gun_table'",
                x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),id);
            mysql_tquery(g_SQL,query,"FT_OnPointMoved","dd",playerid,pData[playerid][pID]);
        }
        else if(listitem==1)
            ShowPlayerDialog(playerid,FT_RECIPE_LIST,DIALOG_STYLE_LIST,"Weapon Recipe Cost","Nightstick\nDeagle\nColt45\nMP5\nM4\nSniper","Edit","Close");
        else if(listitem==2)
        {
            new query[256];
            mysql_format(g_SQL,query,sizeof(query),"SELECT COALESCE(quantity,0) AS stock FROM faction_storage WHERE faction_id=%d AND item_type='ARMOR' AND item_key='ARMOR' LIMIT 1",
                GetPVarInt(playerid,"FT_EDIT_FACTION"));
            mysql_tquery(g_SQL,query,"FT_OnArmorStatus","d",playerid);
        }
        return 1;
    }
    if(dialogid==FT_RECIPE_LIST)
    {
        if(!response) return 1;
        if(listitem<0||listitem>5) return Error(playerid,"Senjata tidak valid.");
        FT_SelectedWeapon[playerid]=(listitem==0)?3:((listitem==1)?24:((listitem==2)?22:((listitem==3)?29:((listitem==4)?31:34))));
        new name[24],message[128]; FT_WeaponName(FT_SelectedWeapon[playerid],name,sizeof(name));
        format(message,sizeof(message),"%s\nMasukkan biaya Component dan Material, contoh: 5 10",name);
        ShowPlayerDialog(playerid,FT_RECIPE_COST,DIALOG_STYLE_INPUT,"Edit Weapon Recipe",message,"Save","Cancel");
        return 1;
    }
    if(dialogid==FT_RECIPE_COST)
    {
        if(!response) return 1;
        new component,material,query[512],key[12],factionid=GetPVarInt(playerid,"FT_EDIT_FACTION");
        if(sscanf(inputtext,"dd",component,material)||component<0||material<0)
            return Error(playerid,"Format salah. Contoh: 5 10");
        format(key,sizeof(key),"%d",FT_SelectedWeapon[playerid]);
        mysql_format(g_SQL,query,sizeof(query),
            "INSERT INTO faction_recipes(faction_id,recipe_key,output_item,component_cost,material_cost,batch_size,cooldown_seconds) SELECT %d,'%e','%e',%d,%d,1,3600 FROM factions WHERE id=%d AND type='PD' ON DUPLICATE KEY UPDATE component_cost=VALUES(component_cost),material_cost=VALUES(material_cost),cooldown_seconds=3600",
            factionid,key,key,component,material,factionid);
        mysql_tquery(g_SQL,query);
        Info(playerid,"Recipe disimpan. Cooldown satu jam berlaku untuk jenis senjata ini pada seluruh faction.");
        return 1;
    }
    if(dialogid==FT_ARMOR_AMOUNT)
    {
        if(!response) return 1;
        return FT_TakeArmor(playerid,FT_ARMOR_UNIT);
    }
    #pragma unused inputtext
    return 0;
}
forward FT_OnPointMoved(playerid,playerdbid);
public FT_OnPointMoved(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memindahkan Gun Table.");
    FactionCore_LoadPoints();
    Info(playerid,"Lokasi Gun Table berhasil diperbarui dan marker dimuat ulang.");
    return 1;
}
forward FT_OnArmorStatus(playerid);
public FT_OnArmorStatus(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    new stockCount,message[128];
    if(cache_num_rows()) cache_get_value_name_int(0,"stock",stockCount); else stockCount=0;
    format(message,sizeof(message),"Shared Armor Value: %d\nArmor akan diambil dari nilai Storage faction.",stockCount);
    ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_MSGBOX,"PD Armor Stock",message,"Close","");
    return 1;
}
