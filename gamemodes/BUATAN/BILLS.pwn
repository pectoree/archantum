#define MAX_BILLS 4500

enum billing
{
    bilType,
    bilName[230],
    billoName[128],
    billTargetName[128],
    bilTarget,
    bilTime,
    bilPtarget,
    bilammount,
    bilStatus,
    bilDueTime
}

enum
{
    FA_POLICE = 1,
    FA_MEDIC = 2,
    FA_GOV = 3,
    FA_NEWS = 4,
    FA_CF = 5
}


new bilData[MAX_BILLS][billing],
    Iterator:tagihan<MAX_BILLS>;

function LoadBill()
{
    new rows = cache_num_rows();
    if(rows)
    {
        new oname[128], targetname[128], tagid;
        for(new i; i < rows; i++)
        {
            cache_get_value_name_int(i, "bid", tagid);
            cache_get_value_name_int(i, "type", bilData[tagid][bilType]);
            cache_get_value_name(i, "name", bilData[tagid][bilName], 230);
            cache_get_value_name(i, "oname", oname);
            format(bilData[tagid][billoName], 128, oname);
            cache_get_value_name(i, "targetname", targetname);
            format(bilData[tagid][billTargetName], 128, targetname);
            cache_get_value_name_int(i, "target", bilData[tagid][bilTarget]);
            cache_get_value_name_int(i, "time", bilData[tagid][bilTime]);
            cache_get_value_name_int(i, "phonetarget", bilData[tagid][bilPtarget]);
            cache_get_value_name_int(i, "ammount", bilData[tagid][bilammount]);
            cache_get_value_name_int(i, "status", bilData[tagid][bilStatus]);
            cache_get_value_name_int(i, "due_time", bilData[tagid][bilDueTime]);
            if(bilData[tagid][bilStatus] == 0) Iter_Add(tagihan, tagid);
        }
        printf("[BILL] %d Loaded.", rows);
    }
    if(!rows)
    {
        print("[BILL] 0 Loaded.");
    }
}

stock ReturnFa(playerid)
{
    if(Faction_IsType(playerid,"PD")) return FA_POLICE;
    if(Faction_IsType(playerid,"MD")) return FA_MEDIC;
    if(Faction_IsType(playerid,"GOV")) return FA_GOV;
    if(Faction_IsType(playerid,"NEWS")) return FA_NEWS;
    if(Faction_IsType(playerid,"RESTO")) return FA_CF;
    else 
    {
        return 0;
    }
}

CMD:giveinvoice(playerid, params[])
{
    if(!pData[playerid][pFaction]) return Error(playerid, "You are not faction");
    new biid = Iter_Free(tagihan);
    new id, ammount, namebil[128];
    if(biid == -1) return Error(playerid, "Kamu tidak bisa memberi tagihan lagi");
    if(sscanf(params, "dds[128]", id, ammount, namebil)) return Usage(playerid, "/giveinvoice <playerid> <ammount> <Nama Invoice>");
    if(ammount < 1 || ammount > 500000) return Error(playerid, "Ammount is only can $1-$500000");
    if(id < 0 || !IsPlayerConnected(id) || !pData[id][IsLoggedIn] || pData[id][pID] < 1)
        return Error(playerid, "Target invoice harus pemain yang sedang online dan sudah login.");
    if(strlen(namebil) < 1 || strlen(namebil) > 127)
        return Error(playerid, "Nama invoice harus 1 sampai 127 karakter.");

    new bill[3400];
    bilData[biid][bilType] = pData[playerid][pFaction];
    format(bilData[biid][bilName], 128, namebil);
    bilData[biid][bilTarget] = pData[id][pID];
    bilData[biid][billTargetName] = pData[id][pName];
    bilData[biid][bilPtarget] = pData[id][pPhone];
    bilData[biid][bilammount] = ammount;
    bilData[biid][bilStatus] = 0;
    bilData[biid][bilDueTime] = gettime() + 259200;
    format(bilData[biid][billoName], MAX_PLAYER_NAME, ReturnName(playerid));
    format(bilData[biid][billTargetName], MAX_PLAYER_NAME, ReturnName(id));
    bilData[biid][bilTime] = gettime();
    Iter_Add(tagihan, biid);
    mysql_format(g_SQL, bill, sizeof(bill), "INSERT INTO `bill` (`bid`,`type`,`name`,`oname`,`targetname`,`time`,`target`,`ammount`,`phonetarget`,`status`,`due_time`) VALUES ('%d','%d','%e','%e','%e','%d','%d','%d','%d',0,'%d')",
    biid,
    bilData[biid][bilType],
    bilData[biid][bilName],
    bilData[biid][billoName],
    bilData[biid][billTargetName],
    bilData[biid][bilTime],
    bilData[biid][bilTarget],
    bilData[biid][bilammount],
    bilData[biid][bilPtarget],
    bilData[biid][bilDueTime]);
    mysql_tquery(g_SQL, bill);
    Info(id, "You received an invoice from %s for {00ff00}%s{ffffff}, please check your bill on /phone", ReturnName(playerid), FormatMoney(bilData[biid][bilammount]));
    Info(playerid, "You successfully give %s Bill of {00ff00}%s", ReturnName(id), FormatMoney(bilData[biid][bilammount]));
    return 1;
}

stock ShowInvoiceInfo(playerid)
{
    new str[1012];
    new date[6];
    new bodystr[1012];
    forex(i, MAX_BILLS)
    {
        if(bilData[i][bilType] == ReturnFa(playerid))
        {
            TimestampToDate(bilData[i][bilTime], date[2], date[1], date[0], date[3], date[4], date[5], 7);
            format(bodystr, sizeof(bodystr), "%s%s\t%s\t%s\t%i/%02d/%02d %02d:%02d\n", bodystr, bilData[i][billTargetName], bilData[i][bilName], FormatMoney(bilData[i][bilammount]), date[2], date[0], date[1], date[3], date[4]);
            format(str, sizeof(str), "Name of the person\tName Bill\tBil Ammount\tTime\n%s", bodystr);
        }
    }
    ShowPlayerDialog(playerid, DIALOG_INVOICE, DIALOG_STYLE_TABLIST_HEADERS, "Invoice List", str, "Select", "Back");
    return 1;
}

stock ShowInvoiceDetails(playerid, id)
{
    new date[6];
    TimestampToDate(bilData[id][bilTime], date[2], date[1], date[0], date[3], date[4], date[5], 7);

    new str[712];
    strcat(str, sprintf("Name: %s\n", bilData[id][billTargetName]));
    strcat(str, sprintf("Bill Name: %s\n", bilData[id][bilName]));
    strcat(str, sprintf("Bill Ammount: %s\n", FormatMoney(bilData[id][bilammount])));
    strcat(str, sprintf("Officer Name: %s\n",bilData[id][billoName]));
    strcat(str, sprintf("Bill Time: %02d/%02d\n", date[0], date[1]));
    strcat(str, sprintf("Bill Date: %i/%02d:%02d", date[2], date[3], date[4]));
    ShowPlayerDialog(playerid, DIALOG_INVOICE_RETURN, DIALOG_STYLE_LIST, "Invoice Information", str, "Return", "");
    return 1;
}
stock LegacyBill_Pay(playerid,billid)
{
    if(pData[playerid][pBankRek] < 1) return Error(playerid,"Kamu harus memiliki rekening bank untuk membayar invoice.");
    if(!Iter_Contains(tagihan,billid)||bilData[billid][bilTarget]!=pData[playerid][pID])
        return Error(playerid,"Invoice tidak valid atau sudah dibayar.");
    new query[192];
    mysql_format(g_SQL,query,sizeof(query),"CALL Bill_Pay(%d,%d)",pData[playerid][pID],billid);
    mysql_tquery(g_SQL,query,"LegacyBill_OnPaid","ddd",playerid,pData[playerid][pID],billid);
    return 1;
}
forward LegacyBill_OnPaid(playerid,playerdbid,billid);
public LegacyBill_OnPaid(playerid,playerdbid,billid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    new success,reason,amount,balance;
    if(!cache_num_rows()) return Error(playerid,"Pembayaran invoice gagal diproses.");
    cache_get_value_name_int(0,"success",success);
    cache_get_value_name_int(0,"reason",reason);
    cache_get_value_name_int(0,"amount",amount);
    cache_get_value_name_int(0,"balance",balance);
    if(!success)
    {
        if(reason==1) Error(playerid,"Invoice tidak ditemukan atau sudah dibayar.");
        else if(reason==2) Error(playerid,"Saldo rekening tidak mencukupi.");
        else if(reason==3) Error(playerid,"Kamu belum memiliki rekening bank.");
        else Error(playerid,"Pembayaran invoice gagal.");
        return 1;
    }
    pData[playerid][pBankMoney]=balance;
    if(Iter_Contains(tagihan,billid)) Iter_Remove(tagihan,billid);
    Info(playerid,"Invoice %s berhasil dibayar sebesar %s.",bilData[billid][bilName],FormatMoney(amount));
    SendFactionMessage(bilData[billid][bilType],COLOR_WHITE,""LB_E"[Pay Invoice] "WHITE_E"%s telah membayar invoice "YELLOW_E"%s "WHITE_E"sebesar "GREEN_E"%s",bilData[billid][billTargetName],bilData[billid][bilName],FormatMoney(amount));
    return 1;
}
forward LegacyBill_AutoPayTick();
public LegacyBill_AutoPayTick()
{
    mysql_tquery(g_SQL,"SELECT bid FROM bill WHERE status=0 AND due_time>0 AND due_time<=UNIX_TIMESTAMP() ORDER BY due_time,bid LIMIT 25","LegacyBill_OnDueList");
    return 1;
}
forward LegacyBill_OnDueList();
public LegacyBill_OnDueList()
{
    new rows=cache_num_rows();
    for(new i;i<rows;i++)
    {
        new billid,query[128];
        cache_get_value_name_int(i,"bid",billid);
        mysql_format(g_SQL,query,sizeof(query),"CALL Bill_AutoPay(%d)",billid);
        mysql_tquery(g_SQL,query,"LegacyBill_OnAutoPaid","d",billid);
    }
    return 1;
}
forward LegacyBill_OnAutoPaid(billid);
public LegacyBill_OnAutoPaid(billid)
{
    if(!cache_num_rows()) return 1;
    new success,reason,amount,balance,targetid;
    cache_get_value_name_int(0,"success",success);
    cache_get_value_name_int(0,"reason",reason);
    cache_get_value_name_int(0,"amount",amount);
    cache_get_value_name_int(0,"balance",balance);
    cache_get_value_name_int(0,"target",targetid);
    foreach(new i:Player)
    {
        if(pData[i][pID]!=targetid) continue;
        if(!success)
        {
            if((reason==2||reason==3) && gettime()-GetPVarInt(i,"BILL_INVOICE_WARN")>=1800)
            {
                SetPVarInt(i,"BILL_INVOICE_WARN",gettime());
                if(reason==2)
                    Error(i,"Invoice #%d jatuh tempo, tetapi saldo rekening belum mencukupi. Sistem akan mencoba kembali otomatis.",billid);
                else
                    Error(i,"Invoice #%d jatuh tempo, tetapi rekening bank belum tersedia. Sistem akan mencoba kembali otomatis.",billid);
            }
            break;
        }
        pData[i][pBankMoney]=balance;
        Info(i,"Invoice #%d jatuh tempo dan otomatis dibayar sebesar %s.",billid,FormatMoney(amount));
        break;
    }
    if(success && Iter_Contains(tagihan,billid)) Iter_Remove(tagihan,billid);
    return 1;
}
