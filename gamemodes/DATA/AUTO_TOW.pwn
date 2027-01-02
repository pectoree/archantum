// Auto Tow scheduler using the supplied 17-TextDraw insurance panel.
new Text:AspakTD[17];
new AutoTowTimer;
new AutoTowHideTimer;
new AutoTowSeconds;

    stock AutoTow_Init()
    {
    AspakTD[0] = TextDrawCreate(420.199005, 358.993988, "LD_SPAC:white");
    TextDrawFont(AspakTD[0], 4);
    TextDrawTextSize(AspakTD[0], 160.000000, 120.000000);
    TextDrawColor(AspakTD[0], 0xFF000050);
    TextDrawBackgroundColor(AspakTD[0], 0x000000FF);
    TextDrawSetSelectable(AspakTD[0], 0);

    AspakTD[1] = TextDrawCreate(420.199005, 354.993988, "LD_SPAC:white");
    TextDrawFont(AspakTD[1], 4);
    TextDrawTextSize(AspakTD[1], 160.000000, 4.000000);
    TextDrawColor(AspakTD[1], 0x000000FF);
    TextDrawBackgroundColor(AspakTD[1], 0x000000FF);
    TextDrawSetSelectable(AspakTD[1], 0);

    AspakTD[2] = TextDrawCreate(416.199005, 354.993988, "LD_SPAC:white");
    TextDrawFont(AspakTD[2], 4);
    TextDrawTextSize(AspakTD[2], 4.000000, 157.044998);
    TextDrawColor(AspakTD[2], 0x000000FF);
    TextDrawBackgroundColor(AspakTD[2], 0x000000FF);
    TextDrawSetSelectable(AspakTD[2], 0);

    AspakTD[3] = TextDrawCreate(580.198975, 354.993988, "LD_SPAC:white");
    TextDrawFont(AspakTD[3], 4);
    TextDrawTextSize(AspakTD[3], 4.000000, 157.044998);
    TextDrawColor(AspakTD[3], 0x000000FF);
    TextDrawBackgroundColor(AspakTD[3], 0x000000FF);
    TextDrawSetSelectable(AspakTD[3], 0);

    AspakTD[4] = TextDrawCreate(422.130096, 362.711639, "hud:radar_impound");
    TextDrawFont(AspakTD[4], 4);
    TextDrawTextSize(AspakTD[4], 37.001812, 43.366020);
    TextDrawColor(AspakTD[4], 0xFFFFFFFF);
    TextDrawBackgroundColor(AspakTD[4], 0x000000FF);
    TextDrawSetSelectable(AspakTD[4], 0);

    AspakTD[5] = TextDrawCreate(477.765472, 358.727905, "ASURANSI PAKSA");
    TextDrawLetterSize(AspakTD[5], 0.349014, 1.690336);
    TextDrawTextSize(AspakTD[5], 640.000000, 0.000000);
    TextDrawAlignment(AspakTD[5], 1);
    TextDrawColor(AspakTD[5], 0xFFFFFFFF);
    TextDrawSetShadow(AspakTD[5], 0);
    TextDrawSetOutline(AspakTD[5], 0);
    TextDrawBackgroundColor(AspakTD[5], 0x000000FF);
    TextDrawFont(AspakTD[5], 1);
    TextDrawSetProportional(AspakTD[5], 1);
    TextDrawSetSelectable(AspakTD[5], 0);

    AspakTD[6] = TextDrawCreate(460.765015, 378.002808, "Asuransi paksa telah dijalankan oleh");
    TextDrawLetterSize(AspakTD[6], 0.216823, 1.050114);
    TextDrawTextSize(AspakTD[6], 640.000000, 0.000000);
    TextDrawAlignment(AspakTD[6], 1);
    TextDrawColor(AspakTD[6], 0xFFFFFFFF);
    TextDrawSetShadow(AspakTD[6], 0);
    TextDrawSetOutline(AspakTD[6], 0);
    TextDrawBackgroundColor(AspakTD[6], 0x000000FF);
    TextDrawFont(AspakTD[6], 1);
    TextDrawSetProportional(AspakTD[6], 1);
    TextDrawSetSelectable(AspakTD[6], 0);

    AspakTD[7] = TextDrawCreate(460.765015, 387.002808, "server untuk membersihkan kendaraan");
    TextDrawLetterSize(AspakTD[7], 0.216823, 1.050114);
    TextDrawTextSize(AspakTD[7], 640.000000, 0.000000);
    TextDrawAlignment(AspakTD[7], 1);
    TextDrawColor(AspakTD[7], 0xFFFFFFFF);
    TextDrawSetShadow(AspakTD[7], 0);
    TextDrawSetOutline(AspakTD[7], 0);
    TextDrawBackgroundColor(AspakTD[7], 0x000000FF);
    TextDrawFont(AspakTD[7], 1);
    TextDrawSetProportional(AspakTD[7], 1);
    TextDrawSetSelectable(AspakTD[7], 0);

    AspakTD[8] = TextDrawCreate(460.765015, 396.002808, "yang tidak dinaiki atau tidak terpakai.");
    TextDrawLetterSize(AspakTD[8], 0.216823, 1.050114);
    TextDrawTextSize(AspakTD[8], 640.000000, 0.000000);
    TextDrawAlignment(AspakTD[8], 1);
    TextDrawColor(AspakTD[8], 0xFFFFFFFF);
    TextDrawSetShadow(AspakTD[8], 0);
    TextDrawSetOutline(AspakTD[8], 0);
    TextDrawBackgroundColor(AspakTD[8], 0x000000FF);
    TextDrawFont(AspakTD[8], 1);
    TextDrawSetProportional(AspakTD[8], 1);
    TextDrawSetSelectable(AspakTD[8], 0);

    AspakTD[9] = TextDrawCreate(460.765015, 405.002808, "Silahkan masukan kendaraan ke garasi");
    TextDrawLetterSize(AspakTD[9], 0.216823, 1.050114);
    TextDrawTextSize(AspakTD[9], 640.000000, 0.000000);
    TextDrawAlignment(AspakTD[9], 1);
    TextDrawColor(AspakTD[9], 0xFFFFFFFF);
    TextDrawSetShadow(AspakTD[9], 0);
    TextDrawSetOutline(AspakTD[9], 0);
    TextDrawBackgroundColor(AspakTD[9], 0x000000FF);
    TextDrawFont(AspakTD[9], 1);
    TextDrawSetProportional(AspakTD[9], 1);
    TextDrawSetSelectable(AspakTD[9], 0);

    AspakTD[10] = TextDrawCreate(460.765015, 414.002808, "terdekat agar tidak terkena");
    TextDrawLetterSize(AspakTD[10], 0.216823, 1.050114);
    TextDrawTextSize(AspakTD[10], 640.000000, 0.000000);
    TextDrawAlignment(AspakTD[10], 1);
    TextDrawColor(AspakTD[10], 0xFFFFFFFF);
    TextDrawSetShadow(AspakTD[10], 0);
    TextDrawSetOutline(AspakTD[10], 0);
    TextDrawBackgroundColor(AspakTD[10], 0x000000FF);
    TextDrawFont(AspakTD[10], 1);
    TextDrawSetProportional(AspakTD[10], 1);
    TextDrawSetSelectable(AspakTD[10], 0);

    AspakTD[11] = TextDrawCreate(460.765015, 423.002808, "asuransi paksa.");
    TextDrawLetterSize(AspakTD[11], 0.216823, 1.050114);
    TextDrawTextSize(AspakTD[11], 640.000000, 0.000000);
    TextDrawAlignment(AspakTD[11], 1);
    TextDrawColor(AspakTD[11], 0xFFFFFFFF);
    TextDrawSetShadow(AspakTD[11], 0);
    TextDrawSetOutline(AspakTD[11], 0);
    TextDrawBackgroundColor(AspakTD[11], 0x000000FF);
    TextDrawFont(AspakTD[11], 1);
    TextDrawSetProportional(AspakTD[11], 1);
    TextDrawSetSelectable(AspakTD[11], 0);

    AspakTD[12] = TextDrawCreate(477.199005, 375.993988, "LD_SPAC:white");
    TextDrawFont(AspakTD[12], 4);
    TextDrawTextSize(AspakTD[12], 85.000000, 2.000000);
    TextDrawColor(AspakTD[12], 0x000000FF);
    TextDrawBackgroundColor(AspakTD[12], 0x000000FF);
    TextDrawSetSelectable(AspakTD[12], 0);

    AspakTD[13] = TextDrawCreate(575.938599, 439.156830, "REPUBLIK ROLEPLAY");
    TextDrawLetterSize(AspakTD[13], 0.211626, 1.024944);
    TextDrawTextSize(AspakTD[13], 640.000000, 0.000000);
    TextDrawAlignment(AspakTD[13], 3);
    TextDrawColor(AspakTD[13], 0xFFFFFFFF);
    TextDrawSetShadow(AspakTD[13], 0);
    TextDrawSetOutline(AspakTD[13], 0);
    TextDrawBackgroundColor(AspakTD[13], 0x000000FF);
    TextDrawFont(AspakTD[13], 2);
    TextDrawSetProportional(AspakTD[13], 1);
    TextDrawSetSelectable(AspakTD[13], 0);

    AspakTD[14] = TextDrawCreate(505.199005, 450.157013, "LD_SPAC:white");
    TextDrawFont(AspakTD[14], 4);
    TextDrawTextSize(AspakTD[14], 78.000000, 2.000000);
    TextDrawColor(AspakTD[14], 0x000000FF);
    TextDrawBackgroundColor(AspakTD[14], 0x000000FF);
    TextDrawSetSelectable(AspakTD[14], 0);

    AspakTD[15] = TextDrawCreate(439.985992, 414.366425, "01:30");
    TextDrawLetterSize(AspakTD[15], 0.349014, 1.690336);
    TextDrawTextSize(AspakTD[15], 640.000000, 0.000000);
    TextDrawAlignment(AspakTD[15], 2);
    TextDrawColor(AspakTD[15], 0xFFFFFFFF);
    TextDrawSetShadow(AspakTD[15], 0);
    TextDrawSetOutline(AspakTD[15], 0);
    TextDrawBackgroundColor(AspakTD[15], 0x000000FF);
    TextDrawFont(AspakTD[15], 1);
    TextDrawSetProportional(AspakTD[15], 1);
    TextDrawSetSelectable(AspakTD[15], 0);

    AspakTD[16] = TextDrawCreate(439.985992, 426.366425, "MENIT");
    TextDrawLetterSize(AspakTD[16], 0.349014, 1.690336);
    TextDrawTextSize(AspakTD[16], 640.000000, 0.000000);
    TextDrawAlignment(AspakTD[16], 2);
    TextDrawColor(AspakTD[16], 0xFFFFFFFF);
    TextDrawSetShadow(AspakTD[16], 0);
    TextDrawSetOutline(AspakTD[16], 0);
    TextDrawBackgroundColor(AspakTD[16], 0x000000FF);
    TextDrawFont(AspakTD[16], 1);
    TextDrawSetProportional(AspakTD[16], 1);
    TextDrawSetSelectable(AspakTD[16], 0);
    TextDrawSetString(AspakTD[5], "AUTO TOW");
    TextDrawSetString(AspakTD[6], "Kendaraan kosong akan dipindahkan");
    TextDrawSetString(AspakTD[7], "ke menu Insurance setelah countdown.");
    TextDrawSetString(AspakTD[8], "Kendaraan yang sedang dinaiki tidak");
    TextDrawSetString(AspakTD[9], "akan ditarik oleh sistem Auto Tow.");
    TextDrawSetString(AspakTD[10], "Pastikan kendaraan disimpan di garasi");
    TextDrawSetString(AspakTD[11], "jika tidak ingin masuk Insurance.");
    TextDrawSetString(AspakTD[13], "ARCHANTUM ROLEPLAY");
    return 1;
}

stock AutoTow_UpdateClock()
{
    new clockText[16];
    format(clockText, sizeof(clockText), "%02d:%02d", AutoTowSeconds / 60, AutoTowSeconds % 60);
    TextDrawSetString(AspakTD[15], clockText);
    return 1;
}

stock AutoTow_ShowUI()
{
    for(new i; i < 17; i++) TextDrawShowForAll(AspakTD[i]);
    return 1;
}

forward AutoTow_HideUI();
public AutoTow_HideUI()
{
    for(new i; i < 17; i++) TextDrawHideForAll(AspakTD[i]);
    AutoTowHideTimer = 0;
    return 1;
}

stock AutoTow_Start(playerid, minutes)
{
    if(minutes < 1 || minutes > 180)
        return Error(playerid, "Waktu Auto Tow harus 1 sampai 180 menit.");

    if(AutoTowTimer) KillTimer(AutoTowTimer);
    if(AutoTowHideTimer)
    {
        KillTimer(AutoTowHideTimer);
        AutoTowHideTimer = 0;
    }

    AutoTowSeconds = minutes * 60;
    TextDrawSetString(AspakTD[5], "AUTO TOW");
    TextDrawSetString(AspakTD[6], "Sistem Auto Tow akan berjalan.");
    TextDrawSetString(AspakTD[7], "Kendaraan kosong tanpa penumpang");
    TextDrawSetString(AspakTD[8], "akan dipindahkan ke tempat Insurance.");
    TextDrawSetString(AspakTD[9], "Kendaraan yang sedang dinaiki");
    TextDrawSetString(AspakTD[10], "dan kendaraan dalam garasi aman.");
    TextDrawSetString(AspakTD[11], "Waktu tersisa ditampilkan di bawah.");
    TextDrawSetString(AspakTD[13], "ARCHANTUM ROLEPLAY");
    AutoTow_UpdateClock();
    AutoTow_ShowUI();

    AutoTowTimer = SetTimer("AutoTow_Tick", 1000, true);
    if(!AutoTowTimer)
    {
        AutoTowSeconds = 0;
        AutoTow_HideUI();
        return Error(playerid, "Timer Auto Tow gagal dibuat.");
    }

    new msg[128];
    format(msg, sizeof(msg), "Admin %s memulai Auto Tow. Kendaraan kosong akan masuk Insurance dalam %d menit.",
        pData[playerid][pAdminname], minutes);
    SendClientMessageToAll(0xFFA541FF, msg);
    foreach(new onlineid : Player) PlayerPlaySound(onlineid,6003,0.0,0.0,0.0);
    return 1;
}

stock AutoTow_Execute()
{
    new moved, vehicleid, occupied, query[2248], tempString[56];
    foreach(new i : PVehicles)
    {
        vehicleid = pvData[i][cVeh];
        if(vehicleid == 0 || !IsValidVehicle(vehicleid)) continue;
        if(pvData[i][cOwner] < 0 || pvData[i][cClaim] != 0) continue;
        if(pvData[i][cParkid] != -1 || pvData[i][cRent] != 0) continue;

        occupied = 0;
        foreach(new pid : Player)
        {
            if(IsPlayerConnected(pid) && IsPlayerInVehicle(pid, vehicleid))
            {
                occupied = 1;
                break;
            }
        }
        if(occupied) continue;

        Vehicle_GetStatus(i);
        pvData[i][cClaim] = 1;
        pvData[i][cClaimTime] = 0;
        pvData[i][cParkid] = -1;

        mysql_format(g_SQL, query, sizeof(query), "UPDATE `vehicle` SET ");
        mysql_format(g_SQL, query, sizeof(query), "%s`x`='%f', ", query, pvData[i][cPosX]);
        mysql_format(g_SQL, query, sizeof(query), "%s`y`='%f', ", query, pvData[i][cPosY]);
        mysql_format(g_SQL, query, sizeof(query), "%s`z`='%f', ", query, pvData[i][cPosZ] + 0.1);
        mysql_format(g_SQL, query, sizeof(query), "%s`a`='%f', ", query, pvData[i][cPosA]);
        mysql_format(g_SQL, query, sizeof(query), "%s`health`='%f', ", query, pvData[i][cHealth]);
        mysql_format(g_SQL, query, sizeof(query), "%s`fuel`=%d, ", query, pvData[i][cFuel]);
        mysql_format(g_SQL, query, sizeof(query), "%s`int`=%d, ", query, pvData[i][cInt]);
        mysql_format(g_SQL, query, sizeof(query), "%s`price`=%d, ", query, pvData[i][cPrice]);
        mysql_format(g_SQL, query, sizeof(query), "%s`vw`=%d, ", query, pvData[i][cVw]);
        mysql_format(g_SQL, query, sizeof(query), "%s`model`=%d, ", query, pvData[i][cModel]);
        mysql_format(g_SQL, query, sizeof(query), "%s`name`='%e', ", query, pvData[i][cName]);
        mysql_format(g_SQL, query, sizeof(query), "%s`locked`=%d, `insu`=%d, ", query, pvData[i][cLocked], pvData[i][cInsu]);
        mysql_format(g_SQL, query, sizeof(query), "%s`claim`=1, `claim_time`=0, ", query);
        mysql_format(g_SQL, query, sizeof(query), "%s`plate`='%e', `plate_time`=%d, ", query, pvData[i][cPlate], pvData[i][cPlateTime]);
        mysql_format(g_SQL, query, sizeof(query), "%s`ticket`=%d, `parkid`=-1, ", query, pvData[i][cTicket]);
        mysql_format(g_SQL, query, sizeof(query), "%s`color1`=%d, `color2`=%d, ", query, pvData[i][cColor1], pvData[i][cColor2]);
        mysql_format(g_SQL, query, sizeof(query), "%s`paintjob`=%d, `neon`=%d, ", query, pvData[i][cPaintJob], pvData[i][cNeon]);
        mysql_format(g_SQL, query, sizeof(query), "%s`damage0`=%d, `damage1`=%d, `damage2`=%d, `damage3`=%d, ",
            query, pvData[i][cDamage0], pvData[i][cDamage1], pvData[i][cDamage2], pvData[i][cDamage3]);
        for(new z; z < 17; z++)
        {
            format(tempString, sizeof(tempString), "mod%d", z);
            mysql_format(g_SQL, query, sizeof(query), "%s`%s`=%d, ", query, tempString, pvData[i][cMod][z]);
        }
        mysql_format(g_SQL, query, sizeof(query), "%s`lumber`=%d, `product`=%d, ", query, pvData[i][cLumber], pvData[i][cProduct]);
        for(new gun; gun < 5; gun++)
            mysql_format(g_SQL, query, sizeof(query), "%s`Weapon%d`=%d, `Ammo%d`=%d, ", query, gun + 1, pvData[i][cGun][gun], gun + 1, pvData[i][cAmmo][gun]);
        mysql_format(g_SQL, query, sizeof(query), "%s`component`=%d, `material`=%d, `seed`=%d, ", query, pvData[i][cComponent], pvData[i][cMaterial], pvData[i][cSeed]);
        mysql_format(g_SQL, query, sizeof(query), "%s`marijuana`=%d, `money`=%d, `gasoil`=%d, ", query, pvData[i][cMarijuana], pvData[i][cMoney], pvData[i][cGasOil]);
        mysql_format(g_SQL, query, sizeof(query), "%s`rental_remaining`=%d, `rental`=%d WHERE `id`=%d",
            query, pvData[i][cRentRemaining], pvData[i][cRent], pvData[i][cID]);
        mysql_tquery(g_SQL, query);

        RemoveVehicleToys(vehicleid);
        DestroyVehicle(vehicleid);
        pvData[i][cVeh] = 0;
        moved++;

        foreach(new pid : Player)
        {
            if(IsPlayerConnected(pid) && pData[pid][pID] == pvData[i][cOwner])
                Info(pid, "Kendaraanmu dipindahkan ke Insurance oleh Auto Tow. Ambil melalui /claimpv di kantor asuransi.");
        }
    }
    return moved;
}

forward AutoTow_Tick();
public AutoTow_Tick()
{
    if(AutoTowSeconds > 0) AutoTowSeconds--;
    if(AutoTowSeconds > 0)
    {
        AutoTow_UpdateClock();
        return 1;
    }

    if(AutoTowTimer)
    {
        KillTimer(AutoTowTimer);
        AutoTowTimer = 0;
    }

    new moved = AutoTow_Execute();
    TextDrawSetString(AspakTD[5], "AUTO TOW SELESAI");
    TextDrawSetString(AspakTD[6], "Proses Auto Tow telah selesai.");
    TextDrawSetString(AspakTD[7], "Kendaraan kosong dipindahkan:");
    new resultText[64];
    format(resultText, sizeof(resultText), "%d kendaraan masuk Insurance.", moved);
    TextDrawSetString(AspakTD[8], resultText);
    TextDrawSetString(AspakTD[9], "Kendaraan yang sedang dinaiki");
    TextDrawSetString(AspakTD[10], "atau tersimpan di garasi tidak ditarik.");
    TextDrawSetString(AspakTD[11], "Gunakan /claimpv untuk mengambilnya.");
    TextDrawSetString(AspakTD[15], "00:00");
    TextDrawSetString(AspakTD[16], "SELESAI");
    if(AutoTowHideTimer) KillTimer(AutoTowHideTimer);
    AutoTowHideTimer = SetTimer("AutoTow_HideUI", 8000, false);

    new msg[96];
    format(msg, sizeof(msg), "Auto Tow selesai: %d kendaraan dipindahkan ke Insurance.", moved);
    SendClientMessageToAll(0xFFA541FF, msg);
    foreach(new onlineid : Player) PlayerPlaySound(onlineid,6003,0.0,0.0,0.0);
    return 1;
}
