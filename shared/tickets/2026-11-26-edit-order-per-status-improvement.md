# Tiket Developer — Improvement "Edit Order per Status" (verifikasi live 2026-11-26)

- **Environment**: staging `https://oms-staging.prahu-hub.com` (API `apioms-staging.prahu-hub.com`), versi aplikasi 1.0.0.
- **Akun**: Admin Utama (akun #1 `config/env.md`). Role lain tidak diuji.
- **Halaman**: Edit Order `/order/{uuid}/edit`, Riwayat Perubahan `/order/{uuid}/riwayat`.
- **Data uji**: order baru berprefix `AUTOTEST-20261126-` (vendor PT Alexa Powell Trucks). Daftar lengkap: `artifacts/edit-status-probe/mtx/created.log`.

## Spesifikasi improvement

1. Order dapat diubah pada status apa pun kecuali Ditolak dan Dibatalkan.
2. Sebelum status Ditugaskan, field yang tidak dapat diedit mengikuti aturan lama.
3. Status Ditugaskan: semua dapat diedit kecuali jenis pengiriman, jumlah armada, vendor.
4. Status Proses Pengiriman dan Terkirim: hanya data pengirim, penerima (tanpa tambah baris), data barang, tanggal muat, harga.
5. Semua perubahan wajib tersimpan di audit trail (Riwayat Perubahan).

## Ringkasan hasil verifikasi

| Spesifikasi | Hasil |
|---|---|
| 1–4. Hak edit per status | **Sesuai.** Matriks field per jenis (FTL/FCL/LTL/LCL) × status dikonfirmasi PO: `artifacts/edit-status-probe/mtx/MATRIKS.md`. Server menolak perubahan field terkunci yang dikirim langsung via API (HTTP 409 "Field X tidak dapat diubah pada status order saat ini"). |
| 5. Audit trail | **Sesuai secara isi**: setiap perubahan dari 4 order uji (semua field yang bisa diedit) tercatat dengan Data Sebelum/Sesudah. **Ada 3 masalah tampilan/kebersihan audit** → **EDIT-AUD-01** s.d. **EDIT-AUD-03**. |

Keputusan PO (2026-11-26), perilaku berikut **bukan bug**: Drop Point yang sudah Selesai Muat/Bongkar boleh diganti saat Proses Pengiriman; ganti Jenis Armada saat Ditugaskan tanpa peringatan walau unit sudah ditugaskan; tanggal muat boleh sebelum tanggal order dibuat; metode Pengiriman FCL/LCL dan asuransi FTL/FCL mengikuti matriks.

Di luar cakupan tiket ini: pembatalan order tidak tercatat di Riwayat Perubahan (rujuk **FND-OMS015-12**).

## Prasyarat bersama

- Login sebagai Admin Utama.
- Order uji dibuat dengan alur Buat Order biasa (tidak butuh data khusus). Contoh yang dipakai:
  - **ORD5669722945** — FTL Multipoint (2 Muat, 2 Bongkar), awalnya 2 armada, status Menunggu Penugasan.
  - **ORD5669723163** — FCL Multipoint, 2 kontainer, Door to Door, status Menunggu Penugasan.
  - **ORD5660917557** — FTL Normal, status Terkirim.

---

## EDIT-AUD-01 — Nomor lokasi di Riwayat Perubahan tidak konsisten (Data Barang mulai "#0", Data Pengirim/Penerima mulai "#1")

| | |
|---|---|
| **Severity** | Low |
| **Tipe** | Bug tampilan (label menyesatkan) |
| **Terkait** | Spesifikasi no. 5 |

### Langkah reproduksi
1. Buka **Order** → cari order Multipoint (mis. `ORD5669722945`) → **Aksi** → **Edit**.
2. Ubah **PIC Pengirim** pada baris **Muat 1**, dan ubah **Jumlah** barang pertama pada **Data Barang - Armada 1** (sub-bagian Pick Up 1 / Drop Off 1).
3. Klik **Simpan** → konfirmasi **Simpan**. Toast "Order berhasil diperbarui."
4. **Aksi** → **Riwayat Perubahan** → klik baris teratas ("N Perubahan") untuk membuka rinciannya.

### Hasil aktual
Lokasi yang sama (Muat pertama, Bongkar pertama) diberi nomor berbeda di satu entri:
- Bagian **Data Pengirim**: `Muat #1 — PIC Pengirim`, `Muat #2 — PIC Pengirim`.
- Bagian **Data Barang**: `Armada 1 · Muat #0 → Bongkar #0 — Jumlah  5 → 10`, `Armada 1 · Muat #1 → Bongkar #1 — Jumlah  5 → 13`.

Pada order Normal (1 lokasi), Data Pengirim tanpa nomor, tetapi Data Barang tetap `Muat #0 → Bongkar #0` (contoh `ORD5660917557`).

### Seharusnya
Penomoran lokasi di Data Barang sama dengan Data Pengirim/Penerima dan label di form (Muat 1, Bongkar 1 / Pick Up 1, Drop Off 1): mulai dari **#1**.

### Bukti
`artifacts/edit-status-probe/mtx/aud2-riwayat-FTLMPT.txt`, `artifacts/screenshots/explore/aud-riwayat-FTLMPT.png`.

---

## EDIT-AUD-02 — Barang yang tidak diubah tercatat "Dihapus" lalu "Ditambahkan" dengan nilai sama

| | |
|---|---|
| **Severity** | Medium |
| **Tipe** | Bug audit trail (noise; perubahan asli sulit ditemukan) |
| **Terkait** | Spesifikasi no. 5 |

### Langkah reproduksi
1. Buka Edit Order `ORD5669722945` (FTL Multipoint, status Menunggu Penugasan).
2. Lakukan perubahan berikut **tanpa menyentuh baris barang yang sudah ada**:
   - **Jumlah Armada** 2 → 3, lalu di **Data Barang - Armada 3** klik **Pilih Barang** → pilih `IK-APT-001` → **Simpan** → isi Jumlah `3`.
   - Klik **Tambah Lokasi Bongkar** → pilih Penerima & Drop Point Tujuan baru, isi PIC dan No. WhatsApp.
   - Ganti **Drop Point Asal** baris Muat 1.
   - Hilangkan centang **Gunakan komponen harga**.
3. Klik **Simpan** → konfirmasi **Simpan**.
4. Buka **Riwayat Perubahan** → buka entri teratas.

### Hasil aktual
- Entri berisi **179 perubahan** untuk 4 perubahan di atas.
- Baris barang Armada 1 yang tidak disentuh tercatat dihapus lalu ditambahkan ulang dengan nilai identik, contoh:
  - `Armada 1 · Muat #0 → Bongkar #1 — Jumlah` **Dihapus** `11 → -`, lalu **Ditambahkan** `- → 11`.
  - `Armada 1 · Muat #1 → Bongkar #0 — Nomor DO` **Dihapus** `AUDDO2 → -`, lalu **Ditambahkan** `- → AUDDO2`.
- Total di entri ini: 96 baris "Ditambahkan" dan 66 baris "Dihapus". Perubahan yang benar-benar terjadi pada barang hanya penambahan `IK-APT-001` di Armada 3.
- Data order sendiri **tidak rusak**: via `GET /api/order/{id}`, jumlah dan Nomor DO tiap baris sama seperti sebelum disimpan, hanya urutan baris (`armadaRows[].barang[]`) berubah.
- Reproduce identik pada FCL `ORD5669723163` (168 perubahan, 92 Ditambahkan, 62 Dihapus).
- Catatan: save yang hanya mengubah field non-barang (mis. Harga/PPN) tidak memunculkan noise ini.

### Seharusnya
Baris barang yang nilainya tidak berubah tidak dicatat di audit. Perbandingan sebaiknya berdasarkan identitas baris (armada + lokasi muat/bongkar + barang), bukan posisi/urutan.

### Bukti
`artifacts/edit-status-probe/mtx/aud2-riwayat-FTLMPT.txt`, `aud2-riwayat-FCLMPT.txt`, `aud2-FTLMPT.json`; screenshot `artifacts/screenshots/explore/aud-riwayat-FTLMPT.png`, `aud-riwayat-FCLMPT.png`.

---

## EDIT-AUD-03 — Label "Nomor DO Kontainer" muncul pada order FTL

| | |
|---|---|
| **Severity** | Low |
| **Tipe** | Bug tampilan (label) |
| **Terkait** | Spesifikasi no. 5 |

### Langkah reproduksi
1. Pada order FTL `ORD5669722945`, ubah **Jumlah Armada** 2 → 3 dan isi barang untuk Armada 3, lalu **Simpan** (sama dengan langkah EDIT-AUD-02).
2. Buka **Riwayat Perubahan** → entri teratas → bagian **Data Barang**.

### Hasil aktual
Tercatat `Armada 3 — Nomor DO Kontainer` (status Ditambahkan, nilai `-` → `-`).

### Seharusnya
Untuk FTL label memakai istilah armada (mis. `Armada 3 — Nomor DO`), bukan "Kontainer". Entri dengan nilai kosong → kosong juga sebaiknya tidak dicatat.

### Bukti
`artifacts/edit-status-probe/mtx/aud2-riwayat-FTLMPT.txt` (baris "Armada 3 — Nomor DO Kontainer").
