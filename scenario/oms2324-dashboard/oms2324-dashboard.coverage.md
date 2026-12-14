# Coverage - oms2324-dashboard

## Ringkasan

| Kategori | Jumlah |
|---|---:|
| positive | 15 |
| negative | 11 |
| edge | 9 |
| stress | 4 |
| total | 39 |

Revisi 2026-11-20: +15 skenario (POS-009…015, NEG-009…011, EDG-005…009) dan revisi POS-006, NEG-006, EDG-002, STR-002 untuk improvement filter Periode Permintaan Muat.

## Requirements Traceability Matrix

| REQ | Deskripsi | Scenario IDs |
|---|---|---|
| REQ-001 | Score card Monitoring: Total Armada dan Melewati SLA | OMS2324-DASHBOARD-POS-001, OMS2324-DASHBOARD-NEG-001 |
| REQ-002 | Daftar Armada Berjalan per nopol | OMS2324-DASHBOARD-POS-002, OMS2324-DASHBOARD-NEG-002 |
| REQ-003 | Filter status daftar armada berjalan | OMS2324-DASHBOARD-POS-003, OMS2324-DASHBOARD-NEG-003, OMS2324-DASHBOARD-EDG-001 |
| REQ-004 | Search dan muat ulang daftar armada | OMS2324-DASHBOARD-POS-004, OMS2324-DASHBOARD-NEG-004, OMS2324-DASHBOARD-STR-001 |
| REQ-005 | Aksi Detail menuju detail penugasan | OMS2324-DASHBOARD-POS-005, OMS2324-DASHBOARD-NEG-005 |
| REQ-006 | Filter periode (Harian/Mingguan/Bulanan/Pilih Tanggal, default Mingguan) dan export PDF Dashboard Distribusi & Muatan | OMS2324-DASHBOARD-POS-006, OMS2324-DASHBOARD-POS-012, OMS2324-DASHBOARD-POS-013, OMS2324-DASHBOARD-NEG-006, OMS2324-DASHBOARD-EDG-002, OMS2324-DASHBOARD-EDG-009, OMS2324-DASHBOARD-STR-002 |
| REQ-007 | Jangkauan Distribusi dan peta choropleth | OMS2324-DASHBOARD-POS-007, OMS2324-DASHBOARD-NEG-007, OMS2324-DASHBOARD-EDG-003, OMS2324-DASHBOARD-STR-003 |
| REQ-008 | Utilitas Armada, Profil Barang Terkirim, dan Tingkat Keterisian Armada | OMS2324-DASHBOARD-POS-008, OMS2324-DASHBOARD-NEG-008, OMS2324-DASHBOARD-EDG-004, OMS2324-DASHBOARD-STR-004 |
| REQ-009 | Filter periode baru Dashboard Operasional (Tren Volume Order per periode, Tahunan dihapus, Export) | OMS2324-DASHBOARD-POS-009, OMS2324-DASHBOARD-POS-010, OMS2324-DASHBOARD-POS-011, OMS2324-DASHBOARD-POS-014, OMS2324-DASHBOARD-NEG-009, OMS2324-DASHBOARD-NEG-010, OMS2324-DASHBOARD-EDG-007, OMS2324-DASHBOARD-EDG-008 |
| REQ-010 | Pilih Tanggal custom: rentang, normalisasi urutan, pembanding, granularitas | OMS2324-DASHBOARD-POS-015, OMS2324-DASHBOARD-NEG-011, OMS2324-DASHBOARD-EDG-005, OMS2324-DASHBOARD-EDG-006 |

## Validasi Coverage

| Pemeriksaan | Hasil |
|---|---|
| Tiap REQ memiliki minimal 1 positive | Lulus |
| Tiap REQ memiliki minimal 1 negative | Lulus |
| Edge scenario tersedia | Lulus, 9 scenario |
| Stress scenario tersedia | Lulus, 4 scenario |
| Layar Monitoring ter-cover | Lulus |
| Layar Distribusi & Muatan ter-cover | Lulus |
| Layar Operasional ter-cover | Lulus sebagian (filter periode, Tren Volume Order, Total Order, Export; konten Produktivitas Vendor & Performa Pengiriman belum punya REQ sendiri — lihat Gap) |
| Elemen UI penting tersentuh | Lulus: score card, filter chip, search, refresh, detail, date range, export, peta, dropdown peta, chart profil barang, progress keterisian, pagination/state kosong tercakup |
| Order valid dan order batal | Lulus melalui REQ-006/REQ-007/REQ-009 (NEG-010) |

## Validasi Gherkin & JSON

- Semua scenario di `.feature` memiliki tag kategori, priority, REQ, dan screen.
- Semua ID scenario di `.feature` memiliki padanan di `.scenarios.json`.
- `summary.total` JSON = 39 dan sama dengan jumlah scenario aktual.
- Distribusi kategori JSON sama dengan jumlah tag Gherkin: positive 15, negative 11, edge 9, stress 4.
- `category`, `requirement`, dan `screen` pada JSON konsisten dengan tag Gherkin.
- Pola Given/When/Then konsisten dan mudah diterjemahkan ke Playwright.

## Dedup

Tidak ada scenario duplikat yang dibuang. Scenario yang mirip tetap dipertahankan karena memverifikasi requirement berbeda, misalnya filter status Monitoring berbeda dari search/refresh, dan peta provinsi berbeda dari peta kota/zoom.

## Gap

- Konten Dashboard Operasional selain filter periode (Produktivitas Vendor, Performa Pengiriman, Detail Keterlambatan) belum punya REQ/skenario sendiri — gap dokumentasi sejak harvest 2026-09-20.
- Granularitas custom (REQ-010) berasal dari pemetaan live, bukan spec tertulis; batas 8 hari ditanyakan ke developer (DASH-PER-04).
- Temuan minor improvement 2026-11: `shared/tickets/2026-11-20-dashboard-periode-improvement.md`.

## Rekomendasi Tambahan

- Saat implementasi Playwright, tambahkan fixture data eksplisit untuk status order: ditugaskan, belum ditugaskan, dibatalkan, selesai muat, selesai bongkar, melewati SLA, dan belum ada pencatatan H-1.
- Untuk validasi visual peta, gunakan assertion berbasis label/legend dan data layer bila tersedia, bukan hanya screenshot.


## Addendum - 2026-12-14 (regresi tahap 4)

Total skenario tetap **39**. Tidak ada ekspektasi diubah (tidak ada SPEC-DRIFT). Catatan/tag bug-candidate ditambahkan pada NEG-002 (FND-OMS2324-02), NEG-003 (FND-OMS2324-03, tag di `.feature`), EDG-007 (DASH-PER-01); NEG-005 blocked (data akun, perlu keputusan jalur vendor). Selector-map dashboard diperbarui (chip Monitoring `border-blue-500 bg-blue-50`, kalender flatpickr, keterisian bukan `<meter>`). Rincian: `results/_revisi-dok__oms017-022-2324-000-master__20261214.md`.
