# DRAF matriks Edit Penugasan (untuk dikoreksi PO) — 2026-12-16

Status: DRAF. Bagian "Perilaku sistem saat ini" adalah fakta hasil uji di staging (https://oms-staging.prahu-hub.com), bukan keputusan. Bagian "Aturan menurut spec" dan "Selisih" hanya pembanding. Yang perlu diputuskan PO ada di bagian "Pertanyaan untuk PO".

Metode: semua gating diuji lewat menu Aksi ('...'), bukan URL `/edit` langsung. Admin = akun #1, Vendor = akun #2 (PT. Intan Emas Permata (IK)). Bukti dan skrip: `artifacts/matriks-20261216/`, `artifacts/verif-20261215/`, `artifacts/verif-20261214-b/`. Laporan teknis: `results/_draf-matriks-edit-penugasan__20261216.md`.

Entitlement tenant saat uji: OMS-only (+8 add-on). Karena itu **Mode Penugasan tidak tampil** di mana pun dan "Isi Kendala"/"Alihkan Armada" tidak ada di menu (lihat sel belum teruji).

## 0. Cara membaca

Legenda sel "UI":
- **B** = bisa diubah (diketik/dipilih, tombol Simpan aktif).
- **RO** = hanya teks (read-only) di halaman Edit.
- **TT** = tidak tampil karena jenis/metode (bukan karena status).
- **-** = Edit tidak ada di menu Aksi (halaman Edit tidak bisa dibuka lewat menu).
- **?** = belum teruji (alasan di bagian 7).

Legenda "Server (PUT)": angka HTTP dari `PUT /api/penugasan/{id}` yang benar-benar dikirim. `200` = diterima dan data berubah. `409` = `CANNOT_EDIT_IN_PROGRESS`. `403` = `OPERATIONAL_CONTROL_LOCKED`.

Tahap Dalam Perjalanan: BM = Berangkat Muat, SM = Selesai Muat, BBk = Berangkat Bongkar, SBs = Selesai Bongkar sebagian. Status di sistem hanya 3: Belum Berangkat (BB), Dalam Perjalanan (DP), Selesai.

Kemampuan membuat data: lewat UI hanya tahap Selesai Muat dan Selesai Bongkar yang bisa diisi di Isi Data Tracking. Tahap BM dan BBk hanya ada di data lama pihak lain (dibaca saja).

## 1. Matriks sisi ADMIN (penugasan dikelola Admin, mis. vendor PT Alexa Powell Trucks)

### 1.1 Gate level halaman/menu (berlaku semua jenis dan metode)

| Status / tahap | Edit di menu Aksi | Halaman Edit | Server (PUT) | Teruji |
|---|---|---|---|---|
| Belum Berangkat | ada | form penuh | 200 | FTL, FCL, LCL (UI dan PUT) |
| DP, BM | ada (FCL); FTL ? | form penuh (FCL) | ? tidak ada data milik kita | FCL UI saja |
| DP, SM | ada | form penuh | 200 | FTL, FCL, LCL (UI dan PUT) |
| DP, BBk | ada (FTL) | form penuh | ? | FTL UI saja (data pihak lain) |
| DP, SBs | ada | form penuh | 200 | FTL |
| Selesai (tahap apa pun) | **hilang** (juga Isi Data Tracking hilang) | tidak bisa dibuka lewat menu | **409** | FTL, LCL (PUT); semua jenis (menu) |

Menu Aksi Admin (OMS-only): FTL/LTL = Detail, Bagikan Tracking, Edit, Isi Data Tracking, Riwayat Perubahan. FCL/LCL Door to Door dan CY to Door = ditambah Penugasan Sopir Bongkar. Door to CY dan CY to CY = seperti FTL. Selesai = Detail, Bagikan Tracking, Riwayat Perubahan. Tidak ada item yang disabled/bertooltip.

### 1.2 Field FTL / LTL (sama di semua tahap Belum Berangkat sampai SBs)

| Field | BB | BM | SM | BBk | SBs | Selesai | Server (PUT) BB/SM/SBs/Selesai |
|---|---|---|---|---|---|---|---|
| Info Order (ID, Vendor, Kota, Jenis Armada, Tgl Muat) | RO | RO | RO | RO | RO | - | - |
| Armada: Pilih Master / Isi Manual | B | ? | B | B | B | - | 200 / 200 / 200 / 409 |
| No. Polisi (manual) atau Armada (master) | B | ? | B | B | B | - | 200 / 200 / 200 / 409 |
| Jenis Armada (manual) | B | ? | B | B | B | - | 200 / 200 / ? / 409 |
| Sopir (master atau manual) + No. WA | B | ? | B | B | B | - | 200 / 200 / 200 / 409 |
| Armada/Sopir Bongkar | TT | TT | TT | TT | TT | - | - |
| Mode Penugasan | TT (tenant OMS-only) | TT | TT | TT | TT | - | ? |

LTL: struktur form sama dengan FTL; hanya BB dan SM yang teruji (UI), PUT tidak diuji khusus LTL.

### 1.3 Field FCL

| Field | Metode | BB | BM | SM | SB (Selesai Bongkar) | Selesai | Server (PUT) BB/SM/Selesai |
|---|---|---|---|---|---|---|---|
| Info Order (+ Pelabuhan, Jenis/Jumlah Kontainer, Metode) | semua | RO | RO | RO | RO | - | - |
| **Jenis Kontainer** | semua | RO di UI | RO | RO | RO | - | **API menerima** `jenisKontainerId` (200, nilai berubah; celah UI vs API, uji 14-12) |
| No. Kontainer | semua | B | B | B | B | - | 200 / 200 / 409 |
| No. Segel | semua | B | B | B | B | - | 200 / 200 / 409 |
| Armada Muat (master/manual), No. Polisi muat | D2D, D2CY | B | B | B | B | - | 200 / 200 / 409 |
| Jenis Armada muat | D2D, D2CY | B | B | B | B | - | 200 / 200 / 409 |
| Sopir Muat + WA | D2D, D2CY | B | B | B | B | - | 200 / 200 / 409 |
| Armada/Sopir Muat | CY2D, CY2CY | TT | TT | TT | TT | - | - |
| Armada/Sopir Bongkar | D2D, CY2D | TT di Edit (lewat menu "Penugasan Sopir Bongkar") | TT | TT | TT | - | - |
| Jadwal Kapal (Direct/Connecting, Pelayaran, Nama Kapal, Voyage, Closing, ETD, ETA, kapal connecting) | semua | **RO (teks)** | RO | RO | RO | - | 200 tetapi **diabaikan** (jadwal order tidak berubah, uji 14-12 FBL-2) |
| Mode Penugasan | semua | TT (OMS-only) | TT | TT | TT | - | ? |

Catatan: FCL BBk (Berangkat Bongkar) tidak ada di staging (? untuk kolom itu). SB di tabel ini = tahap Selesai Bongkar pada status DP (D2D BB ke SB teruji sebagai UI).

### 1.4 Field LCL

| Field | BB | DP, CY (tanpa tahap) | SM | Selesai | Server (PUT) BB/SM/Selesai |
|---|---|---|---|---|---|
| Info Order, Jenis Kontainer | RO | RO | RO | - | - |
| No. Kontainer, No. Segel | B | B | B | - | 200 / ? / 409 |
| Armada, No. Polisi, Jenis Armada, Sopir + WA muat (khusus Door to *) | B | TT (CY) | B | - | 200 / 200 / 409 |
| **Jadwal Kapal: Direct/Connecting** | **B** | **B** | **B** | - | 200 / 200 / 409 |
| **Pelayaran** | **B** | **B** | **B** | - | 200 (dikirim ulang apa adanya); pergantian pelayaran hanya teruji di UI (14-12) |
| **Nama Kapal, Voyage** | **B** | **B** | **B** | - | 200 / **200 dan tersimpan di order** / 409 |
| Closing Time, ETD, ETA | B (date picker aktif; nilai tidak diubah saat uji) | B | B | - | dikirim ulang apa adanya, 200 |
| Kapal Connecting (pelabuhan, ETD) | B | B | B | - | ? |
| Armada/Sopir Bongkar | TT | TT | TT | - | - |
| Mode Penugasan | TT | TT | TT | - | ? |

Bukti PUT LCL Selesai Muat (16-12): order AUTOTEST ORD7385858173, Edit via menu, ubah Nama Kapal + Voyage, PUT 200, dibuka ulang: nilai baru tampil. LCL Selesai: ORD7385858368 PUT 409 `CANNOT_EDIT_IN_PROGRESS`.

## 2. Matriks sisi VENDOR (Vendor #2, PT. Intan Emas Permata (IK))

Semua penugasan di Daftar Penugasan Vendor #2 (45 baris) berstatus "dikelola vendor". Vendor tidak melihat penugasan yang dikelola Admin di daftarnya.

### 2.1 Isi menu Aksi Vendor (45 baris, tidak ada yang disabled)

| Jenis / metode | Belum Berangkat | DP (BM, SM) | Selesai |
|---|---|---|---|
| FTL, LTL, FCL CY to CY | Detail, **Edit**, Isi Data Tracking | Detail, **Edit**, Isi Data Tracking | **Detail saja** |
| FCL/LCL Door to Door (dan CY to Door) | Detail, **Edit**, Isi Data Tracking, Penugasan Sopir Bongkar | idem | **Detail saja** |

Beda dengan menu Admin: Vendor **tidak punya** "Bagikan Tracking" dan "Riwayat Perubahan". Isi Kendala/Alihkan Armada tidak ada (OMS-only).

### 2.2 Field dan Simpan (Edit dibuka lewat menu Aksi)

| Jenis | Field | BB | DP BM | DP SM | DP BBk/SBs | Selesai | Server (PUT) BB / SM / Selesai |
|---|---|---|---|---|---|---|---|
| FTL | Armada/No. Polisi, Jenis Armada, Sopir + WA | B (Simpan nyata 200) | B (UI) | B (Simpan nyata 200) | ? (tak ada data) | - | 200 / 200 / **409** |
| LTL | idem | B (UI) | ? | ? | ? | ? | ? |
| FCL D2D | No. Kontainer, No. Segel | B (200) | B (UI) | B (200) | ? | - | 200 / 200 / 409 |
| FCL D2D | Armada muat, nopol, Jenis Armada, Sopir muat | B (UI) | B (UI) | B (200, nopol) | ? | - | ? / 200 / 409 |
| FCL | Jadwal Kapal | RO (teks) | RO | RO | ? | - | - |
| FCL CY to CY | No. Kontainer, No. Segel saja | B (UI) | ? | ? | ? | - | ? |
| LCL D2D | No. Kontainer, No. Segel, Armada/Sopir muat | B (200) | ? | B (200) | ? | - | 200 / 200 / 409 |
| LCL D2D | **Jadwal Kapal (Nama Kapal, Voyage, Pelayaran, tanggal)** | **B (200, tersimpan)** | ? | **B (200, tersimpan)** | ? | - | 200 / 200 / 409 |

Tidak ada kunci per field di status/tahap mana pun (12 halaman Edit dibuka lewat menu, setiap kontrol dicoba; 0 disabled, 0 readonly; banner "mode read-only" tidak muncul untuk Vendor di penugasannya sendiri). Penugasan mode "SOPIR" (data lama) menampilkan dropdown master (Armada*, Sopir*) sebagai default, tetapi pilihan Isi Data Manual masih bisa diganti (UI).

### 2.3 Silang Admin dan Vendor

| Aksi | Hasil |
|---|---|
| Admin PUT penugasan **dikelola vendor** (BB, SM, Selesai; FTL/FCL/LCL) | **403** `OPERATIONAL_CONTROL_LOCKED` "Penugasan ini dikelola oleh vendor — sisi shipper hanya dapat melihat (mode read-only)". Pada Selesai tetap 403 (bukan 409): cek kepemilikan didahulukan. Menu Admin tidak menawarkan Edit. |
| Vendor PUT penugasan **dikelola Admin** (BB) | **403** `OPERATIONAL_CONTROL_LOCKED` "Penugasan ini dikelola oleh admin — Anda hanya dapat melihat (mode read-only)". Daftar Vendor tidak memuatnya; `GET tracking-context` = 404 "Penugasan tidak ditemukan". |
| Vendor PUT penugasan sendiri Selesai | **409** `CANNOT_EDIT_IN_PROGRESS` (isi diubah maupun tidak) |
| Vendor Edit penugasan sendiri BB / SM | 200, data berubah |

## 3. Aturan yang tampak berlaku sekarang (bahasa sederhana)

1. Ada dua kunci saja, keduanya ditegakkan di tampilan dan di server:
   - **Penugasan Selesai tidak bisa diedit.** Item Edit (dan Isi Data Tracking) hilang dari menu, server menolak 409.
   - **Penugasan hanya bisa diedit oleh pengelolanya.** Pengelola = Admin untuk vendor "dikelola admin", = Vendor untuk vendor "dikelola vendor". Pihak lain: Edit hilang dari menu, server menolak 403. Ini bergantung pada vendor, bukan siapa yang membuat penugasan.
2. **Tidak ada kunci per tahap sebelum Selesai.** Dari Belum Berangkat sampai Selesai Bongkar sebagian, Edit tersedia dan semua field aktif: nopol/armada, Jenis Armada, sopir + WA, No. Kontainer, No. Segel. Server menerima (200). Berlaku sama untuk Admin dan Vendor.
3. **No. Kontainer dan No. Segel bisa diubah sampai Selesai** (spec: hanya sampai Belum Berangkat).
4. **Nopol/armada/sopir bisa diubah setelah Selesai Muat** (spec: terkunci setelah Selesai Muat), FTL, LTL, FCL, LCL.
5. **Jadwal Kapal: FCL read-only di semua status. LCL bisa diedit dari Belum Berangkat sampai Selesai Muat (Admin dan Vendor), dan server menyimpannya ke order.** Setelah Selesai, Edit hilang.
6. **Info Order read-only** di UI, tetapi server menerima perubahan Jenis Kontainer lewat API (celah kecil UI vs API).
7. **Mode Penugasan tidak muncul** di tenant OMS-only; semua penugasan otomatis mode Pengurus.
8. Armada/Sopir Bongkar tidak diedit di halaman Edit; diisi lewat menu "Penugasan Sopir Bongkar" (FCL/LCL Door to Door dan CY to Door).
9. Pengguna tidak melihat alasan: item yang tak boleh dihilangkan begitu saja (tanpa tooltip). Modal "Tidak Bisa Edit" dan banner "mode read-only" hanya muncul jika URL `/edit` dibuka langsung.

## 4. Aturan menurut spec (oms017-penugasan-tracking.analysis.md)

| REQ | Isi |
|---|---|
| REQ-075 | Informasi Order di Edit read-only. |
| REQ-076 | FTL/LTL: nopol/armada (dan sopir) bisa diubah sampai Selesai Muat; sesudahnya terkunci. |
| REQ-077 | FCL/LCL: nopol/armada bisa diubah sampai Selesai Muat; sesudahnya terkunci. |
| REQ-078 | FCL/LCL: No. Kontainer dan No. Segel hanya sampai Belum Berangkat; sesudahnya terkunci di Edit (perubahan lewat form Selesai Muat, REQ-063). |
| REQ-079 | Jadwal Kapal bisa diubah sampai Selesai Muat; sesudahnya terkunci. |
| REQ-091 | Jadwal Kapal FCL read-only di Edit Penugasan (perubahan tidak mungkin lewat Edit maupun Tambah Penugasan). |
| (REQ-007/060-062 area lain) | Selesai: hanya 3 item menu dasar. |

Catatan: spec tidak menyebut Vendor sama sekali di Edit; belum ada matriks Edit Penugasan dari PO (matriks 2026-11-26 hanya untuk Edit Order).

## 5. Selisih (sistem sekarang vs spec)

| # | Aspek | Spec | Sistem sekarang | Sifat |
|---|---|---|---|---|
| S1 | Nopol/armada/sopir FTL/LTL setelah Selesai Muat | terkunci (REQ-076) | bisa diubah, 200 (Admin dan Vendor) | tidak sesuai; menunggu matriks PO (REG-04) |
| S2 | Nopol/armada FCL/LCL setelah Selesai Muat | terkunci (REQ-077) | bisa diubah, 200 | tidak sesuai |
| S3 | No. Kontainer/Segel setelah Belum Berangkat | terkunci (REQ-078) | bisa diubah sampai Selesai, 200 | tidak sesuai |
| S4 | Jadwal Kapal FCL | read-only (REQ-091) | read-only, server mengabaikan | sesuai |
| S5 | Jadwal Kapal LCL | REQ-079: terkunci setelah SM; REQ-091 hanya menyebut FCL | editable BB sampai SM, tersimpan | bertentangan dengan REQ-079 setelah SM; BB perlu keputusan (REG-05) |
| S6 | Jenis Kontainer read-only | read-only (REQ-075) | read-only di UI, server menerima | celah UI vs API (REG-10) |
| S7 | Info Order read-only | RO | RO | sesuai |
| S8 | Selesai | (REQ-007) hanya 3 item menu; edit tidak mungkin | Edit hilang, server 409 | sesuai |
| S9 | Vendor edit penugasan sendiri | spec tidak menyebut | bisa, tanpa kunci per tahap; menu Vendor tanpa Bagikan Tracking dan Riwayat Perubahan | spec belum mengatur (baru) |
| S10 | Pengelola lain | spec tidak menyebut | 403 server + Edit hilang (konsisten) | spec belum mengatur; perilaku tampak benar |
| S11 | Alasan penolakan | - | tanpa tooltip; pesan 403/409 beda dari modal URL | UX Low |

## 6. Pertanyaan untuk PO

1. Setelah **Selesai Muat**, apakah nopol/armada/sopir (FTL, LTL, FCL, LCL) memang harus terkunci (REQ-076/077), atau tetap bisa diubah sampai Selesai (perilaku sekarang)? Bila terkunci, bagaimana jika sopir/armada diganti di tengah jalan (Alihkan Armada hanya di tenant TMS)?
2. **No. Kontainer dan No. Segel**: terkunci sejak Berangkat/Selesai Muat (REQ-078, perubahan hanya via form Selesai Muat) atau terbuka sampai Selesai? Bagaimana setelah Selesai Bongkar sebagian?
3. **Jadwal Kapal LCL**: boleh diedit di Belum Berangkat? Sampai tahap mana? Atau read-only seperti FCL (REQ-091)? Apakah perubahan jadwal LCL ikut mengubah order (sekarang ya, dampak ke semua penugasan order itu)?
4. **Jenis Kontainer** (dan Jenis Armada order): apakah server harus menolak perubahan lewat API?
5. **Vendor** yang mengelola penugasannya sendiri: apakah aturan kunci per tahap sama dengan Admin? Perlu "Bagikan Tracking" dan "Riwayat Perubahan" di menu Vendor?
6. Pengelola: apakah benar kepemilikan edit mengikuti vendor (dikelola Admin atau dikelola Vendor), bukan siapa pembuat? Bila Vendor dikelola Admin, siapa yang mengganti sopir?
7. Perlu pesan penjelas (tooltip atau item disabled) saat Edit tidak tersedia, atau cukup item hilang?
8. Tahap **Berangkat Muat/Berangkat Bongkar**: masih ada di desain? Di UI Isi Data Tracking hanya Selesai Muat dan Selesai Bongkar yang bisa diisi, tetapi data lama masih bertahap itu.
9. Untuk tenant dengan TMS: apakah aturan kunci sama untuk Mode "Sopir" (data masuk apps) dan "Pengurus"? Mode Penugasan setelah dibuat read-only di Edit?
10. Setelah penugasan Selesai, apakah koreksi data (typo nopol) perlu jalur khusus (mis. Admin override)? Sekarang tidak ada jalur.

## 7. Sel belum teruji dan alasan

| Sel | Alasan |
|---|---|
| FTL/LTL tahap BM, Admin-managed (UI dan PUT) | Satu-satunya data FTL BM di staging dikelola vendor (Edit hilang untuk Admin); UI Isi Data Tracking tidak bisa menghasilkan tahap BM |
| Semua jenis tahap BBk (Berangkat Bongkar): server PUT; FCL BBk | Tidak bisa dibuat via UI; data lama FTL BBk milik pihak lain, hanya dibaca (UI form B, Simpan tidak dikirim) |
| BM server PUT (semua jenis) | Sama: tak ada data milik kita di tahap BM |
| LTL BM/BBk/SBs/Selesai; FCL BBk | Tidak tersedia di staging |
| LTL PUT dan Vendor LTL SM | Struktur sama dengan FTL; tidak dibuat order LTL tersendiri (hemat data) |
| Vendor FCL CY to CY, tahap DP, Vendor FCL D2D BM server PUT | Hanya UI dibaca pada data pihak lain (tulis diblokir) |
| Vendor BM/BBk/SBs server PUT | Tidak ada data milik kita di tahap itu |
| Mode Penugasan (Admin dan Vendor) | Tenant OMS-only; mengubah entitlement dilarang. Teruji sebelumnya (12-13) hanya di Tambah Penugasan, bukan di Edit |
| Isi Kendala / Alihkan Armada di menu | Hanya ada di tenant TMS (entitlement tidak diubah) |
| Date picker Closing/ETD/ETA LCL: pergantian tanggal | Kontrol aktif; Simpan menyimpan nilai asli; pergantian tanggal tidak diuji |
| Kapal Connecting LCL: Simpan | Dibuka dan bisa diubah di UI (14-12), tidak ada order uji Connecting |
| Vendor Edit lewat URL `/edit` langsung pada Selesai | Bukan jalur UI yang sah; tidak diuji (hanya menu) |
| Penugasan mode SOPIR (TMS-era) Simpan | Data lama pihak lain, Simpan tidak dikirim |
| Batalkan order uji | Order dengan penugasan Dalam Perjalanan/Selesai tidak bisa dibatalkan lewat UI (dialog tidak menampilkan ID); tersisa 5 order AUTOTEST-20261216 (lihat laporan teknis) |
