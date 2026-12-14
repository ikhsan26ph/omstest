# Coverage Review — Master Barang

Tanggal review: 2026-12-02
Sumber: `oms-master-barang.analysis.md` (22 REQ, 6 layar MB-01..MB-06), `.feature` (45 skenario), `.scenarios.json` (45 skenario, array).

---

## Ringkasan Eksekutif

| Kategori | Jumlah |
|---|---|
| Positive (TC-P-001..021) | 21 |
| Negative (TC-N-001..012) | 12 |
| Edge (TC-E-001..011) | 11 |
| Stress (TC-S-001) | 1 |
| **Total** | **45** |

- Modul baru dibuat 2026-12-02 dari ground truth live; skenario belum pernah dieksekusi.
- Skenario eksplorasi (priority-low, expected longgar): TC-E-008..011, TC-S-001; skenario tulis-data wajib cleanup via Hapus data.
- Skenario dampak Buat Order (REQ-019/020) hanya diverifikasi FTL 2026-12-02; jenis lain berdasar pengamatan 2026-11-20/23.

## Validasi

- JSON array valid; ID feature ↔ JSON konsisten dua arah (45 = 45), tanpa ID ganda (hasil skrip validasi saat pembuatan).

## Requirements Traceability Matrix

| REQ | Skenario | Status |
|---|---|---|
| REQ-001 | TC-P-001 | Partial |
| REQ-002 | TC-P-002, TC-P-003 | Partial |
| REQ-003 | TC-P-003, TC-P-004 | Partial |
| REQ-004 | TC-P-005, TC-P-006, TC-S-001 | Partial |
| REQ-005 | TC-P-007, TC-E-009 | Partial (eksplorasi/gap) |
| REQ-006 | TC-P-008 | Partial |
| REQ-007 | TC-E-008 | Partial (eksplorasi/gap) |
| REQ-008 | TC-P-009, TC-P-010, TC-P-012, TC-P-014 | Partial |
| REQ-009 | TC-N-001, TC-N-002, TC-N-003, TC-N-004, TC-N-005, TC-N-006, TC-N-007, TC-N-008 | Partial |
| REQ-010 | TC-P-009, TC-P-010, TC-P-011, TC-E-004 | Partial |
| REQ-011 | TC-E-001, TC-E-002, TC-E-003, TC-E-004 | Partial |
| REQ-012 | TC-P-013, TC-E-005 | Partial |
| REQ-013 | TC-N-009 | Partial |
| REQ-014 | TC-P-009, TC-P-010, TC-P-011 | Partial |
| REQ-015 | TC-P-015 | Partial |
| REQ-016 | TC-P-016, TC-P-017, TC-N-010 | Full |
| REQ-017 | TC-P-017 | Partial |
| REQ-018 | TC-P-018, TC-P-019 | Partial |
| REQ-019 | TC-P-020, TC-E-006, TC-E-007 | Partial |
| REQ-020 | TC-P-021, TC-N-011, TC-N-012, TC-E-006, TC-E-007 | Full |
| REQ-021 | TC-E-010 | Partial (eksplorasi/gap) |
| REQ-022 | TC-E-011 | Partial (eksplorasi/gap) |

## Coverage Gap

- Riwayat (REQ-021) dan Import Data (REQ-022) sudah diverifikasi 2026-12-02 (cakupan tambahan): Riwayat mencatat perubahan Nilai Barang (100000→200000) dan Status; Import = file .xlsx langsung ke form, template berkolom "Nilai Barang (Rp)", nilai tidak valid (huruf/minus) dikosongkan + toast, 12.5→125. Belum dijadikan skenario terpisah.
- Filter Nama/Kode SKU/Kemasan/Berat/Status dan Reset sudah diverifikasi 2026-12-02 (Kubikasi: "0,06" cocok, "0.06" tidak). Pengurutan dan state data kosong tidak diverifikasi.
- Validasi Edit sudah diverifikasi 2026-12-02 (SKU kosong, SKU duplikat, nilai kosong→isi, 0, sangat besar, edit nama saja); selector/toast Edit belum terdokumentasi.
- Role: Vendor tidak melihat menu Master Barang dan URL langsung dialihkan ke /vendor-portal/order (2026-12-02); role lain (mis. Staff Operasional) tidak ada kredensial.
- Batas Tambah Baris Input, hapus baris input, validasi panjang/range field.
- Tampilan daftar untuk Nilai Barang 0: master 0 diterima. Di Buat Order tampil teks "Rp 0"; dengan asuransi dicentang Selanjutnya tertahan dengan toast sesaat "Lengkapi field harus berikut" — DIPUTUSKAN user 2026-12-02: dibiarkan seperti itu (sesuai).
- Nilai Barang di Buat Order untuk FCL/LTL/LCL (Step 2/3) dan "Order Kembali" (nilai master terbaru) sudah diverifikasi regression 2026-12-02 (artifacts/nilai-barang-regression).
- Banyak REQ berstatus Partial (tanpa pasangan negative) karena bersifat tampilan/eksplorasi.


## Addendum - 2026-12-14 (revisi SPEC-DRIFT dari regresi tahap 3-4)

Total skenario tetap **45**. TC-P-002 (7 kolom fisik) dan TC-P-009 (toast N=1 tanpa angka) direvisi; tidak ada bug aplikasi pada modul ini. Fakta UI tambahan dicatat pada blok revisi analysis (modal Edit Barang, Kubikasi disabled, format koma, filter bertahan). Rincian: `results/_revisi-dok__oms017-022-2324-000-master__20261214.md`.
