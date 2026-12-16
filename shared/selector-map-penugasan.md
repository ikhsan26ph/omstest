# Selector Map — Modul Penugasan Tracking (`/penugasan-tracking`)

- **Tanggal harvest**: 2026-09-20 (harvest pertama untuk file ini — sebelumnya belum ada `shared/selector-map-penugasan.md`).
- **Modul pemicu**: `oms017-penugasan-tracking`.
- **Base URL**: `https://oms-staging.prahu-hub.com`.
- **Akun**: Admin Utama (`finance.roro1@gmail.com`, akun #1 `config/env.md`), sesi browser berkelanjutan (sudah login dari sesi sebelumnya).
- **Sumber acuan sebelum harvest**: `scenario/oms017-penugasan-tracking/oms017-penugasan-tracking.analysis.md` (UI Inventory — **diturunkan dari 22 file PNG desain/mockup, BUKAN live**, banyak varian layar yang saling bertentangan seperti 127 vs 139 vs 145 untuk Daftar) dipakai sebagai indeks awal; `explore/module-map.md` section "Detail Layar Modul Penugasan Tracking" (live explore 2026-09-06) dipakai sebagai referensi tambahan. **Live hari ini menunjukkan aplikasi sudah berubah signifikan dari kedua sumber tersebut** — lihat "Temuan Struktural Penting" di bawah.
- **Cakupan live 2026-09-20**: Daftar Penugasan Tracking + Panel Filter, Menu Aksi per baris (berbagai kombinasi jenis order/status/metode pengiriman), Tambah Penugasan (FTL 2-armada, FCL 1-kontainer Door to Door), Detail Penugasan (FTL Normal, FCL CY to Door Multidrop), Riwayat Penugasan (panel inline), Riwayat Perubahan (halaman terpisah), Edit Penugasan (FCL CY to Door, status Belum Berangkat), **bonus**: Isi Data Tracking, Penugasan Sopir Bongkar.
- **Skipped**: LTL/LCL varian Tambah/Detail/Edit tidak dibuka langsung sesi ini (representasi FCL sudah mewakili sebagian besar field khusus kontainer; LTL cukup terwakili oleh FTL karena struktur field identik per REQ-030/037/038); modal/dialog validasi error (REQ-034/049/056-058) tidak dipicu (perlu isi form penuh, di luar cakupan read-only harvest).

## Pembaruan 2026-12-16 - keputusan PO: aturan Edit Penugasan (menimpa catatan REG-04/REG-05 di bawah)

Sumber: `shared/tickets/2026-12-16-draf-matriks-edit-penugasan.md`, `results/_draf-matriks-edit-penugasan__20261216.md`, `results/_verifikasi-ulang-edit-via-menu__20261215.md`. Log: `results/_revisi-dok__oms017-aturan-edit__20261216.md`.
- **Gating menu Aksi (kebab) per status dan pengelola**: item `Edit` (`menu.getByRole('button', { name: /^Edit/ })`, scoped ke menu baris) dan `Isi Data Tracking` **ada** pada Belum Berangkat dan Dalam Perjalanan (semua tahap) bila user = pengelola penugasan; **hilang dari DOM** (bukan disabled, tanpa tooltip) bila penugasan **Selesai** (menu = Detail, Bagikan Tracking, Riwayat Perubahan) atau user bukan pengelola. Pengelola mengikuti atribut vendor (`order.vendor.pengelola` = ADMIN atau VENDOR): Admin tidak melihat Edit pada vendor "dikelola vendor"; Vendor tidak melihat penugasan yang dikelola Admin di daftarnya. Assert gating dengan `toHaveCount(0)`, bukan `toBeDisabled()`.
- **Menu Aksi Vendor**: Detail, Edit, Isi Data Tracking (+ Penugasan Sopir Bongkar pada FCL/LCL Door to Door dan CY to Door); tanpa `Bagikan Tracking` dan `Riwayat Perubahan` (PERTANYAAN TERBUKA, belum diputuskan). Penugasan Selesai milik Vendor: hanya Detail.
- **Modal "Tidak Bisa Edit" hanya muncul bila URL `/penugasan-tracking/{id}/edit` dibuka LANGSUNG** (penugasan Selesai); lewat menu Aksi modal ini tidak pernah tampil karena item Edit hilang. Jangan jadikan modal sebagai jalur uji utama; jalur utama = assert item Edit tidak ada. Pemeriksaan server: `PUT /api/penugasan/{id}` -> 409 `CANNOT_EDIT_IN_PROGRESS` (Selesai) atau 403 `OPERATIONAL_CONTROL_LOCKED` (bukan pengelola; 403 didahulukan dari 409).
- **Halaman Edit (Belum Berangkat s.d. Dalam Perjalanan semua tahap)**: tidak ada kunci per field. Bebas diubah: Armada/No. Polisi/Jenis Armada (manual), Sopir + No. WA, `No. Kontainer`, `No. Segel`, dan pada **LCL** seluruh Jadwal Kapal (Direct/Connecting, Pelayaran, Nama Kapal, Voyage, Closing Time, ETD, ETA, Kapal Connecting; ETD/ETA ikut mengubah Waktu Perjalanan order). **FCL**: Jadwal Kapal teks read-only (tanpa input Nama Kapal/Voyage/Pelayaran). Info Order termasuk **Jenis Kontainer** read-only di UI. Semua catatan "terkunci setelah Selesai Muat/Menunggu Proses" (REQ-077/078/079) di bawah USANG.
- Banner `role=status` "mode read-only" muncul pada akses pihak non-pengelola via URL langsung (REG-09), bukan pada Vendor di penugasannya sendiri.

## Pembaruan 2026-12-14 - verifikasi regresi tahap 4 dan verifikasi ulang Edit Penugasan (PALING AKURAT; menimpa Temuan lama yang bertentangan)

Sumber: `results/_triage__oms017-penugasan-tracking__20261212-tahap4.md`, `results/_verifikasi-ulang-edit-penugasan-detail__20261214.md`, `results/_verifikasi-ulang-penugasan-oms000__20261214.md`, `results/_jendela-entitlement__20261212.md`.
- **Status penugasan nyata**: `Belum Berangkat`, `Dalam Perjalanan`, `Selesai` (filter Status hanya 3 nilai, tanpa Dibatalkan). Tahap tracking terkini: Berangkat Muat, Selesai Muat, Berangkat Bongkar, Selesai Bongkar. Panel filter live ~11 field; filter yang sudah diterapkan **bertahan** lintas navigasi/reload dalam sesi (Reset untuk mengosongkan). Opsi Tahapan Tracking hanya "Selesai Muat" dan "Selesai Bongkar" dan filter = tahap TERKINI saja (bug-candidate REG-03).
- **Menu Aksi bergantung entitlement**: `Isi Kendala` dan `Alihkan Armada` hanya pada tenant dengan TMS. OMS-only: FTL belum Selesai 5 item (Detail, Bagikan Tracking, Edit, Isi Data Tracking, Riwayat Perubahan); FCL/LCL Door to Door & CY to Door 6 (+ Penugasan Sopir Bongkar); Door to CY & CY to CY 5. Dengan TMS: FTL 7, FCL D2D/CY to Door 7, Door to CY 6. Vendor #2: menu tanpa Bagikan Tracking/Riwayat Perubahan pada sampel (perlu keputusan).
- **Mode Penugasan** (Temuan #5 lama "hanya 1 opsi Pengurus" USANG): pada OMS-only blok Mode Penugasan dan banner PIC **tidak dirender sama sekali**; payload otomatis `usePengurus:true` (`modePenugasan=PENGURUS`). Pada tenant dengan TMS tampil per card (default "Tugaskan ke Sopir"), banner PIC hanya di card FCL.
- **Edit Penugasan** (`/penugasan-tracking/{id}/edit`): untuk status **Selesai** seluruh form diganti modal "Tidak Bisa Edit" ("Tidak bisa melakukan edit karena sudah dalam proses pengiriman") + backdrop `div.fixed inset-0`; Simpan/Batal di belakangnya tidak bisa diklik; server 409. Untuk Belum Berangkat dan Dalam Perjalanan (semua tahap) form penuh tanpa `disabled`/`readonly` apa pun (REG-04 DILEPAS 2026-12-16: perilaku ini = aturan). Simpan membuka dialog "Konfirmasi Penugasan" (Periksa Kembali / **Simpan**) lalu `PUT /api/penugasan/{id}`. Jadwal Kapal FCL = teks read-only; **LCL = form editable** (aturan resmi, REG-05 dilepas 2026-12-16). Penugasan kelola vendor menampilkan banner `role=status` "Anda hanya dapat melihat data ini (mode read-only)" tetapi form aktif (REG-09). Info Order Edit FTL tanpa Jumlah Armada.
- **Pop-up simpan per card** berjudul "Konfirmasi Penugasan" (final = "Penugasan Berhasil"); tombol lanjut FCL = "Tugaskan Armada Lain" (PARSIAL-03). Simpan Semua FCL masih memunculkan pop-up (PARSIAL-07). Tambah Penugasan FTL >= 2 armada punya checkbox "Terapkan ke semua armada" / "Sama dengan Armada N".
- **Detail Penugasan**: tab History Tracking FCL kini `Per Lokasi` + `Timeline` (sama dengan LTL); tanggal tampil "DD/MM/YYYY, HH.mm"; tanpa badge status penugasan (FND-OMS017-13). **Riwayat Penugasan** tanpa perubahan = satu entri "Penugasan Awal" (tanpa empty state).
- **Isi Data Tracking**: hanya tahap Selesai Muat/Selesai Bongkar; dropzone foto "Maks. 6 foto baru, 10MB per foto" (spec 4 MB, menunggu verifikasi); GIF/0 byte/korup diterima (hanya `accept=image/*`, PDF ditolak "bukan gambar"). **Penugasan Sopir Bongkar** Batal -> `/penugasan-tracking` tanpa dialog (FND-OMS017-03/06). Kolom Sopir pada baris FCL CY to Door tidak dirender (5 `td` untuk 7 header; TC-E-005).
- LCL maksimal 1 kontainer (API order menolak >1). Kandidat: unit IN_PROGRESS tanpa event tracking (6 unit; 5 milik pihak lain).

## Temuan Struktural Penting (perbedaan vs dokumen lama — DILAPORKAN APA ADANYA)

1. **Menu Aksi per baris JAUH lebih kaya dari catatan lama, dan JUMLAHNYA BERVARIASI per baris** — `module-map.md` (2026-09-06) mencatat "hanya 2 item: Detail, Riwayat Perubahan" untuk SEMUA baris. Live hari ini, jumlah item bervariasi 2–5 tergantung data/order:
   - Order **status Selesai** (SPK, FTL): **2 item** — Detail, Riwayat Perubahan.
   - Order **FTL lama** (dibuat sebelum batch 2026-09-19, data uji "asdfsadf1223"), status Belum Berangkat: **2 item saja** — Detail, Riwayat Perubahan (TIDAK ada Edit/Isi Data Tracking meski Belum Berangkat).
   - Order **FCL CY to Door** (AUTOTEST, dibuat 2026-09-19), status Belum Berangkat: **5 item** — Detail, Edit, Isi Data Tracking, **Penugasan Sopir Bongkar**, Riwayat Perubahan.
   - Order **LCL CY to CY** (AUTOTEST), status Belum Berangkat: **4 item** — Detail, Edit, Isi Data Tracking, Riwayat Perubahan (TANPA Penugasan Sopir Bongkar — sesuai REQ-067, CY to CY dikecualikan).
   - **Kesimpulan**: REQ-007 (4 item: Detail, Edit, Isi Data Tracking, Riwayat Perubahan) sudah terimplementasi, PLUS item ke-5 kondisional "Penugasan Sopir Bongkar" untuk metode pengiriman Door to Door/CY to Door (sesuai REQ-064). TAPI ada juga order lama yang cuma render 2 item walau statusnya Belum Berangkat — kemungkinan field/kondisi tertentu pada data lama (pra migrasi fitur) menyebabkan Edit/Isi Data Tracking tidak dirender. **Belum diselidiki root cause**; dicatat sebagai gap/observasi, bukan diverifikasi sebagai bug pasti karena baru diamati 1 sampel.
   - Menu 6-item dari mockup 139 (`Isi Kendala` + `Penugasan Sopir Bongkar`) **TIDAK sepenuhnya terimplementasi** — `Isi Kendala` tidak pernah muncul di sample manapun.
2. **Tombol Aksi (icon `...`) TIDAK punya `aria-label`, tapi punya atribut HTML `title="Aksi"`** — accessible name computation browser mengambil dari `title`, sehingga `getByRole('button', {name:'Aksi'})` tetap valid selama di-scope per baris (tidak unik lintas tabel).
3. **Filter panel field PERSIS 9 field seperti disebutkan di task** (sesuai juga dengan `module-map.md` 2026-09-06): ID Order, Jenis Order, Kota Asal, Kota Tujuan, No. Polisi/Kontainer, Sopir/Petugas, Status, Tahapan Tracking, Nama Vendor — **tanpa tanda wajib (`*`)**, kontras dengan mockup 139 yang memberi semua label tanda `*` (D-03 di analysis.md, dikonfirmasi tetap error styling mockup, bukan perilaku live). Panel filter tampak **selalu expanded** pada sesi ini terlepas dari klik tombol "Filter" — tidak berhasil diverifikasi apakah tombol itu memang toggle collapse/expand atau mengontrol elemen lain (mungkin dipengaruhi state sesi sebelumnya).
4. **Tabel kolom LIVE = 5 kolom**: `ID Order` + `Vendor` (gabung 1 header, cell berisi kode ORD + badge jenis FTL/FCL/LTL/LCL + badge Metode Pengiriman khusus FCL/LCL + nama vendor), `Rute`, `No. Polisi/No. Kontainer` + `Sopir` (gabung 1 header; sel FCL/LCL kontainer menampilkan `Muat: <nopol> • <sopir>` / `Bongkar: <nopol> • <sopir>` terpisah baris), `Status` (badge `Belum Berangkat`/`Dalam Perjalanan`/`Selesai` — HANYA 3 nilai terlihat, tidak ada `Dibatalkan` pada sample), kolom Aksi tanpa header teks. **Tidak ada** sub-header "Tanggal Mulai Tracking" (kontras mockup 139/145).
5. **Tambah Penugasan FCL/LCL/FTL kini punya field baru "Mode Penugasan"** (card button, bukan radiogroup HTML) — **dikonfirmasi HANYA render 1 opsi "Tugaskan ke Pengurus"** (`grid-cols-1`, 0 `<input type=radio>`, 1 `<button>`) baik untuk FTL maupun FCL. Ini **REPRODUCE LANGSUNG hari ini (2026-09-20)** dari bug **FND-OMS000-RUN-05** yang tercatat di `shared/decisions.md` (2026-09-07/08, 2026-09-18, 2026-09-19) — opsi "Tugaskan ke Sopir" masih hilang total dari DOM, bukan disabled. **[USANG 2026-12-14: kini seluruh blok Mode Penugasan tidak dirender di OMS-only; lihat Pembaruan 2026-12-14]** Field "Mode Penugasan" ternyata muncul juga di form FTL (bukan cuma FCL/LCL seperti tersirat REQ-065a), per-card (1 Mode Penugasan per Armada/Kontainer).
6. **Tombol "Batal" di Tambah Penugasan memicu native browser `confirm()` dialog** ("Perubahan akan hilang. Yakin ingin membatalkan?"), BUKAN modal custom React seperti diasumsikan beberapa dokumen lama — perlu `browser_handle_dialog` / `page.on('dialog')`, bukan selector DOM biasa.
7. **Tombol "Batal" di Edit Penugasan TIDAK memunculkan dialog apa pun** ketika tidak ada perubahan data — langsung navigasi ke `/penugasan-tracking`. Konsisten dengan catatan `shared/decisions.md` 2026-09-06 ("tombol Batal tanpa dialog konfirmasi, konsisten Batch 12").
8. **BUG-CANDIDATE BARU (live, REQ-066 violation)**: Tombol "Batal" pada halaman **Penugasan Sopir Bongkar**, ketika diakses dari tombol "Penugasan Sopir Bongkar" DI DALAM halaman **Isi Data Tracking**, menavigasi ke **`/penugasan-tracking`** (Daftar), BUKAN kembali ke `/penugasan-tracking/{uuid}/isi-tracking` (Isi Data Tracking) seperti disyaratkan REQ-066 ("kembali ke halaman Isi Data Tracking — BUKAN halaman Penugasan Tracking", ditekankan berulang di spec sebagai skenario kritikal). Dikonfirmasi via URL final: setelah klik Batal dari `/penugasan-tracking/{uuid}/tugaskan-bongkar` (yang dibuka dari dalam Isi Data Tracking), hasil akhir = `/penugasan-tracking`. Perlu retriase — kemungkinan `bugCandidate` baru untuk modul ini.
9. **Halaman Isi Data Tracking (route `/penugasan-tracking/{uuid}/isi-tracking`) untuk FCL/LCL punya alur bertahap lebih kaya dari REQ-051**: section berurutan **Muat → Kapal Berlayar → Kapal Sandar → Bongkar (per kota)**, dengan tahap terkunci ("Belum giliran" + pesan "Selesaikan Muat dulu sebelum bisa isi Kapal Berlayar.") sampai tahap sebelumnya selesai. REQ-051 hanya menyebut "Selesai Muat"/"Selesai Bongkar"; live menunjukkan tahap kapal (Berlayar/Sandar) sebagai tahap tersendiri yang wajib diisi berurutan, konsisten dengan History Tracking yang juga menampilkan tahap "Kapal Berlayar"/"Kapal Sandar" terpisah (lihat temuan #10). Field per tahap Muat: Tanggal Muat*, No. Kontainer* + No. Segel* (editable, sesuai REQ-063), Foto* (dropzone "Klik atau seret foto ke sini"), Keterangan (opsional).
10. **DISKREPANSI vs REQ-057**: dropzone foto pada Isi Data Tracking menampilkan teks **"Maks. 6 foto baru, 10MB per foto"** — REQ-057 mensyaratkan maksimal **4 MB** per foto. Belum diverifikasi apakah ini teks UI yang salah atau validasi backend benar-benar 10MB; dicatat sebagai discrepancy untuk klarifikasi/triase, BUKAN langsung disimpulkan sebagai bug.
11. **History Tracking (Detail Penugasan) untuk FCL/LCL dikelompokkan per label "Muat"/"Bongkar"**, bukan cuma daftar kota flat seperti FTL/LTL: grup "Muat" berisi 3 tahap bernama (`Muat`, `Kapal Berlayar`, `Kapal Sandar`, semuanya "Belum diisi" bila belum ada data), grup "Bongkar" berisi kartu per kota tujuan (label kota + alamat + "N/2 tahapan tercatat"). FTL/LTL History Tracking HANYA berisi grup kota (tanpa tahap kapal) — konsisten `module-map.md` lama.
12. **Detail Penugasan FCL memakai layout varian "148"** (satu section "Informasi Penugasan" dengan 3 sub-heading: Informasi Umum, Penugasan Muat, Penugasan Bongkar) — BUKAN varian "147" (2 section terpisah). Mengkonfirmasi keputusan D-13 di `analysis.md` yang memilih 148 sebagai acuan primer.
13. **Section "Jadwal Kapal" pada Detail & Edit Penugasan FCL adalah accordion TERPISAH dari "Informasi Penugasan"** (bukan sub-bagian), sesuai REQ-045.
14. **Riwayat Penugasan (panel inline, bukan modal popup)** — dikonfirmasi lagi sesuai `module-map.md`. Untuk penugasan dengan Muat+Bongkar terpisah, panel menampilkan **2 sub-grup label "Penugasan Awal" dan "Penugasan Bongkar"** (bukan tab yang bisa diklik — keduanya statis/plain div, ditampilkan sekaligus), masing-masing dengan Tanggal Perubahan/Armada/Sopir sendiri.
15. **Riwayat Perubahan (halaman terpisah) kolom filter "Tanggal Perubahan" memakai `id` auto-generated pola `dp-_r_0_`** — mengikuti pola id tidak stabil (`:r0:`-style React), TIDAK dipakai sebagai selector utama.
16. **REQ-065b terkonfirmasi live**: order dengan Mode Penugasan = "Tugaskan ke Pengurus" (satu-satunya mode yang tersedia karena temuan #5), pada form Penugasan Sopir Bongkar kedua radio "Pilih Dari Master"/"Isi Data Manual" (Armada Bongkar & Sopir Bongkar) sama-sama `disabled:false`.
17. **Field "Tanggal Permintaan Bongkar" pada Penugasan Sopir Bongkar punya validasi eksplisit "Tidak boleh sebelum ETA"** (ditampilkan sebagai helper text, bukan cuma required) — detail baru dibanding D-09 di `analysis.md` yang hanya mencatat field ini sebagai required tambahan di luar REQ-064.

## Tabel Selector

| SCR | Elemen | Selector terbaik | Sumber | Catatan |
|---|---|---|---|---|
| SCR-00 | Menu sidebar Penugasan Tracking | `getByRole('link', { name: 'Penugasan Tracking' })` | role+name | Route `/penugasan-tracking`. |
| SCR-01 | Judul halaman | `getByRole('heading', { name: 'Penugasan Tracking', level: 2 })` | role+name | — |
| SCR-01 | Tombol Tambah Penugasan | `getByRole('button', { name: 'Tambah Penugasan' })` | role+name | Navigasi `/penugasan-tracking/tambah`. |
| SCR-01 | Tombol toggle Filter | `getByRole('button', { name: 'Filter' })` | role+name | Perilaku toggle tidak terverifikasi jelas sesi ini (panel selalu terlihat expanded), lihat Temuan #3. |
| SCR-01 | Dropdown jumlah data (page size) | `locator('select').first()` scoped ke toolbar (opsi 10/20/50/100) | TIDAK STABIL | Native select tanpa label eksplisit; ada teks "Tampilkan ... data" di sekitarnya. |
| SCR-01 | Filter ID Order | `getByPlaceholder('Masukkan ID Order')` | placeholder | Label "ID Order", tanpa tanda wajib. |
| SCR-01 | Filter Jenis Order **[REVISI 2026-12-03: label default kini "Semua …", id stabil `#assignment-filter-*`; lihat Harvest 2026-12-03]** | `getByRole('button', { name: 'Pilih Jenis Order' })` | role+name | Dropdown custom (bukan native select); belum diverifikasi isi opsi (FTL/FCL/LTL/LCL diasumsikan). |
| SCR-01 | Filter Kota Asal **[REVISI 2026-12-03: label default kini "Semua …", id stabil `#assignment-filter-*`; lihat Harvest 2026-12-03]** | `getByRole('button', { name: 'Pilih Rute' })` scoped ke blok "Kota Asal" | role+name (tidak unik, ada 2× "Pilih Rute") | Wajib scope via label induk "Kota Asal" vs "Kota Tujuan". |
| SCR-01 | Filter Kota Tujuan **[REVISI 2026-12-03: label default kini "Semua …", id stabil `#assignment-filter-*`; lihat Harvest 2026-12-03]** | `getByRole('button', { name: 'Pilih Rute' })` scoped ke blok "Kota Tujuan" | role+name (tidak unik) | idem. |
| SCR-01 | Filter No. Polisi / Kontainer | `getByPlaceholder('Masukkan No. Polisi/No. Kontainer')` | placeholder | Label "No. Polisi / Kontainer". |
| SCR-01 | Filter Sopir / Petugas | `getByPlaceholder('Masukkan Nama Sopir/Petugas')` | placeholder | Label "Sopir / Petugas". |
| SCR-01 | Filter Status **[REVISI 2026-12-03: label default kini "Semua …", id stabil `#assignment-filter-*`; lihat Harvest 2026-12-03]** | `getByRole('button', { name: 'Pilih Status' })` | role+name | Dropdown custom. |
| SCR-01 | Filter Tahapan Tracking **[REVISI 2026-12-03: label default kini "Semua …", id stabil `#assignment-filter-*`; lihat Harvest 2026-12-03]** | `getByRole('button', { name: 'Pilih Tahapan' })` | role+name | Dropdown custom — mendukung REQ-015 (field ini historisnya absen di semua mockup, tapi ADA live). |
| SCR-01 | Filter Nama Vendor **[REVISI 2026-12-03: label default kini "Semua …", id stabil `#assignment-filter-*`; lihat Harvest 2026-12-03]** | `getByRole('button', { name: 'Semua Vendor' })` | role+name | Default value = "Semua Vendor" (bukan placeholder generik "Pilih Vendor"). |
| SCR-01 | Tombol Reset | `getByRole('button', { name: 'Reset' })` scoped ke panel filter | role+name | — |
| SCR-01 | Tombol Terapkan | `getByRole('button', { name: 'Terapkan' })` scoped ke panel filter | role+name | Terkonfirmasi berfungsi — filter ID Order menyaring tabel ke 1 baris tepat. |
| SCR-01 | Tabel | `getByRole('table')` | role | 5 kolom (lihat Temuan #4). |
| SCR-01 | Header kolom ID Order/Vendor | `getByRole('columnheader', { name: 'ID Order Vendor' })` | role+name | Gabungan 2 baris teks jadi 1 accessible name. |
| SCR-01 | Header kolom Rute | `getByRole('columnheader', { name: 'Rute' })` | role+name | — |
| SCR-01 | Header kolom Nopol/Kontainer+Sopir | `getByRole('columnheader', { name: 'No. Polisi/No. Kontainer Sopir' })` | role+name | — |
| SCR-01 | Header kolom Status | `getByRole('columnheader', { name: 'Status' })` | role+name | — |
| SCR-01 | Badge jenis order (per baris) | `row.getByText('FCL', { exact: true })` dst (FTL/FCL/LTL/LCL) | text, scoped per row | — |
| SCR-01 | Badge metode pengiriman (FCL/LCL, per baris) | `row.getByText('CY to Door', { exact: true })` dst | text, scoped per row | Hanya tampil utk FCL/LCL. |
| SCR-01 | Chip Multipickup/Multidrop (per baris, kolom Rute) | `row.getByRole('button', { name: 'Multipickup' })` / `'Multidrop'` | role+name, scoped per row | Sama pola dgn modul Order. |
| SCR-01 | Tombol Aksi (per baris) | `row.getByRole('button', { name: 'Aksi' })` | role+name (via `title="Aksi"`, TIDAK unik — scope wajib per row) | Icon-only (`lucide-ellipsis`), tanpa `aria-label`; accessible name berasal dari atribut `title`. |
| SCR-01 | Info pagination | `getByText(/Menampilkan \d+–\d+ data dari \d+ data/)` | text | Live: "Menampilkan 1–20 data dari 142 data" (142 total order — jauh lebih banyak dari 65 baris di catatan 2026-09-06). |
| SCR-01 | Kontrol pagination | `getByRole('button', { name: 'Halaman pertama' })` / `'Sebelumnya'` / `'Berikutnya'` / `'Halaman terakhir'` / angka halaman | role+name | — |
| SCR-02 | Item menu Aksi — Detail | `menu.getByRole('button', { name: 'Detail', exact: true })` | role+name, scoped ke container `div.fixed.z-9999` (bukan `role=menu`) | Selalu ada di semua sample. |
| SCR-02 | Item menu Aksi — Edit | `menu.getByRole('button', { name: 'Edit', exact: true })` | role+name (scoped) | Muncul kondisional (lihat Temuan #1): hilang bila Selesai atau user bukan pengelola (lihat Pembaruan 2026-12-16). |
| SCR-02 | Item menu Aksi — Isi Data Tracking | `menu.getByRole('button', { name: 'Isi Data Tracking' })` | role+name (scoped) | Navigasi ke `/penugasan-tracking/{uuid}/isi-tracking`. |
| SCR-02 | Item menu Aksi — Penugasan Sopir Bongkar | `menu.getByRole('button', { name: 'Penugasan Sopir Bongkar' })` | role+name (scoped) | Hanya utk metode Door to Door/CY to Door (REQ-064); absen utk CY to CY (REQ-067). Navigasi ke `/penugasan-tracking/{uuid}/tugaskan-bongkar`. |
| SCR-02 | Item menu Aksi — Riwayat Perubahan | `menu.getByRole('button', { name: 'Riwayat Perubahan' })` | role+name (scoped) | Navigasi ke `/penugasan-tracking/{uuid}/riwayat`. |
| SCR-02 | Container dropdown menu Aksi | `document.querySelector('div.fixed.z-9999')` (CSS, bukan role) | TIDAK STABIL (class Tailwind utility, bukan `role="menu"`) | Tidak punya `role`/`aria` sama sekali; harus di-scope via class CSS atau posisi DOM. Rekomendasi developer: tambah `role="menu"` + `data-testid`. |
| SCR-03 | Judul halaman | `getByRole('heading', { name: 'Tambah Penugasan', level: 1 })` | role+name | — |
| SCR-03 | Search order | `getByPlaceholder('Cari order...')` | placeholder | Huruf kecil "order...", sesuai gotcha `shared/decisions.md` 2026-08-29. |
| SCR-03 | Opsi order (list) | `getByRole('button', { name: /ORD\d+/ })` | role+name (teks dinamis panjang) | Format: `<ID Order> • <Vendor> <JENIS> <Rute> • <armada/kontainer info>`. |
| SCR-03 | Ringkasan order (read-only, setelah pilih) | `getByText('Kota Asal').locator('..')` dst, atau by label persis (`Kota Asal`, `Kota Tujuan`, `Pelabuhan Asal`, `Pelabuhan Tujuan`, `Jenis Kontainer`, `Jumlah Kontainer`, `Metode Pengiriman`, `Tanggal Permintaan Muat`) | text | Field FCL; FTL hanya `Kota Asal`/`Kota Tujuan`/`Jenis Armada`/`Jumlah Armada` (REQ-027/069). |
| SCR-03 | Card kontainer/armada — No. Kontainer | `getByLabel('No. Kontainer')` / `getByPlaceholder('Masukkan No. Kontainer')` | label/placeholder (tidak unik jika >1 card, scope per card) | FCL/LCL only. |
| SCR-03 | Card kontainer/armada — No. Segel | `getByLabel('No. Segel')` / `getByPlaceholder('Masukkan No. Segel')` | label/placeholder (tidak unik) | FCL/LCL only. |
| SCR-03 | Radio metode Armada Muat/Sopir Muat | `getByRole('radio', { name: 'Pilih Dari Master' })` / `'Isi Data Manual'` | role+name (tidak unik, banyak instance per halaman) | Wajib scope per card/section. |
| SCR-03 | Dropdown master No. Polisi/Jenis Armada | `getByRole('button', { name: 'Pilih No. Polisi/Jenis Armada' })` | role+name (tidak unik) | Custom combobox, scope per card. |
| SCR-03 | Dropdown master Sopir/No. WhatsApp | `getByRole('button', { name: 'Pilih Sopir/No. WhatsApp' })` | role+name (tidak unik) | idem. |
| SCR-03 | Field manual No. Polisi (FTL/LTL) | `getByLabel('No. Polisi')` / `getByPlaceholder('Masukkan No. Polisi')` | label/placeholder | Muncul saat metode "Isi Data Manual". |
| SCR-03 | Field manual Nama Sopir | `getByLabel('Nama Sopir')` / `getByPlaceholder('Masukkan Nama Sopir')` | label/placeholder | — |
| SCR-03 | Field manual No. WhatsApp (opsional) | `getByLabel('No. WhatsApp (opsional)')` / `getByPlaceholder('Contoh: 621234567898')` | label/placeholder | Placeholder BUKAN "Masukkan No. WhatsApp" (koreksi vs beberapa dokumen lama), sesuai `shared/decisions.md` 2026-08-29. |
| SCR-03 | **[DIREVISI 2026-12-03: kini 2 opsi "Tugaskan ke Sopir" + "Tugaskan ke Pengurus"]** Mode Penugasan (card button) | `getByRole('button', { name: /Tugaskan ke Pengurus/ })` | role+name (teks gabung dgn deskripsi) | **HANYA 1 opsi live** (lihat Temuan #5) — `getByRole('radio', {name:'Tugaskan ke Sopir'})` TIDAK akan ditemukan sampai bug FND-OMS000-RUN-05 diperbaiki. |
| SCR-03 | Jenis Jadwal Kapal | `getByRole('button', { name: /^Direct/ })` / `/^Connecting/` | role+name (teks gabung dgn deskripsi) | Card button, FCL/LCL only. |
| SCR-03 | Pelayaran | `getByRole('button', { name: 'Pilih Pelayaran' })` | role+name | — |
| SCR-03 | Nama Kapal | `getByLabel('Nama Kapal')` / `getByPlaceholder('Masukkan Nama Kapal')` | label/placeholder | — |
| SCR-03 | Voyage | `getByLabel('Voyage')` / `getByPlaceholder('Masukkan Voyage')` | label/placeholder | — |
| SCR-03 | Closing Time | `getByRole('button', { name: 'dd/mm/yyyy hh:mm' })` scoped label "Closing Time" | role (value=placeholder saat kosong, tidak unik) | Datetime picker custom. |
| SCR-03 | Berangkat (ETD) / Tiba (ETA) | `getByRole('button', { name: 'dd/mm/yyyy' })` scoped label masing-masing | role (tidak unik, 2 instance identik) | Date-only picker. |
| SCR-03 | Footer — Batal | `getByRole('button', { name: 'Batal' })` scoped footer | role+name | Memicu **native `confirm()` dialog** (Temuan #6) — pakai `browser_handle_dialog`/`page.on('dialog')`. |
| SCR-03 | Footer — Simpan | `getByRole('button', { name: 'Simpan' })` scoped footer | role+name | Aksi tulis — JANGAN diklik saat harvest/test read-only. |
| SCR-04 | Judul halaman | `getByRole('heading', { name: 'Detail Penugasan', level: 1 })` | role+name | — |
| SCR-04 | Tombol Kembali | `getByRole('button', { name: 'Kembali' })` | role+name | Navigasi ke `/penugasan-tracking`. |
| SCR-04 | Accordion Detail Data Order | `getByRole('button').filter({ has: page.getByRole('heading', { name: 'Detail Data Order' }) })` atau `getByRole('heading', {name:'Detail Data Order'}).locator('..')` | role (heading di dalam button, bukan button dgn accessible name langsung) | Klik toggle expand/collapse; expanded default. |
| SCR-04 | Field Detail Data Order (FTL) | `getByText('ID Order').locator('..')` dst: `ID Order`, `Jenis Order`, `Kota Asal`, `Kota Tujuan`, `Tanggal Permintaan Muat`, `Jenis Armada`, `Kapasitas Armada` | text | 7 field FTL. |
| SCR-04 | Field Detail Data Order (FCL, tambahan) | idem + `Pelabuhan Asal`, `Pelabuhan Tujuan`, `Jenis Kontainer`, `Kapasitas Kontainer`, `Metode Pengiriman` | text | 10 field FCL (REQ-069 terpenuhi). |
| SCR-04 | Accordion Informasi Penugasan | `getByRole('heading', { name: 'Informasi Penugasan', level: 3 })` (parent adalah button toggle) | role | — |
| SCR-04 | Sub-heading Informasi Umum/Penugasan Muat/Penugasan Bongkar (FCL) | `getByRole('heading', { name: 'Informasi Umum', level: 4 })` dst | role+name | Layout varian "148" (Temuan #12). |
| SCR-04 | Riwayat Penugasan — trigger | `getByRole('button', { name: 'Lihat Detail' })` scoped ke Informasi Umum/Informasi Penugasan | role+name (tidak unik jika >1 instance) | Membuka panel inline (Temuan #14), bukan modal popup. |
| SCR-04 | Accordion Jadwal Kapal (FCL) | `getByRole('heading', { name: 'Jadwal Kapal', level: 3 })` | role | Section terpisah, field: Pelayaran, Nama Kapal, Voyage, Closing Time, Berangkat (ETD), Tiba (ETA). |
| SCR-04 | Accordion History Tracking | `getByRole('heading', { name: 'History Tracking', level: 3 })` | role | — |
| SCR-04 | Tab Per Lokasi / Per Tahapan | `getByRole('button', { name: 'Per Lokasi' })` (FTL/LTL) | role+name | Untuk FCL, cek label tab aktual (belum terverifikasi ulang di sesi ini — `module-map.md` sebut "Per Tahapan" utk FCL, tapi live FCL sesi ini menampilkan grup Muat/Bongkar langsung tanpa tab terlihat berlabel beda; perlu cek ulang). |
| SCR-04 | Tab Timeline | `getByRole('button', { name: 'Timeline' })` | role+name | — |
| SCR-04 | Grup lokasi/tahap History Tracking | `getByText(/\(\d+\/\d+ alamat selesai\)/)` scoped per grup | text | FTL/LTL: grup per kota. FCL/LCL: grup "Muat" (3 tahap kapal) + grup "Bongkar" (per kota). |
| SCR-05 | Panel Riwayat Penugasan — judul | `getByText('Riwayat Penugasan')` (heading dalam panel) | text | Inline, bukan `role=dialog`. |
| SCR-05 | Panel — sub-grup label | `getByText('Penugasan Awal')` / `'Penugasan Bongkar'` | text (plain div, BUKAN tab/button interaktif) | Ditampilkan sekaligus, bukan toggle. |
| SCR-05 | Panel — field Tanggal Perubahan/Armada/Sopir | `getByText('Tanggal Perubahan').locator('..')` dst | text | — |
| SCR-05 | Panel — Tutup | `getByRole('button', { name: 'Tutup' })` | role+name | — |
| SCR-06 | Judul halaman (tab title) | `Riwayat Perubahan Penugasan \| Prahu Hub - OMS` | — | — |
| SCR-06 | Link Kembali (breadcrumb) | `getByRole('link', { name: '← Kembali' })` | role+name | Teks termasuk simbol panah. |
| SCR-06 | Filter Tanggal Perubahan | `getByPlaceholder('dd/mm/yyyy')` | placeholder | `id` auto-generated (`dp-_r_0_`-pola) — JANGAN dipakai sbg selector (Temuan #15). |
| SCR-06 | Filter Diubah Oleh | `getByPlaceholder('Nama atau email user')` | placeholder | — |
| SCR-06 | Tombol Reset/Terapkan | `getByRole('button', { name: 'Reset' })` / `'Terapkan'` | role+name | — |
| SCR-06 | Header kolom | `getByText('No', { exact: true })`, `'Tanggal Perubahan'`, `'Diubah Oleh'`, `'Total Perubahan'` | text | Bukan `<table>` — div-based grid, tanpa `role=columnheader`. |
| SCR-06 | Empty state | `getByText('Belum ada riwayat perubahan untuk penugasan ini.')` | text | Tampil untuk semua order yang belum pernah melalui Edit-Simpan sukses (masih terblokir FND-OMS017-16 per `shared/decisions.md`). |
| SCR-07 | Judul halaman | `getByRole('heading', { name: 'Edit Penugasan', level: 1 })` | role+name | Tidak redirect untuk status Belum Berangkat (beda dari status non-editable, lihat `module-map.md` Temuan lama #FND-11). |
| SCR-07 | Section Info Order (read-only) | `getByRole('heading', { name: 'Info Order', level: 3 })` | role | Field: ID Order, Vendor, Kota Asal, Kota Tujuan, Pelabuhan Asal, Pelabuhan Tujuan, Jenis Kontainer, Jumlah Kontainer, Metode Pengiriman, Tanggal Permintaan Muat (FCL — 10 field, sesuai REQ-075). |
| SCR-07 | Card Kontainer N — No. Kontainer/No. Segel | `getByLabel('No. Kontainer')` / `getByLabel('No. Segel')` (scope per card) | label (tidak unik) | Editable sampai penugasan Selesai (REQ-078 DIGANTI 2026-12-16; bukan hanya Belum Berangkat). |
| SCR-07 | Card — Armada Muat/Sopir Muat | **ABSEN untuk Metode Pengiriman CY to Door** pada sample ini | — | Sesuai REQ-044 (CY-Door/CY-CY sembunyikan Nopol/Armada) — dikonfirmasi live: 0 field Armada Muat/Sopir Muat dirender di Edit utk order CY to Door. |
| SCR-07 | Mode Penugasan (read-only card) | `getByText('Tugaskan ke Pengurus')` scoped ke card kontainer | text (bukan interaktif di Edit) | — |
| SCR-07 | Jenis Jadwal Kapal + Detail Kapal Utama | sama seperti SCR-03, sudah terisi (`value` non-empty) | role+name | FCL: teks read-only (REQ-091); LCL: editable sampai Selesai (REQ-079 DIGANTI 2026-12-16). |
| SCR-07 | Footer — Batal | `getByRole('button', { name: 'Batal' })` scoped footer | role+name | **TANPA dialog konfirmasi** jika tidak ada perubahan (Temuan #7) — beda dari Tambah Penugasan. |
| SCR-07 | Footer — Simpan | `getByRole('button', { name: 'Simpan' })` scoped footer | role+name | Aksi tulis, riskan FND-OMS017-16 (404) per `shared/decisions.md` — JANGAN diklik saat harvest. |
| SCR-08 | Judul halaman | `getByRole('heading', { name: 'Isi Data Tracking', level: 1 })` | role+name | Route `/penugasan-tracking/{uuid}/isi-tracking`. Bonus screen (di luar 5 layar wajib task, dipetakan krn baru bisa diakses read-only). |
| SCR-08 | Ringkasan order (read-only) | `getByText(/^ORD\d+/)`, teks rute, `Tanggal permintaan muat: ...` | text | — |
| SCR-08 | Section tahap "Muat" (aktif) | `getByRole('heading', { name: 'Muat', level: 3 })` + badge "Saat ini" | role+name/text | — |
| SCR-08 | Tanggal Muat | `getByRole('button', { name: 'DD/MM/YYYY HH:mm' })` scoped label "Tanggal Muat" | role (placeholder value) | Datetime picker. |
| SCR-08 | No. Kontainer/No. Segel (editable saat Selesai Muat) | `getByLabel('No. Kontainer')` / `getByLabel('No. Segel')` scoped section Muat | label | Sesuai REQ-063. |
| SCR-08 | Foto dropzone | `getByText('Klik atau seret foto ke sini')` | text | Teks batas: "Maks. 6 foto baru, 10MB per foto" — **beda dari REQ-057 (4 MB)**, lihat Temuan #10. |
| SCR-08 | Keterangan | `getByPlaceholder('Keterangan opsional...')` | placeholder | Textarea, opsional. |
| SCR-08 | Tombol Simpan (per tahap) | `getByRole('button', { name: 'Simpan' })` scoped section aktif | role+name | Aksi tulis — JANGAN diklik saat harvest. |
| SCR-08 | Section tahap terkunci (Kapal Berlayar/Kapal Sandar) | `getByRole('heading', { name: 'Kapal Berlayar', level: 3 })` + `getByText('Belum giliran')` | role+name/text | Terkunci sampai tahap sebelumnya selesai. |
| SCR-08 | Shortcut Penugasan Sopir Bongkar | `getByRole('button', { name: 'Penugasan Sopir Bongkar' })` | role+name | Navigasi ke `/penugasan-tracking/{uuid}/tugaskan-bongkar`. |
| SCR-08 | Grup kota Bongkar (collapsed) | `getByRole('heading', { name: '<Nama Kota>', level: 3 })` + `getByText(/\(\d+ alamat\)/)` | role+name/text | — |
| SCR-09 | Judul halaman | `getByRole('heading', { name: 'Penugasan Sopir Bongkar', level: 1 })` | role+name | Route `/penugasan-tracking/{uuid}/tugaskan-bongkar`. Bonus screen. |
| SCR-09 | Ringkasan order | `getByText('ID Order').locator('..')` dst: ID Order, Jenis Pengiriman, Pelabuhan Asal, Pelabuhan Tujuan, Jenis Kontainer, Metode Pengiriman, Tiba (ETA) | text | — |
| SCR-09 | No. Kontainer/No. Segel/Mode Penugasan (read-only) | `getByText('No. Kontainer').locator('..')` dst | text | Mode Penugasan read-only, mengikuti REQ-065a. |
| SCR-09 | Tanggal Permintaan Bongkar | `getByRole('button', { name: /\d{2}\/\d{2}\/\d{4}/ })` scoped label "Tanggal Permintaan Bongkar" | role (value dinamis) | Helper text validasi: "Tidak boleh sebelum ETA (...)" — detail baru (Temuan #17). |
| SCR-09 | Radio Armada Bongkar / Sopir Bongkar | `getByRole('radio', { name: 'Pilih Dari Master' })` / `'Isi Data Manual'` scoped per section | role+name (tidak unik) | Kedua opsi `disabled:false` saat Mode Penugasan = Tugaskan ke Pengurus (REQ-065b, Temuan #16). |
| SCR-09 | No. Polisi (manual) | `getByLabel('No. Polisi')` / `getByPlaceholder('Masukkan No. Polisi')` scoped section Armada Bongkar | label/placeholder | — |
| SCR-09 | Nama Sopir (manual) | `getByLabel('Sopir')` atau `getByPlaceholder('Masukkan Nama Sopir')` scoped section Sopir Bongkar | label/placeholder | — |
| SCR-09 | No. WhatsApp (opsional) | `getByPlaceholder('Contoh: 621234567898')` scoped section Sopir Bongkar | placeholder | — |
| SCR-09 | Footer — Batal | `getByRole('button', { name: 'Batal' })` scoped footer | role+name | **BUG-CANDIDATE**: saat diakses dari Isi Data Tracking, Batal menavigasi ke `/penugasan-tracking` (Daftar), BUKAN kembali ke Isi Data Tracking — pelanggaran REQ-066 (Temuan #8). |
| SCR-09 | Footer — Simpan | `getByRole('button', { name: 'Simpan' })` scoped footer | role+name | Aksi tulis — JANGAN diklik saat harvest. |

## Rekomendasi data-testid untuk developer

- `penugasan-row-action-menu` — root dropdown menu Aksi per baris (`div.fixed.z-9999` saat ini, tanpa `role="menu"` maupun `aria-label`); tambahkan `role="menu"` agar accessible dan mudah di-scope.
- `penugasan-row-action-trigger` — tombol `...` pemicu menu Aksi; saat ini hanya punya `title="Aksi"` (tidak ada `aria-label`/testid), dan TIDAK unik per baris (perlu scoping manual via row).
- `penugasan-filter-page-size` — native `<select>` jumlah data tanpa `<label>` terhubung.
- `penugasan-filter-tanggal-perubahan` (halaman Riwayat Perubahan) — input date filter memakai `id` auto-generated pola React (`dp-_r_0_`), butuh testid stabil.
- `penugasan-mode-penugasan-card` — card button "Tugaskan ke Pengurus"/"Tugaskan ke Sopir" (Tambah/Edit Penugasan); saat ini plain `<button>` tanpa `role="radio"` maupun testid, dan opsi kedua ("Tugaskan ke Sopir") hilang total dari DOM (bug FND-OMS000-RUN-05) sehingga tidak bisa diuji sampai diperbaiki.
- `penugasan-jadwal-kapal-jenis-card` — card button Direct/Connecting, sama pola dengan modul Order (tanpa `role=radio`).
- `penugasan-riwayat-panel` — root panel inline Riwayat Penugasan (Detail Penugasan); saat ini tanpa `role`/testid, sub-grup "Penugasan Awal"/"Penugasan Bongkar" juga plain `<div>`.
- `penugasan-tracking-stage-section` — section tahap (Muat/Kapal Berlayar/Kapal Sandar/Bongkar) pada Isi Data Tracking; testid per tahap akan membantu automation menunggu state "Saat ini" vs "Belum giliran" tanpa parsing teks.
- `penugasan-sopir-bongkar-batal` *(bukan testid baru, tapi catatan behavior)* — perlu diperbaiki agar navigasi Batal mengikuti REQ-066 (kembali ke Isi Data Tracking bila diakses dari sana), saat ini selalu ke Daftar Penugasan Tracking.

## Ringkasan Harvest 2026-09-20

- Layar/komponen berhasil dipetakan live: **Daftar Penugasan Tracking + Panel Filter (SCR-01), Menu Aksi per baris dengan 4 kombinasi jenis/status berbeda (SCR-02), Tambah Penugasan FTL 2-armada + FCL 1-kontainer (SCR-03), Detail Penugasan FTL + FCL (SCR-04), Riwayat Penugasan panel inline (SCR-05), Riwayat Perubahan (SCR-06), Edit Penugasan FCL (SCR-07), Isi Data Tracking (SCR-08, bonus), Penugasan Sopir Bongkar (SCR-09, bonus)** — total **9 layar/komponen**, 0 di-SKIP dari daftar wajib task.
- Jumlah baris pada Tabel Selector: **~95 baris**.
- Selector stabil (role+name, placeholder, label, text-partial terverifikasi): **~78**.
- Selector TIDAK STABIL/perlu scoping manual (page-size native select, tombol Aksi icon-only via `title`, dropdown menu Aksi tanpa `role=menu`, datepicker id auto-generated, Mode Penugasan/Jadwal Kapal card tanpa role radio): **~10**.
- **17 temuan struktural signifikan** dicatat, termasuk 1 reproduce langsung bug lama (FND-OMS000-RUN-05, Mode Penugasan "Tugaskan ke Sopir" hilang total) dan **1 bug-candidate BARU** (navigasi Batal Penugasan Sopir Bongkar melanggar REQ-066 saat diakses dari Isi Data Tracking).
- **Perbedaan signifikan vs `module-map.md` (2026-09-06)**: menu Aksi baris dulu tercatat KONSISTEN 2 item (Detail + Riwayat Perubahan) untuk SEMUA baris yang diuji; live hari ini menunjukkan menu Aksi sudah berkembang jadi 2–5 item tergantung data order (Edit, Isi Data Tracking, Penugasan Sopir Bongkar kini benar-benar bisa diakses via menu, bukan cuma lewat URL langsung seperti dicatat sebelumnya) — modul ini sudah mengalami perubahan besar sejak eksplorasi terakhir.

---

# Harvest 2026-12-03

- **Metode**: Playwright lokal headless (`artifacts/explore-scripts/harvest-order-penugasan-20261203*.js`), Admin Utama, STRICT read-only: tidak Simpan/Simpan Semua, tidak klik Edit/Bagikan Tracking/Riwayat Perubahan dari kebab. Dari kebab hanya `Detail`. JSON: `artifacts/explore-out/harvest-20261203/` (`harvest.json`, `-b.json`, `-c.json`).
- **Cakupan**: `/penugasan-tracking` list + Filter, `/penugasan-tracking/tambah` (Pilih Order + form FTL/FCL/LTL/LCL, order existing: FTL `ORD6184675091`, FCL `ORD5669723163`, LTL `ORD5669723326`, LCL `ORD5669723433`), `/penugasan-tracking/{uuid}` Detail (Per Lokasi/Timeline, dialog Detail tahapan, panel Riwayat Penugasan).
- **Temuan kunci vs map 2026-09-20**:
  1. **Id stabil ADA** pada Filter: `#assignment-filter-<field>` (lihat tabel) — jauh lebih baik dari `getByRole(name)` lama.
  2. **Label default dropdown filter berubah** dari "Pilih Status/Pilih Rute/Pilih Tahapan/Pilih Jenis Order" menjadi **"Semua Status / Semua Rute / Semua Tahapan / Semua Jenis Order / Semua Vendor"**. Locator lama `getByRole('button',{name:'Pilih Status'})` GAGAL (terbukti timeout).
  3. **Label tombol Filter berubah saat filter aktif**: `Filter 1 1 filter aktif`; pakai `{ name: /^Filter/ }`. Setelah Reset kembali `Filter`.
  4. **Mode Penugasan kini 2 opsi** — kartu `Tugaskan ke Sopir` ("Penugasan ini akan tampil di aplikasi Driver Hub...") dan `Tugaskan ke Pengurus` ("...hanya dapat dikelola melalui web..."). Koreksi Temuan #5 lama (hanya 1 opsi; bug FND-OMS000-RUN-05 tampaknya sudah tidak reproduce — entitlement TMS aktif). Opsi pada FTL/LTL/LCL; tidak ada pada FCL.
  5. **FCL tombol "Simpan Semua"** (disabled sampai valid), jenis lain "Simpan". FCL tidak punya seksi armada/kontainer, hanya Jadwal Kapal.
  6. **Detail**: "Per Lokasi"/"Timeline" adalah `button` biasa (BUKAN `role=tab`; tanpa aria-selected); tab aktif dibedakan class `bg-brand-500 text-white`. Tombol "Detail"/"Edit" per tahapan di tab Per Lokasi membuka dialog `Detail <Tahapan>` TANPA `role=dialog` (0 `[role=dialog]`), tombol `Tutup`; efek Escape TIDAK diverifikasi (gunakan `Tutup`).
  7. **[KOREKSI 2026-12-03 putaran 4: Batal memakai dialog native `confirm` "Perubahan akan hilang. Yakin ingin membatalkan?" yang SELALU muncul; Playwright auto-dismiss sehingga tampak tanpa dialog. Pakai `page.on('dialog', d => d.accept())`. Teks di bawah keliru.]** Batal pada form Tambah (hanya order dipilih) di headless TIDAK memunculkan konfirmasi "Ya/Tidak" dan tidak berpindah route (tetap `/penugasan-tracking/tambah`, tombol Batal/Simpan masih ada). Berbeda dari module-map (dialog "Perubahan akan hilang"); dialog mungkin hanya muncul setelah field diubah — belum terverifikasi, perlu cek manual.
  8. Kebab list: `button[title="Aksi"]`, 3 item: Detail, Bagikan Tracking, Riwayat Perubahan (tanpa role=menu). Baris tabel punya spacer `td[colspan=5]` seperti `/order` (pakai `tbody tr:has(button)`).

## Tabel Selector — Harvest 2026-12-03

| SCR | Elemen | Selector terbaik | Sumber | Catatan |
|---|---|---|---|---|
| SCR-01 | Heading | `getByRole('heading', { name: 'Penugasan Tracking', level: 2 })` | role+name | |
| SCR-01 | Tambah Penugasan | `getByRole('button', { name: 'Tambah Penugasan' })` | role+name | `/penugasan-tracking/tambah`. |
| SCR-01 | Filter (toggle) | `getByRole('button', { name: /^Filter/ })` | role+name (regex) | Label dinamis saat aktif. |
| SCR-01 | Page size | `locator('select').first()` | TIDAK STABIL | opsi 10/20/50/100. |
| SCR-01 | Filter ID Order | `#assignment-filter-orderId` | id stabil | placeholder `Masukkan ID Order`. |
| SCR-01 | Filter Jenis Order | `#assignment-filter-jenisShipment` | id stabil | Dropdown custom; default `Semua Jenis Order`; opsi: FTL - Full Truck Load, FCL - Full Container Load, LTL - Less Than Truckload, LCL - Less Than Container Load. |
| SCR-01 | Filter Vendor | `#assignment-filter-vendorId` | id stabil | Default `Semua Vendor`, 36 vendor (termasuk entri uji seperti "asdfa", "leeper"). |
| SCR-01 | Filter Nomor DO | `getByPlaceholder('Masukkan nomor DO')` / `input[name="Nomor DO"]` | placeholder | Tanpa id. |
| SCR-01 | Filter Kota Asal | `#assignment-filter-kotaAsalId` | id stabil | Default `Semua Rute` (bukan `Pilih Rute`). |
| SCR-01 | Filter Kota Tujuan | `#assignment-filter-kotaTujuanId` | id stabil | idem. |
| SCR-01 | Filter No. Polisi/Kontainer | `#assignment-filter-nopol` | id stabil | placeholder `Masukkan No. Polisi/No. Kontainer`. |
| SCR-01 | Filter Sopir/Petugas | `#assignment-filter-sopir` | id stabil | placeholder `Masukkan Nama Sopir/Petugas`. |
| SCR-01 | Filter Tanggal Permintaan Muat | `getByRole('button', { name: 'Pilih Tanggal' })` | role+name | Hanya 1 tombol; tanpa id (datepicker). |
| SCR-01 | Filter Tahapan Tracking | `#assignment-filter-tahapan` | id stabil | Default `Semua Tahapan`; opsi: Berangkat Muat, Selesai Muat, Berangkat Bongkar, Selesai Bongkar. |
| SCR-01 | Filter Status | `#assignment-filter-status` | id stabil | Default `Semua Status`; opsi: Belum Berangkat, Dalam Perjalanan, Selesai. Menerapkan "Selesai" lalu Terapkan berhasil (label Filter jadi "1 filter aktif"). |
| SCR-01 | Reset / Terapkan | `getByRole('button', { name: 'Reset', exact: true })` / `'Terapkan'` | role+name | |
| SCR-01 | Header tabel | `getByRole('columnheader', { name: 'ID Order Vendor' })`, `'Rute'`, `'No. Polisi/No. Kontainer Sopir'`, `'Status'` | role+name | 4 kolom bernama + 1 kolom aksi. |
| SCR-01 | Baris data | `locator('tbody tr:has(button)')` | TIDAK STABIL | Spacer row; 10/halaman. |
| SCR-01 | Tombol Aksi | `row.getByTitle('Aksi')` | title | Tanpa aria-label. |
| SCR-01 | Item menu Aksi | `getByRole('button', { name: 'Detail', exact: true })`, `'Bagikan Tracking'`, `'Riwayat Perubahan'` | role+name | Hanya Detail yang diklik saat harvest. |
| SCR-01 | Pagination | `getByTitle('Halaman pertama' / 'Sebelumnya' / 'Berikutnya' / 'Halaman terakhir')` | title | 18 halaman (349 data). |
| SCR-03 | Heading | `getByRole('heading', { name: 'Tambah Penugasan', level: 2 })`, h3 `Pilih Order *` | role+name | |
| SCR-03 | Kembali | `getByRole('link', { name: 'Kembali' })` | role+name | |
| SCR-03 | Cari order | `getByPlaceholder('Cari order...')` | placeholder | Klik membuka daftar kartu order (27 order belum ditugaskan). |
| SCR-03 | Kartu order | `getByText('ORD...', { exact: true })` atau `getByRole('button', { name: /^ORD6184675091/ })` | role+name (regex) | Tombol berisi `ORDxxxx • Vendor <Jenis> Kota A → Kota B • <armada/metode>`. |
| SCR-03 | Heading seksi | FTL/LTL: `h3 Armada 1`; LCL: `h3 Kontainer 1`; FCL: tanpa | role | |
| SCR-03 | Armada (FTL/LTL) radio | `locator('input[name="armadaMode_0"]')` (2: Pilih Dari Master, Isi Data Manual) | name | Radio native; tanpa id. Label via `getByLabel('Pilih Dari Master')` tidak unik (ada 2 grup). |
| SCR-03 | No. Polisi/Jenis Armada | `getByRole('button', { name: 'Pilih No. Polisi/Jenis Armada' })` | role+name | aria-haspopup=listbox. Pilihan kosong untuk vendor tanpa master. |
| SCR-03 | Sopir radio (FTL/LTL) | `locator('input[name="sopirMode_0"]')` | name | |
| SCR-03 | Sopir | `getByRole('button', { name: 'Pilih Sopir/No. WhatsApp' })` | role+name | |
| SCR-03 | Mode Penugasan | `getByRole('button', { name: /^Tugaskan ke Sopir/ })` / `getByRole('button', { name: /^Tugaskan ke Pengurus/ })` | role+name (regex) | **2 opsi sekarang**; card button tanpa role=radio. Opsi tidak diklik. |
| SCR-03 | LCL No. Kontainer / No. Segel | `getByPlaceholder('Masukkan No. Kontainer')` / `getByPlaceholder('Masukkan No. Segel')` | placeholder | |
| SCR-03 | LCL Armada/Sopir Muat | radios `input[name="armadaMuatMode_0"]` / `input[name="sopirMuatMode_0"]` + dropdown `Pilih No. Polisi/Jenis Armada` / `Pilih Sopir/No. WhatsApp` | name / role+name | Label "Armada Muat *", "Sopir Muat *". |
| SCR-03 | Jenis Jadwal Kapal (FCL, LCL) | `getByRole('button', { name: /^Direct/ })` / `/^Connecting/` | role+name (regex) | Card button. |
| SCR-03 | Pelayaran | `getByRole('button', { name: 'Pilih Pelayaran' })` | role+name | aria-haspopup=listbox. |
| SCR-03 | Nama Kapal / Voyage | `getByPlaceholder('Masukkan Nama Kapal')` / `getByPlaceholder('Masukkan Voyage')` | placeholder | |
| SCR-03 | Closing Time / ETD / ETA | `getByText('dd/mm/yyyy hh:mm')`, `getByText('dd/mm/yyyy').nth(0|1)` | TIDAK STABIL | Datepicker custom berupa `DIV` (bukan input); 1 datetime + 2 date. |
| SCR-03 | Batal | `getByRole('button', { name: 'Batal', exact: true })` | role+name | Lihat Temuan #7: tanpa dialog saat form baru dipilih order. |
| SCR-03 | Simpan (FTL/LTL/LCL) | `getByRole('button', { name: 'Simpan', exact: true })` | role+name | **Tidak diklik.** |
| SCR-03 | Simpan Semua (FCL) | `getByRole('button', { name: 'Simpan Semua' })` | role+name | Disabled awal. **Tidak diklik.** |
| SCR-04 | Heading Detail | `getByRole('heading', { name: 'Detail Penugasan', level: 2 })`; h3: `Detail Data Order`, `Informasi Penugasan`, `History Tracking` | role+name | URL `/penugasan-tracking/{uuid}`. Bagian h3 collapsible (`button` bernama sama). |
| SCR-04 | Lihat Tracking | `getByRole('link', { name: 'Lihat Tracking' })` | role+name | `a[href="/tracking-location?orderCode=ORD...&nopol=..."]`. |
| SCR-04 | Kembali | `getByRole('link', { name: 'Kembali' })` | role+name | `/penugasan-tracking`. |
| SCR-04 | Tab Per Lokasi | `getByRole('button', { name: 'Per Lokasi', exact: true })` | role+name | BUKAN role=tab; aktif = class `bg-brand-500`. |
| SCR-04 | Tab Timeline | `getByRole('button', { name: 'Timeline', exact: true })` | role+name | Menampilkan daftar kronologis tahapan (tanpa tombol Detail/Edit). |
| SCR-04 | Riwayat Penugasan | `getByRole('button', { name: 'Lihat Detail' })` | role+name | Toggle panel inline "Riwayat Penugasan" (Penugasan Awal: Tanggal Perubahan, Armada, Sopir). Tanpa role. |
| SCR-04 | Detail tahapan | `getByRole('button', { name: 'Detail', exact: true })` (per tahapan) | role+name (tidak unik) | Membuka dialog "Detail Selesai Muat" (No. Polisi, Nama Sopir, Nama Drop Point, Alamat, PIC, Sub User, GPS, Waktu, Diinput Dari, Keterangan, Foto) + `Tutup`. Tanpa role=dialog. |
| SCR-04 | Edit tahapan | `getByRole('button', { name: 'Edit', exact: true })` (per tahapan) | role+name (tidak unik) | **Tidak diklik** (buka form edit; SKIPPED). |
| SCR-04 | Foto | `getByRole('button', { name: 'Perbesar foto 1' })` | role+name (aria-label) | |
| SCR-04 | Tutup dialog | `getByRole('button', { name: 'Tutup', exact: true })` | role+name | |

## Layar SKIPPED — Harvest 2026-12-03

| Layar | Alasan |
|---|---|
| Opsi/isi Mode Penugasan setelah dipilih, field kondisional setelah memilih Armada/Sopir | Butuh klik opsi yang mengubah state form; dibatasi (hanya buka dropdown) — kartu tidak diklik. |
| Konfirmasi Batal Tambah (Tidak/Ya) | Tidak muncul pada form pristine (Temuan #7); tidak diubah-isi demi read-only. |
| Edit Penugasan, Bagikan Tracking, Riwayat Perubahan (kebab), Edit tahapan | Dilarang klik item Aksi / aksi tulis. |
| Isi Data Tracking / Penugasan Sopir Bongkar | Butuh aksi tulis (disimpan/Selanjutnya). Map 2026-09-20 tetap berlaku. |
| Simpan / Simpan Semua | Aksi tulis. |

## Rekomendasi data-testid untuk developer — tambahan 2026-12-03

- `assignment-filter-nomorDo` dan `assignment-filter-tanggal` — sibling filter lain punya id `assignment-filter-*`, dua ini belum.
- `assignment-row-action` — `button[title="Aksi"]`; `assignment-row-spacer` (spacer tr `td[colspan=5]`).
- `assignment-view-toggle-per-lokasi|timeline` — saat ini `button` biasa tanpa `role=tab`/`aria-selected`.
- `assignment-stage-detail-dialog` — dialog Detail tahapan tanpa `role=dialog`.
- `assignment-add-order-card-<ORD>`; `assignment-mode-sopir|pengurus` — card button tanpa role=radio.
- `assignment-schedule-closing|etd|eta` — datepicker berupa `DIV` tanpa label/id.
- `assignment-add-radio-armada|sopir-<n>` — radio native hanya punya `name` indeks (`armadaMode_0`).

## Ringkasan Harvest 2026-12-03 (Penugasan Tracking)

- Layar dipetakan: **4** (list + Filter + kebab, Tambah Penugasan x4 jenis, Detail Per Lokasi, Detail Timeline + dialog Detail tahapan + Riwayat Penugasan). SKIPPED: **5** kelompok.
- Baris tabel baru: **~58**. Stabil (id `#assignment-filter-*`, role+name, placeholder, name radio, title): **~49**. TIDAK STABIL: **~9** (page size, baris spacer, datepicker custom x2, radio Pilih Dari Master berganda, tombol Detail/Edit tidak unik, tanggal filter).
- Dropdown custom: Filter 7 (`jenisShipment`, `vendorId`, `kotaAsalId`, `kotaTujuanId`, `tahapan`, `status` + `Pilih Tanggal` non-dropdown), Tambah FTL/LTL 2, LCL 3, FCL 1.
- Perubahan terbesar: id stabil Filter, label "Semua ...", Mode Penugasan kini 2 opsi (bug lama tidak reproduce), tab Per Lokasi/Timeline adalah button biasa, Batal form pristine tanpa dialog, FCL "Simpan Semua".
