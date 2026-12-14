# Tiket Developer — Improvement "Simpan ke Draf" (verifikasi live 2026-11-18)

- **Environment**: staging `https://oms-staging.prahu-hub.com` (API `apioms-staging.prahu-hub.com`), versi aplikasi 1.0.0 (footer sidebar).
- **Akun**: Admin Utama (akun #1 `config/env.md`). Role lain tidak diuji.
- **Halaman**: wizard Buat Order `/order/buat` dan Lanjutkan Pengisian `/order/buat?id={uuid}`.
- **Data uji**: berprefix `AUTOTEST-20261118-`. Seluruh 27 draft uji **sudah dibatalkan** (status Dibatalkan, tampak di Riwayat Pembatalan). Skrip dan log: `artifacts/draft-probe/`.

## Spesifikasi improvement

1. Simpan ke Draf tidak dapat dilakukan jika seluruh field masih kosong.
2. Simpan ke Draf dapat dilakukan jika minimal satu field sudah diisi.
3. Validasi required tidak diterapkan saat Simpan ke Draf; tetap diterapkan saat lanjut/submit (klik Selanjutnya).

## Ringkasan hasil verifikasi

| Spesifikasi | Hasil |
|---|---|
| 1. Semua kosong → ditolak | **Sesuai** untuk form baru: toast merah "Isi minimal satu field untuk menyimpan draf.", tanpa dialog, tanpa request. **Tidak sesuai** untuk draft yang dibuka lewat Lanjutkan Pengisian → **DRAF-01**. |
| 2. Minimal satu field → tersimpan | **Sesuai** (Step 1–4, status mengikuti step). Nilai `0` pada Jumlah Armada ikut dihitung terisi → **DRAF-02**. |
| 3. Required tetap berlaku di Selanjutnya | **Sesuai** di Step 1, 2, 3. Step 4 tidak punya Selanjutnya. Simpan final dengan data tidak lengkap tidak dapat diuji lewat UI (Selanjutnya memblokir sebelum Step 4). |

Tidak dihitung sebagai "terisi" (ditolak dengan toast): spasi saja, isi lalu dihapus, klik ulang atau ganti kartu Jenis Pengiriman, placeholder "Semua Pengirim"/"Semua Penerima", teks non-angka di kolom angka/WhatsApp (disaring jadi kosong).
Kombinasi yang teruji: FTL dan FCL × Normal/Multipickup/Multidrop/Multipoint; LTL dan LCL hanya Normal (tombol Tambah Lokasi memang tidak ada).

## Referensi perilaku (acuan untuk ketiga tiket)

- **Dialog konfirmasi** (bukan `role=dialog`): judul "Anda yakin ingin menyimpan data dalam draf?", isi "Data yang telah diisi akan disimpan sebagai draf", tombol **Batal** dan **Simpan Draf**.
- **Setelah Simpan Draf (form baru)**: `POST /api/order` → 201, toast hijau "Order berhasil disimpan sebagai draf.", redirect ke `/order`, order tampil di baris teratas dengan status draft.
- **Setelah Simpan Draf (draft lama)**: `PATCH /api/order/{id}` → 200, toast dan redirect yang sama.
- **Toast penolakan**: teks "Isi minimal satu field untuk menyimpan draf.", merah, hilang kurang dari 6 detik.

---

## DRAF-01 — Draft yang sudah ada bisa dikosongkan seluruhnya lalu disimpan

> **Status: DIPERBAIKI dan terverifikasi ulang 2026-12-02** (staging). Lihat bagian "Verifikasi ulang" di bawah.

| | |
|---|---|
| **Severity** | Medium |
| **Tipe** | Bug / inkonsistensi validasi |
| **Terkait** | Spesifikasi no. 1 |

### Prasyarat
- Login sebagai Admin Utama. Tidak butuh data master khusus.

### Langkah reproduksi
1. Buka menu **Order** → klik **Buat Order** (`/order/buat`). Wizard terbuka di Step 1 (Data Pengiriman), kartu FTL terpilih secara default.
2. Isi **hanya satu field**: **PIC Pengirim** = `AUTOTEST-20261118-pic`. Biarkan semua field lain kosong.
3. Klik **Simpan ke Draf** (footer, kanan bawah). Dialog konfirmasi muncul.
4. Klik **Simpan Draf**.
5. Pastikan: toast "Order berhasil disimpan sebagai draf.", halaman pindah ke **Daftar Order**, dan order baru ada di baris teratas dengan status **Isi Data Pengiriman**. Catat kodenya.
6. Pada baris order itu, klik tombol **Aksi** (ikon "…") → **Lanjutkan Pengisian**. URL menjadi `/order/buat?id={uuid}`.
7. Pastikan field **PIC Pengirim** terisi `AUTOTEST-20261118-pic` (data ter-restore).
8. **Hapus isi PIC Pengirim** sehingga seluruh field di Step 1 kosong.
9. Klik **Simpan ke Draf**.

### Hasil aktual
- Dialog konfirmasi **muncul**.
- Setelah klik **Simpan Draf**: `PATCH /api/order/{id}` → **200**, toast "Order berhasil disimpan sebagai draf.", redirect ke `/order`.
- Draft tersimpan dengan seluruh isi kosong (body request `step:1`, semua field `""`). **Tidak ada penolakan.**

### Hasil diharapkan
- Pada langkah 9: toast merah **"Isi minimal satu field untuk menyimpan draf."**, dialog konfirmasi **tidak muncul**, tidak ada request ke server, user tetap di wizard. Sama seperti form baru yang kosong.

### Pembanding (perilaku yang benar)
1. Buka `/order/buat` (form baru), jangan isi apa pun, klik **Simpan ke Draf**.
2. Atau isi PIC Pengirim lalu hapus kembali, klik **Simpan ke Draf**.
3. Hasil kedua kasus: toast penolakan, tanpa dialog, tanpa request.

### Catatan untuk developer
- Pengecekan "minimal satu field" tampaknya hanya diterapkan pada alur create (`POST`), tidak pada alur update draft (`PATCH`).
- Hanya diuji pada draft Step 1. Pada draft Step 2–4, data Step 1 sudah lengkap, sehingga skenario "semua kosong" tidak relevan.
- Bila mengosongkan draft memang sengaja diizinkan (mis. untuk "mengulang"), tiket ini dapat ditutup dan spesifikasi no. 1 diberi pengecualian.

### Bukti
- Order uji `ORD4974707227` (id `296e10ac-c416-4975-8d44-413cd47f8bcb`), sudah dibatalkan.
- Screenshot restore: `artifacts/screenshots/explore/draft-p11-restore.png`.

---

## DRAF-02 — Jumlah Armada = 0 dihitung sebagai field terisi saat Simpan ke Draf

> **Status: DIPERBAIKI dan terverifikasi ulang 2026-12-02** (staging). Lihat bagian "Verifikasi ulang" di bawah.

| | |
|---|---|
| **Severity** | Low |
| **Tipe** | Bug-candidate, inkonsistensi validasi (perlu konfirmasi PO) |
| **Terkait** | Spesifikasi no. 1 dan 2 |

### Prasyarat
- Login sebagai Admin Utama.

### Langkah reproduksi
1. Buka **Order** → **Buat Order** (`/order/buat`).
2. Isi **hanya** field **Jumlah Armada** dengan `0` (placeholder "Masukkan Jumlah Armada"). Semua field lain kosong. Jenis Armada tidak dipilih.
3. Klik **Simpan ke Draf**.
4. Klik **Simpan Draf** pada dialog konfirmasi.

### Hasil aktual
- Dialog konfirmasi muncul, draft **tersimpan**: `POST /api/order` → 201, toast "Order berhasil disimpan sebagai draf.", status **Isi Data Pengiriman**.
- Body request memuat `"jumlahArmada":0`.

### Hasil diharapkan (usulan)
- Nilai `0` diperlakukan sebagai kosong → toast **"Isi minimal satu field untuk menyimpan draf."**, tanpa dialog dan request.
- Alternatif: `0` ditolak sebagai nilai tidak valid.

### Bukti inkonsistensi (perilaku aplikasi sendiri)
Pada kondisi yang sama (Jumlah Armada = 0), tombol **Selanjutnya** memperlakukan nilai itu sebagai kosong:
1. Buka `/order/buat`, isi Step 1 selengkap mungkin (Jenis Armada, Pengirim, Drop Point Asal, Penerima, Drop Point Tujuan, PIC, WhatsApp) dengan **Jumlah Armada = 0**.
2. Klik **Selanjutnya** → tetap di Step 1, pesan **"Jumlah Armada harus diisi"**.

Jadi `0` dianggap kosong di Selanjutnya tetapi dianggap terisi di Simpan ke Draf.

### Catatan untuk developer
- Input non-angka sudah disaring di UI: `abc` → kosong, `-3` → `3`, sehingga hanya `0` yang lolos.
- Belum diverifikasi: tampilan field Jumlah Armada setelah draft ini dibuka lewat Lanjutkan Pengisian.

### Bukti
- Order uji `ORD4974732987` (id `d8729f98-d6c2-4957-bac4-42b4f968ecbc`), sudah dibatalkan.

---

## DRAF-03 — Opsi vendor "Nama Perusahan" dapat dipilih

| | |
|---|---|
| **Severity** | Low–Medium |
| **Tipe** | Bug UI / data (di luar cakupan improvement Simpan ke Draf, ditemukan saat pengujian) |

### Prasyarat
- Login sebagai Admin Utama.
- Master data tersedia: Pengirim `PT. Borneo Cinta Damai (IK)` dengan Drop Point `IK - Depo Spil`; Penerima `PT. Banjar Jaya` dengan Drop Point `Drop Point Jaya Berjaya`; barang `BK-151 - MB3 Sirloin 100kg`.

### Langkah reproduksi
1. Buka **Order** → **Buat Order**. Pilih kartu **FTL**.
2. **Step 1**:
   1. Klik **Pilih Jenis Armada** → pilih **CDE**.
   2. **Jumlah Armada** = `1`.
   3. Klik **Semua Pengirim** → pilih `PT. Borneo Cinta Damai (IK)`.
   4. Klik **Pilih Drop Point Asal** → pilih `IK - Depo Spil`.
   5. Klik **Semua Penerima** → pilih `PT. Banjar Jaya`.
   6. Klik **Pilih Drop Point Tujuan** → pilih `Drop Point Jaya Berjaya`.
   7. **PIC Pengirim** dan **PIC Penerima** = `AUTOTEST-20261118-pic`.
   8. **No. WhatsApp PIC** (pengirim dan penerima) = `081234567801` / `081234567802`.
   9. Klik **Selanjutnya**.
3. **Step 2 (Data Barang)**:
   1. Klik **Pilih Barang** → centang `BK-151 - MB3 Sirloin 100kg` → klik **Simpan** pada modal.
   2. Isi **Jumlah** = `10`.
   3. Klik **Selanjutnya**. (Toast "Peringatan Kapasitas" yang muncul di Step 3 tidak terkait tiket ini.)
4. **Step 3 (Vendor dan Harga)**: klik **Pilih Vendor**. Daftar berisi **22 opsi**. Perhatikan opsi pertama.
5. Pilih opsi pertama (**"Nama Perusahan"**).
6. Klik **Simpan ke Draf** → **Simpan Draf**.
7. Di **Daftar Order**, lihat baris order baru: kolom Vendor (di bawah ID Order) bertuliskan **"Nama Perusahan"**.

### Hasil aktual
- Opsi pertama berlabel **"Nama Perusahan"**: bukan nama vendor, tampak seperti header kolom dan salah ketik ("Perusahaan").
- Opsi itu **bisa dipilih** (tidak disabled, tidak ada penanda header).
- Setelah Simpan ke Draf, teks "Nama Perusahan" **tampil di kolom Vendor** Daftar Order. Isi payload request (apakah ID vendor sungguhan atau value placeholder) **belum diverifikasi**.

### Hasil diharapkan
- Header tidak muncul sebagai opsi, atau muncul tetapi disabled dan tidak bisa dipilih.
- Bila "Nama Perusahan" memang nama vendor di master, perbaiki ejaannya.

### Catatan untuk developer
- Belum diverifikasi apakah ada vendor dengan nama tersebut di Manajemen Vendor.
- Belum diperiksa body `POST`/`PATCH` pada draft ini: tidak diketahui apakah yang dikirim ID vendor atau value kosong/placeholder. Hasilnya menentukan apakah ini masalah data master atau bug UI/validasi.
- Belum diverifikasi apakah Simpan final (Step 4) dengan vendor ini diterima. Tidak diklik karena akan membuat order sungguhan.

### Bukti
- `ORD4975027082` (id `b2ccb67c-10ad-4a9c-8d9a-137048f3de84`) dan `ORD4975506361` (id `caf9fea1-33b3-4093-8723-df5d326606e9`), keduanya sudah dibatalkan.
- Screenshot dropdown: `artifacts/screenshots/explore/draft-p13-vendor.png`.

---

## Verifikasi ulang 2026-12-02 (DRAF-01 dan DRAF-02)

Skrip: `artifacts/draft-probe/r1.js`. Draft sumber `ORD6180768513` sudah dibatalkan.

| Kasus | Hasil |
|---|---|
| Form baru kosong | Toast penolakan, tanpa dialog (tetap sesuai) |
| DRAF-02: Jumlah Armada = `0` atau `00` saja | Ditolak dengan toast, tanpa dialog dan request |
| Jumlah Armada = `1` saja; PIC saja; `0` + PIC | Dialog muncul, bisa disimpan (regresi aman) |
| DRAF-01: draft lama di-restore lalu dikosongkan | Ditolak dengan toast, tanpa dialog dan request |
| Draft lama di-restore lalu diubah | Dialog muncul, bisa disimpan |

Belum diuji: Selanjutnya dengan Jumlah Armada = 0 pasca-perbaikan, restore draft Step 2–4. DRAF-03 tidak diuji ulang.

---

## Temuan sampingan (bukan tiket, untuk pembaruan dokumen QA)

- Menu Aksi order berstatus draft kini memuat **Edit** dan item **Order Kembali** yang dinonaktifkan dengan keterangan "Order Kembali baru tersedia setelah order disubmit. Status order ini: …". Dokumen lama menyebut menu draft hanya Detail, Lanjutkan Pengisian, Batalkan Order, Riwayat Perubahan.
- Nilai Barang pada asuransi kini terisi otomatis dari master dan read-only; aturan lama "Nilai Barang wajib diisi" sudah tidak berlaku.
- Pesan validasi Step 2: "Minimal 1 baris barang pada Armada 1" (tampil di bawah tombol Pilih Barang, bukan toast).
