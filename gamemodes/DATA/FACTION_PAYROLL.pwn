//----------[ Faction Rank Payroll ]----------
// Rank-specific payroll. Offline time is never accrued.
// Player duty state remains stored in players.duty by the existing save/load path.

#define DIALOG_FACTION_PAYROLL_MAIN 31010
#define DIALOG_FACTION_PAYROLL_EDIT 31011
#define MAX_FACTION_PAYROLL_CONFIGS 32
#define FACTION_PAYROLL_SAVE_INTERVAL 10

new bool:gFactionPayrollLoaded;
new gFactionPayrollConfigCount[MAX_FACTION_ID + 1];
new gFactionPayrollRankID[MAX_FACTION_ID + 1][MAX_FACTION_PAYROLL_CONFIGS];
new gFactionPayrollAmount[MAX_FACTION_ID + 1][MAX_FACTION_PAYROLL_CONFIGS];
new gFactionPayrollInterval[MAX_FACTION_ID + 1][MAX_FACTION_PAYROLL_CONFIGS];
new bool:gFactionPayrollEnabled[MAX_FACTION_ID + 1][MAX_FACTION_PAYROLL_CONFIGS];

new bool:gFactionPayrollPlayerReady[MAX_PLAYERS];
new bool:gFactionPayrollPayoutPending[MAX_PLAYERS];
new gFactionPayrollPlayerFaction[MAX_PLAYERS];
new gFactionPayrollPlayerRank[MAX_PLAYERS];
new gFactionPayrollAccumulated[MAX_PLAYERS];
new gFactionPayrollSaveTick[MAX_PLAYERS];
new gFactionPayrollGlobalTimer;

stock FactionPayroll_FindConfig(factionid, rankid)
{
    if (factionid < 1 || factionid > MAX_FACTION_ID) return -1;
    for (new i; i < gFactionPayrollConfigCount[factionid]; i++)
        if (gFactionPayrollRankID[factionid][i] == rankid) return i;
    return -1;
}

stock FactionPayroll_Load()
{
    gFactionPayrollLoaded = false;
    mysql_tquery(g_SQL,
        "SELECT faction_id, rank_id, salary_amount, interval_seconds, enabled FROM faction_rank_payroll_config",
        "FactionPayroll_Loaded");
    return 1;
}

function FactionPayroll_Loaded()
{
    for (new f = 0; f <= MAX_FACTION_ID; f++)
        gFactionPayrollConfigCount[f] = 0;

    for (new row; row < cache_num_rows(); row++)
    {
        new factionid, rankid, amount, interval, enabled;
        cache_get_value_name_int(row, "faction_id", factionid);
        cache_get_value_name_int(row, "rank_id", rankid);
        cache_get_value_name_int(row, "salary_amount", amount);
        cache_get_value_name_int(row, "interval_seconds", interval);
        cache_get_value_name_int(row, "enabled", enabled);

        if (factionid < 1 || factionid > MAX_FACTION_ID || rankid < 1 || interval < 60)
            continue;

        new index = FactionPayroll_FindConfig(factionid, rankid);
        if (index == -1)
        {
            index = gFactionPayrollConfigCount[factionid];
            if (index >= MAX_FACTION_PAYROLL_CONFIGS) continue;
            gFactionPayrollConfigCount[factionid]++;
        }
        gFactionPayrollRankID[factionid][index] = rankid;
        gFactionPayrollAmount[factionid][index] = amount;
        gFactionPayrollInterval[factionid][index] = interval;
        gFactionPayrollEnabled[factionid][index] = (enabled != 0 && amount > 0);
    }
    gFactionPayrollLoaded = true;
    return 1;
}

stock FactionPayroll_Init()
{
    FactionPayroll_Load();
    if (gFactionPayrollGlobalTimer) KillTimer(gFactionPayrollGlobalTimer);
    gFactionPayrollGlobalTimer = SetTimer("FactionPayroll_GlobalTick", 1000, true);
    return 1;
}

stock FactionPayroll_SaveState(playerid)
{
    if (!gFactionPayrollPlayerReady[playerid] || pData[playerid][pID] < 1) return 0;

    new query[512];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO faction_rank_payroll_state (player_reg_id, faction_id, rank_id, accumulated_seconds) VALUES (%d, %d, %d, %d) ON DUPLICATE KEY UPDATE faction_id = VALUES(faction_id), rank_id = VALUES(rank_id), accumulated_seconds = VALUES(accumulated_seconds)",
        pData[playerid][pID],
        gFactionPayrollPlayerFaction[playerid],
        gFactionPayrollPlayerRank[playerid],
        gFactionPayrollAccumulated[playerid]);
    mysql_tquery(g_SQL, query);
    return 1;
}

stock FactionPayroll_OnPlayerLoaded(playerid)
{
    gFactionPayrollPlayerReady[playerid] = false;
    gFactionPayrollPayoutPending[playerid] = false;
    gFactionPayrollAccumulated[playerid] = 0;
    gFactionPayrollSaveTick[playerid] = 0;

    if (pData[playerid][pID] < 1)
        return 0;

    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT faction_id, rank_id, accumulated_seconds FROM faction_rank_payroll_state WHERE player_reg_id = %d LIMIT 1",
        pData[playerid][pID]);
    mysql_tquery(g_SQL, query, "FP_StateLoaded", "iii",
        playerid, pData[playerid][pID], g_MysqlRaceCheck[playerid]);
    return 1;
}

function FP_StateLoaded(playerid, regid, racecheck)
{
    if (!IsPlayerConnected(playerid) || pData[playerid][pID] != regid ||
        racecheck != g_MysqlRaceCheck[playerid])
        return 1;

    new savedFaction, savedRank, accumulated;
    if (cache_num_rows())
    {
        cache_get_value_name_int(0, "faction_id", savedFaction);
        cache_get_value_name_int(0, "rank_id", savedRank);
        cache_get_value_name_int(0, "accumulated_seconds", accumulated);
    }

    new currentFaction = pData[playerid][pFaction];
    new currentRank = pData[playerid][pFactionRank];

    // Keep progress when only the rank changes; a faction change starts a new clock.
    if (savedFaction == currentFaction && accumulated > 0)
        gFactionPayrollAccumulated[playerid] = accumulated;
    else
        gFactionPayrollAccumulated[playerid] = 0;

    gFactionPayrollPlayerFaction[playerid] = currentFaction;
    gFactionPayrollPlayerRank[playerid] = currentRank;
    gFactionPayrollPlayerReady[playerid] = true;
    FactionPayroll_SaveState(playerid);
    return 1;
}

stock FactionPayroll_SaveDisconnect(playerid)
{
    // Persist duty explicitly as well, including disconnect paths that skip UpdatePlayerData.
    if (pData[playerid][pID] > 0)
    {
        new dutyQuery[160];
        mysql_format(g_SQL, dutyQuery, sizeof(dutyQuery),
            "UPDATE players SET duty = %d WHERE reg_id = %d",
            pData[playerid][pOnDuty], pData[playerid][pID]);
        mysql_tquery(g_SQL, dutyQuery);
    }

    // Do not overwrite the atomic payout result with stale in-memory progress.
    if (gFactionPayrollPlayerReady[playerid] && !gFactionPayrollPayoutPending[playerid])
    {
        if (pData[playerid][pFaction] != gFactionPayrollPlayerFaction[playerid])
        {
            gFactionPayrollPlayerFaction[playerid] = pData[playerid][pFaction];
            gFactionPayrollPlayerRank[playerid] = pData[playerid][pFactionRank];
            gFactionPayrollAccumulated[playerid] = 0;
        }
        else if (pData[playerid][pFactionRank] != gFactionPayrollPlayerRank[playerid])
        {
            gFactionPayrollPlayerRank[playerid] = pData[playerid][pFactionRank];
        }
        FactionPayroll_SaveState(playerid);
    }
    gFactionPayrollPlayerReady[playerid] = false;
    gFactionPayrollPayoutPending[playerid] = false;
    gFactionPayrollAccumulated[playerid] = 0;
    gFactionPayrollPlayerFaction[playerid] = 0;
    gFactionPayrollPlayerRank[playerid] = 0;
    gFactionPayrollSaveTick[playerid] = 0;
    return 1;
}

forward FactionPayroll_GlobalTick();
public FactionPayroll_GlobalTick()
{
    if (!gFactionPayrollLoaded) return 1;

    foreach (new playerid : Player)
    {
        if (!pData[playerid][IsLoggedIn] || !gFactionPayrollPlayerReady[playerid])
            continue;

        if (pData[playerid][pFaction] != gFactionPayrollPlayerFaction[playerid])
        {
            gFactionPayrollPlayerFaction[playerid] = pData[playerid][pFaction];
            gFactionPayrollPlayerRank[playerid] = pData[playerid][pFactionRank];
            gFactionPayrollAccumulated[playerid] = 0;
            FactionPayroll_SaveState(playerid);
            continue;
        }

        if (pData[playerid][pFactionRank] != gFactionPayrollPlayerRank[playerid])
        {
            gFactionPayrollPlayerRank[playerid] = pData[playerid][pFactionRank];
            FactionPayroll_SaveState(playerid);
        }

        if (pData[playerid][pFaction] < 1 || pData[playerid][pFactionRank] < 1 ||
            pData[playerid][pOnDuty] < 1)
            continue;

        new index = FactionPayroll_FindConfig(
            gFactionPayrollPlayerFaction[playerid],
            gFactionPayrollPlayerRank[playerid]);
        if (index == -1 || !gFactionPayrollEnabled[gFactionPayrollPlayerFaction[playerid]][index])
            continue;

        new interval = gFactionPayrollInterval[gFactionPayrollPlayerFaction[playerid]][index];
        new amount = gFactionPayrollAmount[gFactionPayrollPlayerFaction[playerid]][index];
        if (interval < 60 || amount < 1 || gFactionPayrollPayoutPending[playerid])
            continue;

        gFactionPayrollAccumulated[playerid]++;
        gFactionPayrollSaveTick[playerid]++;

        if (gFactionPayrollAccumulated[playerid] >= interval)
        {
            new remaining = gFactionPayrollAccumulated[playerid] - interval;
            new query[512];
            gFactionPayrollPayoutPending[playerid] = true;

            // The money credit and clock deduction happen in one atomic UPDATE.
            // A reconnect cannot replay a completed payout.
            mysql_format(g_SQL, query, sizeof(query),
                "UPDATE players p INNER JOIN faction_rank_payroll_state s ON s.player_reg_id = p.reg_id SET p.money = p.money + %d, s.accumulated_seconds = %d, s.faction_id = %d, s.rank_id = %d, s.last_paid_at = CURRENT_TIMESTAMP() WHERE p.reg_id = %d AND p.faction = %d AND p.factionrank = %d AND s.faction_id = %d AND s.rank_id = %d",
                amount, remaining,
                gFactionPayrollPlayerFaction[playerid],
                gFactionPayrollPlayerRank[playerid],
                pData[playerid][pID],
                gFactionPayrollPlayerFaction[playerid],
                gFactionPayrollPlayerRank[playerid],
                gFactionPayrollPlayerFaction[playerid],
                gFactionPayrollPlayerRank[playerid]);

            mysql_tquery(g_SQL, query, "FactionPayroll_PayoutDone", "iiiiii",
                playerid, pData[playerid][pID], amount, remaining,
                gFactionPayrollPlayerFaction[playerid],
                gFactionPayrollPlayerRank[playerid]);
        }
        else if (gFactionPayrollSaveTick[playerid] >= FACTION_PAYROLL_SAVE_INTERVAL)
        {
            gFactionPayrollSaveTick[playerid] = 0;
            FactionPayroll_SaveState(playerid);
        }
    }
    return 1;
}

function FactionPayroll_PayoutDone(playerid, regid, amount, remaining, factionid, rankid)
{
    new affected = cache_affected_rows();
    if (IsPlayerConnected(playerid) && pData[playerid][pID] == regid)
    {
        gFactionPayrollPayoutPending[playerid] = false;
        if (affected > 0)
        {
            gFactionPayrollAccumulated[playerid] = remaining;
            gFactionPayrollSaveTick[playerid] = 0;
            GivePlayerMoneyEx(playerid, amount);
            AddPlayerSalary(playerid, "Faction Rank Paycheck", amount);
            Servers(playerid, "Paycheck faction masuk: %s. Progress berikutnya dimulai kembali.", FormatMoney(amount));
        }
        else
        {
            // The player may have changed faction/rank while the query was queued.
            FactionPayroll_SaveState(playerid);
        }
    }
    return 1;
}

stock FactionPayroll_CanManage(playerid, factionid)
{
    if (pData[playerid][pAdmin] >= 5) return 1;
    return (pData[playerid][pFaction] == factionid &&
        FactionCore_IsEnabled(factionid) &&
        FactionRank_HasPermission(playerid, "payroll.manage"));
}

stock FactionPayroll_Show(playerid, factionid)
{
    if (!FactionPayroll_CanManage(playerid, factionid))
        return Error(playerid, "Rank Anda tidak memiliki izin mengatur paycheck faction.");
    if (!FactionCore_IsKnown(factionid)) return Error(playerid, "Faction ID tidak ditemukan.");
    if (!gFactionRanksLoaded) return Error(playerid, "Data rank faction masih dimuat. Coba lagi sebentar.");

    new list[3000], rankName[MAX_FACTION_RANK_NAME], line[160], factionName[MAX_FACTION_NAME], title[96];
    FactionCore_GetName(factionid, factionName, sizeof(factionName));
    format(title, sizeof(title), "%s - Paycheck Management", factionName);
    format(list, sizeof(list), "Rank\tInterval\tSalary\tStatus\n");
    for (new i; i < gFactionRankCount[factionid]; i++)
    {
        new rankid = gFactionRankID[factionid][i];
        FactionRank_GetName(factionid, rankid, rankName, sizeof(rankName));
        new configIndex = FactionPayroll_FindConfig(factionid, rankid);
        new intervalMinutes, amount, enabled;
        if (configIndex != -1)
        {
            intervalMinutes = gFactionPayrollInterval[factionid][configIndex] / 60;
            amount = gFactionPayrollAmount[factionid][configIndex];
            enabled = gFactionPayrollEnabled[factionid][configIndex];
        }
        format(line, sizeof(line), "%s (%d)\t%d menit\t%s\t%s\n",
            rankName, rankid, intervalMinutes, FormatMoney(amount),
            enabled ? ("ON") : ("OFF"));
        strcat(list, line, sizeof(list));
    }

    SetPVarInt(playerid, "FP_Faction", factionid);
    ShowPlayerDialog(playerid, DIALOG_FACTION_PAYROLL_MAIN, DIALOG_STYLE_TABLIST_HEADERS,
        title, list, "Edit", "Close");
    return 1;
}

stock FactionPayroll_Edit(playerid, factionid, next[])
{
    if (!FactionPayroll_CanManage(playerid, factionid))
        return Error(playerid, "Rank Anda tidak memiliki izin mengatur paycheck faction.");
    if (next[0] == '\0')
        return FactionPayroll_Show(playerid, factionid);

    new rankid, minutes, amount;
    if (sscanf(next, "iii", rankid, minutes, amount))
        return Usage(playerid, "/editfaction [id] paycheck [rankid] [minutes] [salary]");
    if (FactionRank_FindIndex(factionid, rankid) == -1)
        return Error(playerid, "Rank ID tidak ditemukan pada faction tersebut.");
    if (minutes < 1 || minutes > 10080 || amount < 0 || amount > 2000000000)
        return Error(playerid, "Interval 1-10080 menit dan salary 0-2000000000.");

    new query[512];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO faction_rank_payroll_config (faction_id, rank_id, salary_amount, interval_seconds, enabled) VALUES (%d, %d, %d, %d, %d) ON DUPLICATE KEY UPDATE salary_amount = VALUES(salary_amount), interval_seconds = VALUES(interval_seconds), enabled = VALUES(enabled)",
        factionid, rankid, amount, minutes * 60, amount > 0);
    mysql_tquery(g_SQL, query, "FactionPayroll_ConfigSaved", "iii", playerid, factionid, rankid);
    return 1;
}

function FactionPayroll_ConfigSaved(playerid, factionid, rankid)
{
    if (cache_affected_rows() >= 0)
    {
        FactionPayroll_Load();
        if (IsPlayerConnected(playerid))
        {
            new factionName[MAX_FACTION_NAME], rankName[MAX_FACTION_RANK_NAME];
            FactionCore_GetName(factionid, factionName, sizeof(factionName));
            FactionRank_GetName(factionid, rankid, rankName, sizeof(rankName));
            Servers(playerid, "Konfigurasi paycheck %s - %s berhasil disimpan.", factionName, rankName);
        }
    }
    return 1;
}

stock FactionPayroll_DialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (dialogid == DIALOG_FACTION_PAYROLL_MAIN || dialogid == DIALOG_FACTION_PAYROLL_EDIT)
    {
        new factionid = GetPVarInt(playerid, "FP_Faction");
        if (!FactionPayroll_CanManage(playerid, factionid))
            return Error(playerid, "Permission paycheck sudah tidak tersedia.");
    }
    if (dialogid == DIALOG_FACTION_PAYROLL_MAIN)
    {
        if (!response) return 1;
        new factionid = GetPVarInt(playerid, "FP_Faction");
        if (listitem < 0 || listitem >= gFactionRankCount[factionid]) return 1;

        new rankid = gFactionRankID[factionid][listitem];
        SetPVarInt(playerid, "FP_Rank", rankid);
        new rankName[MAX_FACTION_RANK_NAME], title[96];
        FactionRank_GetName(factionid, rankid, rankName, sizeof(rankName));
        format(title, sizeof(title), "Paycheck: %s (Rank %d)", rankName, rankid);
        ShowPlayerDialog(playerid, DIALOG_FACTION_PAYROLL_EDIT, DIALOG_STYLE_INPUT,
            title, "Masukkan interval dalam menit dan nominal salary.\nFormat: [menit] [salary]\nContoh: 60 5000\nNominal 0 = nonaktif.", "Save", "Back");
        return 1;
    }
    if (dialogid == DIALOG_FACTION_PAYROLL_EDIT)
    {
        if (!response)
            return FactionPayroll_Show(playerid, GetPVarInt(playerid, "FP_Faction"));

        new minutes, amount, rankid = GetPVarInt(playerid, "FP_Rank");
        if (sscanf(inputtext, "ii", minutes, amount))
            return Error(playerid, "Format salah. Contoh: 60 5000.");
        new factionid = GetPVarInt(playerid, "FP_Faction");
        new args[64];
        format(args, sizeof(args), "%d %d %d", rankid, minutes, amount);
        return FactionPayroll_Edit(playerid, factionid, args);
    }
    return 0;
}
