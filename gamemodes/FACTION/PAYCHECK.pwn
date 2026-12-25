// Phone Paycheck wallet. Each entry unlocks independently after 30 minutes.
#define PC_DLG_LIST 61990
#define PC_MAX_LIST 20
new PC_Ids[MAX_PLAYERS][PC_MAX_LIST], PC_Count[MAX_PLAYERS];

stock Paycheck_ShowApp(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn])
        return Error(playerid,"Kamu harus login untuk membuka Paycheck.");
    if(pData[playerid][pBankRek]<1)
        return Error(playerid,"Paycheck App hanya tersedia jika kamu sudah memiliki rekening bank.");
    new query[384];
    mysql_format(g_SQL,query,sizeof(query),
        "SELECT id,info,amount,IF(available_at<=NOW(),'READY','WAIT') AS state,DATE_FORMAT(available_at,'%%d-%%m %%H:%%i') AS ready_at FROM player_paychecks WHERE owner=%d AND status=0 ORDER BY id DESC LIMIT %d",
        pData[playerid][pID],PC_MAX_LIST);
    mysql_tquery(g_SQL,query,"Paycheck_OnList","dd",playerid,pData[playerid][pID]);
    return 1;
}
forward Paycheck_OnList(playerid,playerdbid);
public Paycheck_OnList(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    PC_Count[playerid]=cache_num_rows();
    if(!PC_Count[playerid])
        return ShowPlayerDialog(playerid,DIALOG_UNUSED,DIALOG_STYLE_MSGBOX,"Paycheck","Belum ada paycheck yang menunggu pencairan.","Close","");
    new list[2048],line[160],info[64],statusText[12],ready[24];
    format(list,sizeof(list),"ID\tSumber\tNominal\tStatus\n");
    for(new i;i<PC_Count[playerid]&&i<PC_MAX_LIST;i++)
    {
        new amount;
        cache_get_value_name_int(i,"id",PC_Ids[playerid][i]);
        cache_get_value_name_int(i,"amount",amount);
        cache_get_value_name(i,"info",info,sizeof(info));
        cache_get_value_name(i,"state",statusText,sizeof(statusText));
        cache_get_value_name(i,"ready_at",ready,sizeof(ready));
        if(!strcmp(statusText,"READY",true))
            format(line,sizeof(line),"%d\t%s\t%s\tReady\n",PC_Ids[playerid][i],info,FormatMoney(amount));
        else
            format(line,sizeof(line),"%d\t%s\t%s\tTunggu %s\n",PC_Ids[playerid][i],info,FormatMoney(amount),ready);
        strcat(list,line);
    }
    ShowPlayerDialog(playerid,PC_DLG_LIST,DIALOG_STYLE_TABLIST_HEADERS,"Paycheck App",list,"Cairkan","Tutup");
    return 1;
}
stock Paycheck_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    #pragma unused inputtext
    if(dialogid!=PC_DLG_LIST) return 0;
    if(!response) return 1;
    if(pData[playerid][pBankRek]<1) return Error(playerid,"Buat rekening bank terlebih dahulu.");
    if(listitem<0||listitem>=PC_Count[playerid]||listitem>=PC_MAX_LIST)
        return Error(playerid,"Pilihan paycheck tidak valid. Buka ulang aplikasi.");
    new query[192],id=PC_Ids[playerid][listitem];
    mysql_format(g_SQL,query,sizeof(query),"CALL Paycheck_Claim(%d,%d)",pData[playerid][pID],id);
    mysql_tquery(g_SQL,query,"Paycheck_OnClaim","ddd",playerid,pData[playerid][pID],id);
    return 1;
}
forward Paycheck_OnClaim(playerid,playerdbid,paycheckid);
public Paycheck_OnClaim(playerid,playerdbid,paycheckid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid) return 1;
    if(!cache_num_rows()) return Error(playerid,"Paycheck gagal diproses.");
    new success,reason,amount,balance;
    cache_get_value_name_int(0,"success",success);
    cache_get_value_name_int(0,"reason",reason);
    cache_get_value_name_int(0,"amount",amount);
    cache_get_value_name_int(0,"balance",balance);
    if(!success)
    {
        if(reason==1) Error(playerid,"Paycheck belum siap. Setiap paycheck harus menunggu 30 menit sejak diterima.");
        else if(reason==2) Error(playerid,"Paycheck sudah dicairkan atau tidak ditemukan.");
        else if(reason==3) Error(playerid,"Rekening bank belum tersedia.");
        else Error(playerid,"Paycheck tidak dapat dicairkan.");
        return Paycheck_ShowApp(playerid);
    }
    pData[playerid][pBankMoney]=balance;
    Server_MinMoney(amount);
    Info(playerid,"Paycheck #%d berhasil dicairkan: %s masuk ke rekening.",paycheckid,FormatMoney(amount));
    Info(playerid,"Saldo rekening sekarang: %s.",FormatMoney(balance));
    return Paycheck_ShowApp(playerid);
}
