# Tiket Developer — Improvement Filter "Periode Permintaan Muat" (verifikasi live 2026-11-20)

- **Environment**: staging `https://oms-staging.prahu-hub.com` (API `apioms-staging.prahu-hub.com`).
- **Akun**: Admin Utama (akun #1 `config/env.md`). Role lain tidak diuji.
- **Halaman**: Dashboard ▸ Operasional (`/dashboard-operasional`) dan Dashboard ▸ Distribusi & Muatan (`/dashboard-distribusi`).
- **Sifat pengujian**: read-only (navigasi, klik chip/kalender, GET API dashboard). Export diklik atas izin user dan tidak membuat data di server. Skrip dan output: `artifacts/period-probe/`.

## Spesifikasi improvement

1. Harian = hari dalam 1 pekan (dulu perilaku chip Mingguan).
2. Mingguan = pekan dalam 1 bulan (dulu perilaku chip Bulanan).
3. Bulanan = bulan dalam 1 tahun (dulu perilaku chip Tahunan).
4. Chip Tahunan dihapus. Perhitungan Harian lama (hanya hari berjalan) dihapus.
5. Filter custom (Pilih Tanggal) tetap tersedia dengan aturan yang sama.
6. Dashboard Distribusi & Muatan memakai desain filter waktu yang sama dengan Dashboard Operasional, dengan aturan yang sama.

## Ringkasan hasil verifikasi

| Spesifikasi | Hasil |
|---|---|
| 1. Harian | **Sesuai**. Operasional: sumbu Senin–Minggu. Distribusi: "Data periode 16 – 22 Nov 2026". API `period=harian` → window 2026-11-16..2026-11-22, pembanding pekan sebelumnya. |
| 2. Mingguan | **Sesuai**. Sumbu "Minggu 1…6", window 01–30 Nov, pembanding Oktober penuh. Pekan di batas bulan menghitung tanggal di dalam bulan saja (nilai benar). Keterangan tooltip tidak sesuai → **DASH-PER-01**. |
| 3. Bulanan | **Sesuai**. Sumbu Jan–Des, window 01 Jan–31 Des 2026, pembanding tahun 2025. |
| 4. Tahunan & Harian lama dihapus | **Sesuai di UI** (kedua dashboard). Catatan: API masih menerima `period=tahunan` dan memprosesnya sama dengan `bulanan` tanpa error (info, tidak terlihat dari UI). |
| 5. Custom | **Sesuai** (rentang bebas, klik tanggal terbalik otomatis diurutkan, pembanding = rentang dengan panjang sama tepat sebelumnya). Ambang granularitas → **DASH-PER-04**. Kalender → **DASH-PER-03**. |
| 6. Desain Distribusi = Operasional | **Sesuai**: label, urutan chip, style aktif/non-aktif, dan kalender identik. Default kedua dashboard = Mingguan. Dropdown Tipe Order memang hanya ada di Operasional (diputuskan di luar cakupan). |
| Export PDF | **Sesuai**: isi PDF mengikuti periode terpilih. PDF tidak memuat informasi periode → **DASH-PER-05**. |

Keputusan produk (user, 2026-11-20): default Mingguan diterima. Rentang preset yang berakhir di akhir periode (bukan hari ini) diterima: order dengan Tanggal Permintaan Muat mendatang ikut dihitung. Pilihan periode yang kembali ke Mingguan setelah reload atau pindah dashboard diterima.

---

## DASH-PER-01 — Tooltip pekan di batas bulan menampilkan pekan penuh, padahal nilainya hanya sebagian

| | |
|---|---|
| **Severity** | Low |
| **Tipe** | Bug tampilan (label menyesatkan) |
| **Terkait** | Spesifikasi no. 2 (Mingguan), Pilih Tanggal rentang 9–31 hari |

### Prasyarat
- Login sebagai Admin Utama. Tidak butuh data khusus.
- Angka di bawah adalah kondisi data staging per 2026-11-20 dan bisa berubah bila ada order baru.

### Langkah reproduksi A — chip Mingguan (bulan berjalan)
1. Buka menu **Dashboard** → **Operasional** (`/dashboard-operasional`).
2. Pastikan chip **Mingguan** aktif (ungu). Ini default saat halaman dibuka.
3. Pada kartu **Tren Volume Order**, perhatikan sumbu bawah: **Minggu 1, Minggu 2, … Minggu 6**.
4. Arahkan kursor (hover) tepat di atas titik **Minggu 1**.

**Hasil aktual:** tooltip menampilkan **"Minggu 1 (26 Okt-01 Nov)"**, padahal rentang data chip Mingguan adalah 01–30 Nov. Tanggal 26–31 Okt tidak ikut dihitung.
Respons API untuk titik terakhir juga menulis **"Minggu 6" = "30 Nov-06 Des"**, padahal isinya hanya 30 Nov.

### Langkah reproduksi B — Pilih Tanggal September 2026 (ada datanya, untuk membuktikan angkanya)
1. Di halaman yang sama, klik tombol **Pilih Tanggal**. Kalender 2 bulan terbuka (November | December 2026).
2. Klik panah **"<"** di kiri atas kalender 2× sampai tampil **September 2026 | October 2026**.
3. Klik tanggal **1** lalu tanggal **30** di panel **September 2026**. Kalender tertutup dan tombol berubah menjadi **"01/09/2026 - 30/09/2026"**.
4. Sumbu grafik menjadi **Minggu 1 … Minggu 5**.
5. Hover titik **Minggu 1**, catat keterangan dan nilainya.
6. Hover titik **Minggu 5**, catat keterangan dan nilainya.
7. Pembanding harian: muat ulang halaman (F5) → **Pilih Tanggal** → navigasi ke **August 2026 | September 2026** → klik **31 Agustus** lalu **6 September**. Sumbu menjadi per hari (31 Agu … 06 Sep).
8. Muat ulang halaman lagi → **Pilih Tanggal** → navigasi ke **September 2026 | October 2026** → klik **28 September** lalu **4 Oktober**.

### Hasil aktual
| Titik (langkah 5–6) | Keterangan | Nilai | Rincian harian (langkah 7–8) |
|---|---|---|---|
| Minggu 1 | **31 Agu-06 Sep** | **15** | 31 Agu = 8, 1 Sep = 3, 2 Sep = 2, 3 Sep = 3, 4 Sep = 5, 5 Sep = 2, 6 Sep = 0 → **15 = hanya 1–6 Sep** |
| Minggu 5 | **28 Sep-04 Okt** | **71** | 28 Sep = 0, 29 Sep = 70, 30 Sep = 1, 1 Okt = 1, 2 Okt = 2 → **71 = hanya 28–30 Sep** |

- **Nilai sudah benar**: hanya tanggal di dalam rentang yang dihitung.
- **Keterangan tanggalnya salah**: tertulis pekan penuh, termasuk tanggal yang tidak dihitung (31 Agu, 1–4 Okt).
- Catatan verifikasi: tooltip langkah A dicek dengan hover langsung. Keterangan September dibaca dari field `trenOrder[].hint` pada respons `GET /api/dashboard-operasional?period=custom&dateFrom=2026-09-01&dateTo=2026-09-30`. Field ini yang ditampilkan tooltip (formatnya sama dengan langkah A).

### Hasil diharapkan
- Keterangan mengikuti bagian pekan yang benar-benar dihitung, mis.:
  - Mingguan November: "Minggu 1 (01 Nov)", "Minggu 6 (30 Nov)".
  - Custom September: "Minggu 1 (01-06 Sep)", "Minggu 5 (28-30 Sep)".

### Bukti
- Screenshot hover: `artifacts/screenshots/explore/tooltip-Mingguan-Minggu1.png`.
- Respons API dan hasil uji: `artifacts/period-probe/deep-out.json` (bagian `boundary`), `results/oms2324-dashboard__20261120-periode.json` (OMS2324-DASHBOARD-EDG-007).

---

## DASH-PER-02 — Label "Minggu N" ambigu dengan hari "Minggu"

| | |
|---|---|
| **Severity** | Low (saran perbaikan) |
| **Tipe** | UX copy |
| **Terkait** | Spesifikasi no. 1 dan 2 |

### Prasyarat
- Login sebagai Admin Utama.

### Langkah reproduksi
1. Buka **Dashboard** → **Operasional**. Chip **Mingguan** aktif.
2. Lihat sumbu bawah **Tren Volume Order**: **"Minggu 1", "Minggu 2", … "Minggu 6"**. Di sini "Minggu" berarti pekan.
3. Klik chip **Harian**.
4. Lihat sumbu bawah: **"Senin", "Selasa", … "Sabtu", "Minggu"**. Di sini "Minggu" berarti hari Minggu (Sunday).
5. Hover titik **Minggu** (paling kanan). Tooltip menunjukkan tanggal **22 November 2026**.
6. (Opsional) **Pilih Tanggal** dengan rentang 9–31 hari, mis. klik **1** lalu **20** pada November. Sumbu kembali memakai "Minggu 1…N".

### Hasil aktual
- Kata "Minggu" dipakai untuk dua arti di grafik yang sama, tergantung chip: pekan (Mingguan/custom) dan hari Minggu (Harian).
- Nama chip juga bisa membingungkan: chip "Mingguan" berisi titik "Minggu N".

### Hasil diharapkan / usulan
- Label pekan diganti menjadi **"Pekan 1…N"** di sumbu, tooltip, dan `trenOrder[].label` API. "Minggu" hanya dipakai untuk nama hari.

### Bukti
- `artifacts/screenshots/explore/period-operasional-Mingguan.png`, `period-operasional-Harian.png`.

---

## DASH-PER-03 — Kalender Pilih Tanggal mulai hari Minggu dan berbahasa Inggris

| | |
|---|---|
| **Severity** | Low |
| **Tipe** | Inkonsistensi UI / lokalisasi |
| **Terkait** | Spesifikasi no. 5 dan 6 (kedua dashboard) |

### Prasyarat
- Login sebagai Admin Utama.

### Langkah reproduksi
1. Buka **Dashboard** → **Operasional**.
2. Klik tombol **Pilih Tanggal**.
3. Perhatikan kalender yang terbuka:
   - Judul bulan: **"November 2026"** dan **"December 2026"**.
   - Nama hari: **"Sun Mon Tue Wed Thu Fri Sat"**.
   - Baris ketiga November berisi **15 16 17 18 19 20 21** (Minggu–Sabtu).
4. Tekan **Esc**. Klik chip **Harian**, lalu hover titik pertama dan terakhir grafik: rentangnya **Senin 16 Nov – Minggu 22 Nov**.
5. Ulangi langkah 2–3 di **Dashboard** → **Distribusi & Muatan**. Kalendernya sama persis.
6. (Batas tanggal) Buka kalender lagi, klik panah **"<"** berkali-kali (diuji 36×) lalu **">"** berkali-kali (diuji 72×). Panah tidak pernah nonaktif, dan tidak ada tanggal yang abu-abu atau tidak bisa diklik, termasuk tanggal di masa depan.

### Hasil aktual
- Kalender berbahasa Inggris, sementara seluruh aplikasi berbahasa Indonesia.
- Pekan di kalender mulai hari Minggu (baris 15–21 Nov), padahal pekan yang dihitung dashboard mulai hari Senin (16–22 Nov). User yang memilih "satu baris kalender" akan mendapat rentang yang berbeda dari chip Harian.
- Tidak ada batas tanggal minimum/maksimum. API juga menerima rentang 800 hari.

### Hasil diharapkan / usulan
- Kalender memakai bahasa Indonesia (Nov, Des; Sen, Sel, …) dan pekan mulai **Senin**.
- Mohon konfirmasi apakah perlu batas rentang maksimum. Kalau tidak perlu, poin ini cukup dicatat.

### Bukti
- `artifacts/screenshots/explore/period-operasional-pilihtanggal.png`, `period-distribusi-pilihtanggal.png`.

---

## DASH-PER-04 — Ambang granularitas custom: rentang 8 hari masih per hari

| | |
|---|---|
| **Severity** | Low (klarifikasi) |
| **Tipe** | Konfirmasi aturan |
| **Terkait** | Spesifikasi no. 5 (Pilih Tanggal) |

### Prasyarat
- Login sebagai Admin Utama. Muat ulang halaman (F5) sebelum setiap pemilihan rentang baru.

### Langkah reproduksi
1. Buka **Dashboard** → **Operasional** → klik **Pilih Tanggal**.
2. Klik tanggal **1** lalu **8** pada **November 2026** (rentang 8 hari). Tombol menjadi **"01/11/2026 - 08/11/2026"**.
3. Lihat sumbu **Tren Volume Order**: **8 titik harian** ("01 Nov" … "08 Nov").
4. Muat ulang halaman → **Pilih Tanggal** → klik **1** lalu **9** November (rentang 9 hari).
5. Lihat sumbu: **3 titik pekanan** ("Minggu 1" … "Minggu 3").
6. Pembanding batas berikutnya: muat ulang → **1 November** lalu **1 Desember** (31 hari) → sumbu **Minggu 1…6**.
7. Muat ulang → **1 November** lalu **2 Desember** (32 hari) → sumbu **"Nov", "Des"** (per bulan).

### Hasil aktual (pemetaan lengkap, dicek lewat API untuk 1–800 hari)
| Panjang rentang | Sumbu |
|---|---|
| 1–8 hari | per hari ("20 Nov") |
| 9–31 hari | per pekan ("Minggu N") |
| 32–365 hari | per bulan ("Sep") |
| ≥ 366 hari | per bulan dengan tahun ("Jan 26") |

### Hasil diharapkan / pertanyaan
- 1 pekan = 7 hari, jadi batas wajar adalah **≤ 7 hari per hari, ≥ 8 hari per pekan**. Mohon konfirmasi apakah batas **8** hari memang disengaja.
- Sementara menunggu jawaban, tabel di atas dipakai sebagai aturan uji (REQ-010).

### Bukti
- `artifacts/period-probe/deep-out.json` (bagian `granularity`), `results/oms2324-dashboard__20261120-periode.json` (EDG-005, EDG-006).

---

## DASH-PER-05 — PDF Export tidak memuat informasi periode/filter dan nama file sama untuk semua periode

| | |
|---|---|
| **Severity** | Low |
| **Tipe** | Kelengkapan output |
| **Terkait** | REQ-006 / REQ-009 (Export PDF) |

### Prasyarat
- Login sebagai Admin Utama.

### Langkah reproduksi
1. Buka **Dashboard** → **Operasional**.
2. Klik chip **Harian**, tunggu data dimuat.
3. Klik tombol **Export** (kanan atas). File PDF terunduh, nama: **`dashboard-operasional-20261120.pdf`**.
4. Klik chip **Bulanan**, tunggu data dimuat, lalu klik **Export** lagi. Nama file yang ditawarkan **sama persis**: `dashboard-operasional-20261120.pdf`.
5. Buka kedua PDF:
   - PDF Harian: grafik Tren Volume Order bersumbu Senin–Minggu, Total Order 3.
   - PDF Bulanan: sumbu Jan–Des, Total Order 270, 2 halaman.
   - Kedua PDF langsung mulai dari section **"Volume dan Aktivitas"**. Tidak ada judul dashboard, nama periode (Harian/Bulanan), rentang tanggal, atau Tipe Order.
6. Ulangi langkah 2–5 di **Distribusi & Muatan**. Nama file: **`dashboard-distribusi-20261120.pdf`** untuk semua periode. Satu-satunya info periode adalah teks sangat kecil "Data periode …" di legend peta.

### Hasil aktual
- Isi PDF sudah mengikuti periode terpilih.
- PDF tidak menyebut periode atau filter yang dipakai.
- Nama file hanya berisi tanggal unduh, sehingga beberapa export di hari yang sama tidak bisa dibedakan.
- PDF dibuat di browser (tidak ada request ke server saat Export).

### Hasil diharapkan / usulan
- Tambahkan header PDF berisi: judul dashboard, periode (Harian/Mingguan/Bulanan/custom), rentang tanggal, dan Tipe Order (Operasional).
- Sertakan periode di nama file, mis. `dashboard-operasional-mingguan-2026-11-01_2026-11-30.pdf`.

### Bukti
- `artifacts/period-probe/export/*.pdf` dan pratinjau `*.png`.

---

## Catatan tambahan (info, bukan tiket)

- Nama seri pada tooltip Tren Volume Order adalah **"Order Berjalan"** (cek: Operasional → hover titik mana pun di Tren Volume Order), sementara Total Order didefinisikan sebagai "Jumlah seluruh order, kecuali order dengan status Dibatalkan" (termasuk order yang sudah selesai). Penamaan ini berpotensi menyesatkan. Pertimbangkan "Jumlah Order".
- Saat periode pembanding bernilai 0 (cek: Operasional → chip Bulanan → kartu Total Order, 2026 vs 2025), kartu menampilkan panah hijau naik dengan "—" (API `deltaPct: null, trend: "up"`).
