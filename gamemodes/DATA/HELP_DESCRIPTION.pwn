// ================================================================
// ARCHANTUM HELP DESCRIPTION
// Tampilan bantuan berbasis PlayerTextDraw standar.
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
    "/inventory", "/items", "/gps", "/calculate", "/whisper", "/sms"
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
    "Mengirim pesan singkat melalui telepon."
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
    1,1,1,1,1,1
};

// Batas level mengikuti guard permission pada source command yang telah diaudit; command tanpa guard khusus memakai kelompok staff lama:
// 1 Trial Volunteer, 2 Volunteer, 3 Helper, 4 Senior Admin,
// 5 Management, 6 CEO. Daftar ini hanya untuk informasi Help;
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
    "/gotodoor", "/gotolocker", "/gotogs", "/banip", "/unbanip", "/gotorent",
    "/sendto", "/frespawnveh", "/respawnsamd", "/respawnsana", "/respawnsapd",
    "/respawnsacf", "/respawnsags",
    "/oban", "/banucp", "/areloadweap", "/resetweap", "/sethbe", "/gotodealer",
    "/gotopark", "/gotoobj", "/gotopfarm", "/gotosignal", "/asignal",
    "/gotospeedcam", "/gotoven", "/createdoor", "/editdoor", "/gotosvpoint",
    "/setname", "/setvip", "/setfaction", "/setleader", "/takemoney", "/takegold",
    "/giveweap", "/veh", "/destroysveh",
    "/sethelperlevel", "/setadminname", "/setmoney", "/givemoney", "/setbankmoney",
    "/givebankmoney", "/setjob1", "/setjob2", "/setjobtime", "/setmaterial",
    "/setcomponent", "/createpv", "/destroypv", "/explode", "/makequiz", "/agive",
    "/mappinghelp", "/setlevel", "/setgender", "/resetrobbank", "/createsignal",
    "/editsignal", "/editspeedcam", "/createspeedcam", "/editven", "/fcreate",
    "/ainv", "/fedit", "/fdelete", "/afkick", "/awskick", "/setstock",
    "/createnpcfam", "/deletenpcfam", "/createsvpoint", "/deletesvpoint",
    "/createpayphone", "/editpayphone",
    "/setadminlevel", "/setgold", "/givegold", "/setprice", "/setpassword",
    "/createven", "/editven", "/createhouse", "/edithouse", "/createbisnis",
    "/editbisnis", "/createdealer", "/editdealer", "/setitem", "/itemlist",
    "/restockalldealer", "/createpfarm", "/editpfarm", "/createrent", "/editrent",
    "/createws", "/wsdelete", "/wsedit", "/spdealerall", "/spbisnisall",
    "/sphouseall", "/setjobprice", "/setarmorall", "/sethpall", "/sipbisnisall",
    "/sipdealerall"
};

// ================================================================
// ARCHANTUM HELP DESCRIPTION
// Tampilan bantuan berbasis PlayerTextDraw standar.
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
    "/inventory", "/items", "/gps", "/calculate", "/whisper", "/sms"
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
    "Mengirim pesan singkat melalui telepon."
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
    1,1,1,1,1,1
};

// Batas level mengikuti guard permission pada source command yang telah diaudit; command tanpa guard khusus memakai kelompok staff lama:
// 1 Trial Volunteer, 2 Volunteer, 3 Helper, 4 Senior Admin,
// 5 Management, 6 CEO. Daftar ini hanya untuk informasi Help;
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
    "/gotodoor", "/gotolocker", "/gotogs", "/banip", "/unbanip", "/gotorent",
    "/sendto", "/frespawnveh", "/respawnsamd", "/respawnsana", "/respawnsapd",
    "/respawnsacf", "/respawnsags",
    "/oban", "/banucp", "/areloadweap", "/resetweap", "/sethbe", "/gotodealer",
    "/gotopark", "/gotoobj", "/gotopfarm", "/gotosignal", "/asignal",
    "/gotospeedcam", "/gotoven", "/createdoor", "/editdoor", "/gotosvpoint",
    "/setname", "/setvip", "/setfaction", "/setleader", "/takemoney", "/takegold",
    "/giveweap", "/veh", "/destroysveh",
    "/sethelperlevel", "/setadminname", "/setmoney", "/givemoney", "/setbankmoney",
    "/givebankmoney", "/setjob1", "/setjob2", "/setjobtime", "/setmaterial",
    "/setcomponent", "/createpv", "/destroypv", "/explode", "/makequiz", "/agive",
    "/mappinghelp", "/setlevel", "/setgender", "/resetrobbank", "/createsignal",
    "/editsignal", "/editspeedcam", "/createspeedcam", "/editven", "/fcreate",
    "/ainv", "/fedit", "/fdelete", "/afkick", "/awskick", "/setstock",
    "/createnpcfam", "/deletenpcfam", "/createsvpoint", "/deletesvpoint",
    "/createpayphone", "/editpayphone",
    "/setadminlevel", "/setgold", "/givegold", "/setprice", "/setpassword",
    "/createven", "/editven", "/createhouse", "/edithouse", "/createbisnis",
    "/editbisnis", "/createdealer", "/editdealer", "/setitem", "/itemlist",
    "/restockalldealer", "/createpfarm", "/editpfarm", "/createrent", "/editrent",
    "/createws", "/wsdelete", "/wsedit", "/spdealerall", "/spbisnisall",
    "/sphouseall", "/setjobprice", "/setarmorall", "/sethpall", "/sipbisnisall",
    "/sipdealerall"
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
    "Berpindah ke lokasi locker.",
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
    "Berpindah ke lokasi titik kendaraan.",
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
    "Membuat titik kendaraan server.",
    "Menghapus titik kendaraan server.",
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
    "Mengatur seluruh dealer secara massal."
};

enum E_HELP_DESC_TD
{
    PlayerText:HelpDescHeader,
    PlayerText:HelpDescBody,
    PlayerText:HelpDescRows[HELP_DESC_ROWS],
    PlayerText:HelpDescBack,
    PlayerText:HelpDescPrev,
    PlayerText:HelpDescNext,
    PlayerText:HelpDescClose
};

new HelpDescTD[MAX_PLAYERS][E_HELP_DESC_TD];
new bool:HelpDescOpen[MAX_PLAYERS];
new HelpDescMode[MAX_PLAYERS];
new HelpDescCategory[MAX_PLAYERS];
new HelpDescSelected[MAX_PLAYERS];
new HelpDescPage[MAX_PLAYERS];
new HelpDescRowMap[MAX_PLAYERS][HELP_DESC_ROWS];
new HelpDescVisibleRows[MAX_PLAYERS];

stock PlayerText:HelpDesc_CreateText(playerid, Float:x, Float:y, text[], Float:width, Float:height, bool:selectable = false)
{
    new PlayerText:td = CreatePlayerTextDraw(playerid, x, y, text);
    PlayerTextDrawBackgroundColor(playerid, td, 255);
    PlayerTextDrawFont(playerid, td, 1);
    PlayerTextDrawLetterSize(playerid, td, 0.24, 1.05);
    PlayerTextDrawColor(playerid, td, 0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid, td, 1);
    PlayerTextDrawSetProportional(playerid, td, 1);
    PlayerTextDrawUseBox(playerid, td, 1);
    PlayerTextDrawBoxColor(playerid, td, selectable ? 0xAA303030 : 0xAA202020);
    PlayerTextDrawTextSize(playerid, td, width, height);
    PlayerTextDrawSetSelectable(playerid, td, selectable);
    return td;
}

stock HelpDesc_Destroy(playerid)
{
    if(!HelpDescOpen[playerid]) return 0;
    PlayerTextDrawDestroy(playerid, HelpDescTD[playerid][HelpDescHeader]);
    PlayerTextDrawDestroy(playerid, HelpDescTD[playerid][HelpDescBody]);
    for(new i = 0; i < HELP_DESC_ROWS; i++)
        PlayerTextDrawDestroy(playerid, HelpDescTD[playerid][HelpDescRows][i]);
    PlayerTextDrawDestroy(playerid, HelpDescTD[playerid][HelpDescBack]);
    PlayerTextDrawDestroy(playerid, HelpDescTD[playerid][HelpDescPrev]);
    PlayerTextDrawDestroy(playerid, HelpDescTD[playerid][HelpDescNext]);
    PlayerTextDrawDestroy(playerid, HelpDescTD[playerid][HelpDescClose]);
    HelpDescOpen[playerid] = false;
    return 1;
}

stock HelpDesc_AdminRoleName(level, output[], size)
{
    switch(level)
    {
        case 1: format(output, size, "Trial Volunteer");
        case 2: format(output, size, "Volunteer");
        case 3: format(output, size, "Helper");
        case 4: format(output, size, "Senior Admin");
        case 5: format(output, size, "Management");
        case 6: format(output, size, "CEO");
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

stock HelpDesc_GetVisibleCount(playerid)
{
    new count = 0;
    if(HelpDescCategory[playerid] == -1)
    {
        if(HelpDescMode[playerid] == HELP_DESC_ADMIN)
            return pData[playerid][pAdmin];
        return sizeof(HelpPlayerCategories);
    }
    if(HelpDescSelected[playerid] != -1) return 0;

    if(HelpDescMode[playerid] == HELP_DESC_PLAYER)
    {
        for(new i = 0; i < sizeof(HelpPlayerCommands); i++)
            if(HelpPlayerCategory[i] == HelpDescCategory[playerid]) count++;
    }
    else
    {
        for(new i = 0; i < sizeof(HelpAdminCommands); i++)
            if(HelpAdminLevels[i] <= HelpDescCategory[playerid]) count++;
    }
    return count;
}

stock HelpDesc_GetVisibleItem(playerid, ordinal)
{
    new count = 0;
    if(HelpDescMode[playerid] == HELP_DESC_PLAYER)
    {
        for(new i = 0; i < sizeof(HelpPlayerCommands); i++)
        {
            if(HelpPlayerCategory[i] != HelpDescCategory[playerid]) continue;
            if(count++ == ordinal) return i;
        }
    }
    else
    {
        for(new i = 0; i < sizeof(HelpAdminCommands); i++)
        {
            if(HelpAdminLevels[i] > HelpDescCategory[playerid]) continue;
            if(count++ == ordinal) return i;
        }
    }
    return -1;
}

stock HelpDesc_Render(playerid)
{
    if(HelpDescOpen[playerid]) HelpDesc_Destroy(playerid);

    new title[64], body[512], label[128], command[32], description[128];
    HelpDescTD[playerid][HelpDescHeader] = HelpDesc_CreateText(playerid, 170.0, 104.0, "ARCHANTUM - HELP DESCRIPTION", 300.0, 128.0);
    HelpDescTD[playerid][HelpDescBody] = HelpDesc_CreateText(playerid, 170.0, 145.0, "", 470.0, 295.0);
    HelpDescTD[playerid][HelpDescBack] = HelpDesc_CreateText(playerid, 170.0, 355.0, "KEMBALI", 225.0, 377.0, true);
    HelpDescTD[playerid][HelpDescPrev] = HelpDesc_CreateText(playerid, 240.0, 355.0, "SEBELUMNYA", 295.0, 377.0, true);
    HelpDescTD[playerid][HelpDescNext] = HelpDesc_CreateText(playerid, 340.0, 355.0, "BERIKUTNYA", 395.0, 377.0, true);
    HelpDescTD[playerid][HelpDescClose] = HelpDesc_CreateText(playerid, 440.0, 355.0, "TUTUP", 495.0, 377.0, true);

    for(new i = 0; i < HELP_DESC_ROWS; i++)
    {
        HelpDescRowMap[playerid][i] = -1;
        HelpDescTD[playerid][HelpDescRows][i] = HelpDesc_CreateText(playerid, 170.0, 150.0 + (float(i) * 27.0), "", 470.0, 172.0 + (float(i) * 27.0), true);
    }

    HelpDescOpen[playerid] = true;
    HelpDescVisibleRows[playerid] = 0;

    if(HelpDescSelected[playerid] != -1)
    {
        if(HelpDescMode[playerid] == HELP_DESC_PLAYER)
            HelpDesc_GetPlayerItem(HelpDescSelected[playerid], command, sizeof(command), description, sizeof(description));
        else
            HelpDesc_GetAdminItem(HelpDescSelected[playerid], command, sizeof(command), description, sizeof(description));
        format(title, sizeof(title), "INFORMASI COMMAND %s", command);
        format(body, sizeof(body), "%s\n\n%s", command, description);
        PlayerTextDrawSetString(playerid, HelpDescTD[playerid][HelpDescHeader], title);
        PlayerTextDrawSetString(playerid, HelpDescTD[playerid][HelpDescBody], body);
        PlayerTextDrawShow(playerid, HelpDescTD[playerid][HelpDescBody]);
        PlayerTextDrawHide(playerid, HelpDescTD[playerid][HelpDescPrev]);
        PlayerTextDrawHide(playerid, HelpDescTD[playerid][HelpDescNext]);
    }
    else
    {
        new total = HelpDesc_GetVisibleCount(playerid);
        new start = HelpDescPage[playerid] * HELP_DESC_ROWS;
        new pageCount = (total + HELP_DESC_ROWS - 1) / HELP_DESC_ROWS;
        format(title, sizeof(title), "%s - HALAMAN %d/%d",
            HelpDescMode[playerid] == HELP_DESC_ADMIN ? ("PANDUAN STAFF") : ("PANDUAN PEMAIN"),
            HelpDescPage[playerid] + 1, pageCount > 0 ? pageCount : 1);
        PlayerTextDrawSetString(playerid, HelpDescTD[playerid][HelpDescHeader], title);
        PlayerTextDrawHide(playerid, HelpDescTD[playerid][HelpDescBody]);

        for(new row = 0; row < HELP_DESC_ROWS; row++)
        {
            new ordinal = start + row;
            if(ordinal >= total) break;

            if(HelpDescCategory[playerid] == -1)
            {
                if(HelpDescMode[playerid] == HELP_DESC_ADMIN)
                {
                    new roleName[32];
                    HelpDesc_AdminRoleName(ordinal + 1, roleName, sizeof(roleName));
                    format(label, sizeof(label), "%d. %s", ordinal + 1, roleName);
                    HelpDescRowMap[playerid][row] = ordinal + 1;
                }
                else
                {
                    format(label, sizeof(label), "%d. %s", ordinal + 1, HelpPlayerCategories[ordinal]);
                    HelpDescRowMap[playerid][row] = ordinal;
                }
            }
            else
            {
                new item = HelpDesc_GetVisibleItem(playerid, ordinal);
                if(item == -1) continue;
                if(HelpDescMode[playerid] == HELP_DESC_PLAYER)
                    HelpDesc_GetPlayerItem(item, command, sizeof(command), description, sizeof(description));
                else
                    HelpDesc_GetAdminItem(item, command, sizeof(command), description, sizeof(description));
                format(label, sizeof(label), "%s", command);
                HelpDescRowMap[playerid][row] = item;
            }
            PlayerTextDrawSetString(playerid, HelpDescTD[playerid][HelpDescRows][row], label);
            PlayerTextDrawShow(playerid, HelpDescTD[playerid][HelpDescRows][row]);
            HelpDescVisibleRows[playerid]++;
        }
        if(HelpDescPage[playerid] <= 0) PlayerTextDrawHide(playerid, HelpDescTD[playerid][HelpDescPrev]);
        if(start + HELP_DESC_ROWS >= total) PlayerTextDrawHide(playerid, HelpDescTD[playerid][HelpDescNext]);
    }

    PlayerTextDrawShow(playerid, HelpDescTD[playerid][HelpDescHeader]);
    PlayerTextDrawShow(playerid, HelpDescTD[playerid][HelpDescBack]);
    PlayerTextDrawShow(playerid, HelpDescTD[playerid][HelpDescClose]);
    if(HelpDescSelected[playerid] == -1)
    {
        for(new i = 0; i < HelpDescVisibleRows[playerid]; i++)
            PlayerTextDrawShow(playerid, HelpDescTD[playerid][HelpDescRows][i]);
        if(HelpDescPage[playerid] > 0) PlayerTextDrawShow(playerid, HelpDescTD[playerid][HelpDescPrev]);
        if((HelpDescPage[playerid] + 1) * HELP_DESC_ROWS < HelpDesc_GetVisibleCount(playerid))
            PlayerTextDrawShow(playerid, HelpDescTD[playerid][HelpDescNext]);
    }
    SelectTextDraw(playerid, 0xFFFFFFFF);
    return 1;
}

stock HelpDesc_Show(playerid, mode)
{
    if(mode == HELP_DESC_ADMIN && pData[playerid][pAdmin] < 1)
        return PermissionError(playerid);
    if(mode == HELP_DESC_PLAYER && !pData[playerid][IsLoggedIn])
        return Error(playerid, "Kamu harus login untuk membuka Help.");

    if(HelpDescOpen[playerid]) HelpDesc_Destroy(playerid);
    HelpDescMode[playerid] = mode;
    HelpDescCategory[playerid] = -1;
    HelpDescSelected[playerid] = -1;
    HelpDescPage[playerid] = 0;
    return HelpDesc_Render(playerid);
}

stock HelpDesc_HandleClick(playerid, PlayerText:clickedid)
{
    if(!HelpDescOpen[playerid]) return 0;

    if(clickedid == HelpDescTD[playerid][HelpDescClose])
    {
        HelpDesc_Destroy(playerid);
        CancelSelectTextDraw(playerid);
        return 1;
    }
    if(clickedid == HelpDescTD[playerid][HelpDescBack])
    {
        if(HelpDescSelected[playerid] != -1)
            HelpDesc_SelectedReset(playerid);
        else if(HelpDescCategory[playerid] != -1)
        {
            HelpDescCategory[playerid] = -1;
            HelpDescPage[playerid] = 0;
        }
        else
        {
            HelpDesc_Destroy(playerid);
            CancelSelectTextDraw(playerid);
            return 1;
        }
        HelpDesc_Render(playerid);
        return 1;
    }
    if(clickedid == HelpDescTD[playerid][HelpDescPrev])
    {
        if(HelpDescPage[playerid] > 0) HelpDescPage[playerid]--;
        HelpDesc_Render(playerid);
        return 1;
    }
    if(clickedid == HelpDescTD[playerid][HelpDescNext])
    {
        HelpDescPage[playerid]++;
        HelpDesc_Render(playerid);
        return 1;
    }
    for(new row = 0; row < HELP_DESC_ROWS; row++)
    {
        if(clickedid != HelpDescTD[playerid][HelpDescRows][row]) continue;
        new item = HelpDescRowMap[playerid][row];
        if(item == -1) return 1;

        if(HelpDescCategory[playerid] == -1)
            HelpDescCategory[playerid] = item;
        else
            HelpDescSelected[playerid] = item;

        HelpDescPage[playerid] = 0;
        HelpDesc_Render(playerid);
        return 1;
    }
    return 0;
}

stock HelpDesc_SelectedReset(playerid)
{
    HelpDescSelected[playerid] = -1;
    return 1;
}
