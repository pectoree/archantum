//Fishing System -2158.5342,649.9276,52.3672

stock Fish_GetNearbyBoat(playerid)
{
    if(!IsPlayerConnected(playerid)) return INVALID_VEHICLE_ID;

    // Prefer the boat the player is currently riding.
    new vehicleid = GetPlayerVehicleID(playerid);
    if(vehicleid > 0 && vehicleid != INVALID_VEHICLE_ID &&
        IsValidVehicle(vehicleid) && IsABoat(vehicleid))
        return vehicleid;

    // Any valid boat model within five metres qualifies; ownership is ignored.
    new Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);
    new nearestBoat = INVALID_VEHICLE_ID;
    new Float:nearestDistance = 5.0;

    for(new candidate = 1; candidate < MAX_VEHICLES; candidate++)
    {
        if(!IsValidVehicle(candidate) || !IsABoat(candidate)) continue;

        new Float:bx, Float:by, Float:bz;
        GetVehiclePos(candidate, bx, by, bz);
        new Float:distance = VectorSize(px - bx, py - by, pz - bz);
        if(distance <= nearestDistance)
        {
            nearestDistance = distance;
            nearestBoat = candidate;
        }
    }
    return nearestBoat;
}

stock Fish_IsOnBoat(playerid)
{
    // Physical occupancy only; proximity is handled separately.
    new vehicleid = GetPlayerVehicleID(playerid);
    return (vehicleid > 0 && vehicleid != INVALID_VEHICLE_ID &&
        IsValidVehicle(vehicleid) && IsABoat(vehicleid));
}

stock Fish_IsNearBoat(playerid)
{
    return (Fish_GetNearbyBoat(playerid) != INVALID_VEHICLE_ID);
}

stock Fish_IsSwimming(playerid)
{
    if(Fish_IsOnBoat(playerid)) return 0;

    // Surface-position check covers clients that report no swim animation.
    if(Fish_IsNearWaterSurface(playerid)) return 1;

    new animIndex = GetPlayerAnimationIndex(playerid);
    if(!animIndex) return 0;
    new animLibrary[32], animName[32];
    if(!GetAnimationName(animIndex, animLibrary, sizeof(animLibrary), animName, sizeof(animName)))
        return 0;
    if(strfind(animLibrary, "SWIM", true) != -1 ||
        strfind(animName, "SWIM", true) != -1)
        return 1;
    return 0;
}


#define FISH_RADAR_GRID_SIZE (120)
#define FISH_RADAR_BLOCK_SIZE (50.0)

#define MAX_FISHING_POINTS (200)
#define FISH_POINT_DEFAULT_RADIUS (3.5)
#define FISH_POINT_RANDOM_INTERVAL (7200000)
#define DIALOG_FISH_POINT_APP (0x7F50)
#define DIALOG_FISH_POINT_GPS (0x7F51)
#define FISH_POINT_LIST_PAGE_SIZE (35)
new FishPointListIds[MAX_PLAYERS][FISH_POINT_LIST_PAGE_SIZE + 2];
new FishPointListPage[MAX_PLAYERS], FishPointListMode[MAX_PLAYERS];
new FishPointId[MAX_FISHING_POINTS];
new FishPointMaxFish[MAX_FISHING_POINTS];
new Float:FishPointRadius[MAX_FISHING_POINTS];
new FishPointActiveFishA[MAX_FISHING_POINTS], FishPointActiveFishB[MAX_FISHING_POINTS];
new bool:FishPointRandomizerStarted;
new FishPointRandomizerTimer;
forward FishPoint_RandomizeAll();
new Float:FishPointPosX[MAX_FISHING_POINTS], Float:FishPointPosY[MAX_FISHING_POINTS], Float:FishPointPosZ[MAX_FISHING_POINTS];
new FishPointInterior[MAX_FISHING_POINTS], FishPointWorld[MAX_FISHING_POINTS];
new STREAMER_TAG_PICKUP:FishPointPickup[MAX_FISHING_POINTS];
new STREAMER_TAG_3D_TEXT_LABEL:FishPointLabel[MAX_FISHING_POINTS];
new FishPointLoadedCount;
new bool:FishPointCreateBusy;
new FishPointCreatePlayer = INVALID_PLAYER_ID;
new FishPointCreatePlayerDbId;
new FishPointCreateName[MAX_PLAYERS][MAX_PLAYER_NAME];
new FishPointCreateMaxFish[MAX_PLAYERS];
new Float:FishPointCreateRadius[MAX_PLAYERS];
new Float:FishPointCreateX[MAX_PLAYERS], Float:FishPointCreateY[MAX_PLAYERS], Float:FishPointCreateZ[MAX_PLAYERS];
new FishPointCreateInterior[MAX_PLAYERS], FishPointCreateWorld[MAX_PLAYERS];
new FishPointMutationToken[MAX_PLAYERS];
new FishRadarCheckCooldown[MAX_PLAYERS];
new FishRadarCheckCooldownDbId[MAX_PLAYERS];
new FishRadarLuck[FISH_RADAR_GRID_SIZE][FISH_RADAR_GRID_SIZE];
new FishRadarLayers[FISH_RADAR_GRID_SIZE][FISH_RADAR_GRID_SIZE];
new FishPlayerLuck[MAX_PLAYERS];
new FishRadarLastChange;
new Float:FishRadarHotspotX[11], Float:FishRadarHotspotY[11], Float:FishRadarHotspotZ[11];
new FishRadarHotspotLuck[11];
static const Float:FishRadarWaterSurfaceZ[11] =
{
    9.0484, 10.0792, 41.06, 4.24, 5.72, 9.3145,
    18.45, 22.615, 9.4171, 112.45, 87.123
};
new bool:FishRadarHotspotValid[11];
new FishRadarCheckpointToken[MAX_PLAYERS];
new FishRadarAppCooldown[MAX_PLAYERS];
new FishRadarAppCooldownPlayerDbId[MAX_PLAYERS];
// Packed grid indices used to build a balanced Luck distribution on valid water.
new FishRadarCandidateBlocks[FISH_RADAR_GRID_SIZE * FISH_RADAR_GRID_SIZE];
new FishRadarSafeHighBlocks[FISH_RADAR_GRID_SIZE * FISH_RADAR_GRID_SIZE];
// Legacy water bounds retained from IsPlayerInWater(). These are approximate
// rectangles, not shoreline polygons; radar hotspots are constrained to them.
static const Float:FishRadarWaterBounds[11][4] =
{
    {1841.2656, 2032.1371, 1467.1099, 1703.1653},
    {2065.8232, 2109.0725, 10.8547, 1962.5355},
    {-1424.7122, -492.5810, 2001.8235, 2836.8284},
    {-2762.1792, -2675.1492, -514.3894, -413.3973},
    {-825.7167, -453.9256, -2072.8215, -1869.9600},
    {1202.2368, 1281.0251, -2414.4492, -2346.7451},
    {1928.9028, 2012.6154, -1221.4043, -1178.6207},
    {2295.7471, 2326.4858, -1431.1266, -1400.2797},
    {2513.7588, 2550.0454, 1553.0753, 1583.3751},
    {1087.3705, 1102.3634, -682.5446, -663.1653},
    {1270.4369, 1287.7906, -810.0527, -801.3882}
};


stock Fish_IsNearWaterSurface(playerid)
{
    if(Fish_IsOnBoat(playerid)) return Fish_IsBoatInWater(playerid);

    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);

    for(new i = 0; i < sizeof(FishRadarWaterBounds); i++)
    {
        if(x < FishRadarWaterBounds[i][0] || x > FishRadarWaterBounds[i][1] ||
            y < FishRadarWaterBounds[i][2] || y > FishRadarWaterBounds[i][3])
            continue;

        if(z >= (FishRadarWaterSurfaceZ[i] - 2.0) &&
            z <= (FishRadarWaterSurfaceZ[i] + 2.0))
            return 1;
    }
    return 0;
}

stock FishRadar_IsWaterCoordinate(Float:x, Float:y)
{
    for(new i = 0; i < sizeof(FishRadarWaterBounds); i++)
    {
        if(x >= FishRadarWaterBounds[i][0] && x <= FishRadarWaterBounds[i][1] &&
            y >= FishRadarWaterBounds[i][2] && y <= FishRadarWaterBounds[i][3])
            return 1;
    }
    return 0;
}

stock Fish_IsWaterPosition(Float:x, Float:y, Float:z)
{
    for(new i = 0; i < sizeof(FishRadarWaterBounds); i++)
    {
        if(x >= FishRadarWaterBounds[i][0] && x <= FishRadarWaterBounds[i][1] &&
            y >= FishRadarWaterBounds[i][2] && y <= FishRadarWaterBounds[i][3] &&
            z >= (FishRadarWaterSurfaceZ[i] - 6.0) &&
            z <= (FishRadarWaterSurfaceZ[i] + 2.5))
            return 1;
    }
    return 0;
}

stock Fish_IsBoatInWater(playerid)
{
    new vehicleid = Fish_GetNearbyBoat(playerid);
    if(vehicleid == INVALID_VEHICLE_ID) return 0;

    new Float:x, Float:y, Float:z;
    GetVehiclePos(vehicleid, x, y, z);
    // GTA SA boats on the open sea are not covered by the legacy inland-water
    // rectangles. Their sea-level vehicle Z is the reliable open-water check.
    if(z <= 10.0) return 1;
    return Fish_IsWaterPosition(x, y, z);
}


stock FishRadar_BlockWaterCoverage(Float:centerX, Float:centerY, Float:blockSize)
{
    new waterSamples;
    // 20x20 sampling gives a tighter water-coverage estimate than the
    // previous 10x10 grid while keeping the 50m radar-cell dimensions.
    for(new ix = 0; ix < 20; ix++)
    {
        for(new iy = 0; iy < 20; iy++)
        {
            new Float:x = centerX - (blockSize / 2.0) + ((float(ix) + 0.5) * (blockSize / 20.0));
            new Float:y = centerY - (blockSize / 2.0) + ((float(iy) + 0.5) * (blockSize / 20.0));
            if(FishRadar_IsWaterCoordinate(x, y)) waterSamples++;
        }
    }
    return waterSamples;
}

stock FishRadar_IsNearPlayer(Float:x, Float:y, Float:radius)
{
    for(new playerid = 0; playerid < MAX_PLAYERS; playerid++)
    {
        if(!IsPlayerConnected(playerid)) continue;
        new Float:px, Float:py, Float:pz;
        GetPlayerPos(playerid, px, py, pz);
        if(VectorSize(px - x, py - y, 0.0) <= radius) return 1;
    }
    return 0;
}

stock FishRadar_IsNearShoreline(Float:x, Float:y, Float:margin)
{
    for(new region = 0; region < sizeof(FishRadarWaterBounds); region++)
    {
        new Float:minX = FishRadarWaterBounds[region][0];
        new Float:maxX = FishRadarWaterBounds[region][1];
        new Float:minY = FishRadarWaterBounds[region][2];
        new Float:maxY = FishRadarWaterBounds[region][3];
        new Float:dx = 0.0, Float:dy = 0.0;
        if(x < minX) dx = minX - x;
        else if(x > maxX) dx = x - maxX;
        else
        {
            new Float:left = x - minX, Float:right = maxX - x;
            dx = (left < right) ? left : right;
        }
        if(y < minY) dy = minY - y;
        else if(y > maxY) dy = y - maxY;
        else
        {
            new Float:bottom = y - minY, Float:top = maxY - y;
            dy = (bottom < top) ? bottom : top;
        }
        if(VectorSize(dx, dy, 0.0) <= margin) return 1;
    }
    return 0;
}

stock FishRadar_ResetBlocks()
{
    new candidateCount, safeHighCount;

    // Clear stale hotspots before rebuilding the map.
    for(new region = 0; region < sizeof(FishRadarWaterBounds); region++)
        FishRadarHotspotValid[region] = false;

    // Keep a harmless baseline outside classified water. Only valid water
    // blocks below participate in the 60/30/10 distribution.
    for(new x = 0; x < FISH_RADAR_GRID_SIZE; x++)
        for(new y = 0; y < FISH_RADAR_GRID_SIZE; y++)
        {
            FishRadarLuck[x][y] = RandomEx(10, 50);
            FishRadarLayers[x][y] = 1;

            new Float:centerX = -3000.0 + (float(x) * FISH_RADAR_BLOCK_SIZE) + (FISH_RADAR_BLOCK_SIZE / 2.0);
            new Float:centerY = -3000.0 + (float(y) * FISH_RADAR_BLOCK_SIZE) + (FISH_RADAR_BLOCK_SIZE / 2.0);

            // A valid block must be at least 90% water, not merely have its
            // center inside a water rectangle.
            if(!FishRadar_IsWaterCoordinate(centerX, centerY)) continue;
            if(FishRadar_BlockWaterCoverage(centerX, centerY, FISH_RADAR_BLOCK_SIZE) < 360) continue;

            new packed = (x * FISH_RADAR_GRID_SIZE) + y;
            FishRadarCandidateBlocks[candidateCount++] = packed;
            FishRadarLuck[x][y] = 0;

            // High Luck is restricted to deep-water blocks away from players.
            if(!FishRadar_IsNearShoreline(centerX, centerY, 100.0) &&
                !FishRadar_IsNearPlayer(centerX, centerY, 50.0))
                FishRadarSafeHighBlocks[safeHighCount++] = packed;
        }

    if(candidateCount < 1)
    {
        print("[FISH RADAR] Reset aborted: no valid water blocks (>=90% water) were found.");
        FishRadarLastChange = gettime();
        return 0;
    }

    // Shuffle candidate pools before every reset for a fresh layout.
    for(new i = candidateCount - 1; i > 0; i--)
    {
        new j = RandomEx(0, i);
        new temp = FishRadarCandidateBlocks[i];
        FishRadarCandidateBlocks[i] = FishRadarCandidateBlocks[j];
        FishRadarCandidateBlocks[j] = temp;
    }
    for(new i = safeHighCount - 1; i > 0; i--)
    {
        new j = RandomEx(0, i);
        new temp = FishRadarSafeHighBlocks[i];
        FishRadarSafeHighBlocks[i] = FishRadarSafeHighBlocks[j];
        FishRadarSafeHighBlocks[j] = temp;
    }

    // Target 15 rare blocks, spaced across the available map with farthest-point sampling.
    // Each candidate is at least 50 meters from connected players from connected players.
    new highTarget = (safeHighCount >= 15) ? 15 : safeHighCount;
    new selectedHigh;
    for(new pick = 0; pick < highTarget; pick++)
    {
        new bestIndex = -1;
        new Float:bestDistance = -1.0;
        for(new i = 0; i < safeHighCount; i++)
        {
            new packed = FishRadarSafeHighBlocks[i];
            new x = packed / FISH_RADAR_GRID_SIZE;
            new y = packed % FISH_RADAR_GRID_SIZE;
            if(FishRadarLuck[x][y] >= 81) continue;
            new Float:px = -3000.0 + (float(x) * FISH_RADAR_BLOCK_SIZE) + 25.0;
            new Float:py = -3000.0 + (float(y) * FISH_RADAR_BLOCK_SIZE) + 25.0;
            new Float:minDistance = 999999.0;
            for(new chosen = 0; chosen < selectedHigh; chosen++)
            {
                new chosenPacked = FishRadarSafeHighBlocks[chosen];
                new cx = chosenPacked / FISH_RADAR_GRID_SIZE;
                new cy = chosenPacked % FISH_RADAR_GRID_SIZE;
                new Float:qx = -3000.0 + (float(cx) * FISH_RADAR_BLOCK_SIZE) + 25.0;
                new Float:qy = -3000.0 + (float(cy) * FISH_RADAR_BLOCK_SIZE) + 25.0;
                new Float:distance = VectorSize(px - qx, py - qy, 0.0);
                if(distance < minDistance) minDistance = distance;
            }
            if(selectedHigh == 0) minDistance = float(RandomEx(100000, 999999)) / 100.0;
            if(minDistance > bestDistance)
            {
                bestDistance = minDistance;
                bestIndex = i;
            }
        }
        if(bestIndex == -1) break;
        new temp = FishRadarSafeHighBlocks[selectedHigh];
        FishRadarSafeHighBlocks[selectedHigh] = FishRadarSafeHighBlocks[bestIndex];
        FishRadarSafeHighBlocks[bestIndex] = temp;
        new packed = FishRadarSafeHighBlocks[selectedHigh];
        new x = packed / FISH_RADAR_GRID_SIZE;
        new y = packed % FISH_RADAR_GRID_SIZE;
        FishRadarLuck[x][y] = RandomEx(81, 90);
        selectedHigh++;
    }
    highTarget = selectedHigh;

    // Keep the medium tier at 30%; any unavailable high-tier slots fall
    // back into the low tier rather than placing high Luck in unsafe areas.
    new mediumTarget = (candidateCount * 30) / 100;
    new mediumAssigned;
    for(new i = 0; i < candidateCount; i++)
    {
        new packed = FishRadarCandidateBlocks[i];
        new x = packed / FISH_RADAR_GRID_SIZE;
        new y = packed % FISH_RADAR_GRID_SIZE;
        if(FishRadarLuck[x][y] >= 81) continue;

        if(mediumAssigned < mediumTarget)
        {
            FishRadarLuck[x][y] = RandomEx(51, 80);
            mediumAssigned++;
        }
        else
            FishRadarLuck[x][y] = RandomEx(10, 50);
    }

    for(new region = 0; region < sizeof(FishRadarHotspotValid); region++)
        FishRadarHotspotValid[region] = false;

    if(highTarget < 15)
        printf("[FISH RADAR] WARNING: only %d/15 high blocks placed with the 50m player exclusion.", highTarget);
    printf("[FISH RADAR] Reset complete: valid water blocks=%d, low=%d, medium=%d, high=%d (target=15, exclusion=50m).",
        candidateCount, candidateCount - mediumAssigned - highTarget, mediumAssigned, highTarget);

    FishRadarLastChange = gettime();
    return 1;
}
stock FishRadar_SetHotspot(Float:x, Float:y)
{
    new bx = floatround((x + 3000.0) / FISH_RADAR_BLOCK_SIZE, floatround_floor);
    new by = floatround((y + 3000.0) / FISH_RADAR_BLOCK_SIZE, floatround_floor);
    if(bx < 0 || by < 0 || bx >= FISH_RADAR_GRID_SIZE || by >= FISH_RADAR_GRID_SIZE) return 0;
    // Radar Mod only points to the rare 81-90 tier. Keep the signal
    // strictly offshore and away from connected players.
    if(FishRadarLuck[bx][by] < 81 || FishRadarLuck[bx][by] > 90) return 0;
    if(FishRadar_IsNearShoreline(x, y, 100.0) ||
        FishRadar_IsNearPlayer(x, y, 50.0)) return 0;
    FishRadarLayers[bx][by] = 1;
    return 1;
}
stock FishRadar_SetRandomWaterHotspot(region)
{
    if(region < 0 || region >= sizeof(FishRadarWaterBounds)) return 0;

    new Float:minX = FishRadarWaterBounds[region][0];
    new Float:maxX = FishRadarWaterBounds[region][1];
    new Float:minY = FishRadarWaterBounds[region][2];
    new Float:maxY = FishRadarWaterBounds[region][3];
    new Float:rangeX = maxX - minX;
    new Float:rangeY = maxY - minY;

    for(new attempt = 0; attempt < 200; attempt++)
    {
        // Avoid shoreline/rectangle edges: choose the middle-to-far water band.
        new Float:x = minX + (rangeX * (0.20 + (float(RandomEx(0, 10000)) / 10000.0) * 0.60));
        new Float:y = minY + (rangeY * (0.20 + (float(RandomEx(0, 10000)) / 10000.0) * 0.60));
        if(FishRadar_BlockWaterCoverage(x, y, 30.0) < 360) continue;
        if(FishRadar_IsNearShoreline(x, y, 100.0)) continue;

        if(FishRadar_SetHotspot(x, y))
        {
            FishRadarHotspotX[region] = x;
            FishRadarHotspotY[region] = y;
            FishRadarHotspotZ[region] = FishRadarWaterSurfaceZ[region] - 0.5;
            new bx = floatround((x + 3000.0) / FISH_RADAR_BLOCK_SIZE, floatround_floor);
            new by = floatround((y + 3000.0) / FISH_RADAR_BLOCK_SIZE, floatround_floor);
            FishRadarHotspotLuck[region] = FishRadarLuck[bx][by];
            FishRadarHotspotValid[region] = true;
            return 1;
        }
    }

    FishRadarHotspotValid[region] = false;
    printf("[FISH RADAR] No valid inner-water hotspot generated for legacy water region %d.", region + 1);
    return 0;
}

forward FishRadar_ClearCheckpoint(playerid, token);
public FishRadar_ClearCheckpoint(playerid, token)
{
    if(!IsPlayerConnected(playerid) || FishRadarCheckpointToken[playerid] != token) return 1;
    DisablePlayerRaceCheckpoint(playerid);
    return 1;
}

stock FishRadar_SendNotice()
{
    new highBlocks[FISH_RADAR_GRID_SIZE * FISH_RADAR_GRID_SIZE], highCount;
    for(new x = 0; x < FISH_RADAR_GRID_SIZE; x++)
    {
        for(new y = 0; y < FISH_RADAR_GRID_SIZE; y++)
        {
            if(FishRadarLuck[x][y] >= 81 && FishRadarLuck[x][y] <= 90)
                highBlocks[highCount++] = (x * FISH_RADAR_GRID_SIZE) + y;
        }
    }
    if(highCount < 1)
    {
        print("[FISH RADAR] Notice skipped: no high-Luck block is available.");
        return 0;
    }

    new packed = highBlocks[RandomEx(0, highCount - 1)];
    new bx = packed / FISH_RADAR_GRID_SIZE;
    new by = packed % FISH_RADAR_GRID_SIZE;
    new Float:x = -3000.0 + (float(bx) * FISH_RADAR_BLOCK_SIZE) + 25.0;
    new Float:y = -3000.0 + (float(by) * FISH_RADAR_BLOCK_SIZE) + 25.0;
    new luck = FishRadarLuck[bx][by];
    new delivered;

    for(new playerid = 0; playerid < MAX_PLAYERS; playerid++)
    {
        if(!IsPlayerConnected(playerid) || pData[playerid][pRadarIns] < 1)
            continue;
        FishRadarCheckpointToken[playerid]++;
        new token = FishRadarCheckpointToken[playerid];
        SetPlayerRaceCheckpoint(playerid, 0, x, y, 0.5, x, y, 1.5, 5.0);
        SetTimerEx("FishRadar_ClearCheckpoint", 10000, false, "dd", playerid, token);
        SendClientMessageEx(playerid, COLOR_RED,
            "[RADAR MOD] Sinyal Luck %d%% terdeteksi. Blok 50x50m; checkpoint aktif 10 detik.",
            luck);
        delivered++;
    }
    printf("[FISH RADAR] Notice delivered to %d installed app users; high block=%d luck=%d.",
        delivered, packed, luck);
    return delivered;
}

forward FishRadar_AppBroadcast();
public FishRadar_AppBroadcast()
{
    // Automatic broadcast is intentionally disabled: players must open Radar Mod.
    return 1;
}

stock FishRadar_ShowApp(playerid)
{
    if(pData[playerid][pRadarIns] < 1)
        return Error(playerid, "Radar Mod belum terpasang. Unduh melalui /phone > App Store.");
    new now = gettime();
    if(FishRadarAppCooldownPlayerDbId[playerid] != pData[playerid][pID])
        FishRadarAppCooldownPlayerDbId[playerid] = pData[playerid][pID];
    if(FishRadarAppCooldown[playerid] > now)
        return Error(playerid, "Radar Mod sedang cooldown. Tunggu hingga cooldown 30 menit selesai.");

    new Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);
    new bestPacked = -1;
    new Float:bestDistance = 999999.0;
    for(new x = 0; x < FISH_RADAR_GRID_SIZE; x++)
    {
        for(new y = 0; y < FISH_RADAR_GRID_SIZE; y++)
        {
            new luck = FishRadarLuck[x][y];
            if(luck < 81 || luck > 90) continue;
            new Float:tx = -3000.0 + (float(x) * FISH_RADAR_BLOCK_SIZE) + 25.0;
            new Float:ty = -3000.0 + (float(y) * FISH_RADAR_BLOCK_SIZE) + 25.0;
            new Float:distance = VectorSize(px - tx, py - ty, 0.0);
            if(distance < bestDistance)
            {
                bestDistance = distance;
                bestPacked = (x * FISH_RADAR_GRID_SIZE) + y;
            }
        }
    }
    if(bestPacked < 0)
        return Error(playerid, "Belum ada area Luck 81-90 yang tersedia.");

    new bx = bestPacked / FISH_RADAR_GRID_SIZE;
    new by = bestPacked % FISH_RADAR_GRID_SIZE;
    new Float:x = -3000.0 + (float(bx) * FISH_RADAR_BLOCK_SIZE) + 25.0;
    new Float:y = -3000.0 + (float(by) * FISH_RADAR_BLOCK_SIZE) + 25.0;
    new luck = FishRadarLuck[bx][by];
    FishRadarCheckpointToken[playerid]++;
    new token = FishRadarCheckpointToken[playerid];
    SetPlayerRaceCheckpoint(playerid, 0, x, y, 0.5, x, y, 1.5, 5.0);
    SetTimerEx("FishRadar_ClearCheckpoint", 10000, false, "dd", playerid, token);

    new query[160];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE players SET radar_cooldown_until=%d WHERE reg_id=%d",
        now + 1800, pData[playerid][pID]);
    if(!mysql_tquery(g_SQL, query))
    {
        DisablePlayerRaceCheckpoint(playerid);
        return Error(playerid, "Cooldown Radar Mod gagal disimpan. Silakan coba kembali.");
    }
    FishRadarAppCooldown[playerid] = now + 1800;
    SendClientMessageEx(playerid, COLOR_RED,
        "[RADAR MOD] Area Luck %d%% terdekat terdeteksi. Blok 50x50m; jarak %.0fm. Checkpoint aktif 10 detik. Cooldown 30 menit.",
        luck, bestDistance);
    return 1;
}

stock FishRadar_CheckNearby(playerid)
{
    if(pData[playerid][pRadarIns] < 1) return Error(playerid, "Radar Mod belum terpasang.");
    new now = gettime();
    if(FishRadarCheckCooldownDbId[playerid] != pData[playerid][pID])
    {
        FishRadarCheckCooldownDbId[playerid] = pData[playerid][pID];
        FishRadarCheckCooldown[playerid] = 0;
    }
    if(FishRadarCheckCooldown[playerid] > now)
        return Error(playerid, "Cek Radar masih cooldown. Tunggu sebentar.");

    new Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);
    new centerX = floatround((px + 3000.0) / FISH_RADAR_BLOCK_SIZE, floatround_floor);
    new centerY = floatround((py + 3000.0) / FISH_RADAR_BLOCK_SIZE, floatround_floor);
    new bestX = -1, bestY = -1, bestLuck, Float:bestDistance = 999999.0;

    for(new dx = -5; dx <= 5; dx++)
    {
        for(new dy = -5; dy <= 5; dy++)
        {
            new bx = centerX + dx, by = centerY + dy;
            if(bx < 0 || by < 0 || bx >= FISH_RADAR_GRID_SIZE || by >= FISH_RADAR_GRID_SIZE) continue;
            new luck = FishRadarLuck[bx][by];
            if(luck < 51 || luck > 90) continue;
            new Float:tx = -3000.0 + (float(bx) * FISH_RADAR_BLOCK_SIZE) + 25.0;
            new Float:ty = -3000.0 + (float(by) * FISH_RADAR_BLOCK_SIZE) + 25.0;
            new Float:distance = VectorSize(px - tx, py - ty, 0.0);
            if(distance > 250.0) continue;
            if(distance < bestDistance || (distance == bestDistance && luck > bestLuck))
            {
                bestDistance = distance;
                bestLuck = luck;
                bestX = bx;
                bestY = by;
            }
        }
    }
    if(bestX == -1) return Error(playerid, "Tidak ada blok Luck 51-90 dalam radius sekitar 250 meter.");

    new Float:targetX = -3000.0 + (float(bestX) * FISH_RADAR_BLOCK_SIZE) + 25.0;
    new Float:targetY = -3000.0 + (float(bestY) * FISH_RADAR_BLOCK_SIZE) + 25.0;
    FishRadarCheckpointToken[playerid]++;
    new token = FishRadarCheckpointToken[playerid];
    SetPlayerRaceCheckpoint(playerid, 0, targetX, targetY, 0.5, targetX, targetY, 1.5, 5.0);
    SetTimerEx("FishRadar_ClearCheckpoint", 10000, false, "dd", playerid, token);
    FishRadarCheckCooldown[playerid] = now + 10;
    return SendClientMessageEx(playerid, COLOR_GREEN,
        "[RADAR MOD] Blok Luck %d%% ditemukan %.0fm dari posisi kamu. Checkpoint aktif 10 detik; cooldown 10 detik.",
        bestLuck, bestDistance);
}

stock FishRadar_GetPlayerLuck(playerid)
{
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    new blockX = floatround((x + 3000.0) / FISH_RADAR_BLOCK_SIZE, floatround_floor);
    new blockY = floatround((y + 3000.0) / FISH_RADAR_BLOCK_SIZE, floatround_floor);
    if(blockX < 0) blockX = 0;
    if(blockY < 0) blockY = 0;
    if(blockX >= FISH_RADAR_GRID_SIZE) blockX = FISH_RADAR_GRID_SIZE - 1;
    if(blockY >= FISH_RADAR_GRID_SIZE) blockY = FISH_RADAR_GRID_SIZE - 1;

    new luck = FishRadarLuck[blockX][blockY];
    if(luck < 10) luck = 10;
    if(luck > 90) luck = 90;
    return luck;
}
forward FishRadar_Update();
CMD:restartradar(playerid, params[])
{
    if(pData[playerid][pAdmin] < 5) return PermissionError(playerid);
    if(!isnull(params)) return Usage(playerid, "/restartradar");
    FishRadar_ResetBlocks();
    SendClientMessageToAll(COLOR_YELLOW, "[FISH RADAR] Seluruh blok perairan diacak ulang.");
    return 1;
}
CMD:restart(playerid, params[])
{
    if(!strcmp(params, "radar", true))
    {
        if(pData[playerid][pAdmin] < 6) return PermissionError(playerid);
        FishRadar_ResetBlocks();
        SendClientMessageToAll(COLOR_YELLOW, "[FISH RADAR] Semua lokasi Luck telah diacak ulang.");
        return 1;
    }
    if(!strcmp(params, "fishing", true))
    {
        if(pData[playerid][pAdmin] < 3) return PermissionError(playerid);
        FishPointRandomizerStarted = true;
        new randomized = FishPoint_RandomizeAll();
        if(FishPointRandomizerTimer) KillTimer(FishPointRandomizerTimer);
        FishPointRandomizerTimer = SetTimer("FishPoint_RandomizeAll", FISH_POINT_RANDOM_INTERVAL, true);
        return SendClientMessageEx(playerid, COLOR_GREEN, "Randomisasi %d Fishing Point selesai. Jadwal acak berikutnya 2 jam dari sekarang.", randomized);
    }
    return Usage(playerid, "/restart [radar|fishing]");
}

public FishRadar_Update()
{
    if(gettime() - FishRadarLastChange >= 7200)
    {
        FishRadar_ResetBlocks();
        SendClientMessageToAll(COLOR_YELLOW, "[FISH RADAR] Lokasi Luck diacak ulang secara otomatis.");
    }

    for(new playerid = 0; playerid < MAX_PLAYERS; playerid++)
    {
        if(!IsPlayerConnected(playerid) || !FishRadarCreated[playerid])
            continue;

        // Radar display remains driver-only; passengers may fish but do not operate the radar.
        new bool:isOnWatercraft = (GetPlayerState(playerid) == PLAYER_STATE_DRIVER) &&
            Fish_IsOnBoat(playerid) && Fish_IsBoatInWater(playerid);
        new bool:show = FishRadarEnabled[playerid] && isOnWatercraft;
        if(show)
        {
            FishPlayerLuck[playerid] = FishRadar_GetPlayerLuck(playerid);
            new text[64];
            new blockSize = 50;
            format(text, sizeof(text), "Fish Luck: %d%% | %dx%d",
                FishPlayerLuck[playerid], blockSize, blockSize);
            PlayerTextDrawSetString(playerid, FishRadarText[playerid], text);
            if(!FishRadarVisible[playerid])
            {
                PlayerTextDrawShow(playerid, FishRadarText[playerid]);
                FishRadarVisible[playerid] = true;
            }
        }
        else if(FishRadarVisible[playerid])
        {
            PlayerTextDrawHide(playerid, FishRadarText[playerid]);
            FishRadarVisible[playerid] = false;
        }
    }
    return 1;
}

stock FishRadar_OnPlayerConnect(playerid)
{
    FishRadarCheckpointToken[playerid]++;
    FishRadarEnabled[playerid] = true;
    FishRadarVisible[playerid] = false;
    FishRadarCreated[playerid] = true;
    FishRadarText[playerid] = CreatePlayerTextDraw(playerid, 22.0, 316.0, "FISH LUCK: --%");
    PlayerTextDrawFont(playerid, FishRadarText[playerid], 2);
    PlayerTextDrawLetterSize(playerid, FishRadarText[playerid], 0.20, 1.0);
    PlayerTextDrawColor(playerid, FishRadarText[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid, FishRadarText[playerid], 1);
    PlayerTextDrawSetProportional(playerid, FishRadarText[playerid], 1);
    PlayerTextDrawHide(playerid, FishRadarText[playerid]);
    return 1;
}

stock IsPlayerInArea(playerid, Float:minx, Float:maxx, Float:miny, Float:maxy)
{
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);

    // Normalize legacy bounds because several existing callers pass them reversed.
    new Float:lowX = (minx < maxx) ? minx : maxx;
    new Float:highX = (minx > maxx) ? minx : maxx;
    new Float:lowY = (miny < maxy) ? miny : maxy;
    new Float:highY = (miny > maxy) ? miny : maxy;

    return (x > lowX && x < highX && y > lowY && y < highY);
}


// Persistent land fishing spots. idfish is the highest catchable species ID.
stock FishPoint_LoadPoint()
{
    new query[640];
    format(query, sizeof(query),
        "CREATE TABLE IF NOT EXISTS fish_points (id INT NOT NULL, max_fish_id TINYINT UNSIGNED NOT NULL, radius FLOAT NOT NULL DEFAULT 3.5, fish_id_a TINYINT UNSIGNED NOT NULL DEFAULT 1, fish_id_b TINYINT UNSIGNED NOT NULL DEFAULT 2, pos_x FLOAT NOT NULL, pos_y FLOAT NOT NULL, pos_z FLOAT NOT NULL, interior INT NOT NULL DEFAULT 0, virtual_world INT NOT NULL DEFAULT 0, created_by VARCHAR(24) NOT NULL DEFAULT '', created_at INT UNSIGNED NOT NULL DEFAULT 0, updated_at INT UNSIGNED NOT NULL DEFAULT 0, PRIMARY KEY (id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
    if(!mysql_tquery(g_SQL, query, "FishPoint_OnSchemaReady"))
    {
        print("[FISH POINT] Failed to initialize fish_points table.");
        return 0;
    }
    return 1;
}

forward FishPoint_OnSchemaReady();
public FishPoint_OnSchemaReady()
{
    if(mysql_errno(g_SQL) != 0)
    {
        printf("[FISH POINT] Table initialization failed: mysql_errno=%d.", mysql_errno(g_SQL));
        return 1;
    }
    mysql_tquery(g_SQL, "SELECT id, max_fish_id, radius, fish_id_a, fish_id_b, pos_x, pos_y, pos_z, interior, virtual_world FROM fish_points ORDER BY id ASC", "FishPoint_OnLoaded");
    return 1;
}

forward FishPoint_OnLoaded();
public FishPoint_OnLoaded()
{
    if(mysql_errno(g_SQL) != 0)
    {
        printf("[FISH POINT] Point loading failed: mysql_errno=%d.", mysql_errno(g_SQL));
        return 1;
    }
    for(new i = 0; i < FishPointLoadedCount; i++)
    {
        if(IsValidDynamicPickup(FishPointPickup[i])) DestroyDynamicPickup(FishPointPickup[i]);
        if(IsValidDynamic3DTextLabel(FishPointLabel[i])) DestroyDynamic3DTextLabel(FishPointLabel[i]);
    }
    FishPointLoadedCount = 0;
    for(new row = 0; row < cache_num_rows() && FishPointLoadedCount < MAX_FISHING_POINTS; row++)
    {
        new slot = FishPointLoadedCount;
        cache_get_value_name_int(row, "id", FishPointId[slot]);
        cache_get_value_name_int(row, "max_fish_id", FishPointMaxFish[slot]);
        if(FishPointMaxFish[slot] < 2 || FishPointMaxFish[slot] > 10)
        {
            if(FishPointMaxFish[slot] < 2) FishPointMaxFish[slot] = 2;
            else FishPointMaxFish[slot] = 10;
            new normalizeQuery[128];
            mysql_format(g_SQL, normalizeQuery, sizeof(normalizeQuery), "UPDATE fish_points SET max_fish_id=%d WHERE id=%d", FishPointMaxFish[slot], FishPointId[slot]);
            mysql_tquery(g_SQL, normalizeQuery);
        }
        cache_get_value_name_float(row, "radius", FishPointRadius[slot]);
        cache_get_value_name_int(row, "fish_id_a", FishPointActiveFishA[slot]);
        cache_get_value_name_int(row, "fish_id_b", FishPointActiveFishB[slot]);
        if(FishPointRadius[slot] <= 0.0) FishPointRadius[slot] = FISH_POINT_DEFAULT_RADIUS;
        if(FishPointActiveFishA[slot] < 1 || FishPointActiveFishA[slot] > 10) FishPointActiveFishA[slot] = 1;
        if(FishPointActiveFishB[slot] < 1 || FishPointActiveFishB[slot] > 10 || FishPointActiveFishB[slot] == FishPointActiveFishA[slot]) FishPointActiveFishB[slot] = (FishPointActiveFishA[slot] == 10) ? 9 : FishPointActiveFishA[slot] + 1;
        cache_get_value_name_float(row, "pos_x", FishPointPosX[slot]);
        cache_get_value_name_float(row, "pos_y", FishPointPosY[slot]);
        cache_get_value_name_float(row, "pos_z", FishPointPosZ[slot]);
        cache_get_value_name_int(row, "interior", FishPointInterior[slot]);
        cache_get_value_name_int(row, "virtual_world", FishPointWorld[slot]);
        FishPointPickup[slot] = CreateDynamicPickup(1239, 23, FishPointPosX[slot], FishPointPosY[slot], FishPointPosZ[slot], FishPointWorld[slot], FishPointInterior[slot]);
        new label[160];
        format(label, sizeof(label), "{00D7A5}SPOT FISHING #%d\n{FFFFFF}Jangkauan: %.1fm\nIkan aktif: ID %d dan %d\nGunakan /fish", FishPointId[slot], FishPointRadius[slot], FishPointActiveFishA[slot], FishPointActiveFishB[slot]);
        FishPointLabel[slot] = CreateDynamic3DTextLabel(label, COLOR_YELLOW, FishPointPosX[slot], FishPointPosY[slot], FishPointPosZ[slot] + 0.35, 12.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1, FishPointWorld[slot], FishPointInterior[slot]);
        FishPointLoadedCount++;
    }
    printf("[FISH POINT] Loaded %d persistent land fishing spots.", FishPointLoadedCount);
    if(!FishPointRandomizerStarted)
    {
        FishPointRandomizerStarted = true;
        FishPoint_RandomizeAll();
        FishPointRandomizerTimer = SetTimer("FishPoint_RandomizeAll", FISH_POINT_RANDOM_INTERVAL, true);
    }
    return 1;
}

stock FishPoint_RefreshLabel(slot)
{
    if(slot < 0 || slot >= FishPointLoadedCount) return 0;
    if(IsValidDynamic3DTextLabel(FishPointLabel[slot])) DestroyDynamic3DTextLabel(FishPointLabel[slot]);
    new label[160];
    format(label, sizeof(label), "{00D7A5}SPOT FISHING #%d\n{FFFFFF}Jangkauan: %.1fm\nIkan aktif: ID %d dan %d\nGunakan /fish", FishPointId[slot], FishPointRadius[slot], FishPointActiveFishA[slot], FishPointActiveFishB[slot]);
    FishPointLabel[slot] = CreateDynamic3DTextLabel(label, COLOR_YELLOW, FishPointPosX[slot], FishPointPosY[slot], FishPointPosZ[slot] + 0.35, 12.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1, FishPointWorld[slot], FishPointInterior[slot]);
    return 1;
}

stock FishPoint_RandomizeSlot(slot)
{
    if(slot < 0 || slot >= FishPointLoadedCount) return 0;
    new maxFish = FishPointMaxFish[slot];
    if(maxFish < 2) maxFish = 2;
    if(maxFish > 10) maxFish = 10;
    new first = RandomEx(1, maxFish);
    new second = RandomEx(1, maxFish - 1);
    if(second >= first) second++;
    FishPointActiveFishA[slot] = first;
    FishPointActiveFishB[slot] = second;
    FishPoint_RefreshLabel(slot);
    new query[192];
    mysql_format(g_SQL, query, sizeof(query), "UPDATE fish_points SET fish_id_a=%d, fish_id_b=%d, updated_at=UNIX_TIMESTAMP() WHERE id=%d", first, second, FishPointId[slot]);
    mysql_tquery(g_SQL, query);
    return 1;
}

public FishPoint_RandomizeAll()
{
    new randomized;
    for(new slot = 0; slot < FishPointLoadedCount; slot++)
        if(FishPoint_RandomizeSlot(slot)) randomized++;
    printf("[FISH POINT] Randomized active species for %d points.", randomized);
    return randomized;
}

stock FishPoint_ShowList(playerid, page, mode)
{
    if(FishPointLoadedCount < 1) return Error(playerid, "Belum ada Fishing Point yang tersedia.");
    if(page < 0) page = 0;
    new start = page * FISH_POINT_LIST_PAGE_SIZE;
    if(start >= FishPointLoadedCount) page = 0, start = 0;
    FishPointListPage[playerid] = page;
    FishPointListMode[playerid] = mode;
    new list[3072], rowCount, slot, finish = start + FISH_POINT_LIST_PAGE_SIZE;
    if(finish > FishPointLoadedCount) finish = FishPointLoadedCount;
    strcat(list, "ID\tMax ID\tID ikan aktif\n");
    if(page > 0)
    {
        strcat(list, "<< Halaman sebelumnya\t-\t-\n");
        FishPointListIds[playerid][rowCount++] = -2;
    }
    for(slot = start; slot < finish; slot++)
    {
        new line[96];
        format(line, sizeof(line), "#%d\t%d\t%d dan %d\n", FishPointId[slot], FishPointMaxFish[slot], FishPointActiveFishA[slot], FishPointActiveFishB[slot]);
        strcat(list, line);
        FishPointListIds[playerid][rowCount++] = FishPointId[slot];
    }
    if(finish < FishPointLoadedCount)
    {
        strcat(list, "Halaman berikutnya >>\t-\t-\n");
        FishPointListIds[playerid][rowCount++] = -1;
    }
    return ShowPlayerDialog(playerid, mode == 1 ? DIALOG_FISH_POINT_APP : DIALOG_FISH_POINT_GPS,
        DIALOG_STYLE_TABLIST_HEADERS, mode == 1 ? "Fishing APK - Fishing Point" : "GPS - Fishing Point",
        list, "Pilih", "Kembali");
}

stock FishPoint_HandleList(playerid, listitem)
{
    if(listitem < 0 || listitem >= sizeof(FishPointListIds[])) return 1;
    new pointid = FishPointListIds[playerid][listitem];
    if(pointid == -2) return FishPoint_ShowList(playerid, FishPointListPage[playerid] - 1, FishPointListMode[playerid]);
    if(pointid == -1) return FishPoint_ShowList(playerid, FishPointListPage[playerid] + 1, FishPointListMode[playerid]);
    if(pointid < 1) return 1;
    for(new slot = 0; slot < FishPointLoadedCount; slot++)
    {
        if(FishPointId[slot] != pointid) continue;
        DisablePlayerRaceCheckpoint(playerid);
        SetPlayerRaceCheckpoint(playerid, 1, FishPointPosX[slot], FishPointPosY[slot], FishPointPosZ[slot], 0.0, 0.0, 0.0, 3.5);
        Info(playerid, "GPS Fishing Point #%d aktif. Max ID %d; ikan aktif ID %d dan %d. Jarak %.0fm.", pointid, FishPointMaxFish[slot], FishPointActiveFishA[slot], FishPointActiveFishB[slot], GetPlayerDistanceFromPoint(playerid, FishPointPosX[slot], FishPointPosY[slot], FishPointPosZ[slot]));
        return 1;
    }
    return Error(playerid, "Fishing Point sudah dihapus atau tidak tersedia lagi. Buka daftar terbaru.");
}

stock FishPoint_GetNearest(playerid)
{
    new nearest = -1;
    new Float:bestDistance = 999999.0;
    for(new i = 0; i < FishPointLoadedCount; i++)
    {
        if(FishPointInterior[i] != GetPlayerInterior(playerid) || FishPointWorld[i] != GetPlayerVirtualWorld(playerid)) continue;
        new Float:distance = GetPlayerDistanceFromPoint(playerid, FishPointPosX[i], FishPointPosY[i], FishPointPosZ[i]);
        if(distance <= FishPointRadius[i] && distance < bestDistance)
        {
            bestDistance = distance;
            nearest = i;
        }
    }
    return nearest;
}

CMD:createfishing(playerid, params[])
{
    if(pData[playerid][pAdmin] < 5) return PermissionError(playerid);
    new maxFish;
    new Float:radius;
    if(sscanf(params, "df", maxFish, radius)) return Usage(playerid, "/createfishing [idfish 2-10] [radius meter]");
    if(maxFish < 2 || maxFish > 10) return Error(playerid, "ID fish harus 2-10 agar dua jenis ikan dapat diacak.");
    if(radius < 1.0 || radius > 100.0) return Error(playerid, "Radius Fishing Point harus 1-100 meter.");
    if(FishPointCreateBusy) return Error(playerid, "Pembuatan Spot Fishing lain sedang diproses.");
    FishPointCreateBusy = true;
    FishPointCreatePlayer = playerid;
    FishPointCreatePlayerDbId = pData[playerid][pID];
    FishPointCreateMaxFish[playerid] = maxFish;
    FishPointCreateRadius[playerid] = radius;
    format(FishPointCreateName[playerid], MAX_PLAYER_NAME, "%s", pData[playerid][pName]);
    GetPlayerPos(playerid, FishPointCreateX[playerid], FishPointCreateY[playerid], FishPointCreateZ[playerid]);
    FishPointCreateInterior[playerid] = GetPlayerInterior(playerid);
    FishPointCreateWorld[playerid] = GetPlayerVirtualWorld(playerid);
    if(!mysql_tquery(g_SQL, "SELECT id FROM fish_points ORDER BY id ASC", "FishPoint_OnCreateIdScan", "dd", playerid, FishPointCreatePlayerDbId))
    {
        FishPointCreateBusy = false;
        FishPointCreatePlayer = INVALID_PLAYER_ID;
        FishPointCreatePlayerDbId = 0;
        return Error(playerid, "Gagal memulai pembuatan Spot Fishing.");
    }
    return 1;
}

forward FishPoint_OnCreateIdScan(playerid, playerdbid);
public FishPoint_OnCreateIdScan(playerid, playerdbid)
{
    if(!FishPointCreateBusy || FishPointCreatePlayer != playerid || FishPointCreatePlayerDbId != playerdbid) return 1;
    if(mysql_errno(g_SQL) != 0)
    {
        FishPointCreateBusy = false;
        FishPointCreatePlayer = INVALID_PLAYER_ID;
        FishPointCreatePlayerDbId = 0;
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid) Error(playerid, "Gagal membaca ID Spot Fishing.");
        return 1;
    }
    new nextid = 1, existing;
    for(new row = 0; row < cache_num_rows(); row++)
    {
        cache_get_value_name_int(row, "id", existing);
        if(existing == nextid) nextid++;
        else if(existing > nextid) break;
    }
    new first = RandomEx(1, FishPointCreateMaxFish[playerid]);
    new second = RandomEx(1, FishPointCreateMaxFish[playerid] - 1);
    if(second >= first) second++;
    new query[512];
    mysql_format(g_SQL, query, sizeof(query), "INSERT INTO fish_points (id, max_fish_id, radius, fish_id_a, fish_id_b, pos_x, pos_y, pos_z, interior, virtual_world, created_by, created_at, updated_at) VALUES (%d, %d, %f, %d, %d, %f, %f, %f, %d, %d, '%e', UNIX_TIMESTAMP(), UNIX_TIMESTAMP())", nextid, FishPointCreateMaxFish[playerid], FishPointCreateRadius[playerid], first, second, FishPointCreateX[playerid], FishPointCreateY[playerid], FishPointCreateZ[playerid], FishPointCreateInterior[playerid], FishPointCreateWorld[playerid], FishPointCreateName[playerid]);
    if(!mysql_tquery(g_SQL, query, "FishPoint_OnCreated", "dddd", playerid, playerdbid, nextid, FishPointCreateMaxFish[playerid]))
    {
        FishPointCreateBusy = false;
        FishPointCreatePlayer = INVALID_PLAYER_ID;
        FishPointCreatePlayerDbId = 0;
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid) Error(playerid, "Gagal menyimpan Spot Fishing.");
    }
    return 1;
}

forward FishPoint_OnCreated(playerid, playerdbid, pointid, maxFish);
public FishPoint_OnCreated(playerid, playerdbid, pointid, maxFish)
{
    if(!FishPointCreateBusy || FishPointCreatePlayer != playerid || FishPointCreatePlayerDbId != playerdbid) return 1;
    FishPointCreateBusy = false;
    FishPointCreatePlayer = INVALID_PLAYER_ID;
    FishPointCreatePlayerDbId = 0;
    if(mysql_errno(g_SQL) != 0 || cache_affected_rows() < 1)
    {
        printf("[FISH POINT] Create failed: id=%d mysql_errno=%d.", pointid, mysql_errno(g_SQL));
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid) Error(playerid, "Spot Fishing gagal disimpan ke database.");
        return 1;
    }
    FishPoint_LoadPoint();
    if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
        SendClientMessageEx(playerid, COLOR_GREEN, "Spot Fishing #%d dibuat. Radius %.1f meter; ikan aktif diacak.", pointid, FishPointCreateRadius[playerid]);
    return 1;
}

CMD:editfishing(playerid, params[])
{
    if(pData[playerid][pAdmin] < 5) return PermissionError(playerid);
    new pointid, action[16], Float:floatValue;
    if(sscanf(params, "ds[16]F(0.0)", pointid, action, floatValue)) return Usage(playerid, "/editfishing [idfishing] [location|fish|radius] [value]");
    if(pointid < 1) return Error(playerid, "ID Spot Fishing tidak valid.");
    new query[384];
    if(!strcmp(action, "location", true))
    {
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);
        mysql_format(g_SQL, query, sizeof(query), "UPDATE fish_points SET pos_x=%f, pos_y=%f, pos_z=%f, interior=%d, virtual_world=%d, updated_at=UNIX_TIMESTAMP() WHERE id=%d", x, y, z, GetPlayerInterior(playerid), GetPlayerVirtualWorld(playerid), pointid);
    }
    else if(!strcmp(action, "fish", true))
    {
        if(floatValue != floatround(floatValue)) return Error(playerid, "Max ID fish harus berupa bilangan bulat.");
        new value = floatround(floatValue);
        if(value < 2 || value > 10) return Error(playerid, "ID fish harus 2-10 agar dua jenis ikan dapat diacak.");
        new first = RandomEx(1, value), second = RandomEx(1, value - 1);
        if(second >= first) second++;
        mysql_format(g_SQL, query, sizeof(query), "UPDATE fish_points SET max_fish_id=%d, fish_id_a=%d, fish_id_b=%d, updated_at=UNIX_TIMESTAMP() WHERE id=%d", value, first, second, pointid);
    }
    else if(!strcmp(action, "radius", true))
    {
        if(floatValue < 1.0 || floatValue > 100.0) return Error(playerid, "Radius harus 1-100 meter.");
        mysql_format(g_SQL, query, sizeof(query), "UPDATE fish_points SET radius=%f, updated_at=UNIX_TIMESTAMP() WHERE id=%d", floatValue, pointid);
    }
    else return Usage(playerid, "/editfishing [idfishing] [location|fish|radius] [value]");
    FishPointMutationToken[playerid]++;
    if(!mysql_tquery(g_SQL, query, "FishPoint_OnEdited", "dddd", playerid, pData[playerid][pID], pointid, FishPointMutationToken[playerid]))
        return Error(playerid, "Gagal mengantre perubahan Spot Fishing.");
    return 1;
}

forward FishPoint_OnEdited(playerid, playerdbid, pointid, token);
public FishPoint_OnEdited(playerid, playerdbid, pointid, token)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid || FishPointMutationToken[playerid] != token) return 1;
    if(mysql_errno(g_SQL) != 0 || cache_affected_rows() < 1) return Error(playerid, "Spot Fishing tidak ditemukan atau perubahan gagal disimpan.");
    FishPoint_LoadPoint();
    return SendClientMessageEx(playerid, COLOR_GREEN, "Spot Fishing #%d berhasil diperbarui.", pointid);
}

CMD:deletefishing(playerid, params[])
{
    if(pData[playerid][pAdmin] < 5) return PermissionError(playerid);
    new pointid, query[160];
    if(sscanf(params, "d", pointid)) return Usage(playerid, "/deletefishing [idfishing]");
    if(pointid < 1) return Error(playerid, "ID Spot Fishing tidak valid.");
    mysql_format(g_SQL, query, sizeof(query), "DELETE FROM fish_points WHERE id=%d", pointid);
    FishPointMutationToken[playerid]++;
    if(!mysql_tquery(g_SQL, query, "FishPoint_OnDeleted", "dddd", playerid, pData[playerid][pID], pointid, FishPointMutationToken[playerid]))
        return Error(playerid, "Gagal mengantre penghapusan Spot Fishing.");
    return 1;
}

forward FishPoint_OnDeleted(playerid, playerdbid, pointid, token);
public FishPoint_OnDeleted(playerid, playerdbid, pointid, token)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid || FishPointMutationToken[playerid] != token) return 1;
    if(mysql_errno(g_SQL) != 0 || cache_affected_rows() < 1) return Error(playerid, "Spot Fishing tidak ditemukan atau gagal dihapus.");
    FishPoint_LoadPoint();
    return SendClientMessageEx(playerid, COLOR_GREEN, "Spot Fishing #%d berhasil dihapus.", pointid);
}

IsAtFishPlace(playerid)
{
	if(IsPlayerConnected(playerid))
	{
        if(FishPoint_GetNearest(playerid) != -1) return 1;
	    if(IsPlayerInRangeOfPoint(playerid,1.0,403.8266,-2088.7598,7.8359) || IsPlayerInRangeOfPoint(playerid,1.0,398.7553,-2088.7490,7.8359))
		{
		    return 1;
		}
		else if(IsPlayerInRangeOfPoint(playerid,1.0,396.2197,-2088.6692,7.8359) || IsPlayerInRangeOfPoint(playerid,1.0,391.1094,-2088.7976,7.8359))
		{
		    return 1;
		}
		else if(IsPlayerInRangeOfPoint(playerid,1.0,383.4157,-2088.7849,7.8359) || IsPlayerInRangeOfPoint(playerid,1.0,374.9598,-2088.7979,7.8359))
		{
		    return 1;
		}
		else if(IsPlayerInRangeOfPoint(playerid,1.0,369.8107,-2088.7927,7.8359) || IsPlayerInRangeOfPoint(playerid,1.0,367.3637,-2088.7925,7.8359))
		{
		    return 1;
		}
		else if(IsPlayerInRangeOfPoint(playerid,1.0,362.2244,-2088.7981,7.8359) || IsPlayerInRangeOfPoint(playerid,1.0,354.5382,-2088.7979,7.8359))
		{
		    return 1;
		}
        else if(Fish_IsNearBoat(playerid) || Fish_IsSwimming(playerid) ||
            Fish_IsNearWaterSurface(playerid) || Fish_IsBoatInWater(playerid))
        {
            return 1;
        }
	}
	return 0;
}

// Fishing species data. Inventory quantity represents kilograms for each species.
static const FishSpeciesName[10][24] =
{
    "Mackerel", "Rabbitfish", "Yellowtail", "Skipjack Tuna",
    "Red Snapper", "Grouper", "Barracuda", "Giant Trevally",
    "Tuna", "Blue Marlin"
};
static const FishSpeciesMin[10] = {1, 2, 4, 8, 16, 32, 50, 100, 170, 300};
static const FishSpeciesMax[10] = {2, 4, 8, 16, 32, 50, 100, 170, 300, 700};
static const FishSpeciesKey[10][16] =
{
    "kembung", "baronang", "ekor_kuning", "tongkol", "kakap_merah",
    "kerapu", "barakuda", "gt", "tuna", "marlin_biru"
};
stock Fish_GetSpeciesDisplayName(const speciesKey[], output[], outputSize)
{
    for(new i = 0; i < sizeof(FishSpeciesKey); i++)
    {
        if(!strcmp(speciesKey, FishSpeciesKey[i], true))
        {
            format(output, outputSize, "%s", FishSpeciesName[i]);
            return 1;
        }
    }
    format(output, outputSize, "%s", speciesKey);
    return 0;
}
static const FishJunkKey[4][16] = {"bottle", "iron_rust", "plastic", "branch"};
static const FishJunkName[4][16] = {"Empty Bottle", "Iron Rust", "Plastic", "Branch"};

new FishPlayerQuantity[MAX_PLAYERS][10];
new FishPlayerWeight[MAX_PLAYERS][10];
new FishPlayerJunk[MAX_PLAYERS][4];
new bool:FishPlayerStockLoaded[MAX_PLAYERS];
new bool:FishMyFishBoxAvailable[MAX_PLAYERS];
new bool:FishCenterPlayerBusy[MAX_PLAYERS];

stock Fish_GetPlayerWeight(playerid)
{
    new total;
    for(new i = 0; i < sizeof(FishSpeciesName); i++)
        total += FishPlayerWeight[playerid][i];
    // Keep legacy generic fish inventory usable during transition.
    total += Inventory_Count(playerid, "Ikan");
    return total;
}

new FishStockLoadToken[MAX_PLAYERS];
new FishStockPendingWrites;
new bool:FishCenterTransactionBusy;
new bool:FishCargoTransactionBusy;
new bool:FishStorageTransactionBusy;
new bool:FishSellTransactionBusy;

// Shared serialized-storage transaction owners. Declared here because
// JOB_BOX_ITEM is included before DATA/ITEM_STORAGE in arch.pwn.
#define FISH_STORAGE_OWNER_NONE (0)
#define FISH_STORAGE_OWNER_ITEM_STORAGE (1)
#define FISH_STORAGE_OWNER_BACKPACK_DROP (2)
#define FISH_STORAGE_OWNER_BACKPACK_CLEANUP (3)
#define FISH_STORAGE_OWNER_BACKPACK_WEAPON (4)
#define FISH_STORAGE_OWNER_BOXITEM_CLAIM (5)
#define FISH_STORAGE_OWNER_BOXITEM_INSURANCE (6)
#define FISH_STORAGE_OWNER_BOXITEM_RENTAL (7)
#define FISH_STORAGE_OWNER_VEHICLE_TRUNK (8)

new FishStorageTransactionOwner = FISH_STORAGE_OWNER_NONE;

stock FishStorageTransaction_End(owner)
{
    if(FishStorageTransactionOwner != owner)
    {
        printf("[STORAGE TXN] Refused to release mismatched owner=%d active=%d.",
            owner, FishStorageTransactionOwner);
        return 0;
    }
    FishStorageTransactionOwner = FISH_STORAGE_OWNER_NONE;
    FishStorageTransactionBusy = false;
    return 1;
}

stock FishStorageTransaction_IsOwner(owner)
{
    return FishStorageTransactionBusy && FishStorageTransactionOwner == owner;
}

new FishSellTransactionPlayer = INVALID_PLAYER_ID;
new FishSellTransactionDbId;
new FishSellTransactionWeight;
new FishSellTransactionPay;
new FishSellTransactionLedgerId;
new bool:FishSellRecoveryCheckBusy;
new bool:FishTransactionRecoveryReady;
new FishRecoveryLedgerId;
new FishRecoveryPlayerDbId;
new FishRecoveryAmount;
new FishRecoveryWeight;
new bool:FishRecoveryPayoutAppliedNow;
new FishEconomyPendingLedgerId;
new bool:FishEconomyRecoveryMode;

stock Fish_LoadPlayerStock(playerid)
{
    FishPlayerStockLoaded[playerid] = false;
    FishStockLoadToken[playerid]++;
    new playerdbid = pData[playerid][pID], token = FishStockLoadToken[playerid];
    for(new i = 0; i < 10; i++)
    {
        FishPlayerQuantity[playerid][i] = 0;
        FishPlayerWeight[playerid][i] = 0;
    }
    for(new j = 0; j < 4; j++) FishPlayerJunk[playerid][j] = 0;
    if(playerdbid < 1) return 0;

    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT species_key, quantity, total_weight FROM fish_player_stock WHERE player_id=%d",
        playerdbid);
    if(!mysql_tquery(g_SQL, query, "Fish_OnPlayerStockLoaded", "ddd", playerid, playerdbid, token))
        return 0;
    return 1;
}

forward Fish_OnPlayerStockLoaded(playerid, playerdbid, token);
public Fish_OnPlayerStockLoaded(playerid, playerdbid, token)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid ||
        FishStockLoadToken[playerid] != token) return 1;
    if(mysql_errno(g_SQL) != 0)
    {
        printf("[FISH] Failed to load player stock: player_db_id=%d mysql_errno=%d.", playerdbid, mysql_errno(g_SQL));
        FishPlayerStockLoaded[playerid] = false;
        Error(playerid, "Gagal memuat stok ikan dari database. Silakan relog atau hubungi admin.");
        return 1;
    }
    new key[32];
    for(new row = 0; row < cache_num_rows(); row++)
    {
        cache_get_value_name(row, "species_key", key);
        for(new i = 0; i < 10; i++)
        {
            if(!strcmp(key, FishSpeciesKey[i], true))
            {
                cache_get_value_name_int(row, "quantity", FishPlayerQuantity[playerid][i]);
                cache_get_value_name_int(row, "total_weight", FishPlayerWeight[playerid][i]);
                break;
            }
        }
    }
    Fish_LoadPlayerJunk(playerid, playerdbid, token);
    return 1;
}

stock Fish_LoadPlayerJunk(playerid, playerdbid, token)
{
    new query[160];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT junk_key, quantity FROM fish_player_junk WHERE player_id=%d", playerdbid);
    if(!mysql_tquery(g_SQL, query, "Fish_OnPlayerJunkLoaded", "ddd", playerid, playerdbid, token))
    {
        FishPlayerStockLoaded[playerid] = false;
        printf("[FISH] Failed to enqueue junk load: player_db_id=%d.", playerdbid);
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
            Error(playerid, "Gagal memuat data fishing junk. Silakan coba relog atau hubungi admin.");
        return 0;
    }
    return 1;
}

forward Fish_OnPlayerJunkLoaded(playerid, playerdbid, token);
public Fish_OnPlayerJunkLoaded(playerid, playerdbid, token)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid ||
        FishStockLoadToken[playerid] != token) return 1;
    if(mysql_errno(g_SQL) != 0)
    {
        FishPlayerStockLoaded[playerid] = false;
        printf("[FISH] Failed to load player junk: player_db_id=%d mysql_errno=%d.", playerdbid, mysql_errno(g_SQL));
        Error(playerid, "Gagal memuat data fishing junk. Silakan relog atau hubungi admin.");
        return 1;
    }
    new key[32];
    for(new row = 0; row < cache_num_rows(); row++)
    {
        cache_get_value_name(row, "junk_key", key);
        for(new i = 0; i < 4; i++)
        {
            if(!strcmp(key, FishJunkKey[i], true))
            {
                cache_get_value_name_int(row, "quantity", FishPlayerJunk[playerid][i]);
                break;
            }
        }
    }
    FishPlayerStockLoaded[playerid] = true;
    return 1;
}

stock Fish_AddCatch(playerid, species, weight)
{
    if(species < 0 || species >= sizeof(FishSpeciesName) || weight < 1)
        return 0;
    if(!FishPlayerStockLoaded[playerid] || pData[playerid][pID] < 1)
        return Error(playerid, "Data stok ikan belum siap.");
    if(FishCargoTransactionBusy || FishStorageTransactionBusy || FishCenterTransactionBusy || FishSellTransactionBusy)
        return Error(playerid, "Transaksi penyimpanan ikan sedang diproses.");
    if(Fish_GetPlayerWeight(playerid) + weight > 500)
        return Error(playerid, "Kapasitas ikan maksimal 500 kg. Jual atau pindahkan sebagian stok terlebih dahulu.");

    new playerdbid = pData[playerid][pID], query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO fish_player_stock (player_id, species_key, quantity, total_weight) VALUES (%d, '%e', 1, %d) ON DUPLICATE KEY UPDATE quantity=quantity+1, total_weight=total_weight+VALUES(total_weight)",
        playerdbid, FishSpeciesKey[species], weight);
    FishStockPendingWrites++;
    if(!mysql_tquery(g_SQL, query, "Fish_OnCatchSaved", "ddddd", playerid, playerdbid, species, weight, FishStockLoadToken[playerid]))
    {
        FishStockPendingWrites--;
        Error(playerid, "Gagal mengantre penyimpanan hasil tangkapan. Silakan coba kembali.");
        return 0;
    }
    FishPlayerQuantity[playerid][species]++;
    FishPlayerWeight[playerid][species] += weight;
    return 1;
}

CMD:fishlist(playerid, params[])
{
    if(!isnull(params)) return Usage(playerid, "/fishlist");
    new text[1200], line[112];
    strcat(text, "ID\tFish Name\tMin Weight\tMax Weight\n");
    for(new i = 0; i < sizeof(FishSpeciesName); i++)
    {
        format(line, sizeof(line), "%d\t%s\t%d kg\t%d kg\n", i + 1, FishSpeciesName[i], FishSpeciesMin[i], FishSpeciesMax[i]);
        strcat(text, line);
    }
    return ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS, "Daftar 10 Jenis Ikan", text, "Tutup", "");
}
CMD:setfish(playerid, params[])
{
    if(pData[playerid][pAdmin] < 4) return PermissionError(playerid);

    new targetid, speciesName[24], weight, species = -1;
    if(sscanf(params, "ds[24]d", targetid, speciesName, weight))
        return Usage(playerid, "/setfish [playerid] [jenis_ikan] [kg]");
    if(!IsPlayerConnected(targetid) || !pData[targetid][IsLoggedIn])
        return SendClientMessageEx(playerid, COLOR_RED, "Pemain tidak online atau belum login.");
    if(!FishPlayerStockLoaded[targetid])
        return SendClientMessageEx(playerid, COLOR_RED, "Data ikan pemain belum selesai dimuat.");

    new numericSpecies;
    if(sscanf(speciesName, "d", numericSpecies) == 0)
    {
        if(numericSpecies >= 1 && numericSpecies <= sizeof(FishSpeciesName)) species = numericSpecies - 1;
    }
    else
    {
        for(new i = 0; i < sizeof(FishSpeciesKey); i++)
            if(!strcmp(speciesName, FishSpeciesKey[i], true) || !strcmp(speciesName, FishSpeciesName[i], true))
            { species = i; break; }
    }
    if(species == -1)
        return SendClientMessageEx(playerid, COLOR_RED, "Jenis ikan tidak dikenal. Gunakan ID 1-10 atau nama pada /fishlist.");
    if(weight < FishSpeciesMin[species] || weight > FishSpeciesMax[species])
        return SendClientMessageEx(playerid, COLOR_RED, "%s hanya menerima berat %d-%d kg per ikan.",
            FishSpeciesName[species], FishSpeciesMin[species], FishSpeciesMax[species]);
    if(Fish_GetPlayerWeight(targetid) + weight > 500)
        return SendClientMessageEx(playerid, COLOR_RED, "Kapasitas ikan pemain maksimal 500 kg.");

    if(!Fish_AddCatch(targetid, species, weight))
        return SendClientMessageEx(playerid, COLOR_RED, "Gagal memasukkan ikan ke stok pemain.");
    SendClientMessageEx(playerid, COLOR_GREEN, "Berhasil memberikan %s (%d kg) kepada %s.",
        FishSpeciesName[species], weight, pData[targetid][pName]);
    SendClientMessageEx(targetid, COLOR_GREEN, "Admin memberikan %s seberat %d kg kepada Anda.",
        FishSpeciesName[species], weight);
    return 1;
}

forward Fish_OnCatchSaved(playerid, playerdbid, species, weight, token);
public Fish_OnCatchSaved(playerid, playerdbid, species, weight, token)
{
    if(FishStockPendingWrites > 0) FishStockPendingWrites--;
    if(mysql_errno(g_SQL) != 0)
    {
        printf("[FISH] Catch save failed: player_db_id=%d species=%d weight=%d mysql_errno=%d.",
            playerdbid, species, weight, mysql_errno(g_SQL));
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid &&
            FishStockLoadToken[playerid] == token)
        {
            if(species >= 0 && species < sizeof(FishSpeciesName))
            {
                if(FishPlayerQuantity[playerid][species] > 0) FishPlayerQuantity[playerid][species]--;
                if(FishPlayerWeight[playerid][species] >= weight) FishPlayerWeight[playerid][species] -= weight;
            }
            Error(playerid, "Hasil tangkapan gagal disimpan ke database. Stok lokal telah dikoreksi.");
        }
        return 0;
    }
    return 1;
}

stock Fish_AddJunk(playerid, junk)
{
    if(junk < 0 || junk >= sizeof(FishJunkKey) || !IsPlayerConnected(playerid) ||
        pData[playerid][pID] < 1 || !FishPlayerStockLoaded[playerid])
        return 0;

    new playerdbid = pData[playerid][pID], query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO fish_player_junk (player_id, junk_key, quantity) VALUES (%d, '%e', 1) ON DUPLICATE KEY UPDATE quantity=quantity+1",
        playerdbid, FishJunkKey[junk]);
    if(!mysql_tquery(g_SQL, query, "Fish_OnJunkSaved", "dddd", playerid, playerdbid, junk, FishStockLoadToken[playerid]))
    {
        printf("[FISH] Failed to enqueue junk save: player_db_id=%d junk=%d.", playerdbid, junk);
        return 0;
    }
    return 1;
}

forward Fish_OnJunkSaved(playerid, playerdbid, junk, token);
public Fish_OnJunkSaved(playerid, playerdbid, junk, token)
{
    if(mysql_errno(g_SQL) != 0)
    {
        printf("[FISH] Junk save failed: player_db_id=%d junk=%d mysql_errno=%d.",
            playerdbid, junk, mysql_errno(g_SQL));
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid &&
            FishStockLoadToken[playerid] == token)
            Error(playerid, "Fishing junk gagal disimpan ke database.");
        return 0;
    }
    if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid &&
        FishStockLoadToken[playerid] == token && junk >= 0 && junk < sizeof(FishJunkKey))
        FishPlayerJunk[playerid][junk]++;
    return 1;
}

#define FISH_GAME_BAR_LEFT (190.0)
#define FISH_GAME_BAR_RIGHT (450.0)
#define FISH_GAME_CENTER (130.0)
#define FISH_GAME_SPEED (1.6)
#define FISH_GAME_MARKER_STEPS (53)
#define FISH_GAME_MARKER_STEP_SIZE (5.0)
new PlayerText:FishGamePanel[MAX_PLAYERS];
new PlayerText:FishGameAccent[MAX_PLAYERS];
new PlayerText:FishGameBrand[MAX_PLAYERS];
new PlayerText:FishGameHint[MAX_PLAYERS];
new PlayerText:FishGameLuck[MAX_PLAYERS];
new PlayerText:FishGameTitle[MAX_PLAYERS];
new PlayerText:FishGameInfo[MAX_PLAYERS];
new PlayerText:FishGameBar[MAX_PLAYERS];
new PlayerText:FishGameZone[MAX_PLAYERS][5];
new PlayerText:FishGameTarget[MAX_PLAYERS];
// Fixed-position radar sprites are switched in sequence. This avoids unsupported
// PlayerTextDrawSetPos and keeps the marker above the bar and active green zone.
new PlayerText:FishGameMarker[MAX_PLAYERS][FISH_GAME_MARKER_STEPS];
new FishGameIconPosition[MAX_PLAYERS];

new PlayerText:FishGameButton[MAX_PLAYERS];
new FishGameTimer[MAX_PLAYERS];
new bool:FishGameActive[MAX_PLAYERS];
new bool:FishGameBaitConsumed[MAX_PLAYERS];
new FishGameLastClickTick[MAX_PLAYERS];
new Float:FishGamePosition[MAX_PLAYERS];
new FishGameDirection[MAX_PLAYERS];
new FishGamePhase[MAX_PLAYERS];
new FishGameFailures[MAX_PLAYERS];
new FishGameMaxSpecies[MAX_PLAYERS];
new FishGameSpeciesA[MAX_PLAYERS], FishGameSpeciesB[MAX_PLAYERS];

stock FishGame_UpdateMarker(playerid)
{
    if(!FishGameActive[playerid]) return 0;

    new markerIndex = floatround(FishGamePosition[playerid] / FISH_GAME_MARKER_STEP_SIZE, floatround_round);
    if(markerIndex < 0) markerIndex = 0;
    if(markerIndex >= FISH_GAME_MARKER_STEPS) markerIndex = FISH_GAME_MARKER_STEPS - 1;

    if(FishGameIconPosition[playerid] == markerIndex) return 1;

    if(FishGameIconPosition[playerid] >= 0 &&
        FishGameIconPosition[playerid] < FISH_GAME_MARKER_STEPS)
        PlayerTextDrawHide(playerid, FishGameMarker[playerid][FishGameIconPosition[playerid]]);

    FishGameIconPosition[playerid] = markerIndex;
    PlayerTextDrawShow(playerid, FishGameMarker[playerid][markerIndex]);
    return 1;
}

stock FishGame_Destroy(playerid)
{
    if(FishGameTimer[playerid]) { KillTimer(FishGameTimer[playerid]); FishGameTimer[playerid] = 0; }
    if(FishGameActive[playerid])
    {
        PlayerTextDrawDestroy(playerid, FishGamePanel[playerid]);
        PlayerTextDrawDestroy(playerid, FishGameAccent[playerid]);
        PlayerTextDrawDestroy(playerid, FishGameBrand[playerid]);
        PlayerTextDrawDestroy(playerid, FishGameHint[playerid]);
        PlayerTextDrawDestroy(playerid, FishGameLuck[playerid]);
        PlayerTextDrawDestroy(playerid, FishGameTitle[playerid]);
        PlayerTextDrawDestroy(playerid, FishGameInfo[playerid]);
        PlayerTextDrawDestroy(playerid, FishGameBar[playerid]);
        for(new phase = 0; phase < 5; phase++)
            PlayerTextDrawDestroy(playerid, FishGameZone[playerid][phase]);
        PlayerTextDrawDestroy(playerid, FishGameTarget[playerid]);
        for(new marker = 0; marker < FISH_GAME_MARKER_STEPS; marker++)
            PlayerTextDrawDestroy(playerid, FishGameMarker[playerid][marker]);
        PlayerTextDrawDestroy(playerid, FishGameButton[playerid]);
    }
    FishGameActive[playerid] = false;
    FishGameBaitConsumed[playerid] = false;
    FishGameLastClickTick[playerid] = 0;
    CancelSelectTextDraw(playerid);
    pData[playerid][pInFish] = 0;
    TogglePlayerControllable(playerid, 1);
    ClearAnimations(playerid);
    SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
    RemovePlayerAttachedObject(playerid, 9);
    return 1;
}

stock FishGame_ApplySpeciesBonus(weights[10], targetStart, targetEnd, bonusPoints, fishChance)
{
    if(bonusPoints <= 0 || fishChance <= 0 || targetStart < 0 ||
        targetEnd >= 10 || targetStart > targetEnd)
        return 1;

    new original[10], targetTotal, sourceTotal;
    for(new i = 0; i < 10; i++)
    {
        original[i] = weights[i];
        if(i >= targetStart && i <= targetEnd) targetTotal += original[i];
        else sourceTotal += original[i];
    }
    if(targetTotal <= 0 || sourceTotal <= 0) return 0;

    // Convert an absolute overall catch-rate bonus into the conditional
    // species pool. Fish chance is 100 minus the junk chance.
    new delta = (bonusPoints * 5000 + (fishChance / 2)) / fishChance;
    if(delta <= 0) return 1;
    if(delta >= sourceTotal) delta = sourceTotal - 1;

    new targetAdded, sourceRemoved;
    for(new i = 0; i < 10; i++)
    {
        if(i >= targetStart && i <= targetEnd)
        {
            new add = (delta * original[i]) / targetTotal;
            weights[i] += add;
            targetAdded += add;
        }
        else
        {
            new remove = (delta * original[i]) / sourceTotal;
            weights[i] -= remove;
            sourceRemoved += remove;
        }
    }

    // Assign integer-rounding remainders to the last member of each group.
    for(new i = targetEnd; i >= targetStart; i--)
    {
        new remainder = delta - targetAdded;
        if(remainder <= 0) break;
        weights[i] += remainder;
        targetAdded += remainder;
    }
    for(new i = 9; i >= 0; i--)
    {
        if(i >= targetStart && i <= targetEnd) continue;
        new remainder = delta - sourceRemoved;
        if(remainder <= 0) break;
        if(weights[i] > remainder)
        {
            weights[i] -= remainder;
            sourceRemoved += remainder;
        }
    }
    return 1;
}

stock FishGame_PickSpecies(failures, junkChance, maxSpecies)
{
    new weights[10] = {769, 709, 650, 590, 530, 470, 410, 350, 291, 231};
    if(maxSpecies < 1 || maxSpecies > sizeof(FishSpeciesName)) maxSpecies = sizeof(FishSpeciesName);
    new fishChance = 100 - junkChance;

    if(maxSpecies >= 8 && failures == 0)
        FishGame_ApplySpeciesBonus(weights, 7, maxSpecies - 1, 2, fishChance);
    else if(maxSpecies >= 8 && failures >= 1 && failures <= 3)
        FishGame_ApplySpeciesBonus(weights, 7, maxSpecies - 1, 1, fishChance);
    else if(maxSpecies >= 5 && failures == 4)
    {
        new targetEnd = (maxSpecies - 1 < 6) ? maxSpecies - 1 : 6;
        FishGame_ApplySpeciesBonus(weights, 4, targetEnd, 3, fishChance);
    }

    new totalWeight;
    for(new i = 0; i < maxSpecies; i++) totalWeight += weights[i];
    new roll = RandomEx(1, totalWeight), cumulative;
    for(new species = 0; species < maxSpecies; species++)
    {
        cumulative += weights[species];
        if(roll <= cumulative) return species;
    }
    return 0;
}

stock FishGame_PickSpeciesPair(failures, junkChance, maxSpecies, fishA, fishB)
{
    new weights[10] = {769, 709, 650, 590, 530, 470, 410, 350, 291, 231};
    new fishChance = 100 - junkChance;
    if(maxSpecies >= 8 && failures == 0)
        FishGame_ApplySpeciesBonus(weights, 7, maxSpecies - 1, 2, fishChance);
    else if(maxSpecies >= 8 && failures >= 1 && failures <= 3)
        FishGame_ApplySpeciesBonus(weights, 7, maxSpecies - 1, 1, fishChance);
    else if(maxSpecies >= 5 && failures == 4)
    {
        new targetEnd = (maxSpecies - 1 < 6) ? maxSpecies - 1 : 6;
        FishGame_ApplySpeciesBonus(weights, 4, targetEnd, 3, fishChance);
    }
    new a = fishA - 1, b = fishB - 1;
    if(a < 0 || a >= 10 || b < 0 || b >= 10 || a == b) return 0;
    new total = weights[a] + weights[b];
    if(total < 1) return a;
    return (RandomEx(1, total) <= weights[a]) ? a : b;
}

stock FishGame_Finish(playerid)
{
    new failures = FishGameFailures[playerid];
    if(failures < 0) failures = 0;
    if(failures > 5) failures = 5;
    new junkChance = 50;
    if(failures == 0 || failures == 1) junkChance = 30;
    else if(failures == 2) junkChance = 45;

    new luck = FishPlayerLuck[playerid];
    if(luck < 10) luck = 10;
    if(luck > 90) luck = 90;
    FishGame_Destroy(playerid);

    if(RandomEx(1, 100) <= junkChance)
    {
        new junk = RandomEx(0, sizeof(FishJunkKey) - 1);
        if(!Fish_AddJunk(playerid, junk))
            return Error(playerid, "Sampah hasil pancing gagal disimpan.");
        SendClientMessageEx(playerid, COLOR_YELLOW,
            "Anda mendapatkan %s. Akurasi: %d/5. Peluang sampah: %d%%.",
            FishJunkName[junk], 5 - failures, junkChance);
        return 1;
    }

    new species;
    if(FishGameSpeciesA[playerid] > 0 && FishGameSpeciesB[playerid] > 0)
        species = FishGame_PickSpeciesPair(failures, junkChance, FishGameMaxSpecies[playerid], FishGameSpeciesA[playerid], FishGameSpeciesB[playerid]);
    else
        species = FishGame_PickSpecies(failures, junkChance, FishGameMaxSpecies[playerid]);
    new weightRoll = RandomEx(1, 100);
    if(luck > 50 && RandomEx(1, 100) <= (luck - 50))
    {
        new heavyRoll = RandomEx(50, 100);
        if(heavyRoll > weightRoll) weightRoll = heavyRoll;
    }
    new weight = FishSpeciesMin[species] +
        (((FishSpeciesMax[species] - FishSpeciesMin[species]) * weightRoll) / 100);
    if(!Fish_AddCatch(playerid, species, weight))
        return Error(playerid, "Tangkapan gagal disimpan ke database.");
    SendClientMessageEx(playerid, COLOR_GREEN,
        "Anda mendapatkan %s seberat %d kg. Akurasi: %d/5. Luck berat: %d%%. Total stok: %d/500 kg.",
        FishSpeciesName[species], weight, luck, Fish_GetPlayerWeight(playerid));
    return 1;
}

stock FishGame_Advance(playerid)
{
    if(!FishGameActive[playerid]) return 0;
    new tick = GetTickCount();
    if(FishGameLastClickTick[playerid] && tick - FishGameLastClickTick[playerid] < 250)
        return 1;
    FishGameLastClickTick[playerid] = tick;
    new Float:windowSize[5] = {16.0, 13.0, 10.0, 7.0, 4.0};
    if(FishGamePosition[playerid] >= (FISH_GAME_CENTER - windowSize[FishGamePhase[playerid]]) &&
        FishGamePosition[playerid] <= (FISH_GAME_CENTER + windowSize[FishGamePhase[playerid]]))
        SendClientMessageEx(playerid, COLOR_GREEN, "Fase %d/5 berhasil.", FishGamePhase[playerid] + 1);
    else
    {
        FishGameFailures[playerid]++;
        SendClientMessageEx(playerid, COLOR_YELLOW, "Fase %d/5 meleset.", FishGamePhase[playerid] + 1);
    }
    // The first completed phase consumes exactly one bait, whether hit or missed.
    // Cancelling before the first phase is completed leaves the bait untouched.
    if(FishGamePhase[playerid] == 0 && !FishGameBaitConsumed[playerid])
    {
        if(pData[playerid][pWorm] > 0) pData[playerid][pWorm]--;
        FishGameBaitConsumed[playerid] = true;
    }
    new previousPhase = FishGamePhase[playerid];
    FishGamePhase[playerid]++;
    if(FishGamePhase[playerid] >= 5) return FishGame_Finish(playerid);
    PlayerTextDrawHide(playerid, FishGameZone[playerid][previousPhase]);
    PlayerTextDrawShow(playerid, FishGameZone[playerid][FishGamePhase[playerid]]);
    // Marker sprites were allocated after the gameplay layers, so they remain
    // above the active green zone without being recreated on every phase.
    FishGame_UpdateMarker(playerid);
    new status[64];
    format(status, sizeof(status), "FASE %d/5  |  AKURASI %d/5",
        FishGamePhase[playerid] + 1, FishGamePhase[playerid] - FishGameFailures[playerid]);
    PlayerTextDrawSetString(playerid, FishGameInfo[playerid], status);
    return 1;
}

forward FishGame_Tick(playerid);
public FishGame_Tick(playerid)
{
    if(!IsPlayerConnected(playerid) || !FishGameActive[playerid])
    {
        if(IsPlayerConnected(playerid)) FishGame_Destroy(playerid);
        return 0;
    }
    FishGamePosition[playerid] += (FishGameDirection[playerid] * FISH_GAME_SPEED);
    if(FishGamePosition[playerid] >= (FISH_GAME_BAR_RIGHT - FISH_GAME_BAR_LEFT))
    {
        FishGamePosition[playerid] = (FISH_GAME_BAR_RIGHT - FISH_GAME_BAR_LEFT);
        FishGameDirection[playerid] = -1;
    }
    else if(FishGamePosition[playerid] <= 0.0)
    {
        FishGamePosition[playerid] = 0.0;
        FishGameDirection[playerid] = 1;
    }
    // Switch between pre-positioned radar sprites; no unsupported position native.
    FishGame_UpdateMarker(playerid);
    return 1;
}

stock FishGame_Start(playerid)
{
    if(FishGameActive[playerid]) return Error(playerid, "Mini-game memancing sedang berjalan.");
    if(Fish_GetPlayerWeight(playerid) >= 500)
        return Error(playerid, "Kapasitas ikan sudah penuh (500 kg). Jual atau pindahkan sebagian stok terlebih dahulu.");
    if(FishCargoTransactionBusy || FishStorageTransactionBusy || FishSellTransactionBusy || FishCenterTransactionBusy)
        return Error(playerid, "Transaksi penyimpanan ikan sedang diproses.");
    if(pData[playerid][pWorm] < 1) return Error(playerid, "Anda tidak mempunyai umpan.");

    FishPlayerLuck[playerid] = FishRadar_GetPlayerLuck(playerid);
    new fishingPointSlot = FishPoint_GetNearest(playerid);
    FishGameMaxSpecies[playerid] = (fishingPointSlot == -1) ? 10 : FishPointMaxFish[fishingPointSlot];
    FishGameSpeciesA[playerid] = (fishingPointSlot == -1) ? 0 : FishPointActiveFishA[fishingPointSlot];
    FishGameSpeciesB[playerid] = (fishingPointSlot == -1) ? 0 : FishPointActiveFishB[fishingPointSlot];
    FishGamePhase[playerid] = 0;
    FishGameBaitConsumed[playerid] = false;
    FishGameFailures[playerid] = 0;
    FishGameLastClickTick[playerid] = 0;
    FishGamePosition[playerid] = 0.0;
    FishGameDirection[playerid] = 1;
    FishGameActive[playerid] = true;
    pData[playerid][pInFish] = 1;

    // Rebuilt compact fishing HUD on the standard 640x448 SA-MP canvas.
    FishGamePanel[playerid] = CreatePlayerTextDraw(playerid, 174.0, 252.0, "_");
    PlayerTextDrawFont(playerid, FishGamePanel[playerid], 1);
    PlayerTextDrawLetterSize(playerid, FishGamePanel[playerid], 0.0, 13.0);
    PlayerTextDrawTextSize(playerid, FishGamePanel[playerid], 466.0, 0.0);
    PlayerTextDrawUseBox(playerid, FishGamePanel[playerid], 1);
    PlayerTextDrawBoxColor(playerid, FishGamePanel[playerid], 0x071522E8);
    PlayerTextDrawSetOutline(playerid, FishGamePanel[playerid], 0);
    PlayerTextDrawShow(playerid, FishGamePanel[playerid]);

    FishGameAccent[playerid] = CreatePlayerTextDraw(playerid, 174.0, 252.0, "_");
    PlayerTextDrawFont(playerid, FishGameAccent[playerid], 1);
    PlayerTextDrawLetterSize(playerid, FishGameAccent[playerid], 0.0, 0.35);
    PlayerTextDrawTextSize(playerid, FishGameAccent[playerid], 466.0, 0.0);
    PlayerTextDrawUseBox(playerid, FishGameAccent[playerid], 1);
    PlayerTextDrawBoxColor(playerid, FishGameAccent[playerid], 0x18B9B0FF);
    PlayerTextDrawShow(playerid, FishGameAccent[playerid]);

    FishGameBrand[playerid] = CreatePlayerTextDraw(playerid, 190.0, 266.0, "hud:radar_boatyard");
    PlayerTextDrawFont(playerid, FishGameBrand[playerid], 4);
    PlayerTextDrawTextSize(playerid, FishGameBrand[playerid], 30.0, 30.0);
    PlayerTextDrawSetProportional(playerid, FishGameBrand[playerid], 1);
    PlayerTextDrawColor(playerid, FishGameBrand[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid, FishGameBrand[playerid], 0);
    PlayerTextDrawShow(playerid, FishGameBrand[playerid]);

    FishGameTitle[playerid] = CreatePlayerTextDraw(playerid, 228.0, 267.0, "~w~FISHING ~g~CHALLENGE");
    PlayerTextDrawFont(playerid, FishGameTitle[playerid], 2);
    PlayerTextDrawLetterSize(playerid, FishGameTitle[playerid], 0.25, 1.15);
    PlayerTextDrawColor(playerid, FishGameTitle[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid, FishGameTitle[playerid], 1);
    PlayerTextDrawShow(playerid, FishGameTitle[playerid]);

    FishGameLuck[playerid] = CreatePlayerTextDraw(playerid, 450.0, 269.0, "~g~LUCK --%");
    PlayerTextDrawFont(playerid, FishGameLuck[playerid], 1);
    PlayerTextDrawLetterSize(playerid, FishGameLuck[playerid], 0.16, 0.85);
    PlayerTextDrawAlignment(playerid, FishGameLuck[playerid], 3);
    PlayerTextDrawColor(playerid, FishGameLuck[playerid], 0x9FE8D7FF);
    PlayerTextDrawSetOutline(playerid, FishGameLuck[playerid], 1);
    PlayerTextDrawShow(playerid, FishGameLuck[playerid]);

    FishGameInfo[playerid] = CreatePlayerTextDraw(playerid, 320.0, 299.0, "~w~PHASE 1/5   ~g~ACCURACY 0/5");
    PlayerTextDrawFont(playerid, FishGameInfo[playerid], 1);
    PlayerTextDrawLetterSize(playerid, FishGameInfo[playerid], 0.19, 0.95);
    PlayerTextDrawAlignment(playerid, FishGameInfo[playerid], 2);
    PlayerTextDrawColor(playerid, FishGameInfo[playerid], 0xEAF6FFFF);
    PlayerTextDrawSetOutline(playerid, FishGameInfo[playerid], 1);
    PlayerTextDrawShow(playerid, FishGameInfo[playerid]);

    FishGameBar[playerid] = CreatePlayerTextDraw(playerid, FISH_GAME_BAR_LEFT, 331.0, "_");
    PlayerTextDrawFont(playerid, FishGameBar[playerid], 1);
    PlayerTextDrawLetterSize(playerid, FishGameBar[playerid], 0.0, 1.05);
    PlayerTextDrawTextSize(playerid, FishGameBar[playerid], FISH_GAME_BAR_RIGHT, 0.0);
    PlayerTextDrawUseBox(playerid, FishGameBar[playerid], 1);
    PlayerTextDrawBoxColor(playerid, FishGameBar[playerid], 0x243B4BCC);
    PlayerTextDrawShow(playerid, FishGameBar[playerid]);

    static const Float:windowSize[5] = {16.0, 13.0, 10.0, 7.0, 4.0};
    for(new phase = 0; phase < 5; phase++)
    {
        FishGameZone[playerid][phase] = CreatePlayerTextDraw(playerid,
            FISH_GAME_BAR_LEFT + FISH_GAME_CENTER - windowSize[phase], 331.0, "_");
        PlayerTextDrawFont(playerid, FishGameZone[playerid][phase], 1);
        PlayerTextDrawLetterSize(playerid, FishGameZone[playerid][phase], 0.0, 1.05);
        PlayerTextDrawTextSize(playerid, FishGameZone[playerid][phase],
            FISH_GAME_BAR_LEFT + FISH_GAME_CENTER + windowSize[phase], 0.0);
        PlayerTextDrawUseBox(playerid, FishGameZone[playerid][phase], 1);
        PlayerTextDrawBoxColor(playerid, FishGameZone[playerid][phase], 0x35D07F99);
        PlayerTextDrawSetOutline(playerid, FishGameZone[playerid][phase], 0);
        if(phase == 0) PlayerTextDrawShow(playerid, FishGameZone[playerid][phase]);
        else PlayerTextDrawHide(playerid, FishGameZone[playerid][phase]);
    }

    FishGameTarget[playerid] = CreatePlayerTextDraw(playerid,
        FISH_GAME_BAR_LEFT + FISH_GAME_CENTER, 319.0, "|");
    PlayerTextDrawFont(playerid, FishGameTarget[playerid], 1);
    PlayerTextDrawLetterSize(playerid, FishGameTarget[playerid], 0.30, 1.45);
    PlayerTextDrawColor(playerid, FishGameTarget[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid, FishGameTarget[playerid], 1);
    PlayerTextDrawShow(playerid, FishGameTarget[playerid]);

    // Reserve the interactive control before allocating the 131 marker sprites.
    // This keeps the FISH button available when other HUDs consume textdraw slots.
    FishGameButton[playerid] = CreatePlayerTextDraw(playerid, 320.0, 363.0, "~w~F I S H");
    PlayerTextDrawFont(playerid, FishGameButton[playerid], 2);
    PlayerTextDrawLetterSize(playerid, FishGameButton[playerid], 0.27, 1.2);
    PlayerTextDrawAlignment(playerid, FishGameButton[playerid], 2);
    PlayerTextDrawTextSize(playerid, FishGameButton[playerid], 100.0, 30.0);
    PlayerTextDrawUseBox(playerid, FishGameButton[playerid], 1);
    PlayerTextDrawBoxColor(playerid, FishGameButton[playerid], 0x087F5BEE);
    PlayerTextDrawSetSelectable(playerid, FishGameButton[playerid], 1);
    PlayerTextDrawShow(playerid, FishGameButton[playerid]);

    FishGameIconPosition[playerid] = -1;

    new luckLabel[32];
    format(luckLabel, sizeof(luckLabel), "~g~LUCK %d%%", FishPlayerLuck[playerid]);
    PlayerTextDrawSetString(playerid, FishGameLuck[playerid], luckLabel);



    FishGameHint[playerid] = CreatePlayerTextDraw(playerid, 320.0, 397.0, "~w~TAP FISH WHEN THE MARKER IS INSIDE THE GREEN ZONE");
    PlayerTextDrawFont(playerid, FishGameHint[playerid], 1);
    PlayerTextDrawLetterSize(playerid, FishGameHint[playerid], 0.13, 0.72);
    PlayerTextDrawAlignment(playerid, FishGameHint[playerid], 2);
    PlayerTextDrawColor(playerid, FishGameHint[playerid], 0xB8C9D8FF);
    PlayerTextDrawSetOutline(playerid, FishGameHint[playerid], 1);
    PlayerTextDrawShow(playerid, FishGameHint[playerid]);

    // Create the moving marker last so its sprite layer stays above the bar,
    // target line, and changing green zones. 53 positions cover 0..260px at 5px.
    for(new marker = 0; marker < FISH_GAME_MARKER_STEPS; marker++)
    {
        new Float:markerX = FISH_GAME_BAR_LEFT +
            (float(marker) * FISH_GAME_MARKER_STEP_SIZE) - 7.0;
        FishGameMarker[playerid][marker] = CreatePlayerTextDraw(playerid,
            markerX, 322.0, "hud:radar_boatyard");
        PlayerTextDrawFont(playerid, FishGameMarker[playerid][marker], 4);
        PlayerTextDrawTextSize(playerid, FishGameMarker[playerid][marker], 14.0, 14.0);
        PlayerTextDrawColor(playerid, FishGameMarker[playerid][marker], 0xFFFFFFFF);
        PlayerTextDrawSetOutline(playerid, FishGameMarker[playerid][marker], 0);
        PlayerTextDrawSetProportional(playerid, FishGameMarker[playerid][marker], 1);
        if(marker == 0) PlayerTextDrawShow(playerid, FishGameMarker[playerid][marker]);
        else PlayerTextDrawHide(playerid, FishGameMarker[playerid][marker]);
    }
    FishGameIconPosition[playerid] = 0;

    SelectTextDraw(playerid, 0xFFFFFFFF);
    TogglePlayerControllable(playerid, 0);
    ApplyAnimation(playerid, "SWORD", "sword_block", 50.0, 0, 1, 0, 1, 1);
    SetPlayerAttachedObject(playerid, 9, 18632, 6, 0.079376, 0.037070, 0.007706,
        181.482910, 0.000000, 0.000000, 1.000000, 1.000000, 1.000000);
    FishGameTimer[playerid] = SetTimerEx("FishGame_Tick", 25, true, "i", playerid);
    return 1;
}

forward FishGame_HandleClick(playerid, playertextid);
public FishGame_HandleClick(playerid, playertextid)
{
    if(FishGameActive[playerid] && PlayerText:playertextid == FishGameButton[playerid])
        return FishGame_Advance(playerid);
    return 0;
}

// PlayerTextDraw clicks are dispatched by DATA/TEXTDRAWCLICK.pwn
// through FishGame_HandleClick; no duplicate YSI hook is required.

hook OnPlayerClickTextDraw(playerid, Text:clickedid)
{
    if(_:clickedid == _:INVALID_TEXT_DRAW && FishGameActive[playerid])
    {
        FishGame_Destroy(playerid);
        SendClientMessage(playerid, COLOR_YELLOW, "Mini-game memancing dibatalkan. Umpan tidak digunakan.");
    }
    return 1;
}

hook OnPlayerDeath(playerid, killerid, reason)
{
    if(FishGameActive[playerid])
        FishGame_Destroy(playerid);
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    FishRadarCheckpointToken[playerid]++;
    DisablePlayerRaceCheckpoint(playerid);
    if(FishGameActive[playerid]) FishGame_Destroy(playerid);
    FishCargo_ResetDialogState(playerid);
    FishCenter_ResetPlayerState(playerid);
    return 1;
}

stock Fish_IsOnWatercraft(playerid)
{
    // Fishing is allowed aboard or within five metres of any boat.
    return Fish_IsNearBoat(playerid);
}

CMD:myfish(playerid, params[])
{
    if(!isnull(params)) return Usage(playerid, "/myfish");
    if(!FishPlayerStockLoaded[playerid])
        return SendClientMessageEx(playerid, COLOR_RED, "Data ikan masih dimuat. Coba beberapa saat lagi.");
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT COUNT(*) AS fish_count, COALESCE(SUM(total_weight),0) AS fish_weight FROM box_item_items WHERE owner_id=%d AND item_type='fish' AND source_type='rental' AND expires_at>UNIX_TIMESTAMP()",
        pData[playerid][pID]);
    mysql_tquery(g_SQL, query, "Fish_OnMyFishBoxCheck", "dd", playerid, pData[playerid][pID]);
    return 1;
}

forward Fish_OnMyFishBoxCheck(playerid, playerdbid);
public Fish_OnMyFishBoxCheck(playerid, playerdbid)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid) return 1;
    new count, weight, menu[160];
    cache_get_value_name_int(0, "fish_count", count);
    cache_get_value_name_int(0, "fish_weight", weight);
    FishMyFishBoxAvailable[playerid] = (count > 0);
    if(count > 0)
        format(menu, sizeof(menu), "Personal Fish Inventory\nFish from Box Item (%d kg)", weight);
    else
        format(menu, sizeof(menu), "Personal Fish Inventory");
    return ShowPlayerDialog(playerid, 0x7F52, DIALOG_STYLE_LIST, "My Fish", menu, "Pilih", "Tutup");
}

stock Fish_ShowInventoryDialog(playerid)
{
    new text[1400], line[128], total = 0, remaining;
    strcat(text, "Jenis Ikan\tJumlah\tBerat\n");
    for(new i = 0; i < sizeof(FishSpeciesName); i++)
    {
        if(FishPlayerQuantity[playerid][i] < 1 || FishPlayerWeight[playerid][i] < 1) continue;
        format(line, sizeof(line), "%s\t%d ekor\t%d kg\n",
            FishSpeciesName[i], FishPlayerQuantity[playerid][i], FishPlayerWeight[playerid][i]);
        strcat(text, line);
        total += FishPlayerWeight[playerid][i];
    }
    remaining = 500 - Fish_GetPlayerWeight(playerid);
    if(remaining < 0) remaining = 0;
    format(line, sizeof(line), "\nTotal stok ikan: %d kg\nSisa kapasitas: %d kg / 500 kg", total, remaining);
    strcat(text, line);
    return ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS, "Stok Ikan Saya", text, "Tutup", "");
}

CMD:fish(playerid,params[])
{
    if(FishCenterTransactionBusy || FishCargoTransactionBusy || FishStorageTransactionBusy || FishSellTransactionBusy)
        return Error(playerid, "Transaksi penyimpanan ikan sedang diproses. Memancing ditahan sementara.");
    if(FishCenterPlayerBusy[playerid])
        return Error(playerid, "Transaksi Fish Center sedang diproses.");
    if(!FishPlayerStockLoaded[playerid])
        return Error(playerid, "Data ikan sedang dimuat. Coba beberapa saat lagi.");
	if(Inventory_Count(playerid, "Fish Rod") > 0)
	{
	    if(pData[playerid][pWorm] > 0)
	    {
	        if(IsAtFishPlace(playerid))
	        {
	            new fishingPointSlot = FishPoint_GetNearest(playerid);
	            if(fishingPointSlot == -1 && Fish_IsOnWatercraft(playerid) && !Fish_IsBoatInWater(playerid))
	                return Error(playerid, "Perahu harus berada di area perairan untuk memancing.");
	            if(fishingPointSlot == -1 && Fish_IsSwimming(playerid) && !Fish_IsOnWatercraft(playerid))
	                return Error(playerid, "Anda tidak dapat memancing sambil berenang. Gunakan perahu.");
				if(pData[playerid][pInFish] == 0)
				{
					if(Fish_GetPlayerWeight(playerid) > 500)
					{
					    /*SendClientMessage(playerid,COLOR_YELLOW,"*[JOB] You have enough fishes and you are tiered of fishing.");
					    SendClientMessage(playerid,COLOR_YELLOW,"*[JOB] You can sell your fishes at lighthouse");
						AlreadyFished[playerid] = 1;
						//SetPlayerCheckpoint(playerid, 2766.6602,-2575.1614,3.0000,3.0);
						SetTimerEx("StopFish", 1000*60*10, 0, "i",playerid);*/
						Error(playerid, "Berat ikan anda melebihi 500 kg. Kurangi beban ikan sebelum memancing kembali.");
					}
					else
					{
                        if(!FishGame_Start(playerid)) return 1;
                        SendNearbyMessage(playerid, 20.0, COLOR_PURPLE, "** %s swings fishing rod and starts fishing", ReturnName(playerid));
					}
				}
				else
				{
				    Error(playerid, "Tunggu beberapa saat lagi.");
				    return 1;
				}
			}
			else
			{
			    Error(playerid, "Anda harus berada di laut.");
			    return 1;
			}
		}
		else
		{
			Error(playerid, "Anda tidak mempunyai umpan.");
		}
	}
	else
	{
		Error(playerid, "Anda tidak mempunyai fishing tool/pancingan.");
	}
	return 1;
}


// -----------------------------------------------------------------------------
// Startup recovery for committed Fish Sell payouts.
// The InnoDB ledger is authoritative; players.fish_sell_txn makes MyISAM payout
// updates idempotent across a lost callback or server restart.
// -----------------------------------------------------------------------------
stock FishEconomy_Apply(ledgerid, weight, amount, bool:recovery)
{
    if(ledgerid < 1 || weight < 1 || amount < 1) return 0;
    FishEconomyPendingLedgerId = ledgerid;
    FishEconomyRecoveryMode = recovery;

    new query[512];
    mysql_format(g_FishSQL, query, sizeof(query),
        "UPDATE server s INNER JOIN fish_transaction_ledger l ON l.id=%d SET s.food=s.food+l.total_weight, s.servermoney=s.servermoney-l.amount, l.economy_applied=1, l.updated_at=UNIX_TIMESTAMP(), l.reconciled_at=UNIX_TIMESTAMP() WHERE s.id=0 AND l.transaction_type='SELL' AND l.state='PAID' AND l.economy_applied=0",
        ledgerid);
    if(!mysql_tquery(g_FishSQL, query, "FishEconomy_OnUpdated"))
    {
        printf("[FISH ECONOMY] Could not enqueue atomic economy update for ledger=%d. Recovery remains pending.",
            ledgerid);
        return 0;
    }
    return 1;
}

forward FishEconomy_OnUpdated();
public FishEconomy_OnUpdated()
{
    if(mysql_errno(g_FishSQL))
    {
        printf("[FISH ECONOMY] Atomic update returned mysql_errno=%d for ledger=%d; verifying marker.",
            mysql_errno(g_FishSQL), FishEconomyPendingLedgerId);
    }
    new query[320];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT l.economy_applied, s.food, s.servermoney FROM fish_transaction_ledger l INNER JOIN server s ON s.id=0 WHERE l.id=%d AND l.transaction_type='SELL' FOR UPDATE",
        FishEconomyPendingLedgerId);
    if(!mysql_tquery(g_SQL, query, "FishEconomy_OnVerified"))
        printf("[FISH ECONOMY] Could not enqueue ledger verification for transaction=%d.",
            FishEconomyPendingLedgerId);
    return 1;
}

forward FishEconomy_OnVerified();
public FishEconomy_OnVerified()
{
    if(mysql_errno(g_SQL) || !cache_num_rows())
    {
        printf("[FISH ECONOMY] Could not verify durable economy state for ledger=%d: mysql_errno=%d.",
            FishEconomyPendingLedgerId, mysql_errno(g_SQL));
        return 1;
    }
    new applied, food, servermoney;
    cache_get_value_name_int(0, "economy_applied", applied);
    cache_get_value_name_int(0, "food", food);
    cache_get_value_name_int(0, "servermoney", servermoney);
    if(!applied)
    {
        printf("[FISH ECONOMY] Economy effect remains unapplied for ledger=%d; transaction gate stays closed.",
            FishEconomyPendingLedgerId);
        return 1;
    }

    Food = food;
    ServerMoney = servermoney;
    CreateServerPoint();
    printf("[FISH ECONOMY] Durable server effects confirmed for ledger=%d: Food=%d ServerMoney=%d.",
        FishEconomyPendingLedgerId, Food, ServerMoney);

    if(FishEconomyRecoveryMode)
        return FishTxnRec_ScanEconomy();

    FishSell_Release(FishSellTransactionPlayer, FishSellTransactionDbId);
    return 1;
}

stock FishTransactionRecovery_Start()
{
    FishTransactionRecoveryReady = false;
    FishRecoveryLedgerId = 0;
    FishRecoveryPlayerDbId = 0;
    FishRecoveryAmount = 0;
    FishRecoveryWeight = 0;
    FishRecoveryPayoutAppliedNow = false;
    if(g_SQL == MYSQL_INVALID_HANDLE || g_FishSQL == MYSQL_INVALID_HANDLE)
    {
        print("[FISH RECOVERY] Database handles unavailable; Fishing transactions remain disabled.");
        return 0;
    }
    if(!mysql_tquery(g_SQL, "SELECT fish_sell_txn FROM players LIMIT 0", "FishTxnRec_OnSchemaChecked"))
    {
        print("[FISH RECOVERY] Could not validate payout marker schema; Fishing transactions remain disabled.");
        return 0;
    }
    return 1;
}

forward FishTxnRec_OnSchemaChecked();
public FishTxnRec_OnSchemaChecked()
{
    if(mysql_errno(g_SQL))
    {
        printf("[FISH RECOVERY] Required players.fish_sell_txn column is unavailable: mysql_errno=%d. Transactions remain disabled.",
            mysql_errno(g_SQL));
        return 1;
    }
    if(!mysql_tquery(g_FishSQL, "SELECT economy_applied FROM fish_transaction_ledger LIMIT 0",
        "FishTxnRec_OnLedSchema"))
        print("[FISH RECOVERY] Could not validate economy ledger schema; transactions remain disabled.");
    return 1;
}

forward FishTxnRec_OnLedSchema();
public FishTxnRec_OnLedSchema()
{
    if(mysql_errno(g_FishSQL))
    {
        printf("[FISH RECOVERY] Required economy_applied column is unavailable: mysql_errno=%d.",
            mysql_errno(g_FishSQL));
        return 1;
    }
    if(!mysql_tquery(g_FishSQL,
        "SELECT ENGINE FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='server' LIMIT 1",
        "FishTxnRec_OnEngCheck"))
        print("[FISH RECOVERY] Could not validate server table engine; transactions remain disabled.");
    return 1;
}

forward FishTxnRec_OnEngCheck();
public FishTxnRec_OnEngCheck()
{
    if(mysql_errno(g_FishSQL) || !cache_num_rows())
    {
        printf("[FISH RECOVERY] Could not verify server table engine: mysql_errno=%d.",
            mysql_errno(g_FishSQL));
        return 1;
    }
    new engine[24];
    cache_get_value_name(0, "ENGINE", engine, sizeof(engine));
    if(strcmp(engine, "InnoDB", true))
    {
        printf("[FISH RECOVERY] server table engine is %s, expected InnoDB. Fishing transactions remain disabled.", engine);
        return 1;
    }
    return FishTxnRec_ScanEconomy();
}

stock FishTxnRec_ScanEconomy()
{
    new query[320];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT id, amount, total_weight FROM fish_transaction_ledger WHERE transaction_type='SELL' AND state='PAID' AND economy_applied=0 ORDER BY id ASC LIMIT 1");
    if(!mysql_tquery(g_SQL, query, "FishTxnRec_OnEconomyPending"))
        print("[FISH RECOVERY] Could not enqueue unapplied economy scan; transactions remain disabled.");
    return 1;
}

forward FishTxnRec_OnEconomyPending();
public FishTxnRec_OnEconomyPending()
{
    if(mysql_errno(g_SQL))
    {
        printf("[FISH RECOVERY] Economy recovery scan failed: mysql_errno=%d.", mysql_errno(g_SQL));
        return 1;
    }
    if(!cache_num_rows())
    {
        if(!mysql_tquery(g_SQL,
            "SELECT id, player_id, amount, total_weight FROM fish_transaction_ledger WHERE transaction_type='SELL' AND state='PAYOUT_PENDING' ORDER BY id ASC LIMIT 2",
            "FishTxnRec_OnPending"))
            print("[FISH RECOVERY] Could not enqueue pending payout scan; transactions remain disabled.");
        return 1;
    }

    new ledgerid, amount, weight;
    cache_get_value_name_int(0, "id", ledgerid);
    cache_get_value_name_int(0, "amount", amount);
    cache_get_value_name_int(0, "total_weight", weight);
    if(ledgerid < 1 || amount < 1 || weight < 1)
    {
        print("[FISH RECOVERY] Unapplied economy row contains invalid values. Manual reconciliation required.");
        return 1;
    }
    return FishEconomy_Apply(ledgerid, weight, amount, true);
}

forward FishTxnRec_OnPending();
public FishTxnRec_OnPending()
{
    if(mysql_errno(g_SQL))
    {
        printf("[FISH RECOVERY] Pending payout scan failed: mysql_errno=%d. Transactions remain disabled.", mysql_errno(g_SQL));
        return 1;
    }
    new rows = cache_num_rows();
    if(rows == 0)
    {
        FishTransactionRecoveryReady = true;
        print("[FISH RECOVERY] No pending Fish Sell payouts. Fishing transaction gate opened.");
        return 1;
    }
    if(rows != 1)
    {
        printf("[FISH RECOVERY] Found %d pending payouts; expected at most one. Manual reconciliation required.", rows);
        return 1;
    }
    cache_get_value_name_int(0, "id", FishRecoveryLedgerId);
    cache_get_value_name_int(0, "player_id", FishRecoveryPlayerDbId);
    cache_get_value_name_int(0, "amount", FishRecoveryAmount);
    cache_get_value_name_int(0, "total_weight", FishRecoveryWeight);
    if(FishRecoveryLedgerId < 1 || FishRecoveryPlayerDbId < 1 ||
        FishRecoveryAmount < 1 || FishRecoveryWeight < 1 ||
        FishRecoveryAmount > 2147483647)
    {
        print("[FISH RECOVERY] Pending payout row contains invalid values. Manual reconciliation required.");
        return 1;
    }
    new query[320];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE players SET money=money+%d, fish=0, fish_sell_txn=%d WHERE reg_id=%d AND fish_sell_txn<%d AND money<=%d",
        FishRecoveryAmount, FishRecoveryLedgerId, FishRecoveryPlayerDbId,
        FishRecoveryLedgerId, 2147483647 - FishRecoveryAmount);
    if(!mysql_tquery(g_SQL, query, "FishTxnRec_OnPlayerPaid"))
        print("[FISH RECOVERY] Could not enqueue idempotent player payout. Transactions remain disabled.");
    return 1;
}

forward FishTxnRec_OnPlayerPaid();
public FishTxnRec_OnPlayerPaid()
{
    if(mysql_errno(g_SQL))
    {
        printf("[FISH RECOVERY] Player payout update failed: ledger=%d mysql_errno=%d.",
            FishRecoveryLedgerId, mysql_errno(g_SQL));
        return 1;
    }
    if(cache_affected_rows() == 1)
    {
        FishRecoveryPayoutAppliedNow = true;
        return FishTxnRec_MarkPaid();
    }
    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT fish_sell_txn FROM players WHERE reg_id=%d", FishRecoveryPlayerDbId);
    if(!mysql_tquery(g_SQL, query, "FishTxnRec_OnMarker"))
        print("[FISH RECOVERY] Could not enqueue payout marker check. Transactions remain disabled.");
    return 1;
}

forward FishTxnRec_OnMarker();
public FishTxnRec_OnMarker()
{
    if(mysql_errno(g_SQL) || !cache_num_rows())
    {
        print("[FISH RECOVERY] Player payout marker could not be verified. Transactions remain disabled.");
        return 1;
    }
    new marker;
    cache_get_value_name_int(0, "fish_sell_txn", marker);
    if(marker < FishRecoveryLedgerId)
    {
        printf("[FISH RECOVERY] Player payout is not confirmed: ledger=%d player=%d marker=%d.",
            FishRecoveryLedgerId, FishRecoveryPlayerDbId, marker);
        return 1;
    }
    return FishTxnRec_MarkPaid();
}

stock FishTxnRec_MarkPaid()
{
    new query[224];
    mysql_format(g_FishSQL, query, sizeof(query),
        "UPDATE fish_transaction_ledger SET state='PAID', updated_at=UNIX_TIMESTAMP(), reconciled_at=UNIX_TIMESTAMP() WHERE id=%d AND transaction_type='SELL' AND state='PAYOUT_PENDING'",
        FishRecoveryLedgerId);
    if(!mysql_tquery(g_FishSQL, query, "FishTxnRec_OnLedgerPaid"))
    {
        print("[FISH RECOVERY] Could not enqueue ledger finalization. Transactions remain disabled.");
        return 0;
    }
    return 1;
}

forward FishTxnRec_OnLedgerPaid();
public FishTxnRec_OnLedgerPaid()
{
    if(mysql_errno(g_FishSQL) || cache_affected_rows() != 1)
    {
        printf("[FISH RECOVERY] Ledger finalization failed for transaction=%d. Transactions remain disabled.",
            FishRecoveryLedgerId);
        return 1;
    }
    if(FishRecoveryPayoutAppliedNow)
    {
        for(new playerid = 0; playerid < MAX_PLAYERS; playerid++)
        {
            if(IsPlayerConnected(playerid) && pData[playerid][pID] == FishRecoveryPlayerDbId)
                GivePlayerMoneyEx(playerid, FishRecoveryAmount);
        }
    }
    FishRecoveryPayoutAppliedNow = false;
    printf("[FISH RECOVERY] Player payout reconciled for Fish Sell transaction=%d player=%d amount=%d weight=%d.",
        FishRecoveryLedgerId, FishRecoveryPlayerDbId, FishRecoveryAmount, FishRecoveryWeight);
    return FishEconomy_Apply(FishRecoveryLedgerId, FishRecoveryWeight, FishRecoveryAmount, true);
}

stock FishSell_IsCurrent(playerid, playerdbid)
{
    return FishSellTransactionBusy &&
        FishSellTransactionPlayer == playerid &&
        FishSellTransactionDbId == playerdbid;
}

stock FishSell_Release(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid)) return 0;
    FishSellTransactionBusy = false;
    FishSellTransactionPlayer = INVALID_PLAYER_ID;
    FishSellTransactionDbId = 0;
    FishSellTransactionWeight = 0;
    FishSellTransactionPay = 0;
    FishSellTransactionLedgerId = 0;
    FishSellRecoveryCheckBusy = false;
    FishSellTransactionPlayerBusy[playerid] = false;
    return 1;
}

stock FishSell_Abort(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid)) return 0;
    if(!mysql_tquery(g_FishSQL, "ROLLBACK", "FishSell_OnRollback", "dd", playerid, playerdbid))
    {
        print("[FISH SELL] Failed to enqueue ROLLBACK; transaction lock remains held for safety.");
    }
    return 1;
}

forward FishSell_OnStarted(playerid, playerdbid);
public FishSell_OnStarted(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL))
    {
        FishSell_Release(playerid, playerdbid);
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
            Error(playerid, "Transaksi penjualan ikan gagal dimulai. Stok tidak berubah.");
        return 1;
    }
    new query[192];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT total_weight FROM fish_player_stock WHERE player_id=%d FOR UPDATE", playerdbid);
    if(!mysql_tquery(g_FishSQL, query, "FishSell_OnStockLocked", "dd", playerid, playerdbid))
        FishSell_Abort(playerid, playerdbid);
    return 1;
}

forward FishSell_OnStockLocked(playerid, playerdbid);
public FishSell_OnStockLocked(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL)) return FishSell_Abort(playerid, playerdbid);
    new weight;
    for(new row = 0; row < cache_num_rows(); row++)
    {
        new rowWeight;
        cache_get_value_name_int(row, "total_weight", rowWeight);
        weight += rowWeight;
    }
    FishSellTransactionWeight = weight;

    new query[192];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT invQuantity FROM inventory WHERE ID=%d AND invItem='Ikan' FOR UPDATE", playerdbid);
    if(!mysql_tquery(g_FishSQL, query, "FishSell_OnInventoryLocked", "dd", playerid, playerdbid))
        FishSell_Abort(playerid, playerdbid);
    return 1;
}

forward FishSell_OnInventoryLocked(playerid, playerdbid);
public FishSell_OnInventoryLocked(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL)) return FishSell_Abort(playerid, playerdbid);
    for(new row = 0; row < cache_num_rows(); row++)
    {
        new quantity;
        cache_get_value_name_int(row, "invQuantity", quantity);
        FishSellTransactionWeight += quantity;
    }
    if(FishSellTransactionWeight < 1 || FishPrice < 1 ||
        FishSellTransactionWeight > (2147483647 / FishPrice))
        return FishSell_Abort(playerid, playerdbid);

    FishSellTransactionPay = FishSellTransactionWeight * FishPrice;
    new query[512];
    mysql_format(g_FishSQL, query, sizeof(query),
        "INSERT INTO fish_transaction_ledger (transaction_type, state, player_id, amount, total_weight, created_at, updated_at) VALUES ('SELL', 'PREPARED', %d, %d, %d, UNIX_TIMESTAMP(), UNIX_TIMESTAMP())",
        playerdbid, FishSellTransactionPay, FishSellTransactionWeight);
    if(!mysql_tquery(g_FishSQL, query, "FishSell_OnLedgerCreated", "dd", playerid, playerdbid))
        FishSell_Abort(playerid, playerdbid);
    return 1;
}

forward FishSell_OnLedgerCreated(playerid, playerdbid);
public FishSell_OnLedgerCreated(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL)) return FishSell_Abort(playerid, playerdbid);
    FishSellTransactionLedgerId = cache_insert_id();
    if(FishSellTransactionLedgerId < 1)
    {
        printf("[FISH SELL] Ledger insert returned invalid ID for player=%d.", playerdbid);
        return FishSell_Abort(playerid, playerdbid);
    }
    new query[192];
    mysql_format(g_FishSQL, query, sizeof(query),
        "DELETE FROM fish_player_stock WHERE player_id=%d", playerdbid);
    if(!mysql_tquery(g_FishSQL, query, "FishSell_OnStockDeleted", "dd", playerid, playerdbid))
        FishSell_Abort(playerid, playerdbid);
    return 1;
}

forward FishSell_OnStockDeleted(playerid, playerdbid);
public FishSell_OnStockDeleted(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL)) return FishSell_Abort(playerid, playerdbid);

    new query[160];
    mysql_format(g_FishSQL, query, sizeof(query),
        "DELETE FROM inventory WHERE ID=%d AND invItem='Ikan'", playerdbid);
    if(!mysql_tquery(g_FishSQL, query, "FishSell_OnInventoryDeleted", "dd", playerid, playerdbid))
        FishSell_Abort(playerid, playerdbid);
    return 1;
}

forward FishSell_OnInventoryDeleted(playerid, playerdbid);
public FishSell_OnInventoryDeleted(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL)) return FishSell_Abort(playerid, playerdbid);
    new query[192];
    mysql_format(g_FishSQL, query, sizeof(query),
        "UPDATE fish_transaction_ledger SET state='PAYOUT_PENDING', updated_at=UNIX_TIMESTAMP() WHERE id=%d AND transaction_type='SELL' AND state='PREPARED'",
        FishSellTransactionLedgerId);
    if(!mysql_tquery(g_FishSQL, query, "FishSell_OnLedgerPending", "dd", playerid, playerdbid))
        FishSell_Abort(playerid, playerdbid);
    return 1;
}

forward FishSell_OnLedgerPending(playerid, playerdbid);
public FishSell_OnLedgerPending(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL) || cache_affected_rows() != 1)
        return FishSell_Abort(playerid, playerdbid);
    if(!mysql_tquery(g_FishSQL, "COMMIT", "FishSell_OnCommitted", "dd", playerid, playerdbid))
        FishSell_Abort(playerid, playerdbid);
    return 1;
}

forward FishSell_OnCommitted(playerid, playerdbid);
public FishSell_OnCommitted(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL))
    {
        print("[FISH SELL] COMMIT status uncertain; checking ledger with a separate locking read.");
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
            Error(playerid, "Status transaksi sedang diverifikasi. Jangan ulangi penjualan.");
        FishSell_CheckCommitLedger(playerid, playerdbid);
        return 1;
    }
    return FishSell_ApplyPayout(playerid, playerdbid);
}

stock FishSell_CheckCommitLedger(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid) || FishSellRecoveryCheckBusy ||
        FishSellTransactionLedgerId < 1) return 0;
    FishSellRecoveryCheckBusy = true;
    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT id, state FROM fish_transaction_ledger WHERE id=%d AND transaction_type='SELL' FOR UPDATE",
        FishSellTransactionLedgerId);
    if(!mysql_tquery(g_SQL, query, "FishSell_OnCommitLedgerChecked", "dd", playerid, playerdbid))
    {
        FishSellRecoveryCheckBusy = false;
        print("[FISH SELL] Could not enqueue locking ledger read; transaction remains quarantined.");
        return 0;
    }
    return 1;
}

forward FishSell_OnCommitLedgerChecked(playerid, playerdbid);
public FishSell_OnCommitLedgerChecked(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid)) return 1;
    FishSellRecoveryCheckBusy = false;
    if(mysql_errno(g_SQL))
    {
        printf("[FISH SELL] Locking ledger read failed for transaction=%d; keep lock.",
            FishSellTransactionLedgerId);
        return 1;
    }
    if(!cache_num_rows())
    {
        printf("[FISH SELL] Ledger=%d absent after locking read; original transaction rolled back.",
            FishSellTransactionLedgerId);
        FishSell_Release(playerid, playerdbid);
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
            Error(playerid, "Penjualan ikan dibatalkan oleh database. Stok tetap aman dan saldo tidak berubah.");
        return 1;
    }
    new ledgerState[24];
    cache_get_value_name(0, "state", ledgerState, sizeof(ledgerState));
    if(strcmp(ledgerState, "PAYOUT_PENDING", true))
    {
        printf("[FISH SELL] Ledger=%d has unexpected committed state=%s; keep lock for manual review.",
            FishSellTransactionLedgerId, ledgerState);
        return 1;
    }
    return FishSell_ApplyPayout(playerid, playerdbid);
}

stock FishSell_ApplyPayout(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid) || FishSellTransactionLedgerId < 1) return 0;
    new query[320];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE players SET money=money+%d, fish=0, fish_sell_txn=%d WHERE reg_id=%d AND fish_sell_txn<%d AND money<=%d",
        FishSellTransactionPay, FishSellTransactionLedgerId, playerdbid,
        FishSellTransactionLedgerId, 2147483647 - FishSellTransactionPay);
    if(!mysql_tquery(g_SQL, query, "FishSell_OnPayoutUpdated", "dd", playerid, playerdbid))
    {
        print("[FISH SELL] Could not enqueue idempotent payout; transaction remains locked.");
        return 0;
    }
    return 1;
}

forward FishSell_OnPayoutUpdated(playerid, playerdbid);
public FishSell_OnPayoutUpdated(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_SQL))
    {
        printf("[FISH SELL] Payout query failed; ledger=%d remains pending for recovery.",
            FishSellTransactionLedgerId);
        return 1;
    }
    if(cache_affected_rows() == 1)
        return FishSell_MarkPaid(playerid, playerdbid);
    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT fish_sell_txn FROM players WHERE reg_id=%d", playerdbid);
    if(!mysql_tquery(g_SQL, query, "FishSell_OnPayoutMarkerChecked", "dd", playerid, playerdbid))
        print("[FISH SELL] Could not verify payout marker; transaction remains locked.");
    return 1;
}

forward FishSell_OnPayoutMarkerChecked(playerid, playerdbid);
public FishSell_OnPayoutMarkerChecked(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_SQL) || !cache_num_rows())
    {
        print("[FISH SELL] Payout marker lookup failed; transaction remains locked.");
        return 1;
    }
    new marker;
    cache_get_value_name_int(0, "fish_sell_txn", marker);
    if(marker < FishSellTransactionLedgerId)
    {
        printf("[FISH SELL] Payout not applied: ledger=%d player=%d marker=%d.",
            FishSellTransactionLedgerId, playerdbid, marker);
        return 1;
    }
    return FishSell_MarkPaid(playerid, playerdbid);
}

stock FishSell_MarkPaid(playerid, playerdbid)
{
    new query[192];
    mysql_format(g_FishSQL, query, sizeof(query),
        "UPDATE fish_transaction_ledger SET state='PAID', updated_at=UNIX_TIMESTAMP(), reconciled_at=UNIX_TIMESTAMP() WHERE id=%d AND transaction_type='SELL' AND state='PAYOUT_PENDING'",
        FishSellTransactionLedgerId);
    if(!mysql_tquery(g_FishSQL, query, "FishSell_OnLedgerPaid", "dd", playerid, playerdbid))
    {
        print("[FISH SELL] Could not enqueue PAID ledger update; transaction remains locked.");
        return 0;
    }
    return 1;
}

forward FishSell_OnLedgerPaid(playerid, playerdbid);
public FishSell_OnLedgerPaid(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL) || cache_affected_rows() != 1)
    {
        printf("[FISH SELL] Could not finalize ledger=%d; keep transaction locked.",
            FishSellTransactionLedgerId);
        return 1;
    }
    new fishKg = FishSellTransactionWeight;
    new pay = FishSellTransactionPay;
    if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
    {
        for(new i = 0; i < sizeof(FishSpeciesName); i++)
        {
            FishPlayerQuantity[playerid][i] = 0;
            FishPlayerWeight[playerid][i] = 0;
        }
        for(new slot = 0; slot < MAX_INVENTORY; slot++)
        {
            if(InventoryData[playerid][slot][invExists] &&
                !strcmp(InventoryData[playerid][slot][invItem], "Ikan", true))
            {
                InventoryData[playerid][slot][invExists] = false;
                InventoryData[playerid][slot][invModel] = 0;
                InventoryData[playerid][slot][invQuantity] = 0;
                strpack(InventoryData[playerid][slot][invItem], "", 32 char);
            }
        }
        pData[playerid][pFish] = 0;
        GivePlayerMoneyEx(playerid, pay);
        SendClientMessageEx(playerid, COLOR_GREEN,
            "Anda menjual %d kg ikan dengan total uang "GREEN_E"%s",
            fishKg, FormatMoney(pay));
    }
    return FishEconomy_Apply(FishSellTransactionLedgerId, fishKg, pay, false);
}

forward FishSell_OnRollback(playerid, playerdbid);
public FishSell_OnRollback(playerid, playerdbid)
{
    if(!FishSell_IsCurrent(playerid, playerdbid)) return 1;
    if(mysql_errno(g_FishSQL))
    {
        print("[FISH SELL] ROLLBACK status uncertain; checking ledger through a separate locking read.");
        FishSell_CheckCommitLedger(playerid, playerdbid);
    }
    else
    {
        FishSell_Release(playerid, playerdbid);
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
            Error(playerid, "Penjualan ikan gagal. Stok dan saldo tidak diubah.");
    }
    return 1;
}

CMD:sellfish(playerid, params[])
{
    if(!FishTransactionRecoveryReady)
        return Error(playerid, "Pemulihan transaksi Fishing belum selesai. Penjualan sementara dinonaktifkan.");
    if(FishStockPendingWrites > 0)
        return Error(playerid, "Tunggu penyimpanan hasil tangkapan selesai sebelum menjual ikan.");
    if(FishCenterTransactionBusy || FishCargoTransactionBusy || FishStorageTransactionBusy || FishSellTransactionBusy)
        return Error(playerid, "Transaksi penyimpanan ikan sedang diproses. Penjualan ditahan sementara.");
    if(FishCenterPlayerBusy[playerid] || FishSellTransactionPlayerBusy[playerid])
        return Error(playerid, "Transaksi Fish Center sedang diproses.");
    if(!FishPlayerStockLoaded[playerid])
        return Error(playerid, "Data ikan sedang dimuat. Coba beberapa saat lagi.");
    if(!IsPlayerInRangeOfPoint(playerid, 3.0, 359.63, -2032.09, 7.83))
        return Error(playerid, "You're not near a food & farmer warehouse.");

    new playerdbid = pData[playerid][pID];
    if(playerdbid < 1) return Error(playerid, "Data karakter tidak valid.");

    FishSellTransactionBusy = true;
    FishSellTransactionPlayer = playerid;
    FishSellTransactionDbId = playerdbid;
    FishSellTransactionWeight = 0;
    FishSellTransactionPay = 0;
    FishSellTransactionPlayerBusy[playerid] = true;

    if(!mysql_tquery(g_FishSQL, "START TRANSACTION", "FishSell_OnStarted", "dd", playerid, playerdbid))
    {
        FishSell_Release(playerid, playerdbid);
        return Error(playerid, "Gagal memulai transaksi penjualan ikan.");
    }
    SendClientMessage(playerid, COLOR_YELLOW, "Penjualan ikan sedang diproses. Tunggu konfirmasi transaksi.");
    return 1;
}

/*CMD:selfish(playerid, params[])
{
	if(IsPlayerInRangeOfPoint(playerid, 3.0, 359.63, -2032.09, 7.83))
	{
		if(Inventory_Count(playerid, "Ikan") < 1)
			return Error(playerid, "You dont have fish.");

		if(Inventory_Count(playerid, "Ikan") > 45) 
			return ShowNotifError(playerid, "Anda sudah membawa Ikan!", 10000);
		
		new mstr[128];
		format(mstr, sizeof(mstr), ""WHITE_E"Masukan jumlah Ikan:\n"WHITE_E"Ikan Price"GREEN_E"%s /item", FormatMoney(FishPrice));
		ShowPlayerDialog(playerid, DIALOG_IKAN_SELL, DIALOG_STYLE_INPUT, "Sell Ikan", mstr, "Sell", "Cancel");
	}
	else return ShowNotifError(playerid, "Kamu tidak di penjualan atau pembelian Fish!", 10000);
	return 1;
}*/











// Persistent vehicle fish cargo. Cargo is keyed by the database vehicle ID (cID),
// never by the transient SA-MP vehicle ID.
new FishCargoPendingPlayer = INVALID_PLAYER_ID;
new FishCargoPendingPlayerDbId;
new FishCargoPendingVehicleIndex;
new FishCargoPendingVehicleDbId;
new FishCargoPendingDirection; // 1 = load player stock into vehicle, 2 = unload vehicle into player
new FishCargoPendingWeight;
new FishCargoPendingPlayerWeight;
new FishCargoPendingCapacity;
new FishCargoPendingSpecies[MAX_PLAYERS][32];
new FishCargoPendingSourceQuantity;
new FishCargoPendingTakeQuantity;
new FishCargoPendingTakeWeight;
new FishCargoPendingLedgerId;
new bool:FishCargoRecoveryCheckBusy;
new FishCargoAbortReason[MAX_PLAYERS];
#define FISH_CARGO_ABORT_GENERIC (0)
#define FISH_CARGO_ABORT_CAPACITY (1)
#define FISH_CARGO_ABORT_STOCK (2)
new FishCargoDialogVehicleId[MAX_PLAYERS];
new FishCargoDialogDbId[MAX_PLAYERS];
new FishCargoDialogPlayerDbId[MAX_PLAYERS];
new FishCargoDialogRequestToken[MAX_PLAYERS];
new FishCargoDialogCount[MAX_PLAYERS];
new FishCargoDialogSpecies[MAX_PLAYERS][20][32];
new FishCargoDialogQuantity[MAX_PLAYERS][20];
new FishCargoDialogWeight[MAX_PLAYERS][20];
new FishCargoDialogShownToken[MAX_PLAYERS];

stock FishCargo_ResetDialogState(playerid)
{
    FishCargoDialogRequestToken[playerid]++;
    FishCargoDialogShownToken[playerid] = 0;
    FishCargoDialogCount[playerid] = 0;
    FishCargoDialogVehicleId[playerid] = INVALID_VEHICLE_ID;
    FishCargoDialogDbId[playerid] = 0;
    FishCargoDialogPlayerDbId[playerid] = 0;
    for(new row = 0; row < 20; row++)
    {
        FishCargoDialogSpecies[playerid][row][0] = '\0';
        FishCargoDialogQuantity[playerid][row] = 0;
        FishCargoDialogWeight[playerid][row] = 0;
    }
    return 1;
}

// Exact integer floor(value * multiplier / divisor) without 32-bit product overflow.
// Contract: all inputs are non-negative and multiplier <= divisor.
stock Fish_MulDivFloor(value, multiplier, divisor)
{
    if(value < 0 || multiplier < 0 || divisor < 1 || multiplier > divisor)
        return -1;
    if(value == 0 || multiplier == 0) return 0;

    new quotient, remainder;
    new valueQuotient = value / divisor;
    new valueRemainder = value % divisor;

    for(new bit = 30; bit >= 0; bit--)
    {
        // Double the current quotient/remainder without overflowing remainder.
        quotient *= 2;
        if(remainder >= divisor - remainder)
        {
            remainder -= (divisor - remainder);
            quotient++;
        }
        else remainder += remainder;

        if(multiplier & (1 << bit))
        {
            quotient += valueQuotient;
            if(valueRemainder > 0)
            {
                if(remainder >= divisor - valueRemainder)
                {
                    remainder -= (divisor - valueRemainder);
                    quotient++;
                }
                else remainder += valueRemainder;
            }
        }
    }
    return quotient;
}

stock FishCargo_ValidVehicle()
{
    if(FishCargoPendingVehicleDbId < 1) return 0;
    foreach(new i : PVehicles)
    {
        if(pvData[i][cID] != FishCargoPendingVehicleDbId) continue;
        if(!IsValidVehicle(pvData[i][cVeh])) return 0;
        FishCargoPendingVehicleIndex = i;
        return 1;
    }
    return 0;
}

stock FishCargo_GetPlayerStockWeight(playerid)
{
    new total;
    for(new i = 0; i < 10; i++) total += FishPlayerWeight[playerid][i];
    return total;
}

stock FishCargo_GetCapacity(vehicleid)
{
    if(!IsValidVehicle(vehicleid)) return 0;
    if(IsABoat(vehicleid)) return 5000;
    switch(GetVehicleModel(vehicleid))
    {
        case 543, 478, 422: return 2500; // Sadler, Walton, Bobcat
    }
    return 0;
}

stock FishCargo_ShowBox(playerid)
{
    SetPlayerAttachedObject(playerid, 8, 1550, 5, 0.105, 0.086, 0.22, -80.3, 3.3, 28.7, 0.35, 0.35, 0.35);
    SetPlayerSpecialAction(playerid, SPECIAL_ACTION_CARRY);
    ApplyAnimation(playerid, "CARRY", "crry_prtial", 4.1, 1, 0, 0, 0, 0, 1);
    return 1;
}

stock FishCargo_HideBox(playerid)
{
    RemovePlayerAttachedObject(playerid, 8);
    SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
    ClearAnimations(playerid);
    return 1;
}

stock FishCargo_ContextValid(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid ||
        !IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid)
        return 0;
    if(!FishCargo_ValidVehicle()) return 0;

    new index = FishCargoPendingVehicleIndex;
    new vehicleid = pvData[index][cVeh];
    if(pvData[index][cID] != FishCargoPendingVehicleDbId ||
        !IsValidVehicle(vehicleid))
        return 0;
    // Player distance is validated once in FishCargo_Start before the SQL
    // transaction begins. Do not revalidate it in asynchronous callbacks:
    // the carry animation and network timing can move the player slightly
    // while a valid transaction is already being committed.
    if(!Vehicle_IsOwner(playerid, index) &&
        !(FishCargoPendingDirection == 3 && pData[playerid][pAdmin] >= 5))
        return 0;
    return 1;
}

stock FishCargo_Release(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 0;
    if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
        FishCargo_HideBox(playerid);
    FishCargoTransactionBusy = false;
    FishCargoPendingPlayer = INVALID_PLAYER_ID;
    FishCargoPendingPlayerDbId = 0;
    FishCargoPendingVehicleIndex = -1;
    FishCargoPendingVehicleDbId = 0;
    FishCargoPendingDirection = 0;
    FishCargoPendingWeight = 0;
    FishCargoPendingPlayerWeight = 0;
    FishCargoPendingCapacity = 0;
    FishCargoPendingLedgerId = 0;
    FishCargoRecoveryCheckBusy = false;
    return 1;
}

stock FishCargo_Abort(playerid, playerdbid)
{
    if(!mysql_tquery(g_FishSQL, "ROLLBACK", "FishCargo_OnRollback", "dd", playerid, playerdbid))
    {
        printf("[FISH CARGO] Failed to enqueue ROLLBACK; transaction lock remains held: player=%d vehicle_db_id=%d.",
            playerdbid, FishCargoPendingVehicleDbId);
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
        {
            FishCargo_HideBox(playerid);
            Error(playerid, "Status transaksi cargo belum aman. Transaksi dikunci; hubungi admin.");
        }
    }
    return 1;
}
stock FishCargo_AbortWithReason(playerid, playerdbid, reason)
{
    FishCargoAbortReason[playerid] = reason;
    printf("[FISH CARGO] Abort requested: reason=%d direction=%d player=%d vehicle_db_id=%d pending_weight=%d capacity=%d.",
        reason, FishCargoPendingDirection, playerdbid, FishCargoPendingVehicleDbId,
        FishCargoPendingWeight, FishCargoPendingCapacity);
    return FishCargo_Abort(playerid, playerdbid);
}

stock FishCargo_CheckQuery(playerid, playerdbid, const stage[])
{
    new error = mysql_errno(g_FishSQL);
    if(error != 0)
    {
        printf("[FISH CARGO] SQL error at %s: player=%d vehicle_db_id=%d mysql_errno=%d.",
            stage, playerdbid, FishCargoPendingVehicleDbId, error);
        FishCargoAbortReason[playerid] = FISH_CARGO_ABORT_GENERIC;
        return FishCargo_Abort(playerid, playerdbid);
    }
    return 0;
}

stock FishCargo_QueueStep(playerid, playerdbid, const query[], const callback[], const stage[])
{
    if(!FishCargo_ContextValid(playerid, playerdbid))
    {
        printf("[FISH CARGO] Player/vehicle context changed before %s; transaction will roll back: player=%d vehicle_db_id=%d.",
            stage, playerdbid, FishCargoPendingVehicleDbId);
        FishCargoAbortReason[playerid] = FISH_CARGO_ABORT_STOCK;
        FishCargo_Abort(playerid, playerdbid);
        return 0;
    }
    if(mysql_tquery(g_FishSQL, query, callback, "dd", playerid, playerdbid))
        return 1;
    printf("[FISH CARGO] Failed to enqueue SQL step at %s: player=%d vehicle_db_id=%d callback=%s.",
        stage, playerdbid, FishCargoPendingVehicleDbId, callback);
    FishCargoAbortReason[playerid] = FISH_CARGO_ABORT_GENERIC;
    FishCargo_Abort(playerid, playerdbid);
    return 0;
}

stock FishCargo_Start(playerid, direction)
{
    if(!FishTransactionRecoveryReady)
        return Error(playerid, "Pemulihan transaksi Fishing belum selesai. Cargo sementara dinonaktifkan.");
    if(g_FishSQL == MYSQL_INVALID_HANDLE)
        return Error(playerid, "Koneksi cargo ikan belum tersedia.");
    if(!FishPlayerStockLoaded[playerid])
        return Error(playerid, "Data ikan masih dimuat.");
    if(FishStockPendingWrites > 0)
        return Error(playerid, "Tunggu penyimpanan hasil pancing selesai.");
    if(FishCargoTransactionBusy || FishCenterTransactionBusy || FishStorageTransactionBusy || FishSellTransactionBusy)
        return Error(playerid, "Transaksi ikan sedang diproses.");
    // Cargo is isolated per player/vehicle in the SQL transaction. Another
    // player's active minigame must not block unrelated cargo transfers.
    new index = Vehicle_Nearest(playerid, 8.0);
    if(index < 0 || !IsValidVehicle(pvData[index][cVeh]))
        return Error(playerid, "Kamu harus berada di dekat kendaraan yang valid.");
    new vehicleid = pvData[index][cVeh];
    if(!IsABoat(vehicleid) && !GetTrunkStatus(vehicleid))
        return Error(playerid, "Buka bagasi kendaraan terlebih dahulu dengan /v boot.");
    new Float:startX, Float:startY, Float:startZ;
    GetVehiclePos(vehicleid, startX, startY, startZ);
    if(!IsPlayerInRangeOfPoint(playerid, 8.0, startX, startY, startZ))
        return Error(playerid, "Kamu harus berada maksimal 8 meter dari kendaraan.");
    if(Vehicle_Nearest(playerid) != index)
        return Error(playerid, "Kendaraan berubah saat memulai pemindahan cargo.");
    if(!Vehicle_IsOwner(playerid, index))
        return Error(playerid, "Cargo hanya dapat diakses pemilik kendaraan terdaftar.");
    new capacity = FishCargo_GetCapacity(vehicleid);
    if(capacity < 1)
        return Error(playerid, "Cargo ikan hanya tersedia untuk kapal, Sadler, Walton, dan Bobcat.");
    if(direction == 1)
    {
        if(FishCargo_GetPlayerStockWeight(playerid) < 1)
            return Error(playerid, "Kamu tidak memiliki stok ikan.");
    }

    FishCargoTransactionBusy = true;
    FishCargoPendingPlayer = playerid;
    FishCargoPendingPlayerDbId = pData[playerid][pID];
    FishCargoPendingVehicleIndex = index;
    FishCargoPendingVehicleDbId = pvData[index][cID];
    FishCargoPendingDirection = direction;
    FishCargoAbortReason[playerid] = FISH_CARGO_ABORT_GENERIC;
    FishCargoPendingCapacity = capacity;
    FishCargoPendingWeight = FishCargo_GetPlayerStockWeight(playerid);
    FishCargo_ShowBox(playerid);

    if(!mysql_tquery(g_FishSQL, "START TRANSACTION", "FishCargo_OnStarted", "dd", playerid, pData[playerid][pID]))
    {
        FishCargo_Release(playerid, pData[playerid][pID]);
        return Error(playerid, "Transaksi cargo gagal dimulai.");
    }
    return 1;
}

forward FishCargo_OnStarted(playerid, playerdbid);
public FishCargo_OnStarted(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 1;
    if(FishCargo_CheckQuery(playerid, playerdbid, "OnStarted")) return 1;
    if(!FishCargo_ValidVehicle())
        return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_STOCK);
    new query[320];
    mysql_format(g_FishSQL, query, sizeof(query),
        "INSERT INTO fish_transaction_ledger (transaction_type, state, player_id, entity_id, direction, created_at, updated_at) VALUES ('CARGO', 'PREPARED', %d, %d, %d, UNIX_TIMESTAMP(), UNIX_TIMESTAMP())",
        playerdbid, FishCargoPendingVehicleDbId, FishCargoPendingDirection);
    FishCargo_QueueStep(playerid, playerdbid, query, "FishCargo_OnLedgerCreated", "ledger insert");
    return 1;
}

forward FishCargo_OnLedgerCreated(playerid, playerdbid);
public FishCargo_OnLedgerCreated(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 1;
    if(FishCargo_CheckQuery(playerid, playerdbid, "OnLedgerCreated")) return 1;
    FishCargoPendingLedgerId = cache_insert_id();
    if(FishCargoPendingLedgerId < 1)
        return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_GENERIC);
    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT id FROM vehicle WHERE id=%d FOR UPDATE", FishCargoPendingVehicleDbId);
    FishCargo_QueueStep(playerid, playerdbid, query, "FishCargo_OnVehicleLocked", "vehicle lock");
    return 1;
}

forward FishCargo_OnVehicleLocked(playerid, playerdbid);
public FishCargo_OnVehicleLocked(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 1;
    if(FishCargo_CheckQuery(playerid, playerdbid, "OnVehicleLocked")) return 1;
    if(!FishCargo_ValidVehicle())
        return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_STOCK);
    if(!cache_num_rows())
    {
        printf("[FISH CARGO] Vehicle lock returned no row: player=%d vehicle_db_id=%d.",
            playerdbid, FishCargoPendingVehicleDbId);
        return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_STOCK);
    }
    if(FishCargoPendingDirection == 1)
    {
        // Lock the player's source rows before reading or transferring them.
        // This prevents concurrent stock changes from being copied and deleted inconsistently.
        new query[256];
        mysql_format(g_FishSQL, query, sizeof(query),
            "SELECT species_key, quantity, total_weight FROM fish_player_stock WHERE player_id=%d FOR UPDATE",
            playerdbid);
        FishCargo_QueueStep(playerid, playerdbid, query, "FishCargo_OnLoadStockLock", "load player stock lock");
    }
    else if(FishCargoPendingDirection == 3)
    {
        new query[384];
        mysql_format(g_FishSQL, query, sizeof(query),
            "SELECT quantity, total_weight FROM fish_vehicle_cargo WHERE vehicle_db_id=%d AND species_key='%e' FOR UPDATE",
            FishCargoPendingVehicleDbId, FishCargoPendingSpecies[playerid]);
        FishCargo_QueueStep(playerid, playerdbid, query, "FishCargo_OnSpeciesLocked", "species lock");
    }
    else
    {
        new query[256];
        mysql_format(g_FishSQL, query, sizeof(query),
            "SELECT COALESCE(SUM(total_weight),0) AS cargo_weight FROM fish_vehicle_cargo WHERE vehicle_db_id=%d",
            FishCargoPendingVehicleDbId);
        FishCargo_QueueStep(playerid, playerdbid, query, "FishCargo_OnUnloadWeight", "unload weight");
    }
    return 1;
}

forward FishCargo_OnLoadStockLock(playerid, playerdbid);
public FishCargo_OnLoadStockLock(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 1;
    if(FishCargo_CheckQuery(playerid, playerdbid, "OnLoadPlayerStockLocked")) return 1;

    new stockWeight;
    for(new row = 0; row < cache_num_rows(); row++)
    {
        new rowWeight;
        cache_get_value_name_int(row, "total_weight", rowWeight);
        if(rowWeight > 0) stockWeight += rowWeight;
    }
    if(stockWeight < 1)
        return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_STOCK);

    // Use the locked database value, not the potentially stale local cache.
    FishCargoPendingWeight = stockWeight;

    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT COALESCE(SUM(total_weight),0) AS cargo_weight FROM fish_vehicle_cargo WHERE vehicle_db_id=%d",
        FishCargoPendingVehicleDbId);
    FishCargo_QueueStep(playerid, playerdbid, query, "FishCargo_OnLoadCapacityChecked", "load capacity");
    return 1;
}

forward FishCargo_OnLoadCapacityChecked(playerid, playerdbid);
public FishCargo_OnLoadCapacityChecked(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 1;
    if(FishCargo_CheckQuery(playerid, playerdbid, "OnLoadCapacityChecked")) return 1;
    if(!cache_num_rows())
    {
        printf("[FISH CARGO] Capacity query returned no rows: player=%d vehicle_db_id=%d.",
            playerdbid, FishCargoPendingVehicleDbId);
        return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_STOCK);
    }
    new cargoWeight;
    cache_get_value_name_int(0, "cargo_weight", cargoWeight);
    if(cargoWeight + FishCargoPendingWeight > FishCargoPendingCapacity)
    {
        printf("[FISH CARGO] Capacity rejected: vehicle_db_id=%d existing=%d incoming=%d capacity=%d.",
            FishCargoPendingVehicleDbId, cargoWeight, FishCargoPendingWeight, FishCargoPendingCapacity);
        return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_CAPACITY);
    }
    if(!FishCargo_ValidVehicle())
        return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_STOCK);
    new query[768];
    mysql_format(g_FishSQL, query, sizeof(query),
        "INSERT INTO fish_vehicle_cargo (vehicle_db_id, vehicle_kind, species_key, quantity, total_weight) SELECT %d, '%e', species_key, quantity, total_weight FROM fish_player_stock WHERE player_id=%d ON DUPLICATE KEY UPDATE quantity=fish_vehicle_cargo.quantity+VALUES(quantity), total_weight=fish_vehicle_cargo.total_weight+VALUES(total_weight)",
        FishCargoPendingVehicleDbId,
        IsABoat(pvData[FishCargoPendingVehicleIndex][cVeh]) ? "boat" : (pvData[FishCargoPendingVehicleIndex][cRent] > 0 ? "rental" : "personal"),
        playerdbid);
    FishCargo_QueueStep(playerid, playerdbid, query, "FishCargo_OnTransferWritten", "transfer write");
    return 1;
}

forward FishCargo_OnUnloadWeight(playerid, playerdbid);
public FishCargo_OnUnloadWeight(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 1;
    if(FishCargo_CheckQuery(playerid, playerdbid, "OnUnloadWeight")) return 1;
    if(!cache_num_rows())
        return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_STOCK);
    new cargoWeight;
    cache_get_value_name_int(0, "cargo_weight", cargoWeight);
    if(cargoWeight < 1)
        return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_STOCK);
    FishCargoPendingWeight = cargoWeight;

    // Lock the destination stock before calculating the player's remaining capacity.
    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT total_weight FROM fish_player_stock WHERE player_id=%d FOR UPDATE",
        playerdbid);
    FishCargo_QueueStep(playerid, playerdbid, query, "FishCargo_OnPlayerStockLocked", "unload player stock lock");
    return 1;
}

forward FishCargo_OnSpeciesLocked(playerid, playerdbid);
public FishCargo_OnSpeciesLocked(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 1;
    if(FishCargo_CheckQuery(playerid, playerdbid, "OnSpeciesLocked")) return 1;
    if(!cache_num_rows()) return FishCargo_Abort(playerid, playerdbid);
    new quantity, weight;
    cache_get_value_name_int(0, "quantity", quantity);
    cache_get_value_name_int(0, "total_weight", weight);
    if(quantity < 1 || weight < 1)
        return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_STOCK);
    FishCargoPendingSourceQuantity = quantity;
    FishCargoPendingWeight = weight;

    // The destination player's stock is locked and measured in the next callback.
    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT total_weight FROM fish_player_stock WHERE player_id=%d FOR UPDATE",
        playerdbid);
    FishCargo_QueueStep(playerid, playerdbid, query, "FishCargo_OnPlayerStockLocked", "species take player stock lock");
    return 1;
}

forward FishCargo_OnPlayerStockLocked(playerid, playerdbid);
public FishCargo_OnPlayerStockLocked(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 1;
    if(FishCargo_CheckQuery(playerid, playerdbid, "OnPlayerStockLocked")) return 1;

    new stockWeight;
    for(new row = 0; row < cache_num_rows(); row++)
    {
        new rowWeight;
        cache_get_value_name_int(row, "total_weight", rowWeight);
        if(rowWeight > 0) stockWeight += rowWeight;
    }
    FishCargoPendingPlayerWeight = stockWeight;

    // Legacy generic fish is stored separately and also counts toward the 500 kg limit.
    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT invQuantity FROM inventory WHERE ID=%d AND invItem='Ikan' FOR UPDATE",
        playerdbid);
    FishCargo_QueueStep(playerid, playerdbid, query, "FishCargo_OnInvStockLock", "legacy fish stock lock");
    return 1;
}

forward FishCargo_OnInvStockLock(playerid, playerdbid);
public FishCargo_OnInvStockLock(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 1;
    if(FishCargo_CheckQuery(playerid, playerdbid, "OnPlayerInventoryLocked")) return 1;

    new legacyWeight;
    for(new row = 0; row < cache_num_rows(); row++)
    {
        new rowWeight;
        cache_get_value_name_int(row, "invQuantity", rowWeight);
        if(rowWeight > 0) legacyWeight += rowWeight;
    }
    new playerWeight = FishCargoPendingPlayerWeight + legacyWeight;

    if(FishCargoPendingDirection == 2)
    {
        if(playerWeight + FishCargoPendingWeight > 500)
            return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_CAPACITY);

        new query[512];
        mysql_format(g_FishSQL, query, sizeof(query),
            "INSERT INTO fish_player_stock (player_id, species_key, quantity, total_weight) SELECT %d, species_key, quantity, total_weight FROM fish_vehicle_cargo WHERE vehicle_db_id=%d ON DUPLICATE KEY UPDATE quantity=fish_player_stock.quantity+VALUES(quantity), total_weight=fish_player_stock.total_weight+VALUES(total_weight)",
            playerdbid, FishCargoPendingVehicleDbId);
        FishCargo_QueueStep(playerid, playerdbid, query, "FishCargo_OnTransferWritten", "unload transfer write");
        return 1;
    }

    if(FishCargoPendingDirection == 3)
    {
        new freeWeight = 500 - playerWeight;
        if(freeWeight <= 0)
            return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_CAPACITY);
        if(freeWeight >= FishCargoPendingWeight)
        {
            FishCargoPendingTakeQuantity = FishCargoPendingSourceQuantity;
            FishCargoPendingTakeWeight = FishCargoPendingWeight;
        }
        else
        {
            FishCargoPendingTakeQuantity = Fish_MulDivFloor(
                FishCargoPendingSourceQuantity, freeWeight, FishCargoPendingWeight);
            if(FishCargoPendingTakeQuantity < 0)
                return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_GENERIC);
            if(FishCargoPendingTakeQuantity < 1)
                return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_CAPACITY);
            if(FishCargoPendingTakeQuantity > FishCargoPendingSourceQuantity)
                FishCargoPendingTakeQuantity = FishCargoPendingSourceQuantity;
            FishCargoPendingTakeWeight = Fish_MulDivFloor(
                FishCargoPendingWeight, FishCargoPendingTakeQuantity, FishCargoPendingSourceQuantity);
            if(FishCargoPendingTakeWeight < 0)
                return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_GENERIC);
            if(FishCargoPendingTakeWeight < 1 || FishCargoPendingTakeWeight > freeWeight)
                return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_CAPACITY);
        }

        new query[512];
        mysql_format(g_FishSQL, query, sizeof(query),
            "INSERT INTO fish_player_stock (player_id, species_key, quantity, total_weight) VALUES (%d, '%e', %d, %d) ON DUPLICATE KEY UPDATE quantity=fish_player_stock.quantity+VALUES(quantity), total_weight=fish_player_stock.total_weight+VALUES(total_weight)",
            playerdbid, FishCargoPendingSpecies[playerid], FishCargoPendingTakeQuantity, FishCargoPendingTakeWeight);
        FishCargo_QueueStep(playerid, playerdbid, query, "FishCargo_OnTransferWritten", "species take transfer write");
        return 1;
    }
    return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_GENERIC);
}

forward FishCargo_OnTransferWritten(playerid, playerdbid);
public FishCargo_OnTransferWritten(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 1;
    if(FishCargo_CheckQuery(playerid, playerdbid, "OnTransferWritten")) return 1;
    if(cache_affected_rows() < 1)
    {
        printf("[FISH CARGO] Transfer insert returned zero rows: direction=%d player=%d vehicle=%d playerWeight=%d.",
            FishCargoPendingDirection, playerdbid, FishCargoPendingVehicleDbId, FishCargoPendingWeight);
        return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_STOCK);
    }
    new query[512];
    if(FishCargoPendingDirection == 1)
        mysql_format(g_FishSQL, query, sizeof(query), "DELETE FROM fish_player_stock WHERE player_id=%d", playerdbid);
    else if(FishCargoPendingDirection == 3)
    {
        if(FishCargoPendingTakeQuantity >= FishCargoPendingSourceQuantity ||
            FishCargoPendingTakeWeight >= FishCargoPendingWeight)
            mysql_format(g_FishSQL, query, sizeof(query),
                "DELETE FROM fish_vehicle_cargo WHERE vehicle_db_id=%d AND species_key='%e'",
                FishCargoPendingVehicleDbId, FishCargoPendingSpecies[playerid]);
        else
            mysql_format(g_FishSQL, query, sizeof(query),
                "UPDATE fish_vehicle_cargo SET quantity=quantity-%d, total_weight=total_weight-%d WHERE vehicle_db_id=%d AND species_key='%e' AND quantity>=%d AND total_weight>=%d",
                FishCargoPendingTakeQuantity, FishCargoPendingTakeWeight,
                FishCargoPendingVehicleDbId, FishCargoPendingSpecies[playerid],
                FishCargoPendingTakeQuantity, FishCargoPendingTakeWeight);
    }
    else
        mysql_format(g_FishSQL, query, sizeof(query), "DELETE FROM fish_vehicle_cargo WHERE vehicle_db_id=%d", FishCargoPendingVehicleDbId);
    FishCargo_QueueStep(playerid, playerdbid, query, "FishCargo_OnSourceRemoved", "source removal");
    return 1;
}

forward FishCargo_OnSourceRemoved(playerid, playerdbid);
public FishCargo_OnSourceRemoved(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 1;
    if(FishCargo_CheckQuery(playerid, playerdbid, "OnSourceRemoved")) return 1;
    if(cache_affected_rows() < 1)
    {
        printf("[FISH CARGO] Source removal affected zero rows: direction=%d player=%d vehicle_db_id=%d.",
            FishCargoPendingDirection, playerdbid, FishCargoPendingVehicleDbId);
        return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_STOCK);
    }
    if(FishCargoPendingDirection == 3)
    {
        new query[256];
        mysql_format(g_FishSQL, query, sizeof(query),
            "DELETE FROM fish_vehicle_cargo WHERE vehicle_db_id=%d AND species_key='%e' AND quantity<=0",
            FishCargoPendingVehicleDbId, FishCargoPendingSpecies[playerid]);
        FishCargo_QueueStep(playerid, playerdbid, query, "FishCargo_OnSpeciesCleaned", "species cleanup");
        return 1;
    }
    return FishCargo_Commit(playerid, playerdbid);
}

forward FishCargo_OnSpeciesCleaned(playerid, playerdbid);
public FishCargo_OnSpeciesCleaned(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 1;
    if(FishCargo_CheckQuery(playerid, playerdbid, "OnSpeciesCleaned")) return 1;
    return FishCargo_Commit(playerid, playerdbid);
}

stock FishCargo_Commit(playerid, playerdbid)
{
    if(FishCargoPendingLedgerId < 1)
        return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_GENERIC);
    new query[192];
    mysql_format(g_FishSQL, query, sizeof(query),
        "UPDATE fish_transaction_ledger SET state='COMMITTED', updated_at=UNIX_TIMESTAMP() WHERE id=%d AND transaction_type='CARGO' AND state='PREPARED'",
        FishCargoPendingLedgerId);
    FishCargo_QueueStep(playerid, playerdbid, query, "FishCargo_OnLedgerCommitted", "ledger commit marker");
    return 1;
}

forward FishCargo_OnLedgerCommitted(playerid, playerdbid);
public FishCargo_OnLedgerCommitted(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 1;
    if(FishCargo_CheckQuery(playerid, playerdbid, "OnLedgerCommitted")) return 1;
    if(cache_affected_rows() != 1)
        return FishCargo_AbortWithReason(playerid, playerdbid, FISH_CARGO_ABORT_GENERIC);
    FishCargo_QueueStep(playerid, playerdbid, "COMMIT", "FishCargo_OnCommitted", "commit");
    return 1;
}

forward FishCargo_OnCommitted(playerid, playerdbid);
public FishCargo_OnCommitted(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 1;
    if(mysql_errno(g_FishSQL) != 0)
    {
        printf("[FISH CARGO] COMMIT status uncertain; checking ledger=%d.", FishCargoPendingLedgerId);
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
        {
            FishCargo_HideBox(playerid);
            Error(playerid, "Status commit cargo sedang diverifikasi. Jangan ulangi transaksi.");
        }
        FishCargo_CheckCommitLedger(playerid, playerdbid);
        return 1;
    }
    return FishCargo_CompleteCommitted(playerid, playerdbid);
}

stock FishCargo_CompleteCommitted(playerid, playerdbid)
{
    new direction = FishCargoPendingDirection;
    new weight = FishCargoPendingWeight;
    new takeQuantity = FishCargoPendingTakeQuantity;
    new takeWeight = FishCargoPendingTakeWeight;
    new species[32];
    format(species, sizeof(species), "%s", FishCargoPendingSpecies[playerid]);
    if(!FishCargo_Release(playerid, playerdbid)) return 1;
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid) return 1;
    Fish_LoadPlayerStock(playerid);
    if(direction == 1)
        SendClientMessageEx(playerid, COLOR_GREEN, "Berhasil memindahkan %d kg ikan ke cargo kendaraan.", weight);
    else if(direction == 3)
        SendClientMessageEx(playerid, COLOR_GREEN, "Berhasil mengambil %s sebanyak %d ekor (%d kg) dari Vehicle Storage.", species, takeQuantity, takeWeight);
    else
        SendClientMessageEx(playerid, COLOR_GREEN, "Berhasil mengambil %d kg ikan dari cargo kendaraan.", weight);
    return 1;
}

stock FishCargo_CheckCommitLedger(playerid, playerdbid)
{
    if(FishCargoPendingLedgerId < 1 || FishCargoRecoveryCheckBusy) return 0;
    FishCargoRecoveryCheckBusy = true;
    new query[192];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT id, state FROM fish_transaction_ledger WHERE id=%d AND transaction_type='CARGO' FOR UPDATE",
        FishCargoPendingLedgerId);
    if(!mysql_tquery(g_SQL, query, "FishCargo_OnLedgerReconciled", "dd", playerid, playerdbid))
    {
        FishCargoRecoveryCheckBusy = false;
        print("[FISH CARGO] Could not enqueue locking ledger read; transaction remains quarantined.");
        return 0;
    }
    return 1;
}

forward FishCargo_OnLedgerReconciled(playerid, playerdbid);
public FishCargo_OnLedgerReconciled(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid) return 1;
    FishCargoRecoveryCheckBusy = false;
    if(mysql_errno(g_SQL))
    {
        print("[FISH CARGO] Locking ledger read failed; transaction remains quarantined.");
        return 1;
    }
    if(!cache_num_rows())
    {
        printf("[FISH CARGO] Ledger=%d absent after locking read; transaction rolled back.",
            FishCargoPendingLedgerId);
        FishCargo_Release(playerid, playerdbid);
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
            Error(playerid, "Pemindahan cargo dibatalkan database. Stok tidak berubah.");
        return 1;
    }
    new ledgerState[24];
    cache_get_value_name(0, "state", ledgerState, sizeof(ledgerState));
    if(strcmp(ledgerState, "COMMITTED", true))
    {
        printf("[FISH CARGO] Ledger=%d unexpected state=%s; keep transaction locked.",
            FishCargoPendingLedgerId, ledgerState);
        return 1;
    }
    return FishCargo_CompleteCommitted(playerid, playerdbid);
}

forward FishCargo_OnRollback(playerid, playerdbid);
public FishCargo_OnRollback(playerid, playerdbid)
{
    if(FishCargoPendingPlayer != playerid || FishCargoPendingPlayerDbId != playerdbid)
        return 1;

    new error = mysql_errno(g_FishSQL);
    if(error != 0)
    {
        printf("[FISH CARGO] ROLLBACK status uncertain; checking ledger=%d.",
            FishCargoPendingLedgerId);
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
        {
            FishCargo_HideBox(playerid);
            Error(playerid, "Status rollback cargo sedang diverifikasi. Transaksi tetap dikunci.");
        }
        FishCargo_CheckCommitLedger(playerid, playerdbid);
        return 1;
    }

    if(!FishCargo_Release(playerid, playerdbid)) return 1;
    if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
    {
        new reason = FishCargoAbortReason[playerid];
        FishCargoAbortReason[playerid] = FISH_CARGO_ABORT_GENERIC;
        if(reason == FISH_CARGO_ABORT_CAPACITY)
            return Error(playerid, "Kapasitas cargo kendaraan tidak cukup. Kurangi isi cargo terlebih dahulu.");
        if(reason == FISH_CARGO_ABORT_STOCK)
            return Error(playerid, "Stok ikan tidak ditemukan di database. Coba muat ulang stok lalu ulangi.");
        return Error(playerid, "Pemindahan cargo gagal pada validasi transaksi. Periksa log [FISH CARGO] untuk tahap SQL/kendaraan yang membatalkan proses.");
    }
    return 1;
}

CMD:loadfish(playerid, params[])
{
    if(!isnull(params)) return Usage(playerid, "/loadfish");
    return FishCargo_Start(playerid, 1);
}

stock FishCargo_ShowUnloadList(playerid, vehicleid)
{
    if(g_FishSQL == MYSQL_INVALID_HANDLE) return Error(playerid, "Koneksi cargo ikan belum tersedia.");
    if(pData[playerid][pID] < 1) return Error(playerid, "Data karakter tidak valid.");
    if(FishCargoTransactionBusy || FishCenterTransactionBusy || FishStorageTransactionBusy || FishSellTransactionBusy)
        return Error(playerid, "Transaksi ikan sedang diproses.");
    new index = -1;
    if(vehicleid == INVALID_VEHICLE_ID)
    {
        index = Vehicle_Nearest(playerid);
        if(index < 0) return Error(playerid, "Kamu harus berada di dekat kendaraan yang valid.");
        vehicleid = pvData[index][cVeh];
    }
    else
    {
        foreach(new i : PVehicles)
        {
            if(pvData[i][cVeh] == vehicleid) { index = i; break; }
        }
    }
    if(index < 0 || !IsValidVehicle(vehicleid) || FishCargo_GetCapacity(vehicleid) < 1)
        return Error(playerid, "Kendaraan tidak valid atau tidak mendukung fish cargo.");
    if(!GetTrunkStatus(vehicleid)) return Error(playerid, "Buka bagasi kendaraan terlebih dahulu dengan /v boot.");
    if(!Vehicle_IsOwner(playerid, index) && pData[playerid][pAdmin] < 5)
        return PermissionError(playerid);
    new Float:vx, Float:vy, Float:vz;
    GetVehiclePos(vehicleid, vx, vy, vz);
    if(!IsPlayerInRangeOfPoint(playerid, 5.0, vx, vy, vz))
        return Error(playerid, "Kamu harus berada di dekat kendaraan.");
    FishCargoDialogRequestToken[playerid]++;
    FishCargoDialogShownToken[playerid] = 0;
    FishCargoDialogCount[playerid] = 0;
    for(new row = 0; row < 20; row++)
    {
        FishCargoDialogSpecies[playerid][row][0] = '\0';
        FishCargoDialogQuantity[playerid][row] = 0;
        FishCargoDialogWeight[playerid][row] = 0;
    }
    FishCargoDialogVehicleId[playerid] = vehicleid;
    FishCargoDialogDbId[playerid] = pvData[index][cID];
    FishCargoDialogPlayerDbId[playerid] = pData[playerid][pID];
    new query[256];
    mysql_format(g_FishSQL, query, sizeof(query),
        "SELECT species_key, quantity, total_weight FROM fish_vehicle_cargo WHERE vehicle_db_id=%d ORDER BY species_key ASC LIMIT 20",
        FishCargoDialogDbId[playerid]);
    if(!mysql_tquery(g_FishSQL, query, "FishCargo_OnUnloadList", "dddd",
        playerid, FishCargoDialogDbId[playerid], FishCargoDialogPlayerDbId[playerid],
        FishCargoDialogRequestToken[playerid]))
    {
        FishCargo_ResetDialogState(playerid);
        return Error(playerid, "Gagal memuat daftar cargo kendaraan.");
    }
    return 1;
}

forward FishCargo_OnUnloadList(playerid, vehicle_db_id, playerdbid, request_token);
public FishCargo_OnUnloadList(playerid, vehicle_db_id, playerdbid, request_token)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid ||
        FishCargoDialogDbId[playerid] != vehicle_db_id ||
        FishCargoDialogPlayerDbId[playerid] != playerdbid ||
        FishCargoDialogRequestToken[playerid] != request_token) return 1;
    if(mysql_errno(g_FishSQL) != 0)
    {
        printf("[FISH CARGO] Unload list query failed: player=%d vehicle_db_id=%d mysql_errno=%d.",
            playerdbid, vehicle_db_id, mysql_errno(g_FishSQL));
        FishCargo_ResetDialogState(playerid);
        return Error(playerid, "Gagal membaca daftar cargo kendaraan.");
    }

    new vehicleid = FishCargoDialogVehicleId[playerid], vehicleIndex = -1;
    foreach(new i : PVehicles)
    {
        if(pvData[i][cID] == vehicle_db_id && pvData[i][cVeh] == vehicleid)
        {
            vehicleIndex = i;
            break;
        }
    }
    if(vehicleIndex < 0 || !IsValidVehicle(vehicleid) || !GetTrunkStatus(vehicleid))
    {
        FishCargo_ResetDialogState(playerid);
        return Error(playerid, "Kendaraan atau bagasi berubah saat daftar dimuat. Buka ulang /unloadfish.");
    }
    if(!Vehicle_IsOwner(playerid, vehicleIndex) && pData[playerid][pAdmin] < 5)
    {
        FishCargo_ResetDialogState(playerid);
        return PermissionError(playerid);
    }
    new Float:vx, Float:vy, Float:vz;
    GetVehiclePos(vehicleid, vx, vy, vz);
    if(!IsPlayerInRangeOfPoint(playerid, 5.0, vx, vy, vz))
    {
        FishCargo_ResetDialogState(playerid);
        return Error(playerid, "Kamu sudah terlalu jauh dari kendaraan.");
    }

    new rows = cache_num_rows(), text[1200], line[128];
    if(!rows)
    {
        FishCargo_ResetDialogState(playerid);
        return Error(playerid, "Cargo ikan kendaraan kosong.");
    }
    if(rows > 20) rows = 20;
    FishCargoDialogCount[playerid] = rows;
    strcat(text, "Jenis ikan\tJumlah\tBerat\n");
    for(new row = 0; row < rows; row++)
    {
        cache_get_value_name(row, "species_key", FishCargoDialogSpecies[playerid][row]);
        cache_get_value_name_int(row, "quantity", FishCargoDialogQuantity[playerid][row]);
        cache_get_value_name_int(row, "total_weight", FishCargoDialogWeight[playerid][row]);
        format(line, sizeof(line), "%s\t%d ekor\t%d kg\n",
            FishCargoDialogSpecies[playerid][row], FishCargoDialogQuantity[playerid][row],
            FishCargoDialogWeight[playerid][row]);
        strcat(text, line);
    }
    FishCargoDialogShownToken[playerid] = request_token;
    ShowPlayerDialog(playerid, 0x7F37, DIALOG_STYLE_TABLIST_HEADERS,
        "Vehicle Storage - Ambil Ikan", text, "Ambil", "Tutup");
    return 1;
}

stock FishCargo_StartSpecies(playerid, species[])
{
    FishCargoDialogRequestToken[playerid]++;
    FishCargoDialogShownToken[playerid] = 0;
    if(g_FishSQL == MYSQL_INVALID_HANDLE || !FishPlayerStockLoaded[playerid])
        return Error(playerid, "Data atau koneksi ikan belum siap.");
    if(FishCargoDialogPlayerDbId[playerid] < 1 ||
        FishCargoDialogPlayerDbId[playerid] != pData[playerid][pID])
        return Error(playerid, "Sesi daftar cargo sudah tidak berlaku. Buka ulang /unloadfish.");
    if(FishStockPendingWrites > 0 || FishCargoTransactionBusy || FishCenterTransactionBusy || FishStorageTransactionBusy || FishSellTransactionBusy)
        return Error(playerid, "Transaksi ikan sedang diproses.");
    for(new activePlayer = 0; activePlayer < MAX_PLAYERS; activePlayer++)
    {
        if(IsPlayerConnected(activePlayer) && pData[activePlayer][pInFish])
            return Error(playerid, "Tunggu semua proses memancing selesai sebelum mengambil cargo.");
    }
    new vehicleid = FishCargoDialogVehicleId[playerid];
    new index = -1;
    foreach(new i : PVehicles)
    {
        if(pvData[i][cVeh] == vehicleid && pvData[i][cID] == FishCargoDialogDbId[playerid])
        {
            index = i;
            break;
        }
    }
    if(index < 0 || !IsValidVehicle(vehicleid) || !GetTrunkStatus(vehicleid))
        return Error(playerid, "Kendaraan atau bagasi sudah tidak tersedia.");
    new Float:vx, Float:vy, Float:vz;
    GetVehiclePos(vehicleid, vx, vy, vz);
    if(!IsPlayerInRangeOfPoint(playerid, 5.0, vx, vy, vz))
        return Error(playerid, "Kamu harus berada di dekat kendaraan.");
    if(!Vehicle_IsOwner(playerid, index) && pData[playerid][pAdmin] < 5)
        return PermissionError(playerid);
    FishCargoTransactionBusy = true;
    FishCargoPendingPlayer = playerid;
    FishCargoPendingPlayerDbId = pData[playerid][pID];
    FishCargoPendingVehicleIndex = index;
    FishCargoPendingVehicleDbId = pvData[index][cID];
    FishCargoPendingDirection = 3;
    FishCargoAbortReason[playerid] = FISH_CARGO_ABORT_GENERIC;
    FishCargoPendingCapacity = FishCargo_GetCapacity(vehicleid);
    format(FishCargoPendingSpecies[playerid], 32, "%s", species);
    FishCargo_ShowBox(playerid);
    if(!mysql_tquery(g_FishSQL, "START TRANSACTION", "FishCargo_OnStarted", "dd", playerid, pData[playerid][pID]))
    {
        FishCargo_Release(playerid, pData[playerid][pID]);
        return Error(playerid, "Transaksi cargo gagal dimulai.");
    }
    return 1;
}

CMD:unloadfish(playerid, params[])
{
    if(!isnull(params)) return Usage(playerid, "/unloadfish");
    return FishCargo_ShowUnloadList(playerid, INVALID_VEHICLE_ID);
}


// Read-only inspection of the complete vehicle trunk, including legacy items and fishing cargo.
new FishCargoInspectDbId[MAX_PLAYERS];
new FishCargoInspectPlayerDbId[MAX_PLAYERS];

CMD:avstorage(playerid, params[])
{
    new vehicleid;
    if(sscanf(params, "d", vehicleid))
        return Usage(playerid, "/avstorage [vehicleid]");
    if(pData[playerid][pAdmin] < 2)
        return PermissionError(playerid);
    if(pData[playerid][pID] < 1)
        return Error(playerid, "Data karakter tidak valid.");
    if(!IsValidVehicle(vehicleid))
        return Error(playerid, "Vehicle ID tidak valid.");

    new index = -1;
    foreach(new i : PVehicles)
    {
        if(pvData[i][cVeh] == vehicleid)
        {
            index = i;
            break;
        }
    }
    if(index == -1) return Error(playerid, "Data kendaraan tidak ditemukan.");
    // Admin inspection is read-only and may target any loaded player vehicle.
    FishCargoInspectDbId[playerid] = pvData[index][cID];
    FishCargoInspectPlayerDbId[playerid] = pData[playerid][pID];
    new query[3000];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT 'item' AS cargo_type, itemName AS cargo_name, itemQuantity AS quantity, 0 AS total_weight, 0 AS component, 0 AS material, 0 AS money, 0 AS seed, 0 AS marijuana, 0 AS gasoil, 0 AS Weapon1, 0 AS Ammo1, 0 AS Weapon2, 0 AS Ammo2, 0 AS Weapon3, 0 AS Ammo3, 0 AS Weapon4, 0 AS Ammo4, 0 AS Weapon5, 0 AS Ammo5 FROM carstorage WHERE itemVehicle=%d UNION ALL SELECT 'fish', species_key, quantity, total_weight, 0 AS component, 0 AS material, 0 AS money, 0 AS seed, 0 AS marijuana, 0 AS gasoil, 0 AS Weapon1, 0 AS Ammo1, 0 AS Weapon2, 0 AS Ammo2, 0 AS Weapon3, 0 AS Ammo3, 0 AS Weapon4, 0 AS Ammo4, 0 AS Weapon5, 0 AS Ammo5 FROM fish_vehicle_cargo WHERE vehicle_db_id=%d UNION ALL SELECT 'junk', junk_key, quantity, 0, 0 AS component, 0 AS material, 0 AS money, 0 AS seed, 0 AS marijuana, 0 AS gasoil, 0 AS Weapon1, 0 AS Ammo1, 0 AS Weapon2, 0 AS Ammo2, 0 AS Weapon3, 0 AS Ammo3, 0 AS Weapon4, 0 AS Ammo4, 0 AS Weapon5, 0 AS Ammo5 FROM fish_vehicle_junk WHERE vehicle_db_id=%d UNION ALL SELECT 'vehicle', 'Vehicle Resources', 0, 0, component, material, money, seed, marijuana, gasoil, Weapon1, Ammo1, Weapon2, Ammo2, Weapon3, Ammo3, Weapon4, Ammo4, Weapon5, Ammo5 FROM vehicle WHERE id=%d ORDER BY cargo_type ASC, cargo_name ASC",
        pvData[index][cID], pvData[index][cID], pvData[index][cID], pvData[index][cID]);
    if(!mysql_tquery(g_SQL, query, "FishCargo_OnInspect", "ddd",
        playerid, pvData[index][cID], FishCargoInspectPlayerDbId[playerid]))
        return Error(playerid, "Gagal memuat data Vehicle Storage.");
    return 1;
}

forward FishCargo_OnInspect(playerid, vehicle_db_id, playerdbid);
public FishCargo_OnInspect(playerid, vehicle_db_id, playerdbid)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pID] != playerdbid ||
        pData[playerid][pAdmin] < 2 || FishCargoInspectDbId[playerid] != vehicle_db_id ||
        FishCargoInspectPlayerDbId[playerid] != playerdbid) return 1;
    if(mysql_errno(g_SQL) != 0)
    {
        printf("[FISH STORAGE] Admin inspection failed: player=%d vehicle_db_id=%d mysql_errno=%d.",
            playerdbid, vehicle_db_id, mysql_errno(g_SQL));
        return Error(playerid, "Gagal membaca data Vehicle Storage.");
    }
    new rows = cache_num_rows(), text[3000], line[160];
    new type[16], name[32], quantity, weight, totalWeight;
    new weaponCount, component, material, money, seed, marijuana, gasoil;
    for(new row = 0; row < rows && row < 30; row++)
    {
        cache_get_value_name(row, "cargo_type", type);
        cache_get_value_name(row, "cargo_name", name);
        cache_get_value_name_int(row, "quantity", quantity);
        cache_get_value_name_int(row, "total_weight", weight);
        if(!strcmp(type, "fish", true))
        {
            for(new i = 0; i < sizeof(FishSpeciesKey); i++)
                if(!strcmp(name, FishSpeciesKey[i], true)) { format(name, sizeof(name), "%s", FishSpeciesName[i]); break; }
            totalWeight += weight;
            format(line, sizeof(line), "Fish Storage\t%s - %d ekor (%d kg)\n", name, quantity, weight);
            strcat(text, line);
        }
        else if(!strcmp(type, "junk", true))
        {
            for(new i = 0; i < sizeof(FishJunkKey); i++)
                if(!strcmp(name, FishJunkKey[i], true)) { format(name, sizeof(name), "%s", FishJunkName[i]); break; }
            format(line, sizeof(line), "Fishing Junk\t%s - %d unit\n", name, quantity);
            strcat(text, line);
        }
        else if(!strcmp(type, "vehicle", true))
        {
            cache_get_value_name_int(row, "component", component);
            cache_get_value_name_int(row, "material", material);
            cache_get_value_name_int(row, "money", money);
            cache_get_value_name_int(row, "seed", seed);
            cache_get_value_name_int(row, "marijuana", marijuana);
            cache_get_value_name_int(row, "gasoil", gasoil);
            weaponCount = 0;
            for(new slot = 1; slot <= 5; slot++)
            {
                new weapon, ammo, weaponField[16], ammoField[16];
                format(weaponField, sizeof(weaponField), "Weapon%d", slot);
                format(ammoField, sizeof(ammoField), "Ammo%d", slot);
                cache_get_value_name_int(row, weaponField, weapon);
                cache_get_value_name_int(row, ammoField, ammo);
                if(weapon > 0) weaponCount++;
            }
            format(line, sizeof(line), "Weapon Storage\t%d/5\n", weaponCount); strcat(text, line);
            format(line, sizeof(line), "Money Storage\t$%s\n", FormatMoney(money)); strcat(text, line);
            format(line, sizeof(line), "Component Storage\t%d\n", component); strcat(text, line);
            format(line, sizeof(line), "Material Storage\t%d\n", material); strcat(text, line);
            format(line, sizeof(line), "Seed Storage\t%d\n", seed); strcat(text, line);
            format(line, sizeof(line), "Marijuana Storage\t%d kg\n", marijuana); strcat(text, line);
            if(gasoil > 0) { format(line, sizeof(line), "Gasoil Storage\t%d\n", gasoil); strcat(text, line); }
        }
        else
        {
            format(line, sizeof(line), "Item Storage\t%s - %d unit\n", name, quantity);
            strcat(text, line);
        }
    }
    format(line, sizeof(line), "\nFish Total\t%d kg", totalWeight);
    strcat(text, line);
    ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST,
        "Vehicle Storage - Admin Read Only", text, "Tutup", "");
    return 1;
}
