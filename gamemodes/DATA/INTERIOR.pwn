// Interior Catalog and Shared Instance System.
// CID is permanent. Do not reorder or reuse existing CIDs.
// Everyone in one instance shares one GTA Interior ID and one Virtual World.

#define MAX_INTERIOR_INSTANCES 256
#define INTERIOR_PAGE_SIZE 32
#define INTERIOR_WORLD_BASE 1500000000
#define DIALOG_INTERIOR_CATALOG   (0x7F60)
#define DIALOG_INTERIOR_CONFIRM   (0x7F61)
#define DIALOG_INTERIOR_INSTANCES (0x7F62)

enum E_INTERIOR_CATALOG
{
    icCID,
    icInterior,
    Float:icX,
    Float:icY,
    Float:icZ,
    icName[48]
};

new const InteriorCatalog[][E_INTERIOR_CATALOG] =
{
    {1,1,286.15,-40.64,1000.57,"Ammu-Nation"},
    {2,1,244.41,305.03,998.23,"Denise's Place"},
    {3,1,-2042.42,178.59,28.84,"Doherty Garage"},
    {4,1,2216.54,-1076.29,1049.52,"Hotel Suite 1"},
    {5,1,223.04,1289.26,1081.20,"House 1"},
    {6,1,-750.80,491.00,1371.70,"Liberty City"},
    {7,1,2.38,33.10,1198.85,"Shamal Cabin"},
    {8,1,964.38,2157.33,1010.02,"Sindacco Abattoir"},
    {9,1,203.78,-48.49,1000.80,"Sub Urban"},
    {10,1,2526.46,-1679.09,1014.50,"Sweet's House"},
    {11,1,617.54,-1.99,999.98,"TransFender"},
    {12,1,-1401.13,106.11,1032.27,"Trials Stadium"},
    {13,1,681.48,-451.15,-26.62,"Truck Stop"},
    {14,1,1412.64,-1.79,999.93,"Warehouse 1"},
    {15,1,452.49,-18.18,1000.18,"World of Coq"},
    {16,2,0.34,-0.51,999.43,"Angel Pine Trailer"},
    {17,2,411.63,-21.43,1000.80,"Barber 2"},
    {18,2,2237.59,-1078.87,1048.07,"Hotel Suite 2"},
    {19,2,225.76,1240.00,1081.15,"House 2 A"},
    {20,2,447.74,1400.44,1083.34,"House 2 B"},
    {21,2,490.81,1401.49,1079.34,"House 2 C"},
    {22,2,271.88,306.63,998.33,"Katie's Place"},
    {23,2,616.78,-74.81,997.01,"Loco Low Co."},
    {24,2,2464.11,-1698.66,1012.51,"Ryder's Place"},
    {25,3,418.65,-82.64,1000.96,"Barber 3"},
    {26,3,1494.43,1305.63,1092.29,"Bike School"},
    {27,3,-2029.72,-118.07,1034.17,"Driving School"},
    {28,3,291.28,310.03,998.15,"Helena's Place"},
    {29,3,235.11,1189.77,1079.34,"House 3"},
    {30,3,238.66,141.05,1002.05,"LVPD HQ A"},
    {31,3,288.75,169.35,1006.18,"LVPD HQ B"},
    {32,3,516.27,-16.61,1000.46,"OG Loc's"},
    {33,3,388.87,173.81,1007.39,"Planning Department"},
    {34,3,207.06,-138.81,1002.52,"Pro-Laps"},
    {35,3,1038.51,-0.66,1000.09,"Record Label Hallway"},
    {36,3,-204.44,-43.65,1001.30,"Tattoo Parlor 3"},
    {37,3,2496.05,-1692.93,1013.75,"Johnson House"},
    {38,3,615.29,-124.24,997.00,"Wheel Arch Angels"},
    {39,4,-27.31,-29.28,1002.55,"24-7 4"},
    {40,4,285.80,-84.55,1000.54,"Ammu-Nation 4"},
    {41,4,460.10,-88.43,998.62,"Diner 4"},
    {42,4,-1320.94,-602.38,1062.63,"Dirt Stadium"},
    {43,4,-262.60,1456.62,1083.45,"House 4 A"},
    {44,4,221.67,1143.39,1081.68,"House 4 B"},
    {45,4,260.98,1286.55,1079.30,"House 4 C"},
    {46,4,302.18,300.72,998.23,"Michelle's Place"},
    {47,5,322.20,302.50,998.23,"Barbara's Place"},
    {48,5,459.35,-110.11,998.72,"Diner 5"},
    {49,5,772.11,-3.90,999.69,"Ganton Gym"},
    {50,5,2233.80,-1113.36,1049.91,"Hotel Suite 5"},
    {51,5,22.78,1404.96,1083.45,"House 5 A"},
    {52,5,140.28,1368.98,1082.97,"House 5 B"},
    {53,5,227.72,1114.39,1080.19,"House 5 C"},
    {54,5,1263.08,-785.31,1090.96,"Madd Dogg's Crib A"},
    {55,5,1299.08,-795.23,1083.03,"Madd Dogg's Crib B"},
    {56,5,372.35,-131.65,1000.45,"Pizza Stack"},
    {57,5,2350.34,-1181.65,1027.00,"Vagos Gang House"},
    {58,5,226.29,-7.43,1001.26,"Victim"},
    {59,6,-26.69,-55.72,1002.55,"24-7 6"},
    {60,6,296.92,-111.07,1000.57,"Ammu-Nation 6 A"},
    {61,6,316.52,-168.71,998.66,"Ammu-Nation 6 B"},
    {62,6,774.21,-48.92,999.69,"Cobra Martial Arts"},
    {63,6,-68.29,1353.47,1079.28,"House 6 A"},
    {64,6,234.05,1064.88,1083.31,"House 6 B"},
    {65,6,246.78,63.90,1002.64,"LSPD HQ"},
    {66,6,344.92,305.03,998.23,"Millie's Bedroom"},
    {67,6,2193.97,-1210.64,1047.80,"Safe House 6 A"},
    {68,6,2308.79,-1210.88,1048.03,"Safe House 6 B"},
    {69,6,2333.11,-1075.10,1048.04,"Safe House 6 C"},
    {70,6,441.98,-52.22,998.69,"Secret Valley"},
    {71,6,-2239.57,130.02,1034.42,"Zero's RC Shop"},
    {72,7,-1266.59,-216.34,1055.58,"8-Track Stadium"},
    {73,7,315.82,-142.43,998.66,"Ammu-Nation 7"},
    {74,7,773.58,-77.10,999.69,"Below the Belt Gym"},
    {75,7,225.63,1022.48,1083.07,"House 7"},
    {76,8,2807.62,-1171.90,1024.58,"Colonel Fuhrberger"},
    {77,8,-42.58,1408.11,1083.45,"House 8"},
    {78,8,2365.30,-1132.92,1049.91,"Safe House 8"},
    {79,9,315.48,984.13,1959.11,"Andromada Cargo Hold"},
    {80,9,365.67,-10.71,1000.87,"Cluckin' Bell"},
    {81,9,83.34,1324.44,1082.89,"House 9 A"},
    {82,9,260.94,1238.51,1083.26,"House 9 B"},
    {83,9,2253.14,-1140.09,1049.65,"Motel Room 9"},
    {84,9,2317.82,-1024.75,1049.21,"Safe House 9"},
    {85,10,6.09,-29.27,1002.55,"24-7 10"},
    {86,10,420.49,2535.59,9.02,"Abandoned AC Tower"},
    {87,10,363.41,-74.58,1000.55,"Burger Shot"},
    {88,10,27.13,1341.15,1083.45,"House 10"},
    {89,10,1891.40,1018.13,31.88,"Janitor Room"},
    {90,10,2261.40,-1135.94,1049.64,"Motel Room 10"},
    {91,10,-975.58,1061.13,1345.67,"RC Zero Battlefield"},
    {92,10,2268.39,-1210.45,1046.57,"Safe House 10"},
    {93,10,246.38,109.25,1002.28,"SFPD HQ"},
    {94,11,2282.91,-1138.29,1049.91,"Safe House 11"},
    {95,12,412.02,-52.65,1000.96,"Barber 12"},
    {96,12,446.62,509.32,1000.42,"Budget Inn"},
    {97,12,2324.42,-1147.54,1049.72,"Safe House 12"},
    {98,14,204.33,-166.69,999.58,"Didier Sachs"},
    {99,14,-1861.68,60.86,1054.20,"Airport Baggage"},
    {100,14,-1863.15,-19.66,1060.15,"Airport Front"},
    {101,14,-1464.54,1557.69,1052.53,"Kickstart Stadium"},
    {102,14,-2015.66,148.20,27.69,"San Fierro Cutscene"},
    {103,14,255.14,-41.53,1001.07,"Wardrobe"},
    {104,15,207.74,-109.02,1004.27,"Binco"},
    {105,15,-1394.20,987.62,1023.96,"Blood Bowl Stadium"},
    {106,15,-285.55,1470.98,1083.45,"House 15 A"},
    {107,15,295.14,1474.47,1079.52,"House 15 B"},
    {108,15,328.49,1480.59,1083.45,"House 15 C"},
    {109,15,375.97,1417.27,1080.41,"House 15 D"},
    {110,15,385.80,1471.77,1079.21,"House 15 E"},
    {111,15,2216.34,-1150.51,1024.80,"Jefferson Motel"},
    {112,16,-25.13,-139.07,1002.55,"24-7 16"},
    {113,16,-1400.00,1250.00,1040.00,"Sumo Ring Stadium"},
    {114,16,-204.44,-26.45,1001.30,"Tattoo Parlor 16"},
    {115,17,-25.88,-185.87,1002.55,"24-7 17"},
    {116,17,-959.87,1952.00,8.04,"Generator Hall"},
    {117,17,-204.44,-8.47,1001.30,"Tattoo Parlor 17"},
    {118,18,-30.95,-89.61,1002.55,"24-7 18"},
    {119,18,1726.18,-1641.01,19.27,"Atrium 1"},
    {120,18,1703.75,-1668.48,19.22,"Atrium 2"},
    {121,18,1302.52,-1.79,999.93,"Warehouse 18"},
    {123,0,266.50,132.50,1003.15,"Custom SAPD HQ"},
    {124,0,910.00,249.00,1289.35,"Custom SAGS HQ"},
    {125,0,1399.32,-36.07,5008.40,"Custom SAMD HQ"},
    {126,0,2362.00,-275.00,1305.00,"Custom SANA HQ"},
    {127,4,1157.00,-1330.50,-35.90,"Custom SAMD HQ Baru"},
    {128,0,-997.00,1467.00,1340.54,"Custom Bank"},
    {129,3,1172.00,-1322.50,-44.28,"Custom Rehabilitation"},
    {130,11,905.50,-1730.00,-55.66,"Custom Showroom"},
    {131,0,135.00,-25.00,10008.04,"Custom Family Hideout"},
    {132,0,1132.00,-1740.80,17.20,"Custom Garkot Hall"},
    {133,0,-1759.00,1068.50,-42.34,"Custom Apartment A"},
    {134,0,1229.00,1797.00,4008.27,"Custom Apartment B"},
    {135,0,945.50,2898.00,4008.27,"Custom Apartment C"},
    {136,0,2317.00,-1773.50,1600.67,"Custom Pawno Info Ru A"},
    {137,0,2486.50,-2563.50,2501.00,"Custom Pawno Info Ru B"}
};

enum E_INTERIOR_INSTANCE
{
    iiID,
    iiCID,
    iiWorld,
    iiCatalogIndex
};

new InteriorInstances[MAX_INTERIOR_INSTANCES][E_INTERIOR_INSTANCE],
    InteriorInstanceCount,
    bool:InteriorInstancesLoaded;

new InteriorCatalogDialog[MAX_PLAYERS][INTERIOR_PAGE_SIZE + 2],
    InteriorCatalogDialogCount[MAX_PLAYERS],
    InteriorCatalogPage[MAX_PLAYERS],
    InteriorInstanceDialog[MAX_PLAYERS][INTERIOR_PAGE_SIZE + 2],
    InteriorInstanceDialogCount[MAX_PLAYERS],
    InteriorInstancePage[MAX_PLAYERS],
    InteriorPendingCID[MAX_PLAYERS];

stock Interior_FindCatalog(cid)
{
    for(new i; i < sizeof(InteriorCatalog); i++)
        if(InteriorCatalog[i][icCID] == cid)
            return i;
    return -1;
}

stock Interior_FindInstance(instanceid)
{
    for(new i; i < InteriorInstanceCount; i++)
        if(InteriorInstances[i][iiID] == instanceid)
            return i;
    return -1;
}

stock Interior_AddInstance(instanceid, cid, world)
{
    if(InteriorInstanceCount >= MAX_INTERIOR_INSTANCES)
        return 0;

    new catalogindex = Interior_FindCatalog(cid);
    if(catalogindex == -1)
        return 0;

    new index = InteriorInstanceCount++;
    InteriorInstances[index][iiID] = instanceid;
    InteriorInstances[index][iiCID] = cid;
    InteriorInstances[index][iiWorld] = world;
    InteriorInstances[index][iiCatalogIndex] = catalogindex;
    return 1;
}

stock Interior_RemoveInstance(index)
{
    if(index < 0 || index >= InteriorInstanceCount)
        return 0;

    new last = InteriorInstanceCount - 1;
    if(index != last)
    {
        InteriorInstances[index][iiID] = InteriorInstances[last][iiID];
        InteriorInstances[index][iiCID] = InteriorInstances[last][iiCID];
        InteriorInstances[index][iiWorld] = InteriorInstances[last][iiWorld];
        InteriorInstances[index][iiCatalogIndex] = InteriorInstances[last][iiCatalogIndex];
    }
    InteriorInstanceCount = last;
    InteriorInstances[last][iiID] = 0;
    InteriorInstances[last][iiCID] = 0;
    InteriorInstances[last][iiWorld] = 0;
    InteriorInstances[last][iiCatalogIndex] = -1;
    return 1;
}

stock Interior_LoadInstances()
{
    InteriorInstancesLoaded = false;
    InteriorInstanceCount = 0;
    mysql_tquery(g_SQL,
        "SELECT id, cid, world FROM interior_instances ORDER BY id ASC",
        "Interior_OnInstancesLoaded");
    return 1;
}

function Interior_OnInstancesLoaded()
{
    new rows = cache_num_rows();
    for(new i; i < rows && InteriorInstanceCount < MAX_INTERIOR_INSTANCES; i++)
    {
        new instanceid, cid, world;
        cache_get_value_name_int(i, "id", instanceid);
        cache_get_value_name_int(i, "cid", cid);
        cache_get_value_name_int(i, "world", world);

        if(Interior_FindCatalog(cid) == -1)
            continue;

        if(world <= 0)
        {
            world = INTERIOR_WORLD_BASE + instanceid;
            new query[160];
            mysql_format(g_SQL, query, sizeof(query),
                "UPDATE interior_instances SET world=%d WHERE id=%d",
                world, instanceid);
            mysql_tquery(g_SQL, query);
        }
        if(!Interior_AddInstance(instanceid, cid, world))
            break;
    }
    InteriorInstancesLoaded = true;
    printf("[INTERIOR] Loaded %d / %d saved instances.", InteriorInstanceCount, rows);
    return 1;
}

stock Interior_Teleport(playerid, catalogindex, world)
{
    if(catalogindex < 0 || catalogindex >= sizeof(InteriorCatalog))
        return 0;

    SetPlayerInterior(playerid, InteriorCatalog[catalogindex][icInterior]);
    SetPlayerVirtualWorld(playerid, world);
    SetPlayerPos(playerid,
        InteriorCatalog[catalogindex][icX],
        InteriorCatalog[catalogindex][icY],
        InteriorCatalog[catalogindex][icZ]);
    ClearAnimations(playerid);
    SetPlayerFacingAngle(playerid, 0.0);
    SetPlayerVelocity(playerid, 0.0, 0.0, 0.0);
    SetCameraBehindPlayer(playerid);
    Streamer_Update(playerid);
    SetTimerEx("Interior_RefreshStream", 500, false, "i", playerid);
    return 1;
}

forward Interior_RefreshStream(playerid);
public Interior_RefreshStream(playerid)
{
    if(IsPlayerConnected(playerid))
        Streamer_Update(playerid);
    return 1;
}

stock Interior_ShowCatalog(playerid, page)
{
    new total = sizeof(InteriorCatalog);
    new pages = (total + INTERIOR_PAGE_SIZE - 1) / INTERIOR_PAGE_SIZE;
    if(page < 0) page = 0;
    if(page >= pages) page = pages - 1;

    new list[4096], line[144], title[64], row;
    format(list, sizeof(list), "CID\tNama Interior\tGTA ID\n");
    if(page > 0)
    {
        strcat(list, "<< Halaman sebelumnya\n", sizeof(list));
        InteriorCatalogDialog[playerid][row++] = -1;
    }

    new start = page * INTERIOR_PAGE_SIZE;
    new end = start + INTERIOR_PAGE_SIZE;
    if(end > total) end = total;

    for(new i = start; i < end; i++)
    {
        format(line, sizeof(line), "%03d\t%s\t%d\n",
            InteriorCatalog[i][icCID],
            InteriorCatalog[i][icName],
            InteriorCatalog[i][icInterior]);
        if(strlen(list) + strlen(line) >= sizeof(list) - 1)
            break;
        strcat(list, line, sizeof(list));
        InteriorCatalogDialog[playerid][row++] = i;
    }

    if(end < total && strlen(list) + 32 < sizeof(list))
    {
        strcat(list, ">> Halaman berikutnya\n", sizeof(list));
        InteriorCatalogDialog[playerid][row++] = -2;
    }

    InteriorCatalogDialogCount[playerid] = row;
    InteriorCatalogPage[playerid] = page;
    format(title, sizeof(title), "Interior Catalog (%d/%d)", page + 1, pages);
    return ShowPlayerDialog(playerid, DIALOG_INTERIOR_CATALOG,
        DIALOG_STYLE_TABLIST_HEADERS, title, list, "Pilih", "Tutup");
}

stock Interior_ShowInstances(playerid, page)
{
    if(!InteriorInstancesLoaded)
        return Error(playerid, "Data interior masih dimuat. Coba lagi sebentar.");
    if(!InteriorInstanceCount)
        return Error(playerid, "Belum ada interior instance. Gunakan /createint [CID].");

    new pages = (InteriorInstanceCount + INTERIOR_PAGE_SIZE - 1) / INTERIOR_PAGE_SIZE;
    if(page < 0) page = 0;
    if(page >= pages) page = pages - 1;

    new list[4096], line[144], title[64], row;
    format(list, sizeof(list), "ID\tNama Interior\tCID\n");
    if(page > 0)
    {
        strcat(list, "<< Halaman sebelumnya\n", sizeof(list));
        InteriorInstanceDialog[playerid][row++] = -1;
    }

    new start = page * INTERIOR_PAGE_SIZE;
    new end = start + INTERIOR_PAGE_SIZE;
    if(end > InteriorInstanceCount) end = InteriorInstanceCount;

    for(new i = start; i < end; i++)
    {
        new catalogindex = InteriorInstances[i][iiCatalogIndex];
        if(catalogindex < 0 || catalogindex >= sizeof(InteriorCatalog))
            continue;

        format(line, sizeof(line), "%d\t%s\t%d\n",
            InteriorInstances[i][iiID],
            InteriorCatalog[catalogindex][icName],
            InteriorInstances[i][iiCID]);
        if(strlen(list) + strlen(line) >= sizeof(list) - 1)
            break;
        strcat(list, line, sizeof(list));
        InteriorInstanceDialog[playerid][row++] = InteriorInstances[i][iiID];
    }

    if(end < InteriorInstanceCount && strlen(list) + 32 < sizeof(list))
    {
        strcat(list, ">> Halaman berikutnya\n", sizeof(list));
        InteriorInstanceDialog[playerid][row++] = -2;
    }

    InteriorInstanceDialogCount[playerid] = row;
    InteriorInstancePage[playerid] = page;
    format(title, sizeof(title), "Interior Instance (%d/%d)", page + 1, pages);
    return ShowPlayerDialog(playerid, DIALOG_INTERIOR_INSTANCES,
        DIALOG_STYLE_TABLIST_HEADERS, title, list, "Masuk", "Tutup");
}

CMD:gotoint(playerid, params[])
{
    if(pData[playerid][pAdmin] < 2)
        return PermissionError(playerid);
    return Interior_ShowCatalog(playerid, 0);
}

CMD:createint(playerid, params[])
{
    if(pData[playerid][pAdmin] < 2)
        return PermissionError(playerid);
    if(!InteriorInstancesLoaded)
        return Error(playerid, "Data interior belum selesai dimuat.");
    if(InteriorInstanceCount >= MAX_INTERIOR_INSTANCES)
        return Error(playerid, "Batas 256 interior instance sudah tercapai.");

    new cid, query[256];
    if(sscanf(params, "d", cid))
        return Usage(playerid, "/createint [CID]");
    if(Interior_FindCatalog(cid) == -1)
        return Error(playerid, "CID tidak ditemukan. Gunakan /gotoint untuk melihat katalog.");

    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO interior_instances (cid, world, created_by) VALUES (%d, 0, '%e')",
        cid, pData[playerid][pAdminname]);
    mysql_tquery(g_SQL, query, "Interior_OnInstanceCreated", "ddd",
        playerid, pData[playerid][pID], cid);
    Info(playerid, "Permintaan pembuatan interior sedang diproses.");
    return 1;
}

function Interior_OnInstanceCreated(playerid, playerdbid, cid)
{
    if(mysql_errno(g_SQL))
    {
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
            Error(playerid, "Gagal menyimpan instance interior ke database.");
        return 1;
    }

    new instanceid = cache_insert_id();
    if(instanceid < 1)
        return 1;

    new world = INTERIOR_WORLD_BASE + instanceid;
    new query[160];
    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE interior_instances SET world=%d WHERE id=%d",
        world, instanceid);
    mysql_tquery(g_SQL, query, "Interior_OnInstanceWorldSaved", "ddddd",
        playerid, playerdbid, cid, instanceid, world);
    return 1;
}

function Interior_OnInstanceWorldSaved(playerid, playerdbid, cid, instanceid, world)
{
    if(mysql_errno(g_SQL))
    {
        printf("[INTERIOR] Failed to assign virtual world for instance %d.", instanceid);
        return 1;
    }

    if(!Interior_AddInstance(instanceid, cid, world))
    {
        new query[128];
        mysql_format(g_SQL, query, sizeof(query),
            "DELETE FROM interior_instances WHERE id=%d", instanceid);
        mysql_tquery(g_SQL, query);
        printf("[INTERIOR] Instance limit reached; removed instance %d.", instanceid);
        return 1;
    }

    if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
    {
        new catalogindex = Interior_FindCatalog(cid);
        if(catalogindex != -1)
        {
            SendClientMessageEx(playerid, COLOR_WHITE,
                "<Server>: Interior instance ID %d berhasil dibuat: %s.",
                instanceid, InteriorCatalog[catalogindex][icName]);
            Interior_Teleport(playerid, catalogindex, world);
        }
    }
    return 1;
}

CMD:deleteint(playerid, params[])
{
    if(pData[playerid][pAdmin] < 2)
        return PermissionError(playerid);
    if(!InteriorInstancesLoaded)
        return Error(playerid, "Data interior belum selesai dimuat.");

    new instanceid, index, query[160];
    if(sscanf(params, "d", instanceid))
        return Usage(playerid, "/deleteint [ID]");

    index = Interior_FindInstance(instanceid);
    if(index == -1)
        return Error(playerid, "ID instance interior tidak ditemukan.");

    new world = InteriorInstances[index][iiWorld];
    new gameinterior = InteriorCatalog[InteriorInstances[index][iiCatalogIndex]][icInterior];
    for(new i; i < MAX_PLAYERS; i++)
    {
        if(IsPlayerConnected(i) &&
            GetPlayerVirtualWorld(i) == world &&
            GetPlayerInterior(i) == gameinterior)
            return Error(playerid, "Interior masih digunakan pemain. Kosongkan instance sebelum menghapus.");
    }

    mysql_format(g_SQL, query, sizeof(query),
        "DELETE FROM interior_instances WHERE id=%d LIMIT 1", instanceid);
    mysql_tquery(g_SQL, query, "Interior_OnInstanceDeleted", "ddd",
        playerid, pData[playerid][pID], instanceid);
    return 1;
}

function Interior_OnInstanceDeleted(playerid, playerdbid, instanceid)
{
    if(mysql_errno(g_SQL) || cache_affected_rows() < 1)
    {
        if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
            Error(playerid, "Instance gagal dihapus atau sudah tidak tersedia.");
        return 1;
    }

    new index = Interior_FindInstance(instanceid);
    if(index != -1)
        Interior_RemoveInstance(index);

    if(IsPlayerConnected(playerid) && pData[playerid][pID] == playerdbid)
        Servers(playerid, "Interior instance ID %d berhasil dihapus.", instanceid);
    return 1;
}

CMD:listint(playerid, params[])
{
    // Public access lets regular players join the exact same instance and Virtual World.
    return Interior_ShowInstances(playerid, 0);
}

stock Interior_HandleDialog(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == DIALOG_INTERIOR_CATALOG)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= InteriorCatalogDialogCount[playerid])
            return 1;

        new selected = InteriorCatalogDialog[playerid][listitem];
        if(selected == -1)
            return Interior_ShowCatalog(playerid, InteriorCatalogPage[playerid] - 1);
        if(selected == -2)
            return Interior_ShowCatalog(playerid, InteriorCatalogPage[playerid] + 1);
        if(selected < 0 || selected >= sizeof(InteriorCatalog))
            return 1;

        InteriorPendingCID[playerid] = InteriorCatalog[selected][icCID];
        new message[256];
        format(message, sizeof(message),
            "Nama: %s\nCID: %d\nGTA Interior ID: %d\n\nTeleport ke lokasi ini?",
            InteriorCatalog[selected][icName],
            InteriorCatalog[selected][icCID],
            InteriorCatalog[selected][icInterior]);
        ShowPlayerDialog(playerid, DIALOG_INTERIOR_CONFIRM,
            DIALOG_STYLE_MSGBOX, "Konfirmasi Interior", message, "Ya", "Tidak");
        return 1;
    }

    if(dialogid == DIALOG_INTERIOR_CONFIRM)
    {
        if(!response)
        {
            InteriorPendingCID[playerid] = 0;
            return 1;
        }

        new cid = InteriorPendingCID[playerid];
        InteriorPendingCID[playerid] = 0;
        new catalogindex = Interior_FindCatalog(cid);
        if(catalogindex == -1)
            return Error(playerid, "Data interior tidak ditemukan.");
        return Interior_Teleport(playerid, catalogindex, 0);
    }

    if(dialogid == DIALOG_INTERIOR_INSTANCES)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= InteriorInstanceDialogCount[playerid])
            return 1;

        new selected = InteriorInstanceDialog[playerid][listitem];
        if(selected == -1)
            return Interior_ShowInstances(playerid, InteriorInstancePage[playerid] - 1);
        if(selected == -2)
            return Interior_ShowInstances(playerid, InteriorInstancePage[playerid] + 1);

        new index = Interior_FindInstance(selected);
        if(index == -1)
            return Error(playerid, "Instance sudah tidak tersedia. Buka kembali /listint.");

        return Interior_Teleport(playerid,
            InteriorInstances[index][iiCatalogIndex],
            InteriorInstances[index][iiWorld]);
    }
    return 0;
}
