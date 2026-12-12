//----------[ Faction Uniform / Locker Integration ]----------
// Dynamic faction uniforms are stored per faction. Model preview uses mSelection.inc.

#define MAX_FACTION_SKINS 312
#define MAX_FACTION_SKIN_LABEL 33
#define FACTION_SKIN_PAGE_SIZE 45

#define DIALOG_FACTION_SKIN_MAIN 31200
#define DIALOG_FACTION_SKIN_ADD_ID 31201
#define DIALOG_FACTION_SKIN_ADD_LABEL 31202
#define DIALOG_FACTION_SKIN_REMOVE 31203
#define DIALOG_FACTION_SKIN_ORDER 31204
#define DIALOG_FACTION_SKIN_LIST 31206
#define DIALOG_FACTION_SKIN_LOCKER 31205

new gFactionSkinCount[MAX_FACTION_ID + 1];
new gFactionSkinID[MAX_FACTION_ID + 1][MAX_FACTION_SKINS];
new gFactionSkinLabel[MAX_FACTION_ID + 1][MAX_FACTION_SKINS][MAX_FACTION_SKIN_LABEL];

stock FactionSkin_Find(factionid, skinid)
{
    if (factionid < 1 || factionid > MAX_FACTION_ID) return -1;
    for (new i = 0; i < gFactionSkinCount[factionid]; i++)
        if (gFactionSkinID[factionid][i] == skinid) return i;
    return -1;
}

stock FactionSkin_Reload()
{
    for (new factionid = 0; factionid <= MAX_FACTION_ID; factionid++)
        gFactionSkinCount[factionid] = 0;
    mysql_tquery(g_SQL,
        "SELECT faction_id, skin_id, label FROM faction_uniforms ORDER BY faction_id, sort_order, uniform_id",
        "FactionSkin_OnLoaded");
    return 1;
}

stock FactionSkin_Init()
{
    FactionSkin_Reload();
    return 1;
}

function FactionSkin_OnLoaded()
{
    new rows = cache_num_rows();
    for (new row = 0; row < rows; row++)
    {
        new factionid, skinid, index;
        new label[MAX_FACTION_SKIN_LABEL];
        cache_get_value_name_int(row, "faction_id", factionid);
        cache_get_value_name_int(row, "skin_id", skinid);
        cache_get_value_name(row, "label", label, sizeof(label));
        if (factionid < 1 || factionid > MAX_FACTION_ID || skinid < 0 || skinid > 311) continue;
        if (gFactionSkinCount[factionid] >= MAX_FACTION_SKINS) continue;
        if (FactionSkin_Find(factionid, skinid) != -1) continue;
        index = gFactionSkinCount[factionid]++;
        gFactionSkinID[factionid][index] = skinid;
        format(gFactionSkinLabel[factionid][index], MAX_FACTION_SKIN_LABEL, "%s", label);
    }
    printf("[Faction Uniform] Loaded uniform lists.");
    return 1;
}

stock FactionSkin_ShowAdminMenu(playerid, factionid)
{
    if (pData[playerid][pAdmin] < 5) return PermissionError(playerid);
    if (!FactionCore_IsKnown(factionid)) return Error(playerid, "Faction ID tidak ditemukan.");
    SetPVarInt(playerid, "FactionSkinAdminFaction", factionid);
    new title[96], factionName[MAX_FACTION_NAME];
    FactionCore_GetName(factionid, factionName, sizeof(factionName));
    format(title, sizeof(title), "%s - Skin Catalog", factionName);
    ShowPlayerDialog(playerid, DIALOG_FACTION_SKIN_MAIN, DIALOG_STYLE_LIST, title,
        "Daftar Skin\nTambah Skin\nHapus Skin\nAtur Urutan\nPreview Visual (3D)", "Pilih", "Tutup");
    return 1;
}

stock FactionSkin_ShowList(playerid, factionid)
{
    new list[4096], line[96], count = gFactionSkinCount[factionid];
    format(list, sizeof(list), "Skin ID\tLabel\n");
    if (!count) strcat(list, "-\tBelum ada uniform", sizeof(list));
    else
    {
        new page = GetPVarInt(playerid, "FactionSkinListPage");
        new start = page * FACTION_SKIN_PAGE_SIZE;
        if (start >= count)
        {
            page = 0;
            start = 0;
            SetPVarInt(playerid, "FactionSkinListPage", 0);
        }
        new finish = start + FACTION_SKIN_PAGE_SIZE;
        if (finish > count) finish = count;
        for (new i = start; i < finish; i++)
        {
            format(line, sizeof(line), "%d\t%s\n", gFactionSkinID[factionid][i], gFactionSkinLabel[factionid][i]);
            strcat(list, line, sizeof(list));
        }
    }
    new title[96], factionName[MAX_FACTION_NAME];
    FactionCore_GetName(factionid, factionName, sizeof(factionName));
    format(title, sizeof(title), "%s Uniforms (%d)", factionName, count);
    ShowPlayerDialog(playerid, DIALOG_FACTION_SKIN_LIST, DIALOG_STYLE_MSGBOX,
        title, list, "Halaman Berikut", "Kembali");
    return 1;
}

stock FactionSkin_ShowAdminPreview(playerid, factionid)
{
    if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
    if (!FactionCore_IsKnown(factionid)) return Error(playerid, "Faction ID tidak ditemukan.");
    new models[312];
    for (new i = 0; i < 312; i++) models[i] = i;
    SetPVarInt(playerid, "FactionSkinPreviewFaction", factionid);
    SetPVarInt(playerid, "FactionSkinAdminPreview", 1);
    new factionName[MAX_FACTION_NAME], title[96];
    FactionCore_GetName(factionid, factionName, sizeof(factionName));
    format(title, sizeof(title), "%s - Skin Preview", factionName);
    ShowModelSelectionMenuEx(playerid, models, sizeof(models), title, factionid);
    return 1;
}

stock FactionSkin_ShowPreview(playerid, factionid)
{
    if (!FactionCore_IsEnabled(factionid) || pData[playerid][pFaction] != factionid)
        return Error(playerid, "Uniform hanya dapat digunakan oleh anggota faction sendiri.");
    if (!FactionRank_HasPermission(playerid, "equipment.skin.tier3"))
        return Error(playerid, "Rank Anda tidak memiliki permission equipment.skin.tier3.");
    new count = gFactionSkinCount[factionid];
    if (count <= 0) return Error(playerid, "Belum ada uniform yang tersedia di locker faction ini.");
    new models[MAX_FACTION_SKINS];
    for (new i = 0; i < count; i++) models[i] = gFactionSkinID[factionid][i];
    SetPVarInt(playerid, "FactionSkinPreviewFaction", factionid);
    ShowModelSelectionMenuEx(playerid, models, count, "Faction Uniform Preview", factionid);
    return 1;
}

CMD:editfaction(playerid, params[])
{
    new factionid, section[24], next[128];
    if (pData[playerid][pAdmin] < 4) return PermissionError(playerid);
    if (sscanf(params, "ds[24]S()[128]", factionid, section, next))
        return Usage(playerid, "/editfaction [factionid] [name/color/type/point/rank/paycheck/skin/vehicle]");
    if (!FactionCore_IsKnown(factionid))
        return Error(playerid, "Faction ID tidak ditemukan.");

    if (!strcmp(section, "name", true))
        return FactionCore_EditName(playerid, factionid, next);
    if (!strcmp(section, "color", true))
        return FactionCore_EditColor(playerid, factionid, next);
    if (!strcmp(section, "type", true))
        return FactionCore_EditType(playerid, factionid, next);
    if (!strcmp(section, "point", true))
        return FactionPoint_ShowList(playerid, factionid);
    if (!strcmp(section, "rank", true))
        return FactionRank_ShowMenu(playerid, factionid);
    if (!strcmp(section, "paycheck", true))
        return FactionPayroll_Edit(playerid, factionid, next);
    if (!strcmp(section, "skin", true))
        return FactionSkin_ShowAdminMenu(playerid, factionid);
    if (!strcmp(section, "vehicle", true))
        return FactionVehicle_ShowAdminList(playerid, factionid);

    return Usage(playerid, "Subcommand tersedia: name, color, type, point, rank, paycheck, skin, vehicle.");
}

stock FactionSkin_DialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (dialogid == DIALOG_LOCKERSAPD || dialogid == DIALOG_LOCKERSAGS ||
        dialogid == DIALOG_LOCKERSAMD || dialogid == DIALOG_LOCKERSANEW ||
        dialogid == DIALOG_LOCKERSACF)
    {
        if (!response) return 0;
        new uniformItem = (dialogid == DIALOG_LOCKERSAPD) ? 6 : 5;
        if (listitem != uniformItem) return 0;
        return FactionSkin_ShowPreview(playerid, pData[playerid][pFaction]);
    }

    if (dialogid == DIALOG_FACTION_SKIN_LOCKER)
    {
        if (response && listitem == 0)
            return FactionSkin_ShowPreview(playerid, pData[playerid][pFaction]);
        return 1;
    }

    if (dialogid == DIALOG_FACTION_SKIN_LIST)
    {
        new listFaction = GetPVarInt(playerid, "FactionSkinAdminFaction");
        if (pData[playerid][pAdmin] < 4 || !FactionCore_IsKnown(listFaction)) return 1;
        if (!response) return FactionSkin_ShowAdminMenu(playerid, listFaction);
        new nextPage = GetPVarInt(playerid, "FactionSkinListPage") + 1;
        if (nextPage * FACTION_SKIN_PAGE_SIZE >= gFactionSkinCount[listFaction]) nextPage = 0;
        SetPVarInt(playerid, "FactionSkinListPage", nextPage);
        return FactionSkin_ShowList(playerid, listFaction);
    }

    if (dialogid < DIALOG_FACTION_SKIN_MAIN || dialogid > DIALOG_FACTION_SKIN_ORDER)
        return 0;

    new factionid = GetPVarInt(playerid, "FactionSkinAdminFaction");
    if (pData[playerid][pAdmin] < 4 || !FactionCore_IsKnown(factionid)) return 1;

    if (dialogid == DIALOG_FACTION_SKIN_MAIN)
    {
        if (!response) return 1;
        switch (listitem)
        {
            case 0:
            {
                SetPVarInt(playerid, "FactionSkinListPage", 0);
                return FactionSkin_ShowList(playerid, factionid);
            }
            case 1:
                return ShowPlayerDialog(playerid, DIALOG_FACTION_SKIN_ADD_ID, DIALOG_STYLE_INPUT,
                    "Tambah Uniform", "Masukkan Skin ID SA-MP (0-311):", "Lanjut", "Batal");
            case 2:
                return ShowPlayerDialog(playerid, DIALOG_FACTION_SKIN_REMOVE, DIALOG_STYLE_INPUT,
                    "Hapus Uniform", "Masukkan Skin ID yang ingin dihapus:", "Hapus", "Batal");
            case 3:
                return ShowPlayerDialog(playerid, DIALOG_FACTION_SKIN_ORDER, DIALOG_STYLE_INPUT,
                    "Atur Urutan Skin", "Masukkan: [skinid] [urutan]", "Simpan", "Batal");
            case 4:
                return FactionSkin_ShowAdminPreview(playerid, factionid);
        }
        return 1;
    }
    if (dialogid == DIALOG_FACTION_SKIN_ADD_ID)
    {
        if (!response) return FactionSkin_ShowAdminMenu(playerid, factionid);
        new skinid;
        if (sscanf(inputtext, "d", skinid) || skinid < 0 || skinid > 311)
            return Error(playerid, "Skin ID harus berada pada rentang 0-311.");
        if (FactionSkin_Find(factionid, skinid) != -1)
            return Error(playerid, "Skin tersebut sudah terdaftar di faction ini.");
        SetPVarInt(playerid, "FactionSkinPendingID", skinid);
        return ShowPlayerDialog(playerid, DIALOG_FACTION_SKIN_ADD_LABEL, DIALOG_STYLE_INPUT,
            "Label Uniform", "Masukkan label uniform (opsional, kosongkan jika tidak perlu):", "Simpan", "Batal");
    }
    if (dialogid == DIALOG_FACTION_SKIN_ADD_LABEL)
    {
        if (!response) return FactionSkin_ShowAdminMenu(playerid, factionid);
        new skinid = GetPVarInt(playerid, "FactionSkinPendingID");
        if (skinid < 0 || skinid > 311 || FactionSkin_Find(factionid, skinid) != -1)
            return Error(playerid, "Data skin tidak valid atau sudah terdaftar.");
        if (strlen(inputtext) > 32)
            return Error(playerid, "Label uniform maksimal 32 karakter.");
        new query[256];
        mysql_format(g_SQL, query, sizeof(query),
            "INSERT INTO faction_uniforms (faction_id, skin_id, label, sort_order) SELECT %d, %d, '%e', COALESCE(MAX(sort_order), 0) + 1 FROM faction_uniforms WHERE faction_id = %d",
            factionid, skinid, inputtext, factionid);
        mysql_tquery(g_SQL, query, "FactionSkin_AddDone", "iii", playerid, factionid, skinid);
        DeletePVar(playerid, "FactionSkinPendingID");
        return 1;
    }
    if (dialogid == DIALOG_FACTION_SKIN_REMOVE)
    {
        if (!response) return FactionSkin_ShowAdminMenu(playerid, factionid);
        new skinid;
        if (sscanf(inputtext, "d", skinid) || FactionSkin_Find(factionid, skinid) == -1)
            return Error(playerid, "Skin ID tidak ditemukan pada faction ini.");
        new query[192];
        mysql_format(g_SQL, query, sizeof(query),
            "DELETE FROM faction_uniforms WHERE faction_id = %d AND skin_id = %d", factionid, skinid);
        mysql_tquery(g_SQL, query, "FactionSkin_RemoveDone", "iii", playerid, factionid, skinid);
        return 1;
    }
    if (dialogid == DIALOG_FACTION_SKIN_ORDER)
    {
        if (!response) return FactionSkin_ShowAdminMenu(playerid, factionid);
        new skinid, order;
        if (sscanf(inputtext, "dd", skinid, order) || order < 1 || order > 10000 ||
            FactionSkin_Find(factionid, skinid) == -1)
            return Error(playerid, "Format tidak valid. Gunakan skinid dan urutan 1-10000.");
        new query[192];
        mysql_format(g_SQL, query, sizeof(query),
            "UPDATE faction_uniforms SET sort_order = %d WHERE faction_id = %d AND skin_id = %d",
            order, factionid, skinid);
        mysql_tquery(g_SQL, query, "FactionSkin_OrderDone", "ii", playerid, factionid);
        return 1;
    }
    return 1;
}

function FactionSkin_AddDone(playerid, factionid, skinid)
{
    if (cache_affected_rows() < 1)
    {
        if (IsPlayerConnected(playerid)) Error(playerid, "Uniform gagal ditambahkan; periksa apakah Skin ID duplikat.");
        return 1;
    }
    FactionSkin_Reload();
    if (IsPlayerConnected(playerid))
    {
        new factionName[MAX_FACTION_NAME];
        FactionCore_GetName(factionid, factionName, sizeof(factionName));
        Servers(playerid, "Uniform skin %d berhasil ditambahkan ke faction %s.", skinid, factionName);
        FactionSkin_ShowAdminMenu(playerid, factionid);
    }
    return 1;
}

function FactionSkin_RemoveDone(playerid, factionid, skinid)
{
    if (cache_affected_rows() < 1)
    {
        if (IsPlayerConnected(playerid)) Error(playerid, "Uniform tidak ditemukan atau gagal dihapus.");
        return 1;
    }
    FactionSkin_Reload();
    if (IsPlayerConnected(playerid))
    {
        new factionName[MAX_FACTION_NAME];
        FactionCore_GetName(factionid, factionName, sizeof(factionName));
        Servers(playerid, "Uniform skin %d berhasil dihapus dari faction %s.", skinid, factionName);
        FactionSkin_ShowAdminMenu(playerid, factionid);
    }
    return 1;
}

function FactionSkin_OrderDone(playerid, factionid)
{
    FactionSkin_Reload();
    if (IsPlayerConnected(playerid))
    {
        new factionName[MAX_FACTION_NAME];
        FactionCore_GetName(factionid, factionName, sizeof(factionName));
        Servers(playerid, "Urutan uniform faction %s berhasil diperbarui.", factionName);
        FactionSkin_ShowAdminMenu(playerid, factionid);
    }
    return 1;
}

public OnPlayerModelSelectionEx(playerid, response, extraid, modelid)
{
    new adminPreview = GetPVarInt(playerid, "FactionSkinAdminPreview");
    if (!response)
    {
        DeletePVar(playerid, "FactionSkinPreviewFaction");
        DeletePVar(playerid, "FactionSkinAdminPreview");
        if (adminPreview && IsPlayerConnected(playerid) && pData[playerid][pAdmin] >= 4 &&
            FactionCore_IsKnown(extraid))
            return FactionSkin_ShowAdminMenu(playerid, extraid);
        return 1;
    }
    new factionid = extraid;
    if (adminPreview)
    {
        DeletePVar(playerid, "FactionSkinPreviewFaction");
        DeletePVar(playerid, "FactionSkinAdminPreview");
        if (!IsPlayerConnected(playerid) || pData[playerid][pAdmin] < 4 ||
            !FactionCore_IsKnown(factionid))
            return 1;
        return FactionSkin_ShowAdminMenu(playerid, factionid);
    }
    if (!IsPlayerConnected(playerid) || !FactionCore_IsEnabled(factionid) ||
        pData[playerid][pFaction] != factionid ||
        GetPVarInt(playerid, "FactionSkinPreviewFaction") != factionid)
        return 1;
    if (!FactionRank_HasPermission(playerid, "equipment.skin.tier3"))
        return Error(playerid, "Rank Anda tidak memiliki permission equipment.skin.tier3.");
    if (FactionSkin_Find(factionid, modelid) == -1)
        return Error(playerid, "Uniform tidak lagi tersedia untuk faction Anda.");
    SetPlayerSkin(playerid, modelid);
    pData[playerid][pFacSkin] = modelid;
    DeletePVar(playerid, "FactionSkinPreviewFaction");
    SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, "* %s mengganti seragam faction melalui locker", ReturnName(playerid));
    return 1;
}
