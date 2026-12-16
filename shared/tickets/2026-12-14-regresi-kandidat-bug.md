# Tiket Developer — Kandidat Bug Hasil Regresi Semua Modul (verifikasi ulang live 2026-12-14)

- **Environment**: staging `https://oms-staging.prahu-hub.com` (API `apioms-staging.prahu-hub.com`).
- **Akun**: Admin Utama (akun #1 `config/env.md`); Vendor (akun #2) hanya untuk EDPEN-03 dan FND-07.
- **Tenant**: `/api/system/status` → `products: ["OMS"]` + 8 add-on (tidak diubah selama verifikasi).
- **Sumber**: regresi 1361 skenario non-stress (2026-12-11 s.d. 2026-12-14), lalu tiap butir diverifikasi ulang secara detail. Laporan rinci dan bukti:
  - `results/_verifikasi-ulang-form-order__20261214.md` (bukti: `artifacts/screenshots/20261214-verifikasi/`, `artifacts/explore-out/verif-20261214/`)
  - `results/_verifikasi-ulang-penugasan-oms000__20261214.md` (bukti: `artifacts/verif-20261214/`)
  - `results/_verifikasi-ulang-edit-penugasan-detail__20261214.md` (bukti: `artifacts/verif-20261214-b/`)
- **Data uji**: prefix `AUTOTEST-20261212-` / `AUTOTEST-20261214-`. Order uji yang dibuat dan sudah dibatalkan: ORD7212130361, ORD7212204365, ORD7212204557, ORD7212255374, ORD7212255567, ORD7212480231, ORD7212548463.

## Status terbaru (2026-12-16)
- **Sudah dikirim ke developer (oleh PO)**: semua tiket yang tidak tercantum di bawah (REG-01, 02, 07, 08, 10).
- **Gugur**: REG-03, 04, 05, 09, 11, 13, 14.
- **Catatan Low / dibiarkan**: REG-12, REG-16.
- **Ditahan menunggu ID order PO**: REG-15.
- **Belum dikirim**: REG-06.

## Daftar tiket

| ID | Judul | Severity | Tipe |
|---|---|---|---|
| REG-01 | Klik Simpan final dua kali membuat order ganda (FTL, FCL, LTL) | Major | Bug |
| REG-02 | Menghapus alamat Muat selain yang terakhir membuang/menggeser barang alamat lain tanpa peringatan (FTL/FCL) | Major | Bug (kehilangan data) |
| REG-03 | Filter Tahapan Tracking hanya mencocokkan tahap terkini (REQ-015) | Major | Bug |
| REG-04 | (GUGUR) Edit Penugasan: tidak ada pembatasan field per status, UI maupun server (EDPEN-01) | Major | Bug / menunggu matriks PO |
| REG-05 | Edit Penugasan LCL: Jadwal Kapal bisa diedit (EDPEN-02) | Major | Bug |
| REG-06 | "Terapkan ke Order" tidak menyalin Jumlah/Jenis unit dari drawer (FND-OMS012-R1) | Medium | Bug |
| REG-07 | Input PPN/PPh tidak divalidasi di UI | Medium | Gap validasi |
| REG-08 | Penugasan FCL: dua Kapal Connecting dengan pelabuhan sama menghasilkan 500 + stack trace mentah | Medium | Bug / information disclosure |
| REG-09 | Penugasan kelola vendor: banner "read-only" tidak ditegakkan (EDPEN-03) | Medium | Bug |
| REG-10 | `PUT /api/penugasan/{id}` menerima `jenisKontainerId` padahal read-only di UI (EDPEN-04) | Medium | Celah UI vs API |
| REG-11 | Nomor DO duplikat dalam satu unit tidak dibuang/ditolak | Minor–Medium | Gap validasi |
| REG-12 | Teks modal "Tidak Bisa Edit" menyesatkan (EDPEN-05) | Low | UX / copy |
| REG-13 | GET `/api/pelabuhans` dan `/api/pelayarans` tidak mengecek entitlement (FND-07, turun dari critical) | Low | Hardening |
| REG-14 | Daftar Order: `status` bukan enum menghasilkan 500 dengan pesan Prisma + path server | Minor | Error handling / information disclosure |
| REG-15 | Batch Order: "Tgl Permintaan Muat" diparse sebagai UTC sehingga jam tampil +7 jam (FTL/FCL/LTL/LCL) | Major | Bug |
| REG-16 | Isi Data Tracking: dropzone foto menerima GIF/0-byte/gambar korup, baru ditolak server saat Simpan | Low | UX |

Tidak dijadikan tiket: tanggal muat masa lalu diterima (keputusan PO: boleh), panjang WA PIC tanpa validasi (dibiarkan dulu), Nomor DO sama di unit berbeda (keputusan PO: boleh). FND-05 menunggu konfirmasi PO (sesuai REQ-094; lihat catatan di bawah).

---

## REG-01 — Klik Simpan final dua kali membuat order ganda
- **Severity**: Major
- **Langkah**: 1) Buat order FTL (atau FCL/LTL) yang valid sampai Step 4 (Review). 2) Klik **Simpan**, lalu klik lagi dalam 100–300 ms (sebelum modal sukses tampil). 3) Buka Daftar Order.
- **Expected**: hanya 1 order terbentuk; tombol Simpan nonaktif/loading selama request berjalan.
- **Actual**: 2× `POST /api/order` → 201, dua order identik; tombol Simpan tidak disabled saat klik kedua; modal sukses hanya menyebut order terakhir. FTL: ORD7212204365 + ORD7212204557. FCL: ORD7212255374 + ORD7212255567. LTL (EDG-047): ORD7167239210 + ORD7167239469.
- **Catatan**: `dblclick()` murni (jeda 0 ms) di FTL hanya membuat 1 order; syaratnya ada jeda klik, wajar untuk klik ganda manusia. Respons POST ±250–400 ms, itulah jendela rentannya.
- **Usulan**: tombol Simpan (dan Simpan ke Draf) disabled sejak klik pertama sampai respons; idempotency key di server atau cek duplikat payload+user dalam beberapa detik.

## REG-02 — Menghapus alamat Muat selain yang terakhir membuang/menggeser barang alamat lain
- **Severity**: Major (kehilangan data diam-diam)
- **Langkah**: 1) FTL Tronton ×1 dengan 3 Lokasi Muat. 2) Step 2: Muat 1 = IK-FOD-001 (100), Muat 2 = IK-FOD-003 (30), Muat 3 = IK-FOD-002 (50). 3) Sebelumnya (Step 1), hapus alamat Muat 2. 4) Selanjutnya.
- **Expected**: tersisa Muat 1 (FOD-001) dan Muat 3 (FOD-002, kini bernomor 2); barang Muat 2 (FOD-003) terhapus, idealnya dengan konfirmasi.
- **Actual**: FOD-002 (milik alamat yang masih ada) hilang, FOD-003 (milik alamat yang dihapus) tertinggal di bawah alamat bekas Muat 3. Hapus Muat 1 menggeser FOD-001 ke alamat bekas Muat 2. Menghapus Muat terakhir benar. Tanpa dialog/toast. Berlaku FTL dan FCL (kasus awal: oms014 EDG-020).
- **Akar**: section barang dipetakan per indeks, bukan per id alamat.
- **Usulan**: key section dengan id alamat; hapus alamat hanya menghapus section alamat itu, dengan konfirmasi bila ada barang.

## REG-03 — Filter Tahapan Tracking hanya mencocokkan tahap terkini
> **STATUS 2026-12-15: GUGUR (bukan bug).** Kolom Status menampilkan tahap terkini di bawah badge, dan filter Tahapan memakai nilai itu (konfirmasi PO). REQ-015 yang menyebut "pernah mencapai tahap" sudah usang. Tidak dikirim ke developer.

- **Severity**: Major
- **Langkah**: Penugasan Tracking → Filter → Tahapan Tracking = Selesai Muat, ID Order = ORD6973131656 → Terapkan.
- **Expected** (REQ-015): unit yang pernah Selesai Muat tampil, yaitu AT 1232 BB (Selesai, tahap terkini Selesai Bongkar) dan AT 1222 BD; L8001BB (belum ada tracking) tidak tampil.
- **Actual**: hanya AT 1222 BD. AT 1232 BB tidak tampil walau timeline-nya memuat Selesai Muat. Pola sama: ORD6963466166 dan ORD6963209868 memberi 0 baris. Dropdown juga hanya berisi Selesai Muat dan Selesai Bongkar (Berangkat Muat/Bongkar tidak ada).
- **Bukti**: `artifacts/verif-20261214/filter-tahap-out.json`, `filter-SM-ORD6973131656.png`.

## REG-04 — Edit Penugasan: tidak ada pembatasan field per status (EDPEN-01)
> **STATUS 2026-12-16: GUGUR sebagai bug.** PO menetapkan perilaku sekarang sebagai aturan yang benar: hanya status Selesai dan kepemilikan (pengelola) yang mengunci Edit; sebelum Selesai semua field bebas diubah. REQ-076..078 diganti. Verifikasi 12-14 yang menyimpulkan "tidak ada pembatasan di semua status" keliru karena membuka /edit lewat URL langsung. Detail: `2026-12-16-draf-matriks-edit-penugasan.md`. Tidak dikirim ke developer.

- **Severity**: Major — **menunggu matriks field per status dari PO**. Edit terbuka di semua status adalah keputusan PO, tetapi PO menyebut tiap status punya pembatasan field; verifikasi 61 halaman Edit (345 kontrol, interaksi nyata, 10 Simpan sungguhan) tidak menemukan pembatasan apa pun selain status Selesai.
- **Langkah**: penugasan FTL Dalam Perjalanan tahap Selesai Muat (mis. ORD6973131656 AT 1222 BD) → `/penugasan-tracking/{id}/edit` → ubah No. Polisi, Jenis Armada, Sopir/WA → Simpan. FCL Dalam Perjalanan (ORD6963658607 ATCU1211201): ubah No. Kontainer/Segel dan nopol muat.
- **Expected**: field terkunci sesuai REQ-076 (nopol/armada/sopir FTL/LTL setelah Selesai Muat), REQ-077 (nopol FCL/LCL), REQ-078 (No. Kontainer/Segel hanya sampai Belum Berangkat); server menolak.
- **Actual**: 0 field terkunci (disabled/readonly/aria/pointer-events/gembok/tooltip semua nol); semua input bisa diketik, Master/Manual bisa diganti; Simpan → `PUT /api/penugasan/{id}` 200 dan data berubah (10/10 kasus), tanpa validasi per field. Hanya status Selesai yang diblok (modal "Tidak Bisa Edit", server 409).
- **Yang perlu diputuskan PO**: matriks Edit Penugasan (field × status). Matriks 2026-11-26 hanya mengatur Edit Order.

## REG-05 — Edit Penugasan LCL: Jadwal Kapal bisa diedit (EDPEN-02)
> **STATUS 2026-12-16: GUGUR sebagai bug.** Jadwal Kapal LCL bisa diedit sebelum Selesai adalah aturan yang benar menurut PO (REQ-079 diganti). Catatan terbuka: perubahan ETD/ETA mengubah Waktu Perjalanan tanpa jejak di Riwayat Perubahan. Tidak dikirim ke developer.

- **Severity**: Major
- **Langkah**: buka Edit penugasan LCL berstatus Dalam Perjalanan/Selesai Muat → bagian Jadwal Kapal.
- **Expected** (REQ-079/REQ-091): Jadwal Kapal read-only, seperti FCL.
- **Actual**: Direct/Connecting, Tambah Kapal Connecting, Pelayaran, Nama Kapal, Voyage, dan tanggal bisa diubah. Di FCL bagian ini hanya teks.
- **Belum diuji**: efek server saat Simpan LCL (tidak ada penugasan LCL milik kita). Bukti: `artifacts/verif-20261214-b/lcl-jadwal-out.json`, `probe/jadwal-*.png`.

## REG-06 — "Terapkan ke Order" tidak menyalin Jumlah/Jenis unit dari drawer (FND-OMS012-R1)
- **Severity**: Medium
- **Langkah**: 1) FTL: Tronton, Jumlah Armada 2; Step 2 Armada 1 IK-FOD-001 jumlah 500. 2) Hitung Ulang Armada → drawer, stepper Jumlah = 2 (atau ganti Fuso dan 3). 3) Terapkan ke Order. 4) Amati Data Unit/Step 2, lalu Sebelumnya dan Selanjutnya. FCL: 20 ft ×2, stepper di drawer, Terapkan.
- **Expected**: Data Unit, Jumlah di Step 1, dan jumlah blok Step 2 sama dengan nilai drawer, tampil langsung.
- **Actual**: Data Unit menjadi jumlah minimum yang dipakai alokasi (Tronton 2 → 1, Fuso 3 → 1, Kontainer 3 → 1, Tronton 3 pada muatan berat → 2); Step 2 sempat menampilkan 2 blok sementara Data Unit 1 (baru konsisten setelah pindah step); tanpa toast. Berlaku FTL dan FCL.
- **Usulan**: Terapkan menyalin Jenis + Jumlah persis dari drawer secara atomik, atau bila minimum memang disengaja, batasi stepper dan beri toast "Jumlah armada disesuaikan menjadi N".

## REG-07 — Input PPN/PPh tidak divalidasi di UI
- **Severity**: Medium
- **Langkah**: Buat order FTL/FCL/LTL sampai Step 3, isi Vendor, tanggal, Harga DPP 12.000.000. Isi PPN = 150 dan PPh = 101 (atau PPh `1.25`) → Selanjutnya → Simpan di Step 4.
- **Expected**: field menolak/menandai nilai di luar 0–100 dengan pesan inline; Selanjutnya tertahan; total tidak negatif.
- **Actual**: UI menerima PPN 150/101 dan PPh 101/125 sampai Step 4; total bisa negatif (Rp −2.880.000 di FTL, Rp −1.200.000 di FCL). Server memvalidasi 0..100 → `POST /api/order` 400, tetapi UI hanya menampilkan toast generik "Data tidak valid" tanpa penanda field. Tambahan: tanda minus dibuang diam-diam ("-5" → 5), titik dibaca pemisah ribuan ("1.5" → 15, "2.555" → 2555%).
- **Catatan**: "Total Rp 0" pada PPh 101% yang dicatat di regresi awal adalah hasil aritmetika (12.000.000 + 120.000 − 12.120.000), bukan dipaksa 0. Default PPN 1% (spec 1,1%) masih menunggu keputusan PO, di luar tiket ini.

## REG-08 — Dua Kapal Connecting dengan pelabuhan sama → 500 + stack trace mentah
- **Severity**: Medium (error handling + information disclosure)
- **Langkah**: `/penugasan-tracking/tambah` → order FCL (mis. ORD7212255374) → Jadwal Kapal = Connecting → isi data kapal utama → Data Kapal Connecting baris 1 Pelabuhan Tanjung Priok, klik Tambah Kapal Connecting, baris 2 Pelabuhan Tanjung Priok (sama) → isi Kontainer → Simpan → konfirmasi.
- **Expected**: validasi inline "Pelabuhan Connecting tidak boleh sama"; bila lolos ke server, 400/409 dengan pesan ramah, tanpa stack.
- **Actual**: `POST /api/penugasan` 500. Toast dan body memuat teks Prisma mentah (`tx.orderKapalConnecting.create()`), path server `/var/www/apioms/staging/releases/20261211-035946/src/services/penugasan.service.ts:622:37`, unique constraint (`orderId`, `pelabuhanConnectingId`), dan stack trace. Data tidak tersimpan (rollback). Pelabuhan berbeda → 201.
- **Catatan**: terjadi di Tambah Penugasan FCL, bukan di Buat Order.

## REG-09 — Penugasan kelola vendor: banner "read-only" tidak ditegakkan (EDPEN-03)
> **STATUS 2026-12-15: GUGUR.** Via menu Aksi item Edit hilang untuk penugasan kelola vendor dan server menolak 403 `OPERATIONAL_CONTROL_LOCKED`; temuan awal adalah artefak membuka /edit lewat URL langsung.

- **Severity**: Medium
- **Actual**: penugasan yang dikelola vendor menampilkan banner "mode read-only", tetapi semua field dan tombol Simpan tetap aktif untuk Admin; dropdown armada berisi 48 armada vendor IK.
- **Belum diuji**: efek server (data pihak lain). Bukti: `artifacts/verif-20261214-b/probe-vendor/00..04_*`.

## REG-10 — API menerima `jenisKontainerId` padahal read-only di UI (EDPEN-04)
- **Severity**: Medium
- **Langkah**: `PUT /api/penugasan/{id}` dengan `jenisKontainerId` bertipe lain pada penugasan FCL Belum Berangkat (ORD7167708786).
- **Expected**: field diabaikan atau ditolak (Jenis Kontainer adalah Info Order read-only, REQ-075).
- **Actual**: 200, jenis kontainer penugasan berubah (40 ft → 20 ft), sehingga tidak sinkron dengan order. Server sudah mengabaikan field order-level lain (`status`, `vendorId`, `jumlahArmada`, `tanggalMuat`, `serviceType`, voyage, `modePenugasan`). Bukti: `artifacts/verif-20261214/api-matrix-out.json` (FBL-1).

## REG-11 — Nomor DO duplikat dalam satu unit tidak dibuang/ditolak
> **STATUS 2026-12-15: GUGUR (bukan bug).** Duplikat dalam satu unit tidak berdampak di public tracking (dilebur di tracking, popup, dan Bagikan Tracking; pencarian tidak membedakan huruf besar-kecil). Sisa kosmetik: Detail Order admin menampilkan duplikat mentah.

- **Severity**: Minor–Medium
- **Keputusan PO**: DO yang sama di unit berbeda **boleh**; tiket hanya untuk duplikat di dalam satu unit.
- **Langkah**: Step 2, kolom Nomor DO ketik `DO-1, DO-1, do-1, DO-2`, blur, lanjut sampai Simpan, buka Detail Order. Berlaku FTL, FCL, LTL.
- **Expected**: chip unik (DO-1, DO-2); duplikat dibuang atau ditolak dengan pesan.
- **Actual**: 4 chip tampil dan tersimpan; API `nomorDo` = "DO-1, DO-1, do-1, DO-2". Perlu diputuskan juga apakah `DO-1` dan `do-1` dianggap sama (case-insensitive).

## REG-12 — Teks modal "Tidak Bisa Edit" menyesatkan (EDPEN-05)
> **STATUS 2026-12-15: turun ke catatan Low.** Modal hanya muncul bila /edit dibuka lewat URL langsung (Edit hilang dari menu pada status Selesai), jadi pengguna biasa tidak melihatnya. Teks tetap keliru.

- **Severity**: Low (UX/copy)
- **Actual**: modal untuk status Selesai berbunyi "Tidak bisa melakukan edit karena sudah dalam proses pengiriman", padahal yang diblok status Selesai dan penugasan Dalam Perjalanan justru bisa diedit. Tombol Batal/Simpan tetap dirender di belakang backdrop.

## REG-13 — GET `/api/pelabuhans` dan `/api/pelayarans` tidak mengecek entitlement (FND-07)
> **STATUS 2026-12-15: GUGUR.** Tidak muncul di prod (kebutuhan dev/test), konfirmasi PO.

- **Severity**: Low (turun dari critical)
- **Actual**: token Vendor → 200 untuk kedua endpoint daftar (data sama dengan Admin); endpoint detail per id dan endpoint tulis ditolak (401/404). Pada tenant dengan add-on dicabut (bukti 2026-09-07) tetap 200.
- **Catatan**: Vendor memang butuh daftar ini untuk Tambah Penugasan FCL, jadi perbaikan berupa guard entitlement (FCL/LCL), bukan blok role.

## REG-14 — Daftar Order: `status` bukan enum menghasilkan 500 dengan pesan Prisma
> **STATUS 2026-12-15: GUGUR.** Tidak muncul di prod (kebutuhan dev/test), konfirmasi PO.

- **Severity**: Minor (error handling + information disclosure; tema sama dengan REG-08)
- **Langkah**: `GET /api/order?status=TERKIRIM` (enum yang benar `SELESAI`) dengan token Admin.
- **Expected**: 400 dengan pesan ramah ("status tidak valid"), atau parameter diabaikan.
- **Actual**: 500 dengan pesan Prisma dan path server. UI tidak bisa memicunya (dropdown hanya memuat enum valid), jadi hanya terjangkau lewat API.
- **Bukti**: `results/_verifikasi-ulang-filter-pelabuhan-ppn__20261214.md` (bagian A.5).

## REG-15 — Batch Order: jam muat bergeser +7 jam
> **STATUS 2026-12-15: ditahan.** PO akan memberi ID order untuk verifikasi ulang.

- **Severity**: Major (jam dan tanggal order hasil import salah; 23:30 menjadi hari berikutnya)
- **Langkah**: 1) `/order/batch`, pilih FTL (atau FCL/LTL/LCL). 2) Unggah xlsx dengan `Tgl Permintaan Muat` = `30/12/2026 08:00` (dan `30/12/2026 23:30`). 3) Lanjutkan sampai tersimpan. 4) Buka Detail Order hasil import. 5) Bandingkan dengan order Buat Order biasa dengan jam sama.
- **Expected**: Detail/Edit menampilkan 30/12/2026 08:00 (dan 23:30); API menyimpan `2026-12-30T01:00:00.000Z` (dan `...T16:30Z`), sama seperti wizard.
- **Actual**: `POST /api/order/batch/parse` membaca jam sebagai UTC dan mengembalikan `tanggalMuat:"2026-12-30T08:00:00.000Z"`; order tersimpan dengan nilai itu; Detail, Edit Order, dan Isi Data Tracking menampilkan 15:00 (23:30 menjadi 31/12/2026 06:30; jam kosong menjadi 07:00). Semua jenis terkena. Wizard Buat Order dan Edit Order tanpa perubahan tidak menggeser nilai.
- **Bukti**: ORD7231865447/508/547/574 (FTL), ORD7232090658 (LTL), ORD7232117669 (LCL), ORD7232234454 (FCL), pembanding wizard ORD7231976641; `artifacts/verif-20261214-c/`. Detail di `results/_verifikasi-ulang-batch-waktu-foto__20261214.md`.
- **Pertanyaan terpisah (bukan tiket)**: kolom `Waktu Perjalanan (Jam)*` di berkas import diabaikan; Waktu Perjalanan diambil dari master rute.

## REG-16 — Dropzone foto tracking tidak menolak dini file tidak valid
> **STATUS 2026-12-15: dibiarkan (backlog UX).** Server sudah menolak; tidak ada data rusak tersimpan.

- **Severity**: Low (UX; server sudah menolak)
- **Langkah**: Isi Data Tracking (Selesai Muat) → unggah `foto.gif`, lalu 0-byte `kosong.jpg` atau `program.exe.jpg` → Simpan.
- **Expected**: dropzone membatasi `accept` ke JPG/PNG, menampilkan alert saat file ditolak, tanpa thumbnail rusak.
- **Actual**: thumbnail tampil (rusak untuk 0-byte/exe.jpg); Simpan → 400 dan toast "Hanya Boleh Menggunakan Ekstensi jpg, jpeg, png" / "File tidak valid atau rusak". Data tidak tersimpan.

---

## Menunggu keputusan PO (bukan tiket bug)
- **FND-05** (Mode Penugasan hilang di tenant OMS-only): perilaku sekarang cocok dengan REQ-094 (revisi 2026-11-27). Usul ditutup bila PO mengonfirmasi bahwa di OMS-only penugasan hanya ke Pengurus; REQ-021/024 di dokumen oms000 perlu disesuaikan. Belum diuji: apakah server menolak `usePengurus:false` di OMS-only.
- Matriks Edit Penugasan per status (REG-04).
- Batas ukuran foto tracking: spec REQ-057 menyebut 4 MB, tenant `maxFotoSizeMb=10` (`GET /api/setting/site`), UI dan server konsisten pada 10 MB. Ubah spec atau turunkan setting?
- Hal lain dari regresi (Lihat Nomor DO / tracking publik berbasis Nomor DO + link bertoken, default PPN 1%, "Riwayat Pembatalan", jam Batch Order +7 jam, Multipoint Bongkar sebelum Muat terakhir, chip dashboard H-1) belum diverifikasi ulang di putaran ini.
