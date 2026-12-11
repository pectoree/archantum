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
    {
        static unknown[MAX_PLAYER_NAME + 1];
        format(unknown, sizeof(unknown), "Unknown");
        return unknown;
    }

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

// Legacy helpers restored from the previous Faction Core source.
stock ColouredText(const text[])
{
    new pos = -1, string[144];
    strmid(string, text, 0, 128, sizeof(string) - 16);

    while ((pos = strfind(string, "#", true, pos + 1)) != -1)
    {
        new i = pos + 1, hexCount;
        for (; string[i] != 0 && hexCount < 6; ++i, ++hexCount)
        {
            if (!((('a' <= string[i]) && (string[i] <= 'f')) ||
                  (('A' <= string[i]) && (string[i] <= 'F')) ||
                  (('0' <= string[i]) && (string[i] <= '9'))))
            {
                break;
            }
        }
        if (hexCount == 6)
        {
            string[pos] = '{';
            strins(string, "}", i);
        }
    }
    return string;
}

stock SetPlayerPosition(playerid, Float:x, Float:y, Float:z, Float:angle, interior = 0)
{
    SetPlayerInterior(playerid, interior);
    SetPlayerPos(playerid, x, y, z);
    SetPlayerFacingAngle(playerid, angle);
    SetCameraBehindPlayer(playerid);
    return 1;
}

stock IsPlayerNearPlayer(playerid, targetid, Float:radius)
{
    if (playerid < 0 || playerid >= MAX_PLAYERS ||
        targetid < 0 || targetid >= MAX_PLAYERS ||
        !IsPlayerConnected(playerid) || !IsPlayerConnected(targetid))
    {
        return 0;
    }

    if (GetPlayerInterior(playerid) != GetPlayerInterior(targetid) ||
        GetPlayerVirtualWorld(playerid) != GetPlayerVirtualWorld(targetid))
    {
        return 0;
    }

    new Float:x, Float:y, Float:z;
    GetPlayerPos(targetid, x, y, z);
    return IsPlayerInRangeOfPoint(playerid, radius, x, y, z);
}

stock GetLocation(Float:x, Float:y, Float:z)
{
    static zone[MAX_ZONE_NAME];
    #pragma unused z

    if (!Get2DPosZone(x, y, zone, sizeof(zone)))
        format(zone, sizeof(zone), "San Andreas");

    return zone;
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

// Engine helpers used by the legacy gas-station system.
stock IsEngineVehicle(vehicleid)
{
    if (!IsValidVehicle(vehicleid))
        return 0;

    // Bicycle models have no engine; motorcycles remain valid engine vehicles.
    switch (GetVehicleModel(vehicleid))
    {
        case 481, 509, 510:
            return 0;
    }
    return 1;
}

stock GetEngineStatus(vehicleid)
{
    if (!IsValidVehicle(vehicleid))
        return 0;

    new engine, lights, alarm, doors, bonnet, boot, objective;
    GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
    return (engine == VEHICLE_PARAMS_ON);
}

stock IsATruck(vehicleid)
{
    if (!IsValidVehicle(vehicleid))
        return 0;

    switch (GetVehicleModel(vehicleid))
    {
        case 403, 406, 408, 414, 443, 455, 456, 498, 499, 514, 515, 524, 525, 578, 609:
            return 1;
    }
    return 0;
}
