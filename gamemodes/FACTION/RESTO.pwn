// Dynamic faction restaurant food table and public food service.
#define FR_DLG_MAIN 30110
#define FR_DLG_DEPOSIT 30111
#define FR_DLG_DEPOSIT_AMOUNT 30112
#define FR_DLG_CRAFT 30113
#define FR_DLG_PUBLIC 30114
#define FR_DLG_EDIT 30115
#define FR_DLG_PRICE_LIST 30116
#define FR_DLG_PRICE 30117
#define FR_DLG_STOCK 30118
#define FR_DLG_COST_LIST 30119
#define FR_DLG_COST_INPUT 30120
#define FR_DLG_BUY_CONFIRM 30121
#define FR_MAX_RECIPES 16

new FR_Faction[MAX_PLAYERS], FR_Target[MAX_PLAYERS], FR_TargetDbId[MAX_PLAYERS];
new Float:FR_TableX[MAX_PLAYERS],Float:FR_TableY[MAX_PLAYERS],Float:FR_TableZ[MAX_PLAYERS];
new FR_TableWorld[MAX_PLAYERS],FR_TableInterior[MAX_PLAYERS];
new FR_ActorDbId[MAX_PLAYERS], FR_RecipeCount[MAX_PLAYERS];
new FR_ConfigIds[MAX_PLAYERS][FR_MAX_RECIPES];
new FR_RecipeKeys[MAX_PLAYERS][FR_MAX_RECIPES][32];
new FR_RecipeNames[MAX_PLAYERS][FR_MAX_RECIPES][48];
new FR_RecipeItems[MAX_PLAYERS][FR_MAX_RECIPES][32];
new FR_RecipeModels[MAX_PLAYERS][FR_MAX_RECIPES];
new FR_RecipeQty[MAX_PLAYERS][FR_MAX_RECIPES];
new FR_RecipePrice[MAX_PLAYERS][FR_MAX_RECIPES];
new FR_DepositItem[MAX_PLAYERS][32];
new FR_EditFaction[MAX_PLAYERS], FR_SelectedRecipe[MAX_PLAYERS][32];
new bool:FR_BuyPending[MAX_PLAYERS];
new bool:FR_PermPending[MAX_PLAYERS];
new bool:FR_ConfirmedPurchase[MAX_PLAYERS],FR_ConfirmActor[MAX_PLAYERS],FR_ConfirmActorDb[MAX_PLAYERS];
new FR_ConfirmBuyerDb[MAX_PLAYERS],FR_ConfirmFaction[MAX_PLAYERS],FR_ConfirmRank[MAX_PLAYERS],FR_ConfirmIndex[MAX_PLAYERS];
new FR_PermDbId[MAX_PLAYERS],FR_PermFaction[MAX_PLAYERS],FR_PermRank[MAX_PLAYERS],FR_PermTarget[MAX_PLAYERS],FR_PermListItem[MAX_PLAYERS];

stock FactionResto_IsMember(playerid)
{
    return pData[playerid][pFaction]>0 && Faction_IsType(playerid,"RESTO");
}

stock FactionResto_InventoryConsume(playerid,item[],amount)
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

CMD:setfoodtable(playerid,params[])
{
    #pragma unused params
    return Error(playerid,"Pengaturan point dan resep sekarang hanya melalui /editfaction.");
}
forward FactionResto_OnPointSaved(playerid,dbid);
public FactionResto_OnPointSaved(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(cache_affected_rows()>0) Info(playerid,"Food Table RESTO berhasil dibuat atau dipindahkan.");
    else Error(playerid,"Faction RESTO tidak ditemukan.");
    return 1;
}

CMD:editfoodtable(playerid,params[])
{
    #pragma unused params
    return Error(playerid,"Pengaturan point dan resep sekarang hanya melalui /editfaction.");
}
forward FR_OnEditAccess(playerid,playerdbid,factionid);
public FR_OnEditAccess(playerid,playerdbid,factionid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||pData[playerid][pFaction]!=factionid) return 1;
    new allowed;
    if(!cache_num_rows()) return Error(playerid,"Permission locker belum tersedia.");
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed) return Error(playerid,"Rank kamu tidak memiliki permission locker.manage.");
    FR_EditFaction[playerid]=factionid;
    ShowPlayerDialog(playerid,FR_DLG_EDIT,DIALOG_STYLE_LIST,"Edit Food Table","Move Location\nEdit Food Price\nEdit Ingredient Recipe","Select","Close");
    return 1;
}
CMD:deletefoodtable(playerid,params[])
{
    #pragma unused params
    return Error(playerid,"Pengaturan point dan resep sekarang hanya melalui /editfaction.");
}
forward FactionResto_OnPointDeleted(playerid,dbid);
public FactionResto_OnPointDeleted(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(cache_affected_rows()>0) Info(playerid,"Food Table faction berhasil dihapus.");
    else Error(playerid,"Food Table tidak ditemukan.");
    return 1;
}

alias:foodtable("ffoodtable")
CMD:foodtable(playerid,params[])
{
    #pragma unused params
    return FactionResto_OpenTable(playerid);
}
stock FactionResto_OpenTable(playerid)
{
    if(!FactionResto_IsMember(playerid)||!pData[playerid][pOnDuty])
        return Error(playerid,"Kamu harus menjadi anggota RESTO dan sedang On Duty.");
    new query[512],Float:x,Float:y,Float:z;
    GetPlayerPos(playerid,x,y,z);
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT posx,posy,posz,world,interior FROM faction_points WHERE faction_id=%d AND point_type='food_table' AND world=%d AND interior=%d AND POW(posx-(%f),2)+POW(posy-(%f),2)+POW(posz-(%f),2)<=12.25 LIMIT 1",
        pData[playerid][pFaction],GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),x,y,z);
    mysql_tquery(g_SQL,query,"FactionResto_OnTablePoint","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionResto_OnTablePoint(playerid,dbid);
public FactionResto_OnTablePoint(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(!pData[playerid][pOnDuty]||!FactionResto_IsMember(playerid)) return Error(playerid,"Status faction berubah. Buka kembali /foodtable.");
    if(!cache_num_rows()) return Error(playerid,"Kamu harus berada di point Food Table RESTO.");
    FR_Faction[playerid]=pData[playerid][pFaction];
    cache_get_value_name_float(0,"posx",FR_TableX[playerid]);
    cache_get_value_name_float(0,"posy",FR_TableY[playerid]);
    cache_get_value_name_float(0,"posz",FR_TableZ[playerid]);
    cache_get_value_name_int(0,"world",FR_TableWorld[playerid]);
    cache_get_value_name_int(0,"interior",FR_TableInterior[playerid]);
    ShowPlayerDialog(playerid,FR_DLG_MAIN,DIALOG_STYLE_LIST,"RESTO Food Table",
        "Deposit Ingredients\nCraft Food\nCheck Storage","Select","Close");
    return 1;
}

stock FactionResto_ShowDeposit(playerid)
{
    new list[512],line[112];
    format(list,sizeof(list),"Ingredient\tInventory\n");
    format(line,sizeof(line),"Ikan\t%d\n",Inventory_Count(playerid,"Ikan")); strcat(list,line);
    format(line,sizeof(line),"Kemasan Daging Sapi\t%d\n",Inventory_Count(playerid,"Kemasan Daging Sapi")); strcat(list,line);
    format(line,sizeof(line),"Water\t%d\n",Inventory_Count(playerid,"Water")); strcat(list,line);
    format(line,sizeof(line),"Milk\t%d\n",Inventory_Count(playerid,"Milk")); strcat(list,line);
    format(line,sizeof(line),"Roti\t%d\n",Inventory_Count(playerid,"Roti")); strcat(list,line);
    return ShowPlayerDialog(playerid,FR_DLG_DEPOSIT,DIALOG_STYLE_TABLIST_HEADERS,"Deposit RESTO Materials",list,"Select","Back");
}

stock FactionResto_ShowCraftList(playerid)
{
    new query[768];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT r.id,r.output_kind,r.output_key,r.storage_type,r.output_model,r.output_quantity,COALESCE(s.quantity,0) AS ready_stock,COALESCE(c.cooldown_until,0) AS cooldown_until,COALESCE(GROUP_CONCAT(CONCAT(i.item_key,' x',i.quantity,' (stock ',COALESCE(ing.quantity,0),')') ORDER BY i.item_key SEPARATOR ', '),'No ingredients') AS ingredients FROM faction_craft_recipes r LEFT JOIN faction_storage s ON s.faction_id=r.faction_id AND s.item_type=CASE r.output_kind WHEN 'ITEM' THEN r.storage_type WHEN 'WEAPON' THEN 'WEAPON' ELSE 'ARMOR' END AND s.item_key=CASE r.output_kind WHEN 'ITEM' THEN r.output_key WHEN 'WEAPON' THEN r.output_key ELSE 'ARMOR' END LEFT JOIN faction_crafting c ON c.faction_id=r.faction_id AND c.recipe_key=CONCAT('CFG',r.id) LEFT JOIN faction_craft_ingredients i ON i.recipe_id=r.id LEFT JOIN faction_storage ing ON ing.faction_id=r.faction_id AND ing.item_type=i.item_type AND ing.item_key=i.item_key WHERE r.faction_id=%d AND r.table_type='FOOD' AND r.enabled=1 GROUP BY r.id,r.output_kind,r.output_key,r.storage_type,r.output_model,r.output_quantity,s.quantity,c.cooldown_until ORDER BY r.id LIMIT %d",
        FR_Faction[playerid],FR_MAX_RECIPES);
    mysql_tquery(g_SQL,query,"FactionResto_OnCraftList","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionResto_OnCraftList(playerid,dbid);
public FactionResto_OnCraftList(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    FR_RecipeCount[playerid]=cache_num_rows();
    if(!FR_RecipeCount[playerid]) return Error(playerid,"Recipe Food Table belum tersedia.");
    new list[8192],line[768],key[32],name[48],item[32],ingredients[512],output[96];
    format(list,sizeof(list),"FOOD OUTPUT\tREADY STOCK\tREQUIRED INGREDIENTS\tCOOLDOWN\n");
    for(new i;i<FR_RecipeCount[playerid]&&i<FR_MAX_RECIPES;i++)
    {
        new model,quantity,stockCount,cooldown,recipeid,itemid;
        cache_get_value_name_int(i,"id",recipeid);
        cache_get_value_name(i,"output_key",key,sizeof(key));
        cache_get_value_name(i,"output_kind",name,sizeof(name));
        cache_get_value_name(i,"storage_type",item,sizeof(item));
        cache_get_value_name(i,"ingredients",ingredients,sizeof(ingredients));
        cache_get_value_name_int(i,"output_model",model);
        cache_get_value_name_int(i,"output_quantity",quantity);
        cache_get_value_name_int(i,"ready_stock",stockCount);
        cache_get_value_name_int(i,"cooldown_until",cooldown);
        FR_ConfigIds[playerid][i]=recipeid;
        format(FR_RecipeKeys[playerid][i],32,"%s",key);
        format(FR_RecipeNames[playerid][i],48,"%s",name);
        format(FR_RecipeItems[playerid][i],32,"%s",item);
        FR_RecipeModels[playerid][i]=model;
        FR_RecipeQty[playerid][i]=quantity;
        if(!strcmp(name,"ITEM",true))
        {
            itemid=Inventory_GetRegistryIndex(key);
            if(itemid>=0) format(output,sizeof(output),"%s (ID %d) x%d",key,itemid,quantity);
            else format(output,sizeof(output),"%s x%d",key,quantity);
        }
        else format(output,sizeof(output),"%s %s x%d",name,key,quantity);
        if(cooldown>gettime())
            format(line,sizeof(line),"%s\t%d\t%s\t%d sec\n",
                output,stockCount,ingredients,cooldown-gettime());
        else
            format(line,sizeof(line),"%s\t%d\t%s\tReady\n",
                output,stockCount,ingredients);
        strcat(list,line,sizeof(list));
    }
    ShowPlayerDialog(playerid,FR_DLG_CRAFT,DIALOG_STYLE_TABLIST_HEADERS,"Craft Food",list,"Craft","Close");
    return 1;
}

stock FactionResto_ShowStorage(playerid)
{
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT item_type,item_key,quantity,unit_weight FROM faction_storage WHERE faction_id=%d AND item_type IN ('FOOD_MATERIAL','FOOD_READY','COMPONENT') AND quantity>0 ORDER BY item_type,item_key",
        FR_Faction[playerid]);
    mysql_tquery(g_SQL,query,"FactionResto_OnStorage","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionResto_OnStorage(playerid,dbid);
public FactionResto_OnStorage(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    new rows=cache_num_rows(),list[2048],line[128],type[32],key[48];
    if(!rows) return Error(playerid,"Storage RESTO masih kosong.");
    format(list,sizeof(list),"Type\tItem\tQuantity\tWeight/unit\n");
    for(new i;i<rows;i++)
    {
        new quantity,weight;
        cache_get_value_name(i,"item_type",type,sizeof(type));
        cache_get_value_name(i,"item_key",key,sizeof(key));
        cache_get_value_name_int(i,"quantity",quantity);
        cache_get_value_name_int(i,"unit_weight",weight);
        format(line,sizeof(line),"%s\t%s\t%d\t%d g\n",type,key,quantity,weight);
        strcat(list,line);
    }
    ShowPlayerDialog(playerid,FR_DLG_STOCK,DIALOG_STYLE_TABLIST_HEADERS,"RESTO Storage",list,"Close","");
    return 1;
}

stock FactionResto_ShowPublicMenu(playerid,factionid,targetid)
{
    if(!IsPlayerConnected(playerid)||!IsPlayerConnected(targetid)||!pData[targetid][IsLoggedIn])
        return Error(playerid,"Player layanan tidak valid.");
    FR_Faction[playerid]=factionid;
    FR_Target[playerid]=targetid;
    FR_TargetDbId[playerid]=pData[targetid][pID];
    FR_ActorDbId[playerid]=pData[playerid][pID];
    FR_BuyPending[playerid]=false;
    if(SVC_StaffMode[playerid]&&!FactionServices_TargetNear(playerid,targetid))
        return Error(playerid,"Player layanan harus tetap berada di dekat petugas.");
    new query[1024];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT r.recipe_key,r.food_name,r.output_item,r.output_model,r.output_quantity,CASE WHEN COALESCE(g.price,0)>0 THEN g.price ELSE r.price END AS sale_price,COALESCE(s.quantity,0) AS stock FROM faction_food_recipes r LEFT JOIN faction_storage s ON s.faction_id=r.faction_id AND s.item_type='FOOD_READY' AND s.item_key=r.recipe_key LEFT JOIN faction_services g ON g.faction_id=r.faction_id AND g.service_code='restaurant_food' AND g.enabled=1 WHERE r.faction_id=%d AND r.active=1 AND COALESCE(s.quantity,0)>0 ORDER BY r.id LIMIT %d",
        factionid,FR_MAX_RECIPES);
    mysql_tquery(g_SQL,query,"FactionResto_OnPublicMenu","ddd",playerid,pData[playerid][pID],targetid);
    return 1;
}
forward FactionResto_OnPublicMenu(playerid,actorDbId,targetid);
public FactionResto_OnPublicMenu(playerid,actorDbId,targetid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=actorDbId||
       !IsPlayerConnected(targetid)||pData[targetid][pID]!=FR_TargetDbId[playerid]) return 1;
    if(SVC_StaffMode[playerid]&&!FactionServices_TargetNear(playerid,targetid))
        return Error(playerid,"Player sudah menjauh dari petugas.");
    FR_RecipeCount[playerid]=cache_num_rows();
    if(!FR_RecipeCount[playerid]) return Error(playerid,"Menu makanan RESTO belum memiliki stok.");
    new list[2048],line[160],key[32],name[48],item[32];
    format(list,sizeof(list),"Menu\tPrice\tStock\n");
    for(new i;i<FR_RecipeCount[playerid]&&i<FR_MAX_RECIPES;i++)
    {
        new model,quantity,price,stockCount;
        cache_get_value_name(i,"recipe_key",key,sizeof(key));
        cache_get_value_name(i,"food_name",name,sizeof(name));
        cache_get_value_name(i,"output_item",item,sizeof(item));
        cache_get_value_name_int(i,"output_model",model);
        cache_get_value_name_int(i,"output_quantity",quantity);
        cache_get_value_name_int(i,"sale_price",price);
        cache_get_value_name_int(i,"stock",stockCount);
        format(FR_RecipeKeys[playerid][i],32,"%s",key);
        format(FR_RecipeNames[playerid][i],48,"%s",name);
        format(FR_RecipeItems[playerid][i],32,"%s",item);
        FR_RecipeModels[playerid][i]=model;
        FR_RecipeQty[playerid][i]=quantity;
        FR_RecipePrice[playerid][i]=price;
        format(line,sizeof(line),"%s\t$%s\t%d\n",name,FormatMoney(price),stockCount);
        strcat(list,line);
    }
    ShowPlayerDialog(playerid,FR_DLG_PUBLIC,DIALOG_STYLE_TABLIST_HEADERS,"RESTO Services",list,"Buy","Close");
    return 1;
}

stock FactionResto_StartRefund(playerid,actorDbId,buyer,buyerDbId,factionid,const recipe[],amount,quantity)
{
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_RestoRefundPurchase(%d,%d,'%e',%d,%d)",
        buyerDbId,factionid,recipe,amount,quantity);
    mysql_tquery(g_SQL,query,"FactionResto_OnRefunded","dddd",playerid,buyer,buyerDbId,actorDbId);
    return 1;
}
forward FactionResto_OnRefunded(playerid,buyer,buyerDbId,actorDbId);
public FactionResto_OnRefunded(playerid,buyer,buyerDbId,actorDbId)
{
    if(!cache_num_rows()) return 1;
    new success,money;
    cache_get_value_name_int(0,"success",success);
    cache_get_value_name_int(0,"money",money);
    if(!success)
    {
        printf("[FACTION RESTO] Refund gagal untuk player dbid=%d.",buyerDbId);
        return 1;
    }
    if(IsPlayerConnected(buyer)&&pData[buyer][pID]==buyerDbId)
    {
        pData[buyer][pMoney]=money;
        UpdatePlayerData(buyer);
        Error(buyer,"Pembelian makanan dibatalkan. Uang dan stok berhasil dikembalikan.");
    }
    if(IsPlayerConnected(playerid)&&pData[playerid][pID]==actorDbId)
        Error(playerid,"Transaksi RESTO dibatalkan dan refund selesai.");
    return 1;
}

forward FR_OnServicePermission(playerid,playerdbid,factionid,ranklevel,targetdbid,listitem);
public FR_OnServicePermission(playerid,playerdbid,factionid,ranklevel,targetdbid,listitem)
{
    if(playerid<0||playerid>=MAX_PLAYERS) return 1;
    FR_PermPending[playerid]=false;
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        pData[playerid][pFaction]!=factionid||pData[playerid][pFactionRank]!=ranklevel||
        FR_Faction[playerid]!=factionid||FR_PermDbId[playerid]!=playerdbid||
        FR_PermFaction[playerid]!=factionid||FR_PermRank[playerid]!=ranklevel||
        FR_PermTarget[playerid]!=targetdbid||FR_PermListItem[playerid]!=listitem||
        FR_TargetDbId[playerid]!=targetdbid||!IsPlayerConnected(FR_Target[playerid])||
        pData[FR_Target[playerid]][pID]!=targetdbid||!SVC_StaffMode[playerid]||
        !pData[playerid][pOnDuty]||!FactionServices_TargetNear(playerid,FR_Target[playerid])) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows())
        return Error(playerid,"Gagal memvalidasi permission layanan RESTO.");
    new allowed;
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed) return Error(playerid,"Rank kamu tidak memiliki permission service.restaurant_food.");
    return FactionResto_BuySelectedAllowed(playerid,listitem);
}
stock FactionResto_BuySelected(playerid,listitem)
{
    if(SVC_StaffMode[playerid])
    {
        if(FR_PermPending[playerid]||FR_BuyPending[playerid])
            return Error(playerid,"Pemeriksaan atau transaksi RESTO sedang diproses.");
        if(!FactionResto_IsMember(playerid)||!pData[playerid][pOnDuty]||
            pData[playerid][pFaction]!=FR_Faction[playerid]||
            !IsPlayerConnected(FR_Target[playerid])||
            pData[FR_Target[playerid]][pID]!=FR_TargetDbId[playerid]||
            !FactionServices_TargetNear(playerid,FR_Target[playerid]))
            return Error(playerid,"Sesi petugas atau target RESTO sudah tidak valid.");
        FR_PermPending[playerid]=true;
        FR_PermDbId[playerid]=pData[playerid][pID];
        FR_PermFaction[playerid]=pData[playerid][pFaction];
        FR_PermRank[playerid]=pData[playerid][pFactionRank];
        FR_PermTarget[playerid]=FR_TargetDbId[playerid];
        FR_PermListItem[playerid]=listitem;
        new query[192];
        mysql_format(g_SQL,query,sizeof(query),
            "SELECT Faction_HasPermission(%d,%d,'service.restaurant_food') AS allowed",
            pData[playerid][pFaction],pData[playerid][pFactionRank]);
        mysql_tquery(g_SQL,query,"FR_OnServicePermission","dddddd",
            playerid,FR_PermDbId[playerid],FR_PermFaction[playerid],FR_PermRank[playerid],
            FR_PermTarget[playerid],listitem);
        return 1;
    }
    return FactionResto_BuySelectedAllowed(playerid,listitem);
}
stock FactionResto_BuySelectedAllowed(playerid,listitem)
{
    if(listitem<0||listitem>=FR_RecipeCount[playerid]||listitem>=FR_MAX_RECIPES)
        return Error(playerid,"Menu makanan tidak valid.");
    if(FR_BuyPending[playerid]) return Error(playerid,"Transaksi RESTO sedang diproses.");
    new buyer=FR_Target[playerid],item[32],key[32],quantity=FR_RecipeQty[playerid][listitem];
    if(!IsPlayerConnected(buyer)||pData[buyer][pID]!=FR_TargetDbId[playerid])
        return Error(playerid,"Player pembeli tidak lagi tersedia.");
    if(SVC_StaffMode[playerid]&&!FactionServices_TargetNear(playerid,buyer))
        return Error(playerid,"Player pembeli harus tetap berada di dekat petugas.");
    format(item,sizeof(item),"%s",FR_RecipeItems[playerid][listitem]);
    format(key,sizeof(key),"%s",FR_RecipeKeys[playerid][listitem]);
    if(!Inventory_CanAddWeight(buyer,item,quantity)||
       (Inventory_Count(buyer,item)<1&&Inventory_GetFreeID(buyer)<0))
        return Error(playerid,"Inventory pembeli tidak memiliki ruang atau kapasitas berat.");
    format(FR_SelectedRecipe[playerid],32,"%s",key);
    if(SVC_StaffMode[playerid]&&!FR_ConfirmedPurchase[playerid])
    {
        if(FR_ConfirmBuyerDb[buyer]>0)
            return Error(playerid,"Pembeli masih memiliki konfirmasi transaksi RESTO yang aktif.");
        FR_ConfirmActor[buyer]=playerid;
        FR_ConfirmActorDb[buyer]=pData[playerid][pID];
        FR_ConfirmBuyerDb[buyer]=pData[buyer][pID];
        FR_ConfirmFaction[buyer]=FR_Faction[playerid];
        FR_ConfirmRank[buyer]=pData[playerid][pFactionRank];
        FR_ConfirmIndex[buyer]=listitem;
        new prompt[256];
        format(prompt,sizeof(prompt),"Petugas: %s\nMenu: %s\nJumlah: %d\nHarga: %s\n\nSetujui pembayaran layanan RESTO ini?",
            pData[playerid][pName],item,quantity,FormatMoney(FR_RecipePrice[playerid][listitem]));
        return ShowPlayerDialog(buyer,FR_DLG_BUY_CONFIRM,DIALOG_STYLE_MSGBOX,
            "Konfirmasi Pembelian RESTO",prompt,"Setuju","Tidak");
    }
    if(FR_ConfirmedPurchase[playerid]) FR_ConfirmedPurchase[playerid]=false;
    if(!SVC_StaffMode[playerid])
    {
        if(FR_Faction[playerid]!=SVC_Faction[playerid])
            return Error(playerid,"Sesi Public Service RESTO tidak valid. Buka kembali /pservice.");
        return FS_CreatePublicInvoice(playerid,"restaurant_food",SVC_ACT_RESTO_FOOD,key);
    }
    FR_BuyPending[playerid]=true;
    new query[256],staff=SVC_StaffMode[playerid]?1:0;
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_RestoPurchase(%d,%d,'%e',%d,%d)",
        FR_Faction[playerid],FR_TargetDbId[playerid],key,FR_ActorDbId[playerid],staff);
    mysql_tquery(g_SQL,query,"FactionResto_OnBought","dddddds[32]",
        playerid,FR_ActorDbId[playerid],buyer,FR_TargetDbId[playerid],FR_Faction[playerid],staff,key);
    return 1;
}
forward FactionResto_OnBought(playerid,actorDbId,buyer,buyerDbId,factionid,staff,const recipe[]);
public FactionResto_OnBought(playerid,actorDbId,buyer,buyerDbId,factionid,staff,const recipe[])
{
    if(playerid>=0&&playerid<MAX_PLAYERS) FR_BuyPending[playerid]=false;
    new success,reason,model,quantity,price,money,item[32];
    if(cache_num_rows())
    {
        cache_get_value_name_int(0,"success",success);
        cache_get_value_name_int(0,"reason",reason);
        cache_get_value_name_int(0,"output_model",model);
        cache_get_value_name_int(0,"output_quantity",quantity);
        cache_get_value_name_int(0,"price",price);
        cache_get_value_name_int(0,"money",money);
        cache_get_value_name(0,"output_item",item,sizeof(item));
    }
    if(!success)
    {
        if(IsPlayerConnected(playerid)&&pData[playerid][pID]==actorDbId)
        {
            if(reason==1) return Error(playerid,"Stok makanan RESTO tidak mencukupi.");
            if(reason==2) return Error(playerid,"Uang pembeli tidak mencukupi.");
            if(reason==3) return Error(playerid,"Petugas RESTO sedang On Duty atau status petugas tidak valid.");
            Error(playerid,"Transaksi RESTO gagal.");
        }
        return 1;
    }
    if(!IsPlayerConnected(buyer)||pData[buyer][pID]!=buyerDbId)
        return FactionResto_StartRefund(playerid,actorDbId,buyer,buyerDbId,factionid,recipe,price,quantity);
    if(staff && (!IsPlayerConnected(playerid)||pData[playerid][pID]!=actorDbId||
        !pData[playerid][pOnDuty]||pData[playerid][pFaction]!=factionid||
        !FactionServices_TargetNear(playerid,buyer)))
        return FactionResto_StartRefund(playerid,actorDbId,buyer,buyerDbId,factionid,recipe,price,quantity);
    if(Inventory_Add(buyer,item,model,quantity)==-1)
        return FactionResto_StartRefund(playerid,actorDbId,buyer,buyerDbId,factionid,recipe,price,quantity);
    if(staff&&IsPlayerConnected(playerid)&&pData[playerid][pID]==actorDbId&&
        pData[playerid][pOnDuty]&&pData[playerid][pFaction]==factionid)
        FactionServicePoints_Award(playerid,"faction_service");
    pData[buyer][pMoney]=money;
    UpdatePlayerData(buyer);
    SendClientMessageEx(buyer,COLOR_WHITEP,"Pembelian %s berhasil. Total: %s.",item,FormatMoney(price));
    if(playerid!=buyer&&IsPlayerConnected(playerid)&&pData[playerid][pID]==actorDbId)
        SendClientMessageEx(playerid,COLOR_WHITEP,"Layanan RESTO berhasil diberikan kepada %s.",pData[buyer][pName]);
    FactionCore_Log(factionid,buyerDbId,"RESTO_SALE",item);
    return 1;
}

stock FactionResto_InvoiceDeliver(playerid,factionid,invoiceid,const recipe[])
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||factionid<1||invoiceid<1)
        return 0;
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),
        "CALL Faction_RestoInvoiceFulfill(%d,'%e')",factionid,recipe);
    if(!mysql_tquery(g_SQL,query,"FactionResto_OnInvoiceFulfilled","dddds[32]",
        playerid,pData[playerid][pID],factionid,invoiceid,recipe))
        return FactionServices_SetInvoiceOrder(playerid,invoiceid,factionid,"restaurant_food",false,
            "Database fulfillment RESTO gagal dijalankan.");
    return 1;
}
forward FactionResto_OnInvoiceFulfilled(playerid,playerdbid,factionid,invoiceid,const recipe[]);
public FactionResto_OnInvoiceFulfilled(playerid,playerdbid,factionid,invoiceid,const recipe[])
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid)
    {
        new restoreQuery[256],resetQuery[256];
        mysql_format(g_SQL,restoreQuery,sizeof(restoreQuery),
            "UPDATE faction_storage SET quantity=quantity+1,updated_at=NOW() WHERE faction_id=%d AND item_type='FOOD_READY' AND item_key='%e'",
            factionid,recipe);
        mysql_format(g_SQL,resetQuery,sizeof(resetQuery),
            "UPDATE faction_public_service_orders SET status=0,processing_at=NULL WHERE invoice_id=%d AND receiver_id=%d AND status=2",
            invoiceid,playerdbid);
        mysql_tquery(g_SQL,restoreQuery);
        mysql_tquery(g_SQL,resetQuery);
        return 1;
    }
    if(mysql_errno(g_SQL)||!cache_num_rows())
        return FactionServices_SetInvoiceOrder(playerid,invoiceid,factionid,"restaurant_food",false,
            "Database tidak dapat memuat menu RESTO.");
    new success,model,quantity,item[32];
    cache_get_value_name_int(0,"success",success);
    cache_get_value_name_int(0,"output_model",model);
    cache_get_value_name_int(0,"output_quantity",quantity);
    cache_get_value_name(0,"output_item",item,sizeof(item));
    if(!success)
        return FactionServices_SetInvoiceOrder(playerid,invoiceid,factionid,"restaurant_food",false,
            "Stok makanan RESTO habis atau recipe sudah tidak aktif.");

    if(!Inventory_CanAddWeight(playerid,item,quantity)||
        (Inventory_Count(playerid,item)<1&&Inventory_GetFreeID(playerid)<0))
    {
        new restoreQuery[256];
        mysql_format(g_SQL,restoreQuery,sizeof(restoreQuery),
            "UPDATE faction_storage SET quantity=quantity+1,updated_at=NOW() WHERE faction_id=%d AND item_type='FOOD_READY' AND item_key='%e'",
            factionid,recipe);
        mysql_tquery(g_SQL,restoreQuery);
        return FactionServices_SetInvoiceOrder(playerid,invoiceid,factionid,"restaurant_food",false,
            "Inventory penuh. Stok dikembalikan; kosongkan inventory lalu buka kembali /pservice.");
    }
    if(Inventory_Add(playerid,item,model,quantity)==-1)
    {
        new restoreQuery[256];
        mysql_format(g_SQL,restoreQuery,sizeof(restoreQuery),
            "UPDATE faction_storage SET quantity=quantity+1,updated_at=NOW() WHERE faction_id=%d AND item_type='FOOD_READY' AND item_key='%e'",
            factionid,recipe);
        mysql_tquery(g_SQL,restoreQuery);
        return FactionServices_SetInvoiceOrder(playerid,invoiceid,factionid,"restaurant_food",false,
            "Item tidak dapat dimasukkan ke inventory. Stok dikembalikan; coba lagi.");
    }
    UpdatePlayerData(playerid);
    return FactionServices_SetInvoiceOrder(playerid,invoiceid,factionid,"restaurant_food",true,
        "Pembelian RESTO berhasil. Pesanan telah dikirim ke inventory.");
}

stock FactionResto_DepositSelected(playerid,item[],amount)
{
    if(amount<1||Inventory_Count(playerid,item)<amount) return Error(playerid,"Jumlah item tidak tersedia di inventory.");
    if(InventoryTransferBusy[playerid]) return Error(playerid,"Inventory sedang diproses transaksi lain.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_RestoDeposit(%d,%d,'%e',%d)",
        pData[playerid][pFaction],pData[playerid][pID],item,amount);
    mysql_tquery(g_SQL,query,"FactionResto_OnDeposited","ddd",playerid,pData[playerid][pID],amount);
    format(FR_DepositItem[playerid],32,"%s",item);
    return 1;
}
forward FactionResto_OnDeposited(playerid,dbid,amount);
public FactionResto_OnDeposited(playerid,dbid,amount)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    new success,remaining;
    if(cache_num_rows())
    {
        cache_get_value_name_int(0,"success",success);
        cache_get_value_name_int(0,"remaining",remaining);
    }
    if(!success) return Error(playerid,"Deposit gagal. Pastikan kamu On Duty dan item tersedia.");
    FactionResto_InventoryConsume(playerid,FR_DepositItem[playerid],amount);
    SendClientMessageEx(playerid,COLOR_WHITEP,"%d %s berhasil disimpan ke RESTO Storage. Sisa inventory: %d.",
        amount,FR_DepositItem[playerid],remaining);
    FactionCore_Log(pData[playerid][pFaction],dbid,"RESTO_DEPOSIT",FR_DepositItem[playerid]);
    return 1;
}

stock FactionResto_CraftSelected(playerid,listitem)
{
    if(listitem<0||listitem>=FR_RecipeCount[playerid]||listitem>=FR_MAX_RECIPES)
        return Error(playerid,"Recipe tidak valid.");
    if(!pData[playerid][pOnDuty]||!FactionResto_IsMember(playerid))
        return Error(playerid,"Kamu harus tetap On Duty di faction RESTO.");
    if(GetPlayerVirtualWorld(playerid)!=FR_TableWorld[playerid]||
        GetPlayerInterior(playerid)!=FR_TableInterior[playerid]||
        !IsPlayerInRangeOfPoint(playerid,3.5,FR_TableX[playerid],FR_TableY[playerid],FR_TableZ[playerid]))
        return Error(playerid,"Kamu harus berada di dekat Food Table selama proses pembuatan.");
    format(FR_SelectedRecipe[playerid],32,"%s",FR_RecipeKeys[playerid][listitem]);
    return FactionActivity_Start(playerid,"Creating Proccess","FactionResto_CraftAfter",FR_ConfigIds[playerid][listitem]);
}
forward FactionResto_CraftAfter(playerid,recipeid);
public FactionResto_CraftAfter(playerid,recipeid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        !pData[playerid][pOnDuty]||!FactionResto_IsMember(playerid)||
        pData[playerid][pFaction]!=FR_Faction[playerid])
        return Error(playerid,"Proses dibatalkan karena status faction berubah.");
    if(GetPlayerVirtualWorld(playerid)!=FR_TableWorld[playerid]||
        GetPlayerInterior(playerid)!=FR_TableInterior[playerid]||
        !IsPlayerInRangeOfPoint(playerid,3.5,FR_TableX[playerid],FR_TableY[playerid],FR_TableZ[playerid]))
        return Error(playerid,"Proses dibatalkan karena kamu meninggalkan Food Table.");
    new query[256];
    mysql_format(g_SQL,query,sizeof(query),"CALL Faction_CraftConfigured(%d,%d,%d)",
        pData[playerid][pFaction],recipeid,pData[playerid][pID]);
    mysql_tquery(g_SQL,query,"FactionResto_OnCrafted","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionResto_OnCrafted(playerid,dbid);
public FactionResto_OnCrafted(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    new success,reason,output[48],quantity;
    if(cache_num_rows())
    {
        cache_get_value_name_int(0,"success",success);
        cache_get_value_name_int(0,"reason",reason);
        cache_get_value_name_int(0,"output_quantity",quantity);
        cache_get_value_name(0,"output_key",output,sizeof(output));
    }
    if(!success)
    {
        if(reason==1) return Error(playerid,"Recipe makanan sedang cooldown.");
        if(reason==2) return Error(playerid,"Bahan Storage faction tidak mencukupi.");
        return Error(playerid,"Recipe Food Table tidak ditemukan atau faction tidak aktif.");
    }
    SendClientMessageEx(playerid,COLOR_WHITEP,"Output %s x%d berhasil dibuat dan otomatis masuk Faction Storage.",output,quantity);
    FactionCore_Log(pData[playerid][pFaction],dbid,"RESTO_CRAFT",output);
    return 1;
}

stock FactionResto_ShowPriceList(playerid)
{
    new query[512];
    mysql_format(g_SQL,query,sizeof(query),"SELECT recipe_key,food_name,price FROM faction_food_recipes WHERE faction_id=%d AND active=1 ORDER BY id LIMIT %d",
        FR_EditFaction[playerid],FR_MAX_RECIPES);
    mysql_tquery(g_SQL,query,"FactionResto_OnPriceList","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionResto_OnPriceList(playerid,dbid);
public FactionResto_OnPriceList(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    FR_RecipeCount[playerid]=cache_num_rows();
    if(!FR_RecipeCount[playerid]) return Error(playerid,"Recipe RESTO belum tersedia.");
    new list[1536],line[128],key[32],name[48];
    format(list,sizeof(list),"Food\tBase Price\n");
    for(new i;i<FR_RecipeCount[playerid]&&i<FR_MAX_RECIPES;i++)
    {
        new price;
        cache_get_value_name(i,"recipe_key",key,sizeof(key));
        cache_get_value_name(i,"food_name",name,sizeof(name));
        cache_get_value_name_int(i,"price",price);
        format(FR_RecipeKeys[playerid][i],32,"%s",key);
        format(line,sizeof(line),"%s\t$%s\n",name,FormatMoney(price));
        strcat(list,line);
    }
    ShowPlayerDialog(playerid,FR_DLG_PRICE_LIST,DIALOG_STYLE_TABLIST_HEADERS,"Edit RESTO Food Price",list,"Edit","Close");
    return 1;
}

stock FactionResto_ShowCostList(playerid)
{
    if(!FactionResto_IsMember(playerid)||pData[playerid][pFactionRank]<5)
        return Error(playerid,"Hanya High Rank RESTO yang dapat mengubah resep bahan.");
    new query[768];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT recipe_key,food_name,fish_cost,beef_cost,water_cost,milk_cost,bread_cost FROM faction_food_recipes WHERE faction_id=%d AND active=1 ORDER BY id LIMIT %d",
        FR_EditFaction[playerid],FR_MAX_RECIPES);
    mysql_tquery(g_SQL,query,"FactionResto_OnCostList","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward FactionResto_OnCostList(playerid,dbid);
public FactionResto_OnCostList(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    FR_RecipeCount[playerid]=cache_num_rows();
    if(!FR_RecipeCount[playerid]) return Error(playerid,"Recipe RESTO belum tersedia.");
    new list[3072],line[256],key[32],name[48],foodLabel[80];
    format(list,sizeof(list),"FOOD RECIPE\tFISH\tBEEF\tWATER\tMILK\tBREAD\tTOTAL\n");
    for(new i;i<FR_RecipeCount[playerid]&&i<FR_MAX_RECIPES;i++)
    {
        new fish,beef,water,milk,bread,foodId,fishId,beefId,waterId,milkId,breadId;
        new fishLabel[32],beefLabel[32],waterLabel[32],milkLabel[32],breadLabel[32];
        cache_get_value_name(i,"recipe_key",key,sizeof(key));
        cache_get_value_name(i,"food_name",name,sizeof(name));
        cache_get_value_name_int(i,"fish_cost",fish);
        cache_get_value_name_int(i,"beef_cost",beef);
        cache_get_value_name_int(i,"water_cost",water);
        cache_get_value_name_int(i,"milk_cost",milk);
        cache_get_value_name_int(i,"bread_cost",bread);
        foodId=Inventory_GetRegistryIndex(name);
        fishId=Inventory_GetRegistryIndex("Ikan");
        beefId=Inventory_GetRegistryIndex("Kemasan Daging Sapi");
        waterId=Inventory_GetRegistryIndex("Water");
        milkId=Inventory_GetRegistryIndex("Milk");
        breadId=Inventory_GetRegistryIndex("Roti");
        if(foodId>=0) format(foodLabel,sizeof(foodLabel),"%s (ID %d)",name,foodId);
        else format(foodLabel,sizeof(foodLabel),"%s",name);
        if(fishId>=0) format(fishLabel,sizeof(fishLabel),"Ikan (ID %d)",fishId); else format(fishLabel,sizeof(fishLabel),"Ikan");
        if(beefId>=0) format(beefLabel,sizeof(beefLabel),"Daging (ID %d)",beefId); else format(beefLabel,sizeof(beefLabel),"Daging");
        if(waterId>=0) format(waterLabel,sizeof(waterLabel),"Water (ID %d)",waterId); else format(waterLabel,sizeof(waterLabel),"Water");
        if(milkId>=0) format(milkLabel,sizeof(milkLabel),"Milk (ID %d)",milkId); else format(milkLabel,sizeof(milkLabel),"Milk");
        if(breadId>=0) format(breadLabel,sizeof(breadLabel),"Roti (ID %d)",breadId); else format(breadLabel,sizeof(breadLabel),"Roti");
        format(FR_RecipeKeys[playerid][i],32,"%s",key);
        format(line,sizeof(line),"%s\t%s x%d\t%s x%d\t%s x%d\t%s x%d\t%s x%d\t%d\n",
            foodLabel,fishLabel,fish,beefLabel,beef,waterLabel,water,milkLabel,milk,breadLabel,bread,
            fish+beef+water+milk+bread);
        strcat(list,line,sizeof(list));
    }
    ShowPlayerDialog(playerid,FR_DLG_COST_LIST,DIALOG_STYLE_TABLIST_HEADERS,"RESTO Ingredient Recipe",list,"Edit","Close");
    return 1;
}
forward FactionResto_OnCostSaved(playerid,dbid);
public FactionResto_OnCostSaved(playerid,dbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=dbid) return 1;
    if(cache_affected_rows()>0)
    {
        FactionCore_Log(FR_EditFaction[playerid],dbid,"RESTO_RECIPE_EDIT",FR_SelectedRecipe[playerid]);
        Info(playerid,"Kebutuhan bahan recipe RESTO berhasil diperbarui.");
    }
    else Error(playerid,"Recipe tidak ditemukan atau tidak berubah.");
    return 1;
}

stock FactionResto_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==FR_DLG_MAIN)
    {
        if(!response) return 1;
        if(!pData[playerid][pOnDuty]||!FactionResto_IsMember(playerid)) return Error(playerid,"Kamu harus tetap On Duty.");
        if(listitem==0) return FactionResto_ShowDeposit(playerid);
        if(listitem==1) return FactionResto_ShowCraftList(playerid);
        if(listitem==2) return FactionResto_ShowStorage(playerid);
        return 1;
    }
    if(dialogid==FR_DLG_DEPOSIT)
    {
        if(!response) return 1;
        if(listitem<0||listitem>4) return 1;
        switch(listitem)
        {
            case 0: format(FR_DepositItem[playerid],32,"Ikan");
            case 1: format(FR_DepositItem[playerid],32,"Kemasan Daging Sapi");
            case 2: format(FR_DepositItem[playerid],32,"Water");
            case 3: format(FR_DepositItem[playerid],32,"Milk");
            case 4: format(FR_DepositItem[playerid],32,"Roti");
        }
        if(Inventory_Count(playerid,FR_DepositItem[playerid])<1)
            return Error(playerid,"Kamu tidak memiliki bahan tersebut.");
        new prompt[128];
        format(prompt,sizeof(prompt),"Inventory tersedia: %d\nMasukkan jumlah yang ingin disimpan:",Inventory_Count(playerid,FR_DepositItem[playerid]));
        ShowPlayerDialog(playerid,FR_DLG_DEPOSIT_AMOUNT,DIALOG_STYLE_INPUT,"Deposit Ingredient",prompt,"Deposit","Cancel");
        return 1;
    }
    if(dialogid==FR_DLG_DEPOSIT_AMOUNT)
    {
        if(!response) return 1;
        if(!IsNumeric(inputtext)) return Error(playerid,"Jumlah harus berupa angka.");
        return FactionResto_DepositSelected(playerid,FR_DepositItem[playerid],strval(inputtext));
    }
    if(dialogid==FR_DLG_CRAFT)
    {
        if(!response) return 1;
        return FactionResto_CraftSelected(playerid,listitem);
    }
    if(dialogid==FR_DLG_PUBLIC)
    {
        if(!response) return 1;
        return FactionResto_BuySelected(playerid,listitem);
    }
    if(dialogid==FR_DLG_BUY_CONFIRM)
    {
        new actorid=FR_ConfirmActor[playerid];
        new actordb=FR_ConfirmActorDb[playerid],buyerdb=FR_ConfirmBuyerDb[playerid];
        new factionid=FR_ConfirmFaction[playerid],rank=FR_ConfirmRank[playerid],index=FR_ConfirmIndex[playerid];
        FR_ConfirmBuyerDb[playerid]=0;
        if(!response)
        {
            if(actorid>=0&&actorid<MAX_PLAYERS&&IsPlayerConnected(actorid)&&pData[actorid][pID]==actordb)
                Info(actorid,"Pembeli menolak transaksi RESTO.");
            return 1;
        }
        if(actorid<0||actorid>=MAX_PLAYERS||!IsPlayerConnected(actorid)||
            !IsPlayerConnected(playerid)||pData[playerid][pID]!=buyerdb||
            pData[actorid][pID]!=actordb||pData[actorid][pFaction]!=factionid||
            pData[actorid][pFactionRank]!=rank||!pData[actorid][pOnDuty]||
            !Faction_IsType(actorid,"RESTO")||FR_Faction[actorid]!=factionid||
            FR_Target[actorid]!=playerid||FR_TargetDbId[actorid]!=buyerdb||
            !FactionServices_TargetNear(actorid,playerid)||index<0||index>=FR_RecipeCount[actorid])
            return Error(playerid,"Sesi pembelian RESTO sudah berubah. Buka ulang /service.");
        FR_ConfirmedPurchase[actorid]=true;
        return FactionResto_BuySelectedAllowed(actorid,index);
    }
    if(dialogid==FR_DLG_EDIT)
    {
        if(!response) return 1;
        if(listitem==0)
        {
            new query[512],Float:x,Float:y,Float:z,Float:a;
            GetPlayerPos(playerid,x,y,z); GetPlayerFacingAngle(playerid,a);
            mysql_format(g_SQL,query,sizeof(query),
                "UPDATE faction_points SET posx=%f,posy=%f,posz=%f,posa=%f,world=%d,interior=%d WHERE faction_id=%d AND point_type='food_table'",
                x,y,z,a,GetPlayerVirtualWorld(playerid),GetPlayerInterior(playerid),FR_EditFaction[playerid]);
            mysql_tquery(g_SQL,query);
            Info(playerid,"Lokasi Food Table RESTO diperbarui.");
            return 1;
        }
        if(listitem==1) return FactionResto_ShowPriceList(playerid);
        if(listitem==2) return FactionResto_ShowCostList(playerid);
        return 1;
    }
    if(dialogid==FR_DLG_COST_LIST)
    {
        if(!response) return 1;
        if(!FactionResto_IsMember(playerid)||pData[playerid][pFactionRank]<5)
            return Error(playerid,"Hanya High Rank RESTO yang dapat mengubah resep bahan.");
        if(listitem<0||listitem>=FR_RecipeCount[playerid]||listitem>=FR_MAX_RECIPES)
            return Error(playerid,"Recipe tidak valid.");
        format(FR_SelectedRecipe[playerid],32,"%s",FR_RecipeKeys[playerid][listitem]);
        new prompt[192];
        format(prompt,sizeof(prompt),"Format: Fish Beef Water Milk Bread\nContoh: 1 0 1 0 1\nMasukkan kebutuhan bahan untuk %s:",FR_SelectedRecipe[playerid]);
        ShowPlayerDialog(playerid,FR_DLG_COST_INPUT,DIALOG_STYLE_INPUT,"Edit Ingredient Recipe",prompt,"Save","Cancel");
        return 1;
    }
    if(dialogid==FR_DLG_COST_INPUT)
    {
        if(!response) return 1;
        if(!FactionResto_IsMember(playerid)||pData[playerid][pFactionRank]<5)
            return Error(playerid,"Hanya High Rank RESTO yang dapat mengubah resep bahan.");
        new fish,beef,water,milk,bread,query[512];
        if(sscanf(inputtext,"ddddd",fish,beef,water,milk,bread)||
           fish<0||beef<0||water<0||milk<0||bread<0||
           fish+beef+water+milk+bread<1)
            return Error(playerid,"Masukkan lima angka positif atau nol dan total bahan minimal satu.");
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_food_recipes SET fish_cost=%d,beef_cost=%d,water_cost=%d,milk_cost=%d,bread_cost=%d WHERE faction_id=%d AND recipe_key='%e' AND active=1",
            fish,beef,water,milk,bread,FR_EditFaction[playerid],FR_SelectedRecipe[playerid]);
        mysql_tquery(g_SQL,query,"FactionResto_OnCostSaved","dd",playerid,pData[playerid][pID]);
        return 1;
    }
    if(dialogid==FR_DLG_PRICE_LIST)
    {
        if(!response) return 1;
        if(listitem<0||listitem>=FR_RecipeCount[playerid]||listitem>=FR_MAX_RECIPES) return Error(playerid,"Recipe tidak valid.");
        format(FR_SelectedRecipe[playerid],32,"%s",FR_RecipeKeys[playerid][listitem]);
        new prompt[128];
        format(prompt,sizeof(prompt),"Masukkan Base Price untuk %s:",FR_SelectedRecipe[playerid]);
        ShowPlayerDialog(playerid,FR_DLG_PRICE,DIALOG_STYLE_INPUT,"Edit Food Price",prompt,"Save","Cancel");
        return 1;
    }
    if(dialogid==FR_DLG_PRICE)
    {
        if(!response) return 1;
        if(!IsNumeric(inputtext)||strval(inputtext)<1) return Error(playerid,"Harga harus berupa angka lebih dari 0.");
        new query[512];
        mysql_format(g_SQL,query,sizeof(query),
            "UPDATE faction_food_recipes SET price=%d WHERE faction_id=%d AND recipe_key='%e' AND active=1",
            strval(inputtext),FR_EditFaction[playerid],FR_SelectedRecipe[playerid]);
        mysql_tquery(g_SQL,query);
        FactionCore_Log(FR_EditFaction[playerid],pData[playerid][pID],"RESTO_PRICE",FR_SelectedRecipe[playerid]);
        Info(playerid,"Harga dasar makanan berhasil diperbarui.");
        return 1;
    }
    return 0;
}
