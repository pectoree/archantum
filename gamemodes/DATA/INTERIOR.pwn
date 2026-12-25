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
    Float:icAngle,
    icName[48]
};

new const InteriorCatalog[][E_INTERIOR_CATALOG] =
{
    {1,1,286.148987,-40.644398,1001.569946,0.0,"Ammu-Nation"},
    {2,1,244.0892,304.8456,999.1484,0.0,"Denise's Place"},
    {3,1,-2042.42,178.59,28.84,0.0,"Doherty Garage"},
    {4,1,2216.5400,-1076.2900,1050.4840,0.0,"Hotel Suite 1"},
    {5,1,223.043991,1289.259888,1082.199951,0.0,"House 1"},
    {6,1,-750.80,491.00,1371.70,0.0,"Liberty City"},
    {7,1,2.384830,33.103397,1199.849976,0.0,"Shamal Cabin"},
    {8,1,963.6078,2108.3970,1011.0300,0.0,"Sindacco Abattoir"},
    {9,1,203.8173,-46.5385,1001.8050,0.0,"Sub Urban"},
    {10,1,2526.46,-1679.09,1014.50,0.0,"Sweet's House"},
    {11,1,617.5380,-1.9900,1000.6829,0.0,"TransFender"},
    {12,1,-1401.13,106.11,1032.27,0.0,"Trials Stadium"},
    {13,1,681.48,-451.15,-26.62,0.0,"Truck Stop"},
    {14,1,1405.3120,-8.2928,1000.9130,0.0,"Warehouse 1"},
    {15,1,452.49,-18.18,1000.18,0.0,"World of Coq"},
    {16,2,0.34,-0.51,999.43,0.0,"Angel Pine Trailer"},
    {17,2,411.6259,-21.4332,1001.8046,0.0,"Barber 2"},
    {18,2,2237.5900,-1080.8699,1049.0234,0.0,"Hotel Suite 2"},
    {19,2,225.756989,1240.000000,1082.149902,0.0,"House 2 A"},
    {20,2,447.470,1398.348,1084.305,0.0,"House 2 B"},
    {21,2,491.740,1400.541,1080.265,0.0,"House 2 C"},
    {22,2,267.2290,304.7100,999.1480,0.0,"Katie's Place"},
    {23,2,616.7820,-74.8151,997.6350,0.0,"Loco Low Co."},
    {24,2,2464.2110,-1697.9520,1013.5080,0.0,"Ryder's Place"},
    {25,3,418.6530,-82.6390,1001.8050,0.0,"Barber 3"},
    {26,3,1494.3350,1305.6510,1093.2890,0.0,"Bike School"},
    {27,3,-2027.9200,-105.1830,1035.1720,0.0,"Driving School"},
    {28,3,292.4459,308.7790,999.1484,0.0,"Helena's Place"},
    {29,3,235.508994,1189.169897,1080.339966,0.0,"House 3"},
    {30,3,238.66,141.05,1002.05,0.0,"LVPD HQ A"},
    {31,3,289.7703,171.7460,1007.1790,0.0,"LVPD HQ B"},
    {32,3,516.8890,-18.4120,1001.5650,0.0,"OG Loc's"},
    {33,3,374.6708,173.8050,1008.3893,0.0,"Planning Department"},
    {34,3,207.3560,-138.0029,1003.3130,0.0,"Pro-Laps"},
    {35,3,1038.2190,6.9905,1001.2840,0.0,"Record Label Hallway"},
    {36,3,-204.4390,-43.6520,1002.2990,0.0,"Tattoo Parlor 3"},
    {37,3,2496.0500,-1693.9260,1014.7420,0.0,"Johnson House"},
    {38,3,615.2851,-124.2390,997.6350,0.0,"Wheel Arch Angels"},
    {39,4,-27.312300,-29.277599,1003.549988,0.0,"24-7 4"},
    {40,4,285.8000,-84.5470,1001.5390,0.0,"Ammu-Nation 4"},
    {41,4,460.0,-88.43,999.62,0.0,"Diner 4"},
    {42,4,-1435.8690,-662.2505,1052.4650,0.0,"Dirt Stadium"},
    {43,4,-262.91,1454.966,1084.367,0.0,"House 4 A"},
    {44,4,221.4296,1142.423,1082.609,0.0,"House 4 B"},
    {45,4,261.1168,1286.519,1080.258,0.0,"House 4 C"},
    {46,4,302.6404,304.8048,999.1484,0.0,"Michelle's Place"},
    {47,5,322.1979,302.4979,999.1484,0.0,"Barbara's Place"},
    {48,5,448.7435,-110.0457,1000.0772,0.0,"Diner 5"},
    {49,5,768.0793,5.8606,1000.7160,0.0,"Ganton Gym"},
    {50,5,2232.8210,-1110.0180,1050.8830,0.0,"Hotel Suite 5"},
    {51,5,22.79996,1404.642,1084.43,0.0,"House 5 A"},
    {52,5,140.5631,1369.051,1083.864,0.0,"House 5 B"},
    {53,5,228.9003,1114.477,1080.992,0.0,"House 5 C"},
    {54,5,1262.1451416016,-785.32977294922,1091.90625,0.0,"Madd Dogg's Crib A"},
    {55,5,1299.14,-794.77,1084.00,0.0,"Madd Dogg's Crib B"},
    {56,5,372.3520,-131.6510,1001.4922,0.0,"Pizza Stack"},
    {57,5,2350.34,-1181.65,1027.00,0.0,"Vagos Gang House"},
    {58,5,221.3310,-6.6169,1002.0078,0.0,"Victim"},
    {59,6,-26.691599,-55.714897,1003.549988,0.0,"24-7 6"},
    {60,6,296.919983,-108.071999,1001.569946,0.0,"Ammu-Nation 6 A"},
    {61,6,316.524994,-167.706985,999.661987,0.0,"Ammu-Nation 6 B"},
    {62,6,774.0870,-47.9830,1000.5860,0.0,"Cobra Martial Arts"},
    {63,6,-69.049,1354.056,1080.211,0.0,"House 6 A"},
    {64,6,234.319,1066.455,1084.208,0.0,"House 6 B"},
    {65,6,246.4510,65.5860,1003.6410,0.0,"LSPD HQ"},
    {66,6,344.5200,304.8210,999.1480,0.0,"Millie's Bedroom"},
    {67,6,2194.2910,-1204.0150,1049.0230,0.0,"Safe House 6 A"},
    {68,6,2308.8710,-1210.7170,1049.0230,0.0,"Safe House 6 B"},
    {69,6,2333.0330,-1073.9600,1049.0230,0.0,"Safe House 6 C"},
    {70,6,441.98,-52.22,998.69,0.0,"Secret Valley"},
    {71,6,-2241.0700,128.5200,1035.4195,0.0,"Zero's RC Shop"},
    {72,7,-1417.8720,-276.4260,1051.1910,0.0,"8-Track Stadium"},
    {73,7,315.3850,-142.2420,999.6010,0.0,"Ammu-Nation 7"},
    {74,7,774.2430,-76.0090,1000.6540,0.0,"Below the Belt Gym"},
    {75,7,225.630997,1022.479980,1084.069946,0.0,"House 7"},
    {76,8,2807.8990,-1172.9210,1025.5700,0.0,"Colonel Fuhrberger"},
    {77,8,-42.490,1407.644,1084.43,0.0,"House 8"},
    {78,8,2365.2383,-1134.2969,1050.875,0.0,"Safe House 8"},
    {79,9,315.48,984.13,1959.11,0.0,"Andromada Cargo Hold"},
    {80,9,365.7158,-9.8873,1001.8516,0.0,"Cluckin' Bell"},
    {81,9,85.32596,1323.585,1083.859,0.0,"House 9 A"},
    {82,9,260.3189,1239.663,1084.258,0.0,"House 9 B"},
    {83,9,2251.85,-1138.16,1050.63,0.0,"Motel Room 9"},
    {84,9,2317.82,-1024.75,1049.21,0.0,"Safe House 9"},
    {85,10,6.091180,-29.271898,1003.549988,0.0,"24-7 10"},
    {86,10,419.6140,2536.6030,10.0000,0.0,"Abandoned AC Tower"},
    {87,10,363.4129,-74.5786,1001.5078,0.0,"Burger Shot"},
    {88,10,21.241,1342.153,1084.375,0.0,"House 10"},
    {89,10,1891.3960,1018.1260,31.8820,0.0,"Janitor Room"},
    {90,10,2262.83,-1137.71,1050.63,0.0,"Motel Room 10"},
    {91,10,-975.5766,1061.1312,1345.6719,0.0,"RC Zero Battlefield"},
    {92,10,2264.5231,-1210.5229,1049.0234,0.0,"Safe House 10"},
    {93,10,246.4410,112.1640,1003.2190,0.0,"SFPD HQ"},
    {94,11,2282.9766,-1140.2861,1050.8984,0.0,"Safe House 11"},
    {95,12,411.6410,-51.8460,1001.8980,0.0,"Barber 12"},
    {96,12,444.6469,508.2390,1001.4194,0.0,"Budget Inn"},
    {97,12,2324.3848,-1148.4805,1050.7101,0.0,"Safe House 12"},
    {98,14,204.1789,-165.8740,1000.5230,0.0,"Didier Sachs"},
    {99,14,-1855.568725,41.263156,1061.143554,0.0,"Airport Baggage"},
    {100,14,-1827.147338,7.207418,1061.143554,0.0,"Airport Front"},
    {101,14,-1464.5360,1557.6900,1052.5310,0.0,"Kickstart Stadium"},
    {102,14,-2015.6600,148.2000,27.6875,0.0,"San Fierro Cutscene"},
    {103,14,255.7190,-41.1370,1002.0230,0.0,"Wardrobe"},
    {104,15,207.5430,-109.0040,1005.1330,0.0,"Binco"},
    {105,15,-1394.20,987.62,1023.96,0.0,"Blood Bowl Stadium"},
    {106,15,-285.711,1470.697,1084.375,0.0,"House 15 A"},
    {107,15,295.467,1474.697,1080.258,0.0,"House 15 B"},
    {108,15,327.808,1479.74,1084.438,0.0,"House 15 C"},
    {109,15,375.572,1417.439,1081.328,0.0,"House 15 D"},
    {110,15,384.644,1471.479,1080.195,0.0,"House 15 E"},
    {111,15,2217.6250,-1150.6580,1025.7970,0.0,"Jefferson Motel"},
    {112,16,-25.132599,-139.066986,1003.549988,0.0,"24-7 16"},
    {113,16,-1400.00,1250.00,1040.00,0.0,"Sumo Ring Stadium"},
    {114,16,-203.0764,-24.1658,1002.2734,0.0,"Tattoo Parlor 16"},
    {115,17,-25.3930,-185.9110,1003.5470,0.0,"24-7 17"},
    {116,17,-942.1320,1849.1420,5.0050,0.0,"Generator Hall"},
    {117,17,-204.44,-8.47,1001.30,0.0,"Tattoo Parlor 17"},
    {118,18,-30.946699,-89.609596,1003.549988,0.0,"24-7 18"},
    {119,18,1726.18,-1641.00,20.23,0.0,"Atrium 1"},
    {120,18,1703.75,-1668.48,19.22,0.0,"Atrium 2"},
    {121,18,1296.6310,0.5920,1001.0230,0.0,"Warehouse 18"},
    {123,0,248.50,123.50,1003.15,0.0,"Custom SAPD HQ"},
    {124,0,910.00,249.00,1289.90,0.0,"Custom SAGS HQ"},
    {125,0,1399.32,-36.07,5008.40,0.0,"Custom SAMD HQ"},
    {126,0,2362.00,-275.00,1305.32,0.0,"Custom SANA HQ"},
    {127,4,1157.00,-1330.50,-35.90,0.0,"Custom SAMD HQ Baru"},
    {128,0,-997.00,1467.00,1340.54,0.0,"Custom Bank"},
    {129,3,1172.00,-1322.50,-44.28,0.0,"Custom Rehabilitation"},
    {130,11,905.50,-1730.00,-55.66,0.0,"Custom Showroom"},
    {131,0,135.00,-25.00,10008.04,0.0,"Custom Family Hideout"},
    {132,0,1132.00,-1740.80,17.20,0.0,"Custom Garkot Hall"},
    {133,0,-1758.75,1076.00,-42.34,0.0,"Custom Apartment A"},
    {134,0,1229.00,1797.00,4008.27,0.0,"Custom Apartment B"},
    {135,0,940.987854,2893.519531,4008.267578,0.0,"Custom Apartment C"},
    {136,0,2317.00,-1773.50,1600.67,0.0,"Custom Pawno Info Ru A"},
    {137,0,2486.50,-2563.50,2501.00,0.0,"Custom Pawno Info Ru B"}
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
    SetPlayerFacingAngle(playerid, InteriorCatalog[catalogindex][icAngle]);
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
    else
    {
        format(line, sizeof(line), "-\tInterior Instance (%d)\tBuka daftar\n", InteriorInstanceCount);
        strcat(list, line, sizeof(list));
        InteriorCatalogDialog[playerid][row++] = -3;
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
    #pragma unused inputtext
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
        if(selected == -3)
            return Interior_ShowInstances(playerid, 0);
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
