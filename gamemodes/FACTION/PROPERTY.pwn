// GOV public property buyback service; 50% of original purchase price.
#define FP_DLG_HOUSE 64100
#define FP_DLG_BIZ 64101
#define FP_DLG_CONFIRM 64102

new FP_Count[MAX_PLAYERS], FP_Ids[MAX_PLAYERS][LIMIT_PER_PLAYER];
new FP_Type[MAX_PLAYERS], FP_Actor[MAX_PLAYERS], FP_ActorDb[MAX_PLAYERS];
new FP_Staff[MAX_PLAYERS], FP_Selected[MAX_PLAYERS];
new bool:FP_Pending[MAX_PLAYERS];

stock FactionProperty_OpenSale(actorid,targetid,propertytype,bool:staffmode)
{
    if(!IsPlayerConnected(targetid)||!pData[targetid][IsLoggedIn])
        return Error(actorid,"Pemain yang ingin menjual properti tidak valid.");
    if(propertytype!=1&&propertytype!=2)
        return Error(actorid,"Jenis properti tidak valid.");
    if(staffmode)
    {
        if(!IsPlayerConnected(actorid)||!pData[actorid][pOnDuty]||!Faction_IsType(actorid,"GOV"))
            return Error(actorid,"Petugas GOV harus On Duty untuk melayani penjualan properti.");
        if(!NearPlayer(actorid,targetid,5.0))
            return Error(actorid,"Pemain harus tetap berada di dekat petugas GOV.");
    }
    else if(actorid!=targetid)
        return Error(actorid,"Target layanan tidak valid.");

    FP_Count[targetid]=0;
    FP_Type[targetid]=propertytype;
    FP_Actor[targetid]=actorid;
    FP_ActorDb[targetid]=pData[actorid][pID];
    FP_Staff[targetid]=staffmode;
    FP_Pending[targetid]=false;
    new list[2048],line[160],title[64],assetid,price;
    if(propertytype==1)
    {
        new count=GetOwnedHouses(targetid);
        for(new slot=1;slot<=count&&slot<=LIMIT_PER_PLAYER;slot++)
        {
            assetid=ReturnPlayerHousesID(targetid,slot);
            if(assetid<0||assetid>=MAX_HOUSES||hData[assetid][hLocked]>=2||hData[assetid][hPrice]<2) continue;
            FP_Ids[targetid][FP_Count[targetid]]=assetid;
            price=hData[assetid][hPrice]/2;
            format(line,sizeof(line),"%d\t%s\t%s\n",assetid,hData[assetid][hAddress],FormatMoney(price));
            strcat(list,line);
            FP_Count[targetid]++;
        }
        format(title,sizeof(title),"Sell House to Government");
    }
    else
    {
        new count=GetOwnedBisnis(targetid);
        for(new slot=1;slot<=count&&slot<=LIMIT_PER_PLAYER;slot++)
        {
            assetid=ReturnPlayerBisnisID(targetid,slot);
            if(assetid<0||assetid>=MAX_BISNIS||bData[assetid][bLocked]>=2||bData[assetid][bPrice]<2) continue;
            FP_Ids[targetid][FP_Count[targetid]]=assetid;
            price=bData[assetid][bPrice]/2;
            format(line,sizeof(line),"%d\t%s\t%s\n",assetid,bData[assetid][bName],FormatMoney(price));
            strcat(list,line);
            FP_Count[targetid]++;
        }
        format(title,sizeof(title),"Sell Business to Government");
    }
    if(!FP_Count[targetid])
        return Error(targetid,"Tidak ada properti milikmu yang memenuhi syarat untuk dijual.");
    new headers[64];
    format(headers,sizeof(headers),"ID\tProperty\tBuyback 50%%\n");
    strcat(headers,list);
    ShowPlayerDialog(targetid,(propertytype==1)?FP_DLG_HOUSE:FP_DLG_BIZ,
        DIALOG_STYLE_TABLIST_HEADERS,title,headers,"Select","Close");
    if(actorid!=targetid)
        SendClientMessageEx(actorid,COLOR_WHITEP,"Silakan minta %s memilih properti yang akan dijual.",
            pData[targetid][pName]);
    return 1;
}

stock FactionProperty_Confirm(playerid,listitem)
{
    if(listitem<0||listitem>=FP_Count[playerid]||listitem>=LIMIT_PER_PLAYER)
        return Error(playerid,"Pilihan properti tidak valid.");
    FP_Selected[playerid]=FP_Ids[playerid][listitem];
    new payout,message[192],name[96];
    if(FP_Type[playerid]==1)
    {
        if(!Player_OwnsHouse(playerid,FP_Selected[playerid]))
            return Error(playerid,"Kamu bukan pemilik utama rumah ini.");
        payout=hData[FP_Selected[playerid]][hPrice]/2;
        format(name,sizeof(name),"%s",hData[FP_Selected[playerid]][hAddress]);
    }
    else
    {
        if(!Player_OwnsBisnis(playerid,FP_Selected[playerid]))
            return Error(playerid,"Kamu bukan pemilik bisnis ini.");
        payout=bData[FP_Selected[playerid]][bPrice]/2;
        format(name,sizeof(name),"%s",bData[FP_Selected[playerid]][bName]);
    }
    if(payout<1) return Error(playerid,"Nilai buyback properti tidak valid.");
    format(message,sizeof(message),
        "Properti: %s\nProperty ID: %d\nBuyback Government: %s (50%%)\n\nPenjualan hanya berhasil jika saldo Treasury GOV mencukupi. Lanjutkan?",
        name,FP_Selected[playerid],FormatMoney(payout));
    ShowPlayerDialog(playerid,FP_DLG_CONFIRM,DIALOG_STYLE_MSGBOX,
        "Confirm Government Buyback",message,"Confirm","Cancel");
    return 1;
}

stock FactionProperty_StartBuyback(playerid)
{
    new actorid=FP_Actor[playerid],assetid=FP_Selected[playerid],type=FP_Type[playerid];
    if(FP_Pending[playerid]) return Error(playerid,"Transaksi properti sedang diproses.");
    if(!IsPlayerConnected(actorid)||pData[actorid][pID]!=FP_ActorDb[playerid])
        return Error(playerid,"Petugas atau pemohon layanan tidak lagi valid.");
    if(FP_Staff[playerid])
    {
        if(!pData[actorid][pOnDuty]||!Faction_IsType(actorid,"GOV")||!NearPlayer(actorid,playerid,5.0))
            return Error(playerid,"Petugas GOV harus tetap On Duty dan berada di dekatmu.");
    }
    else if(actorid!=playerid)
        return Error(playerid,"Data pemohon layanan tidak valid.");

    new query[512],businessName[128];
    businessName[0]=EOS;
    if(type==1)
    {
        if(assetid<0||assetid>=MAX_HOUSES||!Player_OwnsHouse(playerid,assetid)||
           hData[assetid][hLocked]>=2)
            return Error(playerid,"Rumah sudah tidak dimiliki atau sedang disegel.");
    }
    else
    {
        if(assetid<0||assetid>=MAX_BISNIS||!Player_OwnsBisnis(playerid,assetid)||
           bData[assetid][bLocked]>=2)
            return Error(playerid,"Bisnis sudah tidak dimiliki atau sedang disegel.");
        format(businessName,sizeof(businessName),"%s",
            GetLocation(bData[assetid][bExtposX],bData[assetid][bExtposY],bData[assetid][bExtposZ]));
    }
    mysql_format(g_SQL,query,sizeof(query),
        "CALL Faction_GovBuybackProperty(%d,%d,%d,'%e')",
        pData[playerid][pID],type,assetid,businessName);
    FP_Pending[playerid]=true;
    mysql_tquery(g_SQL,query,"FactionProperty_OnBuyback","dddddd",
        playerid,pData[playerid][pID],actorid,FP_ActorDb[playerid],type,assetid);
    return 1;
}

forward FactionProperty_OnBuyback(playerid,buyerdbid,actorid,actordb,type,assetid);
public FactionProperty_OnBuyback(playerid,buyerdbid,actorid,actordb,type,assetid)
{
    if(IsPlayerConnected(playerid)&&pData[playerid][pID]==buyerdbid)
        FP_Pending[playerid]=false;
    new success,reason,payout,newmoney;
    if(cache_num_rows())
    {
        cache_get_value_name_int(0,"success",success);
        cache_get_value_name_int(0,"reason",reason);
        cache_get_value_name_int(0,"payout",payout);
        cache_get_value_name_int(0,"money",newmoney);
    }
    if(!success)
    {
        if(IsPlayerConnected(playerid)&&pData[playerid][pID]==buyerdbid)
        {
            if(reason==1) return Error(playerid,"Properti tidak ditemukan, bukan milikmu, atau sedang disegel.");
            if(reason==2) return Error(playerid,"Saldo Treasury GOV tidak mencukupi untuk membeli properti ini.");
            if(reason==3) return Error(playerid,"Government Treasury belum tersedia.");
            if(reason==5) return Error(playerid,"Saldo cash kamu sudah mendekati batas maksimum.");
            return Error(playerid,"Penjualan properti gagal diproses.");
        }
        return 1;
    }

    if(type==1&&assetid>=0&&assetid<MAX_HOUSES&&Iter_Contains(Houses,assetid))
    {
        HouseReset(assetid);
        House_Save(assetid);
        House_Refresh(assetid);
    }
    else if(type==2&&assetid>=0&&assetid<MAX_BISNIS&&Iter_Contains(Bisnis,assetid))
    {
        Bisnis_Reset(assetid);
        Bisnis_Save(assetid);
        Bisnis_Refresh(assetid);
    }

    if(IsPlayerConnected(playerid)&&pData[playerid][pID]==buyerdbid)
    {
        pData[playerid][pMoney]=newmoney;
        ResetPlayerMoney(playerid);
        GivePlayerMoney(playerid,newmoney);
        UpdatePlayerData(playerid);
        SendClientMessageEx(playerid,COLOR_WHITEP,
            "Properti berhasil dijual ke Government. Buyback 50%%: %s.",FormatMoney(payout));
    }
    if(actorid!=playerid&&IsPlayerConnected(actorid)&&pData[actorid][pID]==actordb)
    {
        new buyerName[MAX_PLAYER_NAME];
        if(IsPlayerConnected(playerid)&&pData[playerid][pID]==buyerdbid)
            format(buyerName,sizeof(buyerName),"%s",pData[playerid][pName]);
        else
            format(buyerName,sizeof(buyerName),"pemain offline");
        SendClientMessageEx(actorid,COLOR_WHITEP,
            "Layanan buyback properti berhasil diselesaikan untuk %s.",buyerName);
    }
    if(IsPlayerConnected(playerid)&&pData[playerid][pID]==buyerdbid)
    {
        FP_Type[playerid]=0;
        FP_Count[playerid]=0;
    }
    return 1;
}

stock FactionProperty_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    #pragma unused inputtext
    if(dialogid==FP_DLG_HOUSE||dialogid==FP_DLG_BIZ)
    {
        if(!response) return 1;
        if((dialogid==FP_DLG_HOUSE&&FP_Type[playerid]!=1)||
           (dialogid==FP_DLG_BIZ&&FP_Type[playerid]!=2))
            return Error(playerid,"Jenis properti sudah berubah. Buka ulang layanan GOV.");
        return FactionProperty_Confirm(playerid,listitem);
    }
    if(dialogid==FP_DLG_CONFIRM)
    {
        if(!response) return 1;
        return FactionProperty_StartBuyback(playerid);
    }
    return 0;
}
