

//Rental
#define MAX_RENTAL 500
#define DIALOG_RENTCUSTOM (0x7F39)
#define DIALOG_RENTCUSTOM_ADD (0x7F3A)
new RentalAdminEditId[MAX_PLAYERS];
#define MAX_RENTAL_CUSTOM_MODELS 20
new RentalCustomModelList[MAX_PLAYERS][MAX_RENTAL_CUSTOM_MODELS];
new RentalCustomModelCount[MAX_PLAYERS];

enum E_RENTAL
{
	Float:rExtposX,
	Float:rExtposY,
	Float:rExtposZ,
	Float:rExtposA,
	Float:rVehposX,
	Float:rVehposY,
	Float:rVehposZ,
	Float:rVehposA,
	rPrice,
	//Not Saved
	rPickup,
	Text3D:rLabel,
	rType
};

new rnData[MAX_RENTAL][E_RENTAL],
	Iterator: Rental<MAX_RENTAL>;

#define DIALOG_RENTAL_PRICE_LIST (0x7F3B)
#define DIALOG_RENTAL_PRICE_INPUT (0x7F3C)

#define DIALOG_RENTAL_VEHICLE_LIST (0x7F3D)
#define DIALOG_RENTAL_HOURS (0x7F3E)
#define DIALOG_RENTAL_CONFIRM_HOURLY (0x7F3F)
new RentalBuyId[MAX_PLAYERS];
new RentalBuyModel[MAX_PLAYERS];
new RentalBuyPrice[MAX_PLAYERS];
new RentalBuyHours[MAX_PLAYERS];
new RentalBuyModelList[MAX_PLAYERS][MAX_RENTAL_CUSTOM_MODELS];
new RentalBuyPriceList[MAX_PLAYERS][MAX_RENTAL_CUSTOM_MODELS];
new RentalBuyCount[MAX_PLAYERS];
new RentalPriceEditId[MAX_PLAYERS];
new RentalPriceEditTarget[MAX_PLAYERS];
new RentalPriceModelList[MAX_PLAYERS][MAX_RENTAL_CUSTOM_MODELS + 1];
new RentalPriceModelCount[MAX_PLAYERS];

stock Rental_ShowPriceEditor(playerid, rentalid)
{
    new query[1024];
    switch(rnData[rentalid][rType])
    {
        case 1:
            mysql_format(g_SQL, query, sizeof(query),
                "SELECT model, COALESCE((SELECT hourly_price FROM rental_vehicle_prices p WHERE p.rental_id=%d AND p.model=m.model),0) AS hourly_price FROM (SELECT 509 AS model UNION ALL SELECT 481 UNION ALL SELECT 510) AS m ORDER BY model",
                rentalid);
        case 2:
            mysql_format(g_SQL, query, sizeof(query),
                "SELECT model, COALESCE((SELECT hourly_price FROM rental_vehicle_prices p WHERE p.rental_id=%d AND p.model=m.model),0) AS hourly_price FROM (SELECT 453 AS model UNION ALL SELECT 454 UNION ALL SELECT 484 UNION ALL SELECT 595) AS m ORDER BY model",
                rentalid);
        case 3:
            mysql_format(g_SQL, query, sizeof(query),
                "SELECT rcm.model, COALESCE((SELECT hourly_price FROM rental_vehicle_prices p WHERE p.rental_id=%d AND p.model=rcm.model),0) AS hourly_price FROM rental_custom_models rcm WHERE rcm.rental_id=%d ORDER BY rcm.model LIMIT %d",
                rentalid, rentalid, MAX_RENTAL_CUSTOM_MODELS);
        default: return Error(playerid, "Tipe rental tidak valid.");
    }
    RentalPriceEditId[playerid] = rentalid;
    mysql_tquery(g_SQL, query, "Rental_OnPriceEditorLoaded", "dd", playerid, rentalid);
    return 1;
}

forward Rental_OnPriceEditorLoaded(playerid, rentalid);
public Rental_OnPriceEditorLoaded(playerid, rentalid)
{
    if(!IsPlayerConnected(playerid) || RentalPriceEditId[playerid] != rentalid || !Iter_Contains(Rental, rentalid))
        return 1;

    new rows = cache_num_rows(), model, price, text[1800], line[128];
    RentalPriceModelCount[playerid] = 0;
    if(!rows) return Error(playerid, "Rental ini belum memiliki kendaraan.");
    strcat(text, "Kendaraan\tModel ID\tHarga / jam\n");
    for(new row; row < rows && row < MAX_RENTAL_CUSTOM_MODELS; row++)
    {
        cache_get_value_name_int(row, "model", model);
        cache_get_value_name_int(row, "hourly_price", price);
        RentalPriceModelList[playerid][RentalPriceModelCount[playerid]++] = model;
        if(price <= 0) price = rnData[rentalid][rPrice];
        format(line, sizeof(line), "%s\t%d\t%s\n", GetVehicleModelName(model), model, FormatMoney(price));
        strcat(text, line);
    }
    if(!RentalPriceModelCount[playerid])
        return Error(playerid, "Rental ini belum memiliki kendaraan.");
    strcat(text, "{00D084}Atur Semua Kendaraan\tALL\tHarga yang sama\n");
    ShowPlayerDialog(playerid, DIALOG_RENTAL_PRICE_LIST, DIALOG_STYLE_TABLIST_HEADERS,
        "Atur Harga Rental per Jam", text, "Pilih", "Tutup");
    return 1;
}

forward Rental_OnPriceSaved(playerid, rentalid, model, price);
public Rental_OnPriceSaved(playerid, rentalid, model, price)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(model == -1)
        SendAdminMessage(COLOR_RED, "%s mengatur harga semua kendaraan Rental #%d menjadi %s/jam.",
            pData[playerid][pAdminname], rentalid, FormatMoney(price));
    else
        SendAdminMessage(COLOR_RED, "%s mengatur harga %s pada Rental #%d menjadi %s/jam.",
            pData[playerid][pAdminname], GetVehicleModelName(model), rentalid, FormatMoney(price));
    Info(playerid, "Harga rental berhasil disimpan ke database.");
    return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == DIALOG_RENTAL_PRICE_LIST)
    {
        if(!response) return 1;
        new rentalid = RentalPriceEditId[playerid];
        if(!Iter_Contains(Rental, rentalid)) return Error(playerid, "Rental tidak lagi tersedia.");
        if(listitem < 0 || listitem > RentalPriceModelCount[playerid])
            return Error(playerid, "Pilihan kendaraan tidak valid.");
        RentalPriceEditTarget[playerid] = (listitem == RentalPriceModelCount[playerid]) ? -1 : RentalPriceModelList[playerid][listitem];
        new prompt[192];
        if(RentalPriceEditTarget[playerid] == -1)
            format(prompt, sizeof(prompt), "Masukkan harga per jam untuk SEMUA kendaraan pada Rental #%d:", rentalid);
        else
            format(prompt, sizeof(prompt), "Masukkan harga per jam untuk %s pada Rental #%d:", GetVehicleModelName(RentalPriceEditTarget[playerid]), rentalid);
        ShowPlayerDialog(playerid, DIALOG_RENTAL_PRICE_INPUT, DIALOG_STYLE_INPUT,
            "Harga Rental per Jam", prompt, "Simpan", "Batal");
        return 1;
    }

    if(dialogid == DIALOG_RENTAL_VEHICLE_LIST)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= RentalBuyCount[playerid]) return 1;
        RentalBuyModel[playerid] = RentalBuyModelList[playerid][listitem];
        RentalBuyPrice[playerid] = RentalBuyPriceList[playerid][listitem];
        ShowPlayerDialog(playerid, DIALOG_RENTAL_HOURS, DIALOG_STYLE_INPUT,
            "Durasi Sewa", "Masukkan durasi sewa dalam jam:", "Lanjut", "Batal");
        return 1;
    }
    if(dialogid == DIALOG_RENTAL_HOURS)
    {
        if(!response) return 1;
        if(!IsNumeric(inputtext)) return Error(playerid, "Durasi harus berupa angka dalam jam.");
        new hours = strval(inputtext), price = RentalBuyPrice[playerid];
        if(hours < 1 || price < 1 || hours > (2147483647 / price) || hours > (2147483647 / 3600))
            return Error(playerid, "Durasi atau total biaya melebihi batas yang diizinkan.");
        RentalBuyHours[playerid] = hours;
        new total = price * hours, prompt[256];
        format(prompt, sizeof(prompt),
            "Kendaraan: %s\nHarga: $%s / jam\nDurasi: %d jam\nTotal pembayaran: $%s\n\nLanjutkan penyewaan?",
            GetVehicleModelName(RentalBuyModel[playerid]), FormatMoney(price), hours, FormatMoney(total));
        ShowPlayerDialog(playerid, DIALOG_RENTAL_CONFIRM_HOURLY, DIALOG_STYLE_MSGBOX,
            "Konfirmasi Rental", prompt, "Sewa", "Batal");
        return 1;
    }
    if(dialogid == DIALOG_RENTAL_CONFIRM_HOURLY)
    {
        if(!response) return 1;
        return Rental_StartHourlyPurchase(playerid, RentalBuyModel[playerid], RentalBuyPrice[playerid], RentalBuyHours[playerid]);
    }
    if(dialogid == DIALOG_RENTAL_PRICE_INPUT)
    {
        if(!response) return 1;
        new rentalid = RentalPriceEditId[playerid], price;
        if(!Iter_Contains(Rental, rentalid)) return Error(playerid, "Rental tidak lagi tersedia.");
        if(!IsNumeric(inputtext) || (price = strval(inputtext)) < 1)
            return Error(playerid, "Harga harus berupa angka minimal $1 per jam.");
        new query[2048], target = RentalPriceEditTarget[playerid];
        if(target == -1)
        {
            switch(rnData[rentalid][rType])
            {
                case 1:
                    mysql_format(g_SQL, query, sizeof(query),
                        "INSERT INTO rental_vehicle_prices (rental_id, model, hourly_price) SELECT %d, m.model, %d FROM (SELECT 509 AS model UNION ALL SELECT 481 UNION ALL SELECT 510) AS m ON DUPLICATE KEY UPDATE hourly_price=VALUES(hourly_price)",
                        rentalid, price);
                case 2:
                    mysql_format(g_SQL, query, sizeof(query),
                        "INSERT INTO rental_vehicle_prices (rental_id, model, hourly_price) SELECT %d, m.model, %d FROM (SELECT 453 AS model UNION ALL SELECT 454 UNION ALL SELECT 484 UNION ALL SELECT 595) AS m ON DUPLICATE KEY UPDATE hourly_price=VALUES(hourly_price)",
                        rentalid, price);
                case 3:
                    mysql_format(g_SQL, query, sizeof(query),
                        "INSERT INTO rental_vehicle_prices (rental_id, model, hourly_price) SELECT %d, model, %d FROM rental_custom_models WHERE rental_id=%d ON DUPLICATE KEY UPDATE hourly_price=VALUES(hourly_price)",
                        rentalid, price, rentalid);
            }
        }
        else
        {
            mysql_format(g_SQL, query, sizeof(query),
                "INSERT INTO rental_vehicle_prices (rental_id, model, hourly_price) VALUES (%d, %d, %d) ON DUPLICATE KEY UPDATE hourly_price=VALUES(hourly_price)",
                rentalid, target, price);
        }
        mysql_tquery(g_SQL, query, "Rental_OnPriceSaved", "dddd", playerid, rentalid, target, price);
        return 1;
    }
    return 0;
}


Rental_Save(id)
{
	new cQuery[2248];
	format(cQuery, sizeof(cQuery), "UPDATE rental SET type='%d', price='%d', extposx='%f', extposy='%f', extposz='%f', extposa='%f', vehposx='%f', vehposy='%f', vehposz='%f', vehposa='%f' WHERE id='%d'",
	rnData[id][rType],
	rnData[id][rPrice],
	rnData[id][rExtposX],
	rnData[id][rExtposY],
	rnData[id][rExtposZ],
	rnData[id][rExtposA],
	rnData[id][rVehposX],
	rnData[id][rVehposY],
	rnData[id][rVehposZ],
	rnData[id][rVehposA],
	id);

	return mysql_tquery(g_SQL, cQuery);
}

stock Rental_IsAllowedCustomModel(model)
{
    // Custom rentals are restricted to ordinary, non-combat vehicle classes.
    switch(model)
    {
        case 425, 432, 447, 464, 465, 476, 501, 520, 564, 601: return 0;
    }
    return (model >= 400 && model <= 611);
}

stock Rental_ParseVehicleModel(const input[])
{
    if(IsNumeric(input))
    {
        new model = strval(input);
        return Rental_IsAllowedCustomModel(model) ? model : 0;
    }
    for(new model = 400; model <= 611; model++)
        if(!strcmp(GetVehicleModelName(model), input, true))
            return Rental_IsAllowedCustomModel(model) ? model : 0;
    return 0;
}

stock Rental_AdminAddCustomModel(playerid, rentalid, const input[])
{
    if(!IsPlayerConnected(playerid) || !Iter_Contains(Rental, rentalid))
        return Error(playerid, "Rental Custom tidak ditemukan.");
    if(rnData[rentalid][rType] != 3)
        return Error(playerid, "Penambahan model hanya tersedia untuk Rental Custom.");
    new model = Rental_ParseVehicleModel(input);
    if(!Rental_IsAllowedCustomModel(model))
        return Error(playerid, "Model tidak ditemukan atau tidak termasuk kendaraan Rental Custom yang diizinkan.");
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT IGNORE INTO rental_custom_models (rental_id, model) VALUES (%d, %d)", rentalid, model);
    mysql_tquery(g_SQL, query, "Rental_OnAdminCustomModelAdded", "ddd", playerid, rentalid, model);
    return 1;
}

forward Rental_OnAdminCustomModelAdded(playerid, rentalid, model);
public Rental_OnAdminCustomModelAdded(playerid, rentalid, model)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(cache_affected_rows() < 1)
        return Error(playerid, "%s (%d) sudah terdaftar di Rental Custom #%d.", GetVehicleModelName(model), model, rentalid);
    SendAdminMessage(COLOR_RED, "%s menambahkan %s (%d) ke Rental Custom #%d.",
        pData[playerid][pAdminname], GetVehicleModelName(model), model, rentalid);
    return 1;
}

stock Rental_ShowCustomMenu(playerid, rentalid)
{
    new query[160];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT model FROM rental_custom_models WHERE rental_id=%d ORDER BY model ASC LIMIT %d",
        rentalid, MAX_RENTAL_CUSTOM_MODELS);
    mysql_tquery(g_SQL, query, "Rental_OnCustomModels", "dd", playerid, rentalid);
    return 1;
}

forward Rental_OnCustomModels(playerid, rentalid);
public Rental_OnCustomModels(playerid, rentalid)
{
    if(!IsPlayerConnected(playerid) || pData[playerid][pGetRENID] != rentalid) return 1;
    new rows = cache_num_rows(), model, text[1400], line[96];
    RentalCustomModelCount[playerid] = 0;
    if(!rows) return Error(playerid, "Rental Custom ini belum memiliki kendaraan.");
    strcat(text, "Kendaraan\tModel ID\tHarga / 1 hari\n");
    for(new row = 0; row < rows && row < MAX_RENTAL_CUSTOM_MODELS; row++)
    {
        cache_get_value_name_int(row, "model", model);
        if(!Rental_IsAllowedCustomModel(model)) continue;
        RentalCustomModelList[playerid][RentalCustomModelCount[playerid]] = model;
        RentalCustomModelCount[playerid]++;
        format(line, sizeof(line), "%s\t%d\t%s\n",
            GetVehicleModelName(model), model, FormatMoney(rnData[rentalid][rPrice]));
        strcat(text, line);
    }
    if(!RentalCustomModelCount[playerid])
        return Error(playerid, "Rental Custom belum memiliki kendaraan yang dapat disewakan.");
    ShowPlayerDialog(playerid, DIALOG_RENTCUSTOM, DIALOG_STYLE_TABLIST_HEADERS,
        "Rental Custom - Pilih Kendaraan", text, "Pilih", "Kembali");
    return 1;
}

forward Rental_OnAdminCustomList(playerid, rentalid);
public Rental_OnAdminCustomList(playerid, rentalid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    new rows = cache_num_rows(), model, text[1400], line[96];
    if(!rows) return Error(playerid, "Rental Custom #%d belum memiliki model kendaraan.", rentalid);
    strcat(text, "Model ID\tNama Kendaraan\n");
    for(new row = 0; row < rows && row < 30; row++)
    {
        cache_get_value_name_int(row, "model", model);
        if(!Rental_IsAllowedCustomModel(model)) continue;
        format(line, sizeof(line), "%d\t%s\n", model, GetVehicleModelName(model));
        strcat(text, line);
    }
    ShowPlayerDialog(playerid, DIALOG_UNUSED, DIALOG_STYLE_TABLIST_HEADERS,
        "Daftar Kendaraan Rental Custom", text, "Tutup", "");
    return 1;
}


stock Rental_ShowHourlyVehicleMenu(playerid, rentalid)
{
    new query[1200];
    switch(rnData[rentalid][rType])
    {
        case 1:
            mysql_format(g_SQL, query, sizeof(query),
                "SELECT m.model, COALESCE(NULLIF(p.hourly_price,0),r.price) AS hourly_price FROM (SELECT 509 AS model UNION ALL SELECT 481 UNION ALL SELECT 510) m INNER JOIN rental r ON r.id=%d LEFT JOIN rental_vehicle_prices p ON p.rental_id=r.id AND p.model=m.model ORDER BY m.model",
                rentalid);
        case 2:
            mysql_format(g_SQL, query, sizeof(query),
                "SELECT m.model, COALESCE(NULLIF(p.hourly_price,0),r.price) AS hourly_price FROM (SELECT 453 AS model UNION ALL SELECT 454 UNION ALL SELECT 484 UNION ALL SELECT 595) m INNER JOIN rental r ON r.id=%d LEFT JOIN rental_vehicle_prices p ON p.rental_id=r.id AND p.model=m.model ORDER BY m.model",
                rentalid);
        case 3:
            mysql_format(g_SQL, query, sizeof(query),
                "SELECT m.model, COALESCE(NULLIF(p.hourly_price,0),r.price) AS hourly_price FROM rental_custom_models m INNER JOIN rental r ON r.id=m.rental_id LEFT JOIN rental_vehicle_prices p ON p.rental_id=m.rental_id AND p.model=m.model WHERE m.rental_id=%d ORDER BY m.model LIMIT %d",
                rentalid, MAX_RENTAL_CUSTOM_MODELS);
        default: return Error(playerid, "Tipe rental tidak valid.");
    }
    RentalBuyId[playerid] = rentalid;
    RentalBuyCount[playerid] = 0;
    mysql_tquery(g_SQL, query, "Rental_OnHourlyVehicleMenu", "dd", playerid, rentalid);
    return 1;
}

forward Rental_OnHourlyVehicleMenu(playerid, rentalid);
public Rental_OnHourlyVehicleMenu(playerid, rentalid)
{
    if(!IsPlayerConnected(playerid) || RentalBuyId[playerid] != rentalid || !Iter_Contains(Rental, rentalid))
        return 1;
    new rows = cache_num_rows(), model, price, text[1800], line[128];
    RentalBuyCount[playerid] = 0;
    if(!rows) return Error(playerid, "Rental ini belum memiliki kendaraan.");
    strcat(text, "Kendaraan\tHarga / jam\n");
    for(new row; row < rows && row < MAX_RENTAL_CUSTOM_MODELS; row++)
    {
        cache_get_value_name_int(row, "model", model);
        cache_get_value_name_int(row, "hourly_price", price);
        if(price < 1) continue;
        RentalBuyModelList[playerid][RentalBuyCount[playerid]] = model;
        RentalBuyPriceList[playerid][RentalBuyCount[playerid]] = price;
        format(line, sizeof(line), "%s\t$%s/jam\n", GetVehicleModelName(model), FormatMoney(price));
        strcat(text, line);
        RentalBuyCount[playerid]++;
    }
    if(!RentalBuyCount[playerid]) return Error(playerid, "Harga kendaraan rental belum diatur.");
    ShowPlayerDialog(playerid, DIALOG_RENTAL_VEHICLE_LIST, DIALOG_STYLE_TABLIST_HEADERS,
        "Pilih Kendaraan Rental", text, "Pilih", "Tutup");
    return 1;
}

stock Rental_StartHourlyPurchase(playerid, model, price, hours)
{
    new rentalid = RentalBuyId[playerid];
    if(!Iter_Contains(Rental, rentalid)) return Error(playerid, "Rental tidak lagi tersedia.");
    if(model < 400 || model > 611 || price < 1 || hours < 1 || price > (2147483647 / hours))
        return Error(playerid, "Data harga atau durasi sewa tidak valid.");
    new cost = price * hours;
    if(pData[playerid][pMoney] < cost) return Error(playerid, "Uang kamu tidak cukup untuk membayar sewa.");
    new count, limit = MAX_PLAYER_VEHICLE + pData[playerid][pVip];
    foreach(new ii : PVehicles)
        if(pvData[ii][cOwner] == pData[playerid][pID]) count++;
    if(count >= limit) return Error(playerid, "Slot kendaraan kamu penuh.");
    new Float:x = rnData[rentalid][rVehposX], Float:y = rnData[rentalid][rVehposY];
    new Float:z = rnData[rentalid][rVehposZ] + 0.5, Float:a = rnData[rentalid][rVehposA];
    new remaining = hours * 3600, query[512];
    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO vehicle (owner, model, color1, color2, price, x, y, z, a, rental, rental_remaining) VALUES (%d,%d,0,0,%d,'%f','%f','%f','%f',-1,%d)",
        pData[playerid][pID], model, cost, x, y, z, a, remaining);
    GivePlayerMoneyEx(playerid, -cost);
    mysql_tquery(g_SQL, query, "Rental_OnHourlyVehicleCreated", "ddddffffd",
        playerid, pData[playerid][pID], model, cost, x, y, z, a, remaining);
    RentalBuyId[playerid] = -1;
    return 1;
}

forward Rental_OnHourlyVehicleCreated(playerid, ownerid, model, cost, Float:x, Float:y, Float:z, Float:a, remaining);
public Rental_OnHourlyVehicleCreated(playerid, ownerid, model, cost, Float:x, Float:y, Float:z, Float:a, remaining)
{
    new i = Iter_Free(PVehicles);
    if(i == -1)
    {
        GivePlayerMoneyEx(playerid, cost);
        return Error(playerid, "Slot kendaraan server penuh. Pembayaran dikembalikan.");
    }
    pvData[i][cID] = cache_insert_id();
    pvData[i][cOwner] = ownerid;
    pvData[i][cModel] = model;
    pvData[i][cColor1] = 0;
    pvData[i][cColor2] = 0;
    pvData[i][cPaintJob] = -1;
    pvData[i][cNeon] = 0;
    pvData[i][cTogNeon] = 0;
    pvData[i][cLocked] = 0;
    pvData[i][cInsu] = 3;
    pvData[i][cClaim] = 0;
    pvData[i][cClaimTime] = 0;
    pvData[i][cTicket] = 0;
    pvData[i][cParkid] = -1;
    pvData[i][cPrice] = cost;
    pvData[i][cHealth] = 2000.0;
    pvData[i][cFuel] = 1000;
    format(pvData[i][cPlate], 16, "None");
    pvData[i][cPlateTime] = 0;
    pvData[i][cPosX] = x;
    pvData[i][cPosY] = y;
    pvData[i][cPosZ] = z;
    pvData[i][cPosA] = a;
    pvData[i][cInt] = 0;
    pvData[i][cVw] = 0;
    pvData[i][cLumber] = -1;
    pvData[i][cProduct] = 0;
    pvData[i][cComponent] = 0;
    pvData[i][cMaterial] = 0;
    pvData[i][cSeed] = 0;
    pvData[i][cMarijuana] = 0;
    pvData[i][cMoney] = 0;
    pvData[i][cGasOil] = 0;
    pvData[i][cRent] = -1;
    pvData[i][cRentRemaining] = remaining;
    pvData[i][cRentLastTick] = gettime();
    for(new j; j < 17; j++) pvData[i][cMod][j] = 0;
    for(new gun; gun < 5; gun++)
    {
        pvData[i][cGun][gun] = 0;
        pvData[i][cAmmo][gun] = 0;
    }
    Iter_Add(PVehicles, i);
    OnPlayerVehicleRespawn(i);
    if(IsPlayerConnected(playerid))
    {
        Servers(playerid, "Sewa %s selama %d jam berhasil. Total biaya: $%s.",
            GetVehicleModelName(model), RentalBuyHours[playerid], FormatMoney(cost));
        Info(playerid, "Kendaraan sewaan tersedia di checkpoint pengambilan.");
        SetPlayerRaceCheckpoint(playerid, 1, x, y, z, 0.0, 0.0, 0.0, 3.5);
    }
    return 1;
}

Rental_BuyMenu(playerid, rentalid)
{
    if(rentalid < 0 || !Iter_Contains(Rental, rentalid)) return 0;
    if(rnData[rentalid][rVehposX] == 0.0 && rnData[rentalid][rVehposY] == 0.0 && rnData[rentalid][rVehposZ] == 0.0)
        return Error(playerid, "Rental ini belum memiliki spawn point kendaraan.");
    return Rental_ShowHourlyVehicleMenu(playerid, rentalid);
}

Rental_Refresh(id)
{
    if(id != -1)
    {
    	if(IsValidDynamicPickup(rnData[id][rPickup]))
            DestroyDynamicPickup(rnData[id][rPickup]);

        if(IsValidDynamic3DTextLabel(rnData[id][rLabel]))
            DestroyDynamic3DTextLabel(rnData[id][rLabel]);

        static
        string[255], type[128];

        if(rnData[id][rType] == 1)
        {
        	type = "Bikes";
        }
        else if(rnData[id][rType] == 2)
        {
        	type = "Boat";
        }
        else if(rnData[id][rType] == 3)
        {
            type = "Custom";
        }
        else
        {
        	type = "Unknown";
        }
		format(string, sizeof(string), "[RENTAL ID : %d]\n"WHITE_E"Rental Type: "GREEN_LIGHT"%s\n"WHITE_E"Rental Location: "GREEN_LIGHT"%s\n"WHITE_E"/rentveh - for rent a vehicle", id, type, GetLocation(rnData[id][rExtposX], rnData[id][rExtposY], rnData[id][rExtposZ]));
		rnData[id][rPickup] = CreateDynamicPickup(1239, 23, rnData[id][rExtposX], rnData[id][rExtposY], rnData[id][rExtposZ]+0.2, 0, 0, _, 50.0);
		rnData[id][rLabel] = CreateDynamic3DTextLabel(string, COLOR_YELLOW, rnData[id][rExtposX], rnData[id][rExtposY], rnData[id][rExtposZ]+0.5, 10.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1);
    }
    return 1;
}

function LoadRental()
{
    static rnid;
	
	new rows = cache_num_rows();
 	if(rows)
  	{
		for(new i; i < rows; i++)
		{
			cache_get_value_name_int(i, "id", rnid);
			cache_get_value_name_int(i, "type", rnData[rnid][rType]);
			cache_get_value_name_int(i, "price", rnData[rnid][rPrice]);
			cache_get_value_name_float(i, "extposx", rnData[rnid][rExtposX]);
			cache_get_value_name_float(i, "extposy", rnData[rnid][rExtposY]);
			cache_get_value_name_float(i, "extposz", rnData[rnid][rExtposZ]);
			cache_get_value_name_float(i, "extposa", rnData[rnid][rExtposA]);
			cache_get_value_name_float(i, "vehposx", rnData[rnid][rVehposX]);
			cache_get_value_name_float(i, "vehposy", rnData[rnid][rVehposY]);
			cache_get_value_name_float(i, "vehposz", rnData[rnid][rVehposZ]);
			cache_get_value_name_float(i, "vehposa", rnData[rnid][rVehposA]);
			Rental_Refresh(rnid);
			Iter_Add(Rental, rnid);
		}
		printf("[Rental] Number of Loaded: %d.", rows);
	}
}

//------------[ Bisnis Command ]------------
CMD:createrent(playerid, params[])
{
	if(pData[playerid][pAdmin] < 6)
		return PermissionError(playerid);
	
	new query[512];
	new rnid = Iter_Free(Rental), address[128];
	if(rnid == -1) return Error(playerid, "You cant create more door!");
	
    new typeText[16], type;
    if(sscanf(params, "s[16]", typeText))
        return Usage(playerid, "/createrent [bikes/boat/custom]");
    if(IsNumeric(typeText)) type = strval(typeText);
    else if(!strcmp(typeText, "bikes", true)) type = 1;
    else if(!strcmp(typeText, "boat", true)) type = 2;
    else if(!strcmp(typeText, "custom", true)) type = 3;
    else return Error(playerid, "Tipe rental harus bikes, boat, atau custom.");
    if(type < 1 || type > 3)
        return Error(playerid, "Tipe rental harus 1 (Bikes), 2 (Boat), atau 3 (Custom).");

	GetPlayerPos(playerid, rnData[rnid][rExtposX], rnData[rnid][rExtposY], rnData[rnid][rExtposZ]);
	GetPlayerFacingAngle(playerid, rnData[rnid][rExtposA]);
	address = GetLocation(rnData[rnid][rExtposX], rnData[rnid][rExtposY], rnData[rnid][rExtposZ]);
	rnData[rnid][rType] = type;
	rnData[rnid][rPrice] = 25;

    Rental_Refresh(rnid);
	Iter_Add(Rental, rnid);

	mysql_format(g_SQL, query, sizeof(query), "INSERT INTO rental SET id='%d', type='%d', price='%d', extposx='%f', extposy='%f', extposz='%f', extposa='%f'", rnid, rnData[rnid][rType], rnData[rnid][rPrice], rnData[rnid][rExtposX], rnData[rnid][rExtposY], rnData[rnid][rExtposZ], rnData[rnid][rExtposA]);
	mysql_tquery(g_SQL, query, "OnRentalCreated", "i", rnid);
	return 1;
}

function OnRentalCreated(rnid)
{
	Rental_Save(rnid);
	return 1;
}

CMD:gotorent(playerid, params[])
{
	static
        rnid,
        type[24];

	if(pData[playerid][pAdmin] < 2)
        return PermissionError(playerid);
		
    if(sscanf(params, "ds[24]S()[128]", rnid, type))
    {
        Usage(playerid, "/gotorental [id] [name]");
        Names(playerid, "pickup, spawnveh");
        return 1;
    }
	if(!Iter_Contains(Rental, rnid))
		return Error(playerid, "The Rental you specified ID of doesn't exist.");

	if(!strcmp(type, "pickup", true))
	{
		SetPlayerPosition(playerid, rnData[rnid][rExtposX], rnData[rnid][rExtposY], rnData[rnid][rExtposZ], rnData[rnid][rExtposA]);
	    SetPlayerInterior(playerid, 0);
	    SetPlayerVirtualWorld(playerid, 0);
		SendClientMessageEx(playerid, COLOR_WHITE, "You has teleport to rental pickup id %d", rnid);
		pData[playerid][pInDoor] = -1;
		pData[playerid][pInHouse] = -1;
		pData[playerid][pInBiz] = -1;
	}
	else if(!strcmp(type, "spawnveh", true))
	{
		SetPlayerPosition(playerid, rnData[rnid][rVehposX], rnData[rnid][rVehposY], rnData[rnid][rVehposZ], rnData[rnid][rVehposA]);
	    SetPlayerInterior(playerid, 0);
	    SetPlayerVirtualWorld(playerid, 0);
		SendClientMessageEx(playerid, COLOR_WHITE, "You has teleport to rental spawn vehice point id %d", rnid);
		pData[playerid][pInDoor] = -1;
		pData[playerid][pInHouse] = -1;
		pData[playerid][pInBiz] = -1;
	}
	return 1;
}

CMD:editrent(playerid, params[])
{
    new rnid, type[24], string[128];

    if(pData[playerid][pAdmin] < 6)
        return PermissionError(playerid);

    if(sscanf(params, "ds[24]S()[128]", rnid, type, string))
    {
        Usage(playerid, "/editrental [id] [name]");
        Names(playerid, "location, spawnpoint, type, price, add, remove, list, delete");
        return 1;
    }
    if((rnid < 0 || rnid >= MAX_RENTAL))
        return Error(playerid, "You have specified an invalid ID.");

	if(!Iter_Contains(Rental, rnid)) 
		return Error(playerid, "The rental you specified ID of doesn't exist.");

	if(!strcmp(type, "location", true))
    {
		GetPlayerPos(playerid, rnData[rnid][rExtposX], rnData[rnid][rExtposY], rnData[rnid][rExtposZ]);
		GetPlayerFacingAngle(playerid, rnData[rnid][rExtposA]);
        Rental_Save(rnid);
		Rental_Refresh(rnid);

        SendAdminMessage(COLOR_RED, "%s has adjusted the location of rental ID: %d.", pData[playerid][pAdminname], rnid);
    }
    else if(!strcmp(type, "spawnpoint", true))
    {
		GetPlayerPos(playerid, rnData[rnid][rVehposX], rnData[rnid][rVehposY], rnData[rnid][rVehposZ]);
		GetPlayerFacingAngle(playerid, rnData[rnid][rVehposA]);
        Rental_Save(rnid);
		Rental_Refresh(rnid);

        SendAdminMessage(COLOR_RED, "%s has adjusted the spawn vehicle point of rental ID: %d.", pData[playerid][pAdminname], rnid);
    }
    else if(!strcmp(type, "type", true))
    {
        new types;
        if(IsNumeric(string)) types = strval(string);
        else if(!strcmp(string, "bikes", true)) types = 1;
        else if(!strcmp(string, "boat", true)) types = 2;
        else if(!strcmp(string, "custom", true)) types = 3;
        else return Usage(playerid, "/editrent [id] type [bikes/boat/custom]");
        if(types < 1 || types > 3)
            return Error(playerid, "Rental type hanya 1 (Bikes), 2 (Boat), atau 3 (Custom).");
        rnData[rnid][rType] = types;
        Rental_Save(rnid);
        Rental_Refresh(rnid);
        SendAdminMessage(COLOR_RED, "%s mengubah tipe Rental #%d menjadi %d.", pData[playerid][pAdminname], rnid, types);
    }
    else if(!strcmp(type, "add", true))
    {
        if(rnData[rnid][rType] != 3)
            return Error(playerid, "Penambahan model hanya tersedia untuk Rental Custom.");
        if(isnull(string))
        {
            RentalAdminEditId[playerid] = rnid;
            return ShowPlayerDialog(playerid, DIALOG_RENTCUSTOM_ADD, DIALOG_STYLE_INPUT,
                "Tambah Model Rental Custom", "Masukkan ID atau nama kendaraan yang ingin ditambahkan:", "Tambah", "Batal");
        }
        return Rental_AdminAddCustomModel(playerid, rnid, string);
    }
    else if(!strcmp(type, "remove", true))
    {
        if(rnData[rnid][rType] != 3)
            return Error(playerid, "Penghapusan model hanya tersedia untuk Rental Custom.");
        new model = Rental_ParseVehicleModel(string), query[256];
        if(!Rental_IsAllowedCustomModel(model))
            return Error(playerid, "Model tidak ditemukan atau tidak termasuk kendaraan Rental Custom yang diizinkan.");
        mysql_format(g_SQL, query, sizeof(query),
            "DELETE FROM rental_custom_models WHERE rental_id=%d AND model=%d", rnid, model);
        mysql_tquery(g_SQL, query);
        SendAdminMessage(COLOR_RED, "%s menghapus %s (%d) dari Rental Custom #%d.",
            pData[playerid][pAdminname], GetVehicleModelName(model), model, rnid);
    }
    else if(!strcmp(type, "list", true))
    {
        if(rnData[rnid][rType] != 3)
            return Error(playerid, "List model hanya tersedia untuk Rental Custom.");
        new query[192];
        mysql_format(g_SQL, query, sizeof(query),
            "SELECT model FROM rental_custom_models WHERE rental_id=%d ORDER BY model ASC", rnid);
        mysql_tquery(g_SQL, query, "Rental_OnAdminCustomList", "dd", playerid, rnid);
    }
    else if(!strcmp(type, "price", true))
    {
        return Rental_ShowPriceEditor(playerid, rnid);
    }
	else if(!strcmp(type, "delete", true))
    {
		DestroyDynamic3DTextLabel(rnData[rnid][rLabel]);
        DestroyDynamicPickup(rnData[rnid][rPickup]);
		rnData[rnid][rType] = 0;
		rnData[rnid][rPrice] = 0;
		rnData[rnid][rExtposX] = 0;
		rnData[rnid][rExtposY] = 0;
		rnData[rnid][rExtposZ] = 0;
		rnData[rnid][rExtposA] = 0;
		rnData[rnid][rVehposX] = 0;
		rnData[rnid][rVehposY] = 0;
		rnData[rnid][rVehposZ] = 0;
		rnData[rnid][rVehposA] = 0;
		rnData[rnid][rLabel] = Text3D: INVALID_3DTEXT_ID;
		rnData[rnid][rPickup] = -1;
		
		Iter_Remove(Rental, rnid);

		new query[128];
		mysql_format(g_SQL, query, sizeof(query), "DELETE FROM rental WHERE id=%d", rnid);
		mysql_tquery(g_SQL, query);
        SendAdminMessage(COLOR_RED, "%s has delete rental ID: %d.", pData[playerid][pAdminname], rnid);
	}
    return 1;
}

CMD:rentveh(playerid, params[])
{
	foreach(new rnid : Rental)
	{
		if(IsPlayerInRangeOfPoint(playerid, 5.0, rnData[rnid][rExtposX], rnData[rnid][rExtposY], rnData[rnid][rExtposZ]))
		{
			pData[playerid][pGetRENID] = rnid;
			Rental_BuyMenu(playerid, rnid);
		}
	}
	return 1;
}
/*	

----------//DIALOG ENUM RENTAL
	//DEALER SYSTEM
	DIALOG_RENTBOAT,
	DIALOG_RENTBOAT_CONFIRM,
	DIALOG_RENTBIKES,
	DIALOG_RENTAL_CONFIRM,





------------//ENUM PLAYER
pGetRENID,





-------------//DIALOG.PWN

	if(dialogid == DIALOG_RENTBIKES)
	{
		new renid = pData[playerid][pGetRENID];
		if(response)
		{
			switch(listitem)
			{
				case 0:
				{
					new modelid = 509;
					new tstr[128];
					pData[playerid][pBuyPvModel] = modelid;
					format(tstr, sizeof(tstr), ""WHITE_E"Anda akan menyewa kendaraan "PINK_E"%s "WHITE_E"dengan harga "LG_E"%s / one days", GetVehicleModelName(modelid), FormatMoney(rnData[renid][rPrice]));
					ShowPlayerDialog(playerid, DIALOG_RENTAL_CONFIRM, DIALOG_STYLE_MSGBOX, "Rental Bikes", tstr, "Rental", "Batal");
				}
				case 1:
				{
					new modelid = 481;
					new tstr[128];
					pData[playerid][pBuyPvModel] = modelid;
					format(tstr, sizeof(tstr), ""WHITE_E"Anda akan menyewa kendaraan "PINK_E"%s "WHITE_E"dengan harga "LG_E"%s / one days", GetVehicleModelName(modelid), FormatMoney(rnData[renid][rPrice]));
					ShowPlayerDialog(playerid, DIALOG_RENTAL_CONFIRM, DIALOG_STYLE_MSGBOX, "Rental Bikes", tstr, "Rental", "Batal");
				}
				case 2:
				{
					new modelid = 510;
					new tstr[128];
					pData[playerid][pBuyPvModel] = modelid;
					format(tstr, sizeof(tstr), ""WHITE_E"Anda akan menyewa kendaraan "PINK_E"%s "WHITE_E"dengan harga "LG_E"%s / one days", GetVehicleModelName(modelid), FormatMoney(rnData[renid][rPrice]));
					ShowPlayerDialog(playerid, DIALOG_RENTAL_CONFIRM, DIALOG_STYLE_MSGBOX, "Rental Bikes", tstr, "Rental", "Batal");
				}
			}
		}
	}
	if(dialogid == DIALOG_RENTBOAT)
	{
		new renid = pData[playerid][pGetRENID];
		if(response)
		{
			switch(listitem)
			{
				case 0:
				{
					new modelid = 453;
					new tstr[128];
					pData[playerid][pBuyPvModel] = modelid;
					format(tstr, sizeof(tstr), ""WHITE_E"Anda akan menyewa kendaraan "PINK_E"%s "WHITE_E"dengan harga "LG_E"%s / one days", GetVehicleModelName(modelid), FormatMoney(rnData[renid][rPrice]));
					ShowPlayerDialog(playerid, DIALOG_RENTAL_CONFIRM, DIALOG_STYLE_MSGBOX, "Rental Boat", tstr, "Rental", "Batal");
				}
				case 1:
				{
					new modelid = 454;
					new tstr[128];
					pData[playerid][pBuyPvModel] = modelid;
					format(tstr, sizeof(tstr), ""WHITE_E"Anda akan menyewa kendaraan "PINK_E"%s "WHITE_E"dengan harga "LG_E"%s / one days", GetVehicleModelName(modelid), FormatMoney(rnData[renid][rPrice]));
					ShowPlayerDialog(playerid, DIALOG_RENTAL_CONFIRM, DIALOG_STYLE_MSGBOX, "Rental Boat", tstr, "Rental", "Batal");
				}
				case 2:
				{
					new modelid = 484;
					new tstr[128];
					pData[playerid][pBuyPvModel] = modelid;
					format(tstr, sizeof(tstr), ""WHITE_E"Anda akan menyewa kendaraan "PINK_E"%s "WHITE_E"dengan harga "LG_E"%s / one days", GetVehicleModelName(modelid), FormatMoney(rnData[renid][rPrice]));
					ShowPlayerDialog(playerid, DIALOG_RENTAL_CONFIRM, DIALOG_STYLE_MSGBOX, "Rental Boat", tstr, "Rental", "Batal");
				}
				case 3:
				{
					new modelid = 595;
					new tstr[128];
					pData[playerid][pBuyPvModel] = modelid;
					format(tstr, sizeof(tstr), ""WHITE_E"Anda akan menyewa kendaraan "PINK_E"%s "WHITE_E"dengan harga "LG_E"%s / one days", GetVehicleModelName(modelid), FormatMoney(rnData[renid][rPrice]));
					ShowPlayerDialog(playerid, DIALOG_RENTAL_CONFIRM, DIALOG_STYLE_MSGBOX, "Rental Boat", tstr, "Rental", "Batal");
				}
			}
		}
	}
	if(dialogid == DIALOG_RENTAL_CONFIRM)
	{
		new modelid = pData[playerid][pBuyPvModel], renid = pData[playerid][pGetRENID];
		if(response)
		{
			if(modelid <= 0)
				return Error(playerid, "Invalid model id.");

			new cost = rnData[renid][rPrice];
			if(pData[playerid][pMoney] < cost)
				return Error(playerid, "Uang anda tidak mencukupi.!");

			new count = 0, limit = MAX_PLAYER_VEHICLE + pData[playerid][pVip];
			foreach(new ii : PVehicles)
			{
				if(pvData[ii][cOwner] == pData[playerid][pID])
					count++;
			}
			if(count >= limit)
			{
				Error(playerid, "Slot kendaraan anda sudah penuh, silahkan jual beberapa kendaraan anda terlebih dahulu!");
				return 1;
			}
			GivePlayerMoneyEx(playerid, -cost);
			new cQuery[1024];
			new Float:x,Float:y,Float:z, Float:a;
			new pid, model, color1, color2, rental;

			pid = pData[playerid][pID];
			color1 = 0;
			color2 = 0;
			model = modelid;
			x = rnData[renid][rVehposX];
			y = rnData[renid][rVehposY];
			z = rnData[renid][rVehposZ]+0.5;
			a = rnData[renid][rVehposA];
			rental = gettime() + (1 * 86400);
			mysql_format(g_SQL, cQuery, sizeof(cQuery), "INSERT INTO `vehicle` (`owner`, `model`, `color1`, `color2`, `price`, `x`, `y`, `z`, `a`, `rental`) VALUES (%d, %d, %d, %d, %d, '%f', '%f', '%f', '%f', '%d')", pData[playerid][pID], model, color1, color2, cost, x, y, z, a, rental);
			mysql_tquery(g_SQL, cQuery, "OnVehRenidPV", "ddddddffffd", playerid, pid, model, color1, color2, cost, x, y, z, a, rental);
			return 1;
		}
		else
		{
			pData[playerid][pBuyPvModel] = 0;
		}
	}




-----------//PRIVATE.pwn
function OnVehRenidPV(playerid, pid, model, color1, color2, cost, Float:x, Float:y, Float:z, Float:a, rental)
{
	new i = Iter_Free(PVehicles);
	new renid = pData[playerid][pGetRENID];
	
	pvData[i][cID] = cache_insert_id();
	pvData[i][cOwner] = pid;
	pvData[i][cModel] = model;
	pvData[i][cColor1] = color1;
	pvData[i][cColor2] = color2;
	pvData[i][cPaintJob] = -1;
	pvData[i][cNeon] = 0;
	pvData[i][cTogNeon] = 0;
	pvData[i][cLocked] = 0;
	pvData[i][cInsu] = 3;
	pvData[i][cClaim] = 0;
	pvData[i][cClaimTime] = 0;
	pvData[i][cTicket] = 0;
	pvData[i][cPrice] = cost;
	pvData[i][cHealth] = 2000;
	pvData[i][cFuel] = 1000;
	format(pvData[i][cPlate], 16, "None");
	pvData[i][cPlateTime] = 0;
	pvData[i][cPosX] = x;
	pvData[i][cPosY] = y;
	pvData[i][cPosZ] = z;
	pvData[i][cPosA] = a;
	pvData[i][cInt] = 0;
	pvData[i][cVw] = 0;
	pvData[i][cLumber] = -1;
	pvData[i][cMetal] = 0;
	pvData[i][cCoal] = 0;
	pvData[i][cProduct] = 0;
	pvData[i][cComponent] = 0;
	pvData[i][cMoney] = 0;
	pvData[i][cGasOil] = 0;
	pvData[i][cRent] = rental;

	for(new j = 0; j < 17; j++)
		pvData[i][cMod][j] = 0;

	Iter_Add(PVehicles, i);
	OnPlayerVehicleRespawn(i);

	SetPlayerRaceCheckpoint(playerid, 1, x, y, z, 0.0, 0.0, 0.0, 3.5);
	Servers(playerid, "Anda telah menyewa kendaraan selama 1 hari dengan harga %s model %s(%d)", FormatMoney(rnData[renid][rPrice]), GetVehicleModelName(model), model);
	Info(playerid, "Pergi menuju checkpoint untuk mengambil kendaraan yang sudah disewa");

	new Float:PX, Float:PY, Float:PZ;
	GetPlayerPos(playerid, PX, PY, PZ);
	SetPlayerPos(playerid, PX, PY, PZ+0.5);

	pData[playerid][pGetRENID] = -1;
	return 1;
}