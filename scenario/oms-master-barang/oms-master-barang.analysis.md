# Analysis — Master Barang

Modul: **Master Barang** (nomor modul belum diketahui dari sumber desain; nama folder `oms-master-barang`)
Sumber: ground truth `artifacts/nilai-barang-probe/GROUND-TRUTH-NB.md` §A (+ §B/§C untuk tautan ke Buat Order), verifikasi live staging 2026-12-02 (Admin Utama); Edit data dari pengamatan 2026-11-20.
Tanggal analisis: 2026-12-02 (dokumen baru, improvement "Nilai Barang")

> ## Revisi 2026-12-14 - SPEC-DRIFT dari regresi (run 20261211-090121 dan 20261212-094509)
> Sumber: `results/_triage__oms-master-barang__20261211-090121.md`, `results/_triage__oms-master-barang__20261212-094509.md` (29/29 passed). Log: `results/_revisi-dok__oms017-022-2324-000-master__20261214.md`.
> - **Tabel (REQ-002)**: 7 kolom fisik: `No.`, `Kode SKU`, `Nama Barang / Nilai Barang`, `Kubikasi / Dimensi`, `Berat / Kemasan`, `Status`, `Aksi`. Pembacaan sel TC-P-003/004 harus per sub-baris.
> - **Toast simpan (REQ-014)**: 1 barang = "Data berhasil disimpan" + "Barang baru telah ditambahkan"; >=2 barang = "N barang baru telah ditambahkan".
> - **Form Tambah** (`/master/barang/tambah`): label UI "Kubikasi" dan "Nilai Barang" (satuan sebagai suffix/prefix, bukan "(m3)"/"(Rp)"); Kubikasi = input `disabled` tepat setelah `#tinggiCm-0` tanpa id/label terasosiasi (nilai 0,06 untuk 50x40x30; fill ditolak); ada link "Download Template" di samping Import Data; Import Data di halaman Tambah tidak membuka modal.
> - **Edit data** membuka **modal "Edit Barang"** (URL tetap `/master/barang`), field tanpa id/label terasosiasi, Nilai Barang = input terakhir modal, ada field Status; Simpan = `PATCH /api/barangs/{id}` 200, toast "Data berhasil disimpan" + "Perubahan telah tersimpan"; kosongkan nilai -> `nilaiBarang: null` ("-"), `0` -> "Rp. 0".
> - **Dialog Hapus** tanpa role `dialog`/`alertdialog` (anchor teks "Hapus data?"); `DELETE` 204, toast "Data berhasil dihapus". Duplikat Kode SKU: POST 409 "Kode SKU sudah ada" + pesan inline. Batal dengan field terisi menampilkan konfirmasi dulu.
> - **Filter**: Kode SKU/Nama (sebagian, tidak peka huruf besar/kecil); Kubikasi wajib format koma ("0,06" cocok, "0.06" = 0 baris); Kode SKU terapan BERTAHAN setelah reload/navigasi (Reset mengembalikan); "Tampilkan N data" = `<select>` native; paginasi tombol title="Berikutnya". Riwayat: route `/master/riwayat/barang`.
> - Buat Order FTL Step 1 tidak lagi punya dropdown Tipe Pengiriman (auto-derive); perilaku Nilai Barang di Step 2 tetap sesuai REQ.


Ruang lingkup: daftar, filter, tambah (multi-baris), edit, dan hapus Master Barang di `/master/barang`, dengan fokus kolom **Nilai Barang** (opsional, per koli) dan dampaknya ke Buat Order. Aturan bisnis (user, 2026-11-20): Nilai Barang di master opsional dan per koli; di Buat Order nilai master tampil teks = master × Jumlah, master kosong → input manual wajib (kumulatif, tidak disimpan ke master). Nilai Barang = nilai barang yang dikirim (informasi vendor), bukan premi asuransi.

---

## Requirements

### A. Halaman Daftar Master Barang

| ID | Requirement | Deskripsi | Status verifikasi |
|---|---|---|---|
| REQ-001 | Halaman & tombol utama | Rute `/master/barang`, judul "Master Barang"; tombol/link **Tambah Barang**, **Filter**, **Riwayat**. | Diverifikasi 2026-12-02 |
| REQ-002 | Kolom tabel | Kolom: No., Kode SKU, Nama Barang, Nilai Barang, Kubikasi, Dimensi, Berat, Kemasan, Status, Aksi. Contoh baris: `AUTOTEST-20261202-NBA | Rp. 100.000 | 0,06 m³ | 50 × 40 × 30 cm | 10 kg | Kardus | Aktif`. | Diverifikasi 2026-12-02 |
| REQ-003 | Format kolom Nilai Barang | "Rp. 100.000" bila terisi, "-" bila kosong. | Diverifikasi 2026-12-02 |
| REQ-004 | Ukuran halaman & paginasi | Selector "Tampilkan 10/20/50/100 data"; ringkasan paginasi ("Menampilkan 1–20 data dari 28 data"). | Diverifikasi 2026-12-02 |

### B. Filter

| ID | Requirement | Deskripsi | Status verifikasi |
|---|---|---|---|
| REQ-005 | Panel Filter | Field: "Masukkan Kode SKU", "Masukkan Nama Barang", dropdown "Pilih Kemasan", "Masukkan Kubikasi", "Masukkan Berat", dropdown "Pilih Status"; tombol Reset / Terapkan. | Keberadaan field diverifikasi; perilaku selain Kode SKU belum |
| REQ-006 | Filter Kode SKU | Mengisi Kode SKU lalu **Terapkan** mempersempit daftar. | Diverifikasi 2026-12-02 |
| REQ-007 | Tombol Reset | Tombol Reset tersedia di Panel Filter. Perilakunya (mengosongkan field/kembali default) belum diverifikasi. | Gap (hanya keberadaan) |

### C. Tambah Barang

| ID | Requirement | Deskripsi | Status verifikasi |
|---|---|---|---|
| REQ-008 | Form Tambah Barang multi-baris | `/master/barang/tambah`: multi-baris via **Tambah Baris Input**; tombol **Import Data**, **Batal**, **Simpan**. Field per baris: `kodeSku-N`, `name-N`, Kemasan (dropdown "Pilih Kemasan"), `beratKg-N`, `panjangCm-N`, `lebarCm-N`, `tinggiCm-N`, Kubikasi, `nilaiBarang-N`. | Diverifikasi 2026-12-02 |
| REQ-009 | Validasi field wajib | Simpan dengan field kosong menampilkan inline: "Kode SKU harus diisi", "Nama Barang harus diisi", "Kemasan harus dipilih", "Berat harus diisi", "Panjang harus diisi", "Lebar harus diisi", "Tinggi harus diisi". | Diverifikasi 2026-12-02 (semua kosong sekaligus) |
| REQ-010 | Nilai Barang opsional per koli | Nilai Barang (Rp) **tidak wajib**; kosong disimpan sebagai `nilaiBarang: null`; `0` diterima di master. | Diverifikasi 2026-12-02 |
| REQ-011 | Sanitasi input Nilai Barang | Hanya angka bulat: "abc" menjadi kosong, "-500" menjadi "500", "12.5" menjadi "125". | Diverifikasi 2026-12-02 |
| REQ-012 | Kubikasi otomatis | Kubikasi (m³) terhitung dari Panjang x Lebar x Tinggi (50×40×30 = 0,06 m³) dan read-only. | Diverifikasi 2026-12-02 |
| REQ-013 | Kode SKU duplikat | `POST /api/barangs` 409; pesan inline "Kode SKU sudah ada" pada field Kode SKU; tetap di halaman. | Diverifikasi 2026-12-02 |
| REQ-014 | Simpan sukses | `POST /api/barangs` 201 payload `{items:[{kodeSku,name,kemasanId,beratKg,panjangCm,lebarCm,tinggiCm,nilaiBarang}]}`; toast "Data berhasil disimpan" + "N barang baru telah ditambahkan"; redirect `/master/barang`. | Diverifikasi 2026-12-02 (N=2) **Revisi 2026-12-14**: N=1 toast "Data berhasil disimpan" + "Barang baru telah ditambahkan" (tanpa angka); N>=2 "N barang baru telah ditambahkan". |
| REQ-015 | Batal pada Tambah Barang | Tombol Batal membatalkan input tanpa menyimpan. Tujuan navigasi Batal tidak dirinci. | Keberadaan tombol diverifikasi; perilaku diasumsikan |

### D. Hapus Barang

| ID | Requirement | Deskripsi | Status verifikasi |
|---|---|---|---|
| REQ-016 | Dialog konfirmasi Hapus | Aksi baris **Hapus data** membuka dialog "Hapus data?" / "Data yang telah dihapus tidak dapat dikembalikan" dengan tombol Batal / Hapus. | Diverifikasi 2026-12-02 |
| REQ-017 | Hapus permanen | Hapus: `DELETE /api/barangs/{id}` 204; toast "Data berhasil dihapus" + "Data telah berhasil dihapus dari sistem"; barang hilang permanen dari daftar (bukan Tidak Aktif). | Diverifikasi 2026-12-02 |

### E. Edit Barang

| ID | Requirement | Deskripsi | Status verifikasi |
|---|---|---|---|
| REQ-018 | Edit Nilai Barang | Aksi baris **Edit data**: form memuat Nilai Barang; mengosongkannya mengirim `PATCH /api/barangs/{id}` dengan `nilaiBarang: null` dan berhasil. | Diverifikasi 2026-11-20 (tanpa detail, tidak diulang); validasi lain belum |

### F. Dampak ke Buat Order (rujukan; aturan lengkap di oms012-oms015)

| ID | Requirement | Deskripsi | Status verifikasi |
|---|---|---|---|
| REQ-019 | Nilai master di Buat Order | Barang bernilai master: Step 2 (asuransi dicentang) menampilkan **teks** = nilai master × Jumlah (Jumlah 3 → "Rp 300.000"), dihitung ulang tiap Jumlah berubah; Jumlah kosong → nilai per koli ("Rp 100.000"). | Diverifikasi FTL 2026-12-02; FCL/LTL/LCL berdasar pengamatan 2026-11-20/23 |
| REQ-020 | Master kosong → input manual wajib | Barang tanpa nilai master: textbox "Nilai Barang <SKU>" **wajib**, kumulatif (tidak dikali Jumlah), tidak disimpan ke master; kosong/0 → "Nilai Barang harus diisi"; dipertahankan saat toggle asuransi. | Diverifikasi FTL 2026-12-02; jenis lain berdasar pengamatan 2026-11-20/23 |

### G. Belum Diverifikasi (gap)

| ID | Requirement | Deskripsi | Status verifikasi |
|---|---|---|---|
| REQ-021 | Riwayat | Tombol/link Riwayat ada di halaman daftar; isinya tidak dieksplorasi. | Gap |
| REQ-022 | Import Data | Tombol Import Data ada di Tambah Barang; isi modal/format tidak dieksplorasi. | Gap |

---

## User Flows

### UF-01 — Melihat & memfilter daftar (REQ-001 s.d. REQ-007)
1. Admin membuka `/master/barang`; tabel tampil dengan 7 kolom fisik (10 label; 3 kolom bertumpuk dua baris, revisi 2026-12-14) dan paginasi.
2. Admin memilih "Tampilkan N data" bila perlu.
3. Klik Filter, isi Kode SKU, klik Terapkan; daftar menyempit.
4. Alternatif: Reset (perilaku belum diverifikasi).

### UF-02 — Tambah barang (REQ-008 s.d. REQ-015)
1. Klik Tambah Barang → `/master/barang/tambah`.
2. Isi Kode SKU, Nama, Kemasan, Berat, Panjang, Lebar, Tinggi; Kubikasi terhitung otomatis; Nilai Barang opsional.
3. (Opsional) Tambah Baris Input untuk barang berikutnya.
4. Simpan → POST 201, toast, redirect ke daftar. Alternatif: field kosong → pesan required; SKU duplikat → 409; Batal → tidak menyimpan.

### UF-03 — Edit Nilai Barang (REQ-018)
1. Klik Edit data pada baris.
2. Isi atau kosongkan Nilai Barang, simpan (PATCH).

### UF-04 — Hapus barang (REQ-016, REQ-017)
1. Klik Hapus data → dialog "Hapus data?".
2. Batal → tidak berubah; Hapus → DELETE 204, toast, barang hilang permanen.

### UF-05 — Dampak ke Buat Order (REQ-019, REQ-020)
1. Barang dipilih di Step 2 Buat Order dan asuransi dicentang.
2. Nilai master tampil teks master × Jumlah; barang tanpa nilai master meminta input manual wajib.

---

## Roles & Permissions

| Role | Status |
|---|---|
| Admin Utama | Seluruh fungsi di atas diverifikasi |
| Role lain (Staff Operasional, Shipper, Vendor) | Tidak diverifikasi (gap, A-01) |

---

## UI Inventory

### MB-01 — Daftar Master Barang (`/master/barang`)

| Elemen | Tipe | Teks/Selector nyata |
|---|---|---|
| Judul | Heading | "Master Barang" |
| Tambah Barang | Tombol/link | teks "Tambah Barang" → `/master/barang/tambah` |
| Filter | Tombol | teks "Filter" |
| Riwayat | Tombol/link | teks "Riwayat" |
| Ukuran halaman | Selector | "Tampilkan 10/20/50/100 data" |
| Tabel | Table | Kolom No., Kode SKU, Nama Barang, Nilai Barang, Kubikasi, Dimensi, Berat, Kemasan, Status, Aksi |
| Paginasi | Teks + kontrol | "Menampilkan 1–20 data dari 28 data" |
| Aksi baris | Tombol ikon | "Edit data", "Hapus data" |

### MB-02 — Panel Filter

| Elemen | Tipe | Teks nyata |
|---|---|---|
| Kode SKU | Input | placeholder "Masukkan Kode SKU" |
| Nama Barang | Input | "Masukkan Nama Barang" |
| Kemasan | Dropdown | "Pilih Kemasan" |
| Kubikasi | Input | "Masukkan Kubikasi" |
| Berat | Input | "Masukkan Berat" |
| Status | Dropdown | "Pilih Status" |
| Aksi | Tombol | "Reset", "Terapkan" |

### MB-03 — Form Tambah Barang (`/master/barang/tambah`)

| Elemen | Tipe | Selector/Teks nyata |
|---|---|---|
| Kode SKU * | Input | `#kodeSku-N` |
| Nama Barang * | Input | `#name-N` |
| Kemasan * | Dropdown | "Pilih Kemasan" |
| Berat * (Kg) | Input | `#beratKg-N` |
| Panjang/Lebar/Tinggi * (cm) | Input | `#panjangCm-N`, `#lebarCm-N`, `#tinggiCm-N` |
| Kubikasi (m³) | Read-only | terhitung otomatis |
| Nilai Barang (Rp) | Input angka bulat, opsional | `#nilaiBarang-N` |
| Tambah Baris Input | Tombol | teks |
| Import Data / Batal / Simpan | Tombol | teks |

N = indeks baris; basis indeks (0/1) belum dipastikan.

Pesan validasi: "Kode SKU harus diisi", "Nama Barang harus diisi", "Kemasan harus dipilih", "Berat harus diisi", "Panjang harus diisi", "Lebar harus diisi", "Tinggi harus diisi", "Kode SKU sudah ada". Toast: "Data berhasil disimpan" / "N barang baru telah ditambahkan".

### MB-04 — Dialog Hapus

Judul "Hapus data?", teks "Data yang telah dihapus tidak dapat dikembalikan", tombol "Batal" / "Hapus". Toast sesudah hapus: "Data berhasil dihapus" / "Data telah berhasil dihapus dari sistem".

### MB-05 — Form Edit Barang

Memuat Nilai Barang (diverifikasi 2026-11-20 tanpa detail). Selector, validasi, dan tombol simpan tidak dirinci (gap).

### MB-06 — Buat Order Step 2 (rujukan)

Modal "Pilih Barang", tabel Data Barang, checkbox "Tambahkan Asuransi", kolom Nilai Barang: teks "Rp 300.000" atau textbox "Nilai Barang <SKU>"; error "Nilai Barang harus diisi". Detail di dokumen oms012–oms015.

---

## Assumptions Log

| # | Area | Ketidakpastian | Keputusan | Dampak |
|---|---|---|---|---|
| A-01 | Role | Hanya Admin Utama yang dipakai verifikasi. | Skenario ditulis untuk Admin Utama; hak akses role lain tidak dibuat skenario. | Gap coverage |
| A-02 | Selector | Indeks N pada `kodeSku-N` dst. belum dipastikan basis 0/1. | Ditulis `#kodeSku-N`; executor menyesuaikan. | Rendah |
| A-03 | Riwayat & Import Data | Isi tidak dieksplorasi. | REQ-021/022 hanya gap; skenario eksplorasi low dengan expected longgar. | Gap |
| A-04 | Pesan required per field | Pesan diamati saat semua field kosong; isolasi per field tidak diamati. | TC-N-002..008 menurunkan expected per field. | Rendah-Sedang |
| A-05 | Batal di Tambah Barang | Tujuan navigasi tidak dirinci. | Hanya assert data tidak tersimpan. | Rendah |
| A-06 | Edit | Hanya Nilai Barang kosong → PATCH null yang tercatat (2026-11-20). Validasi/selector/toast Edit lain, dan tampilan setelah isi nilai, tidak diverifikasi. | TC-P-018 expected dibuat longgar pada detail. | Sedang |
| A-07 | Nilai Barang 0 di daftar | Master menerima 0; tampilan kolom ("Rp. 0" vs "-") tidak diamati. | TC-E-004 tidak meng-assert tampilan. | Rendah |
| A-08 | Filter lain, Reset, pengurutan, state kosong | Tidak diverifikasi. | Skenario eksplorasi low; tidak ada assertion pasti. | Gap |
| A-09 | Jenis order di luar FTL | Dampak Buat Order hanya diverifikasi FTL 2026-12-02. | Skenario TC-P-020/021, TC-N-011/012, TC-E-006/007 menyatakan FTL; jenis lain berdasar pengamatan 2026-11-20/23. | Sedang |
| A-10 | Jumlah kosong di Buat Order | Menampilkan nilai per koli dan kolom Rp kosong; sudah diputuskan user 2026-12-02: perilaku SESUAI. | Perilaku sesuai (TC-E-006). | Rendah |
| A-11 | Nomor modul | Tidak diketahui. | Folder `oms-master-barang` tanpa nomor. | Rendah |
