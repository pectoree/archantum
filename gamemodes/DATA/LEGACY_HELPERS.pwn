// Shared legacy helpers restored from the original Archantum native module.
// Keep this module before gameplay modules that call these functions.

stock SendClientMessageEx(playerid, color, const message[], {Float, _}:...)
{
    if (numargs() == 3)
        return SendClientMessage(playerid, color, message);

    new formatted[144];
    va_format(formatted, sizeof(formatted), message, va_start<3>);
    return SendClientMessage(playerid, color, formatted);
}

stock SendClientMessageToAllEx(color, const message[], {Float, _}:...)
{
    if (numargs() == 2)
        return SendClientMessageToAll(color, message);

    new formatted[144];
    va_format(formatted, sizeof(formatted), message, va_start<2>);
    return SendClientMessageToAll(color, formatted);
}

stock SendNearbyMessage(playerid, Float:radius, color, const message[], {Float, _}:...)
{
    if (playerid < 0 || playerid >= MAX_PLAYERS || !IsPlayerConnected(playerid))
        return 0;

    new formatted[144];
    if (numargs() == 4)
        format(formatted, sizeof(formatted), "%s", message);
    else
        va_format(formatted, sizeof(formatted), message, va_start<4>);

    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i) && NearPlayer(i, playerid, radius))
            SendClientMessage(i, color, formatted);
    }
    return 1;
}

stock NearPlayer(playerid, targetid, Float:radius)
{
    if (playerid < 0 || playerid >= MAX_PLAYERS ||
        targetid < 0 || targetid >= MAX_PLAYERS ||
        !IsPlayerConnected(playerid) || !IsPlayerConnected(targetid))
        return 0;

    if (GetPlayerInterior(playerid) != GetPlayerInterior(targetid) ||
        GetPlayerVirtualWorld(playerid) != GetPlayerVirtualWorld(targetid))
        return 0;

    new Float:x, Float:y, Float:z;
    GetPlayerPos(targetid, x, y, z);
    return IsPlayerInRangeOfPoint(playerid, radius, x, y, z);
}

stock ReturnName(playerid)
{
    static name[MAX_PLAYERS][MAX_PLAYER_NAME + 1];

    if (playerid < 0 || playerid >= MAX_PLAYERS || !IsPlayerConnected(playerid))
        return "Unknown";

    GetPlayerName(playerid, name[playerid], MAX_PLAYER_NAME + 1);
    if (pData[playerid][pMaskOn] == 1 && pData[playerid][pAdminDuty] == 0)
        format(name[playerid], MAX_PLAYER_NAME + 1, "Mask_%d", pData[playerid][pMaskID]);

    return name[playerid];
}

stock FormatMoney(cCash)
{
    static dollar[8][40], slot;
    new szStr[18];

    slot = (slot + 1) % 8;
    format(szStr, sizeof(szStr), "%i", cCash);

    for (new iLen = strlen(szStr) - 3; iLen > 0; iLen -= 3)
        strins(szStr, ",", iLen);

    format(dollar[slot], sizeof(dollar[]), "$%s", szStr);
    return dollar[slot];
}

// Returns a value in the half-open range [min, max), matching the legacy helper.
stock RandomEx(min, max)
{
    if (max <= min)
        return min;
    return random(max - min) + min;
}

stock IsABike(vehicleid)
{
    if (vehicleid <= 0 || vehicleid >= MAX_VEHICLES)
        return 0;

    switch (GetVehicleModel(vehicleid))
    {
        case 448, 461, 462, 463, 468, 471, 481, 509, 510, 521, 522, 523, 581, 586:
            return 1;
    }
    return 0;
}
