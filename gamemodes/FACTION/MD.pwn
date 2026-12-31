// MD Drug Table, import marijuana and locker medicine stock.
#define MD_DLG_RECIPES 31030
#define MD_DLG_EDIT 31031
#define MD_DLG_RECIPE_COST 31032
#define MD_DLG_LOCKER 31033
#define MD_DLG_TAKE 31034
#define MD_DLG_IMPORT 31035
#define MD_DLG_IMPORT_AMOUNT 31036
#define MD_DLG_SALVE_CONFIRM 31037
#define MD_DLG_CONFIG 31038
new MD_ConfigIds[MAX_PLAYERS][32],MD_ConfigCount[MAX_PLAYERS];
new MD_ConfigFaction[MAX_PLAYERS],MD_ConfigDbId[MAX_PLAYERS];
new Float:MD_PointX[MAX_PLAYERS],Float:MD_PointY[MAX_PLAYERS],Float:MD_PointZ[MAX_PLAYERS];
new MD_PointWorld[MAX_PLAYERS],MD_PointInterior[MAX_PLAYERS];

new MD_RecipeIndex[MAX_PLAYERS][3], MD_LockerIndex[MAX_PLAYERS][3];
new MD_RecipeCount[MAX_PLAYERS];
new MD_SelectedMedicine[MAX_PLAYERS];
new MD_ImportPrice[MAX_PLAYERS];

stock MD_MedicineName(index,name[],len)
{
    switch(index)
    {
        case 0: format(name,len,"Medicine");
        case 1: format(name,len,"Antidepressant");
        case 2: format(name,len,"Bandage");
        default: format(name,len,"Unknown");
    }
    return 1;
}
stock MD_MedicineModel(index)
{
    switch(index)
    {
        case 0,1: return 1575;
        case 2: return 11747;
    }
    return 1575;
}
stock MD_IsMember(playerid)
{
    return Faction_IsType(playerid,"MD");
}

CMD:setfdrugtable(playerid,params[])
{
    #pragma unused params
    return Error(playerid,"Pengaturan point dan resep sekarang hanya melalui /editfaction.");
}
CMD:deletefdrugtable(playerid,params[])
{
    #pragma unused params
    return Error(playerid,"Pengaturan point dan resep sekarang hanya melalui /editfaction.");
}
forward MD_OnPointCreated(playerid,dbid);
public MD_OnPointCreated(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(cache_affected_rows()) { Info(playerid,"MD Drug Table berhasil dibuat."); FactionCore_LoadPoints(); }
    else Error(playerid,"Faction MD tidak ditemukan atau Drug Table sudah ada.");
    return 1;
}
forward MD_OnPointDeleted(playerid,dbid);
public MD_OnPointDeleted(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(cache_affected_rows()) { Info(playerid,"MD Drug Table berhasil dihapus."); FactionCore_LoadPoints(); }
    else Error(playerid,"Drug Table tidak ditemukan.");
    return 1;
}
CMD:editfdrugtable(playerid,params[])
{
    #pragma unused params
    return Error(playerid,"Pengaturan point dan resep sekarang hanya melalui /editfaction.");
}
forward MD_OnEditAccess(playerid,playerdbid,factionid);
public MD_OnEditAccess(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||pData[playerid][pFaction]!=factionid) return 1;
    new allowed;
    if(!cache_num_rows()) return Error(playerid,"Permission locker belum tersedia.");
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed) return Error(playerid,"Rank kamu tidak memiliki permission locker.manage.");
    SetPVarInt(playerid,"MD_EDIT_FACTION",factionid);
    ShowPlayerDialog(playerid,MD_DLG_EDIT,DIALOG_STYLE_LIST,"Edit MD Drug Table",
        "Move Drug Table Location\nMedicine Recipe\nAntidepressant Recipe\nBandage Recipe",
        "Select","Close");
    return 1;
}

CMD:fdrugtable(playerid,params[])
{
    #pragma unused params
    if(!MD_IsMember(playerid)||!pData[playerid][pOnDuty])
        return Error(playerid,"Kamu harus menjadi petugas MD dan On Duty.");
    new query[512],Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    MD_ConfigFaction[playerid]=pData[playerid][pFaction];
    MD_ConfigDbId[playerid]=pData[playerid][pID];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,posx,posy,posz,world,interior FROM faction_points WHERE faction_id=%d AND point_type='drug_table' AND world=%d AND interior=%d AND POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2)<=64.0 LIMIT 1",
        pData[playerid][pFaction],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z);
    mysql_tquery(g_SQL,query,"MD_OnDrugPoint","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward MD_OnDrugPoint(playerid,dbid);
public MD_OnDrugPoint(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(!pData[playerid][pOnDuty]||!MD_IsMember(playerid)) return Error(playerid,"Status faction berubah. Buka kembali /fdrugtable.");
    if(mysql_errno(g_SQL)||!cache_num_rows()) return Error(playerid,"Kamu harus berada di MD Drug Table.");
    cache_get_value_name_float(0,"posx",MD_PointX[playerid]);
    cache_get_value_name_float(0,"posy",MD_PointY[playerid]);
    cache_get_value_name_float(0,"posz",MD_PointZ[playerid]);
    cache_get_value_name_int(0,"world",MD_PointWorld[playerid]);
    cache_get_value_name_int(0,"interior",MD_PointInterior[playerid]);
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT r.id,r.output_kind,r.output_key,r.output_quantity,COALESCE(s.quantity,0) AS stock,COALESCE(c.cooldown_until,0) AS cooldown_until,COALESCE(GROUP_CONCAT(CONCAT(i.item_key,' x',i.quantity,' (stock ',COALESCE(ing.quantity,0),')') ORDER BY i.item_key SEPARATOR ', '),'No ingredients') AS ingredients FROM faction_craft_recipes r LEFT JOIN faction_storage s ON s.faction_id=r.faction_id AND s.item_type=CASE r.output_kind WHEN 'ITEM' THEN r.storage_type WHEN 'WEAPON' THEN 'WEAPON' ELSE 'ARMOR' END AND s.item_key=CASE r.output_kind WHEN 'ITEM' THEN r.output_key WHEN 'WEAPON' THEN r.output_key ELSE 'ARMOR' END LEFT JOIN faction_crafting c ON c.faction_id=r.faction_id AND c.recipe_key=CONCAT('CFG',r.id) LEFT JOIN faction_craft_ingredients i ON i.recipe_id=r.id LEFT JOIN faction_storage ing ON ing.faction_id=r.faction_id AND ing.item_type=i.item_type AND ing.item_key=i.item_key WHERE r.faction_id=%d AND r.table_type='DRUG' AND r.enabled=1 GROUP BY r.id,r.output_kind,r.output_key,r.output_quantity,s.quantity,c.cooldown_until ORDER BY r.id LIMIT 32",
        pData[playerid][pFaction]);
    mysql_tquery(g_SQL,query,"MD_OnConfigRecipes","dd",playerid,dbid);
    return 1;
}
forward MD_OnConfigRecipes(playerid,dbid);
public MD_OnConfigRecipes(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid||!pData[playerid][pOnDuty]) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Database recipe Drug Table gagal dibaca.");
    MD_ConfigCount[playerid]=cache_num_rows();
    if(!MD_ConfigCount[playerid]) return Error(playerid,"Recipe Drug Table belum diatur melalui /editfaction.");
    new list[8192],line[768],kind[12],key[48],ingredients[512],output[96];
    format(list,sizeof(list),"OUTPUT\tSTOCK\tREQUIRED INGREDIENTS\tCOOLDOWN\n");
    for(new i;i<MD_ConfigCount[playerid]&&i<32;i++)
    {
        new qty,stockCount,cooldown,itemid;
        cache_get_value_name_int(i,"id",MD_ConfigIds[playerid][i]);
        cache_get_value_name(i,"output_kind",kind,sizeof(kind));
        cache_get_value_name(i,"output_key",key,sizeof(key));
        cache_get_value_name(i,"ingredients",ingredients,sizeof(ingredients));
        cache_get_value_name_int(i,"output_quantity",qty);
        cache_get_value_name_int(i,"stock",stockCount);
        cache_get_value_name_int(i,"cooldown_until",cooldown);
        if(!strcmp(kind,"ITEM",true))
        {
            itemid=Inventory_GetRegistryIndex(key);
            if(itemid>=0) format(output,sizeof(output),"%s (ID %d) x%d",key,itemid,qty);
            else format(output,sizeof(output),"%s x%d",key,qty);
        }
        else format(output,sizeof(output),"%s %s x%d",kind,key,qty);
        if(cooldown>gettime())
            format(line,sizeof(line),"%s\t%d\t%s\t%d min\n",
                output,stockCount,ingredients,(cooldown-gettime()+59)/60);
        else
            format(line,sizeof(line),"%s\t%d\t%s\tReady\n",
                output,stockCount,ingredients);
        strcat(list,line,sizeof(list));
    }
    return ShowPlayerDialog(playerid,MD_DLG_CONFIG,DIALOG_STYLE_TABLIST_HEADERS,"MD Drug Table",list,"Craft","Close");
}
stock MD_CraftConfigured(playerid,recipeid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        !MD_IsMember(playerid)||!pData[playerid][pOnDuty]||
        pData[playerid][pFaction]!=MD_ConfigFaction[playerid]||
        pData[playerid][pID]!=MD_ConfigDbId[playerid])
        return Error(playerid,"Sesi Drug Table tidak valid. Buka kembali /fdrugtable.");
    if(GetPlayerVirtualWorld(playerid)!=MD_PointWorld[playerid]||
        GetPlayerInterior(playerid)!=MD_PointInterior[playerid]||
        !IsPlayerInRangeOfPoint(playerid,8.0,MD_PointX[playerid],MD_PointY[playerid],MD_PointZ[playerid]))
        return Error(playerid,"Kamu harus tetap berada di MD Drug Table.");
    if(!FactionActivity_Start(playerid,"Creating Proccess","MD_CraftConfiguredAfter",recipeid))
        return Error(playerid,"Animasi proses Drug Table gagal dimulai. Coba kembali.");
    Info(playerid,"Proses pembuatan dimulai. Tunggu 10 detik.");
    return 1;
}
forward MD_CraftConfiguredAfter(playerid,recipeid);
public MD_CraftConfiguredAfter(playerid,recipeid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        !MD_IsMember(playerid)||!pData[playerid][pOnDuty]||
        pData[playerid][pFaction]!=MD_ConfigFaction[playerid]||
        pData[playerid][pID]!=MD_ConfigDbId[playerid])
        return Error(playerid,"Proses Drug Table dibatalkan karena status faction berubah.");
    if(GetPlayerVirtualWorld(playerid)!=MD_PointWorld[playerid]||
        GetPlayerInterior(playerid)!=MD_PointInterior[playerid]||
        !IsPlayerInRangeOfPoint(playerid,8.0,MD_PointX[playerid],MD_PointY[playerid],MD_PointZ[playerid]))
        return Error(playerid,"Proses Drug Table dibatalkan karena kamu meninggalkan lokasi.");
    new query[256],factionid=MD_ConfigFaction[playerid],dbid=MD_ConfigDbId[playerid];
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_CraftConfigured(%d,%d,%d)",
        factionid,recipeid,dbid);
    mysql_tquery(g_SQL,query,"MD_OnConfiguredCraft","dd",playerid,dbid);
    return 1;
}
forward MD_OnConfiguredCraft(playerid,dbid);
public MD_OnConfiguredCraft(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    new ok,reason,key[48],qty;
    if(cache_num_rows())
    {
        cache_get_value_name_int(0,"success",ok);
        cache_get_value_name_int(0,"reason",reason);
        cache_get_value_name(0,"output_key",key,sizeof(key));
        cache_get_value_name_int(0,"output_quantity",qty);
    }
    if(!ok)
    {
        if(reason==1) return Error(playerid,"Recipe masih cooldown.");
        if(reason==2) return Error(playerid,"Bahan Storage faction tidak mencukupi.");
        return Error(playerid,"Recipe tidak aktif atau tidak sesuai untuk MD.");
    }
    Info(playerid,"Output %s x%d berhasil dibuat dan otomatis masuk Faction Storage.",key,qty);
    FactionCore_Log(pData[playerid][pFaction],dbid,"DRUG_CRAFT",key);
    return 1;
}
stock MD_CraftMedicine(playerid,index)
{
    new key[32],query[256];
    if(index==0) format(key,sizeof(key),"MEDICINE");
    else if(index==1) format(key,sizeof(key),"ANTIDEPRESSANT");
    else format(key,sizeof(key),"BANDAGE");
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_CraftDrug(%d,'%e',%d)",pData[playerid][pFaction],key,pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"MD_OnCraftResult","ddd",playerid,pData[playerid][pID],index);
    return 1;
}
forward MD_OnCraftResult(playerid,dbid,index);
public MD_OnCraftResult(playerid,dbid,index)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    new ok,reason;
    if(cache_num_rows()){cache_get_value_name_int(0,"success",ok);cache_get_value_name_int(0,"reason",reason);}
    if(!ok)
    {
        if(reason==1) Error(playerid,"Obat ini sedang cooldown faction.");
        else if(reason==2) Error(playerid,"Stok Marijuana faction tidak mencukupi.");
        else Error(playerid,"Recipe obat belum diatur oleh High Rank MD.");
        return 1;
    }
    new name[32]; MD_MedicineName(index,name,sizeof(name));
    Info(playerid,"Batch %d %s berhasil dibuat dan masuk ke MD Locker.",5,name);
    FactionCore_Log(pData[playerid][pFaction],dbid,"DRUG_CRAFT",name);
    return 1;
}

stock MD_ShowLocker(playerid)
{
    if(!pData[playerid][pOnDuty]) return Error(playerid,"Kamu harus On Duty untuk mengambil obat MD.");
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT item_key,quantity FROM faction_storage WHERE faction_id=%d AND item_type='MEDICINE' AND quantity>0 ORDER BY item_key",
        pData[playerid][pFaction]);
    mysql_tquery(g_SQL,query,"MD_OnLockerStock","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward MD_OnLockerStock(playerid,dbid);
public MD_OnLockerStock(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    new rows=cache_num_rows(),list[1024],line[128],item[32];
    if(!rows) return Error(playerid,"Stok obat MD kosong.");
    MD_RecipeCount[playerid]=rows;
    format(list,sizeof(list),"Obat\tStock\n");
    for(new i;i<rows&&i<3;i++)
    {
        new stockCount,index;
        cache_get_value_name(i,"item_key",item,sizeof(item));
        cache_get_value_name_int(i,"quantity",stockCount);
        if(!strcmp(item,"Medicine",true)) index=0;
        else if(!strcmp(item,"Antidepressant",true)) index=1;
        else index=2;
        MD_LockerIndex[playerid][i]=index;
        format(line,sizeof(line),"%s\t%d\n",item,stockCount);
        strcat(list,line);
    }
    ShowPlayerDialog(playerid,MD_DLG_LOCKER,DIALOG_STYLE_TABLIST_HEADERS,"MD Locker - Legal Medicine",list,"Take","Close");
    return 1;
}
stock MD_TakeMedicine(playerid,index,amount)
{
    new item[32],query[256];
    if(amount<1) return Error(playerid,"Jumlah harus lebih dari 0.");
    MD_MedicineName(index,item,sizeof(item));
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_TakeMedicine(%d,'%e',%d,%d)",
        pData[playerid][pFaction],item,amount,pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"MD_OnMedicineTaken","dddd",playerid,pData[playerid][pID],index,amount);
    return 1;
}
forward MD_OnMedicineTaken(playerid,dbid,index,amount);
public MD_OnMedicineTaken(playerid,dbid,index,amount)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    new ok;
    if(cache_num_rows()) cache_get_value_name_int(0,"success",ok);
    if(!ok) return Error(playerid,"Stok obat MD tidak mencukupi.");
    new item[32];
    MD_MedicineName(index,item,sizeof(item));
    if(Inventory_Add(playerid,item,MD_MedicineModel(index),amount)==-1)
    {
        new query[256];
        mysql_format(g_SQL,query,sizeof(query),"CALL Faction_ReturnMedicine(%d,'%e',%d)",pData[playerid][pFaction],item,amount);
        mysql_tquery(g_SQL,query);
        return Error(playerid,"Inventory penuh. Stok obat dikembalikan ke locker.");
    }
    Info(playerid,"%d %s berhasil diambil dari MD Locker.",amount,item);
    return 1;
}

CMD:setimportmj(playerid,params[])
{
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    new factionid,query[512],factionText[16],Float:x,Float:y,Float:z,Float:a;
    if(sscanf(params,"d",factionid)) return Usage(playerid,"/setimportmj [idfaction]");
    GetPlayerPos(playerid,x,y,z);GetPlayerFacingAngle(playerid,a);
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT INTO faction_points(faction_id,point_type,point_code,posx,posy,posz,posa,world,interior,created_at) SELECT id,'import_mj',0,%f,%f,%f,%f,%d,%d,NOW() FROM factions WHERE id=%d AND type='MD' AND is_active=1",
        x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),factionid);
    format(factionText,sizeof(factionText),"%d",factionid);
    strcat(query," AND NOT EXISTS(SELECT 1 FROM faction_points WHERE faction_id=");
    strcat(query,factionText);
    strcat(query," AND point_type='import_mj')");
    mysql_tquery(g_SQL,query,"MD_OnImportPointSet","dd",playerid,pData[playerid][pID]);
    return 1;
}
CMD:deleteimportmj(playerid,params[])
{
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    new id,query[256];
    if(sscanf(params,"d",id)) return Usage(playerid,"/deleteimportmj [idfaction]");
    mysql_format(g_SQL,query,sizeof(query),"DELETE FROM faction_points WHERE faction_id=%d AND point_type='import_mj'",id);
    mysql_tquery(g_SQL,query,"MD_OnImportPointSet","dd",playerid,pData[playerid][pID]);
    return 1;
}
CMD:editimportmj(playerid,params[])
{
    new id,type[16],value[32],query[512];
    if(sscanf(params,"ds[16]S()[32]",id,type,value)) return Usage(playerid,"/editimportmj [idfaction] [location/price] [value]");
    if(id!=pData[playerid][pFaction]||pData[playerid][pFactionRank]<5)
        return Error(playerid,"Kamu harus High Rank faction MD tersebut.");
    if(!strcmp(type,"location",true))
    {
        new Float:x,Float:y,Float:z,Float:a;
        GetPlayerPos(playerid,x,y,z);GetPlayerFacingAngle(playerid,a);
        mysql_format(g_SQL,query,sizeof(query),"UPDATE faction_points SET posx=%f,posy=%f,posz=%f,posa=%f,world=%d,interior=%d WHERE faction_id=%d AND point_type='import_mj'",
            x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),id);
        mysql_tquery(g_SQL,query);
        Info(playerid,"Lokasi Import Marijuana diperbarui.");
        return 1;
    }
    if(!strcmp(type,"price",true))
    {
        new price=strval(value);
        if(price<0) return Error(playerid,"Harga per 10 gram tidak boleh negatif.");
        mysql_format(g_SQL,query,sizeof(query),
            "INSERT INTO faction_services(faction_id,service_code,service_name,price,enabled) SELECT id,'import_marijuana','Import Marijuana',%d,1 FROM factions WHERE id=%d AND type='MD' ON DUPLICATE KEY UPDATE price=VALUES(price),enabled=1",price,id);
        mysql_tquery(g_SQL,query);
        Info(playerid,"Harga Import Marijuana per 10 gram diperbarui.");
        return 1;
    }
    return Usage(playerid,"/editimportmj [idfaction] [location/price] [value]");
}
forward MD_OnImportPointSet(playerid,dbid);
public MD_OnImportPointSet(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(cache_affected_rows()) Info(playerid,"Import Marijuana point berhasil diperbarui.");
    else Error(playerid,"Import Marijuana point tidak ditemukan atau sudah ada.");
    return 1;
}
CMD:importmj(playerid,params[])
{
    if(!MD_IsMember(playerid)||!pData[playerid][pOnDuty]) return Error(playerid,"Hanya petugas MD yang sedang On Duty.");
    new query[768],suffix[192],Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    format(query,sizeof(query),"SELECT s.price FROM faction_points p JOIN faction_services s ON s.faction_id=p.faction_id AND s.service_code='import_marijuana' ");
    format(suffix,sizeof(suffix),"WHERE p.faction_id=%d AND p.point_type='import_mj' AND p.world=%d AND p.interior=%d",
        pData[playerid][pFaction],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid));
    strcat(query,suffix);
    format(suffix,sizeof(suffix)," AND POW(p.posx-(%f),2)+POW(p.posy-(%f),2)+POW(p.posz-(%f),2)<=9 LIMIT 1",x,y,z);
    strcat(query,suffix);
    mysql_tquery(g_SQL,query,"MD_OnImportNear","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward MD_OnImportNear(playerid,dbid);
public MD_OnImportNear(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(!cache_num_rows()) return Error(playerid,"Import Marijuana point belum dibuat atau harga belum disetel.");
    cache_get_value_name_int(0,"price",MD_ImportPrice[playerid]);
    ShowPlayerDialog(playerid,MD_DLG_IMPORT,DIALOG_STYLE_INPUT,"Import Marijuana",
        "Masukkan jumlah Marijuana dalam gram (kelipatan 10).\nHarga dihitung per 10 gram dari saldo Bank faction MD.",
        "Import","Cancel");
    return 1;
}
forward MD_OnImportResult(playerid,dbid,grams,total);
public MD_OnImportResult(playerid,dbid,grams,total)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    new ok,reason;
    if(cache_num_rows()){cache_get_value_name_int(0,"success",ok);cache_get_value_name_int(0,"reason",reason);}
    if(!ok)
    {
        if(reason==1) Error(playerid,"Saldo bank faction MD tidak mencukupi.");
        else Error(playerid,"Import Marijuana gagal diproses.");
        return 1;
    }
    Info(playerid,"Faction MD berhasil mengimpor %d gram Marijuana. Total biaya: %s.",grams,FormatMoney(total));
    FactionCore_Log(pData[playerid][pFaction],dbid,"MARIJUANA_IMPORT","Import Marijuana");
    return 1;
}


// Public Salve: injured players must request an ambulance and wait at the configured point.
stock MD_SalveSetPoint(playerid,factionid)
{
    new query[512],Float:x,Float:y,Float:z,Float:a;
    GetPlayerPos(playerid,x,y,z);
    GetPlayerFacingAngle(playerid,a);
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT INTO faction_points(faction_id,point_type,point_code,posx,posy,posz,posa,world,interior,created_at) SELECT id,'salve',0,%f,%f,%f,%f,%d,%d,NOW() FROM factions f WHERE f.id=%d AND f.type='MD' AND f.is_active=1 AND NOT EXISTS(SELECT 1 FROM faction_points WHERE faction_id=f.id AND point_type='salve')",
        x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),factionid);
    mysql_tquery(g_SQL,query,"MD_OnSalvePointEdit","dd",playerid,pData[playerid][pID]);
    return 1;
}
CMD:setsalve(playerid,params[])
{
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    new factionid;
    if(sscanf(params,"d",factionid)) return Usage(playerid,"/setsalve [idfaction MD]");
    return MD_SalveSetPoint(playerid,factionid);
}
CMD:editsalve(playerid,params[])
{
    new factionid,action[16],query[512],value[32];
    if(sscanf(params,"ds[16]S()[32]",factionid,action,value))
        return Usage(playerid,"/editsalve [idfaction] [location/price]");
    if(factionid!=pData[playerid][pFaction]||pData[playerid][pFactionRank]<5)
        return Error(playerid,"Kamu harus High Rank pada faction MD tersebut.");
    if(!strcmp(action,"location",true))
    {
        new Float:x,Float:y,Float:z,Float:a;
        GetPlayerPos(playerid,x,y,z);
        GetPlayerFacingAngle(playerid,a);
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_points p JOIN factions f ON f.id=p.faction_id SET p.posx=%f,p.posy=%f,p.posz=%f,p.posa=%f,p.world=%d,p.interior=%d WHERE p.faction_id=%d AND p.point_type='salve' AND f.type='MD' AND f.is_active=1",
            x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),factionid);
        mysql_tquery(g_SQL,query,"MD_OnSalvePointEdit","dd",playerid,pData[playerid][pID]);
        return 1;
    }
    if(!strcmp(action,"price",true))
        return Error(playerid,"Harga semua layanan publik, termasuk Public Salve, hanya dapat diatur melalui GOV Management Locker.");
    return Usage(playerid,"/editsalve [idfaction] [location/price]");
}
CMD:deletesalve(playerid,params[])
{
    if(pData[playerid][pAdmin]<5) return PermissionError(playerid);
    new factionid,query[256];
    if(sscanf(params,"d",factionid)) return Usage(playerid,"/deletesalve [idfaction]");
    mysql_format(g_SQL,query,sizeof(query),
        "DELETE p FROM faction_points p JOIN factions f ON f.id=p.faction_id WHERE p.faction_id=%d AND p.point_type='salve' AND f.type='MD'",
        factionid);
    mysql_tquery(g_SQL,query,"MD_OnSalvePointEdit","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward MD_OnSalvePointEdit(playerid,dbid);
public MD_OnSalvePointEdit(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(cache_affected_rows()>0) Info(playerid,"Public Salve point berhasil diperbarui.");
    else Error(playerid,"Faction MD atau Salve point tidak ditemukan, atau point sudah ada.");
    return 1;
}

stock MD_CallAmbulance(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]) return 0;
    if(pData[playerid][pInjured]!=1||pData[playerid][pHospital]==1)
        return Error(playerid,"Kamu harus dalam kondisi injured untuk memanggil ambulance.");
    if(pData[playerid][pJail]>0||pData[playerid][pArrest]>0)
        return Error(playerid,"Kamu tidak dapat memanggil ambulance saat ditahan.");
    if(GetPVarInt(playerid,"MD_INJURY_START")<=0)
        SetPVarInt(playerid,"MD_INJURY_START",gettime());
    new query[1024],Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT (SELECT COUNT(*) FROM players pl JOIN factions fm ON fm.id=pl.faction WHERE fm.type='MD' AND fm.is_active=1 AND pl.duty=1) AS duty_count,p.faction_id,p.posx,p.posy,p.posz,p.posa,p.world,p.interior FROM faction_points p JOIN factions f ON f.id=p.faction_id WHERE p.point_type='salve' AND f.type='MD' AND f.is_active=1 ORDER BY POW(p.posx-(%f),2)+POW(p.posy-(%f),2)+POW(p.posz-(%f),2) LIMIT 1",
        x,y,z);
    mysql_tquery(g_SQL,query,"MD_OnCallAmbulance","dd",playerid,pData[playerid][pID]);
    return 1;
}
CMD:callambulance(playerid,params[])
{
    #pragma unused params
    return MD_CallAmbulance(playerid);
}
forward MD_OnCallAmbulance(playerid,dbid);
public MD_OnCallAmbulance(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(pData[playerid][pInjured]!=1||pData[playerid][pHospital]==1)
        return Error(playerid,"Status injured berubah. Ambulance dibatalkan.");
    if(!cache_num_rows()) return Error(playerid,"Belum ada point Public Salve milik MD.");
    new dutyCount,factionid,world,interior,required,elapsed,injuryAt;
    new Float:x,Float:y,Float:z,Float:a;
    cache_get_value_name_int(0,"duty_count",dutyCount);
    cache_get_value_name_int(0,"faction_id",factionid);
    cache_get_value_name_float(0,"posx",x);
    cache_get_value_name_float(0,"posy",y);
    cache_get_value_name_float(0,"posz",z);
    cache_get_value_name_float(0,"posa",a);
    cache_get_value_name_int(0,"world",world);
    cache_get_value_name_int(0,"interior",interior);
    injuryAt=GetPVarInt(playerid,"MD_INJURY_START");
    if(injuryAt<=0)
    {
        injuryAt=gettime();
        SetPVarInt(playerid,"MD_INJURY_START",injuryAt);
    }
    required=(dutyCount>0)?600:30;
    elapsed=gettime()-injuryAt;
    if(elapsed<required)
    {
        if(dutyCount>0) return Error(playerid,"Petugas MD masih On Duty. Ambulance dapat dipanggil setelah 10 menit sejak injured.");
        return Error(playerid,"Kamu dapat memanggil ambulance setelah 30 detik sejak injured.");
    }
    SetPlayerInterior(playerid,interior);
    SetPlayerVirtualWorld(playerid,world);
    SetPlayerPos(playerid,x,y,z+0.5);
    SetPlayerFacingAngle(playerid,a);
    pData[playerid][pInt]=interior;
    pData[playerid][pWorld]=world;
    pData[playerid][pPosX]=x;
    pData[playerid][pPosY]=y;
    pData[playerid][pPosZ]=z+0.5;
    pData[playerid][pPosA]=a;
    SetPVarInt(playerid,"MD_SALVE_POINT_FACTION",factionid);
    SetPVarInt(playerid,"MD_SALVE_ARRIVED",gettime());
    SetPVarFloat(playerid,"MD_SALVE_X",x);
    SetPVarFloat(playerid,"MD_SALVE_Y",y);
    SetPVarFloat(playerid,"MD_SALVE_Z",z+0.5);
    SetPVarInt(playerid,"MD_SALVE_WORLD",world);
    SetPVarInt(playerid,"MD_SALVE_INTERIOR",interior);
    TogglePlayerControllable(playerid,0);
    UpdatePlayerData(playerid);
    Info(playerid,"Ambulance telah mengantarkanmu ke Public Salve. Tunggu 5 menit di point sebelum memakai /publicsalve.");
    InfoTD_MSG(playerid,5000,"~y~PUBLIC SALVE - WAIT 5 MINUTES");
    return 1;
}

stock MD_PublicSalve(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]) return 0;
    if(pData[playerid][pInjured]!=1||pData[playerid][pHospital]==1)
        return Error(playerid,"Kamu belum dalam kondisi injured.");
    new arrived=GetPVarInt(playerid,"MD_SALVE_ARRIVED");
    if(arrived<=0) return Error(playerid,"Gunakan /callambulance terlebih dahulu.");
    if(gettime()-arrived<300)
        return Error(playerid,"Kamu harus menunggu 5 menit sejak tiba di Public Salve.");
    if(GetPlayerVirtualWorld(playerid)!=GetPVarInt(playerid,"MD_SALVE_WORLD")||
       GetPlayerInterior(playerid)!=GetPVarInt(playerid,"MD_SALVE_INTERIOR")||
       !IsPlayerInRangeOfPoint(playerid,3.5,GetPVarFloat(playerid,"MD_SALVE_X"),GetPVarFloat(playerid,"MD_SALVE_Y"),GetPVarFloat(playerid,"MD_SALVE_Z")))
        return Error(playerid,"Kamu harus tetap berada di point Public Salve.");
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT (SELECT COUNT(*) FROM players pl JOIN factions fm ON fm.id=pl.faction WHERE fm.type='MD' AND fm.is_active=1 AND pl.duty=1) AS duty_count,COALESCE((SELECT MAX(price) FROM faction_services WHERE faction_id=(SELECT MIN(id) FROM factions WHERE type='GOV' AND is_active=1) AND service_code='public_salve' AND enabled=1),-1) AS price");
    mysql_tquery(g_SQL,query,"MD_OnPublicSalveReady","dd",playerid,pData[playerid][pID]);
    return 1;
}
CMD:publicsalve(playerid,params[])
{
    #pragma unused params
    return MD_PublicSalve(playerid);
}
forward MD_OnPublicSalveReady(playerid,dbid);
public MD_OnPublicSalveReady(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(pData[playerid][pInjured]!=1||gettime()-GetPVarInt(playerid,"MD_SALVE_ARRIVED")<300)
        return Error(playerid,"Syarat Public Salve tidak lagi terpenuhi.");
    new dutyCount,price,message[192];
    if(!cache_num_rows()) return Error(playerid,"Data harga Public Salve tidak ditemukan.");
    cache_get_value_name_int(0,"duty_count",dutyCount);
    cache_get_value_name_int(0,"price",price);
    if(dutyCount>0) return Error(playerid,"Petugas MD sedang On Duty. Minta layanan langsung kepada petugas.");
    if(price<0) return Error(playerid,"Harga Public Salve belum diatur melalui GOV Management Locker.");
    format(message,sizeof(message),"Biaya Public Salve: %s\n\nLayanan akan menyembuhkan karaktermu dan mengakhiri status injured.",FormatMoney(price));
    ShowPlayerDialog(playerid,MD_DLG_SALVE_CONFIRM,DIALOG_STYLE_MSGBOX,"Public Salve",message,"Bayar","Batal");
    return 1;
}
stock MD_RefundSalvePayment(dbid,amount)
{
    if(dbid<=0||amount<=0) return 0;
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_RefundPublicService(%d,%d,%d,'public_salve')",dbid,dbid,amount);
    mysql_tquery(g_SQL,query);
    return 1;
}
stock MD_BeginPublicSalvePayment(playerid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pInjured]!=1) return 0;
    if(GetPVarInt(playerid,"MD_SALVE_PENDING")) return Error(playerid,"Pembayaran Public Salve sedang diproses.");
    if(GetPVarInt(playerid,"MD_SALVE_ARRIVED")<=0||gettime()-GetPVarInt(playerid,"MD_SALVE_ARRIVED")<300) return Error(playerid,"Waktu tunggu 5 menit belum selesai.");
    if(GetPlayerVirtualWorld(playerid)!=GetPVarInt(playerid,"MD_SALVE_WORLD")||
       GetPlayerInterior(playerid)!=GetPVarInt(playerid,"MD_SALVE_INTERIOR")||
       !IsPlayerInRangeOfPoint(playerid,3.5,GetPVarFloat(playerid,"MD_SALVE_X"),GetPVarFloat(playerid,"MD_SALVE_Y"),GetPVarFloat(playerid,"MD_SALVE_Z")))
        return Error(playerid,"Kamu harus tetap berada di point Public Salve.");
    SetPVarInt(playerid,"MD_SALVE_PENDING",1);
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_PayPublicService(%d,%d,'public_salve')",pData[playerid][pID],pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"MD_OnPublicSalvePaid","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward MD_OnPublicSalvePaid(playerid,dbid);
public MD_OnPublicSalvePaid(playerid,dbid)
{
    new success,reason,price,money;
    if(cache_num_rows())
    {
        cache_get_value_name_int(0,"success",success);
        cache_get_value_name_int(0,"reason",reason);
        cache_get_value_name_int(0,"price",price);
        cache_get_value_name_int(0,"money",money);
    }
    if(!success)
    {
        if(IsPlayerConnected(playerid)&&pData[playerid][pID]==dbid)
        {
            DeletePVar(playerid,"MD_SALVE_PENDING");
            if(reason==5) return Error(playerid,"Petugas MD sedang On Duty. Gunakan layanan petugas.");
            if(reason==4) return Error(playerid,"Uang cash tidak mencukupi.");
            if(reason==3) return Error(playerid,"Harga Public Salve belum diatur oleh GOV.");
            return Error(playerid,"Pembayaran Public Salve gagal.");
        }
        return 1;
    }
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid)
    {
        MD_RefundSalvePayment(dbid,price);
        return 1;
    }
    DeletePVar(playerid,"MD_SALVE_PENDING");
    if(pData[playerid][pInjured]!=1||GetPVarInt(playerid,"MD_SALVE_ARRIVED")<=0||
       gettime()-GetPVarInt(playerid,"MD_SALVE_ARRIVED")<300||
       GetPlayerVirtualWorld(playerid)!=GetPVarInt(playerid,"MD_SALVE_WORLD")||
       GetPlayerInterior(playerid)!=GetPVarInt(playerid,"MD_SALVE_INTERIOR")||
       !IsPlayerInRangeOfPoint(playerid,3.5,GetPVarFloat(playerid,"MD_SALVE_X"),GetPVarFloat(playerid,"MD_SALVE_Y"),GetPVarFloat(playerid,"MD_SALVE_Z")))
    {
        MD_RefundSalvePayment(dbid,price);
        return Error(playerid,"Syarat Public Salve berubah. Biaya sedang dikembalikan.");
    }
    new salveFaction=GetPVarInt(playerid,"MD_SALVE_POINT_FACTION");
    ResetPlayerMoneyEx(playerid);
    GivePlayerMoneyEx(playerid,money);
    pData[playerid][pInjured]=0;
    pData[playerid][pHospital]=0;
    pData[playerid][pHospitalTime]=0;
    pData[playerid][pHunger]=50;
    pData[playerid][pEnergy]=50;
    pData[playerid][pSpawned]=1;
    SetPlayerHealthEx(playerid,70.0);
    ClearAnimations(playerid);
    SetPlayerSpecialAction(playerid,SPECIAL_ACTION_NONE);
    TogglePlayerControllable(playerid,1);
    SetCameraBehindPlayer(playerid);
    SetPVarInt(playerid,"GiveUptime",-1);
    DeletePVar(playerid,"MD_INJURY_START");
    DeletePVar(playerid,"MD_SALVE_POINT_FACTION");
    DeletePVar(playerid,"MD_SALVE_ARRIVED");
    DeletePVar(playerid,"MD_SALVE_WORLD");
    DeletePVar(playerid,"MD_SALVE_INTERIOR");
    FactionCore_Log(salveFaction,dbid,"PUBLIC_SALVE","Public Salve completed");
    UpdatePlayerData(playerid);
    Info(playerid,"Public Salve berhasil. Biaya %s telah dibayarkan ke Government.",FormatMoney(price));
    return 1;
}


forward FactionMD_GiveServiceItem(playerid,action);
public FactionMD_GiveServiceItem(playerid,action)
{
    new item[32],model;
    switch(action)
    {
        case 7: { format(item,sizeof(item),"Medicine"); model=1575; }
        case 8: { format(item,sizeof(item),"Antidepressant"); model=1575; }
        case 9: { format(item,sizeof(item),"Bandage"); model=11747; }
        default: return 0;
    }
    return (Inventory_Add(playerid,item,model,1)!=-1);
}

forward MD_OnPointMoved(playerid,playerdbid);
public MD_OnPointMoved(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memindahkan Drug Table.");
    FactionCore_LoadPoints();
    Info(playerid,"Lokasi Drug Table berhasil diperbarui dan marker dimuat ulang.");
    return 1;
}
stock FactionMD_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==MD_DLG_CONFIG)
    {
        if(!response) return 1;
        if(listitem<0||listitem>=MD_ConfigCount[playerid]) return Error(playerid,"Recipe Drug Table tidak valid.");
        if(!MD_IsMember(playerid)||!pData[playerid][pOnDuty]) return Error(playerid,"Akses Drug Table memerlukan MD On Duty.");
        return MD_CraftConfigured(playerid,MD_ConfigIds[playerid][listitem]);
    }
    if(dialogid==MD_DLG_SALVE_CONFIRM)
    {
        if(!response) return 1;
        return MD_BeginPublicSalvePayment(playerid);
    }
    if(dialogid==MD_DLG_RECIPES)
    {
        if(!response) return 1;
        if(listitem<0||listitem>=MD_RecipeCount[playerid]||listitem>=3) return Error(playerid,"Pilihan obat tidak valid.");
        new index=MD_RecipeIndex[playerid][listitem];
        return MD_CraftMedicine(playerid,index);
    }
    if(dialogid==MD_DLG_EDIT)
    {
        if(!response) return 1;
        if(listitem==0)
        {
            new q[512],id=GetPVarInt(playerid,"MD_EDIT_FACTION"),Float:x,Float:y,Float:z,Float:a;
            GetPlayerPos(playerid,x,y,z);GetPlayerFacingAngle(playerid,a);
            mysql_format(g_SQL,q,sizeof(q),"UPDATE faction_points SET posx=%f,posy=%f,posz=%f,posa=%f,world=%d,interior=%d WHERE faction_id=%d AND point_type='drug_table'",
                x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),id);
            mysql_tquery(g_SQL,q,"MD_OnPointMoved","dd",playerid,pData[playerid][pID]);
        }
        else
        {
            MD_SelectedMedicine[playerid]=listitem-1;
            new name[32],message[128]; MD_MedicineName(MD_SelectedMedicine[playerid],name,sizeof(name));
            format(message,sizeof(message),"%s\nMasukkan Marijuana gram per batch (5 unit):",name);
            ShowPlayerDialog(playerid,MD_DLG_RECIPE_COST,DIALOG_STYLE_INPUT,"Edit Drug Recipe",message,"Save","Cancel");
        }
        return 1;
    }
    if(dialogid==MD_DLG_RECIPE_COST)
    {
        if(!response) return 1;
        new grams=strval(inputtext),query[512],key[32],name[32];
        if(grams<1||grams>100000) return Error(playerid,"Kebutuhan Marijuana harus 1-100000 gram per batch.");
        MD_MedicineName(MD_SelectedMedicine[playerid],name,sizeof(name));
        if(MD_SelectedMedicine[playerid]==0) format(key,sizeof(key),"MEDICINE");
        else if(MD_SelectedMedicine[playerid]==1) format(key,sizeof(key),"ANTIDEPRESSANT");
        else format(key,sizeof(key),"BANDAGE");
        mysql_format(g_SQL,query,sizeof(query),
            "INSERT INTO faction_recipes(faction_id,recipe_key,output_item,marijuana_cost,batch_size,cooldown_seconds) SELECT %d,'%e','%e',%d,5,1 FROM factions WHERE id=%d",
            GetPVarInt(playerid,"MD_EDIT_FACTION"),key,name,grams,GetPVarInt(playerid,"MD_EDIT_FACTION"));
        strcat(query," AND type='MD' ON DUPLICATE KEY UPDATE marijuana_cost=VALUES(marijuana_cost),batch_size=5");
        mysql_tquery(g_SQL,query);
        Info(playerid,"Kebutuhan Marijuana per batch disimpan.");
        return 1;
    }
    if(dialogid==MD_DLG_LOCKER)
    {
        if(!response) return 1;
        if(listitem<0||listitem>=MD_RecipeCount[playerid]||listitem>=3) return Error(playerid,"Obat tidak valid.");
        MD_SelectedMedicine[playerid]=MD_LockerIndex[playerid][listitem];
        ShowPlayerDialog(playerid,MD_DLG_TAKE,DIALOG_STYLE_INPUT,"Ambil Legal Medicine","Masukkan jumlah yang ingin diambil:","Take","Cancel");
        return 1;
    }
    if(dialogid==MD_DLG_TAKE)
    {
        if(!response) return 1;
        return MD_TakeMedicine(playerid,MD_SelectedMedicine[playerid],strval(inputtext));
    }
    if(dialogid==MD_DLG_IMPORT)
    {
        if(!response) return 1;
        new grams=strval(inputtext);
        if(grams<10||grams%10) return Error(playerid,"Jumlah import harus kelipatan 10 gram.");
        new total=(grams/10)*MD_ImportPrice[playerid],query[256];
        if(MD_ImportPrice[playerid]<1) return Error(playerid,"Harga import belum disetel oleh High Rank MD.");
        mysql_format(g_SQL,query,sizeof(query),"CALL Faction_ImportMarijuana(%d,%d,%d,%d)",
            pData[playerid][pFaction],grams,total,pData[playerid][pID]);
        mysql_tquery(g_SQL,query,"MD_OnImportResult","dddd",playerid,pData[playerid][pID],grams,total);
        return 1;
    }
    #pragma unused inputtext
    return 0;
}
