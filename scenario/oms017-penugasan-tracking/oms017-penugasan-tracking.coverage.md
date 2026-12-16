# Coverage Review — OMS017 Penugasan Tracking

Reviewer: QA Reviewer (AUTO MODE)
Tanggal review: 2026-08-29 (addendum: 2026-09-18, 2026-09-19, 2026-11-27, 2026-12-02 ×3)
Sumber: `oms017-penugasan-tracking.analysis.md` (105 REQ termasuk REQ-065a..c dan REQ-081..102, 22 layar desain + 4 layar live SP-* pada UI Inventory), `oms017-penugasan-tracking.feature` (241 skenario Gherkin), `oms017-penugasan-tracking.scenarios.json` (249 entri sidecar) — angka per addendum 2026-11-27

---

## Ringkasan Eksekutif

| Kategori | Jumlah | % dari total |
|---|---|---|
| Positive (TC-P-001..093) | 93 | 37.3% |
| Negative (TC-N-001..076) | 76 | 30.5% |
| Edge (TC-E-001..054) | 54 | 21.7% |
| Stress (TC-S-001..026) | 26 | 10.4% |
| **Total** | **249** | **100%** |

_Angka tabel diperbarui pada addendum 2026-11-27 dan 2026-12-02 (sebelumnya 69/61/42/24 = 196 → 241 → 246 → 249). Butir verdict di bawah merepresentasikan review 2026-08-29 kecuali disebut lain._

**Verdict keseluruhan: LULUS DENGAN CATATAN (Pass with Minor Findings).**

- Sintaks Gherkin dan JSON **valid**, tidak ditemukan error struktural.
- Konsistensi ID feature ↔ JSON **1:1 penuh** (195 = 195, diverifikasi pada seluruh titik batas kategori dan sampel tengah).
- Seluruh 80 REQ memiliki **minimal 1 skenario** (tidak ada REQ dengan status *None*/tanpa cakupan sama sekali).
- **47/80 REQ (58.75%)** berstatus **Full** (≥1 positive **dan** ≥1 negative). **33/80 REQ (41.25%)** berstatus **Partial** — mayoritas adalah requirement bertipe *display/structural/opsional* yang secara alami sulit diberi skenario negative (mis. urutan sort, default placeholder, prefix wilayah), namun **5 di antaranya adalah gap yang lebih substansial** dan direkomendasikan ditambah (lihat bagian Coverage Gap).
- Dari 22 layar UI Inventory, **21 layar tersentuh**; **layar `145` tidak direferensikan oleh skenario manapun** (`@screen-145` tidak pernah muncul).
- Tidak ditemukan duplikat murni (skenario dengan Given/When/Then identik). Ditemukan **3 pasangan near-duplicate/overlap** yang direkomendasikan untuk direview (bukan dihapus), lihat bagian Duplikasi.
- Distribusi edge & stress **memadai** untuk area berisiko tinggi: boundary foto (4MB, 6 foto), boundary ETD=ETA, matriks 4 metode pengiriman FCL/LCL (Scenario Outline), dan navigasi kritikal REQ-066 diuji lintas 4 kategori (P/N/E/S).

---

## Validasi Sintaks (Gherkin + JSON + Konsistensi ID)

### Gherkin (`oms017-penugasan-tracking.feature`)
- `Feature:` dan `Background:` terdefinisi dengan benar di awal file; seluruh 195 `Scenario:`/`Scenario Outline:` diawali keyword valid (`Given/When/Then/And/But`) tanpa step yatim (orphan step) yang ditemukan pada pemindaian penuh 1892 baris. (Addendum 2026-09-18: +1 `Scenario` — `TC-N-061` — menjadikan total 196; tidak diaudit ulang baris-per-baris.)
- Tag konsisten mengikuti pola `@kategori @priority-* @REQ-* @screen-* @TC-*` pada seluruh sampel yang diperiksa. Kategori (`@positive/@negative/@edge/@stress`) selalu match dengan prefix `@TC-` (P/N/E/S) — tidak ditemukan mismatch.
- Prioritas hanya menggunakan 3 nilai valid: `@priority-high`, `@priority-medium`, `@priority-low`. Tidak ada nilai liar.
- **1 `Scenario Outline`** ditemukan: `TC-E-035` (matriks 4 metode pengiriman FCL/LCL) — memiliki blok `Examples:` dengan header kolom (`metode`, `tampil_armada_muat`, `tampil_sopir_bongkar`) dan 4 baris data, format pipe-table valid. Tidak ada Scenario Outline lain yang kehilangan Examples.
- Komentar section (`# ====...`) digunakan konsisten sebagai pemisah area REQ, tidak mengganggu parsing Gherkin.
- Penomoran TC berurutan tanpa lompatan/duplikat di setiap kategori: P-001..069, N-001..060, E-001..042, S-001..024 (diverifikasi lewat pembacaan penuh file). (Addendum 2026-09-18: `TC-N-061` ditambahkan di akhir kategori negative, memperpanjang rentang menjadi N-001..061, masih tanpa lompatan/duplikat.)

**Kesimpulan:** tidak ada isu sintaks Gherkin yang memblokir eksekusi.

### JSON (`oms017-penugasan-tracking.scenarios.json`)
- Struktur adalah array JSON valid: baris 1 `[`, baris 197 `]`, 195 objek scenario di antaranya (baris 2–196). Setiap objek well-formed (field `id, category, priority, title, requirements, screens, preconditions, steps, expected, testData, notes` konsisten di seluruh sampel yang diperiksa).
- Tidak ditemukan trailing comma atau bracket tidak seimbang pada baris yang diperiksa (awal, titik transisi kategori, dan akhir file).

### Konsistensi ID Feature ↔ JSON (dua arah)
Diverifikasi pada seluruh titik transisi kategori dan sampel acak:
- `TC-P-068`/`TC-P-069` (baris JSON 69–70) → cocok persis dengan `TC-P-068`/`TC-P-069` di feature (title, REQ, screen sama).
- `TC-N-001` (baris JSON 71) tepat menyusul `TC-P-069` → urutan tidak melompat.
- `TC-N-059`/`TC-N-060` (129–130) → `TC-E-001` (131) → transisi mulus.
- `TC-E-041`/`TC-E-042` (171–172) → `TC-S-001` (173) → transisi mulus.
- `TC-S-024` adalah entri terakhir (baris 196), title & data (`25 kota drop`) identik dengan feature baris 1885–1891.
- Total entri JSON (195) = total skenario feature (195, dari header komentar 69+60+42+24). **Tidak ada ID yang hanya ada di salah satu file** (zero orphan pada kedua arah, berdasarkan sampling penuh pada seluruh titik transisi dan spot-check isi).

**Kesimpulan:** JSON dan feature file 1:1 konsisten, tidak ada isu integrasi.

---

## Duplikasi & Rekomendasi Merge

Tidak ditemukan duplikat murni (Given/When/Then identik). Ditemukan 3 pasangan **near-duplicate/overlap** yang secara fungsional saling tumpang tindih namun **direkomendasikan tetap dipertahankan** karena masing-masing mengikat REQ/aspek yang berbeda secara eksplisit — dicatat di sini untuk transparansi, bukan untuk dihapus:

| Pasangan | Alasan overlap | Rekomendasi |
|---|---|---|
| `TC-P-026` vs `TC-P-039` | Keduanya: pilih order FTL → metode "Pilih Dari Master" untuk Armada & Sopir → Simpan → notifikasi tersimpan. Beda hanya pada data uji (nopol/sopir) dan REQ yang di-tag (026: REQ-023/027/036 — alur umum; 039: REQ-037/038 — required field FTL). | Pertahankan keduanya (masing-masing adalah bukti positif wajib untuk REQ berbeda), tetapi bisa dipertimbangkan digabung menjadi satu skenario dengan multiple REQ tag jika efisiensi eksekusi jadi prioritas. |
| `TC-E-039` vs (`TC-P-055` + `TC-N-054`) | `TC-E-039` menguji ulang kombinasi "No. Kontainer terkunci di Edit" (sudah dibuktikan `TC-N-054`) dan "No. Kontainer dapat diubah di form Selesai Muat" (sudah dibuktikan `TC-P-055`) dalam satu skenario gabungan. | Pertahankan sebagai edge — nilai tambahnya adalah membuktikan **interaksi** dua aturan (REQ-063 vs REQ-078) tidak saling bertentangan pada order yang sama; bukan duplikat murni. |
| `TC-N-004` vs `TC-E-001` | `TC-N-004` (satu vendor) dan `TC-E-001` (dua vendor kelolaan, akses campuran dalam satu tabel) sama-sama membuktikan "Edit disabled pada order vendor non-kelolaan". | Pertahankan `TC-E-001` sebagai perluasan boundary (multi-vendor) dari `TC-N-004`; tidak direkomendasikan dihapus karena menguji skenario akses campuran yang realistis. |

**Tidak ada skenario yang direkomendasikan untuk dihapus** dari 195 skenario yang ada.

---

## Coverage Gap

### Layar UI Inventory tidak tersentuh
- **`145 — Daftar Penugasan Tracking (kolom Status + Tanggal Mulai Tracking, filter versi lama)`**: tidak ada satu pun `@screen-145` pada 195 skenario. Layar ini menurut analysis.md "identik dengan 127 kecuali sub-header kolom Status menampilkan `Tanggal Mulai Tracking`". Karena secara fungsional near-identical dengan layar 127 (yang tercakup sangat luas), risiko fungsional dari gap ini **rendah**, namun untuk kelengkapan dokumentasi disarankan menambah 1 skenario ringan (positive/low-priority) yang menegaskan tampilan sub-header `Tanggal Mulai Tracking` pada varian ini.

Seluruh 21 layar lainnya (127, 128, 129, 133a, 134, 135, 136, 137, 139, 140, 143, 144, 146, 147, 148, 149, 150, pop-up, pop-up-1, pop-up-2, pop-up-3) tersentuh minimal 1 skenario.

### REQ dengan gap substansial (rekomendasi tambahan skenario)
Requirement berikut bertipe validasi/blokir yang **secara wajar bisa dan sebaiknya** memiliki pasangan positive+negative, namun saat ini hanya memiliki satu sisi:

| REQ | Yang hilang | Rekomendasi konkret |
|---|---|---|
| REQ-002 | Tidak ada `@positive` — hanya 3 negative (TC-N-001..003) + 1 edge (TC-E-001) yang membuktikan pembatasan. Belum ada skenario yang secara eksplisit tag `@REQ-002 @positive` untuk membuktikan sisi **positifnya**: Shipper non-pengelola vendor **berhasil** melihat Detail (read-only) tanpa error. | Tambah skenario positive: "Shipper tanpa vendor kelolaan berhasil membuka halaman Detail Penugasan (read-only)" dengan tag `@positive @REQ-002`. |
| REQ-034 | Tidak ada `@positive` — hanya TC-N-019 & TC-N-056 (negative). | Tag ulang salah satu skenario "Simpan berhasil karena seluruh field required terisi" (mis. bagian dari TC-P-038) dengan tambahan `@REQ-034`, atau tambah skenario baru eksplisit. |
| REQ-049 | Tidak ada `@positive` — TC-P-042 (Connecting, dua baris kapal, tersimpan) sudah **secara fungsional** membuktikan ETD valid tersimpan namun **tidak** membawa tag `@REQ-049`. | Tambahkan tag `@REQ-049` pada `TC-P-042`, atau retag `TC-E-020` (ETD == ETA) sebagai bukti positif eksplisit dengan tag ganda `@positive`-equivalent note. |
| REQ-058 | Tidak ada `@positive` — hanya TC-N-036/037 (negative) dan TC-E-025/026 (edge boundary). | Tambahkan tag `@REQ-058` pada `TC-P-052` (upload 2 foto valid, "sistem tidak menampilkan alert batas foto") agar sisi positif eksplisit tercatat. |
| REQ-067 | Tidak ada `@positive` — hanya TC-N-042/043 (negative) dan Scenario Outline TC-E-035 (edge, mencakup keseluruhan matriks). | Cukup memadai secara fungsional karena Outline TC-E-035 sudah menguji seluruh 4 kombinasi; disarankan menambahkan tag `@REQ-067` eksplisit pada baris Outline agar traceability RTM tidak menunjukkan "Partial" secara keliru. |

### REQ Partial "thin-but-acceptable" (tidak memerlukan aksi mendesak)
33 REQ berstatus Partial secara total; 28 di antaranya (di luar 5 REQ di atas) adalah requirement bertipe **display/structural/opsional** yang secara alami tidak memiliki skenario "gagal" yang bermakna (contoh: REQ-005 urutan sort, REQ-017 default filter kosong, REQ-028 prefix wilayah, REQ-032 field opsional No. WhatsApp, REQ-054 pemisahan form per kota, REQ-061 tombol Kembali, REQ-071 History Tracking, REQ-080 akses riwayat). Ini **dapat diterima** sebagai coverage yang cukup meskipun tidak "Full" secara ketat 2-sisi — tidak direkomendasikan menambah skenario negative buatan yang tidak punya dasar failure mode di spec.

### REQ dengan cakupan sangat tipis (1 skenario total)
- **REQ-061** (Tombol Kembali pada Isi Data Tracking): hanya 1 skenario (`TC-P-054`). Direkomendasikan menambah minimal 1 skenario edge (mis. "Kembali saat form berisi data belum tersimpan — apakah ada konfirmasi atau data hilang tanpa peringatan?") karena berpotensi risiko UX (kehilangan data) yang belum diuji.
- **REQ-055** (Pemilihan alamat & draft data): hanya 1 skenario (`TC-P-050`). Tidak ada skenario edge untuk kasus alamat dengan data pengiriman kosong/tidak lengkap.

---

## Penilaian Edge & Stress

**Kesimpulan: memadai (adequate)** untuk area berisiko tinggi yang disebutkan pada instruksi tugas:

1. **Validasi boundary** — sangat baik:
   - Ukuran foto: tepat 4 MB diterima (`TC-E-025`), 4 MB + 1 KB ditolak (`TC-E-026`), tepat 6 foto (`TC-E-024`), foto ke-7 ditolak (`TC-N-036`).
   - Pagination: tepat 20 data (`TC-E-002`), 21 data → halaman kedua 1 baris (`TC-E-003`).
   - Tanggal: 29 Februari tahun kabisat vs bukan kabisat (`TC-E-027`).
   - ETD Connecting: sama persis dengan ETA (`TC-E-020`, valid), 50 baris connecting dengan pelanggaran di baris terakhir (`TC-S-013`).
   - Panjang teks: keterangan 2000 karakter (`TC-E-042`) dan 10000 karakter (`TC-S-017`), No. Segel 1000 karakter (`TC-S-014`), filter ID Order 5000 karakter (`TC-S-004`).

2. **Matriks FCL/LCL (4 metode pengiriman)** — sangat baik: `Scenario Outline TC-E-035` menguji **seluruh 4 kombinasi** (Door-Door, Door-CY, CY-Door, CY-CY) × 2 dimensi (tampil armada muat, tampil opsi sopir bongkar) dalam satu tabel Examples — pendekatan tepat untuk matriks kombinatorial, konsisten dengan REQ-044/064/067 dan Assumption A-14.

3. **Editability per status** (REQ-076–079) — sangat baik: setiap field (nopol/armada FTL, nopol/armada FCL, No. Kontainer/Segel, jadwal kapal) diuji pada kondisi enabled (positive) **dan** disabled (negative) pada status yang tepat, plus edge `TC-E-039` (interaksi silang Edit vs Selesai Muat) dan `TC-E-040` (titik transisi tepat saat status berubah) — edge case krusial (boundary temporal) yang menguji "field terkunci **tepat setelah** status berpindah" alih-alih hanya kondisi statis.

4. **REQ-066 (aturan navigasi kritikal, ditekankan berulang di spec)** — diuji lintas **4 kategori sekaligus**: positive (`TC-P-058`), negative (`TC-N-046`), edge (`TC-E-031` data parsial tidak hilang, `TC-E-032` reject konfirmasi), stress (`TC-S-020` 30x navigasi bolak-balik). Ini adalah contoh baik dari pendekatan "risk-based testing" yang proporsional terhadap penekanan spec.

5. **Concurrency/race condition** — tercakup baik untuk area kritis: dua sesi menyimpan order sama (`TC-N-059`, `TC-S-011`), klik ganda Simpan (`TC-S-010`, `TC-S-018`), dua admin isi tracking bersamaan (`TC-S-019`).

**Catatan minor:** tidak ada skenario stress untuk **concurrency pada Edit Penugasan** (dua user mengedit penugasan yang sama secara bersamaan) — hanya ada untuk Tambah Penugasan (`TC-S-011`) dan Isi Data Tracking (`TC-S-019`). Ini kandidat tambahan opsional, bukan gap kritis karena pola race-condition serupa sudah dibuktikan di dua alur lain.

---

## Requirements Traceability Matrix

Kategori: P=positive, N=negative, E=edge, S=stress. Status: **Full** = memiliki ≥1 P dan ≥1 N; **Partial** = hanya salah satu sisi (P atau N) meski mungkin ada E/S.

| REQ | Deskripsi Singkat | Scenario IDs | Kategori | Status |
|---|---|---|---|---|
| REQ-001 | Akses penuh Shipper (kelola vendor) | TC-P-001, TC-N-004, TC-E-001 | P,N,E | Full |
| REQ-002 | Akses terbatas Shipper (non-kelola vendor) | TC-N-001, TC-N-002, TC-N-003, TC-E-001 | N,E | Partial (tanpa P) |
| REQ-003 | Akses penuh Vendor | TC-P-002 | P | Partial (tanpa N) |
| REQ-004 | Paginasi default 20/halaman | TC-P-004, TC-P-005, TC-N-006, TC-E-002, TC-E-003, TC-S-001, TC-S-002, TC-S-003, TC-S-006 | P,N,E,S | Full |
| REQ-005 | Urutan data terbaru di atas | TC-P-006, TC-E-004, TC-S-002 | P,E,S | Partial (tanpa N) |
| REQ-006 | Kolom tabel (4 kolom) | TC-P-007, TC-P-011, TC-E-005 | P,E | Partial (tanpa N) |
| REQ-007 | Action menu (matriks jenis × status, revisi 2026-12-02) | TC-P-002, TC-P-008, TC-P-009, TC-P-012, TC-N-002, TC-E-052 | P,N,E | Full |
| REQ-008 | Tombol Tambah Penugasan | TC-P-010 | P | Partial (tanpa N) |
| REQ-009 | Filter ID Order | TC-P-013, TC-N-007, TC-N-009, TC-E-008, TC-S-004 | P,N,E,S | Full |
| REQ-010 | Filter Jenis Shipment | TC-P-021, TC-N-008 | P,N | Full |
| REQ-011 | Filter Kota Asal | TC-P-014, TC-N-011 | P,N | Full |
| REQ-012 | Filter Kota Tujuan | TC-P-021, TC-N-011 | P,N | Full |
| REQ-013 | Filter Nopol/No. Kontainer | TC-P-015, TC-N-008, TC-E-009 | P,N,E | Full |
| REQ-014 | Filter Sopir | TC-P-016, TC-N-010, TC-E-008 | P,N,E | Full |
| REQ-015 | Filter Tahap Pengiriman | TC-P-017, TC-N-013, TC-E-006, TC-E-007 | P,N,E | Full |
| REQ-016 | Filter Status | TC-P-011, TC-P-018, TC-N-012, TC-E-006, TC-E-012 | P,N,E | Full |
| REQ-017 | Default filter kosong | TC-P-019, TC-P-022 | P | Partial (tanpa N) |
| REQ-018 | Tombol Reset | TC-P-020, TC-E-010 | P,E | Partial (tanpa N) |
| REQ-019 | Tombol Terapkan (AND) | TC-P-021, TC-P-022, TC-N-008, TC-S-005, TC-S-006 | P,N,S | Full |
| REQ-020 | Status "Belum Berangkat" | TC-P-023, TC-N-015 | P,N | Full |
| REQ-021 | Status "Dalam Perjalanan" | TC-P-024, TC-N-014 | P,N | Full |
| REQ-022 | Status "Selesai" | TC-P-025, TC-N-014, TC-E-011 | P,N,E | Full |
| REQ-023 | Pemilihan order wajib | TC-P-026, TC-N-016 | P,N | Full |
| REQ-024 | Hanya order belum ditugaskan | TC-P-027, TC-N-017, TC-N-059, TC-S-009, TC-S-011 | P,N,S | Full |
| REQ-025 | Search bar order (ID/Kota) | TC-P-028, TC-E-014, TC-S-009 | P,E,S | Partial (tanpa N) |
| REQ-026 | Single selection order | TC-P-029, TC-E-015 | P,E | Partial (tanpa N) |
| REQ-027 | Auto-draft read-only | TC-P-026, TC-P-030, TC-N-018 | P,N | Full |
| REQ-028 | Prefix "Kota"/"Kab." | TC-P-007, TC-P-030, TC-E-013 | P,E | Partial (tanpa N) |
| REQ-029 | Jumlah card = jumlah armada/kontainer | TC-P-031, TC-E-015, TC-E-016, TC-E-023, TC-S-007, TC-S-012 | P,E,S | Partial (tanpa N) |
| REQ-030 | Card tunggal LTL/LCL | TC-P-032, TC-P-033, TC-E-023 | P,E | Partial (tanpa N) |
| REQ-031 | Metode "Pilih Dari Master" | TC-P-034, TC-E-017, TC-S-008 | P,E,S | Partial (tanpa N) |
| REQ-032 | Metode "Isi Data Manual" (WA opsional) | TC-P-035, TC-P-040, TC-E-017, TC-E-018, TC-E-019 | P,E | Partial (tanpa N) |
| REQ-033 | Filter armada master sesuai jenis order | TC-P-036, TC-N-022 | P,N | Full |
| REQ-034 | Validasi field required (helper error) | TC-N-019, TC-N-056 | N | Partial (tanpa P) — **gap, lihat rekomendasi** |
| REQ-035 | Tombol Batal + alert konfirmasi | TC-P-037, TC-N-020, TC-E-032 | P,N,E | Full |
| REQ-036 | Tombol Simpan + dialog konfirmasi | TC-P-026, TC-P-038, TC-N-021, TC-S-010 | P,N,S | Full |
| REQ-037 | Field No. Polisi required (FTL/LTL) | TC-P-039, TC-P-040, TC-N-023 | P,N | Full |
| REQ-038 | Field Sopir required (FTL/LTL) | TC-P-039, TC-P-040, TC-N-024 | P,N | Full |
| REQ-039 | No. Kontainer required | TC-P-041, TC-N-025, TC-S-012 | P,N,S | Full |
| REQ-040 | No. Segel required | TC-P-041, TC-N-026, TC-S-014 | P,N,S | Full |
| REQ-041 | Armada Muat required | TC-P-041, TC-N-027 | P,N | Full |
| REQ-042 | Sopir Muat required | TC-P-041, TC-N-028 | P,N | Full |
| REQ-043 | Jadwal Kapal required | TC-P-041, TC-N-029 | P,N | Full |
| REQ-044 | Pengecualian CY-Door/CY-CY | TC-P-043, TC-P-044, TC-P-045, TC-N-033, TC-E-035 | P,N,E | Full |
| REQ-045 | Jadwal kapal bukan per-kontainer | TC-P-041, TC-P-046 | P | Partial (tanpa N) |
| REQ-046 | Jenis Jadwal Kapal wajib | TC-P-042, TC-N-030 | P,N | Full |
| REQ-047 | Aturan Direct (tanpa connecting) | TC-P-041, TC-N-031, TC-E-022 | P,N,E | Full |
| REQ-048 | Aturan Connecting (multi-baris) | TC-P-042, TC-E-021, TC-E-022, TC-S-013 | P,E,S | Partial (tanpa N) |
| REQ-049 | Validasi ETD Connecting ≤ ETA | TC-N-032, TC-E-020, TC-E-021, TC-S-013 | N,E,S | Partial (tanpa P) — **gap, lihat rekomendasi** |
| REQ-050 | Kanal pengisian tracking (web only) | TC-P-003, TC-N-005, TC-S-019 | P,N,S | Full |
| REQ-051 | Cakupan update (Selesai Muat/Bongkar) | TC-P-048, TC-N-014 | P,N | Full |
| REQ-052 | Dampak ke status | TC-P-024 | P | Partial (tanpa N) |
| REQ-053 | Informasi order read-only | TC-P-047, TC-N-039 | P,N | Full |
| REQ-054 | Form terpisah per kota drop | TC-P-049, TC-E-029, TC-S-016 | P,E,S | Partial (tanpa N) |
| REQ-055 | Pemilihan alamat & draft data | TC-P-050 | P | Partial (tanpa N) — cakupan tipis |
| REQ-056 | Tanggal selesai muat/bongkar (format) | TC-P-051, TC-N-034, TC-N-040, TC-E-027 | P,N,E | Full |
| REQ-057 | Field foto (required, max 6, 4MB, JPG/PNG) | TC-P-052, TC-N-035, TC-N-038, TC-N-060, TC-E-024, TC-E-025, TC-E-028, TC-S-015 | P,N,E,S | Full |
| REQ-058 | Alert batas foto | TC-N-036, TC-N-037, TC-E-025, TC-E-026 | N,E | Partial (tanpa P) — **gap, lihat rekomendasi** |
| REQ-059 | Field keterangan opsional | TC-P-052, TC-E-042, TC-S-017 | P,E,S | Partial (tanpa N) |
| REQ-060 | Tombol Simpan tracking (lanjut tahap) | TC-P-053, TC-E-030, TC-S-018, TC-S-019, TC-S-023 | P,E,S | Partial (tanpa N) |
| REQ-061 | Tombol Kembali (tracking) | TC-P-054 | P | Partial (tanpa N) — cakupan tipis |
| REQ-062 | Auto-minimize kota selesai | TC-P-053, TC-E-029, TC-E-030, TC-S-016 | P,E,S | Partial (tanpa N) |
| REQ-063 | Ubah No. Kontainer/Segel saat Selesai Muat | TC-P-055, TC-N-041, TC-E-039 | P,N,E | Full |
| REQ-064 | Penugasan Sopir Bongkar (CY-Door/Door-Door) | TC-P-056, TC-P-057, TC-P-060, TC-N-044, TC-N-045, TC-N-047, TC-E-033, TC-E-034, TC-E-035 | P,N,E | Full |
| REQ-065 | Metode pengisian sopir bongkar | TC-P-056, TC-P-057, TC-N-061 | P,N | Full |
| REQ-065a | Penentuan Mode Penugasan (tetap sejak Tambah Penugasan) | TC-N-061 | N | Partial (tanpa P) |
| REQ-065b | Metode pengisian saat Mode "Tugaskan Ke Pengurus" | TC-P-057 | P | Partial (tanpa N) |
| REQ-065c | Metode pengisian saat Mode "Tugaskan Ke Sopir" | TC-N-061 | N | Partial (tanpa P) |
| REQ-066 | Navigasi Batal sopir bongkar (kritikal) | TC-P-058, TC-N-046, TC-E-031, TC-E-032, TC-S-020 | P,N,E,S | Full |
| REQ-067 | Pengecualian Door-CY/CY-CY (sopir bongkar) | TC-N-042, TC-N-043, TC-E-035 | N,E | Partial (tanpa P) — **gap, lihat rekomendasi** |
| REQ-068 | Halaman Detail per ID Order | TC-P-059, TC-N-048, TC-N-050 | P,N | Full |
| REQ-069 | Bagian "Detail Data Order" | TC-P-059, TC-P-060, TC-N-049 | P,N | Full |
| REQ-070 | Bagian "Informasi Penugasan" | TC-P-059, TC-P-060 | P | Partial (tanpa N) |
| REQ-071 | Bagian "History Tracking" | TC-P-059, TC-E-036, TC-S-024 | P,E,S | Partial (tanpa N) |
| REQ-072 | Pop-up Riwayat Penugasan | TC-P-061, TC-N-051, TC-E-037, TC-E-041, TC-S-021 | P,N,E,S | Full |
| REQ-073 | Isi pop-up (tanggal/armada/sopir) | TC-P-061, TC-S-021 | P,S | Partial (tanpa N) |
| REQ-074 | Tampilan perubahan parsial (strip "-") | TC-P-062, TC-E-005, TC-E-038 | P,E | Partial (tanpa N) |
| REQ-075 | Bagian "Informasi Order" pada Edit | TC-P-064, TC-P-065, TC-N-056, TC-N-057 | P,N | Full |
| REQ-076 | Editability FTL/LTL sampai Selesai Muat | TC-P-066, TC-N-052, TC-N-058, TC-E-040, TC-S-022 | P,N,E,S | Full |
| REQ-077 | Editability nopol/armada FCL/LCL | TC-P-067, TC-N-053, TC-E-040 | P,N,E | Full |
| REQ-078 | Editability No. Kontainer & No. Segel | TC-P-068, TC-N-054, TC-E-039 | P,N,E | Full |
| REQ-079 | Editability Jadwal Kapal | TC-P-069, TC-N-055, TC-N-058, TC-E-040 | P,N,E | Full |
| REQ-080 | Akses Riwayat Perubahan dari daftar | TC-P-063, TC-S-022 | P,S | Partial (tanpa N) |

**Ringkasan status:** Full = 48/83 (57.83%), Partial = 35/83 (42.17%), None = 0/83 (0%). (Angka diperbarui pada addendum 2026-09-18 setelah penambahan REQ-065a..c dan penutupan gap negative REQ-065 — lihat bagian Addendum.)

---

## Catatan untuk BA/QA

1. **Prioritas tindak lanjut (High):** tambahkan/tag ulang 5 skenario untuk menutup gap REQ-002, REQ-034, REQ-049, REQ-058, REQ-067 (lihat tabel "Coverage Gap"). Ini adalah requirement bertipe validasi/blokir yang idealnya memiliki bukti dua sisi eksplisit.
2. **Prioritas tindak lanjut (Medium):** tambahkan minimal 1 skenario `@screen-145` untuk kelengkapan dokumentasi UI Inventory, dan pertimbangkan menambah skenario untuk REQ-061 (kehilangan data saat klik Kembali) serta REQ-055 (alamat dengan data tidak lengkap) karena keduanya saat ini hanya memiliki 1 skenario total.
3. **Konsisten dengan Assumptions Log** — reviewer mengonfirmasi bahwa keputusan AUTO MODE pada analysis.md (A-01/D-02 status ganda, D-04 menu tambahan, D-09 field Tanggal Permintaan Bongkar, D-10 dua entry point sopir bongkar) telah **diterjemahkan dengan tepat** ke dalam skenario Gherkin, termasuk penggunaan pola regex status (`Belum Berangkat|Menunggu Proses`, dst.) secara konsisten di seluruh 195 skenario yang relevan.
4. **Tidak diperlukan penghapusan skenario** — dedup review tidak menemukan duplikat murni; 3 pasangan overlap yang ditemukan memberi nilai tambah traceability/boundary dan direkomendasikan tetap dipertahankan.
5. **REQ-066 (aturan navigasi kritikal)** adalah contoh praktik baik: diuji di 4 kategori sekaligus sesuai penekanan berulang pada spec sumber — pola ini dapat dijadikan acuan untuk requirement kritikal lain di modul mendatang.
6. Sebelum eksekusi, pastikan tim automation mengonfirmasi selector `data-testid` usulan untuk halaman **Isi Data Tracking** (tag `@screen-isi-data-tracking`) karena halaman ini tidak memiliki mockup sama sekali (D-17) — seluruh 61+ skenario yang menyentuh halaman ini bergantung pada selector asumsi yang perlu divalidasi terhadap implementasi aktual sebelum dijadikan automated test yang stabil.

---

## Addendum — 2026-09-18

Aturan bisnis tambahan diterima dari user/BA terkait **Penugasan Sopir Bongkar FCL**, yang sebelumnya berstatus asumsi/perlu konfirmasi pada review 2026-08-29 (lihat D-12 dan catatan `perlu konfirmasi` pada layar 140 di `analysis.md`):

1. Mode Penugasan (`Tugaskan Ke Pengurus` / `Tugaskan Ke Sopir`) ditentukan sekali saat **pertama kali Tambah Penugasan** dan tetap berlaku untuk penugasan tsb, termasuk pada Penugasan Sopir Bongkar → dituangkan sebagai **REQ-065a**.
2. Mode `Tugaskan Ke Pengurus` → metode pengisian Armada/Sopir Bongkar bisa **Pilih Dari Master** dan **Isi Data Manual** → **REQ-065b**.
3. Mode `Tugaskan Ke Sopir` → metode pengisian hanya **Pilih Dari Master** (Isi Data Manual dinonaktifkan) → **REQ-065c**.

Dampak terhadap dokumen:
- `analysis.md`: REQ-065a/b/c ditambahkan pada section I; D-12 diperbarui dari "nilai enum tidak diketahui" menjadi dikonfirmasi; catatan radio "Isi Data Manual" redup pada layar 140 diubah dari "perlu konfirmasi" menjadi "dikonfirmasi sesuai REQ-065c"; baris pemetaan layar 140 diperbarui.
- `scenarios.json` & `.feature`: skenario baru **TC-N-061** (negative, `@REQ-065a @REQ-065c`) ditambahkan untuk menegaskan Isi Data Manual disabled saat Mode = Tugaskan Ke Sopir; **TC-P-057** diperbarui (precondition eksplisit Mode = Tugaskan Ke Pengurus, requirement `REQ-065b` ditambahkan, notes diperbarui) karena skenario ini hanya valid untuk mode tsb.
- Coverage: gap negative pada **REQ-065** (sebelumnya "Partial (tanpa N)") **tertutup** menjadi **Full** berkat TC-N-061. REQ-065a/b/c baru masing-masing Partial (satu sisi) — konsisten dengan pola "thin-but-acceptable" pada requirement bertipe kondisional serupa (REQ-031/032) dan tidak dianggap gap mendesak.
- Statistik pada bagian Ringkasan Eksekutif & RTM di atas telah disesuaikan (80→83 REQ, 195→196 skenario, 60→61 negative). Bagian lain dari review 2026-08-29 (Duplikasi, Penilaian Edge & Stress, Coverage Gap selain REQ-065) **tidak** diaudit ulang secara menyeluruh pada addendum ini dan tetap merepresentasikan kondisi 2026-08-29.

## Addendum — 2026-09-19

User/BA mengonfirmasi eksplisit bahwa REQ-065a/b/c (Mode Penugasan menentukan metode pengisian Armada/Sopir Bongkar) **berlaku sama untuk order LCL**, bukan cuma FCL — konsisten dengan cakupan section I `analysis.md` ("Isi Data Tracking — Ketentuan Khusus FCL / LCL") yang memang mencakup keduanya sejak awal.

- `analysis.md`: Deskripsi REQ-065a/b/c ditambah frasa eksplisit "Berlaku untuk FCL maupun LCL"; D-12 mendapat catatan "Update 2 (2026-09-19)"; catatan perilaku layar 140 ditambah keterangan bahwa rule ini identik utk halaman Penugasan Sopir Bongkar LCL meski tidak ada mockup terpisah.
- **Gap coverage yang diketahui, BELUM ditutup**: seluruh skenario tertulis untuk REQ-064 s.d. REQ-067 dan REQ-065a/b/c (`TC-P-056`, `TC-P-057`, `TC-N-042/043/044/045/047/061`, `TC-E-033/034/035`, `TC-S-020`) memakai precondition order **FCL saja** — TIDAK ADA satu pun skenario dengan precondition LCL untuk area Penugasan Sopir Bongkar. `TC-P-057`/`TC-N-061` sudah diberi catatan (`notes`) yang menyebutkan applicability LCL, tapi ini BUKAN pengganti skenario nyata — status REQ tetap dihitung berdasarkan bukti FCL saja.
- Tidak ditambahkan skenario LCL baru pada addendum ini karena belum ada verifikasi langsung terhadap layar Penugasan Sopir Bongkar varian LCL (selector/field bisa saja sedikit berbeda, mis. label `Jenis Pengiriman`) — menambah skenario tanpa bukti berisiko mengarang perilaku. Rekomendasi: jalankan 1 order LCL (Metode Pengiriman Door to Door) melalui Tambah Penugasan → Penugasan Sopir Bongkar dengan kedua Mode Penugasan (kalau tersedia) sebelum menuliskan skenario LCL definitif.
- Statistik Ringkasan Eksekutif & RTM **tidak berubah** pada addendum ini (tidak ada skenario ditambah/dihapus).

## Addendum — 2026-11-27

Improvement **"Simpan Parsial Penugasan Tracking"** (FTL/FCL) sudah live dan diverifikasi di staging 2026-11-25 s.d. 2026-11-27; ground truth yang dikonfirmasi user: `artifacts/partial-save/GROUND-TRUTH.md`. Tiket bug-candidate: `shared/tickets/2026-11-26-simpan-parsial-penugasan.md`. Keputusan user dicatat di `shared/decisions.md` (entri 2026-11-27).

### Ringkasan perubahan

**REQ direvisi (ID tetap, ditandai "(revisi 2026-11-27)" / catatan 2026-11-27 di `analysis.md`):**
- REQ-024 — Pilih Order kini menampilkan order yang penugasannya **belum lengkap** (order parsial tetap tampil; teks opsi = total unit).
- REQ-029 — card hanya untuk unit **sisa**, penomoran mengikuti nomor asli.
- REQ-035 — Batal = `confirm()` native "Perubahan akan hilang. Yakin ingin membatalkan?"; assignment yang sudah tersimpan tetap ada.
- REQ-036 — Simpan per card + Simpan Semua (FTL/FCL ≥ 2 unit) / Simpan (1 unit); dialog "Konfirmasi Penugasan" (Periksa Kembali / Simpan) sebelum simpan; pop-up "Penugasan Berhasil"; **tanpa toast**.
- REQ-043, REQ-045, REQ-046, REQ-049 — FCL: jadwal kapal di atas, gating card, jadwal tersimpan pada simpan pertama, error ETD Connecting inline langsung ("ETD Connecting maksimal Tiba (ETA)").
- Catatan saja: REQ-020 (status per assignment), REQ-032/REQ-042 (rujuk REQ-100, PARSIAL-04), REQ-033 (bug-candidate PARSIAL-01, REQ tetap), REQ-065a (Mode Penugasan tergantung entitlement).

**REQ baru — section M (REQ-081 s.d. REQ-101, 21 REQ):** REQ-081 Simpan per card · REQ-082 Simpan Semua · REQ-083 Visibilitas Simpan per card & footer · REQ-084 Card tersimpan hilang · REQ-085 Pop-up parsial vs final · REQ-086 Teks jumlah pop-up · REQ-087 Esc/klik luar pop-up · REQ-088 FCL jadwal di atas & gating card · REQ-089 Card tersembunyi lagi saat jadwal dikosongkan · REQ-090 Jadwal read-only setelah simpan pertama · REQ-091 Perubahan jadwal via Edit tercermin · REQ-092 FCL CY to Door/CY to CY simpan parsial · REQ-093 Status "Ditugaskan" & 1 baris per assignment · REQ-094 Mode Penugasan — tenant OMS-only · REQ-095 Mode Penugasan — tenant OMS+TMS · REQ-096 Mode — sopir manual · REQ-097 Mode — FCL CY to Door · REQ-098 Banner PIC (FCL) · REQ-099 Validasi duplikasi armada/sopir · REQ-100 Label Sopir Muat manual FCL · REQ-101 Label tombol pop-up parsial FCL.

**Dokumen analysis lain:** UF-02/UF-03 direvisi, UF-07 (Simpan Parsial) baru; UI Inventory SP-FTL, SP-FCL (termasuk jadwal read-only), SP-KONF, SP-OK + baris Pemetaan Layar → REQ; Assumptions Log D-21 s.d. D-28 (D-22 mengoreksi D-20: Closing Time live = tanggal + jam).

**Skenario diubah (42):** TC-P-023, 026, 027, 031, 035, 036, 037, 038, 039, 040, 041, 042, 043, 044, 045, 046 · TC-N-017, 020, 021, 022, 025, 026, 027, 028, 029, 030, 032, 033, 059 · TC-E-017, 018, 019, 020, 021, 022, 035 · TC-S-007, 010, 011, 012, 013, 014 (catatan: TC-P-036 & TC-N-022 hanya `notes`). Perubahan utama: ekspektasi toast "tersimpan" → pop-up "Penugasan Berhasil"; tombol "Ya"/"Tidak" → "Simpan"/"Periksa Kembali" pada dialog "Konfirmasi Penugasan"; Batal → `confirm()` native; FCL mengisi jadwal dulu lalu Simpan per card / Simpan Semua; TC-N-029/030 kini menguji gating (card tersembunyi + Simpan Semua disabled), TC-E-022 kini "Direct↔Connecting tidak menghapus isian connecting". Judul JSON skenario yang diubah disinkronkan dengan `.feature`.

**Skenario baru (44):** TC-P-070..089 (20), TC-N-062..074 (13), TC-E-043..051 (9), TC-S-025..026 (2).

**Total skenario: 196 → 240** (positive 69→89, negative 61→74, edge 42→51, stress 24→26). Total REQ: 83 → 104.

### RTM — REQ baru (REQ-081 s.d. REQ-101)

| REQ | Deskripsi Singkat | Scenario IDs | Kategori | Status |
|---|---|---|---|---|
| REQ-081 | Simpan per card | TC-P-070, TC-P-078, TC-P-081, TC-P-084, TC-N-059, TC-N-062, TC-N-063, TC-N-065, TC-N-073, TC-S-025, TC-S-026 | P,N,S | Full |
| REQ-082 | Simpan Semua (all-or-nothing) | TC-P-072, TC-P-082, TC-N-064, TC-N-072, TC-E-048, TC-S-007 | P,N,E,S | Full |
| REQ-083 | Visibilitas Simpan per card & footer | TC-P-074, TC-P-088, TC-N-074, TC-E-050 | P,N,E | Full |
| REQ-084 | Card tersimpan hilang / masuk ulang card sisa | TC-P-071, TC-P-073, TC-P-078, TC-E-047, TC-S-025 | P,E,S | Partial (tanpa N) |
| REQ-085 | Pop-up parsial vs final | TC-P-070, TC-P-071, TC-P-072, TC-P-074, TC-P-075, TC-P-086, TC-P-088, TC-S-025 | P,S | Partial (tanpa N) |
| REQ-086 | Teks jumlah pop-up | TC-P-070, TC-P-072, TC-P-082, TC-E-048, TC-E-049 | P,E | Partial (tanpa N) |
| REQ-087 | Esc / klik luar pop-up | TC-E-043, TC-E-044 | E | Partial (edge saja) |
| REQ-088 | FCL jadwal di atas & gating card | TC-P-076, TC-P-077, TC-N-029, TC-N-030, TC-N-066, TC-E-045 | P,N,E | Full |
| REQ-089 | Card tersembunyi lagi saat jadwal dikosongkan | TC-E-022, TC-E-045 | E | Partial (edge saja) |
| REQ-090 | Jadwal read-only setelah simpan pertama | TC-P-078, TC-P-079, TC-N-067 | P,N | Full |
| REQ-091 | Perubahan jadwal via Edit tercermin | TC-P-080 | P | Partial — cakupan tipis |
| REQ-092 | FCL CY to Door/CY to CY simpan parsial | TC-P-081 | P | Partial — cakupan tipis |
| REQ-093 | Status Ditugaskan & 1 baris per assignment | TC-P-075 | P | Partial — cakupan tipis |
| REQ-094 | Mode Penugasan — OMS-only disembunyikan | TC-N-068 | N | Partial (blocked selama tenant ber-TMS) |
| REQ-095 | Mode Penugasan — OMS+TMS, default Sopir, per card | TC-P-083, TC-P-084, TC-P-089 | P | Partial (tanpa N) |
| REQ-096 | Mode — sopir manual → Pengurus terkunci | TC-N-069 | N | Partial (tanpa P) |
| REQ-097 | Mode — FCL CY to Door → Pengurus terkunci | TC-N-070 | N | Partial (tanpa P) |
| REQ-098 | Banner PIC hanya FCL (PARSIAL-06) | TC-P-085, TC-N-071 | P,N | Full |
| REQ-099 | Validasi duplikasi armada/sopir (PARSIAL-02) | TC-N-072, TC-N-073, TC-E-051 | N,E | Partial (tanpa P) |
| REQ-100 | Label Sopir Muat manual FCL (PARSIAL-04) | TC-P-087 | P | Partial — cakupan tipis |
| REQ-101 | Label tombol pop-up parsial FCL (PARSIAL-03) | TC-P-086 | P | Partial — cakupan tipis |

**RTM REQ direvisi (setelah addendum):**

| REQ | Scenario IDs | Kategori | Status |
|---|---|---|---|
| REQ-024 | TC-P-027, TC-P-073, TC-N-017, TC-N-059, TC-E-046, TC-S-009, TC-S-011 | P,N,E,S | Full |
| REQ-029 | TC-P-031, TC-P-071, TC-P-073, TC-E-015, TC-E-016, TC-E-023, TC-E-047, TC-S-007, TC-S-012 | P,E,S | Partial (tanpa N) |
| REQ-033 | TC-P-036, TC-N-022, TC-E-049, TC-S-008 | P,N,E,S | Full (bug-candidate PARSIAL-01) |
| REQ-035 | TC-P-037, TC-N-020, TC-E-032, TC-E-046 | P,N,E | Full |
| REQ-036 | TC-P-026, TC-P-038, TC-P-070, TC-N-021, TC-N-065, TC-S-010, TC-S-026 | P,N,S | Full |
| REQ-043 | TC-P-041, TC-P-076, TC-N-029, TC-N-066, TC-E-050 | P,N,E | Full |
| REQ-045 | TC-P-041, TC-P-046, TC-P-078 | P | Partial (tanpa N) |
| REQ-046 | TC-P-042, TC-P-076, TC-N-030 | P,N | Full |
| REQ-049 | TC-N-032, TC-E-020, TC-E-021, TC-S-013 | N,E,S | Partial (tanpa P) — gap lama tetap |

**Ringkasan status (setelah addendum):** REQ baru Full = 6/21, Partial = 15/21. Keseluruhan modul (dengan basis 48/83 Full pada addendum 2026-09-18; tidak ada REQ lama yang berubah status) → **Full = 54/104 (51.9%)**, **Partial = 50/104 (48.1%)**, None = 0.

### Bug-candidate PARSIAL (tiket sudah diserahkan ke developer)

| ID | Ringkas | REQ | Skenario (expected = perilaku benar) |
|---|---|---|---|
| PARSIAL-01 | Dropdown master armada tidak difilter jenis armada order; teks pop-up ikut memakai jenis armada master | REQ-033, REQ-086 | TC-P-036, TC-N-022, TC-E-049 |
| PARSIAL-02 | Tidak ada validasi duplikasi armada/sopir (dalam order; lintas order menunggu PO) | REQ-099 | TC-N-072, TC-N-073 (dalam order); TC-E-051 (lintas order — observasi) |
| PARSIAL-03 | Tombol pop-up parsial FCL "Tugaskan Armada Lain" (seharusnya "Tugaskan Kontainer Lain") | REQ-101 | TC-P-086 |
| PARSIAL-04 | Sopir Muat manual FCL: kolom WA tanpa label "No. WhatsApp (opsional)", placeholder nama "Nama Sopir" | REQ-100 (REQ-032/042) | TC-P-087 |
| PARSIAL-06 | Banner PIC kurang spasi ("Muatdan", "menuPenugasan") | REQ-098 | TC-P-085 |

PARSIAL-05 (ETD/ETA tanpa jam) **dibatalkan** — tanggal saja adalah perilaku benar (D-22). Saat eksekusi, skenario di atas yang gagal karena perilaku live = tiket ditandai `bug-candidate` dengan rujukan ID PARSIAL, bukan failed tanpa keterangan.

### Gap & catatan tersisa

1. **Duplikasi lintas order (PARSIAL-02 kasus B) menunggu keputusan PO** — TC-E-051 belum punya expected; verdict `skipped` sampai PO memutuskan.
2. **Entitlement tenant:** staging per 2026-11-27 = `["TMS","OMS"]` (dibiarkan, keputusan user). TC-N-068 (OMS-only) **blocked** sampai ada tenant OMS-only; skenario Mode Penugasan lain (TC-P-083/084/085/089, TC-N-069/070/071) blocked bila tenant kembali OMS-only. Jangan mengubah entitlement tenant untuk test.
3. **Data uji:** seluruh order ground truth §9 sudah ditugaskan penuh → setiap run butuh order baru (FTL 1/2/3 armada, FCL D2D 2 kontainer Direct & Connecting, FCL CY to Door 2 kontainer). TC-S-007/TC-S-025 butuh order 20 armada (stress, hanya atas permintaan eksplisit).
4. ~~Asumsi D-27~~ — **dikoreksi 2026-12-02**: footer "Simpan" order 1 unit = dialog → toast "Penugasan berhasil dibuat" + redirect, tanpa pop-up (lihat Addendum 2026-12-02).
5. ~~Tidak diverifikasi live~~ — **terverifikasi 2026-12-02** (CY to CY, default Jenis Jadwal Kapal, klik ganda, form basi 409, data connecting saat Direct); sisa yang belum terverifikasi: race murni dua sesi persis bersamaan.
6. **Cakupan tipis (1 skenario):** REQ-091, REQ-092, REQ-093, REQ-100, REQ-101; REQ-094/096/097 hanya sisi negative.
7. **LTL/LCL:** tidak berubah; hanya TC-N-074 (LTL) dan TC-E-050 (LCL) yang memastikan layout lama tidak ikut berubah.
8. **Pre-existing — SUDAH DIPERBAIKI 2026-12-02:** 65 skenario lama dengan `title` JSON ≠ judul `.feature` disinkronkan (judul `.feature` dijadikan acuan); TC-P-003 diseragamkan ke REQ-050 (aktornya Pengurus/Admin, bukan Vendor).
9. **Menu Aksi baris daftar — SUDAH DIREVISI 2026-12-02:** REQ-007 dan D-04 mengikuti perilaku live (matriks jenis × status); TC-P-002/008/009/012 diperbarui, TC-E-052 baru (baris Selesai = 3 opsi).

### Validasi addendum
- `scenarios.json` valid JSON (array top-level, 241 objek; format satu objek per baris dipertahankan).
- Konsistensi ID `.feature` ↔ JSON dua arah: 241 = 241, tidak ada ID yatim di salah satu file, tidak ada duplikat. Untuk 44 skenario baru dan 42 skenario yang diubah, id/judul/kategori/priority/requirements identik di kedua file.

## Addendum — 2026-12-02 (perapian dokumen)

- REQ-007 direvisi: isi menu Aksi bergantung jenis order dan status (verifikasi live 20 baris). Skenario diubah: TC-P-002, TC-P-008, TC-P-009, TC-P-012. Skenario baru: TC-E-052 (baris Selesai = 3 opsi).
- 65 judul JSON disinkronkan ke judul `.feature`; TC-P-003 requirements = REQ-050.
- Total skenario: 240 → **241** (edge 51 → 52). Validasi: JSON valid; ID `.feature` ↔ JSON 241 = 241, tanpa duplikat; judul identik di kedua file.

## Addendum — 2026-12-02 (verifikasi live lanjutan)

Koreksi dokumen berdasarkan verifikasi live staging 2026-12-02 (sudah dikonfirmasi lewat uji). Mengoreksi asumsi/ketidakpastian pada Addendum 2026-11-27.

### Temuan yang diterapkan
1. **Order 1 unit (FTL 1 armada / FCL 1 kontainer, footer Batal/Simpan):** Simpan → dialog "Konfirmasi Penugasan" → toast hijau "Penugasan berhasil dibuat" → redirect ke `/penugasan-tracking`; **tidak ada** pop-up "Penugasan Berhasil"; `orderKapal` FCL tetap terkirim. D-27 dikoreksi; REQ-036/083/085 diperbarui.
2. **Jenis Armada (baru):** isian manual Armada (FTL) / Armada Muat (FCL) punya dropdown wajib "Jenis Armada"; kosong → error inline "Jenis Armada harus diisi" (REQ-032/037/041, D-29).
3. **Klik ganda cepat** pada Simpan di dialog: 1 POST 201, 1 assignment (TC-S-026, TC-S-010 terverifikasi).
4. **Form basi / order sudah penuh:** HTTP 409 `ORDER_ALREADY_ASSIGNED`, toast merah "Seluruh armada/kontainer pada order ini sudah ditugaskan", tetap di halaman, tanpa pop-up (TC-N-059). Kapasitas tersisa + armada/sopir sama di dua sesi → keduanya 201 = PARSIAL-02 (TC-E-053; REQ-099, D-28).
5. **Jenis Jadwal Kapal default Direct**; Direct/Connecting = button (bukan radio) (REQ-088, D-30). TC-N-030 diubah.
6. **TC-E-022:** kembali ke Direct → baris connecting disembunyikan, POST `orderKapal` berisi `jenisJadwal` DIRECT tanpa `kapalConnecting`; pilih Connecting lagi → isian lama masih ada.
7. **CY to CY** terverifikasi sama dengan CY to Door (info teks CY TO CY, simpan parsial + Simpan Semua, penguncian Mode Penugasan, banner PIC) — keterangan "tidak diverifikasi" dihapus dari REQ-092/097.
8. **Selector nyata:** jadwal FCL tanpa label (placeholder `Masukkan Nama Kapal`/`Masukkan Voyage`, button `Pilih Pelayaran`, trigger tanggal `dd/mm/yyyy hh:mm` / `dd/mm/yyyy`); radio Pilih Dari Master/Isi Data Manual = role radio; Mode Penugasan = button; Aksi baris = `button[title="Aksi"]:visible`; No. Kontainer/Segel via placeholder. UI Inventory SP-FTL/SP-FCL dan selectorHint semua skenario diperbarui.

### Skenario
- **Diubah:** TC-P-023, 026, 035, 038, 039, 040, 043, 044, 088 · TC-N-030, 059, 070 · TC-E-017, 018, 019, 022, 049 · TC-S-010, 011, 026; selectorHint diperbarui di seluruh skenario terkait. TC-P-026 dan TC-P-088 berganti judul (JSON = `.feature`).
- **Baru (5):** TC-P-090 (FCL 1 kontainer: toast + redirect), TC-P-091 (CY to CY parsial + Simpan Semua), TC-N-075 (Jenis Armada kosong FTL), TC-N-076 (Jenis Armada kosong FCL Armada Muat), TC-E-053 (kapasitas tersisa dua sesi armada/sopir sama; PARSIAL-02).
- **Total: 241 → 246** (positive 89→91, negative 74→76, edge 52→53, stress 26).

### RTM — perubahan
| REQ | Scenario IDs baru | Catatan |
|---|---|---|
| REQ-083 | TC-P-090 | 1 unit FCL |
| REQ-085 | TC-P-090 (kontras: tanpa pop-up) | pengecualian 1 unit |
| REQ-088 | TC-P-090, TC-N-030 (diubah) | default Direct |
| REQ-092 | TC-P-091 | CY to CY terverifikasi |
| REQ-097 | TC-N-070 (Outline CY to Door + CY to CY) | |
| REQ-037 / REQ-041 / REQ-032 / REQ-034 | TC-N-075, TC-N-076 | Jenis Armada wajib |
| REQ-099 | TC-E-053 | PARSIAL-02 kapasitas tersisa |

Status REQ-092 (P) tetap Partial; REQ-037/041 tetap Full; REQ-099 tetap Partial (tanpa P). Full = 54/104 tidak berubah.

### Masih tidak terverifikasi
- Race murni: dua sesi menyimpan pada saat yang persis sama (hanya form basi berurutan yang terverifikasi).
- Duplikasi lintas order (PARSIAL-02 kasus B) tetap menunggu keputusan PO (TC-E-051).
- Mode Penugasan pada tenant OMS-only (TC-N-068) blocked selama tenant `["TMS","OMS"]`.

### Validasi addendum
`scenarios.json` valid (array, 246 objek); ID `.feature` ↔ JSON 246 = 246 dua arah, tanpa duplikat; id/judul/kategori/priority/requirements identik di kedua file untuk seluruh skenario.

## Addendum — 2026-12-02 (eksekusi run Simpan Parsial)

- Run: `results/oms017-penugasan-tracking__20261202-025316.json`, report `reports/oms017-penugasan-tracking__20261202-025316.xlsx`. 65 skenario Simpan Parsial dieksekusi: **56 passed, 6 failed (semuanya bug-candidate bertiket PARSIAL-01/02/03/04/06), 1 blocked (TC-N-068, tenant OMS+TMS), 2 skipped (TC-E-051 menunggu PO, TC-S-025 stress)**.
- TC-P-080 + REQ-091 direvisi: jadwal kapal kini read-only di Edit Penugasan (berubah dari verifikasi 2026-11-26) — konfirmasi ke developer.

## Addendum — 2026-12-02 (keputusan pop-up Simpan Semua)

**Keputusan user 2026-12-02:** pop-up setelah simpan hanya dipakai bila user masih bisa lanjut ke armada/kontainer berikutnya. Bila tidak ada unit selanjutnya — order 1 unit **dan Simpan Semua** (FTL & FCL, dari awal maupun setelah parsial) — **tidak ada pop-up**: toast hijau "Penugasan berhasil dibuat" lalu redirect ke `/penugasan-tracking`. Menggantikan poin spec awal "pop-up juga tampil setelah Simpan Semua".

**Live (diuji ulang 2026-12-02):** aplikasi masih menampilkan pop-up "Penugasan Berhasil" (hanya Daftar Penugasan) setelah Simpan Semua → **bug-candidate PARSIAL-07** (tiket sudah ditulis di `shared/tickets/2026-11-26-simpan-parsial-penugasan.md`; kasus A Simpan Semua dari awal, kasus B Simpan Semua setelah parsial; juga FCL). Pop-up parsial dan order 1 unit (toast + redirect) tidak berubah.

### REQ
- **Diubah:** REQ-085 (pop-up hanya bila ada lanjutan + open question PO), REQ-086 (teks jumlah untuk pop-up parsial saja), REQ-082 (Simpan Semua → toast + redirect), REQ-087 (pop-up final = card terakhir via Simpan card, menunggu PO), REQ-036 (rujukan toast/pop-up). REQ-083 tidak berubah substansi.
- **Baru:** **REQ-102** Simpan Semua tanpa pop-up: toast + redirect (bug-candidate PARSIAL-07). Total REQ 104 → **105**.
- `analysis.md` lain: UF-03, UF-07, UI Inventory SP-OK (+ baris toast), pemetaan layar, D-23/D-27 (update), **D-31** baru.

### Skenario
- **Diubah (11):** TC-P-041, 042, 043, 044, 072, 082, 091 (bagian Simpan Semua), TC-E-020, TC-E-048 (ditulis ulang untuk pop-up parsial), TC-S-007, TC-S-012 → ekspektasi Simpan Semua menjadi toast + redirect tanpa pop-up, notes "bug-candidate PARSIAL-07 (live masih pop-up)". Judul berganti: TC-P-072 ("…lalu toast dan redirect tanpa pop-up"), TC-P-082 ("Simpan Semua FCL menyimpan seluruh kontainer lalu toast dan redirect tanpa pop-up"); judul JSON = `.feature`.
- **Hanya diberi tanda "menunggu keputusan PO" (ditutup 2026-12-02, lihat addendum berikutnya):** TC-E-044 (pop-up final via Simpan card terakhir; Given disesuaikan), TC-P-074, TC-S-025 — ekspektasi tidak diubah.
- **Baru (3):** TC-P-092 (Simpan Semua dari awal, order 2 unit → toast + redirect; PARSIAL-07 kasus A), TC-P-093 (Simpan Semua setelah parsial → toast + redirect; PARSIAL-07 kasus B), TC-E-054 (card terakhir via Simpan card setelah parsial → pop-up final, observasi menunggu PO).
- **Total skenario: 246 → 249** (positive 91→93, negative 76, edge 53→54, stress 26).

### RTM — perubahan
| REQ | Scenario IDs | Kategori | Status |
|---|---|---|---|
| REQ-102 | TC-P-072, TC-P-082, TC-P-091, TC-P-092, TC-P-093 (+ toast pada TC-P-041/042/043/044, TC-E-020, TC-S-007/012) | P | Partial (tanpa N) |
| REQ-085 | TC-P-070, 071, 074, 075, 086, 088, 090, 093, TC-E-054, TC-S-025 | P,E,S | Partial (tanpa N) |
| REQ-082 | + TC-P-092, TC-P-093 | P,N,E,S | Full |

Full tetap 54/105 → 54/105 (51.4%); REQ-102 Partial. (Basis Full tidak dihitung ulang dari RTM, hanya diteruskan dari addendum 2026-11-27.)

### PARSIAL-07 dan open question
- **PARSIAL-07:** live masih pop-up setelah Simpan Semua — skenario terkait menulis expected = toast + redirect: TC-P-041/042/043/044/072/082/091, TC-P-092/093, TC-E-020, TC-S-007/012.
- **Open question PO (DITUTUP 2026-12-02):** card terakhir via tombol Simpan di card setelah parsial (live: pop-up final "Penugasan Berhasil", hanya Daftar Penugasan). Diberi tanda "menunggu keputusan PO": TC-E-054, TC-E-044, TC-P-074, TC-S-025.

### Validasi
JSON valid (array, 249 objek); ID `.feature` ↔ JSON 249 = 249 dua arah, tanpa duplikat; id/judul/kategori/priority/requirements identik di kedua file.

## Addendum — 2026-12-02 (open question card terakhir ditutup)

**Keputusan user 2026-12-02:** card terakhir yang disimpan lewat tombol **Simpan di card** (bukan Simpan Semua) setelah simpan parsial — perilaku saat ini **sudah benar**: pop-up "Penugasan Berhasil" (hanya tombol Daftar Penugasan) tetap tampil. Open question PO pada addendum sebelumnya **ditutup**. Hanya **Simpan Semua** yang tanpa pop-up (REQ-102 / PARSIAL-07 tidak berubah).

- **REQ:** REQ-085 dijadikan aturan resmi (pop-up final tampil saat card terakhir disimpan lewat Simpan card; Simpan Semua = toast + redirect). Tanda "menunggu PO" dihapus dari REQ-085/086/087, UF-07, UI Inventory SP-OK, D-31.
- **Skenario:** tanda "menunggu keputusan PO" dihapus dari TC-E-044, TC-P-074, TC-S-025 (ekspektasi tidak berubah). **TC-E-054** menjadi skenario resmi: judul kini "Card terakhir disimpan lewat tombol Simpan card setelah parsial menampilkan pop-up Penugasan Berhasil" (JSON = `.feature`), expected pop-up final tampil tanpa toast, bukan lagi observasi/skipped. Tidak ada skenario baru; judul berubah hanya TC-E-054.
- **Total skenario tetap 249** (positive 93, negative 76, edge 54, stress 26). REQ tetap 105; status Full/Partial tidak berubah.
- **Gap tersisa yang masih menunggu PO:** hanya duplikasi lintas order (PARSIAL-02 kasus B, TC-E-051).
- Validasi: JSON valid; ID `.feature` ↔ JSON 249 = 249; judul identik.


## Addendum — 2026-12-14 (revisi SPEC-DRIFT dari regresi tahap 4)

Total skenario tetap **249** (tidak ada yang dihapus). Perubahan:

| ID | Perubahan | Alasan |
|---|---|---|
| TC-P-008, TC-P-009, TC-P-012 | expected menu aksi bergantung entitlement (OMS-only 5/6/5 opsi; dengan TMS 7/7/6) | Isi Kendala/Alihkan Armada = fitur TMS |
| TC-N-051 | expected: entri "Penugasan Awal", bukan empty state | UI tidak punya empty state riwayat |
| TC-E-036 | expected: tab FCL = Per Lokasi + Timeline | tab FCL berubah menyamai LTL |
| TC-E-023 | DEPRECATED | API menolak LCL > 1 kontainer; TC-E-050 mencakup REQ-030 |
| TC-P-069 | DEPRECATED | jadwal kapal FCL read-only (REQ-091); digantikan TC-P-080 |
| TC-P-017, TC-N-013, TC-E-006, TC-E-007 | tag/catatan bug-candidate REG-03 | filter Tahapan = tahap terkini saja |
| TC-N-052/053/054, TC-E-039/040 | tag/catatan bug-candidate REG-04 (menunggu matriks PO) | Edit Penugasan tanpa pembatasan field per status |
| TC-P-080 | catatan REG-05 (LCL jadwal editable) | verifikasi 2026-12-14 |
| TC-N-057 | catatan REG-10 | PUT menerima jenisKontainerId |
| TC-N-037, TC-E-026 | catatan: batas 10MB menunggu verifikasi | spec 4 MB vs UI 10 MB |
| TC-P-084/085/089, TC-N-061/069/070/071 | catatan hasil jendela entitlement TMS 2026-12-13 | dieksekusi saat TMS aktif |
| TC-P-059/065/070/081/091/002, TC-E-032 | catatan "perlu keputusan" (ekspektasi tidak diubah) | triase berbeda antar putaran |

Status deprecated dicatat pada field `deprecated`, prefiks judul `[DEPRECATED]`, dan tag `@deprecated` di `.feature`. Rincian: `results/_revisi-dok__oms017-022-2324-000-master__20261214.md`.


## Addendum — 2026-12-16 (keputusan PO: aturan Edit Penugasan)

Perilaku sistem sekarang ditetapkan PO sebagai aturan yang benar. REQ-076..079 DIGANTI (teks lama USANG di `analysis.md`). Total skenario tetap **249** (tidak ada yang ditambah/dihapus; ID tidak berubah; kategori tetap).

Aturan: (1) penugasan Selesai tidak bisa diedit (menu Edit/Isi Data Tracking hilang, server 409 `CANNOT_EDIT_IN_PROGRESS`, URL `/edit` langsung = modal "Tidak Bisa Edit"); (2) hanya pengelola (Admin/Vendor) yang dapat mengedit (pihak lain: Edit hilang, server 403 `OPERATIONAL_CONTROL_LOCKED`); (3) sebelum Selesai semua field bebas diubah (nopol/armada/sopir, No. Kontainer, No. Segel, Jadwal Kapal LCL); (4) Jadwal Kapal FCL read-only; (5) Jenis Kontainer read-only di UI (celah API = REG-10, bukan aturan).

| ID | Perubahan | Alasan |
|---|---|---|
| TC-N-052, TC-N-053, TC-N-054 | judul/steps/expected dibalik: field tetap enabled dan Simpan 200 setelah Selesai Muat / saat Dalam Perjalanan; tag REG-04 dilepas | REQ-076/077/078 DIGANTI |
| TC-N-055 | jadwal kapal LCL tetap editable setelah Selesai Muat; FCL read-only; REQ ditambah REQ-091 | REQ-079 DIGANTI |
| TC-E-039, TC-E-040 | No. Kontainer enabled di Edit dan di form Selesai Muat; batas kunci = Selesai (menu Edit hilang); tag REG-04 dilepas | REQ-076..079 DIGANTI |
| TC-N-058 | steps/expected: menu Edit dan Isi Data Tracking hilang; URL langsung = modal; PUT 409 | kunci Selesai dipertegas (celah server vs UI dipertahankan) |
| TC-P-080 | tag/catatan REG-05 dilepas; expected tambah "sama pada Dalam Perjalanan" | Jadwal Kapal LCL boleh diedit; FCL read-only resmi |
| TC-P-069 | tetap DEPRECATED; catatan REG-05 diganti catatan aturan baru | |
| TC-N-004, TC-E-001, TC-N-002 | expected: Edit "hilang" (bukan disabled); N-004 + PUT 403 OPERATIONAL_CONTROL_LOCKED | aturan pengelola |
| TC-N-057 | catatan: REG-10 = celah API, bukan aturan; tag REG-10 dipertahankan | |
| TC-P-066/067/068, TC-E-052 | catatan saja (ekspektasi tetap sesuai) | |
| TC-P-002 | catatan: pertanyaan terbuka menu Vendor (tanpa Bagikan Tracking/Riwayat Perubahan); ekspektasi tidak diubah | belum ada keputusan |

Cakupan REQ-076..079 kini = aturan baru (status Full tidak berubah). Gap: pergantian tanggal ETD/ETA dan Kapal Connecting LCL, tahap Berangkat Muat/Berangkat Bongkar (tidak bisa dibuat via UI), mode Penugasan di Edit (tenant OMS-only), LTL PUT belum teruji live. Log: `results/_revisi-dok__oms017-aturan-edit__20261216.md`.
