/*#define MAX_SALARY 15

enum E_SALARY
{
	salOwner,
	salInfo[16],
	salMoney,
	salDate[30]
};
new SalData[MAX_SALARY][E_SALARY];*/

forward Paycheck_ShowApp(playerid);
forward Paycheck_OnSalaryInserted(playerid,playerdbid);
public Paycheck_OnSalaryInserted(playerid,playerdbid)
{
    if(mysql_errno(g_SQL))
    {
        printf("[PAYCHECK] Failed to store salary entry for account %d.",playerdbid);
        return 1;
    }
    new salaryid=cache_insert_id(),query[160];
    if(salaryid<1) return 1;
    mysql_format(g_SQL,query,sizeof(query),"CALL Paycheck_AddSalary(%d,%d)",playerdbid,salaryid);
    mysql_tquery(g_SQL,query);
    if(IsPlayerConnected(playerid)&&pData[playerid][pID]==playerdbid)
        Info(playerid,"Gaji masuk ke Paycheck App. Setiap gaji dapat dicairkan setelah menunggu 30 menit.");
    return 1;
}
AddPlayerSalary(playerid, info[], money)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]<1||money<1) return false;
    new query[512],playerdbid=pData[playerid][pID];
    mysql_format(g_SQL,query,sizeof(query),
        "INSERT INTO salary(owner, info, money, date) VALUES ('%d', '%e', '%d', CURRENT_TIMESTAMP())",
        playerdbid,info,money);
    mysql_tquery(g_SQL,query,"Paycheck_OnSalaryInserted","dd",playerid,playerdbid);
    return true;
}
stock Paycheck_ProcessOnline(playerid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||pData[playerid][pPaycheck]<3600)
        return 0;
    new amount=pData[playerid][pOnDutyTime]+pData[playerid][pTaxiTime];
    if(amount>600) amount=600;
    pData[playerid][pPaycheck]=0;
    pData[playerid][pOnDutyTime]=0;
    pData[playerid][pTaxiTime]=0;
    UpdatePlayerData(playerid);
    if(amount>0)
    {
        AddPlayerSalary(playerid,"Duty/Taxi Paycheck",amount);
        PlayerPlaySound(playerid,1139,0.0,0.0,0.0);
    }
    else
        Info(playerid,"Periode paycheck selesai. Belum ada pendapatan duty/taxi untuk ditambahkan.");
    return 1;
}

alias:salary("mysalary")

CMD:salary(playerid, params[])
{
	DisplaySalary(playerid);
	return 1;
}


DisplaySalary(playerid)
{
	new query[512];
	mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM salary WHERE owner='%d' ORDER BY id ASC LIMIT 30", pData[playerid][pID]);
	mysql_query(g_SQL, query);
	new rows = cache_num_rows();
	if(rows) 
	{
		new list[2000], date[30], info[46], money, totalduty, gajiduty, totalsal, total;
		
		totalduty = pData[playerid][pOnDutyTime] + pData[playerid][pTaxiTime];
		if(totalduty > 600)
		{
			gajiduty = 600;
		}
		else
		{
			gajiduty = totalduty;
		}
		format(list, sizeof(list), ""WHITE_E"Date\tInfo\tAmmount\n");
		if(pData[playerid][pFaction] >= 1)
		{
			format(list, sizeof(list), "%sCurrent Time\tFaction\t"LG_E"%s\n", list, FormatMoney(gajiduty));
		}
		if(pData[playerid][pJob] == 1 || pData[playerid][pJob2] == 1)
		{
			format(list, sizeof(list), "%s"WHITE_E"Current Time\tTaxi Duty\t"LG_E"%s\n", list, FormatMoney(gajiduty));
		}
		for(new i; i < rows; ++i)
	    {
			cache_get_value_name(i, "info", info);
			cache_get_value_name(i, "date", date);
			cache_get_value_name_int(i, "money", money);
			
			format(list, sizeof(list), "%s"WHITE_E"%s\t%s\t"LG_E"%s\n", list, date, info, FormatMoney(money));
			totalsal += money;
		}
		total = gajiduty + totalsal;
		format(list, sizeof(list), "%s"WHITE_E"     \tTotal:\t"LG_E"%s\n", list, FormatMoney(total));
		
		new title[48];
		format(title, sizeof(title), "Salary: %s", pData[playerid][pName]);
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS, title, list, "Close", "");
	}
	else
	{
		new list[2000], totalduty, gajiduty;
		
		totalduty = pData[playerid][pOnDutyTime] + pData[playerid][pTaxiTime];
		if(totalduty > 500)
		{
			gajiduty = 500;
		}
		else
		{
			gajiduty = totalduty;
		}
		format(list, sizeof(list), ""WHITE_E"Date\tInfo\tAmmount\n");
		if(pData[playerid][pFaction] >= 1)
		{
			format(list, sizeof(list), "%sCurrent Time\tFaction\t"LG_E"%s\n", list, FormatMoney(gajiduty));
		}
		if(pData[playerid][pJob] == 1 || pData[playerid][pJob2] == 1)
		{
			format(list, sizeof(list), "%s"WHITE_E"Current Time\tTaxi Duty\t"LG_E"%s\n", list, FormatMoney(gajiduty));
		}
		format(list, sizeof(list), "%s"WHITE_E"     \tTotal:\t"LG_E"%s\n", list, FormatMoney(gajiduty));
		
		new title[48];
		format(title, sizeof(title), "Salary: %s", pData[playerid][pName]);
		ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS, title, list, "Close", "");
	}
	return 1;
}


DisplayPaycheck(playerid)
{
    return Paycheck_ShowApp(playerid);
}
