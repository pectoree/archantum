// ================================================================
// ARCHANTUM HELP DESCRIPTION
// Tampilan bantuan menggunakan dialog native SA-MP dengan daftar satu kolom agar scroll vertikal.
// Tidak mengubah validasi atau permission command yang sebenarnya.
// ================================================================

#define HELP_DESC_ROWS       (7)
#define HELP_DESC_PLAYER     (1)
#define HELP_DESC_ADMIN      (2)

static const HelpPlayerCategories[][] =
{
    "Akun & Identitas",
    "Umum & Komunikasi",
    "Kendaraan",
    "Pekerjaan",
    "Faksi & Keluarga",
    "Properti & Bisnis",
    "Aktivitas & Hiburan"
};

static const HelpPlayerCommands[][32] =
{
    "/settings", "/email", "/changepass", "/stats", "/savestats",
    "/newidcard", "/newage", "/newdrivelic", "/newlumberlic", "/newtrucklic", "/newrek",
    "/help", "/ask", "/answer", "/report", "/admins", "/fonline", "/setfreq", "/licenses", "/showlic",
    "/pay", "/bank", "/salary", "/dice", "/flipcoin", "/shakehand", "/piss", "/sleep",
    "/buyveh", "/sellpv", "/buyplate", "/buyinsu", "/claimpv", "/speedlimit", "/eject",
    "/joinjob", "/jobcenter", "/balkotcenter", "/salary",
    "/factionhelp", "/gshop",
    "/myhouse", "/mybis", "/mydealer", "/myvending", "/mypfarm",
    "/buy", "/givehouse", "/givebisnis", "/givedealer",
    "/inventory", "/items", "/gps", "/calculate", "/whisper", "/sms", "/myfish", "/chechveh",
    "/listcolor", "/pservice"

};

static const HelpPlayerDescriptions[][128] =
{
    "Membuka pengaturan akun, termasuk pilihan tampilan bantuan Simple atau Description.",
    "Menghubungkan atau mengatur alamat email akun.",
    "Mengganti kata sandi akun.",
    "Melihat statistik karakter dan akun.",
    "Menyimpan statistik karakter secara manual.",
    "Mengurus pembuatan atau pembaruan kartu identitas karakter.",
    "Mengatur informasi usia karakter.",
    "Mengurus lisensi mengemudi.",
    "Mengurus lisensi pekerjaan penebang kayu.",
    "Mengurus lisensi kendaraan truk.",
    "Melihat atau mengurus nomor registrasi karakter.",
    "Membuka panduan perintah pemain.",
    "Mengirim pertanyaan kepada staff yang sedang bertugas.",
    "Menjawab pertanyaan atau permintaan yang masuk sesuai konteks sistem.",
    "Mengirim laporan kepada staff server.",
    "Melihat staff yang sedang online.",
    "Melihat daftar pemain yang sedang online.",
    "Mengatur frekuensi radio yang dimiliki.",
    "Melihat lisensi yang dimiliki karakter.",
    "Menampilkan lisensi karakter kepada pemain lain.",
    "Mengirim uang tunai kepada pemain lain.",
    "Mengakses layanan rekening bank.",
    "Melihat informasi gaji atau pembayaran karakter.",
    "Memulai permainan dadu.",
    "Memulai permainan lempar koin.",
    "Melakukan interaksi jabat tangan dengan pemain lain.",
    "Melakukan animasi buang air kecil untuk kebutuhan roleplay.",
    "Melakukan animasi tidur untuk kebutuhan roleplay.",
    "Membeli kendaraan melalui dealer.",
    "Menjual kendaraan pribadi sesuai ketentuan sistem.",
    "Membeli atau mengatur plat nomor kendaraan.",
    "Membeli asuransi kendaraan.",
    "Mengambil kendaraan yang sedang berada dalam status asuransi.",
    "Mengatur batas kecepatan kendaraan.",
    "Mengeluarkan penumpang dari kendaraan yang dikendarai.",
    "Bergabung dengan pekerjaan yang tersedia.",
    "Melihat atau mengakses pusat pekerjaan.",
    "Mengakses layanan atau menu Balai Kota.",
    "Melihat informasi pembayaran gaji karakter.",
    "Membuka panduan command faksi dan keluarga.",
    "Mengakses toko umum atau menu pembelian yang tersedia.",
    "Melihat daftar rumah milik karakter.",
    "Melihat daftar bisnis milik karakter.",
    "Melihat daftar dealer milik karakter.",
    "Melihat daftar vending machine milik karakter.",
    "Melihat daftar private farm milik karakter.",
    "Membeli barang atau properti pada titik pembelian yang mendukung.",
    "Memberikan rumah kepada pemain lain sesuai ketentuan.",
    "Memberikan bisnis kepada pemain lain sesuai ketentuan.",
    "Memberikan dealer kepada pemain lain sesuai ketentuan.",
    "Membuka inventaris karakter.",
    "Melihat daftar barang yang dimiliki.",
    "Membuka sistem GPS untuk mencari lokasi.",
    "Menggunakan kalkulator sederhana.",
    "Mengirim pesan bisik kepada pemain di sekitar.",
    "Mengirim pesan singkat melalui telepon.",
    "Melihat stok ikan per spesies, jumlah, berat, dan kapasitas tersisa.",
    "Melihat informasi kendaraan terdekat, pemilik, status, dan cargo ikan.",
    "Melihat palet ID Color dan Vehicle Color ID beserta kode HEX dan pratinjau warna.",
    "Membuka layanan publik faction yang tersedia di titik Services."

};

static const HelpPlayerCategory[] =
{
    0,0,0,0,0,0,0,0,0,0,0,
    1,1,1,1,1,1,1,1,1,
    1,1,1,6,6,1,6,6,
    2,2,2,2,2,2,2,
    3,3,3,3,
    4,5,
    5,5,5,5,5,
    5,5,5,5,
    1,1,1,1,1,1,3,1,
    1,4

};

// Batas level mengikuti guard permission pada source command yang telah diaudit; command tanpa guard khusus memakai kelompok staff lama:
// 1 Helper, 2 Junior Admin, 3 Senior Admin, 4 Exclusive,
// 5 Management, 6 Founder/Developer. Daftar ini hanya untuk informasi Help;
// command tetap memakai pemeriksaan permission aslinya.
static const HelpAdminCommands[][32] =
{
    "/aduty", "/a", "/h", "/asay", "/togooc", "/o", "/goto", "/gethere",
    "/freeze", "/unfreeze", "/arevive", "/spec", "/slap", "/caps", "/peject",
    "/astats", "/ostats", "/acuff", "/auncuff", "/jetpack", "/getip", "/aka",
    "/akaip", "/jail", "/unjail", "/kick", "/ban", "/unban", "/respawnjobs",
    "/setbooster", "/asettings", "/reports", "/asks", "/ans", "/ar", "/dr",
    "/vmodels", "/vehname", "/apv", "/aveh", "/gotoveh", "/getveh", "/aject",
    "/setvw", "/adamagelogs", "/wl", "/unwl", "/warn", "/unwarn", "/asalve",
    "/arelease", "/overdosespec",
    "/sethp", "/setbone", "/afuel", "/agl", "/clearreports", "/afix", "/setskin",
    "/akill", "/ann", "/cd", "/settime", "/setweather", "/gotows", "/setstress",
    "/ojail", "/owarn", "/setam", "/gotoco", "/gotohouse", "/gotobisnis",
    "/gotodoor", "/gotoviplocker", "/gotogs", "/banip", "/unbanip", "/gotorent",
    "/sendto", "/frespawnveh", "/respawnsamd", "/respawnsana", "/respawnsapd",
    "/respawnsacf", "/respawnsags",
    "/oban", "/banucp", "/areloadweap", "/resetweap", "/sethbe", "/gotodealer",
    "/gotopark", "/gotoobj", "/gotopfarm", "/gotosignal", "/asignal",
    "/gotospeedcam", "/gotoven", "/createdoor", "/editdoor", "/createviplocker",
    "/setname", "/setvip", "/setfaction", "/setleader", "/takemoney", "/takegold",
    "/giveweap", "/veh", "/destroysveh",
    "/sethelperlevel", "/setadminname", "/setmoney", "/givemoney", "/setbankmoney",
    "/givebankmoney", "/setjob1", "/setjob2", "/setjobtime", "/setmaterial",
    "/setcomponent", "/createpv", "/destroypv", "/explode", "/makequiz", "/agive",
    "/mappinghelp", "/setlevel", "/setgender", "/resetrobbank", "/createsignal",
    "/editsignal", "/editspeedcam", "/createspeedcam", "/editven", "/fcreate",
    "/ainv", "/fedit", "/fdelete", "/afkick", "/awskick", "/setstock",
    "/createnpcfam", "/deletenpcfam", "/editviplocker",
    "/createpayphone", "/editpayphone",
    "/setadminlevel", "/setgold", "/givegold", "/setprice", "/setpassword",
    "/createven", "/editven", "/createhouse", "/edithouse", "/createbisnis",
    "/editbisnis", "/createdealer", "/editdealer", "/setitem", "/itemlist",
    "/restockalldealer", "/createpfarm", "/editpfarm", "/createrent", "/editrent",
    "/createws", "/wsdelete", "/wsedit", "/spdealerall", "/spbisnisall",
    "/sphouseall", "/setjobprice", "/setarmorall", "/sethpall", "/sipbisnisall",
    "/sipdealerall",
    "/setfish", "/createfishing", "/editfishing", "/deletefishing",
    "/createfc", "/editfc", "/deletefc", "/checkfc",
    "/createboxitem", "/editboxitem", "/deleteboxitem", "/restart",
    "/deletefguntable", "/deletefdrugtable", "/setmdc", "/editmdc", "/deletemdc", "/setcs", "/removecs"

};

static const HelpAdminLevels[] =
{
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 4, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 5, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2,
    2, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1,
    1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3,
    3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 5, 5,
    5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5,
    5, 5, 5, 5, 5, 5, 5, 5, 1, 5, 5, 5, 5, 5, 5, 5,
    4, 5, 5, 6, 6, 6, 6, 6, 6, 5, 6, 6, 6, 6, 6,
    6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6,
    6, 6, 6, 6, 5, 5, 5, 5, 5, 5, 5, 6, 6, 6, 3,
    5, 5, 5, 5, 5,
    4, 4
};

static const HelpAdminDescriptions[][128] =
{
    "Mengaktifkan atau menonaktifkan status duty staff.",
    "Mengirim pesan melalui saluran chat admin.",
    "Mengirim pesan melalui saluran chat helper.",
    "Mengirim pengumuman staff kepada pemain.",
    "Mengatur status chat OOC global.",
    "Mengirim pesan OOC sesuai izin command.",
    "Berpindah ke lokasi pemain.",
    "Memindahkan pemain ke lokasi staff.",
    "Membekukan pergerakan pemain.",
    "Membuka pembekuan pergerakan pemain.",
    "Menghidupkan kembali pemain.",
    "Mengawasi aktivitas pemain melalui spectate.",
    "Memberikan slap kepada pemain.",
    "Mengatur batas atau status caps pemain.",
    "Mengeluarkan pemain dari kendaraan.",
    "Melihat statistik pemain secara langsung.",
    "Melihat statistik akun secara offline.",
    "Memasang borgol pada pemain.",
    "Melepas borgol pemain.",
    "Menggunakan jetpack untuk keperluan staff.",
    "Melihat alamat IP pemain.",
    "Memeriksa informasi akun terkait.",
    "Memeriksa keterkaitan alamat IP akun.",
    "Memasukkan pemain ke penjara.",
    "Mengeluarkan pemain dari penjara.",
    "Mengeluarkan pemain dari server.",
    "Memberikan hukuman ban kepada pemain.",
    "Membatalkan hukuman ban pemain.",
    "Melakukan respawn pada sistem pekerjaan.",
    "Mengatur status booster pemain.",
    "Membuka pengaturan staff.",
    "Melihat laporan yang masuk.",
    "Melihat pertanyaan yang masuk.",
    "Menjawab pertanyaan pemain.",
    "Menangani laporan pemain.",
    "Menolak atau menutup laporan pemain.",
    "Melihat daftar model kendaraan.",
    "Melihat nama model kendaraan.",
    "Melihat daftar kendaraan pribadi.",
    "Mengakses daftar kendaraan staff.",
    "Berpindah ke kendaraan tertentu.",
    "Memindahkan kendaraan ke lokasi staff.",
    "Mengeluarkan pemain dari kendaraan.",
    "Mengatur virtual world pemain.",
    "Melihat catatan kerusakan atau log admin.",
    "Menambahkan nama akun ke whitelist.",
    "Menghapus nama akun dari whitelist.",
    "Memberikan peringatan kepada pemain.",
    "Menghapus peringatan pemain.",
    "Menghidupkan kembali pemain sesuai kewenangan.",
    "Melepas pemain dari status tahanan tertentu.",
    "Mengawasi kasus overdosis pemain.",
    "Mengatur health pemain.",
    "Mengatur tulang atau kondisi karakter.",
    "Mengatur bahan bakar kendaraan.",
    "Mengatur status atau nilai tertentu pada pemain.",
    "Membersihkan daftar laporan.",
    "Memperbaiki kendaraan.",
    "Mengatur skin pemain.",
    "Menghentikan karakter pemain.",
    "Mengirim pengumuman server.",
    "Mengatur countdown.",
    "Mengatur waktu dunia server.",
    "Mengatur cuaca dunia server.",
    "Berpindah ke lokasi workshop.",
    "Mengatur nilai stress pemain.",
    "Memasukkan pemain ke penjara offline.",
    "Memberikan peringatan kepada pemain offline.",
    "Mengatur armor pemain.",
    "Berpindah ke koordinat tertentu.",
    "Berpindah ke lokasi rumah.",
    "Berpindah ke lokasi bisnis.",
    "Berpindah ke lokasi pintu.",
    "Berpindah ke lokasi VIP Locker.",
    "Berpindah ke lokasi gas station.",
    "Memberikan ban berdasarkan alamat IP.",
    "Membatalkan ban alamat IP.",
    "Berpindah ke lokasi rental.",
    "Memindahkan pemain ke lokasi tujuan.",
    "Melakukan respawn kendaraan faksi.",
    "Melakukan respawn kendaraan SAMD.",
    "Melakukan respawn kendaraan SANEWS.",
    "Melakukan respawn kendaraan SAPD.",
    "Melakukan respawn kendaraan SACF.",
    "Melakukan respawn kendaraan SAGS.",
    "Memberikan ban pada akun offline.",
    "Memberikan ban berdasarkan akun UCP.",
    "Memuat ulang konfigurasi senjata.",
    "Mereset senjata pemain.",
    "Mengatur mode HUD HBE pemain.",
    "Berpindah ke lokasi dealer.",
    "Berpindah ke lokasi parkir.",
    "Berpindah ke objek tertentu.",
    "Berpindah ke lokasi private farm.",
    "Berpindah ke lokasi signal.",
    "Mengelola sistem signal.",
    "Berpindah ke lokasi speed camera.",
    "Berpindah ke lokasi vending.",
    "Membuat pintu baru.",
    "Mengubah data pintu.",
    "Membuat lokasi VIP Locker.",
    "Mengubah nama karakter.",
    "Mengatur status VIP pemain.",
    "Mengatur keanggotaan faksi pemain.",
    "Mengatur pemimpin faksi.",
    "Mengambil uang pemain.",
    "Mengambil gold pemain.",
    "Memberikan senjata kepada pemain.",
    "Mengakses pengaturan kendaraan.",
    "Menghapus kendaraan server.",
    "Mengatur level helper.",
    "Mengatur nama staff.",
    "Mengatur uang tunai pemain.",
    "Memberikan uang tunai kepada pemain.",
    "Mengatur saldo bank pemain.",
    "Memberikan saldo bank kepada pemain.",
    "Mengatur pekerjaan pertama pemain.",
    "Mengatur pekerjaan kedua pemain.",
    "Mengatur waktu pekerjaan pemain.",
    "Mengatur material pemain.",
    "Mengatur component pemain.",
    "Membuat kendaraan pribadi.",
    "Menghapus kendaraan pribadi.",
    "Menghancurkan kendaraan sesuai kewenangan.",
    "Membuat atau mengelola quiz server.",
    "Memberikan item atau hadiah kepada pemain.",
    "Membuka panduan sistem mapping.",
    "Mengatur level karakter pemain.",
    "Mengatur gender karakter pemain.",
    "Mereset status perampokan bank.",
    "Membuat signal baru.",
    "Mengubah konfigurasi signal.",
    "Mengubah konfigurasi speed camera.",
    "Membuat speed camera baru.",
    "Mengubah konfigurasi vending.",
    "Membuat faksi baru.",
    "Membuka inventaris admin.",
    "Mengubah konfigurasi faksi.",
    "Menghapus faksi.",
    "Mengeluarkan pemain dari faksi.",
    "Mengeluarkan pemain dari sistem tertentu.",
    "Mengatur stok item.",
    "Membuat NPC keluarga.",
    "Menghapus NPC keluarga.",
    "Mengatur lokasi atau menghapus VIP Locker.",
    "Membuat payphone.",
    "Mengubah konfigurasi payphone.",
    "Mengatur level admin pemain.",
    "Mengatur jumlah gold pemain.",
    "Memberikan gold kepada pemain.",
    "Mengatur harga sistem.",
    "Mengatur kata sandi tertentu.",
    "Membuat vending machine.",
    "Mengubah konfigurasi vending machine.",
    "Membuat rumah baru.",
    "Mengubah konfigurasi rumah.",
    "Membuat bisnis baru.",
    "Mengubah konfigurasi bisnis.",
    "Membuat dealer baru.",
    "Mengubah konfigurasi dealer.",
    "Mengatur item inventaris.",
    "Melihat daftar item inventaris.",
    "Mengisi ulang stok seluruh dealer.",
    "Membuat private farm.",
    "Mengubah konfigurasi private farm.",
    "Membuat rental baru.",
    "Mengubah konfigurasi rental.",
    "Membuat workshop baru.",
    "Menghapus workshop.",
    "Mengubah konfigurasi workshop.",
    "Mengatur seluruh dealer secara massal.",
    "Mengatur seluruh bisnis secara massal.",
    "Mengatur seluruh rumah secara massal.",
    "Mengatur harga pekerjaan.",
    "Mengatur armor seluruh pemain.",
    "Mengatur health seluruh pemain.",
    "Mengatur seluruh bisnis secara massal.",
    "Mengatur seluruh dealer secara massal.",
    "Memberikan satu ikan kepada pemain dengan validasi berat minimum dan maksimum spesies.",
    "Membuat Spot Fishing dengan batas ID spesies ikan dan radius akses /fish dalam meter.",
    "Mengubah lokasi, batas ID spesies, atau radius akses /fish pada Spot Fishing.",
    "Menghapus Spot Fishing berdasarkan ID.",
    "Membuat Fish Center pada posisi admin dengan jumlah slot pemain.",
    "Mengubah pengaturan atau posisi Fish Center.",
    "Menghapus Fish Center yang tidak memiliki deposit aktif.",
    "Melihat daftar dan kapasitas seluruh Fish Center.",
    "Membuat titik Box Item baru.",
    "Mengubah lokasi, biaya, atau nama Box Item.",
    "Menghapus titik Box Item yang kosong.",
    "Mengacak ulang seluruh Fishing Point; gunakan /restart fishing. Jadwal acak berikutnya dimulai ulang selama dua jam.",
    "Menghapus titik PD Gun Table berdasarkan ID faction.", "Menghapus titik MD Drug Table berdasarkan ID faction.", "Membuat titik MDC dinamis untuk faction PD atau MD.", "Memindahkan titik MDC aktif berdasarkan ID titik.", "Menonaktifkan titik MDC berdasarkan ID titik."
,
    "Menyetujui Character Story pemain dan menyimpan statusnya ke file Stats. Admin Level 4+.",
    "Mencabut persetujuan Character Story pemain dan menyimpan perubahan ke file Stats. Admin Level 4+."
};


new HelpDescDialogCategory[MAX_PLAYERS];
new HelpDescDialogMode[MAX_PLAYERS];
new HelpDescDialogMap[MAX_PLAYERS][200];
new HelpDescDialogCount[MAX_PLAYERS];


stock HelpDesc_AdminRoleName(level, output[], size)
{
    switch(level)
    {
        case 1: format(output, size, "Helper");
        case 2: format(output, size, "Junior Admin");
        case 3: format(output, size, "Senior Admin");
        case 4: format(output, size, "Exclusive");
        case 5: format(output, size, "Management");
        case 6: format(output, size, "Founder/Developer");
        default: format(output, size, "Staff");
    }
    return 1;
}
stock HelpDesc_GetPlayerItem(index, command[], commandSize, description[], descriptionSize)
{
    format(command, commandSize, "%s", HelpPlayerCommands[index]);
    format(description, descriptionSize, "%s", HelpPlayerDescriptions[index]);
    return 1;
}
stock HelpDesc_GetAdminItem(index, command[], commandSize, description[], descriptionSize)
{
    format(command, commandSize, "%s", HelpAdminCommands[index]);
    format(description, descriptionSize, "%s", HelpAdminDescriptions[index]);
    return 1;
}

stock HelpDesc_Show(playerid, mode)
{
    if(mode == HELP_DESC_ADMIN && pData[playerid][pAdmin] < 1) return PermissionError(playerid);
    if(mode == HELP_DESC_PLAYER && !pData[playerid][IsLoggedIn]) return Error(playerid, "Kamu harus login untuk membuka Help.");
    HelpDescDialogMode[playerid] = mode;
    HelpDescDialogCategory[playerid] = -1;
    new list[1024];
    if(mode == HELP_DESC_PLAYER)
    {
        for(new i = 0; i < sizeof(HelpPlayerCategories); i++) format(list, sizeof(list), "%s%s\n", list, HelpPlayerCategories[i]);
        ShowPlayerDialog(playerid, DIALOG_HELP_DESC_CATEGORY, DIALOG_STYLE_LIST, "Archantum | Help", list, "Pilih", "Tutup");
    }
    else
    {
        for(new i = 1; i <= pData[playerid][pAdmin] && i <= 6; i++)
        {
            new roleName[32];
            HelpDesc_AdminRoleName(i, roleName, sizeof(roleName));
            format(list, sizeof(list), "%s%s\n", list, roleName);
        }
        ShowPlayerDialog(playerid, DIALOG_HELP_DESC_CATEGORY, DIALOG_STYLE_LIST, "Archantum | Admin Help", list, "Pilih", "Tutup");
    }
    return 1;
}
stock HelpDesc_ShowCommands(playerid)
{
    new list[4096], command[32], description[128], row = 0;
    if(HelpDescDialogMode[playerid] == HELP_DESC_PLAYER)
    {
        for(new i = 0; i < sizeof(HelpPlayerCommands); i++)
        {
            if(HelpPlayerCategory[i] != HelpDescDialogCategory[playerid]) continue;
            HelpDesc_GetPlayerItem(i, command, sizeof(command), description, sizeof(description));
            format(list, sizeof(list), "%s{FFFFFF}%s\n", list, command);
            HelpDescDialogMap[playerid][row++] = i;
        }
    }
    else
    {
        for(new i = 0; i < sizeof(HelpAdminCommands); i++)
        {
            if(HelpAdminLevels[i] != HelpDescDialogCategory[playerid]) continue;
            HelpDesc_GetAdminItem(i, command, sizeof(command), description, sizeof(description));
            format(list, sizeof(list), "%s{FFFFFF}%s\n", list, command);
            HelpDescDialogMap[playerid][row++] = i;
        }
    }
    HelpDescDialogCount[playerid] = row;
    if(row == 0) return ShowPlayerDialog(playerid, DIALOG_HELP_DESC_CATEGORY, DIALOG_STYLE_LIST, "Archantum | Help", "Tidak ada command pada kategori ini.", "Kembali", "Tutup");
    return ShowPlayerDialog(playerid, DIALOG_HELP_DESC_COMMAND, DIALOG_STYLE_LIST, "Archantum | Daftar Command", list, "Detail", "Kembali");
}
stock HelpDesc_ShowDetail(playerid, item)
{
    new command[32], description[128], body[256], title[64];
    if(HelpDescDialogMode[playerid] == HELP_DESC_PLAYER)
        HelpDesc_GetPlayerItem(item, command, sizeof(command), description, sizeof(description));
    else
    {
        HelpDesc_GetAdminItem(item, command, sizeof(command), description, sizeof(description));
        new roleName[32];
        HelpDesc_AdminRoleName(HelpAdminLevels[item], roleName, sizeof(roleName));
        format(body, sizeof(body), "Command: %s\nLevel akses: %s\n\n%s", command, roleName, description);
        format(title, sizeof(title), "Help | %s", command);
        return ShowPlayerDialog(playerid, DIALOG_HELP_DESC_DETAIL, DIALOG_STYLE_MSGBOX, title, body, "Kembali", "Tutup");
    }
    format(body, sizeof(body), "Command: %s\n\nKeterangan:\n%s", command, description);
    format(title, sizeof(title), "Help | %s", command);
    return ShowPlayerDialog(playerid, DIALOG_HELP_DESC_DETAIL, DIALOG_STYLE_MSGBOX, title, body, "Kembali", "Tutup");
}
