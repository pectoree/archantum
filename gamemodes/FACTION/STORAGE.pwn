// Deposit-only general faction storage.
// Weapons and armor remain separate locker categories; general items cannot be withdrawn here.
#define FS_ITEM_LIST 31040
#define FS_ITEM_AMOUNT 31041
#define FS_MAIN_MENU 31042
#define FS_WEAPON_LIST 31043
#define FS_MAX_ITEMS 64

new FS_Faction[MAX_PLAYERS];
new FS_PlayerDbId[MAX_PLAYERS];
new FS_ItemCount[MAX_PLAYERS];
new FS_ItemType[MAX_PLAYERS][FS_MAX_ITEMS][32];
new FS_ItemKey[MAX_PLAYERS][FS_MAX_ITEMS][48];
new FS_ItemModel[MAX_PLAYERS][FS_MAX_ITEMS];
new FS_ItemWeight[MAX_PLAYERS][FS_MAX_ITEMS];
new FS_ItemStock[MAX_PLAYERS][FS_MAX_ITEMS];
new FS_StoredStock[MAX_PLAYERS][FS_MAX_ITEMS];
new FS_SelectedItem[MAX_PLAYERS];
new FS_StorageWeight[MAX_PLAYERS];
new FS_StorageCapacity[MAX_PLAYERS];
new Float:FS_PointX[MAX_PLAYERS],Float:FS_PointY[MAX_PLAYERS],Float:FS_PointZ[MAX_PLAYERS];
new FS_PointWorld[MAX_PLAYERS],FS_PointInterior[MAX_PLAYERS];
new bool:FS_Pending[MAX_PLAYERS];
new FS_Query[1024];

stock FactionStorage_OpenItems(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pFaction]<1)
        return Error(playerid,"Kamu harus login sebagai anggota faction.");
    if(!pData[playerid][pOnDuty])
        return Error(playerid,"Kamu harus On Duty untuk menyetor item faction.");
    if(FS_Pending[playerid]||InventoryTransferBusy[playerid])
        return Error(playerid,"Transaksi inventory sedang berjalan.");

    if(FS_PlayerDbId[playerid]!=pData[playerid][pID])
        FS_Pending[playerid]=false;
    FS_Faction[playerid]=pData[playerid][pFaction];
    FS_PlayerDbId[playerid]=pData[playerid][pID];
    new Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,FS_Query,sizeof(FS_Query),
        "SELECT posx,posy,posz,world,interior FROM faction_points WHERE faction_id=%d AND point_type IN ('storage','locker') AND world=%d AND interior=%d AND POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2)<=64.0 ORDER BY POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2) LIMIT 1",
        FS_Faction[playerid],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z,x,y,z);
    mysql_tquery(g_SQL,FS_Query,"FactionStorage_OnStoragePoint","dd",playerid,FS_PlayerDbId[playerid]);
    return 1;
}
forward FactionStorage_OnStoragePoint(playerid,playerdbid);
public FactionStorage_OnStoragePoint(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FS_PlayerDbId[playerid]!=playerdbid||pData[playerid][pFaction]!=FS_Faction[playerid]) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memeriksa Storage Point.");
    if(!cache_num_rows()) return Error(playerid,"Kamu harus berada di Faction Storage Point.");
    cache_get_value_name_float(0,"posx",FS_PointX[playerid]);
    cache_get_value_name_float(0,"posy",FS_PointY[playerid]);
    cache_get_value_name_float(0,"posz",FS_PointZ[playerid]);
    cache_get_value_name_int(0,"world",FS_PointWorld[playerid]);
    cache_get_value_name_int(0,"interior",FS_PointInterior[playerid]);
    if(!FactionStorage_IsAtPoint(playerid))
        return Error(playerid,"Kamu harus berada di Faction Storage Point.");
    mysql_format(g_SQL,FS_Query,sizeof(FS_Query),
        "SELECT Faction_HasPermission(%d,%d,'locker.items') AS allowed",
        FS_Faction[playerid],pData[playerid][pFactionRank]);
    mysql_tquery(g_SQL,FS_Query,"FactionStorage_OnOpenPermission","dddd",
        playerid,playerdbid,FS_Faction[playerid],pData[playerid][pFactionRank]);
    return 1;
}
stock FactionStorage_IsAtPoint(playerid)
{
    if(!IsPlayerConnected(playerid)||FS_Faction[playerid]<1||
        GetPlayerVirtualWorld(playerid)!=FS_PointWorld[playerid]||
        GetPlayerInterior(playerid)!=FS_PointInterior[playerid]) return 0;
    return IsPlayerInRangeOfPoint(playerid,8.0,
        FS_PointX[playerid],FS_PointY[playerid],FS_PointZ[playerid]);
}
forward FactionStorage_OnOpenPermission(playerid,playerdbid,factionid,ranklevel);
public FactionStorage_OnOpenPermission(playerid,playerdbid,factionid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        pData[playerid][pFaction]!=factionid||pData[playerid][pFactionRank]!=ranklevel||
        FS_PlayerDbId[playerid]!=playerdbid||FS_Faction[playerid]!=factionid) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows())
        return Error(playerid,"Gagal memvalidasi akses Faction Storage.");
    new allowed;
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed) return Error(playerid,"Rank kamu tidak memiliki permission locker.items.");
    if(!pData[playerid][pOnDuty]||!FactionStorage_IsAtPoint(playerid))
        return Error(playerid,"Kamu harus tetap On Duty di Faction Storage Point.");
    return ShowPlayerDialog(playerid,FS_MAIN_MENU,DIALOG_STYLE_LIST,"Faction Storage","Weapons / Armor\nItems","Open","Close");
}

stock FactionStorage_ShowWeapons(playerid)
{
    if(!FactionStorage_IsAtPoint(playerid)||!pData[playerid][pOnDuty]||
        pData[playerid][pFaction]!=FS_Faction[playerid]||pData[playerid][pID]!=FS_PlayerDbId[playerid])
        return Error(playerid,"Sesi atau lokasi Faction Storage tidak valid.");
    mysql_format(g_SQL,FS_Query,sizeof(FS_Query),
        "SELECT s.item_type,s.item_key,s.quantity,COALESCE(w.ammo_per_take,0) AS ammo FROM faction_storage s LEFT JOIN faction_weapon_settings w ON w.faction_id=s.faction_id AND w.weapon_id=CAST(s.item_key AS UNSIGNED) WHERE s.faction_id=%d AND s.item_type IN ('WEAPON','ARMOR') AND s.quantity>0 ORDER BY s.item_type,s.item_key LIMIT 64",
        FS_Faction[playerid]);
    mysql_tquery(g_SQL,FS_Query,"FactionStorage_OnWeapons","dd",playerid,FS_PlayerDbId[playerid]);
    return 1;
}
forward FactionStorage_OnWeapons(playerid,playerdbid);
public FactionStorage_OnWeapons(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FS_PlayerDbId[playerid]!=playerdbid||pData[playerid][pFaction]!=FS_Faction[playerid]||
        !pData[playerid][pOnDuty]||!FactionStorage_IsAtPoint(playerid)) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat stok weapon dan armor.");
    new list[4096],line[144],type[32],key[48],qty,ammo,rows=cache_num_rows();
    format(list,sizeof(list),"TYPE\tITEM\tSTOCK\tAMMO / TAKE\n");
    for(new i;i<rows&&i<64;i++)
    {
        cache_get_value_name(i,"item_type",type,sizeof(type));
        cache_get_value_name(i,"item_key",key,sizeof(key));
        cache_get_value_name_int(i,"quantity",qty);
        cache_get_value_name_int(i,"ammo",ammo);
        format(line,sizeof(line),"%s\t%s\t%d\t%d\n",type,key,qty,ammo);
        strcat(list,line,sizeof(list));
    }
    if(!rows) return ShowPlayerDialog(playerid,FS_WEAPON_LIST,DIALOG_STYLE_MSGBOX,
        "Faction Storage - Weapons / Armor","Belum ada weapon atau armor di storage.","Back","");
    strcat(list,"\nPengambilan weapon/armor melalui /locker sesuai permission.");
    return ShowPlayerDialog(playerid,FS_WEAPON_LIST,DIALOG_STYLE_MSGBOX,
        "Faction Storage - Weapons / Armor",list,"Back","");
}

stock FactionStorage_LoadCatalog(playerid)
{
    if(!IsPlayerConnected(playerid)||FS_Faction[playerid]<1||
        FS_PlayerDbId[playerid]!=pData[playerid][pID]||
        pData[playerid][pFaction]!=FS_Faction[playerid]||!pData[playerid][pOnDuty]||
        !FactionStorage_IsAtPoint(playerid))
        return Error(playerid,"Sesi Faction Storage sudah tidak berlaku.");
    mysql_format(g_SQL,FS_Query,sizeof(FS_Query),
        "SELECT c.item_type,c.item_key,c.item_model,COALESCE(s.quantity,0) AS stored_quantity,f.storage_max,COALESCE((SELECT SUM(x.quantity*x.unit_weight) FROM faction_storage x WHERE x.faction_id=f.id AND x.quantity>0),0) AS storage_weight FROM faction_storage_catalog c JOIN factions f ON f.id=c.faction_id LEFT JOIN faction_storage s ON s.faction_id=c.faction_id AND s.item_type=c.item_type AND s.item_key=c.item_key WHERE c.faction_id=%d AND c.enabled=1 AND f.is_active=1 AND c.item_type NOT IN ('WEAPON','AMMO','ARMOR') ORDER BY c.item_type,c.display_name,c.item_key LIMIT %d",
        FS_Faction[playerid],FS_MAX_ITEMS);
    mysql_tquery(g_SQL,FS_Query,"FactionStorage_OnCatalog","dd",playerid,FS_PlayerDbId[playerid]);
    return 1;
}
forward FactionStorage_OnCatalog(playerid,playerdbid);
public FactionStorage_OnCatalog(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FS_PlayerDbId[playerid]!=playerdbid||pData[playerid][pFaction]!=FS_Faction[playerid]) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat katalog Faction Storage.");
    if(!pData[playerid][pOnDuty]||!FactionStorage_IsAtPoint(playerid))
        return Error(playerid,"Kamu harus tetap berada di Faction Storage Point.");

    new rows=cache_num_rows(),list[4096],line[192],type[32],key[48];
    FS_ItemCount[playerid]=0;
    FS_StorageWeight[playerid]=0;
    FS_StorageCapacity[playerid]=0;
    format(list,sizeof(list),"TYPE\tITEM\tINVENTORY\tWEIGHT\tSTORED\n");
    if(rows>0)
    {
        cache_get_value_name_int(0,"storage_max",FS_StorageCapacity[playerid]);
        cache_get_value_name_int(0,"storage_weight",FS_StorageWeight[playerid]);
    }
    for(new i;i<rows&&i<FS_MAX_ITEMS;i++)
    {
        cache_get_value_name(i,"item_type",type,sizeof(type));
        cache_get_value_name(i,"item_key",key,sizeof(key));
        if(!Inventory_IsKnownItem(key)) continue;
        new model,stored,available,weight;
        cache_get_value_name_int(i,"item_model",model);
        cache_get_value_name_int(i,"stored_quantity",stored);
        available=Inventory_Count(playerid,key);
        weight=Inventory_GetItemWeight(key);
        if(weight<0) weight=0;
        format(FS_ItemType[playerid][FS_ItemCount[playerid]],32,"%s",type);
        format(FS_ItemKey[playerid][FS_ItemCount[playerid]],48,"%s",key);
        FS_ItemModel[playerid][FS_ItemCount[playerid]]=model;
        FS_ItemWeight[playerid][FS_ItemCount[playerid]]=weight;
        FS_ItemStock[playerid][FS_ItemCount[playerid]]=available;
        FS_StoredStock[playerid][FS_ItemCount[playerid]]=stored;
        format(line,sizeof(line),"%s\t%s\t%d\t%d g\t%d\n",type,key,available,weight,stored);
        strcat(list,line,sizeof(list));
        FS_ItemCount[playerid]++;
    }
    if(!FS_ItemCount[playerid])
        return ShowPlayerDialog(playerid,FS_WEAPON_LIST,DIALOG_STYLE_MSGBOX,"Faction Storage - Items",
            "Tidak ada item katalog yang sedang kamu bawa untuk disetor.","Back","");
    new title[96];
    format(title,sizeof(title),"Faction Storage - Deposit Only (%d.%03d / %d.%03d kg)",
        FS_StorageWeight[playerid]/1000,FS_StorageWeight[playerid]%1000,
        FS_StorageCapacity[playerid]/1000,FS_StorageCapacity[playerid]%1000);
    return ShowPlayerDialog(playerid,FS_ITEM_LIST,DIALOG_STYLE_TABLIST_HEADERS,
        title,list,"Deposit","Close");
}
stock FactionStorage_ShowAmount(playerid,index)
{
    if(index<0||index>=FS_ItemCount[playerid]) return Error(playerid,"Pilihan item Storage tidak valid.");
    if(!FactionStorage_IsAtPoint(playerid)||
        !pData[playerid][pOnDuty]||pData[playerid][pFaction]!=FS_Faction[playerid]||
        pData[playerid][pID]!=FS_PlayerDbId[playerid])
        return Error(playerid,"Kamu harus tetap berada di Faction Storage Point.");
    if(Inventory_Count(playerid,FS_ItemKey[playerid][index])<1)
        return Error(playerid,"Item tersebut sudah tidak tersedia di inventory.");
    FS_SelectedItem[playerid]=index;
    new prompt[192];
    format(prompt,sizeof(prompt),
        "Item: %s\nInventory tersedia: %d\nBerat per item: %d gram\nMasukkan jumlah yang ingin disetor:",
        FS_ItemKey[playerid][index],Inventory_Count(playerid,FS_ItemKey[playerid][index]),
        FS_ItemWeight[playerid][index]);
    return ShowPlayerDialog(playerid,FS_ITEM_AMOUNT,DIALOG_STYLE_INPUT,
        "Deposit Faction Item",prompt,"Deposit","Cancel");
}

stock FS_ApplyInventoryRemoval(playerid,item[],amount)
{
    new slot=Inventory_GetItemID(playerid,item);
    if(slot<0||amount<1||InventoryData[playerid][slot][invQuantity]<amount) return 0;
    new remaining=InventoryData[playerid][slot][invQuantity]-amount;
    if(remaining<1)
    {
        InventoryData[playerid][slot][invExists]=false;
        InventoryData[playerid][slot][invModel]=0;
        InventoryData[playerid][slot][invQuantity]=0;
        InventoryData[playerid][slot][invID]=0;
        strpack(InventoryData[playerid][slot][invItem],"",32 char);
    }
    else InventoryData[playerid][slot][invQuantity]=remaining;
    return 1;
}

stock FactionStorage_DepositItem(playerid,index,amount)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pFaction]!=FS_Faction[playerid]||
        pData[playerid][pID]!=FS_PlayerDbId[playerid]||!pData[playerid][pOnDuty]||
        !FactionStorage_IsAtPoint(playerid))
        return Error(playerid,"Sesi atau lokasi Faction Storage tidak valid.");
    if(index<0||index>=FS_ItemCount[playerid]||amount<1||
        amount>Inventory_Count(playerid,FS_ItemKey[playerid][index]))
        return Error(playerid,"Jumlah item tidak valid atau inventory tidak mencukupi.");
    if(FS_Pending[playerid]||InventoryTransferBusy[playerid])
        return Error(playerid,"Transaksi inventory sedang berjalan.");
    if(!Inventory_IsKnownItem(FS_ItemKey[playerid][index]))
        return Error(playerid,"Item tidak terdaftar dalam inventory.");

    FS_Pending[playerid]=true;
    InventoryTransferBusy[playerid]=true;
    mysql_format(g_SQL,FS_Query,sizeof(FS_Query),
        "SELECT Faction_HasPermission(%d,%d,'locker.items') AS allowed",
        FS_Faction[playerid],pData[playerid][pFactionRank]);
    mysql_tquery(g_SQL,FS_Query,"FS_OnDepositPermission","ddddd",
        playerid,FS_PlayerDbId[playerid],FS_Faction[playerid],pData[playerid][pFactionRank],amount);
    return 1;
}
forward FS_OnDepositPermission(playerid,playerdbid,factionid,ranklevel,amount);
public FS_OnDepositPermission(playerid,playerdbid,factionid,ranklevel,amount)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FS_PlayerDbId[playerid]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows())
    {
        FS_Pending[playerid]=false;
        InventoryTransferBusy[playerid]=false;
        return Error(playerid,"Gagal memvalidasi permission deposit Faction Storage.");
    }
    new allowed;
    cache_get_value_name_int(0,"allowed",allowed);
    new index=FS_SelectedItem[playerid];
    if(!allowed||index<0||index>=FS_ItemCount[playerid]||
        pData[playerid][pFaction]!=factionid||pData[playerid][pFactionRank]!=ranklevel||
        !pData[playerid][pOnDuty]||
        !FactionStorage_IsAtPoint(playerid)||
        amount<1||amount>Inventory_Count(playerid,FS_ItemKey[playerid][index]))
    {
        FS_Pending[playerid]=false;
        InventoryTransferBusy[playerid]=false;
        return Error(playerid,"Akses, lokasi, atau jumlah item berubah. Deposit dibatalkan.");
    }
    mysql_format(g_SQL,FS_Query,sizeof(FS_Query),
        "CALL Faction_DepositStorageItem(%d,%d,'%e','%e',%d,%d)",
        factionid,playerdbid,FS_ItemType[playerid][index],FS_ItemKey[playerid][index],
        amount,FS_ItemWeight[playerid][index]);
    mysql_tquery(g_SQL,FS_Query,"FactionStorage_OnDeposited","ddddd",
        playerid,playerdbid,factionid,index,amount);
    return 1;
}
forward FactionStorage_OnDeposited(playerid,playerdbid,factionid,index,amount);
public FactionStorage_OnDeposited(playerid,playerdbid,factionid,index,amount)
{
    if(playerid<0||playerid>=MAX_PLAYERS||
        !IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FS_PlayerDbId[playerid]!=playerdbid) return 1;
    FS_Pending[playerid]=false;
    InventoryTransferBusy[playerid]=false;
    if(mysql_errno(g_SQL)) return Error(playerid,"Deposit gagal diproses database. Periksa server log.");

    new success,reason,stored,weight;
    if(cache_num_rows())
    {
        cache_get_value_name_int(0,"success",success);
        cache_get_value_name_int(0,"reason",reason);
        cache_get_value_name_int(0,"stored_quantity",stored);
        cache_get_value_name_int(0,"storage_weight",weight);
    }
    if(!success)
    {
        if(reason==1) return Error(playerid,"Item tidak terdaftar atau tidak diaktifkan pada katalog Faction Storage.");
        if(reason==2) return Error(playerid,"Jumlah item pada inventory tidak mencukupi.");
        if(reason==3) return Error(playerid,"Kapasitas berat Faction Storage tidak mencukupi.");
        if(reason==4) return Error(playerid,"Slot Faction Storage penuh.");
        return Error(playerid,"Faction tidak aktif atau transaksi deposit tidak valid.");
    }
    if(!FS_ApplyInventoryRemoval(playerid,FS_ItemKey[playerid][index],amount))
    {
        printf("[FACTION STORAGE] committed deposit but memory inventory sync failed player=%d dbid=%d item=%s amount=%d",
            playerid,playerdbid,FS_ItemKey[playerid][index],amount);
        mysql_format(g_SQL,FS_Query,sizeof(FS_Query),
            "SELECT * FROM inventory WHERE ID=%d ORDER BY invID LIMIT %d",playerdbid,MAX_INVENTORY);
        mysql_tquery(g_SQL,FS_Query,"LoadPlayerItems","d",playerid);
        return Error(playerid,"Deposit tersimpan. Inventory disinkronkan ulang.");
    }
    FS_StorageWeight[playerid]=weight;
    SendClientMessageEx(playerid,COLOR_WHITEP,"%d %s berhasil disetor ke Faction Storage. Total tersimpan: %d.",
        amount,FS_ItemKey[playerid][index],stored);
    FactionCore_Log(factionid,playerdbid,"STORAGE_DEPOSIT",FS_ItemKey[playerid][index]);
    return FactionStorage_LoadCatalog(playerid);
}

stock FactionStorage_OnDisconnect(playerid)
{
    if(playerid<0||playerid>=MAX_PLAYERS) return 0;
    FS_Pending[playerid]=false;
    FS_Faction[playerid]=0;
    FS_PlayerDbId[playerid]=0;
    FS_ItemCount[playerid]=0;
    FS_StorageWeight[playerid]=0;
    FS_StorageCapacity[playerid]=0;
    InventoryTransferBusy[playerid]=false;
    return 1;
}

CMD:fstorage(playerid,params[])
{
    #pragma unused params
    return FactionStorage_OpenItems(playerid);
}

stock FactionStorage_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==FS_MAIN_MENU)
    {
        if(!response) return 1;
        if(listitem==0) return FactionStorage_ShowWeapons(playerid);
        if(listitem==1) return FactionStorage_LoadCatalog(playerid);
        return 1;
    }
    if(dialogid==FS_WEAPON_LIST)
    {
        if(response) return ShowPlayerDialog(playerid,FS_MAIN_MENU,DIALOG_STYLE_LIST,"Faction Storage","Weapons / Armor\nItems","Open","Close");
        return 1;
    }
    if(dialogid==FS_ITEM_LIST)
    {
        if(!response) return ShowPlayerDialog(playerid,FS_MAIN_MENU,DIALOG_STYLE_LIST,"Faction Storage","Weapons / Armor\nItems","Open","Close");
        if(listitem<0||listitem>=FS_ItemCount[playerid]) return Error(playerid,"Pilihan item Storage tidak valid.");
        return FactionStorage_ShowAmount(playerid,listitem);
    }
    if(dialogid==FS_ITEM_AMOUNT)
    {
        if(!response) return FactionStorage_LoadCatalog(playerid);
        if(!IsNumeric(inputtext)) return Error(playerid,"Jumlah harus berupa angka.");
        new amount=strval(inputtext);
        return FactionStorage_DepositItem(playerid,FS_SelectedItem[playerid],amount);
    }
    return 0;
}
