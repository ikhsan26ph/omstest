# Draf Tiket — Kandidat temuan eksplorasi 2026-12-03

> **Status: DRAF, belum diputuskan user/PO.** Semua butir adalah kandidat dari 3 putaran re-explore read-only (lihat `explore/module-map.md` section "Re-explore ... 2026-12-03") dan belum diverifikasi ulang ke spesifikasi. Jangan kirim ke developer sebelum diputuskan.

- **Environment**: staging `https://oms-staging.prahu-hub.com`, versi aplikasi 1.0.0, tenant "Prahu Hub - OMS1" (entitlement OMS+TMS).
- **Akun**: Admin Utama (akun #1). Pengujian read-only; skrip di `artifacts/explore-scripts/`, data mentah di `artifacts/explore-out/`.

---

## KAND-01 — Improvement "Order Tidak Aktif" (2026-11-23) tidak terlihat lagi di staging

| | |
|---|---|
| **Severity** | Medium (bila revert tidak disengaja) |
| **Tipe** | Kemungkinan regresi / rollback deploy |
| **Status** | Perlu konfirmasi: rollback disengaja atau regresi |

Tiket `2026-11-23-order-tidak-aktif-improvement.md` mencatat: satu tombol "Order Tidak Aktif", menu Aksi hanya Detail + Riwayat Perubahan, 62 data. Pada 2026-12-03:

| Spesifikasi 2026-11-23 | Temuan 2026-12-03 |
|---|---|
| Tombol di `/order` berlabel "Order Tidak Aktif" | Berlabel **"Riwayat Pembatalan"**; heading halaman "Riwayat Pembatalan Order" |
| Menu Aksi di halaman ini hanya Detail + Riwayat Perubahan | **5 item** pada baris pertama: Detail, Lanjutkan Pengisian, Edit, Batalkan Order, Riwayat Perubahan (status enabled/disabled tidak dicatat pada pengecekan ulang) |
| 62 order Dibatalkan | **119** data pada pengecekan ulang 13:3x (113 beberapa jam sebelumnya, bertambah karena order baru dibatalkan) |

**Diverifikasi ulang langsung 2026-12-03** (`artifacts/explore-scripts/verify-kand-20261203.js`, `artifacts/explore-out/verify-kand.json`, screenshot `verify-k1-riwayat-pembatalan.png`). Bukti: `explore/module-map.md` (Re-explore Mendalam §7, Re-explore General butir 3), `shared/selector-map-order.md` (Harvest 2026-12-03 butir 4). **Pertanyaan**: apakah build staging dikembalikan ke versi sebelum 2026-11-23?

---

## KAND-02 — Satuan "Batas Koridor Sekeliling Jalur" = km dengan nilai 500

| | |
|---|---|
| **Severity** | Low–Medium |
| **Tipe** | Kemungkinan salah satuan/label atau nilai default tidak masuk akal |

`/setting/sistem` → accordion "Deteksi Keluar Jalur": field "Batas Koridor Sekeliling Jalur *" bernilai **500** dengan satuan **km**. Deskripsi: "Lebar koridor toleransi di sekeliling prediksi rute". Koridor 500 km di sekeliling rute tidak masuk akal untuk deteksi keluar jalur; kemungkinan satuan seharusnya meter. Diverifikasi ulang langsung 2026-12-03: nilai input `500`, satuan `km` (`verify-kand.json`, screenshot `verify-k2-koridor.png`). Bukti lain: `artifacts/explore-out/sistemText.json`. **Pertanyaan**: satuan sebenarnya yang dipakai backend?

---

## KAND-03 — Jumlah jenis notifikasi tidak konsisten antar halaman

| | |
|---|---|
| **Severity** | Low |
| **Tipe** | Inkonsistensi / fitur belum lengkap |

- Matriks notifikasi di Hak Akses (`/pengaturan-akun/hak-akses/{uuid}`): **15 jenis** (Order Selesai/Dibatalkan/Telah Ditugaskan; Tahap Pengiriman: Berangkat Muat, Selesai Muat, Kapal Berlayar, Kapal Sandar, Berangkat Bongkar, Selesai Bongkar, Alihkan Armada; Reminder: Kendala Armada, Tidak Update, Melewati SLA, Keluar Jalur, Berpotensi Terlambat).
- Pengaturan Notifikasi (`/setting/general`): "10 dari 10"; Preferensi Notifikasi: 11 item. Tidak memuat Berangkat Muat, Kapal Berlayar, Kapal Sandar, Berangkat Bongkar, Armada Keluar Jalur, Berpotensi Terlambat.

Diverifikasi ulang langsung 2026-12-03 (`verify-kand.json`, `verify-kand2.json`): Detail Hak Akses memuat ke-15 jenis; Pengaturan Notifikasi "10 dari 10" dan Preferensi memuat 10 item (Order 3/3, KIR 2/2, dst).

**Pertanyaan**: apakah 6 jenis itu memang belum bisa diatur per user, atau seharusnya tampil?

---

## KAND-04 — Widget Kuota Penggunaan 0/300 padahal ada ratusan order

| | |
|---|---|
| **Severity** | Low (perlu klarifikasi definisi kuota) |
| **Tipe** | Kemungkinan perhitungan salah atau definisi kuota belum jelas |

Sidebar bawah semua halaman: "Kuota Penggunaan 0/300 (0%)". Sebelumnya tercatat 8/200 (2026-09-05). Daftar Order berisi sekitar 29 halaman data dan Penugasan 349. Diverifikasi ulang langsung 2026-12-03: "Kuota Penggunaan 0/300 0%" sementara Daftar Order berisi **571 data**. **Pertanyaan**: apa yang dihitung kuota (order bulan berjalan? order aktif?), dan apakah nilai 0 benar.

---

## KAND-05 — Inkonsistensi UI minor (kumpulan)

| Butir | Detail |
|---|---|
| Konfirmasi Batal | Form Tambah master memakai konfirmasi UI ("Apakah Anda yakin ingin membatalkan ?" dengan spasi sebelum tanda tanya; di Jenis Kontainer tanpa spasi), sedangkan Tambah Penugasan memakai dialog **native** `confirm` ("Perubahan akan hilang. Yakin ingin membatalkan?") yang selalu muncul walau form masih kosong |
| Label LTL | Batch Order "LTL Less Than Truckload" vs Buat Order Step 1 "LTL Less Than Truck Load" |
| Master Pelayaran | Field "Logo Pelayaran*" bertipe teks plus tombol Pilih File, placeholder "Masukkan Logo Pelayaran" membingungkan |
| Route Tambah Master Unit | `/master/unit/tambah-armada`, `/master/jenis-armada/tambah`, `/master/unit/tambah-jenis-kontainer` tidak seragam |
| Template Batch Order | Contoh isi bawaan template FTL memakai Jenis Armada "Tronton Wings" yang tidak ada di master (master: Tronton, Trailer 20/40 Feet, dst). **Terverifikasi 2026-12-03**: preview import menandainya "Tronton Wings(Tidak ada data pada master)" (pencocokan nama persis), jadi baris contoh template tidak lolos validasi aplikasi sendiri. Contoh FCL ("20 Feet") dan nilai Drop Point/Vendor contoh belum dicek |
| Filter Master Pelabuhan/Drop Point | Dropdown tanpa placeholder "Pilih Status" seperti master lain |
| Judul/heading Master Drop Point | Heading "Master Drop Point" tetapi tombol "Tambah Perusahaan" |
