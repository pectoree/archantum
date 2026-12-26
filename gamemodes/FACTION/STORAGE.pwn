// Shared faction stock storage used by tables and locker categories.
#define FS_MENU 62100
#define FS_ITEM_LIST 62101
#define FS_ITEM_AMOUNT 62102

#define FS_MAX_ITEMS 64

new FS_Faction[MAX_PLAYERS];
new FS_PlayerDbId[MAX_PLAYERS];
new FS_ItemCount[MAX_PLAYERS];
new FS_ItemType[MAX_PLAYERS][FS_MAX_ITEMS][32];
new FS_ItemKey[MAX_PLAYERS][FS_MAX_ITEMS][48];
new FS_ItemModel[MAX_PLAYERS][FS_MAX_ITEMS];
new Float:FS_ItemWeight[MAX_PLAYERS][FS_MAX_ITEMS];
new FS_ItemStock[MAX_PLAYERS][FS_MAX_ITEMS];
new FS_SelectedItem[MAX_PLAYERS];
new bool:FS_Pending[MAX_PLAYERS];
new FS_Query[1024];

stock FactionStorage_OpenItems(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pFaction]<1)
        return Error(playerid,"Kamu harus menjadi anggota faction untuk membuka Storage.");
    if(!pData[playerid][pOnDuty])
        return Error(playerid,"Kamu harus On Duty untuk mengambil stok faction.");
    if(FS_Pending[playerid]) return Error(playerid,"Permintaan Storage sebelumnya masih diproses.");
    FS_Faction[playerid]=pData[playerid][pFaction];
    FS_PlayerDbId[playerid]=pData[playerid][pID];
    return ShowPlayerDialog(playerid,FS_MENU,DIALOG_STYLE_LIST,"Faction Locker - Items",
        "Faction Stock Items\nLegacy Slot Storage","Select","Close");
}
stock FactionStorage_LoadItems(playerid)
{
    if(FS_Faction[playerid]<1||FS_PlayerDbId[playerid]!=pData[playerid][pID]) return Error(playerid,"Sesi Storage tidak valid.");
    mysql_format(g_SQL,FS_Query,sizeof(FS_Query),
        "SELECT s.item_type,s.item_key,s.quantity,s.unit_weight,COALESCE(c.item_model,0) AS item_model FROM faction_storage s JOIN faction_storage_catalog c ON c.faction_id=s.faction_id AND c.item_type=s.item_type AND c.item_key=s.item_key AND c.enabled=1 WHERE s.faction_id=%d AND s.quantity>0 AND s.item_type NOT IN ('WEAPON','AMMO','ARMOR') ORDER BY s.item_type,s.item_key LIMIT %d",
        FS_Faction[playerid],FS_MAX_ITEMS);
    mysql_tquery(g_SQL,FS_Query,"FactionStorage_OnItems","dd",playerid,FS_PlayerDbId[playerid]);
    return 1;
}
forward FactionStorage_OnItems(playerid,playerdbid);
public FactionStorage_OnItems(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||FS_PlayerDbId[playerid]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat stok Storage faction.");
    new rows=cache_num_rows(),list[4096],line[160];
    FS_ItemCount[playerid]=0;
    format(list,sizeof(list),"TYPE\tITEM\tSTOCK\n");
    for(new i;i<rows&&i<FS_MAX_ITEMS;i++)
    {
        cache_get_value_name(i,"item_type",FS_ItemType[playerid][i],32);
        cache_get_value_name(i,"item_key",FS_ItemKey[playerid][i],48);
        cache_get_value_name_int(i,"quantity",FS_ItemStock[playerid][i]);
        cache_get_value_name_int(i,"item_model",FS_ItemModel[playerid][i]);
        cache_get_value_name_float(i,"unit_weight",FS_ItemWeight[playerid][i]);
        format(line,sizeof(line),"%s\t%s\t%d\n",
            FS_ItemType[playerid][i],FS_ItemKey[playerid][i],FS_ItemStock[playerid][i]);
        strcat(list,line,sizeof(list));
        FS_ItemCount[playerid]++;
    }
    if(!FS_ItemCount[playerid]) return Error(playerid,"Tidak ada item tersedia pada Faction Storage.");
    return ShowPlayerDialog(playerid,FS_ITEM_LIST,DIALOG_STYLE_TABLIST_HEADERS,
        "Faction Storage - Stock Items",list,"Take","Back");
}
stock FactionStorage_TakeItem(playerid,index,amount)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        FS_Faction[playerid]<1||FS_Faction[playerid]!=pData[playerid][pFaction]||
        FS_PlayerDbId[playerid]!=pData[playerid][pID]||!pData[playerid][pOnDuty])
        return Error(playerid,"Sesi Storage tidak valid atau kamu sudah Off Duty.");
    if(FS_Pending[playerid]) return Error(playerid,"Permintaan Storage sebelumnya masih diproses.");
    if(index<0||index>=FS_ItemCount[playerid]||amount<1||amount>FS_ItemStock[playerid][index])
        return Error(playerid,"Jumlah atau item Storage tidak valid.");
    if(!Inventory_IsKnownItem(FS_ItemKey[playerid][index]))
        return Error(playerid,"Item ini belum terdaftar pada inventory. Atur item di /editfaction.");
    FS_SelectedItem[playerid]=index;
    FS_Pending[playerid]=true;
    mysql_format(g_SQL,FS_Query,sizeof(FS_Query),
        "SELECT Faction_HasPermission(%d,%d,'locker.items') AS allowed",
        FS_Faction[playerid],pData[playerid][pFactionRank]);
    mysql_tquery(g_SQL,FS_Query,"FactionStorage_OnTakePermission","dddd",
        playerid,FS_PlayerDbId[playerid],index,amount);
    return 1;
}
forward FactionStorage_OnTakePermission(playerid,playerdbid,index,amount);
public FactionStorage_OnTakePermission(playerid,playerdbid,index,amount)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FS_PlayerDbId[playerid]!=playerdbid)
    {
        FS_Pending[playerid]=false;
        return 1;
    }
    if(mysql_errno(g_SQL)||!cache_num_rows())
    {
        FS_Pending[playerid]=false;
        return Error(playerid,"Gagal memvalidasi permission Storage faction.");
    }
    new allowed;
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed||FS_Faction[playerid]!=pData[playerid][pFaction]||
        !pData[playerid][pOnDuty]||index<0||index>=FS_ItemCount[playerid])
    {
        FS_Pending[playerid]=false;
        return Error(playerid,"Akses Storage tidak tersedia atau sesi faction berubah.");
    }
    mysql_format(g_SQL,FS_Query,sizeof(FS_Query),
        "CALL Faction_TakeStorageItem(%d,'%e','%e',%d,%d)",
        FS_Faction[playerid],FS_ItemType[playerid][index],FS_ItemKey[playerid][index],amount,playerdbid);
    mysql_tquery(g_SQL,FS_Query,"FactionStorage_OnItemTaken","dddddd",
        playerid,playerdbid,index,amount,FS_Faction[playerid],pData[playerid][pFactionRank]);
    return 1;
}
forward FactionStorage_OnItemTaken(playerid,playerdbid,index,amount,factionid,ranklevel);
public FactionStorage_OnItemTaken(playerid,playerdbid,index,amount,factionid,ranklevel)
{
    if(!FS_Pending[playerid]||index<0||index>=FS_MAX_ITEMS) return 1;
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FS_PlayerDbId[playerid]!=playerdbid)
    {
        mysql_format(g_SQL,FS_Query,sizeof(FS_Query),
            "CALL Faction_ReturnStorageItem(%d,'%e','%e',%d,%f)",
            factionid,FS_ItemType[playerid][index],FS_ItemKey[playerid][index],amount,FS_ItemWeight[playerid][index]);
        mysql_tquery(g_SQL,FS_Query);
        FS_Pending[playerid]=false;
        return 1;
    }
    if(mysql_errno(g_SQL))
    {
        FS_Pending[playerid]=false;
        return Error(playerid,"Proses pengambilan Storage gagal. Periksa MySQL log.");
    }
    new success;
    if(cache_num_rows()) cache_get_value_name_int(0,"success",success);
    if(!success)
    {
        FS_Pending[playerid]=false;
        return Error(playerid,"Stok item faction tidak mencukupi.");
    }
    if(pData[playerid][pFaction]!=factionid||pData[playerid][pFactionRank]!=ranklevel||
        !pData[playerid][pOnDuty]||FS_Faction[playerid]!=factionid)
    {
        mysql_format(g_SQL,FS_Query,sizeof(FS_Query),
            "CALL Faction_ReturnStorageItem(%d,'%e','%e',%d,%f)",
            factionid,FS_ItemType[playerid][index],FS_ItemKey[playerid][index],amount,FS_ItemWeight[playerid][index]);
        mysql_tquery(g_SQL,FS_Query);
        FS_Pending[playerid]=false;
        return Error(playerid,"Status faction berubah. Stok telah dikembalikan ke Storage.");
    }
    if(Inventory_Add(playerid,FS_ItemKey[playerid][index],FS_ItemModel[playerid][index],amount)==-1)
    {
        mysql_format(g_SQL,FS_Query,sizeof(FS_Query),
            "CALL Faction_ReturnStorageItem(%d,'%e','%e',%d,%f)",
            factionid,FS_ItemType[playerid][index],FS_ItemKey[playerid][index],amount,FS_ItemWeight[playerid][index]);
        mysql_tquery(g_SQL,FS_Query);
        FS_Pending[playerid]=false;
        return Error(playerid,"Inventory penuh. Stok item dikembalikan ke Storage faction.");
    }
    FS_Pending[playerid]=false;
    Info(playerid,"%d %s berhasil diambil dari Faction Storage.",amount,FS_ItemKey[playerid][index]);
    FactionCore_Log(factionid,playerdbid,"STORAGE_TAKE",FS_ItemKey[playerid][index]);
    return FactionStorage_LoadItems(playerid);
}
stock FactionStorage_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==FS_MENU)
    {
        if(!response) return 1;
        if(listitem==0) return FactionStorage_LoadItems(playerid);
        if(listitem==1) return ItemStorage_Open(playerid,ITEM_STORAGE_FACTION,FS_Faction[playerid]);
        return 1;
    }
    if(dialogid==FS_ITEM_LIST)
    {
        if(!response) return FactionStorage_OpenItems(playerid);
        if(listitem<0||listitem>=FS_ItemCount[playerid]) return Error(playerid,"Pilihan item Storage tidak valid.");
        FS_SelectedItem[playerid]=listitem;
        ShowPlayerDialog(playerid,FS_ITEM_AMOUNT,DIALOG_STYLE_INPUT,"Take Faction Item",
            "Masukkan jumlah item yang ingin diambil:", "Take","Cancel");
        return 1;
    }
    if(dialogid==FS_ITEM_AMOUNT)
    {
        if(!response) return FactionStorage_LoadItems(playerid);
        if(!IsNumeric(inputtext)) return Error(playerid,"Jumlah harus berupa angka.");
        return FactionStorage_TakeItem(playerid,FS_SelectedItem[playerid],strval(inputtext));
    }
    return 0;
}
