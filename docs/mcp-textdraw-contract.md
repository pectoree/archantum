# MCP TextDraw Tool Contract

> Audit sumber: `.github/workflows/mcp-bridge.yml` menjalankan `tools/list` terhadap MCP server `samp-mcp-server` versi `1.0.13`, protocol `2025-03-26`. Parameter di bawah disalin dari `inputSchema` pada artifact `tools-list.json`. Efek operasional dijelaskan dari deskripsi tool; efek yang tidak dijamin oleh schema ditandai sebagai perlu verifikasi.
>
> **Batas audit:** tidak ada tool MCP yang dipanggil dalam tahap dokumentasi ini. Khususnya `set_server_root`, `textdraw_import`, `textdraw_preview`, dan `textdraw_export` belum dieksekusi.

## Ringkasan efek

| Tool | Parameter wajib | Efek |
|---|---|---|
| `set_server_root` | `path: string` | Mengubah root project yang sedang digunakan MCP dan memicu deteksi konfigurasi/tracking project. Bukan read-only. |
| `textdraw_list` | Tidak ada | Read-only; membaca daftar project/definisi, statistik, dan warning validasi. |
| `textdraw_create` | `name: string` | Mengubah state project dengan menambahkan definisi TextDraw JSON. |
| `textdraw_update` | `textdraw: string` | Mengubah definisi TextDraw yang cocok. Hanya field yang dikirim yang diubah. |
| `textdraw_delete` | `targets: string[]` | Menghapus satu atau lebih definisi dari project. |
| `textdraw_import` | `path: string` | Mengubah project dengan mengimpor definisi dari file/direktori. Mode `replace` berisiko menghapus isi project lama terlebih dahulu. |
| `textdraw_preview` | Tidak ada | Membuat halaman preview; dapat menulis PNG tekstur dan, dengan `serve=true`, memulai server editor lokal. |
| `textdraw_preview_server` | `action: string` | Mengubah state server preview untuk `start`/`stop`; `status` bersifat baca status. |
| `textdraw_export` | `mode: string` | Membaca project dan menghasilkan representasi Pawn/Markdown/JSON. Schema tidak menyatakan path output atau penulisan file; perlakukan sebagai output respons sampai implementasi diverifikasi. |

## Parameter kontrak

Semua tool memakai JSON object. Schema menyatakan `additionalProperties: false`, sehingga parameter di luar daftar berikut tidak boleh dikirim. Tipe `number` berarti angka JSON; `boolean` berarti `true`/`false`; `array<number>` berarti array angka.

### `set_server_root`

Deskripsi server: menunjuk MCP server ke direktori project SA-MP, lalu otomatis mendeteksi konfigurasi dan melacak project.

- Wajib:
  - `path: string` — path absolut direktori root server SA-MP.
- Opsional:
  - `host: string` — override IP server; default dideteksi dari `server.cfg` atau `127.0.0.1`.
- Efek: **mengubah state konfigurasi/root MCP**. Bukan operasi baca saja.
- Risiko:
  - `path` adalah lokasi filesystem pada mesin/panel tempat proses MCP berjalan. Itu **bukan** path folder di repo GitHub Actions, dan bukan otomatis path checkout GitHub.
  - Setelah root diarahkan ke folder panel, operasi import/preview/export akan bekerja terhadap data di panel tersebut.
  - Karena itu, hasil export tidak otomatis menjadi commit atau file di repo GitHub.
  - Salah memilih root berpotensi membuat MCP membaca atau menulis project yang salah. Jangan jalankan sebelum path absolut panel dikonfirmasi dan akses foldernya diaudit.

### `textdraw_list`

Deskripsi server: menampilkan TextDraw dalam project tersimpan di `.samp-mcp/textdraws`; tanpa nama project, menampilkan daftar project. Mengembalikan definisi, statistik, dan warning validasi.

- Wajib: tidak ada.
- Opsional:
  - `project: string` — nama project; default `default`.
  - `group: string` — filter nama group.
  - `target: string` — enum `all | global | player`.
  - `search: string` — substring filter pada nama, teks, atau group.
- Efek: **read-only** menurut deskripsi tool.

### `textdraw_create`

Deskripsi server: membuat TextDraw dalam project; definisi disimpan sebagai JSON di bawah server root dan dapat ditinjau, diberi version control, lalu diekspor ke Pawn. Mendukung properti SA-MP termasuk sprite TXD (font 4) dan model preview (font 5).

- Wajib:
  - `name: string` — nama variabel Pawn, misalnya `gLogo` atau `PlayerHud`.
- Opsional:
  - `project: string` — project; default `default`.
  - `text: string` — teks; untuk sprite font 4 format `txdname:texturename`; underscore (`_`) dirender sebagai spasi.
  - `target: string` — enum `global | player`; default global.
  - `x: number`, `y: number` — posisi pada grid TextDraw 640×448.
  - `letterWidth: number`, `letterHeight: number` — ukuran karakter (`TextDrawLetterSize`).
  - `textSizeX: number`, `textSizeY: number` — ukuran box/area klik (`TextDrawTextSize`).
  - `font: number` — 0–3 font HUD/Arial/display, 4 sprite TXD, 5 model preview 3D.
  - `alignment: number` — 1 kiri, 2 tengah, 3 kanan.
  - `color: string` — warna teks; format SA-MP ARGB `0xRRGGBBAA` atau CSS `#RRGGBB(AA)` (urutan RGBA).
  - `boxColor: string` — warna box ARGB; alpha 0 membuat box tidak terlihat.
  - `background: string` — warna `TextDrawBackgroundColor` (ARGB).
  - `shadow: number` — ukuran `TextDrawSetShadow`.
  - `outline: number` — ukuran `TextDrawSetOutline`.
  - `proportional: boolean` — `TextDrawSetProportional`.
  - `box: boolean` — `TextDrawUseBox`.
  - `selectable: boolean` — `TextDrawSetSelectable`; area klik memerlukan `textSizeX` dan `textSizeY`.
  - `previewModel: number` — model ID untuk preview font 5.
  - `previewRot: number[]` — rotasi `[rx, ry, rz]`.
  - `previewZoom: number` — zoom preview.
  - `previewVehCol: number[]` — warna kendaraan `[colour1, colour2]`.
  - `image: string` — path bitmap PNG/JPG di dalam server root, dipakai pada halaman preview UI.
  - `group: string` — kategori untuk filter dan bulk export.
  - `note: string` — catatan bebas.
- Efek: **mengubah file/state project**, karena definisi disimpan sebagai JSON di server root.

### `textdraw_update`

Deskripsi server: memperbarui satu TextDraw berdasarkan ID atau nama variabel Pawn. Hanya field yang dikirim yang berubah.

- Wajib:
  - `textdraw: string` — ID TextDraw atau nama variabel Pawn yang dicari.
- Opsional:
  - `project: string` — project; default `default`.
  - `name: string` — mengganti nama variabel Pawn.
  - `id: string` — mengganti internal ID.
  - `visible: boolean` — apakah ditampilkan secara default pada halaman preview.
  - `text: string` — teks/sprite.
  - `target: string` — enum `global | player`.
  - `x: number`, `y: number`.
  - `letterWidth: number`, `letterHeight: number`.
  - `textSizeX: number`, `textSizeY: number`.
  - `font: number`, `alignment: number`.
  - `color: string`, `boxColor: string`, `background: string`.
  - `shadow: number`, `outline: number`.
  - `proportional: boolean`, `box: boolean`, `selectable: boolean`.
  - `previewModel: number`, `previewRot: number[]`, `previewZoom: number`, `previewVehCol: number[]`.
  - `image: string`, `group: string`, `note: string`.
- Efek: **mengubah file/state project**.

### `textdraw_delete`

Deskripsi server: menghapus satu atau beberapa TextDraw berdasarkan ID atau nama variabel Pawn.

- Wajib:
  - `targets: string[]` — daftar ID atau nama variabel yang akan dihapus.
- Opsional:
  - `project: string` — project; default `default`.
- Efek: **mengubah file/state project dan destruktif**. Periksa daftar target dan backup sebelum pemanggilan.

### `textdraw_import`

Deskripsi server: mengimpor TextDraw dari kode `TextDrawCreate`/`CreatePlayerTextDraw` beserta setter `TextDraw*` dan entri `AddSimpleModel` di file `.pwn`/`.inc`, JSON project samp-mcp, atau JSON project TextDrawEditor Leonardo541. Path dapat berupa file atau direktori.

- Wajib:
  - `path: string` — file/direktori; relatif terhadap server root atau absolut.
- Opsional:
  - `project: string` — project tujuan; default `default`.
  - `mode: string` — enum `merge | replace`; default `merge`.
- Efek: **mengubah file/state project**.
- Risiko mode:
  - `merge`: menggabungkan; definisi dengan nama sama diperbarui.
  - `replace`: mengosongkan project lebih dahulu, kemudian mengimpor. Berisiko kehilangan definisi yang sudah ada jika sumber tidak lengkap atau salah.
- Sebelum eksekusi, validasi path, isi sumber, project tujuan, mode, dan backup.

### `textdraw_preview`

Deskripsi server: merender seluruh TextDraw project menjadi halaman web HTML dengan tekstur tertanam, tanpa menjalankan server SA-MP. Grid 640×448 diskalakan; deskripsi menyebut dukungan box/alignment/warna/outline, sprite TXD font 4, dan placeholder model preview font 5. Dengan `serve=true`, tool juga memulai editor lokal yang dapat menggeser TextDraw dan menyimpan perubahan kembali ke project.

- Wajib: tidak ada.
- Opsional:
  - `project: string` — project; default `default`.
  - `serve: boolean` — memulai server preview/editor lokal pada 127.0.0.1.
  - `port: number` — port server preview; default 7788, memakai port bebas berikutnya jika sibuk.
  - `exportPng: boolean` — menulis tekstur TXD hasil decode sebagai PNG di samping halaman; default true.
  - `inlineAssets: boolean` — embed tekstur sebagai data URL agar halaman mandiri; default true.
  - `maxTextureSize: number` — downscale tekstur yang lebih besar; default 256.
- Efek:
  - Membuat output halaman preview.
  - `exportPng=true` dapat **menulis file PNG**.
  - `serve=true` **mengubah state proses** dengan memulai server editor lokal.
  - Editor dapat menyimpan perubahan ke project; jangan aktifkan pada tahap audit.
- Catatan akses: URL 127.0.0.1 mengacu pada mesin/panel tempat MCP berjalan, bukan otomatis dapat dibuka dari Android atau GitHub-hosted runner.

### `textdraw_preview_server`

Deskripsi server: mengelola server preview TextDraw live di 127.0.0.1. Saat aktif, halaman reload ketika file project berubah dan browser dapat menggeser TextDraw lalu menyimpan perubahan langsung ke project.

- Wajib:
  - `action: string` — enum `start | stop | status`.
- Opsional:
  - `project: string` — project; default `default`.
  - `port: number` — port pilihan; default 7788.
- Efek:
  - `status`: **read-only** terhadap status server.
  - `start`: **mengubah state proses** dengan memulai server.
  - `stop`: **mengubah state proses** dengan menghentikan server.
  - Perubahan melalui editor saat server aktif dapat **mengubah file project**.

### `textdraw_export`

Deskripsi server: menghasilkan kode Pawn siap pakai (statements, declarations, module lengkap), tabel Markdown, atau JSON mentah.

- Wajib:
  - `mode: string` — enum:
    - `statements`: create + setter statements.
    - `declarations`: deklarasi.
    - `module`: modul sistem `.inc` lengkap (y_hooks, OnGameModeInit/OnPlayerConnect, show/hide stocks).
    - `markdown`: tabel Markdown.
    - `json`: JSON mentah.
- Opsional:
  - `project: string` — project; default `default`.
  - `target: string` — enum `all | global | player`.
  - `group: string` — batasi ke satu group.
  - `name: string` — batasi ke satu TextDraw.
- Efek: **read-only terhadap definisi project**; menghasilkan data export sebagai respons tool. Schema/deskripsi yang tersedia tidak mendefinisikan parameter output path atau menyatakan bahwa file export ditulis. Untuk audit ini, jangan mengasumsikan file tersimpan di repo/panel sampai respons dan perilaku aktual diverifikasi.

## Usulan alur request berbasis commit

Tujuan: satu commit file request menjadi pemicu operasi MCP, tanpa perlu membuka `workflow_dispatch`.

### Format file

Simpan satu request per file, misalnya `mcp/requests/nama-operasi.json`:

```json
{
  "tool_name": "textdraw_export",
  "arguments": {
    "project": "archantum",
    "mode": "json",
    "target": "all"
  }
}
```

Kontrak file:
- `tool_name: string` — harus sama persis dengan nama tool dari `tools/list`.
- `arguments: object` — object argumen tool, divalidasi terhadap `inputSchema` yang didapat dari server saat runtime.
- Nama file sebaiknya deskriptif dan singkat; satu file mewakili satu operasi.
- Request tidak boleh menyimpan `MCP_URL`, `MCP_TOKEN`, session ID, atau credential. Credential hanya dari GitHub Secrets.
- Tambahkan allowlist tool dan validasi schema sebelum memanggil tool. Untuk operasi destruktif/berisiko seperti `set_server_root`, `textdraw_import` mode `replace`, `textdraw_delete`, dan preview editor, gunakan persetujuan eksplisit atau gate terpisah. Jangan mengeksekusi request berisiko hanya karena file baru di-commit.

### Alur workflow yang diusulkan

1. Trigger `push` pada branch `feature/mcp-bridge` dengan path `mcp/requests/**/*.json` (workflow file tetap dapat menjadi path pemicu konfigurasi).
2. Checkout commit yang memicu workflow, lalu temukan file request yang berubah pada commit tersebut. Jangan menjalankan semua request lama di folder pada setiap push.
3. Parse JSON; validasi bentuk `tool_name` dan `arguments`; tolak properti yang tidak dikenal.
4. Buka sesi Streamable HTTP baru: `initialize`, simpan `Mcp-Session-Id` hanya dalam memori job, kirim `notifications/initialized`.
5. Panggil `tools/list` saat runtime, cari `tool_name`, validasi `arguments` terhadap `inputSchema` resmi yang diterima.
6. Panggil `tools/call` hanya setelah validasi berhasil dan gate kebijakan operasi lolos.
7. Simpan respons JSON-RPC lengkap (termasuk `content`, `structuredContent` bila tersedia, `isError`, dan metadata aman) ke folder hasil job, lalu upload sebagai artifact. Jangan memasukkan token atau session ID ke artifact/log.
8. Nama artifact dapat memuat nama request dan commit SHA singkat. Artifact menjadi saluran untuk mengambil hasil kembali ke repo atau perangkat lokal.

### Mengambil hasil export kembali ke repo

Karena root MCP berada di panel, ada dua lokasi filesystem berbeda:

- **Panel MCP:** project TextDraw sumber dan file lokal hasil tool.
- **GitHub Actions runner:** checkout repo sementara; tidak otomatis melihat filesystem panel.

Rancangan yang disarankan:
1. Pilih `textdraw_export` mode `json` atau `statements` agar payload hasil tersedia dalam respons tool.
2. Workflow menyimpan payload respons tersebut sebagai file artifact, misalnya `results/nama-operasi/response.json` dan `results/nama-operasi/export.json` (jika respons berisi hasil export terstruktur/teks).
3. Untuk memasukkannya ke repo, gunakan langkah terpisah yang menyalin payload export ke path repo yang ditentukan dan membuat commit pada `feature/mcp-bridge`. Langkah ini harus dibatasi ke direktori output yang diizinkan, tidak pernah commit credential/session, dan sebaiknya memerlukan gate persetujuan.
4. Jika respons tool hanya mengembalikan path file panel dan bukan isi file, artifact workflow tidak dapat mengambil isi file itu sendiri. Diperlukan mekanisme transfer tambahan yang aman (misalnya tool read yang mengembalikan konten file, atau endpoint download terautentikasi yang memang disediakan MCP). Jangan menganggap runner GitHub dapat membaca path panel secara langsung.

**Rekomendasi:** gunakan isi respons `textdraw_export` sebagai sumber utama artifact; jadikan commit hasil ke repo langkah eksplisit setelah hasil ditinjau. Dengan begitu export tidak bergantung pada akses langsung GitHub Actions ke disk panel.

## Hal yang harus dipastikan sebelum implementasi workflow request

- [ ] Apakah `textdraw_export` mengembalikan payload lengkap di JSON-RPC response, dan batas ukuran responsnya.
- [ ] Bentuk aktual `content` / `structuredContent` untuk tiap mode export.
- [ ] Apakah `textdraw_preview` selalu menulis HTML, lokasi output-nya, dan apakah `exportPng` default true dapat dimatikan untuk audit aman.
- [ ] Lokasi root panel yang benar dan hak akses MCP sebelum `set_server_root`.
- [ ] Strategi diff commit agar hanya request baru/berubah yang dijalankan sekali; cegah replay request lama.
- [ ] Gate persetujuan untuk operasi yang mengubah project, mengubah root, menghapus data, atau memulai editor.
- [ ] Batas ukuran artifact dan sanitasi respons sebelum upload.

## Status tahap ini

- (✓) Kontrak schema dan deskripsi tool TextDraw dibaca dari artifact `tools-list.json`.
- (✓) Risiko pemisahan filesystem panel MCP vs GitHub runner didokumentasikan.
- (✓) Format request dan alur artifact diusulkan.
- (✓) Tidak ada tool MCP yang mengubah state/file dipanggil.
- (--) Belum mengubah workflow agar membaca `mcp/requests/`.
- (--) Belum menjalankan request atau menguji output export/preview.
- (--) Belum menyalin hasil export ke repo; menunggu audit dan persetujuan tahap implementasi.


## Implementasi commit-driven request bridge

Workflow `.github/workflows/mcp-bridge.yml` kini berjalan otomatis pada push ke `feature/mcp-bridge` jika workflow atau file `mcp/requests/*.json` berubah. Untuk setiap push, workflow membandingkan `github.event.before` dengan `github.sha` dan hanya memproses file request JSON yang berubah pada push tersebut. Push yang hanya mengubah file lain melewati eksekusi MCP.

Format request aktif:

```json
{
  "request_id": "tdlist-20261226-a1",
  "tool_name": "textdraw_list",
  "arguments": {
    "project": "default",
    "target": "all"
  }
}
```

Properti `confirm` opsional dan harus bernilai boolean. Gate operasi:
- **Hijau:** `textdraw_list`, `textdraw_export` otomatis.
- **Kuning:** `textdraw_create`, `textdraw_update`, `textdraw_import` (mode selain `replace`), dan `textdraw_preview` wajib `confirm: true`.
- **Merah:** `textdraw_delete`, `textdraw_import` mode `replace`, `set_server_root`, dan semua tool lain ditolak.

Setiap request menjalani pemeriksaan runtime terhadap `inputSchema` dari `tools/list` sebelum `tools/call`. Schema validation yang gagal menghentikan request sebelum tool dipanggil. Request ID diperiksa agar unik di folder request dan tidak pernah dipakai pada riwayat commit sebelumnya. Hasil tiap request diunggah sebagai artifact `mcp-<request_id>`; hasil tidak di-commit ke repo.

Pengujian read-only pertama:
- Request: `tdlist-20261226-a1`
- Tool: `textdraw_list`
- Project: `default`
- Hasil: berhasil; 1 TextDraw terbaca, 1 global dan 0 player.
- Artifact: `mcp-tdlist-20261226-a1` pada workflow run [51977980565](https://github.com/pectoree/archantum/actions/runs/51977980565).
- Tidak ada tool kuning atau merah yang dipanggil.
