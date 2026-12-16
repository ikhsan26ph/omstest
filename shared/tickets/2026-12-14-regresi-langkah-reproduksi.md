# Langkah Reproduksi Detail — Kandidat Tiket REG-01..REG-16 (2026-12-14)

Pendamping `2026-12-14-regresi-kandidat-bug.md`. Setiap bagian berisi prasyarat, langkah klik demi klik, hasil yang diharapkan, hasil aktual, dan cara memastikannya (UI/API).

## Prasyarat umum
- **Environment**: `https://oms-staging.prahu-hub.com`, API `https://apioms-staging.prahu-hub.com`.
- **Login**: Admin Utama (akun #1 di `config/env.md`). Vendor (akun #2) hanya untuk REG-09 dan REG-13.
- **Tenant**: OMS-only + 8 add-on (cek `GET /api/system/status`).
- **Data uji**: beri awalan `AUTOTEST-<tanggal>-` pada catatan, PIC, dan nomor DO. Order uji yang tidak perlu dibatalkan lewat Aksi → Batalkan Order. Order berstatus Proses Pengiriman tidak bisa dibatalkan.
- **Cara membaca API**: buka DevTools → Network, filter `Fetch/XHR`, atau pakai token sesi Admin dengan `curl`.
- **Data pembanding yang sudah ada**: ORD7212204365/204557 (REG-01 FTL), ORD7212255374/255567 (REG-01 FCL), ORD7167239210/239469 (REG-01 LTL), ORD7231865447/508/547/574 (REG-15).

---

## REG-01 — Simpan final dua kali → order ganda
**Prasyarat**: tenant dengan add-on FTL aktif; vendor `PT Alexa Powell Trucks` ada.
**Langkah (FTL)**
1. Menu **Order** → **Buat Order** → pilih **FTL**.
2. Step 1: Jenis Armada **Tronton**, Jumlah **1**. Alamat Muat: Pengirim `PT. Borneo Cinta Damai (IK)`, Drop Point `IK - Depo Spil`. Alamat Bongkar: Penerima `PT. Banjar Jaya`, Drop Point `Drop Point Jaya Berjaya`. PIC `AUTOTEST-…-pic`. Klik **Selanjutnya**.
3. Step 2: tambah barang `IK-FOD-002`, Jumlah **5**. Klik **Selanjutnya**.
4. Step 3: Vendor `PT Alexa Powell Trucks`, Harga DPP `12.000.000`, PPN/PPh biarkan default. Klik **Selanjutnya**.
5. Step 4 (Review): klik **Simpan**, lalu klik **Simpan** lagi sekitar 120–200 ms kemudian (sebelum modal "Order Berhasil Dibuat" muncul). Gunakan klik dua kali dengan jeda (mis. `mouse.click` dua kali dengan jeda 150 ms); `dblclick()` tanpa jeda hanya membuat 1 order.
6. Buka **Daftar Order**, cari catatan/PIC yang sama.
**Expected**: 1 order; tombol Simpan nonaktif atau loading selama request.
**Actual**: DevTools menunjukkan 2× `POST /api/order` → 201 (t≈250 ms dan t≈410 ms). Dua order identik berstatus Menunggu Penugasan. Modal hanya menyebut order kedua. Tombol Simpan `disabled=false` saat klik kedua.
**Ulangi untuk**: FCL (20 ft ×1, Tanjung Perak → Tanjung Priok, Door to Door, jeda 120 ms) dan LTL (EDG-047).

## REG-02 — Hapus alamat Muat selain yang terakhir membuang/menggeser barang
**Langkah (FTL Tronton ×1)**
1. **Buat Order** → FTL. Step 1: tambah **3** alamat Muat (Depo Spil, LMG Brengkok, BPN Platinum) dan 1 alamat Bongkar, lengkapi pengirim/penerima/PIC. **Selanjutnya**.
2. Step 2: isi barang per alamat. Muat 1 = `IK-FOD-001` jumlah 100. Muat 2 = `IK-FOD-003` jumlah 30. Muat 3 = `IK-FOD-002` jumlah 50. Catat tampilan.
3. Klik **Sebelumnya** ke Step 1. Klik tombol **Hapus** pada alamat **Muat 2** (tidak ada dialog/toast).
4. Klik **Selanjutnya** ke Step 2 dan baca isi tiap section.
**Expected**: dua section tersisa — Muat 1 berisi FOD-001, Muat 3 (kini nomor 2) berisi FOD-002. Barang FOD-003 terhapus bersama alamatnya, idealnya dengan konfirmasi.
**Actual**: dua section tersisa berisi FOD-001 dan FOD-003. **FOD-002 hilang** dan FOD-003 (milik alamat yang dihapus) tertinggal di bawah alamat bekas Muat 3.
**Variasi**: hapus Muat 1 → FOD-001 pindah ke bekas Muat 2, FOD-002 hilang. Hapus Muat 3 (terakhir) → benar. Berlaku juga di FCL.

## REG-03 — Filter Tahapan Tracking hanya tahap terkini
1. Menu **Penugasan Tracking** → tombol **Filter**.
2. Isi **ID Order** = `ORD6973131656`. Pilih **Tahapan Tracking** = `Selesai Muat`. Klik **Terapkan**.
3. Perhatikan baris hasil. (UI memanggil `GET /api/penugasan-tracking?...&orderId=ORD6973131656&tahapan=SELESAI_MUAT`.)
4. Bandingkan dengan timeline: buka tiap unit → Detail → Timeline (atau `GET /api/penugasan-tracking/{id}/timeline`).
**Expected** (REQ-015): AT 1232 BB (Selesai; timeline memuat Selesai Muat) dan AT 1222 BD tampil. L8001BB (belum ada tracking) tidak tampil.
**Actual**: hanya AT 1222 BD. Order ORD6963466166 dan ORD6963209868 memberi 0 baris, padahal sudah Selesai Muat.
**Catatan**: buka dropdown Tahapan — hanya ada Selesai Muat dan Selesai Bongkar (Berangkat Muat/Bongkar tidak ada).

## REG-04 — Edit Penugasan tanpa pembatasan field per status
**Prasyarat**: butuh penugasan AUTOTEST milik sendiri berstatus Dalam Perjalanan tahap Selesai Muat (FTL dan FCL). Jangan memakai penugasan pihak lain.
**Langkah (UI)**
1. **Penugasan Tracking** → temukan unit FTL berstatus Dalam Perjalanan, tahap Selesai Muat (contoh: ORD6973131656 AT 1222 BD).
2. Menu **Aksi** → **Edit** (`/penugasan-tracking/{id}/edit`).
3. Coba ubah No. Polisi (ketik nilai lain), Jenis Armada, Sopir dan WA, atau ganti radio Master ↔ Manual. Klik **Simpan** → konfirmasi.
4. FCL Dalam Perjalanan (contoh ORD6963658607 ATCU1211201): ubah **No. Kontainer**, **No. Segel**, nopol muat, lalu Simpan.
5. Buka kembali Edit dan catat nilai yang tersimpan; kembalikan nilai asli.
**Expected**: sesuai REQ-076/077/078, nopol/armada/sopir terkunci setelah Selesai Muat; No. Kontainer/Segel terkunci setelah Belum Berangkat. Rincian akhir menunggu matriks PO.
**Actual**: semua field aktif. `PUT /api/penugasan/{id}` → 200 dan data berubah (10/10 kasus). Tidak ada toast penolakan. Hanya penugasan **Selesai** yang diblok.
**Cek API (opsional)**: `PUT /api/penugasan/{id}` body `{"assignments":[{"armadaManualNopol":"X", …}]}`. Untuk penugasan Selesai respons 409.

## REG-05 — Jadwal Kapal LCL bisa diedit
1. Cari penugasan **LCL** berstatus Dalam Perjalanan atau Belum Berangkat (data LCL milik pihak lain boleh dibuka, tetapi **jangan Simpan**).
2. **Aksi** → **Edit**. Scroll ke bagian **Jadwal Kapal**.
3. Coba ganti Direct/Connecting, klik **Tambah Kapal Connecting**, ubah Pelayaran, Nama Kapal, Voyage, dan tanggal.
**Expected** (REQ-079/091): Jadwal Kapal read-only seperti FCL.
**Actual**: semua kontrol aktif dan bisa diubah. Di FCL bagian yang sama berupa teks.
**Efek samping yang terbukti**: mengubah ETD/ETA di penugasan LCL mengubah Waktu Perjalanan order tanpa jejak audit (ETD 22/12 + ETA 26/12 = 8 Hari; ETA 24/12 = 6 Hari; ETA 22/12 = 4 Hari; rumus (ETA−ETD)+4).

## REG-06 — "Terapkan ke Order" tidak menyalin jumlah dari drawer
**Langkah (FTL)**
1. **Buat Order** → FTL, Jenis **Tronton**, Jumlah Armada **2**. Lengkapi alamat dan PIC. Step 2: pada Armada 1 tambah `IK-FOD-001` jumlah **500**.
2. Klik **Hitung Ulang Armada** → drawer terbuka (auto: Tronton, 2).
3. Di drawer, atur stepper Jumlah = **2** (atau ganti Jenis ke **Fuso** dengan Jumlah **3**).
4. Klik **Terapkan ke Order**.
5. Perhatikan **Data Unit** dan jumlah blok Armada di Step 2. Klik **Sebelumnya** (Step 1) lalu **Selanjutnya**.
**Expected**: Data Unit, Jumlah di Step 1, dan jumlah blok Step 2 sama dengan nilai drawer.
**Actual**: Data Unit menjadi jumlah minimum yang terpakai (Tronton 2 → 1, Fuso 3 → 1). Step 2 sempat menampilkan 2 blok sementara Data Unit = 1, baru konsisten setelah pindah step. Tidak ada toast.
**FCL**: kontainer 20 ft ×2, K1 `IK-FOD-001` 100, K2 `IK-FOD-002` 100, drawer stepper + → 3, Terapkan → Data Unit 1 dan 2 blok tetap tampil, K2 kosong.

## REG-07 — PPN/PPh tidak divalidasi di UI
1. **Buat Order** (FTL/FCL/LTL) sampai **Step 3** (Vendor dan Harga). Pilih Vendor, isi tanggal dan **Harga DPP** `12.000.000`.
2. Pada komponen harga (centang aktif), isi **PPN** = `150`. Biarkan PPh default (2).
3. Klik **Selanjutnya** → Step 4. Catat PPN dan Total.
4. Kembali ke Step 3, ulangi dengan: PPN `101`; PPh `101`; PPh `1.25`; PPN `-5`; PPN `1.5`; PPN `2.555`.
5. Pada kombinasi PPN 150/PPh 101 klik **Simpan** di Step 4 dan amati toast serta Network.
**Expected**: field menolak nilai di luar 0–100 dengan pesan inline; Selanjutnya tertahan; total tidak negatif.
**Actual**: Selanjutnya selalu lolos. PPN 150 → PPN Rp 18.000.000; PPh `1.25` → terbaca 125 → Total **Rp −2.880.000**. `-5` menjadi 5, `1.5` menjadi 15, `2.555` menjadi 2555. Simpan → `POST /api/order` 400 (`ppn`/`pph` "expected number to be <=100"); UI hanya menampilkan toast "Data tidak valid" tanpa menandai field.
**Catatan**: default PPN/PPh Step 3 berasal dari `GET /api/order/price-components/last` (nilai order terakhir, termasuk draf dan yang dibatalkan). Saat uji, kembalikan default ke PPN 1/PPh 2 dengan menyimpan order uji berikutnya.

## REG-08 — Dua Kapal Connecting dengan pelabuhan sama → 500
**Prasyarat**: order FCL berstatus Menunggu Penugasan (contoh ORD7212255374, sudah dibatalkan; buat order baru bila perlu).
1. **Penugasan Tracking** → **Tambah Penugasan** (`/penugasan-tracking/tambah`) → pilih order FCL itu.
2. **Jadwal Kapal**: Jenis = **Connecting**. Pelayaran `Kilimanjaro`, Nama Kapal `AUTOTEST-…-KM UTAMA`, Voyage `V1214`, Closing/ETD/ETA terisi.
3. **Data Kapal Connecting** baris 1: Pelabuhan **Tanjung Priok**, Nama Kapal, Voyage, ETD.
4. Klik **Tambah Kapal Connecting**. Baris 2: Pelabuhan **Tanjung Priok** (sama), Nama Kapal, Voyage, ETD.
5. Isi Kontainer 1 (No. Kontainer, No. Segel, armada/sopir manual). Klik **Simpan** → konfirmasi **Simpan**.
**Expected**: validasi inline "Pelabuhan Connecting tidak boleh sama"; atau 400/409 dengan pesan ramah.
**Actual**: `POST /api/penugasan` → **500**. Toast berisi teks Prisma `tx.orderKapalConnecting.create()`, path `/var/www/apioms/staging/releases/…/penugasan.service.ts:622:37`, "Unique constraint failed on the fields: (orderId, pelabuhanConnectingId)", dan stack trace di body. Data tidak tersimpan. Dengan pelabuhan berbeda → 201.

## REG-09 — Banner "read-only" pada penugasan kelola vendor tidak ditegakkan
1. Login Admin. Di **Penugasan Tracking** cari penugasan dengan banner **"Penugasan ini dikelola oleh PT. Intan Emas Permata (IK). Anda hanya dapat melihat data ini (mode read-only)"** (muncul di Aksi → Edit untuk status Belum Berangkat atau Dalam Perjalanan).
2. Perhatikan field dan tombol di bawah banner.
3. Buka dropdown Armada, coba ganti pilihan; ketik nopol/sopir; ganti radio Master/Manual. **Jangan klik Simpan** (data pihak lain).
**Expected**: semua field dan Simpan nonaktif sesuai teks banner.
**Actual**: semua field aktif; dropdown armada berisi 48 armada vendor; Simpan aktif.
**Belum diuji**: respons server. Untuk menutupnya perlu order vendor-managed AUTOTEST.

## REG-10 — API menerima `jenisKontainerId` padahal read-only di UI
1. Siapkan penugasan FCL berstatus Belum Berangkat milik AUTOTEST (contoh ORD7167708786).
2. Di UI **Edit** perhatikan **Jenis Kontainer** (Info Order, read-only, tidak ada kontrol ubah).
3. Ambil token Admin (DevTools → Application/Network → header Authorization). Kirim:
   `PUT /api/penugasan/{assignmentId}` dengan body assignments yang sama seperti payload Simpan UI, tetapi tambahkan `"jenisKontainerId":"<id kontainer 20 ft>"`.
4. Baca `GET /api/penugasan-tracking/{id}` dan bandingkan `jenisKontainer` dengan order.
**Expected**: field diabaikan atau ditolak (400/409).
**Actual**: 200; jenis kontainer penugasan berubah dari 40 ft High Flat Rack ke 20 ft, tidak sinkron dengan order. Kembalikan nilai asli setelah uji.

## REG-11 — Nomor DO duplikat dalam satu unit
1. **Buat Order** (FTL Tronton ×2, atau FCL/LTL) sampai **Step 2**.
2. Pada **Armada 1**, di kolom **Nomor DO** ketik `AUTOTEST-…-DO-1, AUTOTEST-…-DO-1, autotest-…-do-1 ,AUTOTEST-…-DO-2` lalu klik di luar kolom (blur).
3. Ketik `AUTOTEST-…-DO-2` dan tekan Enter.
4. Lanjut sampai **Simpan**. Buka **Detail Order**.
5. Bandingkan dengan `GET /api/order/{id}` → field `nomorDo`.
**Expected**: chip unik (DO-1, DO-2); duplikat dibuang atau ditolak dengan pesan. Aturan dibuat per unit; **DO yang sama di unit berbeda boleh** (keputusan PO).
**Actual**: 5 chip tampil termasuk duplikat dan beda huruf besar/kecil; Detail dan API menyimpan `nomorDo` = "DO-1, DO-1, do-1, DO-2, DO-2". Tidak ada peringatan. Sama di FTL, FCL, LTL.

## REG-12 — Teks modal "Tidak Bisa Edit" menyesatkan
1. **Penugasan Tracking** → pilih penugasan berstatus **Selesai** → **Aksi** → **Edit**.
2. Baca teks modal: "Tidak bisa melakukan edit karena sudah dalam proses pengiriman".
3. Bandingkan dengan penugasan Dalam Perjalanan yang justru bisa diedit.
**Actual**: teks tidak sesuai kondisi; tombol Batal/Simpan masih dirender di belakang backdrop. Klik paksa tidak mengirim request dan server menolak 409.

## REG-13 — Daftar pelabuhan/pelayaran tanpa cek entitlement (FND-07)
1. Login sebagai Vendor (akun #2) dan ambil token sesi.
2. `GET /api/pelabuhans?page=1&limit=5` dan `GET /api/pelayarans?page=1&limit=5` dengan token itu.
3. Coba juga `GET /api/pelabuhans/{id}`, `POST/DELETE /api/pelabuhans`, `POST/PUT /api/pelayarans`, dan tanpa token.
**Actual**: daftar → 200 (data sama dengan Admin); detail dan tulis → 401/404; tanpa token → 401.
**Expected**: 200 hanya bila add-on FCL/LCL aktif; selain itu 403. Vendor memang butuh daftar ini di Tambah Penugasan FCL, jadi perbaikannya guard entitlement, bukan blok role.
**Catatan**: pada tenant dengan add-on dicabut (uji 2026-09-07) tetap 200. Mengubah entitlement membutuhkan PATCH admin dan **wajib dipulihkan**.

## REG-14 — `status` bukan enum menghasilkan 500
1. Dengan token Admin: `GET /api/order?page=1&limit=1&status=TERKIRIM` (enum benar: `SELESAI`).
2. Ulangi dengan `status=XXX_INVALID`; bandingkan dengan `status=DRAFT` (200, 0 data).
**Expected**: 400 dengan pesan ramah, atau parameter diabaikan.
**Actual**: 500, body memuat `Invalid prisma.order.findMany() invocation in /var/www/apioms/staging/releases/…/orderFtl.service.ts:487:18`. UI tidak bisa memicunya.

## REG-15 — Jam Batch Order +7 jam
1. Siapkan Excel dari template **Batch Order FTL** (menu **Order** → **Batch Order**, unduh template). Isi 4 baris valid. Kolom **Tgl Permintaan Muat\*** (teks): `30/12/2026 08:00`, `30/12/2026 00:00`, `30/12/2026 23:30`, `30/12/2026` (tanpa jam). Nama Jenis Armada harus persis (mis. `Tronton`).
2. Di **Batch Order** pilih kartu **FTL** → unggah file → pratinjau tampil → **Lanjutkan**. Catat respons `POST /api/order/batch/parse` dan `POST /api/order/batch/import` (201).
3. Buka **Detail Order** tiap order hasil import, lalu **Edit Order**, lalu **Isi Data Tracking**.
4. Pembanding: **Buat Order** biasa dengan Tanggal Muat `29/12/2026 08:00`.
**Expected**: Detail/Edit menampilkan 30/12/2026 08:00 (dan 23:30). API menyimpan `2026-12-30T01:00:00.000Z` (08:00 WIB). 
**Actual**: `/batch/parse` mengembalikan `"tanggalMuat":"2026-12-30T08:00:00.000Z"` (jam dibaca UTC). Detail menampilkan 15:00; 00:00 → 07:00; 23:30 → **31/12 06:30**; jam kosong → 07:00. Wizard Buat Order benar (`01:00Z`, tampil 08:00). Sama untuk FCL, LTL, LCL dan sel tanggal asli Excel.
**Bukan tiket** (tanya PO): kolom `Waktu Perjalanan (Jam)*` di file diabaikan; nilai diambil dari master rute.

## REG-16 — Dropzone foto tracking menerima file tidak valid
**Prasyarat**: penugasan AUTOTEST dengan event tracking yang bisa diisi (Selesai Muat). Siapkan file uji di `/tmp`: `foto.gif`, `kosong.jpg` (0 byte), `program.exe.jpg` (konten bukan gambar).
1. **Penugasan Tracking** → unit AUTOTEST → **Isi Data Tracking** → tahap **Selesai Muat**.
2. Pada dropzone **Foto \***, unggah `foto.gif`; lalu `kosong.jpg`; lalu `program.exe.jpg`.
3. Klik **Simpan**.
**Expected**: dropzone menolak sejak awal (hanya JPG/PNG), menampilkan alert, tanpa thumbnail rusak.
**Actual**: ketiganya tampil sebagai thumbnail (rusak untuk 0-byte dan exe.jpg). Simpan → 400, toast "Hanya Boleh Menggunakan Ekstensi jpg, jpeg, png" atau "File tidak valid atau rusak". Data tidak tersimpan.
**Batas lain (benar)**: JPG 10,5 MB ditolak ("Ukuran file maksimum 10 MB"), `.txt` ditolak, 7 file ditahan di 6 ("Maksimal 6 foto per request"). Batas 10 MB berasal dari setting tenant `maxFotoSizeMb=10` (`GET /api/setting/site`), sedangkan REQ-057 menyebut 4 MB → keputusan PO.
