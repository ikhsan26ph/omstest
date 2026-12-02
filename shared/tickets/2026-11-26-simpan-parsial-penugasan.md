# Tiket Developer — Improvement "Simpan Parsial Penugasan Tracking" (verifikasi live 2026-11-25 s.d. 2026-11-26)

- **Environment**: staging `https://oms-staging.prahu-hub.com` (API `apioms-staging.prahu-hub.com`), versi aplikasi 1.0.0 (footer sidebar).
- **Akun**: Admin Utama (akun #1 `config/env.md`); Vendor (akun #2) hanya dicek untuk tampilan Mode Penugasan.
- **Tenant**: `/api/system/status` → `products: ["OMS"]` (tanpa TMS). PARSIAL-06 butuh tenant `["TMS","OMS"]`.
- **Halaman**: Penugasan Tracking → Tambah Penugasan (`/penugasan-tracking/tambah`).
- **Data uji**: vendor PT Alexa Powell Trucks, catatan order `AUTOTEST-20261125-partial-save`. Semua order uji sudah ditugaskan penuh (tidak dibatalkan): ORD5588662251, ORD5588778223, ORD5588778689, ORD5588726976, ORD5588779124, ORD5588815444, ORD5678767001, ORD5678767501. Order uji Mode Penugasan (OMS+TMS) yang **belum** ditugaskan penuh: ORD5681809848 (FTL 2, 1 sudah ditugaskan), ORD5681810394 (FCL 2 CY to Door), ORD5681956850 (FCL 2 Door to Door). Skrip: `artifacts/partial-save/` (t1–t19). Screenshot: `artifacts/screenshots/partial-save/`.

## Daftar tiket

| ID | Judul | Severity | Tipe |
|---|---|---|---|
| PARSIAL-01 | Dropdown master armada tidak difilter sesuai jenis armada order, teks pop-up ikut salah | Medium | Bug |
| PARSIAL-02 | Tidak ada validasi duplikasi armada/sopir | Medium | Bug / gap validasi |
| PARSIAL-03 | Tombol pop-up FCL tetap "Tugaskan Armada Lain" | Low | Kosmetik |
| PARSIAL-04 | Kolom Sopir Muat manual FCL tanpa label "No. WhatsApp (opsional)" | Low | UI / label |
| PARSIAL-06 | Banner PIC kurang spasi ("Muatdan", "menuPenugasan") | Low | Kosmetik |
| PARSIAL-07 | Simpan Semua menampilkan pop-up Penugasan Berhasil, seharusnya notifikasi lalu pindah ke Daftar Penugasan | Medium | Bug (selisih dengan keputusan user) |

## Spesifikasi improvement

1. Tambah Penugasan dapat menyimpan per armada/kontainer yang sudah lengkap (hanya FTL dan FCL).
2. Tombol **Simpan** per card: validasi dan simpan hanya card itu. **Simpan Semua**: validasi semua card, simpan semua yang belum ditugaskan.
3. Card yang sudah tersimpan hilang dari form.
4. Pop-up setelah simpan: parsial → tombol Daftar Penugasan + Tugaskan Armada Lain; semua sudah ditugaskan / setelah Simpan Semua → Daftar Penugasan saja.
5. FCL: Jadwal Kapal di atas, form kontainer tersembunyi sampai jadwal terisi, jenis Direct/Connecting, jadwal yang sudah tersimpan tampil read-only.

## Ringkasan hasil verifikasi

| Spesifikasi | Hasil |
|---|---|
| 1–3 | **Sesuai** untuk FTL, FCL Door to Door, dan FCL CY to Door. LTL/LCL tetap layout lama. |
| 4 | **Sesuai**. Judul pop-up setelah simpan = "Penugasan Berhasil" (spec akan dikoreksi mengikuti aplikasi; "Konfirmasi Penugasan" adalah dialog sebelum simpan). |
| 5 | **Sesuai**. ETD/ETA memang hanya tanggal (dikonfirmasi user, desain dikoreksi). Field Open Stack (ada di desain) memang **tidak termasuk** scope — desain dikoreksi, bukan aplikasi. |
| Filter armada (REQ-033) | **Tidak sesuai** → **PARSIAL-01**. |
| Duplikasi armada/sopir | **Tidak ada validasi** → **PARSIAL-02**. |

Catatan perilaku yang sudah dikonfirmasi sesuai (bukan bug):
- Mode Penugasan dan banner PIC disembunyikan bila tenant OMS tanpa TMS (`usePenugasanVariant().pengurusOnly`). Payload otomatis `usePengurus: true`.
- Diverifikasi dengan entitlement sementara `products: ["TMS","OMS"]` (2026-11-26, dua kali, dipulihkan ke `["OMS"]` + 8 add-on dan diverifikasi lewat `/api/system/status`): Mode Penugasan tampil per card (FTL & FCL, Admin & Vendor), default **Tugaskan ke Sopir**; sopir **Isi Data Manual** → "Tugaskan ke Sopir" disabled (tooltip "Sopir manual harus pakai 'Tugaskan ke Pengurus'") dan Pengurus otomatis terpilih; FCL CY to Door → Pengurus terkunci. Banner PIC hanya muncul di card FCL, tidak di FTL. Simpan per card dengan mode per card berjalan (`usePengurus` ikut payload card itu saja).
- Simpan per card tidak ada bila order dari awal hanya 1 unit (footer hanya "Simpan"). Order ≥2 unit yang tinggal 1 card tetap punya Simpan per card dan Simpan Semua.
- Pop-up ditutup dengan Esc/klik di luar: parsial = Tugaskan Armada Lain (tetap di halaman), final = Daftar Penugasan.

## Referensi UI (acuan semua tiket)

- **Pilih Order**: kolom pencarian placeholder `Cari order...`; hasil berupa kartu order (kode • vendor, badge FTL/FCL, rute, jenis armada/kontainer). Klik kartu → muncul ringkasan order (Kota Asal, Jenis Armada/Kontainer, Jumlah, Metode Pengiriman, Tanggal Permintaan Muat) dan card penugasan.
- **Card FTL** (`Armada N`): field **Armada** (radio *Pilih Dari Master* / *Isi Data Manual*, dropdown `Pilih No. Polisi/Jenis Armada`) dan **Sopir** (radio *Pilih Dari Master* / *Isi Data Manual*, dropdown `Pilih Sopir/No. WhatsApp`); tombol **Simpan** di kanan bawah card.
- **Card FCL Door to Door** (`Kontainer N`, muncul setelah Jadwal Kapal lengkap): No. Kontainer, No. Segel, **Armada Muat**, **Sopir Muat** (radio sama seperti FTL); tombol **Simpan** per card.
- **Jadwal Kapal FCL**: Jenis Jadwal Kapal (*Direct* / *Connecting*), Pelayaran, Nama Kapal, Voyage, Closing Time, Berangkat (ETD), Tiba (ETA); Connecting menambah Pelabuhan Connecting, Kapal Connecting, Voyage, ETD Connecting.
- **Footer**: **Batal** dan **Simpan Semua**.
- **Dialog konfirmasi** (sebelum simpan): judul "Konfirmasi Penugasan", teks "Pastikan data penugasan sudah benar sebelum melanjutkan", tombol **Periksa Kembali** / **Simpan**.
- **Pop-up setelah simpan**: judul "Penugasan Berhasil", teks "Penugasan untuk {jumlah} {jenis} telah ditambahkan ke dalam sistem".

---

## PARSIAL-01 — Dropdown master armada tidak difilter sesuai jenis armada order, teks pop-up ikut salah

| | |
|---|---|
| **Severity** | Medium |
| **Tipe** | Bug (sudah ada sebelum improvement, dampaknya kini terlihat di pop-up) |
| **Terkait** | REQ-033 oms017; teks pop-up "Penugasan Berhasil" |

### Prasyarat
- Login sebagai **Admin Utama**.
- Ada order **FTL** berstatus **Menunggu Penugasan** dengan **Jenis Armada = CDE**, vendor **PT Alexa Powell Trucks**, **Jumlah Armada ≥ 2**. Contoh yang dipakai: ORD5678767001 (kini sudah ditugaskan penuh → buat order baru dengan kriteria yang sama lewat Order → Buat Order).
- Master armada vendor PT Alexa Powell Trucks berisi: `L6001BB` (Pickup), `L9001BB` (Fuso), `L7001BB` (Trailer 40 Feet), `L8001BB` (Trailer 20 Feet). **Tidak ada armada jenis CDE.** Cek di Master Operasional → Master Unit → Armada.
- (Opsional) Buka DevTools → tab Network, filter `armadas`.

### Langkah reproduksi
1. Buka menu **Penugasan Tracking** di sidebar.
2. Klik tombol **Tambah Penugasan** (kanan atas). Halaman `/penugasan-tracking/tambah` terbuka.
3. Pada **Pilih Order**, ketik kode order di kolom `Cari order...`.
4. Klik kartu order yang muncul. Pastikan ringkasan order menampilkan **Jenis Armada: CDE** dan **Jumlah Armada: 2** (atau lebih). Card **Armada 1**, **Armada 2**, … muncul.
5. Pada card **Armada 1**, field **Armada** biarkan radio **Pilih Dari Master** (default).
6. Klik dropdown **Pilih No. Polisi/Jenis Armada**. Amati daftar opsi dan request di tab Network.
7. Pilih `L6001BB - Pickup`.
8. Pada field **Sopir**, klik dropdown **Pilih Sopir/No. WhatsApp**, pilih sopir mana pun (contoh: `Meikel`).
9. Klik tombol **Simpan** di kanan bawah card **Armada 1**.
10. Pada dialog **Konfirmasi Penugasan**, klik **Simpan**.
11. Amati teks pop-up **Penugasan Berhasil**.

### Hasil aktual
- Langkah 6: request `GET /api/armadas?page=1&limit=100&search=&status=true&vendorId={vendorId}` **tanpa** parameter `jenisArmadaId` (padahal API menerimanya).
- Langkah 6: dropdown menampilkan **semua** jenis: `L6001BB - Pickup`, `L9001BB - Fuso`, `L7001BB - Trailer 40 Feet`, `L8001BB - Trailer 20 Feet`.
- Langkah 10: armada Pickup diterima untuk order CDE (`POST /api/penugasan` → 201).
- Langkah 11: pop-up "Penugasan untuk 1 **Pickup** telah ditambahkan ke dalam sistem" — jenis diambil dari armada master, bukan jenis order (CDE).

### Hasil diharapkan
- Langkah 6: request membawa `jenisArmadaId` order; dropdown hanya menampilkan armada jenis **CDE**. Untuk vendor uji ini (tidak punya CDE) dropdown kosong dengan pesan "Tidak ada armada".
- Server menolak penugasan dengan armada yang jenisnya tidak sesuai order.
- Pop-up menyebut jenis armada order: "Penugasan untuk 1 **CDE** …".

### Pembanding (perilaku yang benar)
1. Ulangi langkah 1–5 pada order FTL CDE lain.
2. Pada card **Armada 1**, field **Armada** pilih radio **Isi Data Manual**. Muncul kolom **No. Polisi** dan dropdown wajib **Jenis Armada** (isi: CDD, CDD Long, CDE, Fuso, Pickup, Trailer 20 Feet, Trailer 40 Feet, Tronton).
3. Ketik No. Polisi (contoh `AT 2511 K`) dan pilih **Jenis Armada** = `CDE`. (Bila **Jenis Armada** dikosongkan → error "Jenis Armada harus diisi" dan simpan diblokir.)
4. Pada field **Sopir** isi sopir (master atau manual), klik **Simpan** → **Simpan**.
5. Pop-up: "Penugasan untuk 1 **CDE** telah ditambahkan ke dalam sistem". (Belum dipastikan apakah teks jenis mengikuti **Jenis Armada** yang dipilih tester atau jenis order; uji dengan memilih jenis berbeda dari jenis order bila perlu.)

### Catatan tambahan (Vendor)
- Hal yang sama terjadi di portal Vendor (akun vendor PT. Intan Emas Permata): order FTL CDE, dropdown master menampilkan armada Tronton dan Trailer 40 Feet, pop-up "Penugasan untuk 1 Tronton …".

### Catatan untuk developer
- Setelah filter diperbaiki, vendor uji ini tidak punya armada CDE sehingga dropdown akan kosong — itu perilaku yang diharapkan.

### Bukti
- `artifacts/partial-save/t15.js` (log request `/api/armadas`), screenshot `artifacts/screenshots/partial-save/t15-dup-simpansemua.png`.

---

## PARSIAL-02 — Tidak ada validasi duplikasi armada/sopir

| | |
|---|---|
| **Severity** | Medium |
| **Tipe** | Bug / gap validasi |
| **Terkait** | Simpan per card & Simpan Semua |

### Prasyarat
- Login sebagai **Admin Utama**.
- Dua order **FTL** berstatus **Menunggu Penugasan**, vendor **PT Alexa Powell Trucks**, **tanggal muat sama**:
  - Order A: **Jumlah Armada = 3** (contoh dipakai: ORD5678767001).
  - Order B: **Jumlah Armada = 2** (contoh dipakai: ORD5678767501).
  - Keduanya kini sudah ditugaskan penuh → buat order baru dengan kriteria yang sama.
- Master armada berisi `L6001BB`, master sopir berisi `Meikel` (vendor PT Alexa Powell Trucks).

### Langkah reproduksi — kasus A (dalam satu order, Simpan Semua)
1. Buka **Penugasan Tracking** → klik **Tambah Penugasan**.
2. Di **Pilih Order**, cari dan klik **Order A**. Card **Armada 1**, **Armada 2**, **Armada 3** muncul.
3. Card **Armada 1**: dropdown **Pilih No. Polisi/Jenis Armada** → pilih `L6001BB - Pickup`; dropdown **Pilih Sopir/No. WhatsApp** → pilih `Meikel`.
4. Card **Armada 2**: buka dropdown **Pilih No. Polisi/Jenis Armada**. Amati apakah `L6001BB` masih tersedia → pilih `L6001BB - Pickup`; lalu sopir `Meikel`.
5. Card **Armada 3**: ulangi langkah 4 (`L6001BB` + `Meikel`).
6. Klik **Simpan Semua** di footer.
7. Pada dialog **Konfirmasi Penugasan**, klik **Simpan**.

### Langkah reproduksi — kasus A' (dalam satu order, Simpan per card berurutan)
1. Pada order FTL lain dengan ≥ 2 armada, card **Armada 1**: pilih `L6001BB` + `Meikel` → **Simpan** → **Simpan** → di pop-up klik **Tugaskan Armada Lain**.
2. Card **Armada 2** (sisa): pilih lagi `L6001BB` + `Meikel` → **Simpan** → **Simpan**.

### Langkah reproduksi — kasus B (lintas order)
1. Setelah kasus A tersimpan, buka lagi **Penugasan Tracking** → **Tambah Penugasan**.
2. Di **Pilih Order**, cari dan klik **Order B**.
3. Card **Armada 1**: pilih `L6001BB - Pickup` dan sopir `Meikel` (sama dengan yang sudah ditugaskan di Order A pada tanggal muat yang sama).
4. Klik **Simpan** di card **Armada 1** → **Simpan** pada dialog.

### Hasil aktual
- Kasus A langkah 4–5: dropdown card 2 dan 3 tetap menampilkan `L6001BB`/`Meikel` yang sudah dipilih di card lain.
- Kasus A langkah 7: tidak ada error; `POST /api/penugasan` → 201; pop-up "Penugasan untuk 3 Pickup telah ditambahkan ke dalam sistem". Satu armada dan satu sopir tercatat untuk 3 unit sekaligus.
- Kasus A': kedua simpan berhasil (201), tidak ada error (diuji pada ORD5588662251).
- Kasus B: tidak ada error; `POST /api/penugasan` → 201; pop-up "Penugasan untuk 1 Pickup …". Armada/sopir yang sama aktif di dua order pada tanggal yang sama.

### Hasil diharapkan
- Kasus A dan A': armada/sopir yang sudah dipilih atau sudah ditugaskan di card lain pada order yang sama tidak bisa dipilih lagi (dikecualikan dari dropdown, atau error inline di card terkait), dan server menolak payload duplikat.
- Kasus B: **perlu keputusan PO** — apakah armada/sopir yang masih punya penugasan aktif (belum Selesai) boleh ditugaskan ke order lain. Bila tidak boleh, tolak dengan pesan yang jelas.

### Bukti
- `artifacts/partial-save/t4.js`, `t15.js`; screenshot `t4-after-dup.png`, `t15-dup-simpansemua.png`, `t15-dup-lintasorder.png`.

---

## PARSIAL-03 — Tombol pop-up FCL tetap "Tugaskan Armada Lain"

| | |
|---|---|
| **Severity** | Low |
| **Tipe** | Kosmetik (label) |
| **Terkait** | Pop-up "Penugasan Berhasil" (simpan parsial) |

### Prasyarat
- Login sebagai **Admin Utama**.
- Order **FCL Door to Door** berstatus **Menunggu Penugasan**, **Jumlah Kontainer ≥ 2** (contoh dipakai: ORD5588726976, 3 kontainer 40 ft High Flat Rack).

### Langkah reproduksi
1. Buka **Penugasan Tracking** → **Tambah Penugasan**.
2. Di **Pilih Order**, cari dan klik order FCL tersebut. Muncul bagian **Jadwal Kapal** dan banner "Lengkapi data jadwal kapal terlebih dahulu".
3. Isi Jadwal Kapal: Jenis Jadwal **Direct**; **Pelayaran** pilih opsi mana pun; **Nama Kapal** `AUTOTEST KM PARSIAL`; **Voyage** `V2511`; **Closing Time** tanggal + jam; **Berangkat (ETD)** dan **Tiba (ETA)** setelah Closing Time.
4. Card **Kontainer 1**, **Kontainer 2**, … muncul otomatis.
5. Card **Kontainer 1**: **No. Kontainer** `ATCU251101`, **No. Segel** `SGL251101`, **Armada Muat** pilih dari master, **Sopir Muat** pilih dari master.
6. Klik **Simpan** di card **Kontainer 1** → **Simpan** pada dialog konfirmasi.
7. Amati pop-up **Penugasan Berhasil**.

### Hasil aktual
- Teks: "Penugasan untuk 1 **kontainer** 40 ft High Flat Rack telah ditambahkan ke dalam sistem".
- Tombol: **Daftar Penugasan** dan **Tugaskan Armada Lain** (label tidak dibedakan untuk FCL).

### Hasil diharapkan
- Tombol kedua berlabel **Tugaskan Kontainer Lain** untuk order FCL (konsisten dengan teks pop-up). FTL tetap "Tugaskan Armada Lain".

### Bukti
- Screenshot `artifacts/screenshots/partial-save/t9-fcl-popup.png`.

---

## PARSIAL-04 — Kolom Sopir Muat manual FCL tanpa label "No. WhatsApp (opsional)"

| | |
|---|---|
| **Severity** | Low |
| **Tipe** | UI / label tidak konsisten |
| **Terkait** | Card Kontainer FCL Door to Door, field Sopir Muat → Isi Data Manual |

### Prasyarat
- Login sebagai **Admin Utama**.
- Order **FCL Door to Door** berstatus Menunggu Penugasan.

### Langkah reproduksi
1. Buka **Penugasan Tracking** → klik **Tambah Penugasan**.
2. Di **Pilih Order**, ketik kode order FCL di kolom `Cari order...`, klik kartu order.
3. Isi Jadwal Kapal: Jenis Jadwal **Direct**, Pelayaran, Nama Kapal, Voyage, Closing Time (tanggal + jam), Berangkat (ETD) dan Tiba (ETA) setelah Closing Time.
4. Card **Kontainer 1** muncul.
5. Pada field **Sopir Muat**, pilih radio **Isi Data Manual**.
6. Amati dua kolom yang muncul di bawah label **Sopir**.

### Hasil aktual
- Dua kolom berdampingan di bawah satu label **Sopir**: kolom nama (placeholder "Nama Sopir") dan kolom nomor WA (placeholder "Contoh: 081234567898") **tanpa label**.

### Hasil diharapkan
- Kolom nomor WA punya label **"No. WhatsApp (opsional)"**, sama seperti card Armada FTL (Sopir → Isi Data Manual: label **Sopir** + placeholder "Masukkan Nama Sopir", label **No. WhatsApp (opsional)** + placeholder "Contoh: 081234567898").
- Placeholder kolom nama diseragamkan menjadi "Masukkan Nama Sopir".

### Bukti
- Screenshot `artifacts/screenshots/partial-save/t20-fcl-sopir-manual.png` (FCL) dan `t20-ftl-sopir-manual.png` (FTL pembanding).

---

## PARSIAL-06 — Banner PIC kurang spasi ("Muatdan", "menuPenugasan")

| | |
|---|---|
| **Severity** | Low |
| **Tipe** | Kosmetik (typo/spasi) |
| **Terkait** | Card Kontainer FCL, tenant OMS+TMS |

### Prasyarat
- Tenant dengan entitlement **`products: ["TMS","OMS"]`** (di tenant OMS saja banner tidak tampil). Di staging diuji dengan mengubah entitlement tenant testing sementara lalu dipulihkan.
- Login sebagai **Admin Utama** (sama juga di Vendor).
- Order **FCL** (Door to Door atau CY to Door), Menunggu Penugasan.

### Langkah reproduksi
1. Lakukan langkah 1–4 PARSIAL-03 sampai card **Kontainer 1** muncul.
2. Pada card **Kontainer 1**, di bawah **Mode Penugasan** (Tugaskan ke Sopir / Tugaskan ke Pengurus), baca banner biru berikon info.

### Hasil aktual
- Teks tampil: "PIC dapat mengelola seluruh tahapan tracking. Jika ditugaskan ke sopir, sopir hanya dapat mengelola tahap **Berangkat Muatdan** Selesai Muat. Penugasan sopir untuk proses bongkar dapat ditambahkan sesuai kebutuhan melalui **menuPenugasan Sopir Bongkar**."

### Hasil diharapkan
- "…tahap **Berangkat Muat dan Selesai Muat**. … melalui menu **Penugasan Sopir Bongkar**." — tambahkan spasi sebelum "dan" dan setelah "menu" (bagian tebal dirender sebagai elemen terpisah tanpa spasi pemisah).

### Bukti
- Screenshot `artifacts/screenshots/partial-save/t18-admin-fcl.png`, `t19-admin-fcl-d2d.png`.

---

## PARSIAL-07 — Simpan Semua menampilkan pop-up "Penugasan Berhasil"

| | |
|---|---|
| **Severity** | Medium |
| **Tipe** | Bug (perilaku tidak sesuai keputusan user 2026-12-02) |
| **Terkait** | Pop-up setelah simpan; order 1 unit sebagai pembanding |

### Aturan yang dimaksud
Pop-up setelah simpan hanya dipakai bila user masih bisa melanjutkan ke armada/kontainer berikutnya. Bila tidak ada armada/kontainer selanjutnya, tidak ada pop-up: tampil notifikasi hijau "Penugasan berhasil dibuat" lalu halaman pindah ke Daftar Penugasan Tracking (seperti order 1 unit). Aturan ini berlaku juga untuk **Simpan Semua**.

### Prasyarat
- Login sebagai **Admin Utama**.
- Ada order **FTL** berstatus **Menunggu Penugasan**, **Jumlah Armada = 2** (atau lebih), belum ada armada yang ditugaskan.
- Master armada vendor order berisi minimal 2 armada, master sopir minimal 2 sopir.

### Langkah reproduksi — kasus A (Simpan Semua dari awal)
1. Klik menu **Penugasan Tracking** di sidebar.
2. Klik **Tambah Penugasan**.
3. Di **Pilih Order**, ketik kode order pada kolom "Cari order...", lalu klik kartu order tersebut. Card **Armada 1** dan **Armada 2** muncul.
4. Di card **Armada 1**: pada **Pilih No. Polisi/Jenis Armada** pilih satu armada; pada **Pilih Sopir/No. WhatsApp** pilih satu sopir.
5. Di card **Armada 2**: pilih armada dan sopir yang berbeda dari card 1.
6. Hanya jika tenant berlangganan OMS + TMS: di **Mode Penugasan** tiap card pilih **Tugaskan ke Pengurus**.
7. Klik **Simpan Semua** di footer.
8. Pada dialog **Konfirmasi Penugasan**, klik **Simpan**.
9. Perhatikan apa yang muncul dan halaman mana yang terbuka.

### Langkah reproduksi — kasus B (Simpan Semua setelah simpan parsial)
1. Gunakan order FTL dengan **Jumlah Armada = 3**, belum ada yang ditugaskan. Buka **Penugasan Tracking** → **Tambah Penugasan** → pilih order tersebut.
2. Isi card **Armada 1** (armada dan sopir dari master; pada TMS pilih Pengurus), klik **Simpan** pada card tersebut, lalu **Simpan** pada dialog **Konfirmasi Penugasan**.
3. Pada pop-up yang muncul, klik **Tugaskan Armada Lain**. Tersisa card **Armada 2** dan **Armada 3**.
4. Isi kedua card dengan armada dan sopir yang berbeda satu sama lain.
5. Klik **Simpan Semua** → **Simpan** pada dialog.
6. Perhatikan apa yang muncul dan halaman mana yang terbuka.

### Hasil aktual
- Kasus A langkah 9: pop-up **"Penugasan Berhasil"**, teks "Penugasan untuk 2 {jenis armada} telah ditambahkan ke dalam sistem", tombol **Daftar Penugasan**. Halaman tetap di Tambah Penugasan sampai tombol diklik (atau pop-up ditutup).
- Kasus B langkah 6: sama, teks "Penugasan untuk 2 ... telah ditambahkan...", tombol **Daftar Penugasan**.
- Hal yang sama terjadi pada FCL (Simpan Semua kontainer sisa).

### Hasil diharapkan
- Kasus A dan B: setelah dialog konfirmasi disetujui tampil notifikasi hijau **"Penugasan berhasil dibuat"** dan halaman langsung pindah ke **Daftar Penugasan Tracking**. **Tanpa pop-up.**

### Pembanding (perilaku yang sudah sesuai)
1. Buka **Penugasan Tracking** → **Tambah Penugasan** → pilih order FTL dengan **Jumlah Armada = 1**.
2. Isi **Armada 1** (armada dan sopir dari master; pada TMS pilih Pengurus). Footer hanya **Batal** dan **Simpan**.
3. Klik **Simpan** → **Simpan** pada dialog.
4. Hasil: notifikasi hijau "Penugasan berhasil dibuat", halaman pindah ke Daftar Penugasan Tracking, tanpa pop-up.

### Catatan untuk developer
- Pop-up **parsial** (masih ada sisa unit; tombol Daftar Penugasan + Tugaskan Armada Lain) tetap dipakai dan tidak termasuk tiket ini.
- Belum diputuskan: bila user menyimpan **card terakhir** lewat tombol **Simpan** di card (bukan Simpan Semua) setelah simpan parsial, saat ini tampil pop-up "Penugasan Berhasil" (hanya tombol Daftar Penugasan). Perlu konfirmasi PO apakah ikut berubah menjadi notifikasi + pindah halaman.

### Bukti
- `artifacts/partial-save/t32.js`; screenshot `artifacts/screenshots/partial-save/t32-A_simpanSemua_dari_awal.png`, `t32-B_simpanSemua_setelah_parsial.png`, dan pembanding `t31-satu-unit.png`.
