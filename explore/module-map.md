# Module Map — OMS (PT. OMESH)

Hasil eksplorasi `/explore` pada 2026-08-22 (run ketiga; run pertama 2026-08-21). Update 2026-09-04 (pagi): re-explore fokus modul **Order** (`oms012-order-ftl-auto-stuffing`) — verifikasi cepat sidebar top-level + pemetaan detail 15 layar Order (lihat section "Detail Layar Modul Order"). **1 perubahan struktural** ditemukan pada grup Dashboard (lihat catatan di bawah tabel). Update 2026-09-04 (lanjutan): re-explore fokus varian **FCL** (`oms013-order-fcl-auto-stuffing`) — lihat section "Detail Layar Modul Order — Varian FCL". **Update 2026-09-05**: re-explore lanjutan FCL yang mengisi celah 2026-09-04 — layar berstatus **Ditugaskan** (popup No. Perjalanan multi-kontainer, Detail/Edit Order), Step 3 + modal "Lihat Detail", modal "Pilih Barang", sub-modal "Pilih Jenis Kontainer" — lihat section "Detail Layar Modul Order — Varian FCL, lanjutan 2026-09-05". **Update 2026-09-05 (siang)**: re-explore fokus **FTL 4 tipe pengiriman + perburuan toggle Auto Stuffing** (`oms014-order-ftl-fcl-normal`) — lihat section "Detail Layar Modul Order — Varian FTL Normal/Multi + status Auto Stuffing (oms014)". Dijalankan via **Playwright lokal headless** (`artifacts/explore-scripts/lib.js` + `probe-*.js`) karena browser Playwright MCP sedang dipegang sesi lain; hasil: toggle Auto Stuffing **tetap tidak ada** (Temuan #18), precondition data FTL kini terpenuhi. **Update 2026-09-06**: re-explore fokus varian **LTL/LCL** (`oms015-order-ltl-lcl-universal`) — lihat section "Detail Layar Modul Order — Varian LTL/LCL (oms015)". Hasil: precondition data (order Ditugaskan/Terkirim) kini terisi, tapi 2 bug-candidate major (FND-OMS015-01 filter Drop Point oleh Kota, FND-OMS015-05 checkbox harga default checked) **dikonfirmasi ulang masih reproduce**; gap lama ASM-035 (No. Resi tidak tampil di Detail Order) **sudah resolved**. **Update 2026-09-06 (lanjutan)**: re-explore fokus modul **Penugasan Tracking** (`oms017-penugasan-tracking`) — section detail layar pertama kali dibuat (sebelumnya hanya 1 baris ringkas basi). Hasil: FND-01/02 (filter) & FND-11 (Edit FCL tidak mengunci) **sudah fixed**; data 65 baris (pagination bisa diuji); gap order metode CY-*/Door-CY **masih ada**; 2 kandidat bug baru (Temuan #27, #28). **Update 2026-09-06 (lanjutan 2)**: re-explore fokus halaman publik **Public Tracking** (`oms022-public-tracking-improve`, route `/tracking` di luar sidebar admin) — section detail layar pertama kali dibuat + baris #27 di tabel modul. Hasil: 5 FND run `20260902-094941` **semuanya masih reproduce** (FND-OMS022-01 kini punya bukti dari order non-seed); verifikasi 4 digit **tidak bisa di-bypass** via URL; precondition Grup C sebagian terpenuhi (POS-030 via `ORD7556205186` 2 No. Perjalanan; EDG-017 via No. Resi LTL/LCL order Dibatalkan → "tidak ditemukan"); 3 koreksi selector-map (modal verifikasi auto-close saat salah, deep link auto-search, section baru "Cara Lacak Pengiriman"); Temuan #30–#34.

> **Sinkronisasi 2026-12-03**: tabel di bawah diperbarui mengikuti 3 putaran re-explore 2026-12-03 (lihat section "Re-explore General/Mendalam/Celah"). Sidebar Admin kini **27 route** (entitlement OMS+TMS), brand "Prahu Hub - OMS1". Catatan historis di kolom Catatan dipertahankan bila tidak bertentangan.

## Info Login & Environment

- **Base URL**: https://oms-staging.prahu-hub.com
- **Login**: Sukses percobaan pertama, redirect otomatis ke `/monitoring` (akses root `/` juga redirect ke sana).
- **Selector login terbukti**: `getByRole('textbox', {name:'Masukkan Email'})`, `getByRole('textbox', {name:'Masukkan Password'})`, `getByRole('button', {name:'Login'})`. Link "Lupa Password?" → `/lupa-password`.
- **Tenant/Perusahaan**: PT. OMESH — **tidak ada dialog pemilihan tenant** (single-tenant).
- **Role terdeteksi**: Administrator (akun `finance.roro1@gmail.com`). Seluruh 26 menu dapat diakses, tidak ada indikasi pembatasan role. Perbandingan lintas-role belum bisa dilakukan (akun #3 di `config/env.md` belum diisi).
- **Struktur sidebar (update 2026-09-04)**: 4 grup collapsible — **Dashboard** (Monitoring, Tracking & Location, Operasional, **Distribusi & Muatan** — route baru `/dashboard-distribusi`, menggantikan "Progres Pengiriman"), **Master Wilayah** (Provinsi/Kota/Kecamatan/Kelurahan), **Master Operasional** (Drop Point/Waktu Perjalanan/Pelabuhan/Pelayaran/Barang/Kemasan/Unit/Sopir/CS), **Pusat Notifikasi** (Pengaturan Notifikasi, Preferensi Notifikasi); sisanya item level-1. Total tetap 26 route.
- **Widget "Kuota Order"** persisten di sidebar bawah: **8/200 (4%)** per 2026-09-05 (1/200 pada 2026-08-22). Angka ini tidak berubah sepanjang sesi explore 2026-09-05 (tidak ada order/draft baru tersimpan); sesi siang (oms014) idem 8/200 sebelum & sesudah wizard FTL diisi sampai Step 4 berulang kali.
- **Login headless (Playwright lokal, 2026-09-05 siang)**: sukses dengan selector `getByPlaceholder('Masukkan Email'/'Masukkan Password')` + `button Login`; 2x timeout transient menunggu form login termuat (bukan kredensial ditolak), retry sukses tanpa indikasi lockout. Label role di header: "Administrator" (config: Admin Utama).
- **Update 2026-09-07 (fokus oms000-jenis-produk)**: entitlement live tenant = **products: [OMS] saja** (TMS tidak aktif), 6 add-on aktif (`AUTO_STUFFING`, `SERVICE_FTL/FCL/LTL/LCL`, `SERVICE_AIR_FREIGHT`). Sidebar Admin saat ini **25 route** (bukan 26) — `Dashboard ▸ Tracking & Location` hilang, sesuai aturan entitlement TMS-only (lihat baris #3 & #24, detail lengkap `explore/oms000-jenis-produk.md`). **Login Vendor** (`pengirim.ph2021@gmail.com`) redirect ke `/vendor-portal/order` (berbeda dari Admin `/monitoring`), bukan submenu di bawah struktur Admin — sidebar Vendor terpisah, tepat 6 item (Order, Penugasan Tracking, Master Armada, Master Sopir, Akun Saya, Pusat Notifikasi), semua route berprefix `/vendor-portal/*` kecuali Penugasan Tracking.
- **Browser MCP (verifikasi 2026-09-08)**: Playwright MCP default memakai channel Google Chrome sistem (tanpa fallback). **Brave** (`--executable-path /usr/bin/brave-browser`) terverifikasi: login Admin → `/monitoring` sukses, screenshot `artifacts/screenshots/explore/mcp-brave-login.png`, profil persisten `~/.cache/ms-playwright-mcp/mcp-chrome-<hash>` dipakai bersama Chrome/Brave sehingga sesi login terbawa tanpa login ulang. Error konsol 401 `POST /api/auth/refresh` saat membuka `/login` tanpa sesi = perilaku aplikasi (terjadi di Chrome maupun Brave), bukan masalah browser. Skrip Playwright lokal (`lib.js`, `playwright.config.js`) memakai Chromium bundled, independen dari Chrome/Brave.

## Tabel Modul

| # | Modul | Route | Jenis Halaman | Aksi Utama | Ada Dokumen Skenario? | Catatan |
|---|---|---|---|---|---|---|
| 1 | Dashboard ▸ Monitoring | /monitoring | Dashboard (peta + statistik) | Perbesar/Perkecil, Layar Penuh, filter "Semua Customer"/"Semua Kasus", link Riwayat → /monitoring/riwayat, link Lacak → /tracking-location?orderCode=... | Tidak | Halaman default setelah login |
| 2 | Dashboard ▸ Distribusi & Muatan | /dashboard-distribusi | Dashboard analitik (peta + utilitas) — detail di `shared/selector-map-dashboard.md` | Filter periode Harian/Mingguan/Bulanan/Pilih Tanggal (default Mingguan, 2026-11-20), dropdown Kota Asal/Tujuan, Export | **Ya** — `oms2324-dashboard` | **BARU 2026-09-04**, menggantikan posisi "Progres Pengiriman" (`/progres-pengiriman`, route lama sudah hilang dari sidebar). Isi halaman belum dipetakan, perlu explore/smoke lanjutan |
| 3 | Dashboard ▸ Tracking & Location | /tracking-location | Form pencarian + tab | Cari (disabled sampai ID Order & Nopol dipilih) | Tidak | Tab (2026-12-03): **Pengiriman Berjalan**/**Pengiriman Selesai** (sebelumnya Tracking Terkini/Riwayat Tracking). **Muncul lagi di sidebar** sejak TMS aktif (2026-11-27). **Entitlement-gated** (TMS-only, REQ-031 oms000): **hilang dari sidebar** saat entitlement live OMS-only (dikonfirmasi 2026-09-07, lihat `explore/oms000-jenis-produk.md`) — baris ini valid hanya saat produk TMS aktif |
| 4 | Dashboard ▸ Operasional | /dashboard-operasional | Dashboard analitik (chart) | Filter periode (Harian/Mingguan/Bulanan/Pilih Tanggal — Tahunan dihapus & default Mingguan sejak 2026-11-20), dropdown Tipe Order, Export | **Ya** — `oms2324-dashboard` | Breadcrumb "Dashboard", bukan "Beranda" seperti halaman lain (inkonsistensi kecil) |
| 5 | Order | /order | List/tabel (Daftar Order) | "Buat Order" (✅ berfungsi normal per 2026-09-04), "Batch Order", "Riwayat Pembatalan" (terbaca demikian 2026-12-03; peta lama menulis "Order Tidak Aktif" sejak 2026-11-23 — belum jelas revert atau beda versi; 113 data), Filter, kolom Aksi per baris | **Ya** — `oms012-order-ftl-auto-stuffing`, `oms013-order-fcl-auto-stuffing`, `oms014-order-ftl-fcl-normal`, `oms015-order-ltl-lcl-universal` | 166 data per 2026-09-04 (naik dari 14); per 2026-09-05: **34 order FCL** (4 Ditugaskan, 17 Menunggu Penugasan); per 2026-09-05 siang: **167 order total, 106 FTL** (46 Menunggu Penugasan, 13 Ditugaskan, 3 Proses Pengiriman, 17 Terkirim, 10 Dibatalkan, 17 draft-like) — lihat section oms014. Detail 15 layar: lihat section "Detail Layar Modul Order" di bawah; layar FCL status Ditugaskan/Step 3/Edit: section "lanjutan 2026-09-05" |
| 6 | Penugasan Tracking | /penugasan-tracking | List/tabel | "Tambah Penugasan", Filter (collapsed default, 9 field), Aksi per baris (Detail, **Bagikan Tracking**, Riwayat Perubahan — per 2026-12-03) | **Ya** — `oms017-penugasan-tracking` | **349 data / 18 halaman** per 2026-12-03 (65 baris / 4 halaman pada 2026-09-06) (naik dari 1 pada 2026-08-22) — pagination ≥20 kini bisa diuji. Detail layar: lihat section "Detail Layar Modul Penugasan Tracking (oms017)". Edit Penugasan **tanpa entry point UI** (hanya via URL `/penugasan-tracking/{uuid}/edit`) — Temuan #27 |
| 7 | Simulasi Muatan | /simulasi-muatan | Wizard/tool kalkulasi | Radio unit (Armada/Kontainer), "Pilih Barang", "Cek Visualisasi", "Lanjutkan Order" (disabled) | Tidak | Tool kalkulasi muatan, bukan CRUD biasa |
| 8 | Master Wilayah ▸ Master Provinsi | /master/provinsi | List/tabel CRUD | "Tambah Provinsi" (button, bukan link), Filter, Riwayat; per baris Edit/Hapus Data | Tidak | 38 data, 2 halaman (tetap 2026-12-03) |
| 9 | Master Wilayah ▸ Master Kota | /master/kota | List/tabel CRUD | "Tambah Kota" (link → /master/kota/tambah), Filter, Riwayat | Tidak | 514 data, 26 halaman |
| 10 | Master Wilayah ▸ Master Kecamatan | /master/kecamatan | List/tabel CRUD | "Tambah Kecamatan" (link → tambah), Filter, Riwayat | Tidak | 7.285 data (2026-12-03; sebelumnya 7.286) |
| 11 | Master Wilayah ▸ Master Kelurahan | /master/kelurahan | List/tabel CRUD | "Tambah Kelurahan" (link → tambah), Filter, Riwayat | Tidak | 83.763 data (2026-12-03) |
| 12 | Master Operasional ▸ Master Drop Point | /master/customer | List/tabel CRUD | "Tambah Perusahaan" (link → /master/customer/tambah), Filter, Riwayat | Tidak | Heading "Master Drop Point", tombol tambah "Tambah Perusahaan" — label tidak konsisten. 18 data per 2026-12-03 (12 pada 2026-09-05; level Perusahaan; **tidak ada kolom Kota** — drop point aktual nested per perusahaan, pesan inline "Drop point dikelola melalui halaman detail masing-masing perusahaan", 2026-09-05) |
| 13 | Master Operasional ▸ Master Waktu Perjalanan | /master/waktu-perjalanan | List/tabel CRUD | "Tambah Waktu Perjalanan" (link), "Perbarui Waktu Perjalanan", Riwayat, Filter | Tidak | 49 data (2026-12-03; sebelumnya 10) |
| 14 | Master Operasional ▸ Master Pelabuhan | /master/pelabuhan | List/tabel CRUD | "Tambah Pelabuhan" (link), Filter, Riwayat | Tidak | 17 data (2026-12-03; sebelumnya 11) |
| 15 | Master Operasional ▸ Master Pelayaran | /master/pelayaran | List/tabel CRUD | "Tambah Pelayaran" (link), Filter, Riwayat | Tidak | 4 data (2026-12-03; sebelumnya 9, penurunan belum dijelaskan) |
| 16 | Master Operasional ▸ Master Barang | /master/barang | List/tabel CRUD | "Tambah Barang" (link), Filter, Riwayat | **Ya** — `oms-master-barang` | 40 data (2026-12-03; sebelumnya 23) |
| 17 | Master Operasional ▸ Master Kemasan | /master/kemasan | List/tabel CRUD | "Tambah Kemasan" (link), Filter, Riwayat | Tidak | 10 data |
| 18 | Master Operasional ▸ Master Unit | /master/unit | List/tabel, 3 tab | Tab "Armada"/"Jenis Armada"/"Jenis Kontainer", "Tambah Armada", Filter | Tidak | List dikelompokkan per vendor |
| 19 | Master Operasional ▸ Master Sopir | /master/sopir | List/tabel CRUD | "Tambah Sopir", Filter | Tidak | Dikelompokkan per vendor (11 vendor per 2026-12-03; sebelumnya 2). Tidak punya tombol "Riwayat" (inkonsisten dgn master lain) |
| 20 | Master Operasional ▸ Master CS | /master/cs | List/tabel CRUD | "Tambah Customer Service" (link → /master/cs/tambah), Filter, Riwayat | Tidak | 1 data, expandable "5 Vendor" (2026-12-03; sebelumnya 2). Title tab browser: "Master Customer Service" |
| 21 | Manajemen Vendor | /manajemen-vendor | List/tabel CRUD | "Tambah Vendor" (link → /manajemen-vendor/tambah), Filter | Tidak | 36 data (2026-12-03; sebelumnya 13), status "Menunggu"/"Aktif"/"Tidak Aktif" |
| 22 | Pengaturan Akun | /pengaturan-akun | List/tabel, 2 tab | Tab "Sub User"/"Hak Akses" ⚠️, "Tambah Sub User", Riwayat, Filter | Tidak | Tab "Hak Akses" intermiten — 2026-09-05 siang berfungsi (7 data, URL `?tab=hak-akses`); lihat Temuan Janggal #2 |
| 23 | Akun Saya | /akun-saya | Detail/profile | "Edit Informasi", "Ubah Password", Riwayat | Tidak | Menampilkan Nama, Email, No WA, Bagian Staff |
| 24 | Pengaturan Sistem | /setting/sistem | Form setting (accordion) | Batal, Simpan | Tidak | Isi accordion **entitlement-gated** (REQ-058/068 oms000) — historis (2026-08-23 & 2026-09-05) tercatat **8 accordion**: Durasi Kedaluwarsa Undangan Vendor, Notifikasi Lokasi, Deteksi Tidak Update, Deteksi Keluar Jalur, Koridor Historis, Notifikasi Dini Berisiko Terlambat, Nomor WhatsApp CS, Pembatasan Kelayakan Armada (radio "Mode Pengecekan", live = Tidak Ada Pengecekan). **Update 2026-09-07**: dengan entitlement live OMS-only, halaman ini hanya menampilkan **2 item** (Durasi Kedaluwarsa Undangan Vendor + Nomor WhatsApp CS) — sesuai REQ-068, kontras dengan catatan 8-item lama; riwayat perubahan entitlement tenant belum dikonfirmasi, lihat `explore/oms000-jenis-produk.md`. **Tidak ada toggle Auto Stuffing** (UI + API `setting/system`, dicek 2026-08-23 & 2026-09-05) — Temuan #18 |
| 25 | Pusat Notifikasi ▸ Pengaturan Notifikasi | /setting/general | Form setting (list toggle) | Switch global, Batal, Simpan | Tidak | — |
| 26 | Pusat Notifikasi ▸ Preferensi Notifikasi | /setting/preferensi-notifikasi | Form setting per kategori | Toggle per kategori, Batal, Simpan | Tidak | Preferensi personal |
| 27 | Public Tracking (halaman publik, **di luar sidebar** — tanpa login) | /tracking, /tracking/{no-perjalanan} | Form pencarian publik + detail (stepper 3 tahap + Riwayat Pengiriman) | "Lacak Pengiriman", chip multi-nomor (maks 10) + "Hapus", "Lihat Detail" → modal verifikasi 4 digit HP penerima → "Verifikasi" | **Ya** — `oms022-public-tracking-improve` | Baris ditambahkan 2026-09-06. Menerima No. Perjalanan `TRC…` (FTL/FCL) dan No. Resi `RES…` (LTL/LCL) dengan layar detail identik. Tidak ada link dari admin (Detail Order/popup/Penugasan) ke halaman ini. Detail: section "Detail Layar Modul Public Tracking (oms022)" |

## Detail Layar Modul Order (fokus `oms012-order-ftl-auto-stuffing`, eksplorasi 2026-09-04)

Re-explore read-only (tanpa submit final apa pun) atas seluruh sub-layar Order yang dicakup dokumen skenario oms012. Dipetakan setelah 287 skenario oms012 sudah dieksekusi & ditriase (lihat `results/_triage__oms012-order-ftl-auto-stuffing__20260904-130000.md`) — tabel ini melengkapi info navigasi/struktur, bukan mengulang hasil testing.

| Layar | Route/URL | Jenis | Aksi Utama | Catatan |
|---|---|---|---|---|
| Daftar Order | `/order` | List/tabel | "Buat Order", "Batch Order", "Order Tidak Aktif" (dulu "Riwayat Pembatalan", diganti 2026-11-23), Filter, Aksi per baris | Panel filter selalu tampil (bukan toggle) |
| Buat Order — Step 1 Data Pengiriman | `/order/buat` | Wizard step 1 | Pilih FTL/FCL/LTL/LCL, Jenis & Jumlah Armada, Tipe Pengiriman, Data Pengirim/Penerima, Selanjutnya/Simpan ke Draf/Batal | Pilih Drop Point Tujuan auto-fill PIC Penerima & No. WA dari master data |
| Buat Order — Step 2 Data Barang | `/order/buat` (in-place) | Wizard step 2 | "Pilih Barang", "Hitung Ulang Armada", "Visualisasi Terbaru", input Jumlah per SKU | Validasi inline "Minimal 1 baris barang" berfungsi baik |
| ↳ Modal "Pilih Barang" | dalam Step 2 | Modal | Cari SKU, checkbox pilih, paginasi, Tambahkan/Tutup | — |
| ↳ Drawer "Hitung Ulang Armada" (Auto Stuffing) | dalam Step 2 | Drawer rekomendasi | 3 kartu rekomendasi armada, visualisasi 3D interaktif, "Terapkan ke Order"/"Batal" | Muncul untuk FTL sesuai ekspektasi |
| Buat Order — Step 3 Vendor dan Harga | `/order/buat` (in-place) | Wizard step 3 | Pilih Vendor, Tanggal Permintaan Muat, Waktu Perjalanan, Harga, checkbox komponen harga | Semua field wajib berfungsi normal |
| Buat Order — Step 4 Review | `/order/buat` (in-place) | Wizard step 4 | "Visualisasi Muatan", Sebelumnya, Simpan ke Draf, Simpan | Data Step 1-3 tampil ringkas dengan benar |
| ↳ Popup "Visualisasi Muatan" (versi wizard) | dalam Step 4 | Popup 3D | Model 3D interaktif, Tutup | Berfungsi normal — beda dari versi Detail Order (lihat Temuan #10) |
| Batch Order | `/order/batch` | Form upload | Pilih kartu tipe pengiriman (FTL/FCL/LTL/LCL), "Download Template Excel", drag&drop, "Import Batch Order" | Struktur beda dari asumsi lama — lihat Temuan #8 |
| Detail Order | `/order/{id}` | Detail (accordion) | "Visualisasi Muatan", "Batalkan Order", "Edit Order", accordion per section termasuk "No. Perjalanan" | — |
| Edit Order | `/order/{id}/edit` | Form edit | "Hitung Ulang Armada", "Visualisasi Terbaru", field lengkap, Batal/Simpan | Tab judul browser generik "PT. OMESH" — lihat Temuan #11 |
| Modal "Batalkan Order" | dari Aksi row `/order` | Modal | ID Order, Vendor (read-only), textarea Alasan, "Batalkan Order" | — |
| Order Tidak Aktif (dulu Riwayat Pembatalan) | `/order/riwayat-pembatalan` (URL tidak diganti) | List/tabel terpisah | Pilihan jumlah data 10/20/50/100, tombol kembali ke `/order`; tanpa filter/pencarian | **62 data per 2026-11-23**, semua status Dibatalkan (API `GET /api/order?...&onlyInactive=true`). Menu Aksi baris **hanya Detail + Riwayat Perubahan** (62/62 baris) |
| Riwayat Perubahan | `/order/{id}/riwayat` | **Halaman terpisah** | Filter Tanggal Perubahan & Diubah Oleh | Bukan tab dalam Detail Order — lihat Temuan #9 |
| Panel Filter Daftar Order | dalam `/order` | Panel filter (selalu tampil) | ID Order, Jenis Order, Vendor, Kota Asal/Tujuan, Tanggal, Tipe Pengiriman, Drop Point, Pengirim, Penerima, Status | Dropdown "Status" bermasalah — lihat Temuan #7 |
| Popup "Data No. Perjalanan" | Aksi "Lihat No. Perjalanan" (status Ditugaskan) | Popup | Nomor perjalanan + Salin, info kontainer | Tidak ada link Public Tracking langsung dari sini/Detail Order (fitur ada tapi via URL publik terpisah `/tracking`, lihat `shared/selector-map-tracking.md`) |

Screenshot: 20 file baru di `artifacts/screenshots/explore/` (prefix `order-*`, mis. `order-buat-step1.png`, `order-buat-step2-modal-pilih-barang.png`, `order-modal-batalkan.png`).

## Detail Layar Modul Order — Varian FCL (fokus `oms013-order-fcl-auto-stuffing`, eksplorasi 2026-09-04)

Skeleton wizard/Daftar Order/modal/riwayat identik dengan section di atas (route sama, `/order`). Bagian ini hanya mencatat elemen yang **berbeda** untuk order tipe FCL (satuan Kontainer, bukan Armada).

- **Kartu "FCL" di Step 1 sekarang normal** — bug regresi 2026-09-02 (kartu FCL/LCL hilang dari DOM) **tidak reproduce 2 hari berturut-turut** (2026-09-02 sesi retry, 2026-09-04). `document.querySelectorAll` mengonfirmasi 4 kartu (FTL/FCL/LTL/LCL) lengkap. Lihat `shared/decisions.md`.
- **Step 1 field FCL-spesifik**: Pelabuhan Asal*, Pelabuhan Tujuan* (dropdown searchable, data Master Pelabuhan), Jenis Kontainer* (dropdown: 20ft/40ft/40ft HC/45ft HC/Reefer/Open Top/Flat Rack, dst.), Jumlah Kontainer* (textbox numerik) — menggantikan Jenis/Jumlah Armada di FTL.
- **Field baru yang tidak dibrief sebelumnya**: **Metode Pengiriman*** — 4 kartu (Door to Door, Door to CY, CY to CY, CY to Door), field unik container-shipping, tidak ada di FTL.
- **Tipe Pengiriman = Multipoint**: menambah section "Data Pengirim"/"Data Penerima" dengan multi-baris (tombol "Tambah Baris Input"). Saat Multipoint dipilih, opsi Metode Pengiriman selain "Door to Door" otomatis **disabled** (Multipoint memaksa Door to Door) — constraint valid, kandidat REQ yang belum eksplisit di dokumen analysis.
- **Step 2**: tombol "Hitung Ulang Kontainer" (versi FCL dari "Hitung Ulang Armada") — disabled sampai ada barang+jumlah terisi. Panel yang terbuka: Total Kubikasi/Berat, kapasitas maksimal per jenis kontainer (mis. 28.130 kg / 33,14 m³ untuk 20ft), visualisasi 3D interaktif, "Terapkan ke Order"/"Batal". Tombol terpisah "Visualisasi Muatan Saat Ini" (read-only) tampilkan pesan kosong bila belum ada barang.
- **Step 4 Review**: popup "Visualisasi Muatan" strukturnya **identik** dengan versi Step 2 read-only (komponen sama persis) — tidak ada behavior berbeda yang perlu dites terpisah dari versi FTL selain istilah "Kontainer"/satuan.
- **No. Perjalanan multi-kontainer**: order FCL yang dicek (`ORD8338721286`, 1 kontainer) hanya punya 1 No. Perjalanan (prefix `CNT...`, format mengindikasikan sistem siap multi-kontainer) — **belum terverifikasi dengan order Jumlah Kontainer >1**; ada 34 order FCL di data staging, cek lagi saat eksekusi skenario terkait No. Perjalanan ganda.

Screenshot: 11 file baru prefix `order-fcl-*` di `artifacts/screenshots/explore/` (mis. `order-fcl-step1-cards.png`, `order-fcl-step1-fields.png`, `order-fcl-tipe-pengiriman-multipoint.png`, `order-fcl-hitung-ulang-kontainer-panel.png`, `order-fcl-step4-visualisasi.png`, `order-fcl-detail-no-perjalanan.png`).

## Detail Layar Modul Order — Varian FCL, lanjutan 2026-09-05 (layar status Ditugaskan, Step 3, Edit Order)

Re-explore read-only lanjutan (subagent oms-explorer) yang mengisi celah eksplorasi 2026-09-04 dan precondition 10 skenario `blocked` run oms013 `20260824-063407` (saat itu 0 order FCL Ditugaskan — kini ada 4). Wizard FCL Multipickup dijalankan sampai Step 3 lalu di-Batal; Edit Order dibuka lalu di-Batal. **Tidak ada data tersimpan** (baris teratas `/order` tetap `ORD8572707826`, Kuota Order tetap 8/200). Sanity: sidebar tetap 4 grup / 26 route, Step 1 tetap 4 kartu FTL/FCL/LTL/LCL.

| Layar | Route/URL | Jenis | Aksi Utama | Catatan |
|---|---|---|---|---|
| Daftar Order (filter FCL) | `/order` | List/tabel | Filter Jenis Order + Status | 34 order FCL; Status=Ditugaskan → 4 (`ORD8338620381` Multidrop, `ORD8338534214` Multipickup, `ORD8338374164` Normal 1 kontainer, `ORD7556205186` Normal **2 kontainer**); Menunggu Penugasan → 17. Panel filter live = 12 field (ID Order, Jenis Order, Vendor, Kota Asal, Kota Tujuan, Tanggal Buat, Tipe Pengiriman, Drop Point Asal, Drop Point Tujuan, Pengirim, Penerima, Status) — **tidak ada** "Metode Pengiriman" & "Total Harga" seperti desain 069 |
| Menu Aksi baris FCL | dalam `/order` | Menu | **Ditugaskan**: Detail, Lihat No. Perjalanan, Batalkan Order, Order Kembali, Riwayat Perubahan. **Menunggu Penugasan**: Detail, Edit, Batalkan Order, Order Kembali, Riwayat Perubahan | "Order Kembali" muncul di KEDUA status (koreksi FND-01 `selector-map-order.md`); "Edit" hanya di Menunggu Penugasan; "Lihat No. Perjalanan" hanya di Ditugaskan |
| Popover "DETAIL Multidrop"/"DETAIL Multipickup" | button-link di kolom asal/tujuan baris multi-alamat | Popover | Escape untuk tutup | Berisi daftar Pick Up/Drop Off + alamat lengkap; kolom kota diganti button-link "Multipickup"/"Multidrop" sesuai desain 071/079 |
| Popup "Data No. Perjalanan" (070) | Aksi "Lihat No. Perjalanan" | Popup (**bukan** `role="dialog"`) | Tombol "Salin nomor" (aria-label) per baris, tombol teks "Tutup" | `ORD7556205186` → **2 baris** (`TRC11182633`, `TRC90557595`) — multi-kontainer terverifikasi. Format baris: No. Perjalanan + `<No. Kontainer>•<Jenis>` (mis. `AUTOTEST-20260829-CTN698383902•Long Boy`). Order baru memakai nomor kontainer otomatis `CNT<kode order>•20 ft` (`ORD8338374164`, 1 baris) |
| Detail Order FCL — Ditugaskan (067) | `/order/{uuid}` | Detail (accordion) | Visualisasi Muatan, Batalkan Order (**tanpa** Edit Order) | Baris **"Waktu Perjalanan: 5 Hari" TAMPIL** (absen di wizard, muncul setelah penugasan — sesuai desain 067). Section: Jenis Pengiriman dan Rute, Data Pengirim, Data Penerima, Data Barang per Kontainer, Vendor dan Harga, No. Perjalanan. Visualisasi Muatan **render 3D normal** (tab Kontainer 1/2, progress Berat/Ruang Terpakai) |
| Detail Order FCL — Menunggu Penugasan (066) | `/order/{uuid}` | Detail (accordion) | Visualisasi Muatan, Batalkan Order, **Edit Order** | Baris "Waktu Perjalanan" tidak ditampilkan sama sekali; section No. Perjalanan empty-state "Belum ada nomor perjalanan untuk order ini." |
| Riwayat Perubahan | `/order/{uuid}/riwayat` | Halaman terpisah | Filter Tanggal Perubahan & Diubah Oleh, "← Kembali" | Kolom No / Tanggal Perubahan / Diubah Oleh / Total Perubahan; `ORD7556205186` = 0 baris ("Belum ada riwayat perubahan untuk order ini") |
| Edit Order FCL (068) — Menunggu Penugasan | `/order/{uuid}/edit` | Form edit | "Hitung Ulang Kontainer", "Visualisasi Muatan Saat Ini", Batal / Simpan | **LOCKED** (teks statis): Jenis Pengiriman, Tipe Pengiriman, Metode Pengiriman. **EDITABLE**: Pelabuhan Asal/Tujuan, Jenis Kontainer, Jumlah Kontainer, Vendor, Harga, Drop Point Asal/Tujuan, Pengirim/Penerima (company), PIC & No. WA, Catatan, Tambahkan Asuransi, PPN/PPh, Gunakan komponen harga. Provinsi/Kota/Kecamatan/Desa/Kode Pos/Alamat `disabled` (auto-derived). "Batal" → konfirmasi **"Apakah Anda yakin ingin membatalkan ?"** / "Data yang telah Anda masukkan akan hilang." / Tidak / Ya (REQ-038 terkonfirmasi ada) |
| Edit Order FCL — Ditugaskan (akses URL langsung) | `/order/{uuid}/edit` | — | — | **Diblokir di level route**: redirect ke `/order/{uuid}` + toast **"Order ini tidak dapat diedit lagi."** — REQ-035/042 dijaga; diskrepansi #12 (desain 067 masih tampilkan Edit) → implementasi mengikuti spec |
| Wizard Step 2 — Modal "Pilih Barang" | dalam `/order/buat` | Modal (bukan `role="dialog"`) | Search "Cari Kode SKU atau Nama Barang", checkbox per baris, paginasi 10/hal ("1 / 3"), tombol "Tambahkan", icon X aria "Tutup" | Label **"Sudah ditambahkan"** tampil di bawah nama barang yang sudah dipilih (asumsi #14 terkonfirmasi); tidak ada counter angka terpilih; tombol bukan "Batal/Simpan" |
| Wizard Step 2 — Panel "Hitung Ulang Kontainer" ▸ modal "Pilih Jenis Kontainer" (062) | dalam Step 2 | Drawer + sub-modal | "Pilih" per jenis, Terapkan ke Order / Batal | Sub-modal menampilkan **semua 11 jenis kontainer** tanpa filter rute (20 ft, 20 ft Open Top, 20 ft Reefer, 40 ft, 40 ft Flat Rack, 40 ft High Cube, 40 ft High Cube Reefer, 40 ft High Flat Rack, 40 ft Open Top, 40 ft Open Top High Cube, 45 ft High Cube) lengkap Dimensi Area Kargo / Volume / Kapasitas — beda dari run 2026-08-24 (EDG-012 blocked karena hanya 1 opsi "Long Boy" utk rute Tanjung Perak→Honda). Sub-modal **tidak ikut tertutup** saat panel induk ditutup via Escape (Temuan #13) |
| Wizard Step 3 — Vendor dan Harga (064/074/090) | `/order/buat` (in-place) | Wizard step 3 | Vendor (dropdown, 15 opsi), Tanggal Permintaan Muat (kalender custom), Harga, checkbox "Gunakan komponen harga" | **Tanpa** "Waktu Perjalanan" (konsisten dgn catatan 2026-09-02). Ringkasan alamat "Drop Point Asal: Multipickup • Lihat Detail". Tabel ringkasan 1 baris per Kontainer (No, Nama Item, Total Berat, Total Kubikasi, Total Nilai Barang). Helper Harga "Mencakup seluruh biaya **kontainer** pada order ini". **Tidak ada** checkbox "Simpan data ke master harga" (desain 075/083/091/092). "Gunakan komponen harga" default **checked**; PPN 11%, PPh **2%** (run 2026-08-24 mencatat PPh 0% → sudah berubah, lihat Temuan #17) |
| Modal "Lihat Detail" alamat multi (075/083) | dalam Step 3 | Modal (bukan `role="dialog"`) | "Tutup" | Judul aktual **"Data Pengirim"** (bukan "Detail Multipickup" seperti istilah dokumen skenario); isi per Pick Up: nomor urut, Drop Point, company, alamat lengkap, PIC + No. WA |
| Batch Order — kartu FCL | `/order/batch` | Form upload | Download Template Excel, drag&drop, Import | Tanpa breakdown tipe order — konsisten Temuan #8 |

Konfirmasi wizard: Step 1 "Metode Pengiriman" WAJIB diklik eksplisit walau kartu "Door to Door" tampak ter-highlight default (Temuan #15). Keluar wizard via "Batal" memunculkan konfirmasi yang sama dengan Edit Order (Tidak/Ya) lalu redirect ke `/order`.

Screenshot: 13 file baru prefix `order-fcl-*` di `artifacts/screenshots/explore/` — `order-fcl-list-filter-ditugaskan.png`, `order-fcl-aksi-menu-ditugaskan.png`, `order-fcl-popup-no-perjalanan-2kontainer.png`, `order-fcl-detail-ditugaskan.png`, `order-fcl-detail-menunggu-penugasan.png`, `order-fcl-riwayat-perubahan.png`, `order-fcl-edit.png`, `order-fcl-edit-batal-konfirmasi.png`, `order-fcl-step2-modal-pilih-barang.png`, `order-fcl-hitung-ulang-pilih-jenis-kontainer.png`, `order-fcl-step3.png`, `order-fcl-step3-modal-detail-multipickup.png`, `order-fcl-step3-komponen-harga.png`.

## Detail Layar Modul Order — Varian FTL Normal/Multi + status Auto Stuffing (fokus `oms014-order-ftl-fcl-normal`, eksplorasi 2026-09-05 siang)

Re-explore read-only oleh 2 subagent oms-explorer paralel via **Playwright lokal headless** (`artifacts/explore-scripts/probe-*.js`; browser MCP dipegang sesi lain). Tujuan: mengisi celah run oms014 `20260823-140000` — **FND-01** (toggle Auto Stuffing tidak ditemukan), **FND-02** (elemen Auto Stuffing bocor), dan 13 skenario `blocked` karena precondition data. Wizard FTL Normal dijalankan sampai Step 4 lalu Batal; Multipickup/Multidrop/Multipoint sampai Step 2 lalu Batal; Edit Order diubah lalu Batal; modal Batalkan Order dibuka lalu Escape. **Tidak ada data tersimpan**: baris teratas `/order` tetap `ORD8572707826` (Isi Data Muatan), Kuota Order tetap 8/200 sebelum & sesudah.

### A. Perburuan toggle Auto Stuffing — TIDAK ADA (re-confirmed, sama dengan 2026-08-23)

| Halaman | Section/accordion | Switch/checkbox yang ada (label = state) | Match teks/atribut (stuffing / add-on / auto) | Verdict |
|---|---|---|---|---|
| `/setting/sistem` | 8 accordion (semua dibuka): Durasi Kedaluwarsa Undangan Vendor, Notifikasi Lokasi, Deteksi Tidak Update, Deteksi Keluar Jalur, Koridor Historis, Notifikasi Dini Berisiko Terlambat, Nomor WhatsApp CS, Pembatasan Kelayakan Armada | Hanya radio-card "Mode Pengecekan" (Armada Dibatasi / Peringatan / Tidak Ada Pengecekan; live = **Tidak Ada Pengecekan**) | 0 | **TIDAK ADA** |
| `/setting/general` | Daftar Notifikasi (10 kategori) | "Aktifkan semua notifikasi" = on; per kategori "Semua" + "Push" = on | 0 | TIDAK ADA |
| `/setting/preferensi-notifikasi` | Order (2/3), Tracking (7/7), Monitoring & Tracking (5/5), KIR Armada (2/2) | switch "Semua" per kategori + checkbox Push/Email | 0 | TIDAK ADA |
| `/pengaturan-akun` (Sub User 4 data / Hak Akses 7 data) | tabel | tidak ada switch | 0 | N/A |
| `/akun-saya` | profil | tidak ada switch | 0 | N/A |
| `/simulasi-muatan` | Unit Pengiriman, Data Muatan | radio Armada/Kontainer, checkbox "Pertimbangkan kapasitas berat" = on | hanya label menu/tombol "Cek Visualisasi" (bukan toggle order) | TIDAK ADA |
| Header (avatar, lonceng) | — | klik avatar: tidak ada dropdown; klik lonceng: DOM tidak berubah (Temuan #4 masih reproduce) | 0 | N/A |
| `/order/buat` Step 1 (sebelum & sesudah klik kartu FTL) | Jenis Pengiriman dan Rute | `switches: []` | 0 | TIDAK ADA |

**API (read-only)**: `/setting/sistem` memanggil GET `setting/site`, `auth/me`, `setting/general`, `setting/system` (200) — pencarian rekursif key/value `stuffing|addon|add_on|auto|feature|visual|simulasi` → **0 match** (body `setting/system` murni field SLA/deteksi/`fleetCheckMode:"NONE"`). Wizard `/order/buat` memanggil `jenis-armada/grouped`, `quota/summary`, `order/asuransi-rate`, `order/price-components/last`, `droppoints`, `jenis-kontainers`, `city`, `pelabuhans`, `setting/general`, `setting/site` — **tidak ada endpoint stuffing/addon/feature-flag**. Kesimpulan: Auto Stuffing bukan fitur ber-toggle di build staging ini; kondisi live = **selalu ON pada form aktif** (lihat tabel D).

### B. Precondition data FTL di `/order` (per 2026-09-05 siang)

- Total **167 order** semua jenis (page-size 10/20/50/100, 9 halaman @20); filter Jenis Order = FTL → **106**.
- Opsi dropdown persis — **Status**: Semua Status, Isi Data Pengiriman, Isi Data Muatan, Isi Data Vendor, Review Order, Menunggu Penugasan, Ditugaskan, Proses Pengiriman, Terkirim, Dibatalkan (catatan: **"Isi Data Pengiriman"**, bukan "Isi Data Dasar" seperti desain). **Jenis Order**: Semua Jenis, FTL - Full Truck Load, FCL - Full Container Load, LTL - Less Than Truck Load, LCL - Less Than Container Load. **Tipe Pengiriman**: Semua Tipe, Normal, Multipickup, Multidrop, Multipoint.

| Status (FTL) | Jumlah | Contoh ORD (tipe, vendor) |
|---|---|---|
| Isi Data Pengiriman | 3 | `ORD7467958019`, `ORD7371891157`, `ORD7294572554` (Normal, tanpa vendor) |
| Isi Data Muatan | 7 | `ORD8572707826`, `ORD8495790742` (Normal, -), `ORD8495198933` (Normal, PT. Citra Buana Swastikaa) |
| Isi Data Vendor | 1 | `ORD8236618303` (Normal, PT. Citra Buana Swastikaa) |
| Review Order | 6 | `ORD8423606579`, `ORD8237097357` (Normal, PT. Citra Buana Swastikaa), `ORD7653359728` (Normal, PT. Jaya Karsa (IK)) |
| Menunggu Penugasan | 46 | `ORD8500349521` / `ORD8500349517` / `ORD8500349516` (Normal, jayaswastikaqw); `ORD8495600328` (Multidrop) |
| **Ditugaskan** | **13** | `ORD8337312450` (**Multipoint**), `ORD8337252940` (Multidrop), `ORD8337194621` (Multipickup) — semua vendor PT. Intan Emas Permata (IK) |
| Proses Pengiriman | 3 | `ORD8404971711`, `ORD8162007035` (Normal, PT. Solutiva Bronze), `ORD7997900707` (Multipoint, PT. Jaya Karsa (IK)) |
| Terkirim | 17 | `ORD8508571221`, `ORD8407073457` (Normal, SPK), `ORD7998491502` (Multipoint, PT. Jaya Karsa (IK)) |
| Dibatalkan | 10 | `ORD8497566750`, `ORD8494748312`, `ORD8330780552` (Normal, PT. Jaya Karsa (IK)) |

**Matriks menu Aksi baris FTL per status** (urutan persis):

| Status | Item menu |
|---|---|
| Draft-like (Isi Data Muatan) | Detail, **Lanjutkan Pengisian**, Batalkan Order, Riwayat Perubahan |
| Menunggu Penugasan (Normal & multi sama) | Detail, **Edit**, Batalkan Order, Order Kembali, Riwayat Perubahan |
| Ditugaskan | Detail, **Lihat No. Perjalanan**, Batalkan Order, Order Kembali, Riwayat Perubahan |
| Proses Pengiriman / Terkirim / Dibatalkan | Detail, Order Kembali, Riwayat Perubahan (**tanpa** Edit, **tanpa** Batalkan Order) |

- **Popup "Data No. Perjalanan" FTL** (`ORD8337312450`): subjudul `ID Order: ORD8337312450` + badge FTL; 1 baris `TRC61607810` — `L9721IK • CDE` (nopol • jenis armada); ikon salin per baris; tutup via ikon × (tidak terlihat tombol teks "Tutup" seperti versi FCL). Bukti `order-ftl-popup-no-perjalanan.png`.
- **Route**: Detail/Edit = `/order/{uuid}` (Menunggu Penugasan Normal `ORD8500349521` → `98152262-f777-4c67-adea-ae264f37b19a`; Multidrop `ORD8495600328` → `de86f1e7-a0b2-4a46-928f-6e7ac83bffb3`; Ditugaskan `ORD8337312450` → `0de01517-8768-4a26-bc54-461bfcad1e78`; Terkirim `ORD8508571221` → `e294433f-ca35-4bce-bacf-0f6501e21e26`; Dibatalkan `ORD8497566750` → `b9a49e4d-16cc-4130-934e-2b4131910b90`). **Draft "Lanjutkan Pengisian" memakai route berbeda: `/order/buat?id={uuid}`** (`ORD8572707826` → `85a73559-6d69-433d-9053-5e263e6f5eef`).

### C. Layar wizard FTL, Detail, Edit, Batalkan

| Layar | Route | Jenis | Aksi utama (nama persis) | Catatan struktur |
|---|---|---|---|---|
| Step 1 FTL Normal | `/order/buat` | Wizard step 1 | `Pilih Jenis Armada`, `Pilih Tipe Pengiriman`, `Selanjutnya`, `Simpan ke Draf`, `Batal` | **Kartu FTL sudah terpilih default** saat wizard dibuka. `Simpan ke Draf` & `Selanjutnya` **tampil/enabled sejak awal** (sebelum Tipe Pengiriman dipilih — kontra ui-inventory S-03/ASM-028; NEG-001 → gap desain). Company (`Semua Pengirim`/`Semua Penerima`) dipilih **sebelum** Drop Point; PIC/WA auto-fill. Jenis Armada (8 opsi): Trailer 40 Feet, Trailer 20 Feet, Tronton, Fuso, CDD Long, CDD, CDE, Pickup |
| Step 1 Multipickup / Multidrop / Multipoint | `/order/buat` | Wizard step 1 | `Tambah Baris Input` | Memilih tipe langsung merender blok **"Pengirim 1"/"Pengirim 2"** (Multipickup), **"Penerima 1"/"Penerima 2"** (Multidrop), keduanya (Multipoint — 4 blok terpisah, bukan matriks). Blok 1-2 **tanpa tombol Hapus** (minimum 2 dipaksa struktural); `Tambah Baris Input` untuk blok ke-3+. Info alert "Pastikan urutan pengiriman…" di section sisi multi |
| Step 2 Normal (kosong) | in-place | Wizard step 2 | `Pilih Barang` ×2, `Hitung Ulang Armada`, `Visualisasi Terbaru`, `Sebelumnya`, `Selanjutnya` | Card "Data Unit" (Jenis Armada / Jumlah Armada read-only), blok "Armada 1"/"Armada 2", checkbox `Tambahkan Asuransi` per unit, input Nomor DO, empty-state `Belum ada barang. Klik "Pilih Barang"` (**tanpa spasi** sebelum kutip — koreksi ASM-024) |
| ↳ Modal "Pilih Barang" | in-place | Modal (bukan `role=dialog`) | `Tambahkan`, ikon `Tutup`, paginasi Sebelumnya/Selanjutnya | Search `Cari Kode SKU atau Nama Barang`, badge `Sudah ditambahkan` |
| Step 2 Normal (terisi) | in-place | | `Tambahkan Asuransi` | Jumlah 5000 → badge `Berat melebihi kapasitas armada`, `Selanjutnya` tetap enabled (REQ-016 OK). Kolom Nilai Barang muncul setelah asuransi dicentang. **Nomor DO `A, B` tampil sebagai satu baris teks, bukan chip per nomor** (POS-024/025 → gap desain). Footer `Total Kubikasi: 65,5 / 75 m³ • Total Berat: 75.000 / 35.000 kg` |
| Step 2 validasi unit kosong | in-place | | `Selanjutnya` | Armada 2 kosong → inline **`Minimal 1 baris barang pada Armada 2`**, navigasi tertahan (POS-041/EDG-017 tetap tidak bisa dicapai) |
| Step 2 Multipickup / Multidrop | in-place | Wizard step 2 | `Pilih Barang` per sub-section | Sub-section per unit: `Pick Up 1 - <alamat>` / `Pick Up 2 - <alamat>` (Multipickup), `Drop Off 1 - <alamat>` / `Drop Off 2 - <alamat>` (Multidrop); Nomor DO + tabel + Total per sub-section; `Tambahkan Asuransi` per unit. FAB Auto Stuffing ADA |
| Step 2 Multipoint | in-place | Wizard step 2 | `Pilih Barang` ×4 per armada (8 total utk 2 armada) | Kombinasi 2×2 = 4 sub-section/unit; judul **dua baris terpisah** `Pick Up i - <alamat>` lalu `Drop Off j - <alamat>` (bukan 1 baris gabungan). Barang di kombinasi 1 tidak tersalin ke kombinasi lain (REQ-009 OK) |
| Step 3 Vendor dan Harga | in-place | Wizard step 3 | `Pilih Vendor`, kalender Tanggal Permintaan Muat, `Selanjutnya` | **Waktu Perjalanan tampil SEBELUM Vendor dipilih** (kontra `decisions.md` 2026-08-23 — Temuan #20); wajib bila rute baru (`Waktu Perjalanan harus diisi` memblokir). PPN 11%, PPh 2%, Asuransi 0,2% |
| Step 4 Review | in-place | Wizard step 4 | `Visualisasi Muatan`, `Sebelumnya`, `Simpan ke Draf`, `Simpan`, `Batal` | FAB recompute **absen**; `Visualisasi Muatan` ADA & render 3D normal. Ringkasan Harga DPP/PPN/PPh/Asuransi/Total akurat. Batal → dialog `Apakah Anda yakin ingin membatalkan ?` / `Data yang telah Anda masukkan akan hilang.` / `Tidak` / `Ya` → `/order` |
| Detail Order FTL — Menunggu Penugasan | `/order/{uuid}` | Detail (accordion) | `Visualisasi Muatan`, `Batalkan Order`, `Edit Order` | Section: Jenis Pengiriman dan Rute, Data Pengirim, Data Penerima, Data Barang (per Armada), Vendor dan Harga, No. Perjalanan (empty-state `Belum ada nomor perjalanan untuk order ini.`; sesaat `Memuat data...`). Visualisasi Muatan render 3D normal, **tanpa 404** |
| Detail Order FTL — Ditugaskan | `/order/{uuid}` | Detail (accordion) | `Visualisasi Muatan`, `Batalkan Order` (**tanpa** Edit Order) | Baris `Waktu Perjalanan` tampil; No. Perjalanan terisi `TRC…` |
| Edit Order FTL — Menunggu Penugasan | `/order/{uuid}/edit` | Form edit | `Hitung Ulang Armada`, `Visualisasi Terbaru`, `Batal`, `Simpan` | **FAB Auto Stuffing ADA di header**. Jumlah barang bisa diubah (2→999) → Batal → dialog sama → Ya → Detail tetap 2 (tidak tersimpan) |
| Modal "Batalkan Order" | dari Aksi row `/order` | Modal | `Batalkan Order` (tidak diklik) | textarea `#cancelReason` placeholder `Tuliskan alasan pembatalan order`; ditutup via Escape |

### D. Checklist elemen Auto Stuffing per layar (kondisi live, akun Admin PT. OMESH)

| Layar | Hitung Ulang Armada | Visualisasi Terbaru | Visualisasi Muatan (generik) | canvas 3D | Elemen turunan (Paling Efisien, Berat/Ruang Terpakai, Terapkan ke Order, Berat Maksimal 1 Armada) |
|---|---|---|---|---|---|
| Step 1 (semua tipe) | — | — | — | 0 | — |
| Step 2 kosong (Normal/Multipickup/Multidrop/Multipoint) | **ADA**, `disabled` sampai ≥1 barang+jumlah | **ADA**, enabled sejak awal | — | 0 | — |
| Step 2 terisi → drawer "Hitung Ulang Armada" | **ADA & FUNGSIONAL** | — | — | 1 | **SEMUA ADA**: 3 kartu rekomendasi (`Pickup` "Paling Efisien", `CDE`, `CDD`), `Berat Terpakai`/`Ruang Terpakai`, `Jenis Armada*`/`Pilih Jenis Armada`, `Jumlah Armada*` stepper, `Berat Maksimal 1 Armada: 35.000 kg • Kubikasi Maksimal 1 Armada: 75 m³`, `Batal`/`Terapkan ke Order` (bukti `verify2-hitung-ulang-armada-drawer.png`) |
| Step 2 → drawer "Visualisasi Muatan Saat Ini" | — | **ADA & FUNGSIONAL** | — | 1 | Berat/Ruang Terpakai, read-only (bukti `verify2-visualisasi-terbaru-drawer.png`) |
| Step 4 Review | absen | absen | **ADA & FUNGSIONAL** | 1 | tidak ada |
| Detail Order (Menunggu Penugasan & Ditugaskan) | absen | absen | **ADA & FUNGSIONAL** | 1 | tidak ada |
| Edit Order (Menunggu Penugasan) | **ADA** | **ADA** | tidak ada | 0 (drawer tidak dibuka) | belum diverifikasi |

Subjudul drawer persis: Hitung Ulang Armada → `Simulasi ulang kebutuhan unit dari muatan order ini. Terapkan untuk ubah data order.`; Visualisasi Muatan Saat Ini → `Simulasi kebutuhan unit dari muatan order ini saat ini. Tampilan ini tidak mengubah data order.`; instruksi kanvas → `Drag: putar 360° • Panah keyboard / tombol: geser • Scroll: zoom • Klik 2×: reset • Klik pintu: buka/tutup`.

### E. Teks persis lain untuk assertion

- Helper asuransi `Berlaku untuk seluruh barang pada armada ini`; helper Nomor DO `Pisahkan dengan koma untuk menambahkan beberapa nomor`.
- Opsi Tipe Pengiriman: `Normal`, `Multipickup`, `Multidrop`, `Multipoint`.
- Kapasitas Trailer 40 Feet: berat 35.000 kg, kubikasi 75 m³ (Master Unit ▸ Jenis Armada memuat kapasitas berat & volume untuk 11 jenis; tab Jenis Kontainer 12 jenis).

### F. Master data pendukung

- **Master Barang**: 22 SKU; contoh `KDP001` Kripik Nangka Original 9gr (0,009 m³ / 0,54 kg / Karton), `IK-OTM-002` Aki Mobil 12V 45Ah (0,0099 m³ / 12 kg / Kardus), `asdf` (0,1815 m³ / 12 kg / Drum). Nama terpanjang **26 karakter** → EDG-032 (180 karakter) tetap blocked.
- **Master Drop Point** (`/master/customer`): 12 perusahaan (PT. Haier Sales Indonesia, PT. Borneo Cinta Damai (IK), indomaret, PT. Trimurti Jayandaru (IK), …); drop point aktual nested per perusahaan.

Screenshot (prefix `order-ftl-*`, `verify2-*`, `recon-*`, `*-20260905.png`) di `artifacts/screenshots/explore/`: `setting-sistem-20260905.png`, `setting-general-20260905.png`, `simulasi-muatan-20260905.png`, `sidebar-20260905.png`, `header-bell-clicked-20260905.png`, `order-ftl-list-filter-ditugaskan.png`, `order-ftl-aksi-menu-ditugaskan.png`, `order-ftl-popup-no-perjalanan.png`, `order-ftl-normal-step1.png`, `order-ftl-normal-step2-empty.png`, `order-ftl-normal-step2-filled.png`, `order-ftl-normal-step3.png`, `order-ftl-normal-step4.png`, `order-ftl-normal-step4-visualisasi.png`, `order-ftl-multipickup-step1-filled.png`, `order-ftl-multipickup-step2.png`, `order-ftl-multidrop-step1-filled.png`, `order-ftl-multidrop-step2.png`, `order-ftl-multipoint-step1-filled.png`, `order-ftl-multipoint-step2.png`, `order-ftl-multipoint-step2-kombinasi1-filled.png`, `verify2-hitung-ulang-armada-drawer.png`, `verify2-visualisasi-terbaru-drawer.png`, `order-ftl-detail-menunggu-penugasan.png`, `order-ftl-detail-menunggu-penugasan-visualisasi.png`, `order-ftl-detail-ditugaskan.png`, `order-ftl-detail-ditugaskan-visualisasi.png`, `order-ftl-edit.png`, `order-ftl-modal-batalkan.png`, plus 5 `recon-*.png` diagnostik.

## Detail Layar Modul Order — Varian LTL/LCL (fokus `oms015-order-ltl-lcl-universal`, eksplorasi 2026-09-06)

Re-explore read-only (subagent oms-explorer) mengisi celah — modul LTL/LCL sudah dieksekusi penuh sejak run `20260827-075803` (224 passed / 29 failed / 26 blocked, lihat `results/_triage__oms015-order-ltl-lcl-universal__20260827-075803.md`) tapi belum punya section detail navigasi tersendiri di sini seperti FCL/FTL. Wizard LTL diisi sampai Step 3 lalu **Batal** (konfirmasi "Ya"); **tidak ada data tersimpan** — Kuota Order tetap 8/200, baris teratas `/order` tetap `ORD8572707826` sebelum & sesudah.

### Precondition data — distribusi status (per 2026-09-06)

**LTL** (21 order total): Isi Data Vendor 1 (`ORD7843453735`), Menunggu Penugasan 11, **Ditugaskan 2** (`ORD8337730685` vendor PT. Intan Emas Permata (IK), Surabaya→Bandung; `ORD7886177064` vendor PT. Wahana Logistik, Surabaya→Bandung — 2 vendor berbeda, rute sama, drop point asal beda), Terkirim 1 (`ORD7373883424`), Dibatalkan 6.

**LCL** (6 order total): Menunggu Penugasan 3, **Ditugaskan 1** (`ORD8416187200` vendor PT. Intan Emas Permata (IK), Balikpapan→Sumenep), Terkirim 1 (`ORD8338814778` — order yang sama tercatat "Menunggu Penugasan" di `decisions.md` 2026-09-02, kini sudah Terkirim, bukti siklus end-to-end jalan normal), Dibatalkan 1.

Gap precondition run `20260827-075803` (16 skenario blocked karena 0 order LTL/LCL berstatus Ditugaskan/lanjut) **kini terisi sebagian** — skenario terkait bisa di-re-run, meski jumlah order per status masih tipis (1-2) untuk skenario yang butuh banyak sampel (mis. multi-vendor, multi-kontainer setara FCL).

### Menu Aksi & fitur No. Resi (REQ-052..058)

- Menu Aksi baris LTL/LCL status Ditugaskan menampilkan **"Lihat No. Resi"** (bukan "Lihat No. Perjalanan" seperti FTL/FCL) — terkonfirmasi kedua jenis.
- Popup "Data No. Resi": heading + chip `ID Order: <kode>` + badge jenis (**LTL**/**LCL**), tabel `No` / `No. Resi` (+ tombol "Salin nomor") / `Kode SKU` / `Nama Barang` (2 kolom terakhir sortable). Contoh: LTL `ORD8337730685` → `RES90584378`/`IK-APT-001`; LCL `ORD8416187200` → `RES53860041`/`IK-APT-001`. **Tutup via tombol teks "Tutup"** (bukan ikon X seperti asumsi ui-inventory UI-104/105 — koreksi selector).
- **Detail Order kini menampilkan section/accordion "No. Resi" tersendiri** (setelah section "Vendor dan Harga"), tabel identik popup — **gap lama ASM-035 ("No. Resi tidak ada di Detail Order") RESOLVED**, perlu update status di dokumen triase oms015.

### Order Tidak Aktif (dulu Riwayat Pembatalan) — struktur tabel

`/order/riwayat-pembatalan`: header kolom persis `ID Order` / `Vendor` / `Kota Asal` `Warehouse Asal` / `Kota Tujuan` `Warehouse Tujuan` / `Total Harga` `Status` / *(kolom aksi kosong tanpa header)*. **Tidak ada kolom "Alasan Pembatalan"** — FND-OMS015-12 (audit-trail REQ-050/AC-050.3 belum diimplementasikan) masih reproduce.

### Verifikasi ulang bug-candidate kunci

| FND | Verdict 2026-09-06 | Bukti |
|---|---|---|
| **FND-OMS015-01** (Drop Point difilter Kota, kontra REQ-009) | **MASIH REPRODUCE** | Baseline: Drop Point Asal/Tujuan 26 opsi. Surabaya→Bandung: Asal turun ke 8 opsi, Tujuan ke 1 opsi (`EL - Droppoint Bandung Haier`). Medan→Palembang: **kedua dropdown kosong total** ("Tidak ada pilihan") — order ke kombinasi kota ini mustahil dibuat lewat UI |
| **FND-OMS015-05** (checkbox "Gunakan komponen harga" default checked, kontra AC-029.3) | **MASIH REPRODUCE** | Step 3 order LTL Surabaya→Bandung: checkbox tercentang sejak render, PPN 11%/PPh 2% otomatis terisi tanpa aksi user |

Screenshot: 10 file prefix `oms015-ltl-lcl-*` di `artifacts/screenshots/explore/` (filter status Ditugaskan LTL/LCL, bukti FND-01 filtered/empty, Step 1 terisi, Step 3 checkbox checked, popup No. Resi LTL/LCL, section No. Resi Detail Order, tabel Riwayat Pembatalan).

### Catatan tambahan

- Auto-fill Step 1 LTL/LCL bekerja baik: memilih Drop Point langsung mengisi Pengirim/Penerima (company), PIC, No. WA, seluruh alamat — konsisten `shared/decisions.md` 2026-09-02 (urutan field LTL/LCL terbalik dari FTL/FCL: Drop Point dulu, company auto-terisi).
- Dropdown Kota Asal/Tujuan berisi ~500 kota/kabupaten nasional tanpa search-filter efektif saat mengetik nama singkat — perlu tahu nama persis atau scroll manual.

## Detail Layar Modul Penugasan Tracking (fokus `oms017-penugasan-tracking`, eksplorasi 2026-09-06)

Re-explore read-only (subagent oms-explorer, browser MCP) — section detail pertama untuk modul ini; sebelumnya `module-map.md` hanya punya 1 baris ringkas (data "1 baris per 2026-08-22"). Modul sudah dieksekusi penuh run `20260829-102240` (112 passed / 22 failed / 37 blocked / 24 skipped @stress; triase `results/_triage__oms017-penugasan-tracking__20260829-102240.md`). Form Tambah Penugasan & Edit Penugasan dibuka lalu keluar via **Batal** (dialog "Perubahan akan hilang. Yakin ingin membatalkan?" → diterima); **tidak ada data tersimpan/diubah**. Koneksi staging sempat 2x **522 Connection timed out** (retry langsung sukses — Temuan #29).

| Layar | Route/URL | Jenis | Aksi Utama | Catatan struktur |
|---|---|---|---|---|
| Daftar Penugasan Tracking | `/penugasan-tracking` | List/tabel | "Tambah Penugasan", "Filter" (toggle, collapsed default, label menampilkan jumlah aktif mis. `Filter (2)`), tombol "Aksi" per baris | **65 baris / 4 halaman** (20/20/20/5), page size 10/20/50/100. Kolom (header 2 baris): **ID Order / Vendor** (cell: kode ORD + badge jenis FTL/FCL/LTL/LCL + badge Metode Pengiriman khusus FCL/LCL + nama vendor atau "SPK") · **Rute** (Kota Asal – Kota Tujuan, atau tombol "Multipickup"/"Multidrop") · **No. Polisi/No. Kontainer / Sopir** (badge "APP" bila ditugaskan ke sopir Driver Hub; kontainer muat+bongkar terpisah tampil `Muat: X • Y` / `Bongkar: X • Y`) · **Status** (badge `Belum Berangkat` / `Dalam Perjalanan` / `Selesai`, **tanpa** sub-header "Tanggal Mulai Tracking") · kolom Aksi tanpa header. **Tidak identik** dengan mockup 127/139/145 mana pun — paling dekat 127, tapi sub-header kolom 1 = "Vendor" (bukan "Jenis Shipment") dan kolom 3 = "Sopir" polos tanpa counter "+N" |
| Panel Filter | dalam `/penugasan-tracking` | Panel (collapsed) | "Terapkan"/"Reset" | **9 field, tanpa tanda wajib**: ID Order (textbox), Jenis Order (dropdown FTL/FCL/LTL/LCL), Kota Asal (dropdown), Kota Tujuan (dropdown), No. Polisi / Kontainer (textbox), Sopir / Petugas (textbox), Status (dropdown), **Tahapan Tracking** (dropdown — baru, tidak ada di dokumen), **Nama Vendor** (dropdown, default "Semua Vendor" — baru). **Tidak ada** field Tanggal (kontra mockup 139) |
| Menu Aksi baris | dalam `/penugasan-tracking` | Menu | **Detail**, **Riwayat Perubahan** — hanya 2 item | **Identik untuk semua kombinasi** yang diuji (FTL Selesai/Belum Berangkat, FCL Belum Berangkat/Dalam Perjalanan) — tidak ada perbedaan "Action Menu Trucking" (mockup 128) vs "Container" (129). **Tidak ada** Edit Penugasan / Batalkan Penugasan / Isi Kendala / Penugasan Sopir Bongkar (mockup 139 menggambar 6 item) — Temuan #27 |
| Tambah Penugasan | `/penugasan-tracking/tambah` | Form | Cari/pilih order, Batal | Daftar "Pilih Order" saat ini = **20 order, semuanya FTL** (customer `jayaswastikaqw`, Trailer 40 Feet) — **0 order FCL/LCL** yang bisa ditugaskan dari sisi Admin. Kolom cari mencari ID/nama, bukan tipe (ketik "FCL" → "Tidak ada order tersedia"). Batal → dialog konfirmasi "Perubahan akan hilang. Yakin ingin membatalkan?". Struktur field per jenis order: lihat `shared/decisions.md` 2026-09-03 (harvest via vendor portal) |
| Detail Penugasan | `/penugasan-tracking/{uuid}` | Detail (collapsible) | "Lihat Detail" (Riwayat Penugasan) | Section: **Detail Data Order** (ID Order, Jenis Order, Kota Asal/Tujuan, Pelabuhan Asal/Tujuan, Tanggal Permintaan Muat, Jenis Kontainer, Kapasitas Kontainer, Metode Pengiriman) · **Informasi Penugasan** (Informasi Umum: No. Kontainer/No. Segel + link "Riwayat Penugasan"; Penugasan Muat; Penugasan Bongkar) · **Jadwal Kapal** · **History Tracking** (tab Per Lokasi / Timeline). **Tidak ada** tombol Edit Penugasan di halaman ini (Temuan #27) |
| ↳ Riwayat Penugasan | dalam Detail | **Panel inline** (bukan modal popup seperti mockup pop-up-2/3) | "Lihat Detail" expand di bawah Informasi Umum | Seluruh 25 penugasan yang dicek hanya punya **1 entri "Penugasan Awal"** — belum ada penugasan yang pernah diedit setelah dibuat, sehingga **FND-10 (strip "-" untuk field tak berubah) tidak bisa diverifikasi** (gap data, bukan verdict) |
| Riwayat Perubahan | `/penugasan-tracking/{uuid}/riwayat` | Halaman terpisah | Filter Tanggal Perubahan & Diubah Oleh | Kolom: No, Tanggal Perubahan, Diubah Oleh, Total Perubahan. 25/25 penugasan yang dicek = "Belum ada riwayat perubahan untuk penugasan ini." |
| Edit Penugasan | `/penugasan-tracking/{uuid}/edit` | Form edit | Batal / Simpan | **Hanya via URL langsung** — tidak ada link dari menu Aksi maupun Detail. FCL **Dalam Perjalanan** (`ORD8338721286`): form tidak dirender, hanya pesan **"Tidak Bisa Edit — Tidak bisa melakukan edit karena sudah dalam proses pengiriman."** + tombol "Kembali ke List" → **FND-11 FIXED** (diblokir di level halaman). FCL **Belum Berangkat** milik vendor (PT. Intan Emas Permata): banner "mode read-only" tampil, **tapi seluruh field `disabled=false`/`readonly=false`/`pointer-events:auto`** — klaim read-only tidak ditegakkan di level field (Temuan #28, tidak dicoba submit) |

### Verifikasi ulang bug-candidate run `20260829-102240`

| FND | Verdict 2026-09-06 | Bukti |
|---|---|---|
| **FND-01** (filter AND Sopir + Jenis Order selalu 0 baris) | **FIXED** | Jenis Order=FTL + Sopir=Loekman → **8 baris** (termasuk `ORD8337312450` yang tampak sebelum filter), label `Filter (2)` aktif |
| **FND-02** (filter "No. Polisi/No. Kontainer" tidak mencari No. Kontainer) | **FIXED** | Input `CNT8338814778` (No. Kontainer LCL murni) → tepat **1 baris** `ORD8338814778` |
| **FND-11** (Edit Penugasan FCL tidak mengunci field setelah Selesai Muat/Dalam Perjalanan) | **FIXED** (lebih ketat dari ekspektasi) | Seluruh halaman Edit diblokir dengan pesan "Tidak Bisa Edit", bukan sekadar field di-lock |
| **FND-10** (Riwayat Penugasan tidak menampilkan "-" untuk field tak berubah) | **TIDAK DAPAT DIVERIFIKASI** | 25/25 penugasan hanya punya entri "Penugasan Awal" — perlu ≥1 penugasan yang pernah diedit |

### Precondition data (per 2026-09-06)

- **Pagination ≥20 baris: TERPENUHI** (65 baris) → TC-P-004/005, TC-N-006, TC-E-002/003 bisa di-re-run.
- **Order metode CY-*/Door-CY: MASIH TIDAK ADA** — 15 baris FCL/LCL di tabel semuanya "Door to Door"; daftar Pilih Order di Tambah Penugasan 0 FCL/LCL → TC-P-043/044/045/056, TC-N-033/042/043 tetap blocked. Order FCL/LCL live terkonsentrasi di 2 vendor (PT. Intan Emas Permata (IK), PT. Jaya Karsa (IK)) + "SPK".
- **Riwayat tahap/perubahan: MASIH TIDAK ADA** (TC-P-017, TC-E-006/007, FND-10) — butuh penugasan yang pernah diedit; edit dari sisi Admin hanya bisa via URL langsung dan pada status Belum Berangkat.
- **Role Shipper-scoped: MASIH BLOCKED** (akun #3 `config/env.md` kosong) — TC-P-001, TC-N-001..003, TC-E-001.

Screenshot: 13 file prefix `oms017-penugasan-*` di `artifacts/screenshots/explore/` — `oms017-penugasan-daftar.png`, `oms017-penugasan-filter-panel.png`, `oms017-penugasan-actionmenu-trucking.png`, `oms017-penugasan-actionmenu-trucking-belumberangkat.png`, `oms017-penugasan-actionmenu-container.png`, `oms017-penugasan-fnd01-before.png`, `oms017-penugasan-fnd01-after.png`, `oms017-penugasan-fnd02-after.png`, `oms017-penugasan-tambah-form.png`, `oms017-penugasan-edit-fcl-locked-check.png`, `oms017-penugasan-detail.png`, `oms017-penugasan-riwayat-modal.png`, `oms017-penugasan-riwayat-perubahan-page-empty.png`.

## Detail Layar Modul Public Tracking (fokus `oms022-public-tracking-improve`, eksplorasi 2026-09-06)

Re-explore read-only (subagent oms-explorer, browser MCP) — section detail pertama untuk halaman publik `/tracking` (di luar sidebar admin, tanpa login). Modul sudah dieksekusi penuh run `20260902-094941` (48 passed / 14 failed / 20 blocked / 16 skipped @stress; triase `results/_triage__oms022-public-tracking-improve__20260902-094941.md`) dan di-harvest (`shared/selector-map-tracking.md`, 2026-09-02). Sesi admin hanya dipakai untuk membaca No. Perjalanan/No. Resi + 4 digit No. WA PIC Penerima dari Detail Order; **tidak ada data tersimpan** (Kuota Order 8/200 sebelum & sesudah). 1x 522 Cloudflare (retry sukses).

### Layar & state

| Layar/State | Route/URL | Jenis | Aksi utama (teks persis) | Catatan struktur |
|---|---|---|---|---|
| UI-T01 Awal | `/tracking` | Form publik | `Lacak Pengiriman` (disabled saat input kosong) | H1 `Lacak Pengiriman Anda dengan Mudah`; tagline `Pelacakan Pengiriman`; paragraf `Pantau perjalanan pengiriman barang Anda secara real-time. Masukkan nomor perjalanan untuk mendapatkan informasi terkini.`; placeholder `Masukkan nomor perjalanan...`; helper `Maksimal 10 nomor perjalanan dalam satu pencarian. Pisahkan nomor perjalanan dengan koma atau spasi.` **BARU vs selector-map 2026-09-02**: section h2 `Cara Lacak Pengiriman` — 3 langkah bernomor `Masukkan Nomor Perjalanan` / `Verifikasi Nomor Telepon` / `Lihat Status Kiriman`. UI-T10: header hanya link `PT. OMESH` → `/tracking`; TIDAK ADA link login/admin, harga, vendor, PIC |
| UI-T02 Validasi | `/tracking` | — | tombol disabled | Kosong → disabled; 1 karakter apa pun → enabled (tanpa validasi format); tidak ada pesan error teks |
| UI-T04 Not found | `/tracking?resi=AUTOTEST-9999` | Hasil | — | `Nomor perjalanan tidak ditemukan` / `Pastikan nomor perjalanan yang Anda masukkan sudah benar.`; chip nomor tetap tampil di atas input |
| UI-T05 Kartu ringkas | `/tracking?resi=TRC69283535` | Hasil | `Lihat Detail` | Kartu: nomor + badge status singkat + tombol. **Mapping status admin → publik**: Ditugaskan → `Pickup`, Proses Pengiriman → `On Delivery`, Terkirim → `Delivered` |
| Modal verifikasi | dari `Lihat Detail` | Modal | `Verifikasi` (disabled sampai 4 digit), `Tutup` | Judul `Masukkan 4 Digit Terakhir Nomor Telepon Penerima` + **subjudul baru** `No. Perjalanan: <no>`. 4 kotak digit = 4 `input` terakhir di halaman (posisional, tidak stabil) |
| Verifikasi salah | 4 digit `0000` | Toast | — | Toast `Data yang diinputkan salah`. **KOREKSI vs 2026-09-02**: modal **otomatis tertutup** setelah submit salah (dulu tercatat "tetap terbuka") — retry harus klik `Lihat Detail` lagi. Tidak ditemukan lockout pada 1x salah (tidak dicoba lebih) |
| Detail Tracking | `/tracking/TRC69283535` | Detail | — | Title tab `Detail Tracking \| PT. OMESH`; H1 `Detail Tracking`; label `No. Perjalanan` + nomor + badge jenis (FCL/FTL/LTL/LCL) + badge status; stepper 3 label `Pick Up` / `On Delivery` / `Delivered`; h2 `Riwayat Pengiriman` (list/listitem, tiap item 2 paragraf: teks + timestamp `DD/MM/YYYY HH:mm`). Anomali multi-leg `TRC69283535` (entri "dimuat" 02/09 lebih baru dari "diterima" 31/08) **masih ada** |
| UI-T08 Riwayat kosong | `/tracking/TRC46182058` (FTL Multidrop, Ditugaskan) | Detail | — | Teks persis `Belum ada riwayat pengiriman untuk nomor perjalanan ini.`; stepper semua pending. Kini **mudah direproduksi**: semua order Ditugaskan (status publik `Pickup`) = 0 entri |
| Direct URL tanpa verifikasi | tab baru → `/tracking/TRC69283535` | Redirect | — | **Selalu redirect** ke `/tracking?resi=TRC69283535` (kartu ringkas, bukan detail) — juga `/tracking/TRCTIDAKADA` → redirect + auto-search → not found. **Verifikasi tidak bisa di-bypass**, bahkan tab baru pada context sama (state verifikasi di memori komponen, bukan cookie/localStorage) |
| Deep link `?resi=` | `/tracking?resi=TRC69283535` | Auto-search | — | **KOREKSI vs 2026-09-02**: search API dieksekusi otomatis on-load, kartu ringkas langsung muncul tanpa klik tombol (bukan sekadar mengisi input) |
| Multi-nomor | input `TRC69283535, TRC12100482` | Hasil | `Hapus <no>` per chip | 2 chip, 2 kartu, URL `?resi=A%2CB`. Hapus 1 chip → chip hilang, **kartu tetap 2** (FND-OMS022-04). 11 nomor → hanya 10 chip, **nomor ke-11 hilang diam-diam** tanpa pesan (Temuan #31) |
| Enter di input | — | Tokenize | — | Hanya jadi chip; `Hasil Pencarian` tidak muncul, URL tidak berubah (FND-OMS022-03) |
| UI-T09 Error sistem | mock 500 `POST /api/v1/public/tracking/search` via `page.route` | Silent fail | — | Tidak ada heading `Hasil Pencarian`, tidak ada toast/pesan, tombol kembali enabled (FND-OMS022-02) |
| Responsif 390×844 | `/tracking/{no}` | Mobile | — | Stack rapi, stepper 3 lingkaran, riwayat card per item — usable, tidak ada elemen terpotong |
| No. Resi LTL/LCL | `/tracking/RES90584378` (LTL), `/tracking/RES53860041` (LCL) | Detail | — | Halaman publik **menerima No. Resi** LTL/LCL. Struktur **identik** dengan No. Perjalanan FTL/FCL — label tetap `No. Perjalanan` (bukan "No. Resi"), stepper sama, **tanpa breakdown per-SKU** |

### Verifikasi ulang FND run `20260902-094941`

| FND | Verdict 2026-09-06 | Bukti |
|---|---|---|
| **FND-OMS022-01** (entri sintetis "menuju lokasi bongkar" absen pada order multi-alamat) | **MASIH REPRODUCE — bukti lebih kuat** | 3 order multi-alamat in-progress diuji: `TRC37808714` (FTL Multipoint, Proses Pengiriman, 3 entri), `TRC03546401` (FCL Multipoint, Proses Pengiriman, 6 entri), `TRC62627090` (FCL Multipickup, Proses Pengiriman, 3 entri) → 0 entri transit menuju bongkar di semuanya, padahal stepper `On Delivery` reached. `TRC37808714` & `TRC62627090` punya **timestamp bervariasi** (bukan seragam) → caveat "artefak seeding" di triase §2 **melemah**; siap eskalasi ke dev |
| **FND-OMS022-02** (UI-T09 error sistem silent failure) | **MASIH REPRODUCE** | Re-test via `page.route` mock 500 → halaman diam, tombol enabled, tanpa pesan |
| **FND-OMS022-03** (Enter tidak submit) | **MASIH REPRODUCE** | Enter = tokenize chip saja |
| **FND-OMS022-04** (Hapus chip tidak menghapus kartu hasil) | **MASIH REPRODUCE** | 2 chip → hapus 1 → kartu tetap 2 |
| **FND-OMS022-05** (multi-resi menambah, bukan mengganti) | **MASIH REPRODUCE (by design)** | Konsisten dengan helper "Maksimal 10 nomor…" |

### Data uji nyata (per 2026-09-06) — pengganti `testDataSeeds`

4 digit = 4 digit terakhir No. WA PIC Penerima di Detail Order admin (order multi-alamat punya >1 penerima → beberapa kandidat; yang pertama sudah terbukti untuk baris berstatus publik terisi). Semua order Ditugaskan = status publik `Pickup`, 0 entri riwayat (UI-T08).

| No. Perjalanan/Resi | ORD | Jenis | Tipe | Status admin | Vendor | 4 digit | Status publik | Riwayat | Catatan |
|---|---|---|---|---|---|---|---|---|---|
| `TRC69283535` | `ORD8160410409` | FCL | Normal | Terkirim | — | 1881 | Delivered | 6 entri, timestamp bervariasi | Transit dengan nama lokasi asli; anomali multi-leg masih ada |
| `TRC37808714` | `ORD7997900707` | FTL | Multipoint | Proses Pengiriman | PT. Jaya Karsa (IK) | 1002 / 1003 | On Delivery | 3 entri, bervariasi | **0 sintetis** — bukti FND-01 non-seed |
| `TRC03546401` | `ORD8338721286` | FCL | Multipoint | Proses Pengiriman | PT. Intan Emas Permata (IK) | 7702 / 7703 | On Delivery | 6 entri, interval mingguan | 0 sintetis; **tanggal masa depan** (Temuan #33) |
| `TRC62627090` | `ORD7466529895` | FCL | Multipickup | Proses Pengiriman | PT. Jaya Karsa (IK) | 1881 | On Delivery | 3 entri, bervariasi | 0 sintetis; entri "Kota Pematangsiantar" tak cocok alamat order (Temuan #34) |
| `TRC46182058` | `ORD8337252940` | FTL | Multidrop | Ditugaskan | PT. Intan Emas Permata (IK) | 7901 / 7902 | Pickup | 0 (UI-T08) | — |
| `TRC61607810` | `ORD8337312450` | FTL | Multipoint | Ditugaskan | PT. Intan Emas Permata (IK) | 7002 / 7003 | belum dites | — | — |
| `TRC35946912` | `ORD8337194621` | FTL | Multipickup | Ditugaskan | PT. Intan Emas Permata (IK) | 7802 | belum dites | — | — |
| `TRC69921540` | `ORD8338620381` | FCL | Multidrop | Ditugaskan | PT. Intan Emas Permata (IK) | 7801 / 7802 | belum dites | — | — |
| `TRC06612747` | `ORD8338534214` | FCL | Multipickup | Ditugaskan | PT. Intan Emas Permata (IK) | 7892 | belum dites | — | — |
| `TRC08170473` | `ORD8404971711` | FTL | Normal | Proses Pengiriman | PT. Solutiva Bronze | 2313 | belum dites | — | kandidat Normal in-progress (POS-006) |
| `TRC04455487` | `ORD8162007035` | FTL | Normal | Proses Pengiriman | PT. Solutiva Bronze | 3123 | belum dites | — | idem |
| `TRC11182633` + `TRC90557595` | `ORD7556205186` | FCL | Normal, **2 kontainer** | Ditugaskan | PT. Jaya Karsa (IK) | 7802 | Pickup (keduanya) | 0 | **POS-030 terpenuhi** — 2 No. Perjalanan pada 1 order, masing-masing ter-track independen |
| `RES90584378` | `ORD8337730685` | LTL | Normal | Ditugaskan | PT. Intan Emas Permata (IK) | 6001 | Pickup | 0 | No. Resi diterima halaman publik |
| `RES40992250` | `ORD7886177064` | LTL | Normal | Ditugaskan | PT. Wahana Logistik | 7891 | belum dites | — | — |
| `RES53860041` | `ORD8416187200` | LCL | Normal | Ditugaskan | PT. Intan Emas Permata (IK) | 6761 | Pickup | 0 | — |
| `RES76036029` / `RES32682413` / `RES65078751` | `ORD7373883424` | LTL | Normal (3 SKU) | Terkirim | PT. Jaya Karsa (IK) | 1881 | belum dites | — | 3 resi pada 1 order |
| `RES45235531` | `ORD8338814778` | LCL | Normal | Terkirim | PT. Intan Emas Permata (IK) | 6761 | belum dites | — | — |
| `RES16310509` | `ORD8331456722` | LTL | Normal | **Dibatalkan** | PT. Jaya Karsa (IK) | 0002 | **`Nomor perjalanan tidak ditemukan`** | — | **EDG-017 terpenuhi** (Temuan #32) |
| `RES55726511` | `ORD8331533103` | LCL | Normal | **Dibatalkan** | PT. Jaya Karsa (IK) | 0002 | **`Nomor perjalanan tidak ditemukan`** | — | idem |

Order FTL/FCL Dibatalkan (`ORD8497566750`, `ORD8494748312`, `ORD8330780552`, `ORD7557531547`) tetap "Belum ada nomor perjalanan untuk order ini" — hanya LTL/LCL yang men-generate No. Resi sebelum penugasan vendor.

### Precondition (per 2026-09-06)

- **Grup C**: **POS-030 TERPENUHI** (`ORD7556205186`, 2 No. Perjalanan; keduanya ter-track → kandidat passed). **EDG-017 TERPENUHI via No. Resi LTL/LCL** (`ORD8331456722`, `ORD8331533103` Dibatalkan dengan resi terisi) — hasil: publik menjawab "tidak ditemukan"; perlu konfirmasi PO apakah ini expected sebelum verdict. EDG-025 (lokasi kosong) tidak dicek ulang.
- **Grup A** (14 SCN checkpoint parsial granular): **masih blocked** — order in-progress yang ada (`TRC37808714`, `TRC03546401`, `TRC62627090`) sudah lewat checkpoint "baru selesai muat ke-1". Namun assertion tipe EDG-024 (On Delivery reached tanpa entri sintetis) kini punya 3 instance tambahan.
- **Grup B** (3 SCN, butuh seed/API): tetap blocked.
- **UI-T08 empty-state**: kini mudah direproduksi (semua order Ditugaskan) → skenario riwayat kosong (AC-021.4/ALT-03) bisa dijalankan.
- Admin (Detail Order, popup Data No. Perjalanan, Detail Penugasan) **masih tanpa link** ke `/tracking` (konsisten 2026-09-04).

Screenshot: 14 file prefix `oms022-*` di `artifacts/screenshots/explore/` — `oms022-public-tracking-awal.png`, `-notfound.png`, `-kartu-ringkas.png`, `-modal-verifikasi.png`, `-verifikasi-salah.png`, `-detail-stepper-riwayat.png`, `-direct-url-tanpa-verifikasi.png`, `-multi-chip.png`, `-riwayat-kosong.png`, `-mobile.png`, `-ltl-resi-detail.png`, `-multi-alamat-ORD7997900707.png`, `-multi-alamat-ORD8338721286.png`, `oms022-admin-detail-order-ORD8331456722-dibatalkan-resi.png`.

## Re-explore General — 2026-12-03 (Admin Utama, entitlement OMS+TMS)

Read-only, Playwright lokal headless (`artifacts/explore-scripts/explore-20261203.js`). Brand sidebar: "Prahu Hub - OMS1". Landing `/monitoring`. 4 grup sidebar (Dashboard, Master Wilayah, Master Operasional, Pusat Notifikasi), 27 route. Screenshot: `artifacts/screenshots/explore/map-20261203-<slug>.png` (28 file).

| # | Modul | Route | Jenis Halaman | Aksi Utama | Ada Dokumen Skenario? | Catatan |
|---|---|---|---|---|---|---|
| 1 | Dashboard ▸ Monitoring | /monitoring | Dashboard (peta + filter tahapan) | Filter tahapan, Riwayat, Lacak | Tidak | Landing; semua chip 0 |
| 2 | Dashboard ▸ Tracking & Location | /tracking-location | Form cari + 2 tab | Cari, Reset, Bagikan | Tidak | Muncul lagi; tab "Pengiriman Berjalan"/"Pengiriman Selesai" |
| 3 | Dashboard ▸ Progres Pengiriman | /progres-pengiriman | Dashboard/list | Refresh, Filter | Tidak | Muncul lagi |
| 4 | Dashboard ▸ Operasional | /dashboard-operasional | Dashboard analitik | Periode, Export, Tipe Order | Ya, `oms2324-dashboard` | |
| 5 | Dashboard ▸ Distribusi & Muatan | /dashboard-distribusi | Dashboard (peta + Utilitas Armada) | Periode, Export, Kota | Ya, `oms2324-dashboard` | |
| 6 | Order | /order | List | Buat Order, Batch Order, Riwayat Pembatalan, Filter | Ya: oms012–015 | Tombol kini "Riwayat Pembatalan" (cek: revert atau beda versi?) |
| 7 | Penugasan Tracking | /penugasan-tracking | List | Tambah Penugasan, Filter | Ya, `oms017` | 349 data |
| 8 | Simulasi Muatan | /simulasi-muatan | Wizard/kalkulasi | Pilih Barang, Cek Visualisasi, Lanjutkan Order | Tidak | |
| 9 | Master Wilayah ▸ Provinsi | /master/provinsi | List CRUD | Tambah, Filter, Riwayat | Tidak | 38 |
| 10 | Master Wilayah ▸ Kota | /master/kota | List CRUD | idem | Tidak | 514 |
| 11 | Master Wilayah ▸ Kecamatan | /master/kecamatan | List CRUD | idem | Tidak | 7.285 (sebelumnya 7.286) |
| 12 | Master Wilayah ▸ Kelurahan | /master/kelurahan | List CRUD | idem | Tidak | 83.763 |
| 13 | Master Operasional ▸ Drop Point | /master/customer | List CRUD | Tambah Perusahaan, Filter, Riwayat | Tidak | 18; heading vs tombol tidak konsisten |
| 14 | Master Operasional ▸ Waktu Perjalanan | /master/waktu-perjalanan | List CRUD | Tambah, Perbarui, Filter | Tidak | 49 |
| 15 | Master Operasional ▸ Pelabuhan | /master/pelabuhan | List CRUD | idem | Tidak | 17 |
| 16 | Master Operasional ▸ Pelayaran | /master/pelayaran | List CRUD | idem | Tidak | 4 (sebelumnya 9, belum dijelaskan) |
| 17 | Master Operasional ▸ Barang | /master/barang | List CRUD | Tambah, Filter | Ya, `oms-master-barang` | 40 |
| 18 | Master Operasional ▸ Kemasan | /master/kemasan | List CRUD | idem | Tidak | 10 |
| 19 | Master Operasional ▸ Unit | /master/unit | List, 3 tab | Tambah Armada, Filter Vendor | Tidak | 11 (tab Armada) |
| 20 | Master Operasional ▸ Sopir | /master/sopir | List CRUD | Tambah Sopir, Filter | Tidak | 11; tanpa tombol Riwayat |
| 21 | Master Operasional ▸ CS | /master/cs | List CRUD | Tambah CS, Filter, Riwayat | Tidak | 1 data, "5 Vendor" |
| 22 | Manajemen Vendor | /manajemen-vendor | List CRUD | Tambah Vendor, Filter | Tidak | 36 |
| 23 | Pengaturan Akun | /pengaturan-akun | List, 2 tab | Tambah Sub User | Tidak | 6 sub user |
| 24 | Akun Saya | /akun-saya | Detail profil | Edit Informasi, Ubah Password | Tidak | |
| 25 | Pengaturan Sistem | /setting/sistem | Form (accordion) | Batal, Simpan | Tidak | 9 accordion |
| 26 | Pusat Notifikasi ▸ Pengaturan | /setting/general | Form toggle | Batal, Simpan | Tidak | |
| 27 | Pusat Notifikasi ▸ Preferensi | /setting/preferensi-notifikasi | Form per kategori | Batal, Simpan | Tidak | |

Perubahan struktural: sidebar 25 → 27 route (Tracking & Location dan Progres Pengiriman kembali, konsisten dengan TMS aktif sejak 2026-11-27). Kolom "Ada Dokumen Skenario?" di tabel lama untuk Operasional/Distribusi/Master Barang kini "Ya".

Temuan janggal baru: widget "Kuota Order" tidak terdeteksi (sebelumnya 8/200; perlu cek manual); konsol: pelanggaran CSP berulang (Google Fonts, cloudflareinsights) + satu 401 saat login; tab "Hak Akses" Pengaturan Akun belum diverifikasi ulang. Tidak ada halaman blank/loading macet.

## Re-explore Mendalam — 2026-12-03 (putaran 2: tab, accordion, filter, form Tambah, Riwayat)

Read-only; skrip `artifacts/explore-scripts/explore-deep-20261203.js` (+ `explore-deep-sections.js`), JSON mentah `artifacts/explore-out/*.json`, 26 screenshot full page `artifacts/screenshots/explore/full-20261203-<slug>.png`. Setiap Batal memunculkan konfirmasi Tidak/Ya; tidak ada data tersimpan.

### Pola umum halaman list/master
- Panel Filter tersembunyi sampai tombol Filter diklik; isi: input teks + dropdown custom (listbox), tombol Reset/Terapkan. Page size 10/20/50/100.
- Riwayat = halaman `/master/riwayat/<slug>` (bukan modal), 2 tab: Riwayat Perubahan (No/Nama/Tanggal Perubahan/Diubah Oleh/Total Perubahan) dan Riwayat Penghapusan (…/Tanggal Dihapus/Dihapus Oleh). Tidak ada Riwayat di list Master Sopir dan Manajemen Vendor.
- Form Tambah master = halaman `/…/tambah` (bukan modal): Kembali, Tambah Baris Input (bulk), Batal, Simpan; banyak master punya Download Template + Import Data. Validasi sisi aplikasi (atribut `required` tidak dipakai).

### Master Unit (`/master/unit`, 3 tab)
- **Armada**: kolom No/Nama Vendor/Jumlah Armada/Tanggal Update/Kelola Armada (12 baris per vendor). Filter: Nama Vendor, Jumlah Armada, Tanggal Update. Tambah: `/master/unit/tambah-armada` (Vendor*, Jenis Armada* [8 opsi], No. Polisi*). Kelola: `/master/unit/armada/{vendorId}/kelola` (kolom Jenis Armada/No. Polisi/Status/Aksi; filter + Riwayat).
- **Jenis Armada** (10 data): kolom Jenis/Dimensi (P,L,T cm)/Volume/Kapasitas/Status/Aksi. Tambah `/master/jenis-armada/tambah`: Jenis*, Panjang/Lebar/Tinggi*, Volume (auto, disabled), Kapasitas*.
- **Jenis Kontainer** (11 data): struktur sama; Tambah `/master/unit/tambah-jenis-kontainer`.

### Pengaturan Akun
- **Sub User** (6 data): kolom Nama/Email/Bagian Staff/Status/Aksi (Lihat, Edit, Hapus); Filter, Riwayat `/pengaturan-akun/sub-user/riwayat`. Tambah: Nama*, Email*, WhatsApp*, Bagian Staff*, Password*, Konfirmasi*; Hak Akses: radio Pilih / Buat Hak Akses (dropdown 11 opsi).
- **Hak Akses** (`?tab=hak-akses`, 11 data; berfungsi 3/3 percobaan, tidak intermiten kali ini): kolom Nama/Deskripsi/Total Akses/Aksi. Detail `/pengaturan-akun/hak-akses/{uuid}`: Informasi Umum + matriks per modul dengan level Akses Penuh/Lihat Saja/Tidak Ada Akses; Order punya cakupan data (Semua/Sendiri) + Jenis Pengiriman FTL/LTL/FCL/LCL; Penugasan, Monitoring, Progres, Tracking & Location punya cakupan data; modul master per item; 15 jenis notifikasi (toggle). Tambah: Nama*, Deskripsi, "Terapkan Cepat ke Semua Modul".

### Pengaturan Sistem (`/setting/sistem`) — 8 accordion (bukan 9)
1 Durasi Kedaluwarsa Undangan Vendor (2 Jam) · 2 Notifikasi Lokasi (radius 5 km) · 3 Deteksi Tidak Update (30 Menit) · 4 Deteksi Keluar Jalur (koridor 500 "km", 3 titik GPS, 10 menit) · 5 Koridor Historis (min 30 trip) · 6 Notifikasi Dini Berisiko Terlambat (15 menit) · 7 Nomor WhatsApp CS (kosong) · 8 Pembatasan Kelayakan Armada (radio: Armada Dibatasi / Peringatan / Tidak Ada Pengecekan; KIR & Pajak STNK). Tidak ada accordion Auto Stuffing/add-on lain.

### Notifikasi
`/setting/general`: switch global (10/10 aktif) + per item (Order ×3, Tracking ×3, Monitoring & Tracking ×3, KIR Armada ×1 Email+Push). `/setting/preferensi-notifikasi`: Order 3/3, Tracking 3/3, Monitoring 3/3, KIR 2/2. Semua ON.

### Filter list utama
- **Order**: ID Order, Jenis Order, Vendor, Nomor DO, Tanggal Buat, Tanggal Permintaan Muat, Pengirim, Penerima, Kota Asal/Tujuan, Tipe Pengiriman (Normal/Multipickup/Multidrop/Multipoint), Drop Point Asal/Tujuan, Status (14 opsi: Isi Data Pengiriman/Muatan/Vendor, Review Order, Menunggu Penugasan, Menunggu Konfirmasi, Ditolak, Konfirmasi Jadwal, Menunggu Jadwal, Ditugaskan, Proses Pengiriman, Terkirim, Dibatalkan).
- **Penugasan**: ID Order, Jenis Pengiriman, Vendor, Nomor DO, Kota Asal/Tujuan, Nopol/No. Kontainer, Sopir/Petugas, Tgl Permintaan Muat, Tahapan Tracking, Status (Belum Berangkat/Dalam Perjalanan/Selesai).
- **Master** (ringkas): Provinsi (nama, status) · Kota (kota, provinsi, status) · Kecamatan (+kota) · Kelurahan (+kode pos) · Drop Point (perusahaan, alias, PIC, WA PIC, status) · Waktu Perjalanan (rute, waktu, sumber data) · Pelabuhan (UN Code, nama, kota, status) · Pelayaran · Barang (SKU, nama, kemasan, kubikasi, berat, status) · Kemasan · Sopir (vendor, jumlah, tgl update; Kelola Sopir `/master/sopir/{vendorId}/kelola`) · CS · Manajemen Vendor (nama, alias, status Menunggu/Aktif/Tidak Aktif, email, WA, pengelola, CS PJ, WA CS).

### Form Tambah (* wajib)
Provinsi: Provinsi* · Kota: Provinsi*, Kota* · Kecamatan: Provinsi*, Kota* (dependen), Kecamatan* · Kelurahan: +Kelurahan*, Kode Pos* · Drop Point: Nama Perusahaan*, lalu Data Drop Point (Nama*, PIC*, WA PIC*, Link Maps, Provinsi→Desa*, Kode Pos auto, Alamat*, peta OSM, Catatan) · Waktu Perjalanan: Kota Asal*, Kota Tujuan*, Kota Transit, toggle Isi Manual/Berdasarkan Riwayat, Waktu* · Pelabuhan: UN Code*, Nama*, Kota* · Pelayaran: Nama*, Logo* · Barang: SKU*, Nama*, Kemasan*, Berat*, P/L/T*, Kubikasi auto, Nilai Barang opsional · Kemasan: Nama* · Sopir: Vendor*, Nama*, WA* · CS: Nama*, WA* · Vendor: Metode Registrasi* (Mandiri/Dibantu Admin), Pengelola* (Vendor/Admin; Mandiri hanya untuk Vendor), Nama Perusahaan*, Email*.

### Order
- List: Buat Order, Filter, Batch Order, Riwayat Pembatalan (`/order/riwayat-pembatalan`, 113 data), kebab per baris; 29 halaman. Kolom: ID+Vendor / Kota+Warehouse Asal / Kota+Warehouse Tujuan / Total Harga / Status / aksi.
- Widget Kuota: "Kuota Penggunaan 0/300 0%" di sidebar bawah semua halaman (bukan di /order) — nilai 0 padahal ratusan order.
- Buat Order Step 1 `/order/buat`: kartu FTL/FCL/LTL/LCL; Jenis Armada*, Jumlah Armada*; Data Pengirim/Penerima (Drop Point*, PIC*, WA*, alamat auto, Catatan, Tambah Drop Point/Lokasi Muat/Bongkar); Batal / Simpan ke Draf / Selanjutnya.
- Batch Order `/order/batch`: pilih Tipe Pengiriman* (kartu); Template/Import muncul setelah kartu dipilih (tidak diklik).
- Menu Aksi (selalu 6–7 item, yang tak berlaku disabled + alasan): Detail / Lihat Nomor DO (Terkirim) / Lanjutkan Pengisian / Edit / Batalkan Order / Order Kembali / Riwayat Perubahan. Proses Pengiriman & Terkirim: Lanjutkan & Batalkan disabled, Edit tetap aktif. Dibatalkan: Lanjutkan/Edit/Batalkan disabled.

### Penugasan Tracking
349 data, 18 halaman. Aksi baris: Detail, **Bagikan Tracking**, Riwayat Perubahan. Tambah `/penugasan-tracking/tambah`: satu field "Pilih Order*" (kartu order); field lain muncul setelah order dipilih. Detail `/penugasan-tracking/{uuid}`: Detail Data Order, Informasi Penugasan (+Riwayat Penugasan), History Tracking (tab Per Lokasi/Timeline; Detail/Edit per tahapan), tombol Lihat Tracking.

### Halaman lain
`/tracking` publik: input Nomor DO (maks 10, koma/spasi), Lacak Pengiriman, panduan 2 langkah (diakses dengan sesi aktif). `/tracking-location`: Nopol/No. Kontainer* (28 opsi) + ID Order* (30 opsi), Cari/Reset/Bagikan, empty state panel kanan. `/simulasi-muatan`: toggle Armada/Kontainer, checkbox kapasitas berat, tabel barang kosong, Pilih Barang/Cek Visualisasi/Lanjutkan Order (disabled). `/akun-saya`: Edit Informasi inline (Nama*, Email*, WA*), Ubah Password (OTP email → Lanjutkan), Riwayat `/akun-saya/riwayat`.

### Temuan janggal baru
1. Tombol/heading `/order` tetap "Riwayat Pembatalan" (113 data, peta lama 62); order Dibatalkan juga tampil di list utama.
2. Pengaturan Sistem: "Batas Koridor Sekeliling Jalur" = 500 dengan satuan **km** (tidak masuk akal, kemungkinan meter); Nomor WA CS kosong.
3. Matriks notifikasi Hak Akses 15 jenis vs Pengaturan Notifikasi 10 dan Preferensi 11 (Berangkat Muat, Kapal Berlayar/Sandar, Berangkat Bongkar, Keluar Jalur, Berpotensi Terlambat tak muncul di halaman pengaturan).
4. Kuota Penggunaan 0/300 walau ada ratusan order.
5. Route Tambah Master Unit tidak konsisten; ejaan konfirmasi Batal berbeda ("membatalkan ?" vs "membatalkan?").
6. Master Pelayaran: field Logo bertipe teks + tombol Pilih File, placeholder "Masukkan Logo Pelayaran" membingungkan.
7. Dropdown filter Pelabuhan/Drop Point tanpa placeholder "Pilih Status" (master lain ada).
8. Console: CSP berulang (Google Fonts, cloudflareinsights) + satu 401. Riwayat Penghapusan berisi sisa data QC lama.

### Belum tercapai
Aksi baris untuk status draf/Menunggu Konfirmasi/Ditolak/dll (tidak ada di halaman 1–3 /order, filter belum diterapkan); wizard Buat Order setelah Step 1; field Tambah Penugasan setelah order dipilih; Template/Import Batch (memicu download); Edit/Riwayat Hak Akses; isi Total Perubahan di Riwayat; `/tracking` tanpa login.

## Re-explore Celah — 2026-12-03 (putaran 3)

Read-only; skrip `artifacts/explore-scripts/explore-gap-20261203.js`, JSON di `artifacts/explore-out/`, template di `artifacts/explore-out/batch-templates/`. Tidak ada klik item aksi, Simpan, Simpan ke Draf, Selanjutnya, atau import.

### /order — filter Status & menu Aksi
| Status | Data | Menu Aksi (baris pertama) |
|---|---|---|
| Isi Data Pengiriman | 18 | semua aktif kecuali Order Kembali (disabled) |
| Isi Data Muatan | 13 | idem + Lihat Nomor DO (LCL) |
| Isi Data Vendor | 8 | idem Isi Data Pengiriman |
| Review Order | 15 | idem + Lihat Nomor DO (LCL) |
| Menunggu Konfirmasi / Ditolak / Konfirmasi Jadwal / Menunggu Jadwal | 0 | tidak ada baris, menu tidak bisa dicatat |

- Alasan Order Kembali disabled: "Order Kembali baru tersedia setelah order disubmit. Status order ini: <status>". Lanjutkan Pengisian dan Edit aktif di semua status draf.
- Filter Status bertahan setelah reload; label tombol Filter berubah saat filter aktif (locator nama persis gagal; Reset dulu).

### /penugasan-tracking/tambah (setelah pilih order, tanpa Simpan)
Daftar "Pilih Order*" = 27 order belum ditugaskan.
- **FTL**: seksi Armada 1 — Armada* (radio Pilih Dari Master / Isi Data Manual; dropdown No. Polisi/Jenis Armada), Sopir* (radio sama; dropdown Sopir/No. WA), Mode Penugasan*; Batal/Simpan.
- **LTL**: struktur sama FTL; dropdown armada/sopir kosong untuk vendor tanpa master.
- **FCL**: tanpa armada/kontainer; hanya jadwal kapal — Jenis Jadwal Kapal* (Direct/Connecting), Pelayaran* (4), Nama Kapal*, Voyage*, Closing Time*, ETD*, ETA*; tombol **"Simpan Semua"**.
- **LCL**: Kontainer 1 (No. Kontainer*, No. Segel*), Armada Muat*, Sopir Muat*, Mode Penugasan*, + jadwal kapal seperti FCL; tombol Simpan.
- Opsi Mode Penugasan belum dibuka.

### Batch Order (`/order/batch`)
Tiap kartu menampilkan: Download Template Excel, area upload (maks 4 MB), Batal, Import Batch Order.
- Template **LTL dan LCL** terunduh. Header LTL: No, Kota/Kab Asal*, Kota/Kab Tujuan*, Droppoint Asal*, PIC Pengirim, WA PIC Pengirim, Droppoint Tujuan*, PIC Penerima, WA Penerima, Deskripsi Barang*, No DO, Berat, Kubikasi, Vendor*, Tgl Permintaan Muat*, Waktu Perjalanan (Jam)*, Harga*, PPN, PPH. LCL: kolom 2–3 menjadi Pelabuhan Asal*/Tujuan*.
- Catatan format di template: ';' untuk multi drop point (hanya FTL/FCL); '#' antar armada, ';' antar item; PIC/WA kosong diambil dari master Drop Point; tanggal DD/MM/YYYY hh:mm. Catatan menyebut kolom "Jumlah" yang tidak ada di header LTL/LCL.
- **KOREKSI 2026-12-03 (Chrome headed): bukan bug.** Pada FTL dan FCL, "Download Template Excel" adalah tombol dropdown (ikon chevron) yang membuka menu 4 opsi: Normal / Multipickup / Multidrop / Multipoint; tiap opsi memanggil `GET /api/order/batch/template?serviceType=<FTL|FCL>&exampleType=<normal|multipickup|multidrop|multipoint>`. LTL/LCL tidak punya menu (langsung unduh, `exampleType=normal`). Delapan template FTL/FCL terunduh ke `artifacts/explore-out/batch-templates-chrome/`. Diagnosis headless sebelumnya keliru karena klik tombol tidak membuka menu yang kemudian diklik.
- Header FTL: No, Jenis Armada*, Jumlah*, Droppoint Asal*, PIC Pengirim, WA PIC Pengirim, Droppoint Tujuan*, PIC Penerima, WA Penerima, Deskripsi Barang*, No DO, Berat (Kg), Kubikasi (m³), Vendor*, Tgl Permintaan Muat*, Waktu Perjalanan (Jam)*, Harga*, PPN (%), PPH (%). Header FCL: sama, dengan tambahan Pelabuhan Asal*, Pelabuhan Tujuan* (kolom 2–3) dan Metode Pengiriman* (setelah Jumlah*). Keempat varian (Normal/Multipickup/Multidrop/Multipoint) punya header identik; yang berbeda hanya contoh isi (multi nilai dipisah ';' pada Droppoint/PIC/Barang/DO/Berat/Kubikasi). Contoh isi memakai Jenis Armada "Tronton Wings" (FTL) dan "20 Feet" (FCL) yang tidak sama persis dengan nama di master Jenis Armada (mis. "Tronton", "Trailer 20 Feet") — perlu dicek apakah import mencocokkan nama persis.

### Hak Akses & Riwayat
- Edit Hak Akses `/pengaturan-akun/hak-akses/{uuid}/edit`: Nama*, Deskripsi, Terapkan Cepat, matriks sama dengan Detail; Batal/Simpan.
- Riwayat Hak Akses `/pengaturan-akun/hak-akses/riwayat`: tab Perubahan (No/Nama/Tgl Perubahan/Diubah Oleh/Total Perubahan) dan Penghapusan (1 data).
- Klik "N Perubahan" membuka sub-tabel inline: No / Field / Data Sebelum / Data Sesudah (contoh: Status Aktif → Tidak Aktif; Nomor Polisi B7867TY → B7867TYT). Teruji di provinsi, kota, barang, customer, unit, jenis-armada.

### /tracking publik tanpa login
HTTP 200, tanpa redirect, tanpa sidebar. Title "Lacak Pengiriman | Prahu Hub - OMS1"; input Nomor DO + Lacak Pengiriman; sama dengan tampilan saat login.

### Temuan janggal baru
1. ~~Download Template FTL/FCL tidak bereaksi~~ — DICABUT 2026-12-03: tombol itu dropdown 4 opsi (lihat koreksi di atas).
2. Dropdown armada/sopir Tambah Penugasan kosong untuk vendor "Nama Perusahan" (konsisten dengan gap data master).
3. FCL memakai "Simpan Semua", tipe lain "Simpan".
4. Order draf tampil di list utama dengan vendor/kota "-" dan Rp. 0.
5. Riwayat Perubahan Barang bercampur entri "AUTOTEST-20261202 ..." dengan data nyata.

### Masih belum tercapai
Menu Aksi status Menunggu Konfirmasi/Ditolak/Konfirmasi Jadwal/Menunggu Jadwal (0 data); Detail di Riwayat Penghapusan; opsi Mode Penugasan; konfirmasi Batal Edit Hak Akses tidak tertangkap; wizard Buat Order setelah Step 1 (sengaja tidak dilakukan, aksi tulis).

## Tindak Lanjut Celah — 2026-12-03 (putaran 4, Chrome headed)

Skrip: `artifacts/explore-scripts/poin345-20261203.js`, `poin45-retry-20261203.js`, `poin45-retry2-20261203.js`; data `artifacts/explore-out/poin345*.json`, `poin45-retry*.json`. Tidak ada request non-GET (selain `auth/refresh`); tidak ada Simpan.

- **Batal di `/penugasan-tracking/tambah` memakai dialog native `window.confirm`** ("Perubahan akan hilang. Yakin ingin membatalkan?"), muncul **selalu** (form kosong, setelah pilih order, setelah pilih armada). Playwright otomatis menolak dialog native, sehingga halaman terlihat "tidak bereaksi" (kesimpulan putaran 2/3 "tanpa dialog" KELIRU; peta lama benar). Otomasi wajib `page.on('dialog', d => d.accept())` untuk keluar, atau `dismiss()` untuk bertahan. Form Tambah master memakai konfirmasi UI (Tidak/Ya), bukan native.
- **Mode Penugasan** (FTL/LCL): kartu "Tugaskan ke Sopir" dan "Tugaskan ke Pengurus" keduanya ada; **default terpilih "Tugaskan ke Sopir"** (kartu `border-brand-500`). FND-OMS000-RUN-05 tidak reproduce. Mengklik kartu hanya mengganti pilihan visual; field Armada/Sopir tetap sama (belum ada Simpan). Isi/opsi setelah Simpan belum diuji (aksi tulis).
- **Selisih data dijelaskan oleh Riwayat Penghapusan**: Pelayaran — 17+ entri dihapus 27/08/2026 11:11–11:12 oleh Admin Utama (pembersihan data uji, mis. "asdfasdad", "GL 100", "TIREV 200 CC") sehingga tersisa 4 (turun dari 9 pada peta 22/08). Kecamatan — 3 entri dihapus 03/09/2026 ("Tebing Tinggi Kota", "asdf", "Pagejambangan"); selisih bersih 7.286 → 7.285 konsisten dengan penghapusan itu dikurangi penambahan. Tab Riwayat Penghapusan dibuka lewat `getByText('Riwayat Penghapusan',{exact:true})` (bukan `getByRole('button')`).
- **Contoh template Batch Order**: FTL memakai Jenis Armada "Tronton Wings"; Order Step 1 FTL hanya menawarkan 8 opsi (Trailer 40/20 Feet, Tronton, Fuso, CDD Long, CDD, CDE, Pickup) tanpa "Tronton Wings". Belum diketahui apakah import mencocokkan nama persis (butuh upload = aksi tulis; tidak dijalankan).
- **Uji import Batch Order FTL (izin user 2026-12-03, data AUTOTEST, TANPA menekan "Lanjutkan →")**: file `artifacts/explore-out/import-test/AUTOTEST-20261203-FTL-TrontonWings.xlsx` (template FTL Normal, Drop Point/Vendor diganti nilai master valid, Jenis Armada tetap "Tronton Wings"). Setelah file dipilih, halaman menampilkan **Preview Data Order** (Tanggal Upload, Total Data, Jumlah Data Sesuai/Tidak Sesuai, Customer, Nama File) dan tabel baris tidak sesuai dengan kolom **CATATAN ERROR**; tombol "Import Batch Order" diganti **"Batal" / "Lanjutkan →"**, ada "Hapus file". Hasil: Jenis Armada ditandai **"Tronton Wings(Tidak ada data pada master)"** → import mencocokkan nama **persis** terhadap master, dan **contoh isi template FTL bawaan tidak lolos validasinya sendiri** pada kolom Jenis Armada. Tidak ada request non-GET (tidak ada order dibuat). Kolom Customer terisi otomatis dari Drop Point ("PT Bahan Berkualitas").
- **Draf tiket kandidat** (belum diputuskan): `shared/tickets/2026-12-03-temuan-eksplorasi-kandidat.md` — termasuk dugaan improvement "Order Tidak Aktif" 2026-11-23 tidak aktif lagi (label kembali "Riwayat Pembatalan", menu Aksi 5 item).

## Ringkasan Kesiapan Test

**Dokumen skenario**: 6 modul di `scenario/` sudah punya dokumen lengkap — `oms012-order-ftl-auto-stuffing`, `oms013-order-fcl-auto-stuffing`, `oms014-order-ftl-fcl-normal`, `oms015-order-ltl-lcl-universal` (semua ⊂ modul **Order**, baris #5), `oms017-penugasan-tracking` (baris #6), dan `oms022-public-tracking-improve` (halaman publik `/tracking`, di luar sidebar admin — baris #27 di tabel modul, ditambahkan 2026-09-06). oms012 sudah dieksekusi penuh (287 skenario, terakhir run `20260904-130000`, lihat `results/`).

**oms013 siap di-re-run penuh (per 2026-09-05)**: run terakhir `20260824-063407` = 54 passed / 2 failed / 10 blocked (66 dari 75 skenario). Precondition yang dulu memblokir kini terpenuhi: (a) order FCL **Ditugaskan** tersedia — `ORD7556205186` (2 kontainer, No. Perjalanan `TRC11182633`/`TRC90557595`) untuk POS-023/024/025/026, EDG-011, NEG-007; (b) modal "Pilih Jenis Kontainer" kini menampilkan 11 jenis → EDG-012 bisa diuji; (c) NEG-014 (aplikasi vendor) bisa memakai akun vendor #2 `config/env.md`. Catatan: EDG-007 butuh order Ditugaskan **3 kontainer** — belum ada (maksimal 2), tetap kandidat blocked. Failed lama POS-014 (PPh default 0%) perlu re-test karena live kini 2% (Temuan #17). Skenario oms013 tidak punya field `priority` (semua kosong) — perlu diisi bila filter prioritas dipakai.

**oms014 — premis modul (Auto Stuffing OFF) TIDAK tercapai di staging (per 2026-09-05)**: toggle tidak ada di UI maupun API (2x dicek: 2026-08-23 & 2026-09-05), Auto Stuffing **aktif & fungsional** di Step 2 dan Edit Order, absen hanya di Step 4/Detail Order (yang tetap punya "Visualisasi Muatan" generik) — lihat Temuan #18 dan section oms014 tabel D. Run terakhir `20260823-140000` = 103 passed / 37 failed / 13 blocked / 2 skipped (155 dari 173). **Kini terbuka**: POS-046/EDG-031 (13 FTL Ditugaskan, mis. `ORD8337312450` → `TRC61607810` / `L9721IK • CDE`), POS-055/EDG-030 (167 order, 9 halaman), NEG-023/NEG-024/NEG-040 (menu Aksi Proses Pengiriman/Terkirim/Dibatalkan tanpa Edit & Batalkan Order → FND-05 triage lama kemungkinan sudah diperbaiki; NEG-022 perlu re-test akses URL edit langsung). **Tetap blocked / gap desain**: seluruh skenario toggle (POS-007/008/009/010, NEG-028, POS-070, EDG-022, STR-018), skenario "assert absen" AS-OFF (POS-057/058/059/060, NEG-020/021/041/042, dst.), EDG-032 (SKU terpanjang 26 karakter), POS-041/EDG-017 (validasi `Minimal 1 baris barang pada Armada N`), NEG-014 (kalender murni), NEG-033/043/044 (blok alamat 1-2 tanpa tombol Hapus), POS-024/025 (Nomor DO bukan chip), NEG-001 (Selanjutnya enabled sejak awal). **Butuh keputusan user sebelum re-run**: (a) minta tim dev tenant/konfigurasi dengan Auto Stuffing benar-benar OFF, (b) re-run oms014 hanya untuk skenario rule-standar dan tandai skenario AS-OFF `blocked` merujuk Temuan #18, atau (c) revisi assertion AS-OFF menjadi positif (duplikasi oms012/013).

**oms015 siap di-re-run penuh (per 2026-09-06)**: run terakhir `20260827-075803` = 224 passed / 29 failed / 26 blocked. Precondition yang dulu memblokir 16 skenario (0 order LTL/LCL Ditugaskan/lanjut) kini terisi sebagian: LTL Ditugaskan 2 (`ORD8337730685`, `ORD7886177064`) + Terkirim 1 (`ORD7373883424`); LCL Ditugaskan 1 (`ORD8416187200`) + Terkirim 1 (`ORD8338814778`). **Bug-candidate major dikonfirmasi ulang MASIH REPRODUCE, prioritas tinggi untuk fix**: FND-OMS015-01 (Drop Point Asal/Tujuan difilter oleh Kota, kontra REQ-009 — kombinasi kota tertentu, mis. Medan→Palembang, membuat dropdown kosong total dan order mustahil dibuat), FND-OMS015-05 (checkbox "Gunakan komponen harga" default tercentang, kontra AC-029.3, risiko PPN/PPh ikut ditambahkan tanpa disadari user), FND-OMS015-12 (Riwayat Pembatalan tanpa kolom Alasan Pembatalan). **Gap ASM-035 RESOLVED**: Detail Order LTL/LCL kini menampilkan section "No. Resi" (dulu tidak ada) — skenario REQ-058 terkait bisa ditutup sebagai passed, bukan gap desain lagi. Lihat section "Detail Layar Modul Order — Varian LTL/LCL (oms015)" untuk detail lengkap.

**oms017 siap di-re-run sebagian (per 2026-09-06)**: run terakhir `20260829-102240` = 112 passed / 22 failed / 37 blocked / 24 skipped. **Failed lama yang kini kandidat passed** (bug sudah fixed di staging): TC-P-021 (FND-01 filter AND Sopir+Jenis Order), TC-E-009 (FND-02 filter No. Kontainer), TC-N-053/054/055 + TC-E-039/040 (FND-11 Edit FCL — kini diblokir total di level halaman, assertion "field terkunci" perlu disesuaikan ke "halaman Edit ditolak dengan pesan 'Tidak Bisa Edit'"). **Blocked yang kini terbuka**: pagination (65 baris) → TC-P-004/005, TC-N-006, TC-E-002/003. **Tetap blocked**: order metode CY-*/Door-CY (0 di staging) → TC-P-043/044/045/056, TC-N-033/042/043; riwayat tahap/perubahan (0 penugasan pernah diedit) → TC-P-017, TC-E-006/007, FND-10; role Shipper-scoped (akun #3 kosong) → TC-P-001, TC-N-001..003, TC-E-001. **Perhatian executor**: skenario yang mengasumsikan item menu "Edit Penugasan"/"Batalkan Penugasan"/"Isi Kendala"/"Penugasan Sopir Bongkar" di menu Aksi (mockup 139) akan gagal — live hanya Detail + Riwayat Perubahan (Temuan #27); Edit hanya via URL `/penugasan-tracking/{uuid}/edit`. Filter live = 9 field tanpa "Tanggal", plus 2 field baru (Tahapan Tracking, Nama Vendor). **Kandidat bug baru untuk triase**: Temuan #27 (entry point Edit hilang di sisi Admin) dan #28 (banner read-only vendor tidak ditegakkan di level field).

**oms022 siap di-re-run sebagian (per 2026-09-06)**: run terakhir `20260902-094941` = 48 passed / 14 failed / 20 blocked / 16 skipped. **Semua 5 FND masih reproduce** — FND-OMS022-01 (10 SCN) kini punya bukti dari order non-seed dengan timestamp bervariasi (`TRC37808714`, `TRC62627090`) → caveat seeding melemah, **siap dieskalasi ke dev** bersama FND-OMS022-02 (error sistem silent). **Blocked yang kini terbuka**: POS-030 (`ORD7556205186` 2 No. Perjalanan), EDG-017 (order Dibatalkan dengan No. Resi LTL/LCL → publik "tidak ditemukan"; perlu konfirmasi PO expected/tidak), skenario riwayat kosong UI-T08 (semua order Ditugaskan). **Tetap blocked**: Grup A 14 SCN checkpoint parsial granular, Grup B 3 SCN (butuh seed/API), EDG-025. **Perhatian executor**: (a) modal verifikasi kini **auto-close** setelah 4 digit salah — skenario negatif verifikasi harus klik `Lihat Detail` ulang sebelum retry; (b) deep link `?resi=` **auto-search** on-load; (c) direct URL `/tracking/{no}` selalu redirect ke `?resi=` — verifikasi tidak bisa di-bypass; (d) halaman publik menerima No. Resi `RES…` LTL/LCL dengan layar identik; (e) section baru "Cara Lacak Pengiriman" di state awal (jangan dihitung sebagai elemen terlarang UI-T10). Data uji lengkap (19 nomor + 4 digit): section "Detail Layar Modul Public Tracking (oms022)".

`shared/selector-map-order.md` (harvest 2026-08-22) tersedia untuk seluruh modul order — sumber selector utama executor route `/order`. Temuan kunci harvest: aplikasi **tidak punya data-testid sama sekali**, modal tidak memakai `role="dialog"`, panel filter selalu tampil (tombol Filter hanya toggle visual).

**20 modul lain** (di luar Order, Penugasan Tracking, Public Tracking) baru bisa smoke test (`/smoke`) sampai dokumen skenario diisi — termasuk modul baru **Distribusi & Muatan** (`/dashboard-distribusi`) yang belum pernah dieksplorasi isinya.

## Temuan Janggal

1. **[RESOLVED per 2026-09-04]** ~~Tombol "Buat Order" di `/order` tidak bereaksi~~ — **sekarang berfungsi normal**: diklik 1x dari `/order` langsung navigasi ke `/order/buat` dengan wizard Step 1 terbuka, tanpa workaround. Workaround navigasi langsung (`shared/decisions.md` entri 2026-08-22, dipakai di `tests/oms012-order-ftl-auto-stuffing.spec.js`) **tidak lagi diperlukan** tapi tetap harmless bila dipertahankan di spec — pertimbangkan update dokumentasi/komentar terkait.
2. **[INTERMITEN]** Tab **"Hak Akses"** di `/pengaturan-akun`: explore pagi 2026-08-22 terkonfirmasi 2x tidak mengganti konten (bukti: `artifacts/screenshots/explore/pengaturan-akun-hakakses.png`), tapi smoke run malam (`smoke__20260822-225445`) tab **berfungsi** (URL berubah `?tab=hak-akses`, konten berganti). Kandidat bug intermiten state switching — pantau di run berikutnya. **Update 2026-09-05 siang**: berfungsi (URL `?tab=hak-akses`, tabel 7 baris) — 2 dari 3 pengecekan OK, tetap pantau.
3. Console error **401** pada `https://apioms-staging.prahu-hub.com/api/auth/refresh` — **tidak muncul pada run ini** (0 error console sepanjang sesi). Kemungkinan intermiten atau sudah diperbaiki; pantau di run berikutnya.
4. **[BARU]** Tombol **lonceng notifikasi** (badge "5") di header tidak membuka panel/dropdown apa pun saat diklik — severity rendah. Bukti: `artifacts/screenshots/explore/notifikasi-bell.png`. **Update 2026-09-05**: kemungkinan berkorelasi dengan Temuan #14 (CORS error endpoint `unread-count`). **Masih reproduce 2026-09-05 siang** (badge "3", klik tidak mengubah DOM; bukti `header-bell-clicked-20260905.png`).
5. **Master Sopir** tidak memiliki tombol "Riwayat" seperti master data lain — kandidat inkonsistensi UI kecil.
6. Label `/master/customer` tidak konsisten: menu "Master Drop Point", tombol "Tambah Perusahaan" — kandidat inkonsistensi copywriting.
7. **[BUG-CANDIDATE — BARU 2026-09-04]** Dropdown filter **"Status"** (`Semua Status`) di `/order` tidak bisa diklik via mouse normal — Playwright click gagal timeout berulang (30+ detik) karena elemen lain (header sticky `z-99999`, `<th>` tabel) mencegat pointer event di posisi tombol, bahkan setelah reload fresh. Hanya berhasil via `dispatchEvent` JS langsung. Berpotensi masalah nyata bagi user mouse asli — perlu verifikasi ulang di sesi lain untuk memastikan bukan artefak sesi otomasi ini.
8. **[BARU 2026-09-04]** Batch Order (`/order/batch`) **tidak punya submenu tipe order** (Normal/Multipickup/Multidrop/Multipoint) seperti diasumsikan beberapa dokumen skenario — struktur aktual: pilih 1 dari 4 kartu Jenis Pengiriman (FTL/FCL/LTL/LCL) → langsung muncul area Download Template Excel + upload, tanpa breakdown tipe order lebih lanjut.
9. **[BARU 2026-09-04]** "Riwayat Perubahan" adalah **halaman terpisah** (`/order/{id}/riwayat`, diakses dari menu Aksi row Daftar Order) — bukan tab/section di dalam Detail Order seperti disebut di beberapa dokumen lama.
10. **[BARU 2026-09-04]** Popup "Visualisasi Muatan" versi **wizard Step 4** berfungsi normal (render 3D tanpa error) — mengonfirmasi bug 404 yang tercatat sebelumnya di modul oms012 spesifik pada versi **Detail Order**, bukan bug universal fitur ini. **Update 2026-09-05**: Visualisasi Muatan di **Detail Order FCL** (`ORD7556205186`, Ditugaskan) render 3D normal tanpa 404 — bug lama tidak reproduce pada FCL. **2026-09-05 siang**: Detail Order **FTL** (Menunggu Penugasan & Ditugaskan) juga render 3D normal tanpa 404 — bug 404 lama tampaknya sudah hilang untuk semua jenis order.
11. Tab judul browser **Edit Order** generik "PT. OMESH" (bukan pola "Edit Order | PT. OMESH" seperti Detail Order) — inkonsistensi kecil.
12. **[BARU 2026-09-05, UX sedang]** Route Detail/Edit Order memakai **UUID internal** (`/order/{uuid}`), bukan kode ORD. Navigasi langsung `/order/ORD7556205186` → `GET /api/order/ORD7556205186` **400** + halaman "Gagal memuat data order." Dampak test: executor WAJIB masuk lewat menu Aksi "Detail"/klik baris (atau ambil href dari DOM), jangan direct-URL dengan kode ORD.
13. **[BARU 2026-09-05, rendah]** Sub-modal **"Pilih Jenis Kontainer"** (dalam panel Hitung Ulang Kontainer) tidak ikut tertutup saat panel induk ditutup via Escape — tersisa mengambang tanpa konteks, harus ditutup manual via X (aria "Tutup"). Bukti: `order-fcl-hitung-ulang-pilih-jenis-kontainer.png`.
14. **[BARU 2026-09-05, rendah — console]** **CORS error** `GET https://apioms-staging.prahu-hub.com/api/notifications/unread-count` (No 'Access-Control-Allow-Origin' header, `net::ERR_FAILED`) saat `/order/buat` dibuka. Bukan blocker fungsional; jangan dihitung sebagai kegagalan skenario, tapi laporkan ke dev. **2026-09-05 siang**: sekali terjadi juga pada `GET /api/order?page=1&limit=20` (transient, sukses saat retry) — kemungkinan beban multi-sesi staging.
15. **[BARU 2026-09-05, UX minor]** Kartu **"Metode Pengiriman"** Step 1 tampak "Door to Door" ter-highlight default, tapi klik "Selanjutnya" tanpa mengklik kartu memunculkan validasi "Metode Pengiriman harus dipilih". Validasi benar, styling default menyesatkan.
16. **[KOREKSI 2026-09-05]** "Order Kembali" muncul di menu Aksi **kedua** status (Ditugaskan dan Menunggu Penugasan) — FND-01 / SCR-03 di `shared/selector-map-order.md` direvisi (dulu hanya terverifikasi di Menunggu Penugasan karena belum ada data Ditugaskan).
17. **[KOREKSI 2026-09-05]** Default **PPh** di Step 3 kini **2%** (run oms013 2026-08-24 mencatat 0% → failed POS-014). Kemungkinan sudah diperbaiki/dikonfigurasi ulang di staging — verifikasi ulang saat re-run oms013 sebelum menutup temuan lama.
18. **[BARU 2026-09-05 siang, MAJOR — premis modul oms014]** **Toggle add-on Auto Stuffing tidak ada** di UI (`/setting/sistem` 8 accordion, `/setting/general`, `/setting/preferensi-notifikasi`, `/pengaturan-akun`, `/akun-saya`, `/simulasi-muatan`, header, wizard) maupun API (`setting/system`, `setting/site`, `setting/general`, `auth/me`, endpoint wizard — 0 key `stuffing/addon/feature`). Kondisi live: Auto Stuffing **aktif & fungsional** di wizard Step 2 semua tipe (FAB `Hitung Ulang Armada` enabled setelah ada barang → drawer rekomendasi lengkap; `Visualisasi Terbaru` enabled sejak awal) dan di Edit Order; **absen** di Step 4 Review & Detail Order (hanya tombol `Visualisasi Muatan` generik). Re-confirm FND-01/FND-02 triage `20260823-140000`. Skenario AS-OFF oms014 tidak dapat dipenuhi tanpa keputusan user (lihat Ringkasan Kesiapan). Bukti: `setting-sistem-20260905.png`, `verify2-hitung-ulang-armada-drawer.png`, `verify2-visualisasi-terbaru-drawer.png`.
19. **[KOREKSI 2026-09-05 siang]** Menu Aksi status **Proses Pengiriman / Terkirim / Dibatalkan** = Detail, Order Kembali, Riwayat Perubahan — **tanpa Edit & tanpa Batalkan Order**. FND-05 triage 2026-08-23 ("Edit untuk Proses Pengiriman tidak diblokir di listing") tampak sudah diperbaiki di sisi UI; akses URL `/order/{uuid}/edit` langsung untuk status ini masih perlu re-test (NEG-022).
20. **[BARU 2026-09-05 siang, perlu verifikasi]** Field **Waktu Perjalanan** di Step 3 FTL **tampil sebelum Vendor dipilih** — kontra `shared/decisions.md` 2026-08-23 (NEG-016/EDG-013: "hanya muncul setelah Vendor dipilih"). Executor jangan hard-fail pada urutan kemunculan; catat kondisi aktual.
21. **[BARU 2026-09-05 siang, perlu verifikasi]** Setelah company "indomaret" dipilih, dropdown **Drop Point Asal tetap 26 opsi lintas company** (tidak terfilter) — kontra `decisions.md` 2026-08-28 (Drop Point terfilter per company). Dampak fungsional rendah.
22. **[BARU 2026-09-05 siang, gap desain]** **Nomor DO** yang diisi `A, B` dirender sebagai **satu baris teks**, bukan chip per nomor dengan tombol hapus (desain 020/021) → POS-024/POS-025/EDG-006/STR-005 kandidat gap desain, bukan failed.
23. **[BARU 2026-09-05 siang, blocker skenario]** Blok alamat **1 dan 2** pada Multipickup/Multidrop/Multipoint **tidak punya tombol Hapus** (minimum 2 dipaksa struktural; `Tambah Baris Input` hanya untuk blok ke-3+) → NEG-033/043/044 (validasi < 2 alamat) tidak bisa dieksekusi dari kondisi awal.
24. **[BARU 2026-09-05 siang, gap desain]** Step 1: **kartu FTL sudah terpilih default** saat wizard dibuka; `Simpan ke Draf` & `Selanjutnya` **tampil/enabled sejak awal** sebelum Tipe Pengiriman dipilih (kontra ui-inventory S-03/ASM-028; NEG-001 & EDG-033 → gap desain). Dropdown company berlabel default `Semua Pengirim`/`Semua Penerima` (gaya filter, kandidat copy leftover).
25. **[BARU 2026-09-05 siang, minor]** Label item menu Aksi bervariasi per jenis order: **"Lihat No. Perjalanan"** (FTL/FCL) vs **"Lihat No. Resi"** (LCL) — perlu klarifikasi apakah disengaja.
26. **[BARU 2026-09-05 siang, copy]** Opsi filter Status memakai **"Isi Data Pengiriman"** (desain: "Isi Data Dasar"); empty-state Step 2 `Belum ada barang. Klik "Pilih Barang"` **tanpa spasi** sebelum kutip penutup (koreksi ASM-024); validasi unit kosong `Minimal 1 baris barang pada Armada N`.
27. **[BARU 2026-09-06, KANDIDAT BUG — navigasi]** **Edit Penugasan tidak punya entry point UI di sisi Admin**: menu Aksi baris `/penugasan-tracking` hanya berisi Detail + Riwayat Perubahan untuk semua kombinasi jenis/status yang diuji, dan halaman Detail Penugasan tidak punya tombol Edit — padahal route `/penugasan-tracking/{uuid}/edit` tetap hidup dan bisa diakses via URL langsung. Mockup 139 menggambar 6 item (termasuk Edit Penugasan, Batalkan Penugasan, Isi Kendala, Penugasan Sopir Bongkar). Perlu triase: by design (hanya vendor yang boleh edit?) atau link hilang. Bukti: `oms017-penugasan-actionmenu-*.png`, `oms017-penugasan-detail.png`.
28. **[BARU 2026-09-06, KANDIDAT BUG — integritas data]** Halaman Edit Penugasan FCL status **Belum Berangkat** milik vendor (PT. Intan Emas Permata) menampilkan banner **"mode read-only"**, tetapi seluruh input (`No. Kontainer`, `No. Segel`, radio armada/sopir, `Nama Kapal`, `Voyage`, dst.) punya `disabled=false`, `readonly=false`, `pointer-events:auto` — field secara teknis tetap interaktif. Tidak dicoba submit (aturan read-only explore); perlu diuji apakah Simpan benar-benar ditolak backend. Bukti: `oms017-penugasan-edit-fcl-locked-check.png`.
29. **[BARU 2026-09-06, infra]** Koneksi ke `oms-staging.prahu-hub.com` sempat 2x gagal **522 Connection timed out** (Cloudflare) dalam satu sesi explore, retry langsung sukses. Bukan bug aplikasi; executor sebaiknya punya retry ringan pada `page.goto` agar tidak salah menandai skenario failed. **2026-09-06 lanjutan 2**: 1x lagi pada `/tracking`, retry sukses.
30. **[KOREKSI 2026-09-06, executor]** Modal verifikasi 4 digit di `/tracking` **otomatis tertutup** setelah 1x input salah (toast `Data yang diinputkan salah`), kontra `selector-map-tracking.md` 2026-09-02 ("modal tetap terbuka"). Retry harus klik `Lihat Detail` lagi. Bukti: `oms022-public-tracking-verifikasi-salah.png`.
31. **[BARU 2026-09-06, UX minor]** Batas 10 nomor perjalanan di `/tracking` ditegakkan **diam-diam**: input 11 nomor → hanya 10 chip terbentuk, nomor ke-11 hilang tanpa pesan/error apa pun (helper text menyebut batas, tapi tidak ada feedback saat dilanggar). Bukti: `oms022-public-tracking-multi-chip.png`.
32. **[BARU 2026-09-06, perlu konfirmasi PO]** Order LTL/LCL **Dibatalkan** yang masih punya No. Resi di admin (`ORD8331456722` → `RES16310509`, `ORD8331533103` → `RES55726511`) dijawab `Nomor perjalanan tidak ditemukan` oleh halaman publik — resi tidak dapat dilacak setelah pembatalan. Bisa expected (order batal disembunyikan) atau gap (user tidak diberi tahu bahwa order dibatalkan). Bukti: `oms022-admin-detail-order-ORD8331456722-dibatalkan-resi.png`.
33. **[BARU 2026-09-06, kualitas data staging]** Riwayat publik `TRC03546401` (`ORD8338721286`, FCL Multipoint, Proses Pengiriman) berpola interval mingguan (04/09 → 11/09 → 17/09 → 24/09) dengan **beberapa tanggal di masa depan** relatif 2026-09-06 — indikasi event dihasilkan simulator/cron berjadwal, bukan GPS real-time. Executor jangan meng-assert "timestamp ≤ sekarang" secara ketat di staging. Bukti: `oms022-public-tracking-multi-alamat-ORD8338721286.png`.
34. **[BARU 2026-09-06, kualitas data / kandidat bug]** Riwayat publik `TRC62627090` (`ORD7466529895`, FCL Multipickup) memuat entri berlokasi "Kota Pematangsiantar" yang tidak cocok dengan alamat asal/tujuan mana pun di Detail Order — indikasi event tracking lintas-order atau seed salah. Perlu cek backend sebelum dianggap bug aplikasi.

## Screenshot

28 file (run 2026-08-22) + 20 file (run 2026-09-04 pagi, prefix `order-*`) + 11 file (run 2026-09-04 lanjutan, prefix `order-fcl-*`) + **13 file (run 2026-09-05 lanjutan FCL, prefix `order-fcl-*`, daftar di section "lanjutan 2026-09-05")** di `artifacts/screenshots/explore/`, plus 2 bukti temuan: `pengaturan-akun-hakakses.png`, `notifikasi-bell.png`. **+ 34 file (run 2026-09-05 siang, oms014: prefix `order-ftl-*`, `verify2-*`, `recon-*`, `*-20260905.png`; daftar di section oms014).** **+ 10 file (run 2026-09-06, oms015: prefix `oms015-ltl-lcl-*`) + 13 file (run 2026-09-06 lanjutan, oms017: prefix `oms017-penugasan-*`) + 14 file (run 2026-09-06 lanjutan 2, oms022: prefix `oms022-*`; daftar di masing-masing section).**


## Eksplorasi oms000-jenis-produk — 2026-09-07 12:18 WIB

Status: **blocked pada login; peta navigasi internal belum diverifikasi ulang**. Eksplorasi read-only pada state yang sedang aktif, tanpa PATCH entitlement atau perubahan data.

| # | Modul | Route | Jenis Halaman | Aksi Utama | Ada Dokumen Skenario? | Catatan |
|---|---|---|---|---|---|---|
| OMS000-1 | Login OMS | /login | Form autentikasi | Login, Lupa Password? | Ya — oms000-jenis-produk | Heading Selamat Datang; input Masukkan Email dan Masukkan Password terlihat dan enabled pada diagnosis read-only |
| OMS000-2 | Status produk dan add-on | API: /api/system/status pada apioms-staging.prahu-hub.com | JSON konfigurasi frontend | GET read-only | Ya — oms000-jenis-produk | products=[OMS]; addOns=AUTO_STUFFING, SERVICE_FTL, SERVICE_LTL, SERVICE_LCL, SERVICE_AIR_FREIGHT, SERVICE_FCL; productSource=core, addOnSource=core |

Percobaan akun Admin Utama dan Vendor masing-masing timeout menunggu navigasi setelah klik Login. Belum ada bukti penolakan kredensial: daftar respons JSON yang tercatat hanya setting/site, system/status, auth/refresh; tidak ada respons login yang tertangkap. Masalah timing/hydration pada executor masih mungkin. Dua percobaan dihentikan mengikuti batas login panduan; tidak menyimpulkan akun terkunci atau akses produk ditolak.

Belum terpetakan ulang: matriks menu Shipper/Vendor, state TMS dan gabungan, Pengaturan Sistem, opsi Sopir/Pengurus, form order per add-on, varian TMS LKL. Peta modul dari eksplorasi sebelumnya tetap merupakan data historis. Tidak ada verdict test-module baru.

Screenshot: `artifacts/screenshots/explore/oms000-jenis-produk-login-20260907.png`. Bukti terstruktur: `artifacts/oms000-current/explore-2026-09-07T05-18-12-400Z/map.json`; diagnosis login: `artifacts/oms000-current/explore-2026-09-07T05-18-12-400Z/login-diagnosis.json`.

