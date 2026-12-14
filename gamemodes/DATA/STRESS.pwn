
// ============================================================================
// STRESS SYSTEM - Archantum RP
// 1 point / 10800 weighted seconds: 3 hours normal, 2 hours while working.
// ============================================================================
#define STRESS_POINT_SECONDS 216
stock Stress_EnsureTimer(playerid)
{
    if(!IsPlayerConnected(playerid) || !pData[playerid][IsLoggedIn] || !pData[playerid][pSpawned]) return 0;
    if(pData[playerid][pStressTimer] == 0) pData[playerid][pStressTimer] = SetTimerEx("Stress_Tick", 1000, true, "i", playerid);
    return 1;
}
stock Stress_StopTimer(playerid)
{
    if(pData[playerid][pStressTimer] != 0) { KillTimer(pData[playerid][pStressTimer]); pData[playerid][pStressTimer] = 0; }
    if(IsPlayerConnected(playerid)) { PlayerTextDrawHide(playerid, StressRedScreen[playerid]); pData[playerid][pStressDizzyActive] = false; }
    return 1;
}
stock bool:Stress_IsWorking(playerid)
{
    if(pData[playerid][pActivityTime] > 0 && (pData[playerid][pJob] > 0 || pData[playerid][pJob2] > 0 || pData[playerid][pSideJob] > 0)) return true;
    if(pData[playerid][pInFish] > 0 || pData[playerid][pHarvestID] != -1 || pData[playerid][CuttingTreeID] != -1) return true;
    if(pData[playerid][pMinerStatus] > 0 || pData[playerid][pTaxiDuty] > 0 || pData[playerid][pMechDuty] > 0) return true;
    if(pData[playerid][pJobdagingduty] || pData[playerid][pJobmilkduty]) return true;
    return false;
}
stock Stress_SwerveVehicle(playerid)
{
    if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER) return 0;
    new vehicleid = GetPlayerVehicleID(playerid);
    if(!IsValidVehicle(vehicleid)) return 0;

    new stress = pData[playerid][pStress];
    if(stress <= 80) return 0;

    new Float:vx, Float:vy, Float:vz, Float:angle;
    GetVehicleVelocity(vehicleid, vx, vy, vz);
    if((vx * vx) + (vy * vy) < 0.01) return 0;
    GetVehicleZAngle(vehicleid, angle);

    // Gangguan kemudi meningkat bertahap mengikuti tingkat Stress.
    new turns = 1;
    if(stress >= 90) turns = 2;
    if(stress >= 98) turns = 3;

    new Float:strength = 0.20 + (float(stress - 80) * 0.025);
    for(new turn; turn < turns; turn++)
    {
        new Float:direction = (random(2) == 0) ? strength : -strength;
        vx += floatsin(angle, degrees) * direction;
        vy -= floatcos(angle, degrees) * direction;
    }
    SetVehicleVelocity(vehicleid, vx, vy, vz);
    return 1;
}
stock Stress_ApplyScreenWave(playerid)
{
    new stress = pData[playerid][pStress];
    if(stress <= 80)
    {
        if(pData[playerid][pStressDizzyActive])
        {
            // Jangan menghapus efek sakit/mabuk lain yang memakai level lebih tinggi.
            if(GetPlayerDrunkLevel(playerid) <= 6000) SetPlayerDrunkLevel(playerid, 0);
            pData[playerid][pStressDizzyActive] = false;
        }
        return 0;
    }

    // Intensitas gelombang layar bertambah seiring naiknya Stress.
    new waveLevel = 2000 + ((stress - 80) * 200);
    if(waveLevel > 6000) waveLevel = 6000;
    if(GetPlayerDrunkLevel(playerid) <= 6000 || pData[playerid][pStressDizzyActive])
        SetPlayerDrunkLevel(playerid, waveLevel);
    pData[playerid][pStressDizzyActive] = true;
    return 1;
}
stock Stress_ShowCriticalScreen(playerid)
{
    if(pData[playerid][pStress] >= 100) { PlayerTextDrawShow(playerid, StressRedScreen[playerid]); SetTimerEx("Stress_HideCriticalScreen", 1200, false, "i", playerid); }
    return 1;
}
forward Stress_HideCriticalScreen(playerid);
public Stress_HideCriticalScreen(playerid)
{
    if(IsPlayerConnected(playerid)) PlayerTextDrawHide(playerid, StressRedScreen[playerid]);
    return 1;
}
stock Stress_ApplyChange(playerid, oldStress)
{
    new current = pData[playerid][pStress];
    if(oldStress < 50 && current >= 50) ShowNotifStress(playerid, "Stress mulai meningkat. Istirahatlah sejenak.", 6000);
    if(oldStress < 80 && current >= 80) ShowNotifStress(playerid, "Stress tinggi. Kondisi karakter mulai terganggu.", 6000);
    if(oldStress <= 80 && current > 80)
    {
        pData[playerid][pStressEffectSeconds] = 0;
        ShowNotifStress(playerid, "Stress melewati 80. Pusing dan gangguan kemudi aktif.", 7000);
        if(GetPlayerState(playerid) == PLAYER_STATE_DRIVER) Stress_SwerveVehicle(playerid);
        else if(GetPlayerState(playerid) == PLAYER_STATE_ONFOOT) { ApplyAnimation(playerid, "PED", "WALK_DRUNK", 4.1, 1, 1, 1, 1, 1, 1); pData[playerid][pStressDizzyActive] = true; }
    }
    if(oldStress < 100 && current >= 100)
    {
        pData[playerid][pStressCriticalSeconds] = 0;
        ShowNotifStress(playerid, "Stress mencapai 100. Kondisi kritis: kesehatan berkurang.", 7000);
        Stress_ShowCriticalScreen(playerid);
    }
    if(current <= 80)
    {
        pData[playerid][pStressEffectSeconds] = 0;
        if(pData[playerid][pStressDizzyActive]) { ClearAnimations(playerid, 1); StopLoopingAnim(playerid); pData[playerid][pStressDizzyActive] = false; }
        PlayerTextDrawHide(playerid, StressRedScreen[playerid]);
    }
    if(current < 100) pData[playerid][pStressCriticalSeconds] = 0;
    return 1;
}
stock Stress_SetValue(playerid, value)
{
    if(value < 0) value = 0;
    if(value > 100) value = 100;
    new oldStress = pData[playerid][pStress];
    pData[playerid][pStress] = value;
    pData[playerid][pStressElapsed] = 0;
    pData[playerid][pStressCriticalSeconds] = 0;
    pData[playerid][pStressEffectSeconds] = 0;
    Stress_ApplyChange(playerid, oldStress);
    if(pData[playerid][IsLoggedIn] && pData[playerid][pID] > 0)
    {
        new query[128];
        mysql_format(g_SQL, query, sizeof(query), "UPDATE `players` SET `stress` = '%d' WHERE `reg_id` = '%d'", value, pData[playerid][pID]);
        mysql_tquery(g_SQL, query);
    }
    return 1;
}
forward Stress_Tick(playerid);
public Stress_Tick(playerid)
{
    if(!IsPlayerConnected(playerid)) return 0;
    if(!pData[playerid][IsLoggedIn] || !pData[playerid][pSpawned] || pData[playerid][pGender] == 0) return 1;
    if(pData[playerid][pInjured] || pData[playerid][pHospital]) return 1;
    new oldStress = pData[playerid][pStress];
    if(pData[playerid][pStress] < 100)
    {
        pData[playerid][pStressElapsed] += Stress_IsWorking(playerid) ? 3 : 2;
        while(pData[playerid][pStressElapsed] >= STRESS_POINT_SECONDS && pData[playerid][pStress] < 100) { pData[playerid][pStressElapsed] -= STRESS_POINT_SECONDS; pData[playerid][pStress]++; }
        if(pData[playerid][pStress] != oldStress) Stress_ApplyChange(playerid, oldStress);
    }
    if(pData[playerid][pStress] > 80)
    {
        pData[playerid][pStressEffectSeconds]++;
        Stress_ApplyScreenWave(playerid);
        if(GetPlayerState(playerid) == PLAYER_STATE_DRIVER) Stress_SwerveVehicle(playerid);
    }
    else Stress_ApplyScreenWave(playerid);
    if(pData[playerid][pStress] >= 100)
    {
        pData[playerid][pStressCriticalSeconds]++;
        if(pData[playerid][pStressCriticalSeconds] >= 30)
        {
            new Float:health;
            GetPlayerHealth(playerid, health);
            SetPlayerHealthEx(playerid, health - 2.0);
            Stress_ShowCriticalScreen(playerid);
            pData[playerid][pStressCriticalSeconds] = 0;
        }
    }
    return 1;
}
