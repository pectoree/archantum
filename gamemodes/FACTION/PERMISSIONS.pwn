// Faction permission tier manager.
#define FP_TIERS 31020
#define FP_TIER_ACTIONS 31021
#define FP_TIER_NAME 31022
#define FP_RANKS 31023
#define FP_PERMS 31024
#define FP_TIER_DELETE_CONFIRM 31025

#define FP_MAX_TIERS 24
#define FP_MAX_RANKS 24
#define FP_MAX_PERMS 64

new FP_Faction[MAX_PLAYERS];
new FP_FactionType[MAX_PLAYERS][12];
new FP_PlayerDbId[MAX_PLAYERS];
new FP_TierCount[MAX_PLAYERS];
new FP_TierIds[MAX_PLAYERS][FP_MAX_TIERS];
new FP_TierNames[MAX_PLAYERS][FP_MAX_TIERS][32];
new FP_RankCount[MAX_PLAYERS];
new FP_RankLevels[MAX_PLAYERS][FP_MAX_RANKS];
new FP_PermCount[MAX_PLAYERS];
new FP_PermKeys[MAX_PLAYERS][FP_MAX_PERMS][48];
new FP_CurrentTier[MAX_PLAYERS];
new FP_RankTarget[MAX_PLAYERS];
new FP_Query[2048];

stock FactionPerm_ShowTiers(playerid)
{
    return FactionPerm_ShowTiersForFaction(playerid,pData[playerid][pFaction]);
}
stock FactionPerm_ShowTiersForFaction(playerid,factionid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||factionid<1)
        return Error(playerid,"Faction permission tidak valid.");
    if(pData[playerid][pAdmin]<5&&pData[playerid][pFaction]!=factionid)
        return Error(playerid,"Kamu bukan anggota faction yang akan diedit.");
    FP_Faction[playerid]=factionid;
    FP_PlayerDbId[playerid]=pData[playerid][pID];
    if(pData[playerid][pAdmin]>=5)
    {
        mysql_format(g_SQL,FP_Query,sizeof(FP_Query),
            "SELECT type FROM factions WHERE id=%d AND is_active=1 LIMIT 1",factionid);
        mysql_tquery(g_SQL,FP_Query,"FP_OnAdminFactionAccess","dd",playerid,FP_PlayerDbId[playerid]);
    }
    else
    {
        mysql_format(g_SQL,FP_Query,sizeof(FP_Query),
            "SELECT f.type,Faction_HasPermission(f.id,%d,'rank.manage') AS allowed FROM factions f WHERE f.id=%d AND f.is_active=1 LIMIT 1",
            pData[playerid][pFactionRank],factionid);
        mysql_tquery(g_SQL,FP_Query,"FP_OnAccess","dd",playerid,FP_PlayerDbId[playerid]);
    }
    return 1;
}
forward FP_OnAdminFactionAccess(playerid,playerdbid);
public FP_OnAdminFactionAccess(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||FP_PlayerDbId[playerid]!=playerdbid||
        pData[playerid][pAdmin]<5) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows())
        return Error(playerid,"Faction tujuan tidak ditemukan atau sudah nonaktif.");
    cache_get_value_name(0,"type",FP_FactionType[playerid],sizeof(FP_FactionType[]));
    return FactionPerm_LoadTierList(playerid,playerdbid);
}
stock FactionPerm_LoadTierList(playerid,playerdbid)
{
    mysql_format(g_SQL,FP_Query,sizeof(FP_Query),
        "SELECT t.id,t.tier_name FROM faction_permission_tiers t WHERE t.faction_id=%d AND (%d>=5 OR NOT EXISTS(SELECT 1 FROM faction_ranks r WHERE r.faction_id=t.faction_id AND r.permission_tier_id=t.id AND r.rank_level>=%d)) ORDER BY t.sort_order,t.id LIMIT %d",
        FP_Faction[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank],FP_MAX_TIERS);
    mysql_tquery(g_SQL,FP_Query,"FP_OnTiers","dd",playerid,playerdbid);
    return 1;
}
forward FP_OnAccess(playerid,playerdbid);
public FP_OnAccess(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||FP_PlayerDbId[playerid]!=playerdbid||
        (pData[playerid][pAdmin]<5&&pData[playerid][pFaction]!=FP_Faction[playerid])) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows()) return Error(playerid,"Gagal memeriksa akses rank.manage atau faction tidak aktif.");
    cache_get_value_name(0,"type",FP_FactionType[playerid],sizeof(FP_FactionType[]));
    new allowed;
    cache_get_value_name_int(0,"allowed",allowed);
    if(!allowed) return Error(playerid,"Permission rank.manage diperlukan untuk mengatur tier faction.");
    return FactionPerm_LoadTierList(playerid,playerdbid);
}
forward FP_OnTiers(playerid,playerdbid);
public FP_OnTiers(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||FP_PlayerDbId[playerid]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat permission tiers faction.");
    new rows=cache_num_rows(),list[2048],line[96];
    FP_TierCount[playerid]=0;
    format(list,sizeof(list),"TIER\tID\n");
    for(new i;i<rows&&i<FP_MAX_TIERS;i++)
    {
        cache_get_value_name_int(i,"id",FP_TierIds[playerid][i]);
        cache_get_value_name(i,"tier_name",FP_TierNames[playerid][i],32);
        format(line,sizeof(line),"%s\t%d\n",FP_TierNames[playerid][i],FP_TierIds[playerid][i]);
        strcat(list,line,sizeof(list));
        FP_TierCount[playerid]++;
    }
    strcat(list,"NEW\tCreate Tier\n");
    return ShowPlayerDialog(playerid,FP_TIERS,DIALOG_STYLE_TABLIST_HEADERS,"Faction Permission Tiers",list,"Select","Close");
}
stock FP_ShowTierActions(playerid)
{
    new title[72];
    format(title,sizeof(title),"Permission Tier - %s",FP_TierNames[playerid][GetPVarInt(playerid,"FP_TIER_INDEX")]);
    return ShowPlayerDialog(playerid,FP_TIER_ACTIONS,DIALOG_STYLE_LIST,title,
        "Rename Tier\nAssign Ranks\nManage Permissions\nDelete Tier","Select","Back");
}
stock FP_ShowRankList(playerid)
{
    mysql_format(g_SQL,FP_Query,sizeof(FP_Query),
        "SELECT rank_level,rank_name,COALESCE(permission_tier_id,0) AS tier_id FROM faction_ranks WHERE faction_id=%d AND (%d>=5 OR rank_level<%d) ORDER BY rank_level LIMIT %d",
        FP_Faction[playerid],pData[playerid][pAdmin],pData[playerid][pFactionRank],FP_MAX_RANKS);
    mysql_tquery(g_SQL,FP_Query,"FP_OnRanks","dd",playerid,FP_PlayerDbId[playerid]);
    return 1;
}
forward FP_OnRanks(playerid,playerdbid);
public FP_OnRanks(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||FP_PlayerDbId[playerid]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat rank faction.");
    new list[2048],line[128],rankname[32];
    FP_RankCount[playerid]=0;
    format(list,sizeof(list),"LEVEL\tRANK\tTIER\n");
    for(new i;i<cache_num_rows()&&i<FP_MAX_RANKS;i++)
    {
        new level,tierid;
        cache_get_value_name_int(i,"rank_level",level);
        cache_get_value_name_int(i,"tier_id",tierid);
        cache_get_value_name(i,"rank_name",rankname,sizeof(rankname));
        FP_RankLevels[playerid][i]=level;
        FP_RankCount[playerid]++;
        format(line,sizeof(line),"%d\t%s\t%s\n",level,rankname,tierid==FP_CurrentTier[playerid]?"THIS TIER":(tierid>0?"ASSIGNED":"NONE"));
        strcat(list,line,sizeof(list));
    }
    if(!FP_RankCount[playerid]) return Error(playerid,"Belum ada rank faction.");
    return ShowPlayerDialog(playerid,FP_RANKS,DIALOG_STYLE_TABLIST_HEADERS,"Assign Tier to Rank",list,"Assign","Back");
}
forward FP_ShowPermissions(playerid);
stock FactionPerm_ShowRankPermissions(playerid,factionid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||factionid<1||
        ranklevel<1||ranklevel>20) return Error(playerid,"Rank permission tidak valid.");
    if(pData[playerid][pAdmin]<5)
    {
        if(pData[playerid][pFaction]!=factionid)
            return Error(playerid,"Kamu bukan anggota faction yang akan diedit.");
        if(ranklevel>=pData[playerid][pFactionRank])
            return Error(playerid,"Rank permission hanya dapat diatur untuk rank di bawah rank kamu.");
    }
    FP_Faction[playerid]=factionid;
    FP_PlayerDbId[playerid]=pData[playerid][pID];
    FP_RankTarget[playerid]=ranklevel;
    mysql_format(g_SQL,FP_Query,sizeof(FP_Query),
        "SELECT COALESCE(r.permission_tier_id,0) AS tier_id,f.type FROM faction_ranks r JOIN factions f ON f.id=r.faction_id WHERE r.faction_id=%d AND r.rank_level=%d AND f.is_active=1 LIMIT 1",
        factionid,ranklevel);
    mysql_tquery(g_SQL,FP_Query,"FP_OnRankPermissionsReady","ddd",
        playerid,FP_PlayerDbId[playerid],ranklevel);
    return 1;
}
forward FP_OnRankPermissionsReady(playerid,playerdbid,ranklevel);
public FP_OnRankPermissionsReady(playerid,playerdbid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||FP_PlayerDbId[playerid]!=playerdbid||
        FP_RankTarget[playerid]!=ranklevel) return 1;
    if(mysql_errno(g_SQL)||!cache_num_rows())
        return Error(playerid,"Rank tidak ditemukan atau permission tier gagal dibaca.");
    cache_get_value_name_int(0,"tier_id",FP_CurrentTier[playerid]);
    cache_get_value_name(0,"type",FP_FactionType[playerid],sizeof(FP_FactionType[]));
    if(FP_CurrentTier[playerid]<1)
        return Error(playerid,"Rank ini belum memiliki permission tier. Gunakan Set Permission Tier terlebih dahulu.");
    SetPVarInt(playerid,"FP_RETURN_RANK_ACTION",1);
    SetPVarInt(playerid,"FP_RETURN_RANK_ACTION_LEVEL",ranklevel);
    return FP_ShowPermissions(playerid);
}
new const FP_DefaultPermKeys[][48] =
{
    "management.access",
    "member.manage",
    "finance.manage",
    "rank.manage",
    "logs.view",
    "logs.clear",
    "service.manage",
    "service.points.manage",
    "service.staff",
    "locker.manage",
    "locker.access",
    "locker.duty",
    "locker.uniform",
    "locker.weapon",
    "locker.armor",
    "locker.medical",
    "locker.items",
    "vehicle.manage",
    "vehicle.access",
    "vehicle.repair",
    "point.manage",
    "table.manage",
    "storage.manage",
    "locker.category.manage",
    "weapon.manage",
    "armor.manage",
    "arrest.use",
    "service.weapon_license",
    "service.driver_license",
    "service.lumber_license",
    "service.truck_license",
    "service.vehicle_plate",
    "service.criminal_clearance",
    "service.arch_id_card",
    "service.sell_house",
    "service.sell_business",
    "service.sell_workshop",
    "service.health_certificate",
    "service.medicine",
    "service.antidepressant",
    "service.bandage",
    "service.advertisement",
    "service.broadcast_toggle",
    "service.broadcast_send",
    "service.guest_invite",
    "service.guest_remove",
    "service.live_broadcast",
    "service.restaurant_food"
};

stock FP_IsServicePerm(playerid,const key[])
{
    if(!strcmp(key,"service.points.manage",true)) return 1;
    if(!strcmp(key,"service.manage",true))
        return !strcmp(FP_FactionType[playerid],"GOV",true);
    if(!strcmp(key,"service.staff",true))
        return !strcmp(FP_FactionType[playerid],"PD",true)||
            !strcmp(FP_FactionType[playerid],"GOV",true)||
            !strcmp(FP_FactionType[playerid],"MD",true)||
            !strcmp(FP_FactionType[playerid],"NEWS",true)||
            !strcmp(FP_FactionType[playerid],"RESTO",true)||
            !strcmp(FP_FactionType[playerid],"SACF",true);
    if(!strcmp(FP_FactionType[playerid],"PD",true))
    {
        return !strcmp(key,"service.weapon_license",true)||
            !strcmp(key,"service.driver_license",true)||
            !strcmp(key,"service.lumber_license",true)||
            !strcmp(key,"service.truck_license",true)||
            !strcmp(key,"service.vehicle_plate",true)||
            !strcmp(key,"service.criminal_clearance",true);
    }
    if(!strcmp(FP_FactionType[playerid],"GOV",true))
        return !strcmp(key,"service.arch_id_card",true)||
            !strcmp(key,"service.sell_house",true)||
            !strcmp(key,"service.sell_business",true)||
            !strcmp(key,"service.sell_workshop",true);
    if(!strcmp(FP_FactionType[playerid],"MD",true))
        return !strcmp(key,"service.health_certificate",true)||
            !strcmp(key,"service.medicine",true)||
            !strcmp(key,"service.antidepressant",true)||
            !strcmp(key,"service.bandage",true);
    if(!strcmp(FP_FactionType[playerid],"NEWS",true))
        return !strcmp(key,"service.advertisement",true)||
            !strcmp(key,"service.broadcast_toggle",true)||
            !strcmp(key,"service.broadcast_send",true)||
            !strcmp(key,"service.guest_invite",true)||
            !strcmp(key,"service.guest_remove",true)||
            !strcmp(key,"service.live_broadcast",true);
    if(!strcmp(FP_FactionType[playerid],"RESTO",true)||!strcmp(FP_FactionType[playerid],"SACF",true))
        return !strcmp(key,"service.restaurant_food",true);
    return 0;
}
stock FP_PermissionDescription(const key[],description[],size)
{
    if(!strcmp(key,"management.access",true)) format(description,size,"Akses Management Locker faction.");
    else if(!strcmp(key,"member.manage",true)) format(description,size,"Melihat anggota; mengatur rank, reset duty, dan keanggotaan.");
    else if(!strcmp(key,"finance.manage",true)) format(description,size,"Mengelola invoice, kas, dan transaksi keuangan faction.");
    else if(!strcmp(key,"rank.manage",true)) format(description,size,"Mengubah nama rank serta mengatur tier permission rank bawahan.");
    else if(!strcmp(key,"logs.view",true)) format(description,size,"Melihat riwayat aktivitas dan keuangan faction.");
    else if(!strcmp(key,"logs.clear",true)) format(description,size,"Menghapus riwayat faction berdasarkan kategori dan mencatat audit penghapusan.");
    else if(!strcmp(key,"service.manage",true)) format(description,size,"Mengatur harga layanan publik faction GOV.");
    else if(!strcmp(key,"service.points.manage",true)) format(description,size,"Mengatur reward service points untuk setiap layanan faction.");
    else if(!strcmp(key,"service.staff",true)) format(description,size,"Membuka menu petugas layanan saat On Duty.");
    else if(!strcmp(key,"locker.manage",true)) format(description,size,"Mengatur uniform locker dan skin berdasarkan rank.");
    else if(!strcmp(key,"locker.access",true)) format(description,size,"Membuka dan menggunakan faction locker.");
    else if(!strcmp(key,"locker.duty",true)) format(description,size,"Mengubah status On Duty dan Off Duty.");
    else if(!strcmp(key,"locker.uniform",true)) format(description,size,"Memilih uniform resmi faction.");
    else if(!strcmp(key,"locker.weapon",true)) format(description,size,"Mengambil senjata yang diizinkan dari locker.");
    else if(!strcmp(key,"locker.armor",true)) format(description,size,"Mengambil armor dari stok faction.");
    else if(!strcmp(key,"locker.medical",true)) format(description,size,"Mengakses perlengkapan medis pada locker.");
    else if(!strcmp(key,"locker.items",true)) format(description,size,"Menyimpan item inventory ke faction storage.");
    else if(!strcmp(key,"vehicle.manage",true)) format(description,size,"Mengelola kendaraan dan aset garage faction.");
    else if(!strcmp(key,"vehicle.access",true)) format(description,size,"Mengambil dan menggunakan kendaraan faction.");
    else if(!strcmp(key,"vehicle.repair",true)) format(description,size,"Memperbaiki kendaraan faction di titik resmi.");
    else if(!strcmp(key,"point.manage",true)) format(description,size,"Membuat, memindahkan, dan menghapus faction point.");
    else if(!strcmp(key,"table.manage",true)) format(description,size,"Mengatur output table, resep, dan bahan yang dibutuhkan.");
    else if(!strcmp(key,"storage.manage",true)) format(description,size,"Menambah dan mengaktifkan item pada katalog storage faction.");
    else if(!strcmp(key,"locker.category.manage",true)) format(description,size,"Mengaktifkan atau menonaktifkan kategori pengambilan locker.");
    else if(!strcmp(key,"weapon.manage",true)) format(description,size,"Mengatur daftar senjata dan jumlah amunisi faction.");
    else if(!strcmp(key,"armor.manage",true)) format(description,size,"Mengatur stok dan jumlah armor faction.");
    else if(!strcmp(key,"arrest.use",true)) format(description,size,"Menggunakan sistem penangkapan dan booking faction.");
    else if(!strcmp(key,"service.weapon_license",true)) format(description,size,"Menerbitkan lisensi senjata melalui layanan PD.");
    else if(!strcmp(key,"service.driver_license",true)) format(description,size,"Menerbitkan SIM dasar melalui layanan PD.");
    else if(!strcmp(key,"service.lumber_license",true)) format(description,size,"Menerbitkan lisensi lumber melalui layanan PD.");
    else if(!strcmp(key,"service.truck_license",true)) format(description,size,"Menerbitkan lisensi pengemudi komersial melalui layanan PD.");
    else if(!strcmp(key,"service.vehicle_plate",true)) format(description,size,"Menerbitkan atau mengelola plat kendaraan melalui layanan PD.");
    else if(!strcmp(key,"service.criminal_clearance",true)) format(description,size,"Menerbitkan surat keterangan kepolisian melalui layanan PD.");
    else if(!strcmp(key,"service.arch_id_card",true)) format(description,size,"Menerbitkan Arch ID melalui layanan Government.");
    else if(!strcmp(key,"service.sell_house",true)) format(description,size,"Memproses pembelian kembali rumah melalui Government.");
    else if(!strcmp(key,"service.sell_business",true)) format(description,size,"Memproses pembelian kembali bisnis melalui Government.");
    else if(!strcmp(key,"service.sell_workshop",true)) format(description,size,"Memproses pembelian kembali workshop melalui Government.");
    else if(!strcmp(key,"service.health_certificate",true)) format(description,size,"Menerbitkan sertifikat kesehatan melalui layanan MD.");
    else if(!strcmp(key,"service.medicine",true)) format(description,size,"Memberikan obat melalui layanan MD.");
    else if(!strcmp(key,"service.antidepressant",true)) format(description,size,"Memberikan antidepressant melalui layanan MD.");
    else if(!strcmp(key,"service.bandage",true)) format(description,size,"Memberikan perban melalui layanan MD.");
    else if(!strcmp(key,"service.advertisement",true)) format(description,size,"Mengelola layanan iklan NEWS.");
    else if(!strcmp(key,"service.broadcast_toggle",true)) format(description,size,"Memulai dan menghentikan siaran NEWS.");
    else if(!strcmp(key,"service.broadcast_send",true)) format(description,size,"Mengirim pesan siaran publik NEWS.");
    else if(!strcmp(key,"service.guest_invite",true)) format(description,size,"Mengundang tamu ke siaran NEWS.");
    else if(!strcmp(key,"service.guest_remove",true)) format(description,size,"Mengeluarkan tamu dari siaran NEWS.");
    else if(!strcmp(key,"service.live_broadcast",true)) format(description,size,"Mengizinkan tamu berbicara saat siaran langsung NEWS.");
    else if(!strcmp(key,"service.restaurant_food",true)) format(description,size,"Mengelola layanan makanan RESTO.");
    else format(description,size,"Faction capability: %s",key);
    return 1;
}
stock FP_ShowPermissions(playerid)
{
    if(FP_CurrentTier[playerid]<1) return Error(playerid,"Permission tier belum dipilih.");
    new q[4096],row[96];
    format(q,sizeof(q),"INSERT IGNORE INTO faction_tier_permissions(tier_id,permission_key,permission_state) VALUES ");
    for(new i;i<sizeof(FP_DefaultPermKeys);i++)
    {
        format(row,sizeof(row),"%s(%d,'%s',-1)",i?",":"",FP_CurrentTier[playerid],FP_DefaultPermKeys[i]);
        if(strlen(q)+strlen(row)>=sizeof(q)-1)
            return Error(playerid,"Daftar permission terlalu besar untuk dimuat.");
        strcat(q,row,sizeof(q));
    }
    mysql_tquery(g_SQL,q,"FP_OnPermSeed","dd",playerid,FP_PlayerDbId[playerid]);
    return 1;
}
forward FP_OnPermSeed(playerid,playerdbid);
public FP_OnPermSeed(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||FP_PlayerDbId[playerid]!=playerdbid) return 1;
    mysql_format(g_SQL,FP_Query,sizeof(FP_Query),
        "SELECT permission_key,permission_state FROM faction_tier_permissions WHERE tier_id=%d ORDER BY permission_key LIMIT %d",
        FP_CurrentTier[playerid],FP_MAX_PERMS);
    mysql_tquery(g_SQL,FP_Query,"FP_OnPerms","dd",playerid,playerdbid);
    return 1;
}
forward FP_OnPerms(playerid,playerdbid);
public FP_OnPerms(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||FP_PlayerDbId[playerid]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Gagal memuat daftar permission tier.");
    new rows=cache_num_rows(),list[8192],line[256],key[48],status[8],description[144];
    FP_PermCount[playerid]=0;
    format(list,sizeof(list),"PERMISSION\tDESCRIPTION\tSTATE\n");
    for(new i;i<rows&&i<FP_MAX_PERMS;i++)
    {
        new permstate;
        cache_get_value_name(i,"permission_key",key,sizeof(key));
        cache_get_value_name_int(i,"permission_state",permstate);
        if(!strcmp(key,"service.",true,8)&&!FP_IsServicePerm(playerid,key))
            continue;
        format(FP_PermKeys[playerid][FP_PermCount[playerid]],48,"%s",key);
        FP_PermissionDescription(key,description,sizeof(description));
        if(permstate==1) format(status,sizeof(status),"v");
        else if(permstate==0) format(status,sizeof(status),"-");
        else format(status,sizeof(status),"X");
        format(line,sizeof(line),"%s\t%s\t%s\n",key,description,status);
        strcat(list,line,sizeof(list));
        FP_PermCount[playerid]++;
    }
    return ShowPlayerDialog(playerid,FP_PERMS,DIALOG_STYLE_TABLIST_HEADERS,
        "Faction Permission (v / - / X)",list,"Change","Back");
}
forward FP_OnPermSaved(playerid,playerdbid);
public FP_OnPermSaved(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||FP_PlayerDbId[playerid]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Permission gagal diperbarui.");
    return FP_ShowPermissions(playerid);
}
forward FP_OnTierSaved(playerid,playerdbid);
public FP_OnTierSaved(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||FP_PlayerDbId[playerid]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Perubahan permission tier gagal disimpan.");
    return FactionPerm_ShowTiersForFaction(playerid,FP_Faction[playerid]);
}
forward FP_OnRankAssigned(playerid,playerdbid,ranklevel);
public FP_OnRankAssigned(playerid,playerdbid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||FP_PlayerDbId[playerid]!=playerdbid||
        (pData[playerid][pAdmin]<5&&pData[playerid][pFaction]!=FP_Faction[playerid])) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Assign tier ke rank gagal.");
    new q[256];
    mysql_format(g_SQL,q,sizeof(q),
        "UPDATE faction_permission_presence SET tier_id=%d WHERE faction_id=%d AND rank_level=%d",
        FP_CurrentTier[playerid],FP_Faction[playerid],ranklevel);
    mysql_tquery(g_SQL,q,"FP_OnPresenceAssigned","ddd",playerid,playerdbid,ranklevel);
    return 1;
}
forward FP_OnPresenceAssigned(playerid,playerdbid,ranklevel);
public FP_OnPresenceAssigned(playerid,playerdbid,ranklevel)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||FP_PlayerDbId[playerid]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Tier tersimpan, tetapi sinkronisasi online gagal.");
    Info(playerid,"Tier berhasil dipasang ke rank %d.",ranklevel);
    return FP_ShowRankList(playerid);
}
forward FP_OnTargetRankTierSaved(playerid,playerdbid,ranklevel,tierid);
public FP_OnTargetRankTierSaved(playerid,playerdbid,ranklevel,tierid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||FP_PlayerDbId[playerid]!=playerdbid||
        FP_Faction[playerid]<1||GetPVarInt(playerid,"FP_ASSIGN_TARGET_RANK")!=ranklevel) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Permission tier gagal dipasang ke rank.");
    new q[256];
    mysql_format(g_SQL,q,sizeof(q),
        "UPDATE faction_permission_presence SET tier_id=%d WHERE faction_id=%d AND rank_level=%d",
        tierid,FP_Faction[playerid],ranklevel);
    mysql_tquery(g_SQL,q,"FP_OnTargetRankPresenceSaved","dddd",playerid,playerdbid,ranklevel,tierid);
    return 1;
}
forward FP_OnTargetRankPresenceSaved(playerid,playerdbid,ranklevel,tierid);
public FP_OnTargetRankPresenceSaved(playerid,playerdbid,ranklevel,tierid)
{
    if(!IsPlayerConnected(playerid)||!pData[playerid][IsLoggedIn]||
        pData[playerid][pID]!=playerdbid||FP_PlayerDbId[playerid]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Tier tersimpan, tetapi sinkronisasi presence gagal.");
    DeletePVar(playerid,"FP_ASSIGN_TARGET_MODE");
    DeletePVar(playerid,"FP_ASSIGN_TARGET_RANK");
    DeletePVar(playerid,"FP_RETURN_RANK");
    Info(playerid,"Permission tier ID %d berhasil dipasang ke rank %d.",tierid,ranklevel);
    Faction_LoadRankCache();
    return FactionCore_ShowRankEditor(playerid);
}

forward FP_OnTierDetached(playerid,playerdbid,tierid);
public FP_OnTierDetached(playerid,playerdbid,tierid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||FP_PlayerDbId[playerid]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Rank gagal dilepas dari tier.");
    new q[256];
    mysql_format(g_SQL,q,sizeof(q),
        "UPDATE faction_permission_presence SET tier_id=NULL WHERE faction_id=%d AND tier_id=%d",
        FP_Faction[playerid],tierid);
    mysql_tquery(g_SQL,q,"FP_OnTierPresenceDetached","ddd",playerid,playerdbid,tierid);
    return 1;
}
forward FP_OnTierPresenceDetached(playerid,playerdbid,tierid);
public FP_OnTierPresenceDetached(playerid,playerdbid,tierid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||FP_PlayerDbId[playerid]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Presence online gagal dilepas dari tier.");
    new q[256];
    mysql_format(g_SQL,q,sizeof(q),
        "DELETE FROM faction_tier_permissions WHERE tier_id=%d",tierid);
    mysql_tquery(g_SQL,q,"FP_OnTierPermissionsDeleted","ddd",
        playerid,playerdbid,tierid);
    return 1;
}
forward FP_OnTierPermissionsDeleted(playerid,playerdbid,tierid);
public FP_OnTierPermissionsDeleted(playerid,playerdbid,tierid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FP_PlayerDbId[playerid]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Permission rows tier gagal dibersihkan.");
    new q[256];
    mysql_format(g_SQL,q,sizeof(q),
        "DELETE FROM faction_permission_tiers WHERE id=%d AND faction_id=%d",
        tierid,FP_Faction[playerid]);
    mysql_tquery(g_SQL,q,"FP_OnTierDeleted","dd",playerid,playerdbid);
    return 1;
}
forward FP_OnTierDeleted(playerid,playerdbid);
public FP_OnTierDeleted(playerid,playerdbid)
{
    if(!IsPlayerConnected(playerid)||pData[playerid][pID]!=playerdbid||
        FP_PlayerDbId[playerid]!=playerdbid) return 1;
    if(mysql_errno(g_SQL)) return Error(playerid,"Tier gagal dihapus.");
    Info(playerid,"Permission tier dan seluruh permission terkait berhasil dihapus.");
    return FactionPerm_ShowTiersForFaction(playerid,FP_Faction[playerid]);
}

stock FactionPerm_HandleDialog(playerid,dialogid,response,listitem,inputtext[])
{
    if(dialogid==FP_TIERS)
    {
        if(!response)
        {
            if(GetPVarInt(playerid,"FP_RETURN_RANK"))
            {
                DeletePVar(playerid,"FP_RETURN_RANK");
                DeletePVar(playerid,"FP_ASSIGN_TARGET_MODE");
                DeletePVar(playerid,"FP_ASSIGN_TARGET_RANK");
                return FactionCore_ShowRankEditor(playerid);
            }
            return 1;
        }
        if(listitem<0||listitem>FP_TierCount[playerid]) return Error(playerid,"Pilihan tier tidak valid.");
        if(listitem==FP_TierCount[playerid])
        {
            SetPVarInt(playerid,"FP_TIER_ACTION",1);
            return ShowPlayerDialog(playerid,FP_TIER_NAME,DIALOG_STYLE_INPUT,"Create Permission Tier","Masukkan nama tier baru (maks. 32 karakter):","Create","Cancel");
        }
        FP_CurrentTier[playerid]=FP_TierIds[playerid][listitem];
        if(GetPVarInt(playerid,"FP_ASSIGN_TARGET_MODE"))
        {
            new q[384],rank=GetPVarInt(playerid,"FP_ASSIGN_TARGET_RANK");
            if(rank<1||rank>20) return Error(playerid,"Target rank untuk tier tidak valid.");
            mysql_format(g_SQL,q,sizeof(q),
                "UPDATE faction_ranks SET permission_tier_id=%d WHERE faction_id=%d AND rank_level=%d",
                FP_CurrentTier[playerid],FP_Faction[playerid],rank);
            mysql_tquery(g_SQL,q,"FP_OnTargetRankTierSaved","dddd",playerid,FP_PlayerDbId[playerid],rank,FP_CurrentTier[playerid]);
            return 1;
        }
        SetPVarInt(playerid,"FP_TIER_INDEX",listitem);
        return FP_ShowTierActions(playerid);
    }
    if(dialogid==FP_TIER_NAME)
    {
        if(!response) return FactionPerm_ShowTiersForFaction(playerid,FP_Faction[playerid]);
        if(pData[playerid][pAdmin]<5&&pData[playerid][pFaction]!=FP_Faction[playerid]) return Error(playerid,"Akses tier tidak valid.");
        if(isnull(inputtext)||strlen(inputtext)>32) return Error(playerid,"Nama tier wajib diisi, maksimal 32 karakter.");
        if(GetPVarInt(playerid,"FP_TIER_ACTION")==2)
        {
            mysql_format(g_SQL,FP_Query,sizeof(FP_Query),
                "UPDATE faction_permission_tiers SET tier_name='%e' WHERE id=%d AND faction_id=%d",
                inputtext,FP_CurrentTier[playerid],FP_Faction[playerid]);
        }
        else
        {
            mysql_format(g_SQL,FP_Query,sizeof(FP_Query),
                "INSERT INTO faction_permission_tiers(faction_id,tier_name,sort_order) SELECT %d,'%e',COALESCE(MAX(sort_order),0)+1 FROM faction_permission_tiers WHERE faction_id=%d",
                FP_Faction[playerid],inputtext,FP_Faction[playerid]);
        }
        mysql_tquery(g_SQL,FP_Query,"FP_OnTierSaved","dd",playerid,FP_PlayerDbId[playerid]);
        return 1;
    }
    if(dialogid==FP_TIER_ACTIONS)
    {
        if(!response) return FactionPerm_ShowTiersForFaction(playerid,FP_Faction[playerid]);
        if(listitem==0)
        {
            SetPVarInt(playerid,"FP_TIER_ACTION",2);
            return ShowPlayerDialog(playerid,FP_TIER_NAME,DIALOG_STYLE_INPUT,"Rename Permission Tier","Masukkan nama tier baru:","Save","Cancel");
        }
        if(listitem==1) return FP_ShowRankList(playerid);
        if(listitem==2) return FP_ShowPermissions(playerid);
        if(listitem==3)
        {
            new prompt[192],tierIndex=GetPVarInt(playerid,"FP_TIER_INDEX");
            format(prompt,sizeof(prompt),"Hapus permission tier %s? Rank yang memakai tier ini akan menjadi Unassigned.",
                FP_TierNames[playerid][tierIndex]);
            return ShowPlayerDialog(playerid,FP_TIER_DELETE_CONFIRM,DIALOG_STYLE_MSGBOX,
                "Delete Permission Tier",prompt,"Delete","Cancel");
        }
        return 1;
    }
    if(dialogid==FP_TIER_DELETE_CONFIRM)
    {
        if(!response) return FP_ShowTierActions(playerid);
        if(pData[playerid][pAdmin]<5&&pData[playerid][pFaction]!=FP_Faction[playerid])
            return Error(playerid,"Akses hapus permission tier tidak valid.");
        new q[384];
        mysql_format(g_SQL,q,sizeof(q),
            "UPDATE faction_ranks SET permission_tier_id=NULL WHERE faction_id=%d AND permission_tier_id=%d",
            FP_Faction[playerid],FP_CurrentTier[playerid]);
        mysql_tquery(g_SQL,q,"FP_OnTierDetached","ddd",
            playerid,FP_PlayerDbId[playerid],FP_CurrentTier[playerid]);
        return 1;
    }
    if(dialogid==FP_RANKS)
    {
        if(!response) return FP_ShowTierActions(playerid);
        if(listitem<0||listitem>=FP_RankCount[playerid]) return Error(playerid,"Rank tidak valid.");
        new q[384],level=FP_RankLevels[playerid][listitem];
        mysql_format(g_SQL,q,sizeof(q),"UPDATE faction_ranks SET permission_tier_id=%d WHERE faction_id=%d AND rank_level=%d",FP_CurrentTier[playerid],FP_Faction[playerid],level);
        mysql_tquery(g_SQL,q,"FP_OnRankAssigned","ddd",playerid,FP_PlayerDbId[playerid],level);
        return 1;
    }
    if(dialogid==FP_PERMS)
    {
        if(!response)
        {
            if(GetPVarInt(playerid,"FP_RETURN_RANK_ACTION"))
            {
                new rank=GetPVarInt(playerid,"FP_RETURN_RANK_ACTION_LEVEL");
                DeletePVar(playerid,"FP_RETURN_RANK_ACTION");
                DeletePVar(playerid,"FP_RETURN_RANK_ACTION_LEVEL");
                return FactionCore_ShowRankActions(playerid,rank);
            }
            return FP_ShowTierActions(playerid);
        }
        if(listitem<0||listitem>=FP_PermCount[playerid]) return Error(playerid,"Permission tidak valid.");
        new q[384];
        mysql_format(g_SQL,q,sizeof(q),
            "UPDATE faction_tier_permissions SET permission_state=CASE permission_state WHEN 1 THEN 0 WHEN 0 THEN -1 ELSE 1 END WHERE tier_id=%d AND permission_key='%e'",
            FP_CurrentTier[playerid],FP_PermKeys[playerid][listitem]);
        mysql_tquery(g_SQL,q,"FP_OnPermSaved","dd",playerid,FP_PlayerDbId[playerid]);
        return 1;
    }
    return 0;
}
