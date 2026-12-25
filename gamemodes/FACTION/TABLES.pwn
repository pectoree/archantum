// PD Gun Table, weapon/ammo inventory and shared armor stock.
#define FT_GUN_LIST 61600
#define FT_EDIT_MENU 61601
#define FT_RECIPE_LIST 61602
#define FT_RECIPE_COST 61603
#define FT_ARMOR_AMOUNT 61604
#define FT_MAX_GUNS 8
#define FT_MAX_CONFIG_RECIPES 32
#define FT_CONFIG_LIST 61605
new FT_ConfigIds[MAX_PLAYERS][FT_MAX_CONFIG_RECIPES],FT_ConfigCount[MAX_PLAYERS];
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
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    new factionid,query[512],Float:x,Float:y,Float:z,Float:a;
    if(sscanf(params,"d",factionid)) return Usage(playerid,"/setfguntable [idfaction]");
    GetPlayerPos(playerid,x,y,z); GetPlayerFacingAngle(playerid,a);
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT INTO faction_points(faction_id,point_type,point_code,posx,posy,posz,posa,world,interior,created_at) SELECT id,'gun_table',0,%f,%f,%f,%f,%d,%d,NOW() FROM factions f WHERE id=%d AND type='PD' AND is_active=1 AND NOT EXISTS(SELECT 1 FROM faction_points WHERE faction_id=%d AND point_type='gun_table')",
        x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),factionid,factionid);
    mysql_tquery(g_SQL,query,"FT_OnPointSaved","dd",playerid,pData[playerid][pID]);
    return 1;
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
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    new id,query[256];
    if(sscanf(params,"d",id)) return Usage(playerid,"/deletefguntable [idfaction]");
    mysql_format(g_SQL,query,sizeof(query),"DELETE FROM faction_points WHERE faction_id=%d AND point_type='gun_table'",id);
    mysql_tquery(g_SQL,query,"FT_OnPointDeleted","dd",playerid,pData[playerid][pID]);
    return 1;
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
    new id,query[256];
    if(sscanf(params,"d",id)) return Usage(playerid,"/editfguntable [idfaction]");
    if(pData[playerid][pAdmin]>=5) return FactionTable_AdminEdit(playerid,id);
    if(id!=pData[playerid][pFaction]||!Faction_IsType(playerid,"PD"))
        return Error(playerid,"Kamu harus anggota PD dari faction yang sama.");
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT allowed FROM faction_permissions WHERE faction_id=%d AND rank_level=%d AND permission_key='locker.manage' LIMIT 1",
        id,pData[playerid][pFactionRank]);
    mysql_tquery(g_SQL,query,"FT_OnEditAccess","ddd",playerid,pData[playerid][pID],id);
    return 1;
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
    if(!Faction_IsType(playerid,"PD")||!pData[playerid][pOnDuty])
        return Error(playerid,"Kamu harus menjadi anggota PD dan On Duty.");
    new query[512],Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,posx,posy,posz,world,interior FROM faction_points WHERE faction_id=%d AND point_type='gun_table' AND world=%d AND interior=%d AND POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2)<=64.0 ORDER BY POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2) LIMIT 1",
        pData[playerid][pFaction],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z,x,y,z);
    mysql_tquery(g_SQL,query,"FT_OnGunPoint","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FT_OnGunPoint(playerid,dbid);
public FT_OnGunPoint(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(!cache_num_rows()) return Error(playerid,"Kamu harus berada di Gun Table faction.");
    cache_get_value_name_float(0,"posx",FT_PointX[playerid]);
    cache_get_value_name_float(0,"posy",FT_PointY[playerid]);
    cache_get_value_name_float(0,"posz",FT_PointZ[playerid]);
    cache_get_value_name_int(0,"world",FT_PointWorld[playerid]);
    cache_get_value_name_int(0,"interior",FT_PointInterior[playerid]);
    new query[1024];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT r.id,r.output_kind,r.storage_type,r.output_key,r.output_quantity,COALESCE(s.quantity,0) AS stock,COALESCE(c.cooldown_until,0) AS cooldown_until FROM faction_craft_recipes r LEFT JOIN faction_storage s ON s.faction_id=r.faction_id AND s.item_type=CASE r.output_kind WHEN 'ITEM' THEN r.storage_type WHEN 'WEAPON' THEN 'WEAPON' ELSE 'ARMOR' END AND s.item_key=CASE r.output_kind WHEN 'ITEM' THEN r.output_key WHEN 'WEAPON' THEN r.output_key ELSE 'ARMOR' END LEFT JOIN faction_crafting c ON c.faction_id=r.faction_id AND c.recipe_key=CONCAT('CFG',r.id) WHERE r.faction_id=%d AND r.table_type='GUN' AND r.enabled=1 ORDER BY r.id LIMIT %d",
        pData[playerid][pFaction],FT_MAX_CONFIG_RECIPES);
    mysql_tquery(g_SQL,query,"FT_OnConfigList","dd",playerid,dbid);
    return 1;
}
forward FT_OnConfigList(playerid,dbid);
public FT_OnConfigList(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid||!pData[playerid][pOnDuty]) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Database recipe Gun Table gagal dibaca.");
    FT_ConfigCount[playerid]=cache_num_rows();
    if(!FT_ConfigCount[playerid]) return Error(playerid,"Recipe Gun Table belum diatur melalui /editfaction.");
    new list[3072],line[160],kind[12],key[48],storage[32];
    format(list,sizeof(list),"OUTPUT TYPE\\tITEM / WEAPON\\tSTOCK\\tCOOLDOWN\\n");
    for(new i;i<FT_ConfigCount[playerid]&&i<FT_MAX_CONFIG_RECIPES;i++)
    {
        new id,qty,stockCount,cooldown;
        cache_get_value_name_int(i,"id",id);
        cache_get_value_name(i,"output_kind",kind,sizeof(kind));
        cache_get_value_name(i,"storage_type",storage,sizeof(storage));
        cache_get_value_name(i,"output_key",key,sizeof(key));
        cache_get_value_name_int(i,"output_quantity",qty);
        cache_get_value_name_int(i,"stock",stockCount);
        cache_get_value_name_int(i,"cooldown_until",cooldown);
        FT_ConfigIds[playerid][i]=id;
        if(cooldown>gettime()) format(line,sizeof(line),"%s\\t%s\\t%d\\t%d min\\n",kind,key,stockCount,(cooldown-gettime()+59)/60);
        else format(line,sizeof(line),"%s\\t%s\\t%d\\tReady\\n",kind,key,stockCount);
        strcat(list,line,sizeof(list));
    }
    return ShowPlayerDialog(playerid,FT_CONFIG_LIST,DIALOG_STYLE_TABLIST_HEADERS,"Faction Gun Table",list,"Craft","Close");
}
stock FT_CraftConfigured(playerid,recipeid)
{
    if(GetPlayerVirtualWorld(playerid)!=FT_PointWorld[playerid]||GetPlayerInterior(playerid)!=FT_PointInterior[playerid]||
        !IsPlayerInRangeOfPoint(playerid,8.0,FT_PointX[playerid],FT_PointY[playerid],FT_PointZ[playerid]))
        return Error(playerid,"Kamu harus tetap berada di Gun Table faction.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_CraftConfigured(%d,%d,%d)",
        pData[playerid][pFaction],recipeid,pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"FT_OnConfiguredCraft","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FT_OnConfiguredCraft(playerid,dbid);
public FT_OnConfiguredCraft(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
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
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT w.item_key,w.quantity,COALESCE(a.quantity,0) AS ammo,s.ammo_per_take FROM faction_storage w JOIN faction_weapon_settings s ON s.faction_id=w.faction_id AND s.weapon_id=CAST(w.item_key AS UNSIGNED) AND s.enabled=1 LEFT JOIN faction_storage a ON a.faction_id=w.faction_id AND a.item_type='AMMO' AND a.item_key=w.item_key WHERE w.faction_id=%d AND w.item_type='WEAPON' AND w.quantity>0 ORDER BY CAST(w.item_key AS UNSIGNED)",
        pData[playerid][pFaction]);
    mysql_tquery(g_SQL,query,"FT_OnLockerWeapons","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FT_OnLockerWeapons(playerid,dbid);
public FT_OnLockerWeapons(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    FT_WeaponCount[playerid]=cache_num_rows();
    if(!FT_WeaponCount[playerid]) return Error(playerid,"Stok senjata faction kosong.");
    new list[1400],line[128],key[12],name[24];
    format(list,sizeof(list),"Senjata\tStock\tAmmo\n");
    for(new i;i<FT_WeaponCount[playerid]&&i<FT_MAX_GUNS;i++)
    {
        new id,stockCount,ammoCount;
        cache_get_value_name(i,"item_key",key,sizeof(key)); id=strval(key);
        cache_get_value_name_int(i,"quantity",stockCount); cache_get_value_name_int(i,"ammo",ammoCount);
        FT_Weapons[playerid][i]=id; FT_WeaponName(id,name,sizeof(name));
        format(line,sizeof(line),"%s\t%d\t%d\n",name,stockCount,ammoCount); strcat(list,line);
    }
    ShowPlayerDialog(playerid,FT_GUN_LIST,DIALOG_STYLE_TABLIST_HEADERS,"PD Locker - Weapon",list,"Take","Close");
    SetPVarInt(playerid,"FT_TAKE_FROM_LOCKER",1);
    return 1;
}
stock FT_TakeWeapon(playerid,weaponid)
{
    new query[256],key[12]; format(key,sizeof(key),"%d",weaponid);
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_TakeWeapon(%d,'%e',%d)",
        pData[playerid][pFaction],key,pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"FT_OnWeaponTaken","ddd",playerid,pData[playerid][pID],weaponid);
    return 1;
}
forward FT_OnWeaponTaken(playerid,dbid,weaponid);
public FT_OnWeaponTaken(playerid,dbid,weaponid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    new ok,ammo;
    if(cache_num_rows()){cache_get_value_name_int(0,"success",ok);cache_get_value_name_int(0,"ammo",ammo);}
    if(!ok) return Error(playerid,"Stok senjata atau peluru faction tidak mencukupi.");
    GivePlayerWeapon(playerid,weaponid,ammo);
    new name[24]; FT_WeaponName(weaponid,name,sizeof(name));
    Info(playerid,"%s berhasil diambil dari locker.",name);
    FactionCore_Log(pData[playerid][pFaction],dbid,"WEAPON_TAKE",name);
    return 1;
}
stock FT_AskArmor(playerid)
{
    ShowPlayerDialog(playerid,FT_ARMOR_AMOUNT,DIALOG_STYLE_INPUT,"Faction Armor",
        "Masukkan nilai armor yang ingin diambil (1-100).\nNilai akan langsung dikurangi dari stok armor Storage faction.",
        "Take","Cancel");
    return 1;
}
stock FT_TakeArmor(playerid,amount)
{
    if(amount<1||amount>100) return Error(playerid,"Nilai armor harus 1 sampai 100.");
    if(pData[playerid][pFactionArmor]) return Error(playerid,"Kamu masih membawa armor faction.");
    new Float:current; GetPlayerArmour(playerid,current);
    if(current>0.0) return Error(playerid,"Lepas armor lain terlebih dahulu.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_TakeArmor(%d,%d,%d)",pData[playerid][pFaction],amount,pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"FT_OnArmorTaken","ddd",playerid,pData[playerid][pID],amount);
    return 1;
}
forward FT_OnArmorTaken(playerid,dbid,amount);
public FT_OnArmorTaken(playerid,dbid,amount)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    new ok,stockCount;
    if(cache_num_rows()){cache_get_value_name_int(0,"success",ok);cache_get_value_name_int(0,"stock",stockCount);}
    if(!ok) return Error(playerid,"Stok armor faction tidak mencukupi.");
    pData[playerid][pFactionArmor]=1;
    pData[playerid][pFactionArmorIssued]=amount;
    SetPlayerArmourEx(playerid,float(amount));
    Info(playerid,"Armor faction %d berhasil diambil. Sisa stok: %d.",amount,stockCount);
    FactionCore_Log(pData[playerid][pFaction],dbid,"ARMOR_TAKE","Armor diambil dari locker");
    return 1;
}

stock FactionTable_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==FT_CONFIG_LIST)
    {
        if(!response) return 1;
        if(listitem<0||listitem>=FT_ConfigCount[playerid]) return Error(playerid,"Output Gun Table tidak valid.");
        if(!Faction_IsType(playerid,"PD")||!pData[playerid][pOnDuty]) return Error(playerid,"Akses Gun Table memerlukan PD On Duty.");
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
        return FT_TakeArmor(playerid,strval(inputtext));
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
