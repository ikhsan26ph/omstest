# Tiket Developer — Improvement "Order Tidak Aktif" (verifikasi live 2026-11-23)

- **Environment**: staging `https://oms-staging.prahu-hub.com` (API `apioms-staging.prahu-hub.com`), versi aplikasi 1.0.0.
- **Akun**: Admin Utama (akun #1 `config/env.md`). Portal Vendor hanya dicek tombol di `/vendor-portal/order` (tidak ada tombol Order Tidak Aktif).
- **Halaman**: Daftar Order `/order` dan Order Tidak Aktif `/order/riwayat-pembatalan`.
- **Sifat pengujian**: read-only (navigasi, membuka lalu menutup menu Aksi, GET API). Tidak ada data dibuat/diubah. Skrip dan output: `artifacts/inactive-probe/`, `artifacts/explore-scripts/probe-inactive-*.js`.

## Spesifikasi improvement

1. "Riwayat Pembatalan" dan "Riwayat Order Tidak Aktif" digabung menjadi satu: **"Order Tidak Aktif"**, ikon sama.
2. Menu Aksi tiap baris hanya: **Detail** dan **Riwayat Perubahan**.

## Ringkasan hasil verifikasi

| Spesifikasi | Hasil |
|---|---|
| 1. Satu tombol "Order Tidak Aktif" (ikon `lucide-history`) | **Sesuai**. Di `/order` hanya ada satu tombol, "Riwayat Pembatalan" sudah tidak ada. Judul tab, breadcrumb, dan judul halaman "Order Tidak Aktif". Data dari `GET /api/order?...&onlyInactive=true`: 62 order, semua Dibatalkan. |
| 2. Menu Aksi Detail + Riwayat Perubahan | **Sesuai**. 62 dari 62 baris (FTL/FCL/LTL/LCL, termasuk Multipickup/Multidrop) berisi tepat dua item itu. Detail → `/order/{uuid}`, Riwayat Perubahan → `/order/{uuid}/riwayat`. |

Keputusan produk (user, 2026-11-23), dicatat sebagai perilaku yang diterima, bukan bug:
- Isi Order Tidak Aktif hanya order berstatus Dibatalkan.
- Order Dibatalkan tetap tampil juga di Daftar Order utama (14 dari 20 baris di halaman 1 saat dicek).
- Menu Aksi order Dibatalkan berbeda antara Daftar Order (ada Order Kembali) dan Order Tidak Aktif (hanya Detail + Riwayat Perubahan).
- Tombol kembali di Riwayat Perubahan mengarah ke Daftar Order (`/order`).
- URL tetap `/order/riwayat-pembatalan`: tidak berdampak fungsional.

---

## FND-OMS015-12 — Halaman Order Tidak Aktif tidak menampilkan Alasan Pembatalan

| | |
|---|---|
| **Severity** | Medium |
| **Tipe** | Fitur belum diimplementasikan (audit trail, REQ-050 / AC-050.3 oms015) |
| **Status** | Bug lama, masih reproduce di halaman gabungan |

### Langkah reproduksi
1. Login sebagai Admin, buka `/order`.
2. Klik tombol **Order Tidak Aktif**.
3. Baca header tabel dan isi baris (mis. `ORD5187543846`).
4. Klik **Aksi → Detail**, lalu kembali dan klik **Aksi → Riwayat Perubahan** pada baris yang sama.

### Hasil sekarang
- Header tabel: `ID Order / Vendor`, `Kota Asal / Warehouse Asal`, `Kota Tujuan / Warehouse Tujuan`, `Total Harga / Status`, dan kolom aksi tanpa header. **Tidak ada** kolom atau teks Alasan Pembatalan.
- Item order dari API `GET /api/order?...&onlyInactive=true` tidak punya field alasan pembatalan (field: id, orderCode, lelangId, noLelang, lelangPenawaranId, replacedByOrderId, vendorPengelola, hasNomorDo, hasAssignments, serviceType, vendorId, vendorName, kota/warehouse asal & tujuan, totalHarga, status, tipePengiriman, createdAt).
- Riwayat Perubahan `ORD5187543846` hanya memuat 2 entri "Edit Order"; filter Aksi hanya "Semua Aksi" dan "Edit Order". Tidak tampak entri pembatalan.
- Tidak ada informasi siapa yang membatalkan dan kapan di halaman daftar.

### Seharusnya
Setiap order di Order Tidak Aktif menampilkan alasan pembatalan (dan idealnya siapa dan kapan), sesuai REQ-050 / AC-050.3. Tanpa itu, user tidak bisa tahu kenapa suatu order tidak aktif.

### Belum diverifikasi
- Apakah halaman Detail Order menampilkan alasan pembatalan (hanya bagian atas Detail yang dibaca).
- Apakah alasan pernah diisi saat Batalkan Order, jadi apakah datanya ada di backend. Itu aksi tulis dan tidak dijalankan.

### Bukti
`artifacts/screenshots/explore/oti-page.png`, `oti-detail.png`, `oti-riwayat.png`; `artifacts/inactive-probe/probe3.json`, `probe4.json`, `probe6.json`.

---

## Catatan untuk revisi dokumen (bukan tiket)

- Halaman Riwayat Perubahan kini punya filter dan kolom **Aksi** (Semua Aksi / Edit Order) yang belum ada di dokumen.
- Dokumen yang masih memakai nama "Riwayat Pembatalan": `explore/module-map.md`, `shared/selector-map-order.md` (S-01, S-25), `shared/decisions.md`, dokumen skenario oms012–oms015 (paling banyak oms015).
- Dokumen skenario menulis tombol "Riwayat Pembatalan" dengan testid `btn-riwayat-pembatalan`; ganti ke role+name "Order Tidak Aktif".
- Halaman Order Tidak Aktif belum punya filter/pencarian (62 data). Di luar spesifikasi, hanya usulan.
