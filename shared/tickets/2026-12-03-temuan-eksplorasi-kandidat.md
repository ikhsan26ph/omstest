# Draf Tiket — Kandidat temuan eksplorasi 2026-12-03

> **Status: DRAF, belum diputuskan user/PO.** Semua butir adalah kandidat dari re-explore read-only (lihat `explore/module-map.md` section "Re-explore ... 2026-12-03"), keempat kandidat pertama sudah diverifikasi ulang langsung 2026-12-03. Jangan kirim ke developer sebelum diputuskan.
>
> **Cara membaca ekspektasi**: "Ekspektasi (spek)" = bersumber dari dokumen/tiket yang sudah ada. "Ekspektasi (usulan)" = penilaian QA yang **belum dikonfirmasi PO**.

- **Environment**: staging `https://oms-staging.prahu-hub.com`, versi aplikasi 1.0.0, tenant "Prahu Hub - OMS1" (entitlement OMS+TMS).
- **Akun**: Admin Utama (akun #1). Pengujian read-only; skrip di `artifacts/explore-scripts/`, data mentah di `artifacts/explore-out/`.
- **Prasyarat umum**: buka base URL, login sebagai Admin Utama, tunggu dashboard stabil. Semua langkah hanya membaca — jangan klik Simpan/Submit/Lanjutkan.

---

## KAND-01 — Improvement "Order Tidak Aktif" (2026-11-23) tidak terlihat lagi di staging

| | |
|---|---|
| **Severity** | Medium (bila revert tidak disengaja) |
| **Tipe** | Kemungkinan regresi / rollback deploy |
| **Status** | Perlu konfirmasi: rollback disengaja atau regresi |
| **Spek** | `shared/tickets/2026-11-23-order-tidak-aktif-improvement.md` |

### Langkah, aktual, ekspektasi

| # | Langkah | Aktual (2026-12-03) | Ekspektasi (spek 2026-11-23) |
|---|---|---|---|
| 1 | Buka `/order` (sidebar → Order) | Halaman Daftar Order tampil | Sama |
| 2 | Lihat deretan tombol di atas tabel | Ada tombol berlabel **"Riwayat Pembatalan"** | Satu tombol berlabel **"Order Tidak Aktif"** |
| 3 | Klik tombol tersebut | Heading halaman **"Riwayat Pembatalan Order"**; jumlah data **119** (113 beberapa jam sebelumnya) | Halaman Order Tidak Aktif; **62** data pada saat spek ditulis (jumlah bisa bertambah wajar, yang diperiksa adalah label dan menu) |
| 4 | Pada baris pertama klik tombol Aksi (`button[title="Aksi"]`) | Menu berisi **5 item**: Detail, Lanjutkan Pengisian, Edit, Batalkan Order, Riwayat Perubahan | Menu hanya **2 item**: Detail dan Riwayat Perubahan |
| 5 | Periksa status enabled/disabled item "Lanjutkan Pengisian", "Edit", "Batalkan Order" | **Tidak tercatat** pada verifikasi ulang (agent sebelumnya melaporkan ketiganya nonaktif untuk order Dibatalkan) — perlu dicek ulang saat tiket dikerjakan | Item tidak ada sama sekali |
| 6 | Tutup menu dengan Escape | — | — |

**Bukti**: `artifacts/explore-scripts/verify-kand-20261203.js`, `artifacts/explore-out/verify-kand.json`, screenshot `artifacts/screenshots/explore/verify-k1-riwayat-pembatalan.png`; `explore/module-map.md` (Re-explore Mendalam §7, Re-explore General butir 3), `shared/selector-map-order.md` (Harvest 2026-12-03 butir 4).

**Pertanyaan**: apakah build staging dikembalikan ke versi sebelum 2026-11-23?

---

## KAND-02 — Satuan "Batas Koridor Sekeliling Jalur" = km dengan nilai 500

| | |
|---|---|
| **Severity** | Low–Medium |
| **Tipe** | Kemungkinan salah satuan/label atau nilai default tidak masuk akal |

| # | Langkah | Aktual | Ekspektasi (usulan, belum dikonfirmasi PO) |
|---|---|---|---|
| 1 | Buka `/setting/sistem` | Halaman Setting Sistem tampil dengan beberapa accordion | Sama |
| 2 | Buka accordion **"Deteksi Keluar Jalur"** | Accordion terbuka | Sama |
| 3 | Baca field **"Batas Koridor Sekeliling Jalur \*"** | Nilai input **`500`**, satuan **`km`** | Nilai dan satuan yang masuk akal untuk lebar koridor di sekeliling rute (kemungkinan meter, mis. 500 m) |
| 4 | Baca deskripsi di bawah field | "Lebar koridor toleransi di sekeliling prediksi rute" | Deskripsi cocok dengan satuan: koridor 500 km tidak masuk akal untuk deteksi keluar jalur |

Jangan klik Simpan. **Bukti**: `verify-kand.json`, screenshot `verify-k2-koridor.png`, `artifacts/explore-out/sistemText.json`.

**Pertanyaan**: satuan sebenarnya yang dipakai backend (km atau meter)?

---

## KAND-03 — Jumlah jenis notifikasi tidak konsisten antar halaman

| | |
|---|---|
| **Severity** | Low |
| **Tipe** | Inkonsistensi / fitur belum lengkap |

| # | Langkah | Aktual | Ekspektasi (usulan, belum dikonfirmasi PO) |
|---|---|---|---|
| 1 | Buka `/pengaturan-akun/hak-akses`, buka detail salah satu role (`/pengaturan-akun/hak-akses/{uuid}`), lihat matriks notifikasi | **15 jenis**: Order (Selesai, Dibatalkan, Telah Ditugaskan); Tahap Pengiriman (Berangkat Muat, Selesai Muat, Kapal Berlayar, Kapal Sandar, Berangkat Bongkar, Selesai Bongkar, Alihkan Armada); Reminder (Kendala Armada, Tidak Update, Melewati SLA, Keluar Jalur, Berpotensi Terlambat) | Sumber kebenaran daftar jenis notifikasi |
| 2 | Buka `/setting/general`, lihat **Pengaturan Notifikasi** | Teks **"10 dari 10"** | Menampilkan semua jenis yang bisa diterima user (15), atau ada keterangan mengapa sebagian tidak ditampilkan |
| 3 | Pada halaman yang sama lihat **Preferensi Notifikasi**, hitung item | **10 item** (Order 3/3, KIR 2/2, dst.) | Sama dengan matriks Hak Akses |
| 4 | Bandingkan langkah 1 dan 3 | **6 jenis tidak ada** di Preferensi: Berangkat Muat, Kapal Berlayar, Kapal Sandar, Berangkat Bongkar, Armada Keluar Jalur, Berpotensi Terlambat | Tidak ada selisih, atau selisih dijelaskan sebagai "belum bisa diatur per user" |

**Koreksi draf lama**: draf sebelumnya menulis Preferensi = 11 item; pengecekan langsung 2026-12-03 menunjukkan **10**. **Bukti**: `verify-kand.json`, `verify-kand2.json`.

**Pertanyaan**: apakah 6 jenis itu memang belum bisa diatur per user, atau seharusnya tampil?

---

## KAND-04 — Widget Kuota Penggunaan 0/300 padahal ada ratusan order

| | |
|---|---|
| **Severity** | Low (perlu klarifikasi definisi kuota) |
| **Tipe** | Kemungkinan perhitungan salah atau definisi kuota belum jelas |

| # | Langkah | Aktual | Ekspektasi (usulan, belum dikonfirmasi PO) |
|---|---|---|---|
| 1 | Setelah login, lihat widget di bagian bawah sidebar | **"Kuota Penggunaan 0/300 0%"** (tercatat 8/200 pada 2026-09-05) | Nilai terpakai mencerminkan penggunaan sesuai definisi kuota |
| 2 | Buka `/order`, baca total data | **571 data** (Penugasan: 349) | — |
| 3 | Bandingkan | Terpakai 0 padahal ada 571 order | Terpakai > 0 bila kuota menghitung order; bila kuota menghitung hal lain (mis. order bulan berjalan), definisinya harus jelas di UI |

**Bukti**: `verify-kand.json`. **Pertanyaan**: apa yang dihitung kuota (order bulan berjalan? order aktif?), dan apakah 0 benar?

---

## KAND-05 — Inkonsistensi UI minor (kumpulan)

Ekspektasi di bawah adalah **usulan konsistensi**, bukan spek.

### 5.1 Konfirmasi Batal berbeda antar form
| # | Langkah | Aktual | Ekspektasi |
|---|---|---|---|
| 1 | Buka form Tambah master (mis. Master Jenis Kontainer), klik **Batal** | Konfirmasi **UI** "Apakah Anda yakin ingin membatalkan ?" (spasi sebelum "?"; di Jenis Kontainer tanpa spasi), tombol Tidak/Ya | Satu pola konfirmasi di seluruh aplikasi, penulisan teks seragam |
| 2 | Buka Tambah Penugasan, klik **Batal** tanpa mengisi apa pun | Dialog **native** browser `confirm` "Perubahan akan hilang. Yakin ingin membatalkan?" muncul walau form kosong | Memakai konfirmasi UI seperti master; idealnya tidak muncul bila form belum diubah |

Catatan uji otomatis: dialog native ter-dismiss otomatis oleh Playwright kecuali ada `page.on('dialog')`.

### 5.2 Label LTL tidak seragam
| Langkah | Aktual | Ekspektasi |
|---|---|---|
| Buka Batch Order, lihat pilihan layanan | "LTL Less Than **Truckload**" | Satu ejaan yang sama di kedua tempat |
| Buka Buat Order Step 1, lihat pilihan layanan | "LTL Less Than **Truck Load**" | |

### 5.3 Field Logo Pelayaran membingungkan
| Langkah | Aktual | Ekspektasi |
|---|---|---|
| Buka Master Pelayaran → Tambah, lihat "Logo Pelayaran\*" | Input **teks** dengan placeholder "Masukkan Logo Pelayaran" plus tombol Pilih File | Field berupa upload file saja, atau placeholder menjelaskan fungsi (mis. "Belum ada file dipilih") |

### 5.4 Route form Tambah master tidak seragam
| Langkah | Aktual | Ekspektasi |
|---|---|---|
| Buka tiga form Tambah | `/master/unit/tambah-armada`, `/master/jenis-armada/tambah`, `/master/unit/tambah-jenis-kontainer` | Pola route konsisten (mis. `/master/<entitas>/tambah`) |

### 5.5 Contoh template Batch Order FTL tidak lolos validasi (butir terkuat, **terverifikasi** 2026-12-03)
| # | Langkah | Aktual | Ekspektasi |
|---|---|---|---|
| 1 | Batch Order → layanan FTL → **Download Template Excel** (dropdown 4 `exampleType`, `GET /api/order/batch/template?serviceType=..&exampleType=..`) → pilih satu | File xlsx terunduh | Sama |
| 2 | Buka xlsx, lihat baris contoh kolom Jenis Armada | **"Tronton Wings"** | Nama yang ada di Master Jenis Armada |
| 3 | Cek Master Jenis Armada | Tidak ada "Tronton Wings" (ada Tronton, Trailer 20 Feet, Trailer 40 Feet, dst.) | — |
| 4 | Upload template apa adanya ke Import Batch Order (hanya sampai preview) | Preview menandai "Tronton Wings (Tidak ada data pada master)" — pencocokan nama persis | Contoh bawaan lolos validasi aplikasi sendiri |
| 5 | **Jangan klik "Lanjutkan →"** (menulis data) | — | — |

Belum dicek: contoh FCL ("20 Feet") dan nilai Drop Point/Vendor contoh. **Bukti**: `artifacts/explore-out/batch-templates-chrome/`, `artifacts/explore-out/import-test/`.

### 5.6 Filter Master Pelabuhan dan Drop Point
| Langkah | Aktual | Ekspektasi |
|---|---|---|
| Buka kedua master, lihat dropdown filter status | Tanpa placeholder "Pilih Status" | Placeholder sama seperti master lain |

### 5.7 Master Drop Point: heading dan tombol tidak cocok
| Langkah | Aktual | Ekspektasi |
|---|---|---|
| Buka `/master/drop-point` | Heading "Master Drop Point", tombol "Tambah **Perusahaan**" | Tombol "Tambah Drop Point" (atau heading disesuaikan) |
