// Faction editor: generalized point, locker-category and storage catalog controls.
#define FE_POINT_TYPES 31000
#define FE_POINT_ACTIONS 31001
#define FE_POINT_LIST 31002
#define FE_LOCKER_CATEGORIES 31003
#define FE_STORAGE_MENU 31004
#define FE_STORAGE_ADD 31005
#define FE_STORAGE_ITEMS 31006
#define FE_TABLE_MENU 31007
#define FE_TABLE_ACTIONS 31008
#define FE_RECIPE_INPUT 31009
#define FE_RECIPE_LIST 31010
#define FE_RECIPE_ACTIONS 31011
#define FE_ING_INPUT 31012
#define FE_WEAPON_AMMO 31014
#define FE_WEAPON_LIST 31015
#define FE_ARMOR_STOCK 31016
#define FE_ARMOR_AMOUNT 31017
#define FE_MANAGE_TABLE_LIST 31200
#define FE_TABLE_ASSET_LIST 31201
#define FE_TABLE_ASSET_ACTION 31202
#define FE_ING_LIST 31203
#define FE_ING_ACTION 31204
#define FE_ING_EDIT 31205
#define FE_OUTPUT_EDIT 31206
#define FE_COOLDOWN_EDIT 31207
#define FE_WEAPON_PUBLIC_MENU 31208
#define FE_STOCK_LIST 31230
#define FE_STOCK_AMOUNT 31231
#define FE_MAX_WEAPON_PICK 32
new FE_WeaponConfigCount[MAX_PLAYERS];
new FE_WeaponConfigIds[MAX_PLAYERS][FE_MAX_WEAPON_PICK];
new FE_WeaponAmmo[MAX_PLAYERS][FE_MAX_WEAPON_PICK];
new FE_WeaponSelected[MAX_PLAYERS];
new const FE_WeaponIds[] = {3,22,23,24,25,26,27,28,29,30,31,32,33,34,16,17,18,35,36,37,38,39,40,41,42,43,44,45,46};

#define FE_MAX_RECIPES 32
new FE_TableType[MAX_PLAYERS][16];
new FE_RecipeIds[MAX_PLAYERS][FE_MAX_RECIPES];
new FE_RecipeCount[MAX_PLAYERS];
new FE_RecipeSelected[MAX_PLAYERS];
new FE_RecipeActive[MAX_PLAYERS][FE_MAX_RECIPES];
new FE_NewRecipeType[MAX_PLAYERS][12];
new FE_NewRecipeStorage[MAX_PLAYERS][32];
new FE_NewRecipeKey[MAX_PLAYERS][48];
new FE_NewRecipeModel[MAX_PLAYERS], FE_NewRecipeQty[MAX_PLAYERS], FE_NewRecipeAmmo[MAX_PLAYERS];
new FE_NewRecipeWeight[MAX_PLAYERS], FE_NewRecipeCooldown[MAX_PLAYERS];


#define FE_MAX_POINTS 32

new FE_Faction[MAX_PLAYERS];
new bool:FE_ReturnToEdit[MAX_PLAYERS];
new FE_PointType[MAX_PLAYERS][24];
new FE_Query[512];
new FE_PlayerDbId[MAX_PLAYERS];
new FE_PointAction[MAX_PLAYERS];
new FE_PointCount[MAX_PLAYERS];
new FE_PointIds[MAX_PLAYERS][FE_MAX_POINTS];
new FE_PointTypeCount[MAX_PLAYERS];
new FE_PointTypeIds[MAX_PLAYERS][9];
new FE_PointCodes[MAX_PLAYERS][FE_MAX_POINTS];
new FE_CategoryCount[MAX_PLAYERS];
new FE_CategoryKey[MAX_PLAYERS][4][16];
new FE_CategoryEnabled[MAX_PLAYERS][4];
new FE_StorageCount[MAX_PLAYERS];
new FE_StorageType[MAX_PLAYERS][40];
new FE_StorageKey[MAX_PLAYERS][48];
new FE_Permission[MAX_PLAYERS][48];
new FE_StorageMenuActions[MAX_PLAYERS][6],FE_StorageMenuCount[MAX_PLAYERS];
new FE_ArmorStock[MAX_PLAYERS];
new FE_ManageTableCount[MAX_PLAYERS],FE_ManageTableIds[MAX_PLAYERS][FE_MAX_RECIPES];
new FE_TableAssetCount[MAX_PLAYERS],FE_TableAssetIds[MAX_PLAYERS][FE_MAX_RECIPES];
new FE_IngredientCount[MAX_PLAYERS],FE_IngredientIds[MAX_PLAYERS][64],FE_IngredientKeys[MAX_PLAYERS][64][48],FE_IngredientQty[MAX_PLAYERS][64];
new FE_IngredientSelected[MAX_PLAYERS];
new FE_StockCount[MAX_PLAYERS],FE_StockSelected[MAX_PLAYERS];
new FE_StockType[MAX_PLAYERS][64][32],FE_StockKey[MAX_PLAYERS][64][48],FE_StockName[MAX_PLAYERS][64][48];
new FE_StockQuantity[MAX_PLAYERS][64];

stock FactionEditor_PointTypeName(index, type[], size)
{
    switch(index)
    {
        case 0: format(type,size,"public_service");
        case 1: format(type,size,"faction_service");
        case 2: format(type,size,"arrest");
        case 3: format(type,size,"drug_table");
        case 4: format(type,size,"gun_table");
        case 5: format(type,size,"food_table");
        case 6: format(type,size,"storage");
        case 7: format(type,size,"locker");
        case 8: format(type,size,"management");
        default: return 0;
    }
    return 1;
}
stock FactionEditor_PointLabel(index, label[], size)
{
    switch(index)
    {
        case 0: format(label,size,"Public Service");
        case 1: format(label,size,"Faction Service");
        case 2: format(label,size,"Arrest Point");
        case 3: format(label,size,"Drug Table");
        case 4: format(label,size,"Gun Table");
        case 5: format(label,size,"Food Table");
        case 6: format(label,size,"Storage Point");
        case 7: format(label,size,"Faction Locker");
        case 8: format(label,size,"Management Point");
        default: format(label,size,"Unknown");
    }
    return 1;
}
stock FactionEditor_SetPermission(playerid,const permission[])
{
    if(playerid<0||playerid>=MAX_PLAYERS||!IsPlayerConnected(playerid)||
        !pData[playerid][IsLoggedIn]||pData[playerid][pID]<1) return 0;
    format(FE_Permission[playerid],48,"%s",permission);
    FE_Faction[playerid]=pData[playerid][pFaction];
    FE_PlayerDbId[playerid]=pData[playerid][pID];
    return 1;
}
stock FE_Authorized(playerid,const permission[])
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pID]<1) return 0;
    if(pData[playerid][pAdmin]>=5)
        return FE_PlayerDbId[playerid]==pData[playerid][pID];
    if(pData[playerid][pID]!=FE_PlayerDbId[playerid]||
        FE_Faction[playerid]<1||pData[playerid][pFaction]!=FE_Faction[playerid]) return 0;
    return !strcmp(FE_Permission[playerid],permission,true);
}
stock FactionEditor_SetReturnToEdit(playerid,bool:enabled)
{
    if(playerid<0||playerid>=MAX_PLAYERS) return 0;
    FE_ReturnToEdit[playerid]=enabled;
    return 1;
}
stock FE_BackToConfig(playerid)
{
    if(FE_ReturnToEdit[playerid]&&pData[playerid][pAdmin]>=5&&FE_Faction[playerid]>0)
        return FactionCore_ShowEditMenu(playerid,FE_Faction[playerid]);
    return FactionCore_ShowConfigMenu(playerid);
}
stock FactionEditor_ShowPointTypes(playerid, factionid)
{
    if(pData[playerid][pAdmin]>=5)
    {
        FE_Faction[playerid]=factionid;
        FE_PlayerDbId[playerid]=pData[playerid][pID];
    }
    if(!FE_Authorized(playerid,"point.manage")) return PermissionError(playerid);
    if(factionid<1||pData[playerid][pID]<1) return Error(playerid,"Faction point tidak valid.");
    FE_Faction[playerid]=factionid;
    FE_PlayerDbId[playerid]=pData[playerid][pID];
    mysql_format(g_SQL,FE_Query,sizeof(FE_Query),
        "SELECT type FROM factions WHERE id=%d AND is_active=1 LIMIT 1",factionid);
    mysql_tquery(g_SQL,FE_Query,"FactionEditor_OnPointTypes","ddd",
        playerid,FE_PlayerDbId[playerid],factionid);
    return 1;
}
stock FE_AddPointType(playerid,index,list[],size)
{
    new label[48],line[64];
    FactionEditor_PointLabel(index,label,sizeof(label));
    FE_PointTypeIds[playerid][FE_PointTypeCount[playerid]++]=index;
    format(line,sizeof(line),"%s\n",label);
    strcat(list,line,size);
    return 1;
}
forward FactionEditor_OnPointTypes(playerid,playerdbid,factionid);
public FactionEditor_OnPointTypes(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_PlayerDbId[playerid]!=playerdbid||FE_Faction[playerid]!=factionid||
        !FE_Authorized(playerid,"point.manage")) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows())
        return Error(playerid,"Faction tidak aktif atau gagal memuat tipe faction.");
    new type[12],list[512];
    cache_get_value_name(0,"type",type,sizeof(type));
    FE_PointTypeCount[playerid]=0;

    FE_AddPointType(playerid,0,list,sizeof(list)); // Public Service
    FE_AddPointType(playerid,1,list,sizeof(list)); // Faction Service
    if(!strcmp(type,"PD",true))
    {
        FE_AddPointType(playerid,2,list,sizeof(list)); // Arrest
        FE_AddPointType(playerid,4,list,sizeof(list)); // Gun Table
    }
    else if(!strcmp(type,"MD",true))
        FE_AddPointType(playerid,3,list,sizeof(list)); // Drug Table
    else if(!strcmp(type,"RESTO",true)||!strcmp(type,"SACF",true))
        FE_AddPointType(playerid,5,list,sizeof(list)); // Food Table
    FE_AddPointType(playerid,6,list,sizeof(list)); // Storage
    FE_AddPointType(playerid,7,list,sizeof(list)); // Locker
    if(pData[playerid][pAdmin]>=5)
        FE_AddPointType(playerid,8,list,sizeof(list)); // Management Point is admin-only
    return ShowPlayerDialog(playerid,FE_POINT_TYPES,DIALOG_STYLE_LIST,
        "Faction Point Management",list,"Open","Back");
}

stock FactionEditor_ShowPointActions(playerid)
{
    new label[48],title[80],type[24];
    FactionEditor_PointLabel(GetPVarInt(playerid,"FE_POINT_INDEX"),label,sizeof(label));
    FactionEditor_PointTypeName(GetPVarInt(playerid,"FE_POINT_INDEX"),type,sizeof(type));
    format(title,sizeof(title),"%s - Point Management",label);
    format(FE_PointType[playerid],24,"%s",type);
    return ShowPlayerDialog(playerid,FE_POINT_ACTIONS,DIALOG_STYLE_LIST,title,
        "Set - Tambah point di posisi sekarang\nLocation - Pindahkan point\nDelete - Hapus point",
        "Pilih","Kembali");
}
stock FactionEditor_AddPoint(playerid)
{
    new query[768],type[24],factionid=FE_Faction[playerid],Float:x,Float:y,Float:z,Float:a;
    if(!FE_Authorized(playerid,"point.manage")) return PermissionError(playerid);
    format(type,sizeof(type),"%s",FE_PointType[playerid]);
    GetPlayerPos(playerid,x,y,z);
    GetPlayerFacingAngle(playerid,a);
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT INTO faction_points(faction_id,point_type,point_code,posx,posy,posz,posa,world,interior,created_at) SELECT f.id,'%e',(SELECT COALESCE(MAX(point_code),-1)+1 FROM faction_points WHERE faction_id=f.id AND point_type='%e'),%f,%f,%f,%f,%d,%d,NOW() FROM factions f WHERE f.id=%d AND f.is_active=1 AND (%d>=5 OR Faction_HasPermission(f.id,%d,'point.manage')=1)",
        type,type,x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),factionid,
        pData[playerid][pAdmin],pData[playerid][pFactionRank]);
    mysql_tquery(g_SQL,query,"FactionEditor_OnPointWrite","ddd",playerid,FE_PlayerDbId[playerid],factionid);
    return 1;
}
forward FactionEditor_OnPointWrite(playerid,playerdbid,factionid);
public FactionEditor_OnPointWrite(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_Faction[playerid]!=factionid||!FE_Authorized(playerid,"point.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal menyimpan faction point. Periksa MySQL log.");
    if(cache_affected_rows()<1) return Error(playerid,"Faction tidak aktif atau point gagal disimpan.");
    FactionCore_LoadPoints();
    FactionCore_Log(factionid,playerdbid,"POINT_ADD",FE_PointType[playerid]);
    Info(playerid,"Point %s berhasil ditambahkan.",FE_PointType[playerid]);
    return FactionEditor_ShowPointActions(playerid);
}
stock FactionEditor_LoadPoints(playerid, action)
{
    new query[384];
    if(!FE_Authorized(playerid,"point.manage")) return PermissionError(playerid);
    FE_PointAction[playerid]=action;
    FE_PointCount[playerid]=0;
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,point_code FROM faction_points WHERE faction_id=%d AND point_type='%e' ORDER BY point_code LIMIT %d",
        FE_Faction[playerid],FE_PointType[playerid],FE_MAX_POINTS);
    mysql_tquery(g_SQL,query,"FactionEditor_OnPointsLoaded","dd",playerid,FE_PlayerDbId[playerid]);
    return 1;
}
forward FactionEditor_OnPointsLoaded(playerid,playerdbid);
public FactionEditor_OnPointsLoaded(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_PlayerDbId[playerid]!=playerdbid||!FE_Authorized(playerid,"point.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat daftar faction point.");
    new rows=cache_num_rows(),list[2048],line[96],label[48];
    FE_PointCount[playerid]=0;
    FactionEditor_PointLabel(GetPVarInt(playerid,"FE_POINT_INDEX"),label,sizeof(label));
    format(list,sizeof(list),"POINT\tCODE\tDB ID\n");
    for(new i;i<rows&&i<FE_MAX_POINTS;i++)
    {
        new id,code;
        cache_get_value_name_int(i,"id",id);
        cache_get_value_name_int(i,"point_code",code);
        FE_PointIds[playerid][FE_PointCount[playerid]]=id;
        FE_PointCodes[playerid][FE_PointCount[playerid]]=code;
        FE_PointCount[playerid]++;
        format(line,sizeof(line),"%s %d\t%d\t%d\n",label,code+1,code,id);
        strcat(list,line,sizeof(list));
    }
    if(!FE_PointCount[playerid]) return Error(playerid,"Belum ada point pada kategori ini. Gunakan Set terlebih dahulu.");
    return ShowPlayerDialog(playerid,FE_POINT_LIST,DIALOG_STYLE_TABLIST_HEADERS,
        FE_PointAction[playerid]==1?"Pilih Point untuk Dipindah":"Pilih Point untuk Dihapus",
        list,"Pilih","Kembali");
}
forward FactionEditor_OnPointChanged(playerid,playerdbid,factionid,pointid,action);
public FactionEditor_OnPointChanged(playerid,playerdbid,factionid,pointid,action)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_Faction[playerid]!=factionid||!FE_Authorized(playerid,"point.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Perubahan point gagal. Periksa MySQL log.");
    if(cache_affected_rows()<1) return Error(playerid,"Point tidak berubah; mungkin sudah dihapus atau dipindahkan.");
    FactionCore_LoadPoints();
    FactionCore_Log(factionid,playerdbid,action==1?"POINT_MOVE":"POINT_DELETE",FE_PointType[playerid]);
    if(action==1) Info(playerid,"Lokasi point berhasil dipindahkan.");
    else Info(playerid,"Point berhasil dihapus.");
    return FactionEditor_ShowPointActions(playerid);
}
stock FactionEditor_ChangePoint(playerid, pointid)
{
    if(!FE_Authorized(playerid,"point.manage")) return PermissionError(playerid);
    new query[512],action=FE_PointAction[playerid],factionid=FE_Faction[playerid];
    if(action==1)
    {
        new Float:x,Float:y,Float:z,Float:a;
        GetPlayerPos(playerid,x,y,z);
        GetPlayerFacingAngle(playerid,a);
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_points SET posx=%f,posy=%f,posz=%f,posa=%f,world=%d,interior=%d WHERE id=%d AND faction_id=%d AND point_type='%e' AND (%d>=5 OR Faction_HasPermission(faction_id,%d,'point.manage')=1)",
            x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),pointid,factionid,FE_PointType[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
    }
    else
        mysql_format(g_SQL,query,sizeof(query),
            "DELETE FROM faction_points WHERE id=%d AND faction_id=%d AND point_type='%e' AND (%d>=5 OR Faction_HasPermission(faction_id,%d,'point.manage')=1)",
            pointid,factionid,FE_PointType[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
    mysql_tquery(g_SQL,query,"FactionEditor_OnPointChanged","ddddd",playerid,FE_PlayerDbId[playerid],factionid,pointid,action);
    return 1;
}
stock FE_ShowLockerCats(playerid, factionid)
{
    if(!FE_Authorized(playerid,"locker.category.manage")) return PermissionError(playerid);
    FE_Faction[playerid]=factionid;
    FE_PlayerDbId[playerid]=pData[playerid][pID];
    mysql_format(g_SQL,FE_Query,sizeof(FE_Query),
        "SELECT category_key,enabled FROM faction_locker_access WHERE faction_id=%d ORDER BY FIELD(category_key,'ITEMS','WEAPONS','ARMOR','MEDICAL')",
        factionid);
    mysql_tquery(g_SQL,FE_Query,"FE_OnLockerCats","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FE_OnLockerCats(playerid,playerdbid);
public FE_OnLockerCats(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_PlayerDbId[playerid]!=playerdbid||!FE_Authorized(playerid,"locker.category.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat kategori Locker.");
    new rows=cache_num_rows(),list[512],line[96],key[16];
    FE_CategoryCount[playerid]=0;
    format(list,sizeof(list),"CATEGORY\tSTATUS\n");
    for(new i;i<rows&&i<4;i++)
    {
        new enabled;
        cache_get_value_name(i,"category_key",key,sizeof(key));
        cache_get_value_name_int(i,"enabled",enabled);
        format(FE_CategoryKey[playerid][i],16,"%s",key);
        FE_CategoryEnabled[playerid][i]=enabled;
        format(line,sizeof(line),"%s\t%s\n",key,enabled?"v":"X");
        strcat(list,line,sizeof(list));
        FE_CategoryCount[playerid]++;
    }
    return ShowPlayerDialog(playerid,FE_LOCKER_CATEGORIES,DIALOG_STYLE_TABLIST_HEADERS,
        "Locker - Take Categories",list,"Toggle","Back");
}
stock FactionEditor_ShowStorageMenu(playerid,factionid)
{
    if(factionid<1||!IsPlayerConnected(playerid)||pData[playerid][pID]<1)
        return Error(playerid,"Faction Storage Settings tidak valid.");
    FE_Faction[playerid]=factionid;
    FE_PlayerDbId[playerid]=pData[playerid][pID];
    FE_StorageMenuCount[playerid]=0;
    new list[256];
    if(pData[playerid][pAdmin]>=5)
    {
        FE_StorageMenuActions[playerid][FE_StorageMenuCount[playerid]++]=0;
        strcat(list,"Add / Enable Item\n");
        FE_StorageMenuActions[playerid][FE_StorageMenuCount[playerid]++]=1;
        strcat(list,"View Configured Items\n");
        FE_StorageMenuActions[playerid][FE_StorageMenuCount[playerid]++]=4;
        strcat(list,"Locker Take Categories\n");
        FE_StorageMenuActions[playerid][FE_StorageMenuCount[playerid]++]=5;
        strcat(list,"Manage Storage Stock");
    }
    else if(!strcmp(FE_Permission[playerid],"storage.manage",true))
    {
        FE_StorageMenuActions[playerid][FE_StorageMenuCount[playerid]++]=0;
        strcat(list,"Add / Enable Item\n");
        FE_StorageMenuActions[playerid][FE_StorageMenuCount[playerid]++]=1;
        strcat(list,"View Configured Items");
    }
    else if(!strcmp(FE_Permission[playerid],"weapon.manage",true))
        return Error(playerid,"Konfigurasi weapon sekarang melalui /weaponmodels.");
    else if(!strcmp(FE_Permission[playerid],"locker.category.manage",true))
    {
        FE_StorageMenuActions[playerid][FE_StorageMenuCount[playerid]++]=4;
        strcat(list,"Locker Take Categories");
    }
    else return PermissionError(playerid);
    return ShowPlayerDialog(playerid,FE_STORAGE_MENU,DIALOG_STYLE_LIST,"Faction Storage Settings",list,"Select","Back");
}
CMD:weaponmodels(playerid,params[])
{
    new factionid=pData[playerid][pFaction];
    if(pData[playerid][pAdmin]>=5)
    {
        if(!isnull(params)&&sscanf(params,"d",factionid)) return Usage(playerid,"/weaponmodels [faction id]");
        if(factionid<1) return Usage(playerid,"/weaponmodels [faction id]");
        FE_Faction[playerid]=factionid;
        FE_PlayerDbId[playerid]=pData[playerid][pID];
    }
    else
    {
        if(factionid<1) return Error(playerid,"Kamu bukan anggota faction.");
        FactionEditor_SetPermission(playerid,"weapon.manage");
    }
    if(!FE_Authorized(playerid,"weapon.manage")) return PermissionError(playerid);
    return ShowPlayerDialog(playerid,FE_WEAPON_PUBLIC_MENU,DIALOG_STYLE_LIST,
        "Faction Weapon Models","Select Weapon Model\nManage Weapon List","Open","Close");
}
stock FE_LoadWeaponConfigs(playerid)
{
    if(!FE_Authorized(playerid,"weapon.manage")) return PermissionError(playerid);
    mysql_format(g_SQL,FE_Query,sizeof(FE_Query),
        "SELECT weapon_id,ammo_per_take,enabled FROM faction_weapon_settings WHERE faction_id=%d ORDER BY weapon_id LIMIT %d",
        FE_Faction[playerid],FE_MAX_WEAPON_PICK);
    mysql_tquery(g_SQL,FE_Query,"FE_OnWeaponConfigs","dd",playerid,FE_PlayerDbId[playerid]);
    return 1;
}
forward FE_OnWeaponConfigs(playerid,playerdbid);
public FE_OnWeaponConfigs(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_PlayerDbId[playerid]!=playerdbid||!FE_Authorized(playerid,"weapon.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat daftar senjata Storage.");
    new list[2048],line[96];
    FE_WeaponConfigCount[playerid]=cache_num_rows();
    format(list,sizeof(list),"WEAPON ID\tAMMO / TAKE\tSTATUS\n");
    for(new i;i<FE_WeaponConfigCount[playerid]&&i<FE_MAX_WEAPON_PICK;i++)
    {
        new enabled;
        cache_get_value_name_int(i,"weapon_id",FE_WeaponConfigIds[playerid][i]);
        cache_get_value_name_int(i,"ammo_per_take",FE_WeaponAmmo[playerid][i]);
        cache_get_value_name_int(i,"enabled",enabled);
        format(line,sizeof(line),"%d\t%d\t%s\n",FE_WeaponConfigIds[playerid][i],FE_WeaponAmmo[playerid][i],enabled?"ON":"OFF");
        strcat(list,line,sizeof(list));
    }
    if(!FE_WeaponConfigCount[playerid])
        return ShowPlayerDialog(playerid,FE_WEAPON_LIST,DIALOG_STYLE_MSGBOX,"Faction Storage - Weapon List",
            "Belum ada weapon yang dikonfigurasi. Pilih Weapon Models untuk menambahkan senjata dan ammo per take.",
            "Back","");
    return ShowPlayerDialog(playerid,FE_WEAPON_LIST,DIALOG_STYLE_TABLIST_HEADERS,
        "Faction Storage - Weapon List",list,"Toggle","Back");
}
stock FE_ShowWeaponSelector(playerid)
{
    if(!FE_Authorized(playerid,"weapon.manage"))
        return Error(playerid,"Permission weapon.manage diperlukan.");

    return FactionUI_Open(playerid,FUI_WEAPON,sizeof(FE_WeaponIds),
        "Faction Storage - Select Weapon","Choose a weapon to configure its ammo.");
}

forward FactionEditor_OnWeaponSelected(playerid, weaponid);
public FactionEditor_OnWeaponSelected(playerid, weaponid)
{
    if(!FE_Authorized(playerid,"weapon.manage"))
        return Error(playerid,"Sesi edit weapon configuration sudah tidak valid.");

    new bool:found=false;
    for(new i;i<sizeof(FE_WeaponIds);i++)
    {
        if(FE_WeaponIds[i]==weaponid)
        {
            found=true;
            break;
        }
    }
    if(!found) return Error(playerid,"Weapon yang dipilih tidak tersedia.");

    FE_WeaponSelected[playerid]=weaponid;
    return ShowPlayerDialog(playerid,FE_WEAPON_AMMO,DIALOG_STYLE_INPUT,
        "Weapon Ammo Settings","Masukkan ammo yang diberikan setiap mengambil 1 senjata (0-10000):","Save","Cancel");
}

stock FE_SaveWeaponConfig(playerid,ammo)
{
    if(FE_WeaponSelected[playerid]<1||ammo<0||ammo>10000) return Error(playerid,"Weapon atau ammo tidak valid.");
    new query[384];
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT INTO faction_weapon_settings(faction_id,weapon_id,ammo_per_take,enabled) SELECT %d,%d,%d,1 WHERE %d>=5 OR Faction_HasPermission(%d,%d,'weapon.manage')=1 ON DUPLICATE KEY UPDATE ammo_per_take=VALUES(ammo_per_take),enabled=1",
        FE_Faction[playerid],FE_WeaponSelected[playerid],ammo,pData[playerid][pAdmin],FE_Faction[playerid],pData[playerid][pFactionRank]);
    mysql_tquery(g_SQL,query,"FE_OnWeaponSaved","dd",playerid,FE_PlayerDbId[playerid]);
    return 1;
}
forward FE_OnWeaponSaved(playerid,playerdbid);
public FE_OnWeaponSaved(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_PlayerDbId[playerid]!=playerdbid||!FE_Authorized(playerid,"weapon.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Konfigurasi senjata gagal disimpan.");
    Info(playerid,"Senjata ID %d masuk daftar Storage dengan ammo per take diperbarui.",FE_WeaponSelected[playerid]);
    return FactionEditor_ShowStorageMenu(playerid,FE_Faction[playerid]);
}
stock FactionEditor_AddStorageItem(playerid)
{
    if(!FE_Authorized(playerid,"storage.manage")) return PermissionError(playerid);
    return ShowPlayerDialog(playerid,FE_STORAGE_ADD,DIALOG_STYLE_INPUT,"Add Storage Item",
        "Masukkan ID item atau nama persis dari /itemlist.\nContoh: 13 atau Medicine.\nItem akan ditambahkan sebagai item umum.",
        "Add","Cancel");
}
stock FactionEditor_LoadStorageItems(playerid)
{
    if(!FE_Authorized(playerid,"storage.manage")) return PermissionError(playerid);
    new query[384];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT item_type,item_key,enabled FROM faction_storage_catalog WHERE faction_id=%d ORDER BY item_type,item_key LIMIT 40",
        FE_Faction[playerid]);
    mysql_tquery(g_SQL,query,"FactionEditor_OnStorageItems","dd",playerid,FE_PlayerDbId[playerid]);
    return 1;
}
forward FactionEditor_OnStorageItems(playerid,playerdbid);
public FactionEditor_OnStorageItems(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_PlayerDbId[playerid]!=playerdbid||!FE_Authorized(playerid,"storage.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat katalog Storage.");
    new rows=cache_num_rows(),list[3000],line[128],type[40],key[48];
    FE_StorageCount[playerid]=0;
    format(list,sizeof(list),"TYPE\tITEM\tSTATUS\n");
    for(new i;i<rows&&i<40;i++)
    {
        new enabled;
        cache_get_value_name(i,"item_type",type,sizeof(type));
        cache_get_value_name(i,"item_key",key,sizeof(key));
        cache_get_value_name_int(i,"enabled",enabled);
        format(FE_StorageType[playerid][i],40,"%s",type);
        format(FE_StorageKey[playerid][i],48,"%s",key);
        format(line,sizeof(line),"%s\t%s\t%s\n",type,key,enabled?"ON":"OFF");
        strcat(list,line,sizeof(list));
        FE_StorageCount[playerid]++;
    }
    if(!rows)
        return ShowPlayerDialog(playerid,FE_STORAGE_ITEMS,DIALOG_STYLE_MSGBOX,"Faction Storage Catalog",
            "Katalog masih kosong. Item output dari Table akan ditambahkan otomatis saat berhasil dibuat. Kamu juga bisa menambahkan item secara manual melalui Add / Enable Item.",
            "Back","");
    return ShowPlayerDialog(playerid,FE_STORAGE_ITEMS,DIALOG_STYLE_TABLIST_HEADERS,
        "Faction Storage Catalog",list,"Toggle","Back");
}

stock FE_ShowArmorStock(playerid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pFaction]<1||
        !FE_Authorized(playerid,"armor.manage")) return PermissionError(playerid);
    FE_Faction[playerid]=pData[playerid][pFaction];
    FE_PlayerDbId[playerid]=pData[playerid][pID];
    mysql_format(g_SQL,FE_Query,sizeof(FE_Query),
        "SELECT COALESCE(MAX(quantity),0) AS quantity FROM faction_storage WHERE faction_id=%d AND item_type='ARMOR' AND item_key='ARMOR'",
        FE_Faction[playerid]);
    mysql_tquery(g_SQL,FE_Query,"FE_OnArmorStock","dd",playerid,FE_PlayerDbId[playerid]);
    return 1;
}
forward FE_OnArmorStock(playerid,playerdbid);
public FE_OnArmorStock(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_PlayerDbId[playerid]!=playerdbid||!FE_Authorized(playerid,"armor.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal membaca stok armor faction.");
    FE_ArmorStock[playerid]=0;
    if(cache_num_rows()) cache_get_value_name_int(0,"quantity",FE_ArmorStock[playerid]);
    new prompt[192];
    format(prompt,sizeof(prompt),
        "Stok armor saat ini: %d value (%d unit).\n1 unit = 80 armor value.\n\nMasukkan stok baru (kelipatan 80, 0 untuk kosongkan):",
        FE_ArmorStock[playerid],FE_ArmorStock[playerid]/80);
    return ShowPlayerDialog(playerid,FE_ARMOR_STOCK,DIALOG_STYLE_INPUT,
        "Faction Armor Stock",prompt,"Save","Cancel");
}
stock FE_SaveArmorStock(playerid,amount)
{
    if(!FE_Authorized(playerid,"armor.manage")) return PermissionError(playerid);
    if(amount<0||amount>800000||amount%80)
        return Error(playerid,"Stok harus kelipatan 80, antara 0 sampai 800000.");
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at) SELECT %d,'ARMOR','ARMOR',%d,0,NOW() WHERE %d>=5 OR Faction_HasPermission(%d,%d,'armor.manage')=1 ON DUPLICATE KEY UPDATE quantity=VALUES(quantity),updated_at=NOW()",
        FE_Faction[playerid],amount,pData[playerid][pAdmin],FE_Faction[playerid],pData[playerid][pFactionRank]);
    mysql_tquery(g_SQL,query,"FE_OnArmorSaved","dd",playerid,FE_PlayerDbId[playerid]);
    return 1;
}
forward FE_OnArmorSaved(playerid,playerdbid);
public FE_OnArmorSaved(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_PlayerDbId[playerid]!=playerdbid||!FE_Authorized(playerid,"armor.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Stok armor faction gagal diperbarui.");
    Info(playerid,"Stok armor faction berhasil diperbarui.");
    return FE_ShowArmorStock(playerid);
}

stock FE_ShowRecipeMenu(playerid,factionid)
{
    if(pData[playerid][pAdmin]>=5)
    {
        FE_Faction[playerid]=factionid;
        FE_PlayerDbId[playerid]=pData[playerid][pID];
    }
    if(!FE_Authorized(playerid,"table.manage")) return PermissionError(playerid);
    if(factionid<1||pData[playerid][pID]<1) return Error(playerid,"Faction recipe tidak valid.");
    FE_Faction[playerid]=factionid;
    FE_PlayerDbId[playerid]=pData[playerid][pID];
    FE_TableType[playerid][0]=EOS;
    mysql_format(g_SQL,FE_Query,sizeof(FE_Query),
        "SELECT type FROM factions WHERE id=%d AND is_active=1 LIMIT 1",factionid);
    mysql_tquery(g_SQL,FE_Query,"FE_OnRecipeFactionType","ddd",
        playerid,FE_PlayerDbId[playerid],factionid);
    return 1;
}
forward FE_OnRecipeFactionType(playerid,playerdbid,factionid);
public FE_OnRecipeFactionType(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_PlayerDbId[playerid]!=playerdbid||FE_Faction[playerid]!=factionid||
        !FE_Authorized(playerid,"table.manage")) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows())
        return Error(playerid,"Faction tidak aktif atau tipe faction gagal dibaca.");
    new type[12],label[32],title[64];
    cache_get_value_name(0,"type",type,sizeof(type));
    if(!strcmp(type,"PD",true))
    {
        format(FE_TableType[playerid],16,"GUN");
        format(label,sizeof(label),"Gun Table");
    }
    else if(!strcmp(type,"MD",true))
    {
        format(FE_TableType[playerid],16,"DRUG");
        format(label,sizeof(label),"Drug Table");
    }
    else if(!strcmp(type,"RESTO",true)||!strcmp(type,"SACF",true))
    {
        format(FE_TableType[playerid],16,"FOOD");
        format(label,sizeof(label),"Food Table");
    }
    else
        return Error(playerid,"Faction ini tidak memiliki Table crafting. Table hanya tersedia untuk PD, MD, dan RESTO.");
    format(title,sizeof(title),"Faction Table - %s",type);
    return ShowPlayerDialog(playerid,FE_TABLE_MENU,DIALOG_STYLE_LIST,title,
        label,"Select","Back");
}
stock FE_ShowTableActions(playerid)
{
    new title[64];
    format(title,sizeof(title),"%s Table - Recipe Settings",FE_TableType[playerid]);
    return ShowPlayerDialog(playerid,FE_TABLE_ACTIONS,DIALOG_STYLE_LIST,title,
        "Manage Recipes\nManage Table\nAdd Output","Select","Back");
}
stock FE_ShowRecipeInput(playerid)
{
    new prompt[256];
    if(!strcmp(FE_TableType[playerid],"GUN",true))
        format(prompt,sizeof(prompt),"Masukkan ID atau nama item dari /itemlist.\nContoh: 13 atau Medicine.\nUntuk senjata: WEAPON 24. Untuk armor: ARMOR.");
    else
        format(prompt,sizeof(prompt),"Masukkan ID atau nama item dari /itemlist.\nContoh: 13 atau Medicine.");
    return ShowPlayerDialog(playerid,FE_RECIPE_INPUT,DIALOG_STYLE_INPUT,
        "Add Table Output",prompt,"Add","Cancel");
}

stock FE_ParseRegistryItem(const input[],itemName[],itemSize,&modelid,&itemid,&quantity)
{
    new raw[96],suffix[16],split=-1,len=strlen(input);
    if(len<1||len>=sizeof(raw)) return 0;
    format(raw,sizeof(raw),"%s",input);
    quantity=1;
    for(new i=len-1;i>=0;i--)
    {
        if(input[i]==' ') { split=i; break; }
    }
    if(split>0&&split<len-1)
    {
        strmid(suffix,input,split+1,len);
        if(IsNumeric(suffix))
        {
            quantity=strval(suffix);
            if(quantity<1||quantity>100000) return 0;
            strmid(raw,input,0,split);
        }
    }
    return Inventory_ResolveRegistryItem(raw,itemName,itemSize,modelid,itemid);
}
stock FE_LoadRecipes(playerid)
{
    new query[1024];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT r.id,r.output_kind,r.storage_type,r.output_key,r.output_quantity,r.enabled,COALESCE(GROUP_CONCAT(CONCAT(i.item_key,' x',i.quantity) ORDER BY i.item_key SEPARATOR ', '),'None') AS ingredients FROM faction_craft_recipes r LEFT JOIN faction_craft_ingredients i ON i.recipe_id=r.id WHERE r.faction_id=%d AND r.table_type='%e' GROUP BY r.id,r.output_kind,r.storage_type,r.output_key,r.output_quantity,r.enabled ORDER BY r.id LIMIT %d",
        FE_Faction[playerid],FE_TableType[playerid],FE_MAX_RECIPES);
    if(!mysql_tquery(g_SQL,query,"FE_OnRecipesLoaded","dd",playerid,FE_PlayerDbId[playerid]))
        return Error(playerid,"Query Manage Recipes gagal dimasukkan ke database.");
    return 1;
}
forward FE_OnRecipesLoaded(playerid,playerdbid);
public FE_OnRecipesLoaded(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||FE_PlayerDbId[playerid]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat recipe Table faction.");
    new list[24576],line[640],kind[12],storage[32],key[48],ingredients[400],output[80];
    FE_RecipeCount[playerid]=0;
    format(list,sizeof(list),"ID\tOUTPUT\tREQUIRED INGREDIENTS\tSTATUS\n");
    for(new i;i<cache_num_rows()&&i<FE_MAX_RECIPES;i++)
    {
        new id,qty,enabled,itemid;
        cache_get_value_name_int(i,"id",id);
        cache_get_value_name(i,"output_kind",kind,sizeof(kind));
        cache_get_value_name(i,"storage_type",storage,sizeof(storage));
        cache_get_value_name(i,"output_key",key,sizeof(key));
        cache_get_value_name(i,"ingredients",ingredients,sizeof(ingredients));
        cache_get_value_name_int(i,"output_quantity",qty);
        cache_get_value_name_int(i,"enabled",enabled);
        if(!strcmp(kind,"WEAPON",true))
        {
            new weaponid=strval(key),weaponName[32];
            FactionUI_WeaponName(weaponid,weaponName,sizeof(weaponName));
            format(output,sizeof(output),"%s (ID %d)",weaponName,weaponid);
        }
        else if(!strcmp(kind,"ITEM",true))
        {
            itemid=Inventory_GetRegistryIndex(key);
            if(itemid>=0) format(output,sizeof(output),"%s (ID %d)",key,itemid);
            else format(output,sizeof(output),"%s",key);
        }
        else format(output,sizeof(output),"%s",kind);
        FE_RecipeIds[playerid][i]=id;
        FE_RecipeActive[playerid][i]=enabled;
        FE_RecipeCount[playerid]++;
        format(line,sizeof(line),"%d\t%s x%d\t%s\t%s\n",
            id,output,qty,ingredients,enabled?"ON":"OFF");
        strcat(list,line,sizeof(list));
    }
    if(!FE_RecipeCount[playerid])
        return ShowPlayerDialog(playerid,FE_RECIPE_LIST,DIALOG_STYLE_LIST,"Recipe Manage - Empty",
            "Add First Output\nBack to Table Menu","Select","Back");
    return ShowPlayerDialog(playerid,FE_RECIPE_LIST,DIALOG_STYLE_TABLIST_HEADERS,
        "Faction Table Recipes",list,"Manage","Back");
}

stock FE_ShowRecipeActions(playerid)
{
    new title[64];
    format(title,sizeof(title),"Recipe #%d",FE_RecipeSelected[playerid]);
    return ShowPlayerDialog(playerid,FE_RECIPE_ACTIONS,DIALOG_STYLE_LIST,title,
        "Add Ingredient\nEdit Ingredient\nToggle Active\nDelete Recipe","Select","Back");
}
stock FE_ShowIngredientInput(playerid)
{
    return ShowPlayerDialog(playerid,FE_ING_INPUT,DIALOG_STYLE_INPUT,"Add Recipe Ingredient",
        "Masukkan ID atau nama item dari /itemlist.\nJumlah opsional di akhir. Contoh: Medicine 5 atau 13 5.\nTanpa jumlah berarti 1.",
        "Add","Done");
}
forward FE_OnRecipeAdded(playerid,playerdbid);
public FE_OnRecipeAdded(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_PlayerDbId[playerid]!=playerdbid||!FE_Authorized(playerid,"table.manage")) return 1;
    if(mysql_errno(g_SQL)||cache_affected_rows()<1) return Error(playerid,"Output Table gagal disimpan. Pastikan faction aktif dan izin table.manage valid.");
    FE_RecipeSelected[playerid]=cache_insert_id();
    Info(playerid,"Output berhasil disimpan. Tambahkan ingredient satu per satu.");
    return FE_ShowIngredientInput(playerid);
}
forward FE_OnIngredientAdded(playerid,playerdbid);
public FE_OnIngredientAdded(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_PlayerDbId[playerid]!=playerdbid||!FE_Authorized(playerid,"table.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Ingredient gagal disimpan.");
    Info(playerid,"Ingredient ditambahkan.");
    return FE_ShowIngredientInput(playerid);
}
forward FE_OnRecipeSaved(playerid,playerdbid);
public FE_OnRecipeSaved(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_PlayerDbId[playerid]!=playerdbid||!FE_Authorized(playerid,"table.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Perubahan recipe gagal disimpan.");
    Info(playerid,"Recipe faction diperbarui.");
    return FE_LoadRecipes(playerid);
}

stock FE_ShowManageTable(playerid)
{
    if(!FE_Authorized(playerid,"table.manage")) return PermissionError(playerid);
    new query[384];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,table_type,output_kind,output_key,output_quantity,enabled FROM faction_craft_recipes WHERE faction_id=%d ORDER BY table_type,id LIMIT %d",
        FE_Faction[playerid],FE_MAX_RECIPES);
    mysql_tquery(g_SQL,query,"FE_OnManageTableLoaded","dd",playerid,FE_PlayerDbId[playerid]);
    return 1;
}
forward FE_OnManageTableLoaded(playerid,playerdbid);
public FE_OnManageTableLoaded(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||!FE_Authorized(playerid,"table.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat Manage Table.");
    new list[4096],line[160],kind[12],key[48],table[16],enabled,qty;
    FE_ManageTableCount[playerid]=0;
    format(list,sizeof(list),"TABLE\tOUTPUT\tAMOUNT\tSTATUS\n");
    for(new i;i<cache_num_rows()&&i<FE_MAX_RECIPES;i++)
    {
        new id;
        cache_get_value_name_int(i,"id",id);
        cache_get_value_name(i,"table_type",table,sizeof(table));
        cache_get_value_name(i,"output_kind",kind,sizeof(kind));
        cache_get_value_name(i,"output_key",key,sizeof(key));
        cache_get_value_name_int(i,"output_quantity",qty);
        cache_get_value_name_int(i,"enabled",enabled);
        FE_ManageTableIds[playerid][FE_ManageTableCount[playerid]]=id;
        format(line,sizeof(line),"%s\t%s %s\t%d\t%s\n",table,kind,key,qty,enabled?"ON":"OFF");
        strcat(list,line,sizeof(list));
        FE_ManageTableCount[playerid]++;
    }
    if(!FE_ManageTableCount[playerid]) return Error(playerid,"Belum ada output table yang dibuat untuk faction ini.");
    return ShowPlayerDialog(playerid,FE_MANAGE_TABLE_LIST,DIALOG_STYLE_TABLIST_HEADERS,
        "Management - Manage Table",list,"Toggle","Close");
}
forward FE_OnManageTableToggled(playerid,playerdbid);
public FE_OnManageTableToggled(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||!FE_Authorized(playerid,"table.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Status output table gagal diperbarui.");
    Info(playerid,"Status output table berhasil diubah.");
    return FE_ShowManageTable(playerid);
}
stock FE_LoadTableAssets(playerid)
{
    if(!FE_Authorized(playerid,"table.manage")) return PermissionError(playerid);
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,output_kind,output_key,output_quantity,cooldown_seconds,enabled FROM faction_craft_recipes WHERE faction_id=%d AND table_type='%e' ORDER BY id LIMIT %d",
        FE_Faction[playerid],FE_TableType[playerid],FE_MAX_RECIPES);
    mysql_tquery(g_SQL,query,"FE_OnTableAssetsLoaded","dd",playerid,FE_PlayerDbId[playerid]);
    return 1;
}
forward FE_OnTableAssetsLoaded(playerid,playerdbid);
public FE_OnTableAssetsLoaded(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||!FE_Authorized(playerid,"table.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat daftar output Table.");
    new list[4096],line[160],kind[12],key[48],qty,cd,enabled;
    FE_TableAssetCount[playerid]=0;
    format(list,sizeof(list),"TYPE\tITEM / WEAPON\tAMOUNT\tCD\tSTATUS\n");
    for(new i;i<cache_num_rows()&&i<FE_MAX_RECIPES;i++)
    {
        new id;
        cache_get_value_name_int(i,"id",id);
        cache_get_value_name(i,"output_kind",kind,sizeof(kind));
        cache_get_value_name(i,"output_key",key,sizeof(key));
        cache_get_value_name_int(i,"output_quantity",qty);
        cache_get_value_name_int(i,"cooldown_seconds",cd);
        cache_get_value_name_int(i,"enabled",enabled);
        FE_TableAssetIds[playerid][FE_TableAssetCount[playerid]]=id;
        format(line,sizeof(line),"%s\t%s\t%d\t%ds\t%s\n",kind,key,qty,cd,enabled?"ON":"OFF");
        strcat(list,line,sizeof(list));
        FE_TableAssetCount[playerid]++;
    }
    if(!FE_TableAssetCount[playerid]) return Error(playerid,"Table belum memiliki output.");
    return ShowPlayerDialog(playerid,FE_TABLE_ASSET_LIST,DIALOG_STYLE_TABLIST_HEADERS,
        "Manage Table - Item / Weapon / Armor",list,"Edit","Back");
}
stock FE_ShowIngredientList(playerid)
{
    if(!FE_Authorized(playerid,"table.manage")) return PermissionError(playerid);
    new query[384];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT i.id,i.item_key,i.quantity FROM faction_craft_ingredients i JOIN faction_craft_recipes r ON r.id=i.recipe_id WHERE i.recipe_id=%d AND r.faction_id=%d ORDER BY i.id LIMIT 64",
        FE_RecipeSelected[playerid],FE_Faction[playerid]);
    mysql_tquery(g_SQL,query,"FE_OnIngredientsLoaded","dd",playerid,FE_PlayerDbId[playerid]);
    return 1;
}
forward FE_OnIngredientsLoaded(playerid,playerdbid);
public FE_OnIngredientsLoaded(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||!FE_Authorized(playerid,"table.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat ingredient recipe.");
    new list[4096],line[128],key[48],qty;
    FE_IngredientCount[playerid]=0;
    format(list,sizeof(list),"INGREDIENT\tAMOUNT\n");
    for(new i;i<cache_num_rows()&&i<64;i++)
    {
        cache_get_value_name_int(i,"id",FE_IngredientIds[playerid][i]);
        cache_get_value_name(i,"item_key",key,sizeof(key));
        cache_get_value_name_int(i,"quantity",qty);
        format(FE_IngredientKeys[playerid][i],48,"%s",key);
        FE_IngredientQty[playerid][i]=qty;
        format(line,sizeof(line),"%s\t%d\n",key,qty);
        strcat(list,line,sizeof(list));
        FE_IngredientCount[playerid]++;
    }
    if(!FE_IngredientCount[playerid]) return Error(playerid,"Recipe ini belum memiliki ingredient.");
    return ShowPlayerDialog(playerid,FE_ING_LIST,DIALOG_STYLE_TABLIST_HEADERS,"Edit Recipe Ingredient",list,"Select","Back");
}
forward FE_OnOutputEditPrompt(playerid,playerdbid);
public FE_OnOutputEditPrompt(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||!FE_Authorized(playerid,"table.manage")) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows()) return Error(playerid,"Output recipe tidak ditemukan.");
    new kind[12],key[48],qty,prompt[256];
    cache_get_value_name(0,"output_kind",kind,sizeof(kind));
    cache_get_value_name(0,"output_key",key,sizeof(key));
    cache_get_value_name_int(0,"output_quantity",qty);
    format(prompt,sizeof(prompt),"Output sekarang: %s %s x%d\nMasukkan item dan amount, WEAPON [id], atau ARMOR [value]. Weapon selalu 1 unit.",kind,key,qty);
    return ShowPlayerDialog(playerid,FE_OUTPUT_EDIT,DIALOG_STYLE_INPUT,"Edit Table Output",prompt,"Save","Cancel");
}
forward FE_OnCooldownEditPrompt(playerid,playerdbid);
public FE_OnCooldownEditPrompt(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||!FE_Authorized(playerid,"table.manage")) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows()) return Error(playerid,"Cooldown recipe tidak ditemukan.");
    new cd,prompt[128];
    cache_get_value_name_int(0,"cooldown_seconds",cd);
    format(prompt,sizeof(prompt),"Cooldown saat ini: %d detik. Masukkan 0-86400 detik.",cd);
    return ShowPlayerDialog(playerid,FE_COOLDOWN_EDIT,DIALOG_STYLE_INPUT,"Edit Table Cooldown",prompt,"Save","Cancel");
}
forward FE_OnTableAssetSaved(playerid,playerdbid);
public FE_OnTableAssetSaved(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||!FE_Authorized(playerid,"table.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Perubahan Table gagal disimpan.");
    Info(playerid,"Data Table berhasil diperbarui.");
    return FE_LoadTableAssets(playerid);
}
stock FE_LoadStorageStock(playerid)
{
    if(pData[playerid][pAdmin]<5||FE_Faction[playerid]<1)
        return Error(playerid,"Manage Storage Stock hanya untuk Admin Level 5+.");
    new query[1800];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT stock_type,item_key,display_name,quantity FROM ("
        "SELECT c.item_type AS stock_type,c.item_key,c.display_name,COALESCE(s.quantity,0) AS quantity "
        "FROM faction_storage_catalog c LEFT JOIN faction_storage s ON s.faction_id=c.faction_id AND s.item_type=c.item_type AND s.item_key=c.item_key "
        "WHERE c.faction_id=%d AND c.enabled=1 "
        "UNION "
        "SELECT r.storage_type AS stock_type,r.output_key AS item_key,r.output_key AS display_name,COALESCE(s.quantity,0) AS quantity "
        "FROM faction_craft_recipes r LEFT JOIN faction_storage s ON s.faction_id=r.faction_id AND s.item_type=r.storage_type AND s.item_key=r.output_key "
        "WHERE r.faction_id=%d AND r.output_kind='ITEM' AND r.enabled=1 "
        "UNION "
        "SELECT 'WEAPON' AS stock_type,CAST(w.weapon_id AS CHAR) AS item_key,CONCAT('Weapon ',w.weapon_id) AS display_name,COALESCE(s.quantity,0) AS quantity "
        "FROM faction_weapon_settings w LEFT JOIN faction_storage s ON s.faction_id=w.faction_id AND s.item_type='WEAPON' AND s.item_key=CAST(w.weapon_id AS CHAR) "
        "WHERE w.faction_id=%d AND w.enabled=1 "
        "UNION "
        "SELECT 'ARMOR' AS stock_type,'ARMOR' AS item_key,'Faction Armor' AS display_name,COALESCE(s.quantity,0) AS quantity "
        "FROM factions f LEFT JOIN faction_storage s ON s.faction_id=f.id AND s.item_type='ARMOR' AND s.item_key='ARMOR' "
        "WHERE f.id=%d AND f.is_active=1 AND (s.id IS NOT NULL OR EXISTS(SELECT 1 FROM faction_craft_recipes r WHERE r.faction_id=f.id AND r.output_kind='ARMOR' AND r.enabled=1))"
        ") AS configured_stock ORDER BY stock_type,display_name,item_key LIMIT 64",
        FE_Faction[playerid],FE_Faction[playerid],FE_Faction[playerid],FE_Faction[playerid]);
    mysql_tquery(g_SQL,query,"FE_OnStorageStockLoaded","dd",playerid,FE_PlayerDbId[playerid]);
    return 1;
}
forward FE_OnStorageStockLoaded(playerid,playerdbid);
public FE_OnStorageStockLoaded(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||FE_PlayerDbId[playerid]!=playerdbid||
        pData[playerid][pAdmin]<5) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat daftar stock faction.");
    new list[8192],line[160],type[32],key[48],name[48],quantity;
    FE_StockCount[playerid]=0;
    format(list,sizeof(list),"TYPE\tSTOCK ITEM\tQUANTITY\n");
    for(new i;i<cache_num_rows()&&i<64;i++)
    {
        cache_get_value_name(i,"stock_type",type,sizeof(type));
        cache_get_value_name(i,"item_key",key,sizeof(key));
        cache_get_value_name(i,"display_name",name,sizeof(name));
        cache_get_value_name_int(i,"quantity",quantity);
        if(isnull(name)) format(name,sizeof(name),"%s",key);
        format(FE_StockType[playerid][i],32,"%s",type);
        format(FE_StockKey[playerid][i],48,"%s",key);
        format(FE_StockName[playerid][i],48,"%s",name);
        FE_StockQuantity[playerid][i]=quantity;
        format(line,sizeof(line),"%s\t%s\t%d\n",type,name,quantity);
        strcat(list,line,sizeof(list));
        FE_StockCount[playerid]++;
    }
    if(!FE_StockCount[playerid])
        return Error(playerid,"Belum ada item, weapon, atau armor yang dikonfigurasi untuk storage faction.");
    return ShowPlayerDialog(playerid,FE_STOCK_LIST,DIALOG_STYLE_TABLIST_HEADERS,
        "Faction Storage Stock - Admin",list,"Edit Stock","Close");
}
stock FE_SaveStorageStock(playerid,index,quantity)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pAdmin]<5||
        pData[playerid][pID]!=FE_PlayerDbId[playerid]||index<0||index>=FE_StockCount[playerid]||
        quantity<0||quantity>1000000)
        return Error(playerid,"Data stock atau sesi admin tidak valid.");
    if(quantity==FE_StockQuantity[playerid][index])
        return Info(playerid,"Jumlah stock tidak berubah.");
    new type[32],key[48],weight=0,query[1400];
    format(type,sizeof(type),"%s",FE_StockType[playerid][index]);
    format(key,sizeof(key),"%s",FE_StockKey[playerid][index]);
    if(!strcmp(type,"ARMOR",true)&&(quantity%80))
        return Error(playerid,"Stok armor harus kelipatan 80 (0-1000000).");
    if(!strcmp(type,"WEAPON",true)&&quantity>100000)
        return Error(playerid,"Stok weapon maksimal 100000 unit.");
    if(strcmp(type,"WEAPON",true)&&strcmp(type,"ARMOR",true))
        weight=Inventory_GetItemWeight(key);
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at) "
        "SELECT f.id,'%e','%e',%d,CASE WHEN '%e' IN ('WEAPON','ARMOR') THEN 0 "
        "ELSE COALESCE(NULLIF((SELECT MAX(r.output_weight) FROM faction_craft_recipes r WHERE r.faction_id=f.id AND r.storage_type='%e' AND r.output_key='%e'),0),%d) END,NOW() "
        "FROM factions f WHERE f.id=%d AND f.is_active=1 AND ("
        "('%e'='WEAPON' AND EXISTS(SELECT 1 FROM faction_weapon_settings w WHERE w.faction_id=f.id AND CAST(w.weapon_id AS CHAR)='%e' AND w.enabled=1)) "
        "OR ('%e'='ARMOR' AND (EXISTS(SELECT 1 FROM faction_craft_recipes r WHERE r.faction_id=f.id AND r.output_kind='ARMOR' AND r.enabled=1) OR EXISTS(SELECT 1 FROM faction_storage z WHERE z.faction_id=f.id AND z.item_type='ARMOR' AND z.item_key='ARMOR'))) "
        "OR ('%e' NOT IN ('WEAPON','ARMOR') AND (EXISTS(SELECT 1 FROM faction_storage_catalog c WHERE c.faction_id=f.id AND c.item_type='%e' AND c.item_key='%e' AND c.enabled=1) OR EXISTS(SELECT 1 FROM faction_craft_recipes r WHERE r.faction_id=f.id AND r.storage_type='%e' AND r.output_key='%e' AND r.enabled=1)))"
        ") ON DUPLICATE KEY UPDATE quantity=VALUES(quantity),unit_weight=VALUES(unit_weight),updated_at=NOW()",
        type,key,quantity,type,type,key,weight,FE_Faction[playerid],
        type,key,type,type,type,key,type,key);
    mysql_tquery(g_SQL,query,"FE_OnStorageStockSaved","dd",playerid,FE_PlayerDbId[playerid]);
    return 1;
}
forward FE_OnStorageStockSaved(playerid,playerdbid);
public FE_OnStorageStockSaved(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||FE_PlayerDbId[playerid]!=playerdbid||
        pData[playerid][pAdmin]<5) return 1;
    if(mysql_errno(g_SQL)||cache_affected_rows()<1)
        return Error(playerid,"Stock tidak tersimpan. Item harus tetap terdaftar pada katalog atau konfigurasi asal.");
    new idx=FE_StockSelected[playerid],detail[96];
    if(idx>=0&&idx<FE_StockCount[playerid])
    {
        format(detail,sizeof(detail),"%s %s = %d",
            FE_StockType[playerid][idx],FE_StockKey[playerid][idx],FE_StockQuantity[playerid][idx]);
        FactionCore_Log(FE_Faction[playerid],playerdbid,"STORAGE_STOCK_EDIT",detail);
    }
    Info(playerid,"Stock storage berhasil diperbarui. Inventory admin tidak berubah.");
    return FE_LoadStorageStock(playerid);
}
stock FactionEditor_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{

    if(dialogid==FE_WEAPON_PUBLIC_MENU)
    {
        if(!response) return 1;
        if(!FE_Authorized(playerid,"weapon.manage")) return PermissionError(playerid);
        if(listitem==0) return FE_ShowWeaponSelector(playerid);
        if(listitem==1) return FE_LoadWeaponConfigs(playerid);
        return 1;
    }
    if(dialogid==FE_MANAGE_TABLE_LIST)
    {
        if(!response) return 1;
        if(!FE_Authorized(playerid,"table.manage")||listitem<0||listitem>=FE_ManageTableCount[playerid])
            return Error(playerid,"Sesi Manage Table tidak valid.");
        new query[320];
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_craft_recipes SET enabled=1-enabled WHERE id=%d AND faction_id=%d AND (%d>=5 OR Faction_HasPermission(faction_id,%d,'table.manage')=1)",
            FE_ManageTableIds[playerid][listitem],FE_Faction[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
        mysql_tquery(g_SQL,query,"FE_OnManageTableToggled","dd",playerid,FE_PlayerDbId[playerid]);
        return 1;
    }
    if(dialogid==FE_TABLE_ASSET_LIST)
    {
        if(!response) return FE_ShowTableActions(playerid);
        if(!FE_Authorized(playerid,"table.manage")||listitem<0||listitem>=FE_TableAssetCount[playerid])
            return Error(playerid,"Pilihan Table tidak valid.");
        FE_RecipeSelected[playerid]=FE_TableAssetIds[playerid][listitem];
        return ShowPlayerDialog(playerid,FE_TABLE_ASSET_ACTION,DIALOG_STYLE_LIST,"Manage Table Output",
            "Edit Recipe / Ingredients\nEdit Output Item / Amount\nEdit Cooldown\nDelete Recipe","Select","Back");
    }
    if(dialogid==FE_TABLE_ASSET_ACTION)
    {
        if(!FE_Authorized(playerid,"table.manage")) return PermissionError(playerid);
        if(!response) return FE_LoadTableAssets(playerid);
        if(listitem==0) return FE_ShowRecipeActions(playerid);
        if(listitem==1)
        {
            new query[256];
            mysql_format(g_SQL,query,sizeof(query),"SELECT output_kind,output_key,output_quantity FROM faction_craft_recipes WHERE id=%d AND faction_id=%d LIMIT 1",FE_RecipeSelected[playerid],FE_Faction[playerid]);
            mysql_tquery(g_SQL,query,"FE_OnOutputEditPrompt","dd",playerid,FE_PlayerDbId[playerid]);
            return 1;
        }
        if(listitem==2)
        {
            new query[256];
            mysql_format(g_SQL,query,sizeof(query),"SELECT cooldown_seconds FROM faction_craft_recipes WHERE id=%d AND faction_id=%d LIMIT 1",FE_RecipeSelected[playerid],FE_Faction[playerid]);
            mysql_tquery(g_SQL,query,"FE_OnCooldownEditPrompt","dd",playerid,FE_PlayerDbId[playerid]);
            return 1;
        }
        if(listitem==3)
        {
            new query[320];
            mysql_format(g_SQL,query,sizeof(query),"DELETE FROM faction_craft_recipes WHERE id=%d AND faction_id=%d AND (%d>=5 OR Faction_HasPermission(faction_id,%d,'table.manage')=1)",FE_RecipeSelected[playerid],FE_Faction[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
            mysql_tquery(g_SQL,query,"FE_OnTableAssetSaved","dd",playerid,FE_PlayerDbId[playerid]);
            return 1;
        }
        return 1;
    }
    if(dialogid==FE_ING_LIST)
    {
        if(!response) return FE_ShowRecipeActions(playerid);
        if(listitem<0||listitem>=FE_IngredientCount[playerid]) return Error(playerid,"Ingredient tidak valid.");
        FE_IngredientSelected[playerid]=FE_IngredientIds[playerid][listitem];
        return ShowPlayerDialog(playerid,FE_ING_ACTION,DIALOG_STYLE_LIST,"Edit Recipe Ingredient",
            "Edit Item / Amount\nDelete Ingredient","Select","Back");
    }
    if(dialogid==FE_ING_ACTION)
    {
        if(!response) return FE_ShowIngredientList(playerid);
        if(listitem==0)
        {
            new prompt[160];
            format(prompt,sizeof(prompt),"Masukkan item dan amount baru. Contoh: Medicine 5 atau 13 5. ID ingredient: %d",FE_IngredientSelected[playerid]);
            return ShowPlayerDialog(playerid,FE_ING_EDIT,DIALOG_STYLE_INPUT,"Edit Ingredient",prompt,"Save","Cancel");
        }
        if(listitem==1)
        {
            new query[320];
            mysql_format(g_SQL,query,sizeof(query),
                "DELETE FROM faction_craft_ingredients WHERE id=%d AND recipe_id=%d AND EXISTS(SELECT 1 FROM faction_craft_recipes r WHERE r.id=%d AND r.faction_id=%d AND (%d>=5 OR Faction_HasPermission(r.faction_id,%d,'table.manage')=1))",
                FE_IngredientSelected[playerid],FE_RecipeSelected[playerid],FE_RecipeSelected[playerid],FE_Faction[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
            mysql_tquery(g_SQL,query,"FE_OnTableAssetSaved","dd",playerid,FE_PlayerDbId[playerid]);
            return 1;
        }
        return 1;
    }
    if(dialogid==FE_ING_EDIT)
    {
        if(!response) return FE_ShowIngredientList(playerid);
        if(!FE_Authorized(playerid,"table.manage")) return PermissionError(playerid);
        new name[48],model,itemid,amount,query[640];
        if(!FE_ParseRegistryItem(inputtext,name,sizeof(name),model,itemid,amount))
            return Error(playerid,"Format item tidak valid. Gunakan ID/nama dari /itemlist dan jumlah 1-100000.");
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_craft_ingredients i JOIN faction_craft_recipes r ON r.id=i.recipe_id SET i.item_type='ITEM',i.item_key='%e',i.quantity=%d WHERE i.id=%d AND i.recipe_id=%d AND r.faction_id=%d AND (%d>=5 OR Faction_HasPermission(r.faction_id,%d,'table.manage')=1)",
            name,amount,FE_IngredientSelected[playerid],FE_RecipeSelected[playerid],FE_Faction[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
        mysql_tquery(g_SQL,query,"FE_OnTableAssetSaved","dd",playerid,FE_PlayerDbId[playerid]);
        return 1;
    }
    if(dialogid==FE_OUTPUT_EDIT)
    {
        if(!response) return FE_LoadTableAssets(playerid);
        if(!FE_Authorized(playerid,"table.manage")) return PermissionError(playerid);
        new kind[12],storage[32],key[48],model=0,qty=1,weight=0,ammo=0,query[768],itemName[48],itemid=-1,weaponid;
        if(!strcmp(inputtext,"ARMOR",true))
        {
            if(strcmp(FE_TableType[playerid],"GUN",true)) return Error(playerid,"Armor hanya tersedia pada Gun Table.");
            format(kind,sizeof(kind),"ARMOR"); format(storage,sizeof(storage),"ARMOR"); format(key,sizeof(key),"ARMOR"); qty=80;
        }
        else if(!sscanf(inputtext,"s[12]d",kind,weaponid)&&!strcmp(kind,"ARMOR",true))
        {
            if(strcmp(FE_TableType[playerid],"GUN",true)||weaponid<80||weaponid>800000||weaponid%80)
                return Error(playerid,"Format armor: ARMOR [value], kelipatan 80 hingga 800000.");
            format(kind,sizeof(kind),"ARMOR"); format(storage,sizeof(storage),"ARMOR"); format(key,sizeof(key),"ARMOR"); qty=weaponid;
        }
        else if(!sscanf(inputtext,"s[12]d",kind,weaponid)&&!strcmp(kind,"WEAPON",true))
        {
            new allowedWeapon=0;
            for(new i;i<sizeof(FE_WeaponIds);i++) if(FE_WeaponIds[i]==weaponid) allowedWeapon=1;
            if(strcmp(FE_TableType[playerid],"GUN",true)||!allowedWeapon) return Error(playerid,"Format weapon tidak valid. Contoh: WEAPON 24.");
            format(kind,sizeof(kind),"WEAPON"); format(storage,sizeof(storage),"WEAPON"); format(key,sizeof(key),"%d",weaponid);
            model=FactionUI_WeaponModel(weaponid); weight=1000; ammo=100; qty=1;
        }
        else
        {
            if(!FE_ParseRegistryItem(inputtext,itemName,sizeof(itemName),model,itemid,qty))
                return Error(playerid,"Format item tidak valid. Contoh: Medicine 5.");
            format(kind,sizeof(kind),"ITEM");
            format(storage,sizeof(storage),!strcmp(FE_TableType[playerid],"FOOD",true)?"FOOD_READY":(!strcmp(FE_TableType[playerid],"DRUG",true)?"MEDICINE":"ITEM"));
            format(key,sizeof(key),"%s",itemName); weight=Inventory_GetItemWeight(itemName);
        }
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_craft_recipes SET output_kind='%e',storage_type='%e',output_key='%e',output_quantity=%d,output_model=%d,output_weight=%d,ammo_quantity=%d WHERE id=%d AND faction_id=%d AND (%d>=5 OR Faction_HasPermission(faction_id,%d,'table.manage')=1)",
            kind,storage,key,qty,model,weight,ammo,FE_RecipeSelected[playerid],FE_Faction[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
        mysql_tquery(g_SQL,query,"FE_OnTableAssetSaved","dd",playerid,FE_PlayerDbId[playerid]);
        return 1;
    }
    if(dialogid==FE_COOLDOWN_EDIT)
    {
        if(!response) return FE_LoadTableAssets(playerid);
        if(!FE_Authorized(playerid,"table.manage")||!IsNumeric(inputtext)) return Error(playerid,"Cooldown harus angka detik.");
        new seconds=strval(inputtext),query[320];
        if(seconds<0||seconds>86400) return Error(playerid,"Cooldown harus 0 sampai 86400 detik.");
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_craft_recipes SET cooldown_seconds=%d WHERE id=%d AND faction_id=%d AND (%d>=5 OR Faction_HasPermission(faction_id,%d,'table.manage')=1)",
            seconds,FE_RecipeSelected[playerid],FE_Faction[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
        mysql_tquery(g_SQL,query,"FE_OnTableAssetSaved","dd",playerid,FE_PlayerDbId[playerid]);
        return 1;
    }
    if(dialogid==FE_TABLE_MENU)
    {
        if(!response) return FE_BackToConfig(playerid);
        if(!FE_Authorized(playerid,"table.manage")) return Error(playerid,"Permission table.manage diperlukan.");
        if(listitem!=0||isnull(FE_TableType[playerid]))
            return Error(playerid,"Pilihan Table tidak valid. Buka kembali menu Faction Table.");
        return FE_ShowTableActions(playerid);
    }
    if(dialogid==FE_TABLE_ACTIONS)
    {
        if(!response) return FE_ShowRecipeMenu(playerid,FE_Faction[playerid]);
        if(!FE_Authorized(playerid,"table.manage")) return Error(playerid,"Permission table.manage diperlukan.");
        if(listitem==0) return FE_LoadRecipes(playerid);
        if(listitem==1) return FE_LoadTableAssets(playerid);
        if(listitem==2) return FE_ShowRecipeInput(playerid);
        return 1;
    }
    if(dialogid==FE_RECIPE_INPUT)
    {
        if(!response) return FE_ShowTableActions(playerid);
        if(!FE_Authorized(playerid,"table.manage")) return Error(playerid,"Permission table.manage diperlukan.");
        new kind[12],storage[32],key[48],model=0,qty=1,weight=0,ammo=0,cooldown=5,query[768];
        new itemName[48],itemid=-1,weaponid;
        if(!strcmp(inputtext,"ARMOR",true))
        {
            if(strcmp(FE_TableType[playerid],"GUN",true))
                return Error(playerid,"Output ARMOR hanya tersedia pada Gun Table PD.");
            format(kind,sizeof(kind),"ARMOR");
            format(storage,sizeof(storage),"ARMOR");
            format(key,sizeof(key),"ARMOR");
            qty=80;
        }
        else if(!sscanf(inputtext,"s[12]d",kind,weaponid)&&!strcmp(kind,"WEAPON",true))
        {
            if(strcmp(FE_TableType[playerid],"GUN",true)||weaponid<1||weaponid>46)
                return Error(playerid,"Weapon hanya tersedia pada Gun Table. Contoh: WEAPON 24.");
            new allowedWeapon;
            for(new i;i<sizeof(FE_WeaponIds);i++) if(FE_WeaponIds[i]==weaponid) allowedWeapon=1;
            if(!allowedWeapon) return Error(playerid,"Weapon ID tidak tersedia dalam daftar faction.");
            format(storage,sizeof(storage),"WEAPON");
            format(key,sizeof(key),"%d",weaponid);
            model=FactionUI_WeaponModel(weaponid);
            weight=1000;
            ammo=100;
            cooldown=3600;
        }
        else
        {
            if(!FE_ParseRegistryItem(inputtext,itemName,sizeof(itemName),model,itemid,qty))
                return Error(playerid,"Item tidak ditemukan. Gunakan ID/nama dari /itemlist.");
            format(kind,sizeof(kind),"ITEM");
            format(storage,sizeof(storage),"ITEM");
            format(key,sizeof(key),"%s",itemName);
            weight=Inventory_GetItemWeight(itemName);
        }
        format(FE_NewRecipeType[playerid],12,"%s",kind);
        format(FE_NewRecipeStorage[playerid],32,"%s",storage);
        format(FE_NewRecipeKey[playerid],48,"%s",key);
        FE_NewRecipeModel[playerid]=model;
        FE_NewRecipeQty[playerid]=qty;
        FE_NewRecipeWeight[playerid]=weight;
        FE_NewRecipeAmmo[playerid]=ammo;
        FE_NewRecipeCooldown[playerid]=cooldown;
        mysql_format(g_SQL,query,sizeof(query),
            "INSERT INTO faction_craft_recipes(faction_id,table_type,output_kind,storage_type,output_key,output_quantity,output_model,output_weight,ammo_quantity,cooldown_seconds,enabled) SELECT %d,'%e','%e','%e','%e',%d,%d,%d,%d,%d,1 FROM factions WHERE id=%d AND is_active=1",
            FE_Faction[playerid],FE_TableType[playerid],kind,storage,key,qty,model,weight,ammo,cooldown,FE_Faction[playerid]);
        mysql_tquery(g_SQL,query,"FE_OnRecipeAdded","dd",playerid,FE_PlayerDbId[playerid]);
        return 1;
    }
    if(dialogid==FE_ING_INPUT)
    {
        if(!response) return FE_ShowRecipeActions(playerid);
        if(!FE_Authorized(playerid,"table.manage")) return Error(playerid,"Permission table.manage diperlukan.");
        new itemName[48],itemid,model,qty,query[512];
        if(!FE_ParseRegistryItem(inputtext,itemName,sizeof(itemName),model,itemid,qty))
            return Error(playerid,"Item bahan tidak ditemukan. Gunakan ID/nama dari /itemlist.");
        mysql_format(g_SQL,query,sizeof(query),
            "INSERT INTO faction_craft_ingredients(recipe_id,item_type,item_key,quantity) SELECT %d,'ITEM','%e',%d FROM faction_craft_recipes WHERE id=%d AND faction_id=%d AND (%d>=5 OR Faction_HasPermission(faction_id,%d,'table.manage')=1) ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity)",
            FE_RecipeSelected[playerid],itemName,qty,FE_RecipeSelected[playerid],FE_Faction[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
        mysql_tquery(g_SQL,query,"FE_OnIngredientAdded","dd",playerid,FE_PlayerDbId[playerid]);
        return 1;
    }
    if(dialogid==FE_RECIPE_LIST)
    {
        if(!response) return FE_ShowTableActions(playerid);
        if(!FE_RecipeCount[playerid])
        {
            if(listitem==0) return FE_ShowRecipeInput(playerid);
            return FE_ShowTableActions(playerid);
        }
        if(listitem<0||listitem>=FE_RecipeCount[playerid]) return Error(playerid,"Recipe tidak valid.");
        FE_RecipeSelected[playerid]=FE_RecipeIds[playerid][listitem];
        return FE_ShowRecipeActions(playerid);
    }
    if(dialogid==FE_RECIPE_ACTIONS)
    {
        if(!response) return FE_LoadRecipes(playerid);
        if(!FE_Authorized(playerid,"table.manage")) return Error(playerid,"Permission table.manage diperlukan.");
        new query[384];
        if(listitem==0) return FE_ShowIngredientInput(playerid);
        if(listitem==1) return FE_ShowIngredientList(playerid);
        if(listitem==2)
        {
            mysql_format(g_SQL,query,sizeof(query),
                "UPDATE faction_craft_recipes SET enabled=1-enabled WHERE id=%d AND faction_id=%d AND (%d>=5 OR Faction_HasPermission(faction_id,%d,'table.manage')=1)",
                FE_RecipeSelected[playerid],FE_Faction[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
            mysql_tquery(g_SQL,query,"FE_OnRecipeSaved","dd",playerid,FE_PlayerDbId[playerid]);
            return 1;
        }
        if(listitem==3)
        {
            mysql_format(g_SQL,query,sizeof(query),
                "DELETE FROM faction_craft_recipes WHERE id=%d AND faction_id=%d AND (%d>=5 OR Faction_HasPermission(faction_id,%d,'table.manage')=1)",
                FE_RecipeSelected[playerid],FE_Faction[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
            mysql_tquery(g_SQL,query,"FE_OnRecipeSaved","dd",playerid,FE_PlayerDbId[playerid]);
            return 1;
        }
        return 1;
    }
    if(dialogid==FE_POINT_TYPES)
    {
        if(!response) return FE_BackToConfig(playerid);
        if(!FE_Authorized(playerid,"point.manage"))
            return Error(playerid,"Permission point.manage diperlukan.");
        if(listitem<0||listitem>=FE_PointTypeCount[playerid]) return Error(playerid,"Kategori point tidak valid.");
        SetPVarInt(playerid,"FE_POINT_INDEX",FE_PointTypeIds[playerid][listitem]);
        return FactionEditor_ShowPointActions(playerid);
    }
    if(dialogid==FE_POINT_ACTIONS)
    {
        if(!response) return FactionEditor_ShowPointTypes(playerid,FE_Faction[playerid]);
        if(!FE_Authorized(playerid,"point.manage"))
            return Error(playerid,"Permission point.manage diperlukan.");
        if(listitem==0) return FactionEditor_AddPoint(playerid);
        if(listitem==1) return FactionEditor_LoadPoints(playerid,1);
        if(listitem==2) return FactionEditor_LoadPoints(playerid,2);
        return 1;
    }
    if(dialogid==FE_POINT_LIST)
    {
        if(!response) return FactionEditor_ShowPointActions(playerid);
        if(!FE_Authorized(playerid,"point.manage")||
            listitem<0||listitem>=FE_PointCount[playerid]) return Error(playerid,"Point selection tidak valid.");
        return FactionEditor_ChangePoint(playerid,FE_PointIds[playerid][listitem]);
    }
    if(dialogid==FE_LOCKER_CATEGORIES)
    {
        if(!response) return FE_BackToConfig(playerid);
        if(!FE_Authorized(playerid,"locker.category.manage")||
            listitem<0||listitem>=FE_CategoryCount[playerid]) return Error(playerid,"Kategori Locker tidak valid.");
        new query[256],key[16];
        format(key,sizeof(key),"%s",FE_CategoryKey[playerid][listitem]);
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_locker_access SET enabled=1-enabled WHERE faction_id=%d AND category_key='%e' AND (%d>=5 OR Faction_HasPermission(%d,%d,'locker.category.manage')=1)",
            FE_Faction[playerid],key,pData[playerid][pAdmin],FE_Faction[playerid],pData[playerid][pFactionRank]);
        mysql_tquery(g_SQL,query,"FE_OnLockerCatSaved","dd",playerid,FE_PlayerDbId[playerid]);
        return 1;
    }
    if(dialogid==FE_STOCK_LIST)
    {
        if(!response) return FactionEditor_ShowStorageMenu(playerid,FE_Faction[playerid]);
        if(pData[playerid][pAdmin]<5||listitem<0||listitem>=FE_StockCount[playerid])
            return Error(playerid,"Pilihan stock storage tidak valid.");
        FE_StockSelected[playerid]=listitem;
        new prompt[224];
        format(prompt,sizeof(prompt),"Jenis: %s\nItem: %s\nStock saat ini: %d\n\nMasukkan stock baru (0 untuk mengosongkan).\nArmor harus kelipatan 80.",
            FE_StockType[playerid][listitem],FE_StockName[playerid][listitem],FE_StockQuantity[playerid][listitem]);
        return ShowPlayerDialog(playerid,FE_STOCK_AMOUNT,DIALOG_STYLE_INPUT,
            "Edit Faction Storage Stock",prompt,"Save","Cancel");
    }
    if(dialogid==FE_STOCK_AMOUNT)
    {
        if(!response) return FE_LoadStorageStock(playerid);
        if(!IsNumeric(inputtext)) return Error(playerid,"Jumlah stock harus angka.");
        return FE_SaveStorageStock(playerid,FE_StockSelected[playerid],strval(inputtext));
    }
    if(dialogid==FE_STORAGE_MENU)
    {
        if(!response)
        {
            return FE_BackToConfig(playerid);
        }
        if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=FE_PlayerDbId[playerid]||
            (pData[playerid][pAdmin]<5&&pData[playerid][pFaction]!=FE_Faction[playerid])||
            listitem<0||listitem>=FE_StorageMenuCount[playerid])
            return Error(playerid,"Sesi Faction Storage Settings tidak valid.");
        switch(FE_StorageMenuActions[playerid][listitem])
        {
            case 0: return FactionEditor_AddStorageItem(playerid);
            case 1: return FactionEditor_LoadStorageItems(playerid);
            case 2: return FE_ShowWeaponSelector(playerid);
            case 3: return FE_LoadWeaponConfigs(playerid);
            case 4: return FE_ShowLockerCats(playerid,FE_Faction[playerid]);
            case 5: return FE_LoadStorageStock(playerid);
        }
        return 1;
    }
    if(dialogid==FE_WEAPON_LIST)
    {
        if(!response||!FE_WeaponConfigCount[playerid]) return FactionEditor_ShowStorageMenu(playerid,FE_Faction[playerid]);
        if(!FE_Authorized(playerid,"weapon.manage")||
            listitem<0||listitem>=FE_WeaponConfigCount[playerid]) return Error(playerid,"Pilihan senjata Storage tidak valid.");
        new query[256];
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_weapon_settings SET enabled=1-enabled WHERE faction_id=%d AND weapon_id=%d AND (%d>=5 OR Faction_HasPermission(%d,%d,'weapon.manage')=1)",
            FE_Faction[playerid],FE_WeaponConfigIds[playerid][listitem],pData[playerid][pAdmin],FE_Faction[playerid],pData[playerid][pFactionRank]);
        mysql_tquery(g_SQL,query,"FE_OnWeaponSaved","dd",playerid,FE_PlayerDbId[playerid]);
        return 1;
    }
    if(dialogid==FE_ARMOR_STOCK)
    {
        if(!response)
        {
            return FE_BackToConfig(playerid);
        }
        if(!FE_Authorized(playerid,"armor.manage")||!IsNumeric(inputtext))
            return Error(playerid,"Masukkan jumlah armor yang valid.");
        return FE_SaveArmorStock(playerid,strval(inputtext));
    }
    if(dialogid==FE_WEAPON_AMMO)
    {
        if(!response) return FactionEditor_ShowStorageMenu(playerid,FE_Faction[playerid]);
        if(!FE_Authorized(playerid,"weapon.manage"))
            return Error(playerid,"Permission weapon.manage diperlukan.");
        if(!IsNumeric(inputtext)) return Error(playerid,"Ammo harus berupa angka.");
        return FE_SaveWeaponConfig(playerid,strval(inputtext));
    }
    if(dialogid==FE_STORAGE_ADD)
    {
        if(!response) return FactionEditor_ShowStorageMenu(playerid,FE_Faction[playerid]);
        if(!FE_Authorized(playerid,"storage.manage"))
            return Error(playerid,"Permission storage.manage diperlukan.");
        new itemName[48],model,itemid,query[512];
        if(!Inventory_ResolveRegistryItem(inputtext,itemName,sizeof(itemName),model,itemid))
            return Error(playerid,"Item tidak ditemukan. Gunakan ID/nama dari /itemlist.");
        mysql_format(g_SQL,query,sizeof(query),
            "INSERT INTO faction_storage_catalog(faction_id,item_type,item_key,item_model,display_name,enabled,source_table) SELECT f.id,'ITEM','%e',%d,'%e',1,'MANUAL' FROM factions f WHERE f.id=%d AND f.is_active=1 AND (%d>=5 OR Faction_HasPermission(f.id,%d,'storage.manage')=1) ON DUPLICATE KEY UPDATE item_model=VALUES(item_model),display_name=VALUES(display_name),enabled=1,source_table='MANUAL'",
            itemName,model,itemName,FE_Faction[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
        mysql_tquery(g_SQL,query,"FactionEditor_OnStorageSaved","dd",playerid,FE_PlayerDbId[playerid]);
        return 1;
    }
    if(dialogid==FE_STORAGE_ITEMS)
    {
        if(!response||!FE_StorageCount[playerid]) return FactionEditor_ShowStorageMenu(playerid,FE_Faction[playerid]);
        if(!FE_Authorized(playerid,"storage.manage")||
            listitem<0||listitem>=FE_StorageCount[playerid]) return Error(playerid,"Item Storage tidak valid.");
        new query[256];
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_storage_catalog SET enabled=1-enabled WHERE faction_id=%d AND item_type='%e' AND item_key='%e' AND (%d>=5 OR Faction_HasPermission(faction_id,%d,'storage.manage')=1)",
            FE_Faction[playerid],FE_StorageType[playerid][listitem],FE_StorageKey[playerid][listitem],pData[playerid][pAdmin],pData[playerid][pFactionRank]);
        mysql_tquery(g_SQL,query,"FactionEditor_OnStorageSaved","dd",playerid,FE_PlayerDbId[playerid]);
        return 1;
    }
    return 0;
}
forward FE_OnLockerCatSaved(playerid,playerdbid);
public FE_OnLockerCatSaved(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_PlayerDbId[playerid]!=playerdbid||!FE_Authorized(playerid,"locker.category.manage")) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Kategori Locker gagal diperbarui.");
    Info(playerid,"Kategori Locker diperbarui.");
    return FE_ShowLockerCats(playerid,FE_Faction[playerid]);
}
forward FactionEditor_OnStorageSaved(playerid,playerdbid);
public FactionEditor_OnStorageSaved(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FE_PlayerDbId[playerid]!=playerdbid||!FE_Authorized(playerid,"storage.manage")||FE_Faction[playerid]<1) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Pengaturan Storage gagal disimpan.");
    Info(playerid,"Katalog Storage diperbarui.");
    return FactionEditor_ShowStorageMenu(playerid,FE_Faction[playerid]);
}
