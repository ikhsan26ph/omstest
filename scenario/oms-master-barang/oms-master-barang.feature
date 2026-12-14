# ============================================================================
# Master Barang (modul baru, nomor modul belum ditentukan)
# Sumber : scenario/oms-master-barang/oms-master-barang.analysis.md
#          (ground truth: artifacts/nilai-barang-probe/GROUND-TRUTH-NB.md §A, verifikasi live 2026-12-02)
# Catatan:
#  - Skenario tulis-data memakai prefix AUTOTEST-20261202- dan wajib dibersihkan (Hapus data) setelah run.
#  - Skenario eksplorasi (priority-low) memakai expected longgar karena perilakunya belum terverifikasi
#    (Riwayat, Import Data, Reset, filter selain Kode SKU).
#  - Skenario dampak ke Buat Order (@screen-MB-06) diverifikasi FTL 2026-12-02; jenis lain berdasar
#    pengamatan 2026-11-20/23.
#  - Tag: @positive|@negative|@edge|@stress + @priority-* + @REQ-* + @screen-* + @TC-*
# ============================================================================

@oms-master-barang
Feature: Master Barang
  Sebagai Admin Utama pengguna OMS
  Saya ingin mengelola Master Barang (termasuk Nilai Barang per koli yang opsional)
  Sehingga barang dapat dipilih di Buat Order dengan nilai otomatis atau input manual

  Background:
    Given aplikasi OMS tersedia dan user login sebagai Admin Utama
    And halaman "/master/barang" dapat diakses

  # ==========================================================================
  # POSITIVE
  # ==========================================================================

  @positive @priority-high @REQ-001 @screen-MB-01 @TC-P-001
  Scenario: TC-P-001 — Halaman Master Barang menampilkan judul dan tombol utama
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    Then Judul "Master Barang" tampil
    And Tombol/link "Tambah Barang", "Filter", dan "Riwayat" tampil

  # Revisi 2026-12-14 SPEC-DRIFT: 7 kolom fisik, bukan 10.
  @positive @priority-high @REQ-002 @screen-MB-01 @TC-P-002
  Scenario: TC-P-002 — Tabel Master Barang memuat 7 kolom fisik (3 kolom bertumpuk dua label) dengan 10 label berurutan
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user expect "Header kolom tabel" [role=columnheader]
    Then Header 7 kolom fisik: No., Kode SKU, "Nama Barang / Nilai Barang", "Kubikasi / Dimensi", "Berat / Kemasan", Status, Aksi
    And Ke-10 label tampil lengkap berurutan (3 kolom bertumpuk dua label)

  @positive @priority-high @REQ-002 @REQ-003 @screen-MB-01 @TC-P-003
  Scenario: TC-P-003 — Barang bernilai master menampilkan Nilai Barang berformat "Rp. 100.000" beserta kubikasi dan dimensi
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Barang AUTOTEST-20261202-NBA (nilai 100000, 50x40x30 cm, 10 kg, Kardus) sudah ada (dibuat TC-P-010)
    When user navigate "Master Barang" [/master/barang]
    And user fill "Filter Kode SKU" [Filter > "Masukkan Kode SKU" = AUTOTEST-20261202-NBA]
    And user click "Terapkan" [role=button name="Terapkan"]
    Then Baris memuat: Nilai Barang "Rp. 100.000", Kubikasi "0,06 m³", Dimensi "50 × 40 × 30 cm", Berat "10 kg", Kemasan "Kardus", Status "Aktif"

  @positive @priority-high @REQ-003 @screen-MB-01 @TC-P-004
  Scenario: TC-P-004 — Barang tanpa nilai master menampilkan "-" pada kolom Nilai Barang
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Barang AUTOTEST-20261202-NBB (tanpa nilai) sudah ada (dibuat TC-P-011)
    When user navigate "Master Barang" [/master/barang]
    And user fill "Filter Kode SKU" [Filter > "Masukkan Kode SKU" = AUTOTEST-20261202-NBB]
    And user click "Terapkan" [role=button name="Terapkan"]
    Then Kolom Nilai Barang baris tersebut menampilkan "-"

  @positive @priority-medium @REQ-004 @screen-MB-01 @TC-P-005
  Scenario: TC-P-005 — Selector "Tampilkan N data" menyediakan opsi 10/20/50/100
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Selector Tampilkan data" [teks "Tampilkan 20 data" / combobox jumlah data]
    And user expect "Opsi" [teks "Tampilkan 10 data", "20", "50", "100"]
    Then Opsi 10, 20, 50, dan 100 data tersedia
    And Memilih opsi mengubah jumlah baris maksimum per halaman

  @positive @priority-medium @REQ-004 @screen-MB-01 @TC-P-006
  Scenario: TC-P-006 — Paginasi menampilkan ringkasan "Menampilkan x-y data dari N data" dan berpindah halaman
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Jumlah data > ukuran halaman (staging 28 data per 2026-12-02)
    When user navigate "Master Barang" [/master/barang]
    And user expect "Ringkasan paginasi" [teks /Menampilkan \d+.\d+ data dari \d+ data/]
    And user click "Halaman berikutnya" [kontrol paginasi halaman 2]
    Then Ringkasan paginasi tampil (contoh "Menampilkan 1–20 data dari 28 data")
    And Halaman 2 menampilkan data lanjutan dan ringkasan ter-update

  @positive @priority-medium @REQ-005 @screen-MB-02 @TC-P-007
  Scenario: TC-P-007 — Panel Filter menampilkan seluruh field dan tombol Reset/Terapkan
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Filter" [role=button name="Filter" (atau link)]
    Then Tampil input "Masukkan Kode SKU", "Masukkan Nama Barang", dropdown "Pilih Kemasan", input "Masukkan Kubikasi", "Masukkan Berat", dropdown "Pilih Status", tombol "Reset" dan "Terapkan"

  @positive @priority-high @REQ-006 @screen-MB-01 @screen-MB-02 @TC-P-008
  Scenario: TC-P-008 — Filter Kode SKU + Terapkan mempersempit daftar
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Barang AUTOTEST-20261202-NBA ada
    When user navigate "Master Barang" [/master/barang]
    And user click "Filter" [role=button name="Filter"]
    And user fill "Kode SKU" [placeholder "Masukkan Kode SKU" = AUTOTEST-20261202-NBA]
    And user click "Terapkan" [role=button name="Terapkan"]
    Then Daftar hanya memuat barang dengan Kode SKU yang cocok (AUTOTEST-20261202-NBA)

  # Revisi 2026-12-14 SPEC-DRIFT: toast 1 barang tanpa angka.
  @positive @priority-high @REQ-008 @REQ-010 @REQ-014 @screen-MB-03 @screen-MB-01 @TC-P-009
  Scenario: TC-P-009 — Tambah satu barang dengan Nilai Barang berhasil disimpan
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Kode SKU AUTOTEST-20261202-NBA belum ada
    And Master Kemasan memiliki opsi "Kardus"
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Kode SKU baris 1" [#kodeSku-N (N=indeks baris) | value=AUTOTEST-20261202-NBA]
    And user fill "Nama Barang baris 1" [#name-N | value=AUTOTEST-20261202-20261202 Barang Nilai Master]
    And user select "Kemasan baris 1" [dropdown "Pilih Kemasan" -> opsi "Kardus" | value=Kardus]
    And user fill "Berat (Kg) baris 1" [#beratKg-N | value=10]
    And user fill "Panjang (cm)" [#panjangCm-N | value=50]
    And user fill "Lebar (cm)" [#lebarCm-N | value=40]
    And user fill "Tinggi (cm)" [#tinggiCm-N | value=30]
    And user fill "Nilai Barang (Rp) baris 1" [#nilaiBarang-N | value=100000]
    And user click "Simpan" [role=button name="Simpan"]
    Then POST /api/barangs 201 dengan payload items[0] berisi nilaiBarang 100000 (kodeSku, name, kemasanId, beratKg, panjangCm, lebarCm, tinggiCm)
    And Toast "Data berhasil disimpan" + "Barang baru telah ditambahkan" (N=1 tanpa angka; N>=2 "N barang baru telah ditambahkan")
    And Redirect ke /master/barang; barang tampil di daftar dengan "Rp. 100.000"

  @positive @priority-high @REQ-008 @REQ-010 @REQ-014 @screen-MB-03 @screen-MB-01 @TC-P-010
  Scenario: TC-P-010 — Tambah dua barang sekaligus (satu bernilai, satu tanpa nilai) via Tambah Baris Input
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Kode SKU AUTOTEST-20261202-NBA dan AUTOTEST-20261202-NBB belum ada
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Kode SKU baris 1" [#kodeSku-N (N=indeks baris) | value=AUTOTEST-20261202-NBA]
    And user fill "Nama Barang baris 1" [#name-N | value=AUTOTEST-20261202-20261202 Barang Nilai Master]
    And user select "Kemasan baris 1" [dropdown "Pilih Kemasan" -> opsi "Kardus" | value=Kardus]
    And user fill "Berat (Kg) baris 1" [#beratKg-N | value=10]
    And user fill "Panjang (cm)" [#panjangCm-N | value=50]
    And user fill "Lebar (cm)" [#lebarCm-N | value=40]
    And user fill "Tinggi (cm)" [#tinggiCm-N | value=30]
    And user fill "Nilai Barang (Rp) baris 1" [#nilaiBarang-N | value=100000]
    And user click "Tambah Baris Input" [role=button name="Tambah Baris Input"]
    And user fill "Kode SKU baris 2" [#kodeSku-N (N=indeks baris) | value=AUTOTEST-20261202-NBB]
    And user fill "Nama Barang baris 2" [#name-N | value=AUTOTEST-20261202-20261202 Barang Tanpa Nilai]
    And user select "Kemasan baris 2" [dropdown "Pilih Kemasan" -> opsi "Kardus" | value=Kardus]
    And user fill "Berat (Kg) baris 2" [#beratKg-N | value=10]
    And user fill "Panjang (cm)" [#panjangCm-N | value=50]
    And user fill "Lebar (cm)" [#lebarCm-N | value=40]
    And user fill "Tinggi (cm)" [#tinggiCm-N | value=30]
    And user click "Simpan" [role=button name="Simpan"]
    Then POST /api/barangs 201; payload items 2 elemen: NBA nilaiBarang 100000 dan NBB nilaiBarang null
    And Toast "Data berhasil disimpan" + "2 barang baru telah ditambahkan"
    And Redirect ke /master/barang; NBA "Rp. 100.000", NBB "-"

  @positive @priority-high @REQ-010 @REQ-014 @screen-MB-03 @TC-P-011
  Scenario: TC-P-011 — Nilai Barang opsional: barang tanpa nilai tersimpan dan payload nilaiBarang null
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Kode SKU AUTOTEST-20261202-NBB belum ada
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Kode SKU baris 1" [#kodeSku-N (N=indeks baris) | value=AUTOTEST-20261202-NBB]
    And user fill "Nama Barang baris 1" [#name-N | value=AUTOTEST-20261202-20261202 Barang Tanpa Nilai]
    And user select "Kemasan baris 1" [dropdown "Pilih Kemasan" -> opsi "Kardus" | value=Kardus]
    And user fill "Berat (Kg) baris 1" [#beratKg-N | value=10]
    And user fill "Panjang (cm)" [#panjangCm-N | value=50]
    And user fill "Lebar (cm)" [#lebarCm-N | value=40]
    And user fill "Tinggi (cm)" [#tinggiCm-N | value=30]
    And user click "Simpan" [role=button name="Simpan"]
    Then Tidak ada pesan error pada Nilai Barang
    And POST /api/barangs 201 dengan nilaiBarang null
    And Daftar menampilkan "-" pada Nilai Barang

  @positive @priority-medium @REQ-008 @screen-MB-03 @TC-P-012
  Scenario: TC-P-012 — Tombol Tambah Baris Input menambah satu baris input
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user click "Tambah Baris Input" [role=button name="Tambah Baris Input"]
    Then Muncul baris input kedua dengan field Kode SKU, Nama Barang, Kemasan, Berat, Panjang, Lebar, Tinggi, Kubikasi, Nilai Barang (Rp)

  @positive @priority-high @REQ-012 @screen-MB-03 @TC-P-013
  Scenario: TC-P-013 — Kubikasi terhitung otomatis dari Panjang x Lebar x Tinggi
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Panjang" [#panjangCm-N = 50]
    And user fill "Lebar" [#lebarCm-N = 40]
    And user fill "Tinggi" [#tinggiCm-N = 30]
    Then Field Kubikasi (m³) menampilkan 0,06
    And Field Kubikasi read-only

  @positive @priority-medium @REQ-008 @screen-MB-03 @TC-P-014
  Scenario: TC-P-014 — Halaman Tambah Barang memiliki tombol Import Data, Batal, Simpan
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    Then Tombol "Import Data", "Batal", dan "Simpan" tampil

  @positive @priority-medium @REQ-015 @screen-MB-03 @screen-MB-01 @TC-P-015
  Scenario: TC-P-015 — Batal pada form Tambah Barang tidak menyimpan data
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Kode SKU" [#kodeSku-N = AUTOTEST-20261202-BATAL]
    And user click "Batal" [role=button name="Batal"]
    Then Kembali ke daftar Master Barang (diasumsikan /master/barang)
    And Barang AUTOTEST-20261202-BATAL tidak ada di daftar (tidak ada POST /api/barangs)

  @positive @priority-high @REQ-016 @screen-MB-01 @screen-MB-04 @TC-P-016
  Scenario: TC-P-016 — Hapus data menampilkan dialog konfirmasi
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Barang AUTOTEST-20261202-NBB ada
    When user navigate "Master Barang" [/master/barang]
    And user fill "Filter Kode SKU" [Filter > "Masukkan Kode SKU" = AUTOTEST-20261202-NBB]
    And user click "Terapkan" [role=button name="Terapkan"]
    And user click "Hapus data" [button "Hapus data" pada baris]
    Then Dialog "Hapus data?" dengan teks "Data yang telah dihapus tidak dapat dikembalikan"
    And Tombol "Batal" dan "Hapus" tampil

  @positive @priority-high @REQ-016 @REQ-017 @screen-MB-01 @screen-MB-04 @TC-P-017
  Scenario: TC-P-017 — Hapus barang menghapus permanen dari daftar
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Barang AUTOTEST-20261202-NBB ada (data buatan run ini)
    When user navigate "Master Barang" [/master/barang]
    And user fill "Filter Kode SKU" [Filter > "Masukkan Kode SKU" = AUTOTEST-20261202-NBB]
    And user click "Terapkan" [role=button name="Terapkan"]
    And user click "Hapus data" [button "Hapus data"]
    And user click "Hapus" [dialog > role=button name="Hapus"]
    Then DELETE /api/barangs/{id} 204
    And Toast "Data berhasil dihapus" + "Data telah berhasil dihapus dari sistem"
    And Barang hilang permanen dari daftar (bukan sekadar Tidak Aktif)

  @positive @priority-high @REQ-018 @screen-MB-05 @screen-MB-01 @TC-P-018
  Scenario: TC-P-018 — Edit data: isi Nilai Barang pada barang yang semula kosong
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Barang AUTOTEST-20261202-NBB (tanpa nilai) ada
    When user navigate "Master Barang" [/master/barang]
    And user fill "Filter Kode SKU" [Filter > Kode SKU = AUTOTEST-20261202-NBB]
    And user click "Terapkan" [role=button name="Terapkan"]
    And user click "Edit data" [button "Edit data" pada baris]
    And user fill "Nilai Barang (Rp)" [#nilaiBarang-N = 250000]
    And user click "Simpan" [role=button name="Simpan"]
    Then Perubahan tersimpan; daftar menampilkan "Rp. 250.000"

  @positive @priority-high @REQ-018 @screen-MB-05 @screen-MB-01 @TC-P-019
  Scenario: TC-P-019 — Edit data: mengosongkan Nilai Barang mengirim nilaiBarang null
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Barang AUTOTEST-20261202-NBA (nilai 100000) ada
    When user navigate "Master Barang" [/master/barang]
    And user fill "Filter Kode SKU" [Filter > Kode SKU = AUTOTEST-20261202-NBA]
    And user click "Terapkan" [role=button name="Terapkan"]
    And user click "Edit data" [button "Edit data"]
    And user fill "Nilai Barang (Rp)" [#nilaiBarang-N = (kosong)]
    And user click "Simpan" [role=button name="Simpan"]
    Then PATCH /api/barangs/{id} dengan nilaiBarang null berhasil
    And Kolom Nilai Barang barang tersebut menjadi "-"

  @positive @priority-high @REQ-019 @screen-MB-06 @TC-P-020
  Scenario: TC-P-020 — Dampak Buat Order: nilai master tampil teks = master x Jumlah (FTL)
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Barang AUTOTEST-20261202-NBA (nilai master 100000) ada
    And Wizard Buat Order FTL di Step 2, barang NBA dipilih via Pilih Barang, "Tambahkan Asuransi" dicentang
    When user navigate "Buat Order" [/order/buat]
    And user fill "Jumlah NBA" [kolom Jumlah baris NBA = 3]
    Then Nilai Barang NBA tampil sebagai teks "Rp 300.000" (100.000 x 3), bukan input
    And Mengosongkan Jumlah mengembalikan teks "Rp 100.000" (nilai per koli)

  @positive @priority-high @REQ-020 @screen-MB-06 @TC-P-021
  Scenario: TC-P-021 — Dampak Buat Order: barang tanpa nilai master wajib input manual kumulatif
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Barang AUTOTEST-20261202-NBB (tanpa nilai master) ada
    And Wizard Buat Order FTL Step 2, NBB dipilih, "Tambahkan Asuransi" dicentang
    When user navigate "Buat Order" [/order/buat]
    And user fill "Nilai Barang NBB" [textbox "Nilai Barang <SKU>" = 500000]
    And user fill "Jumlah NBB" [kolom Jumlah = 2 lalu 5]
    Then Textbox "Nilai Barang <SKU>" tampil kosong saat asuransi dicentang
    And Nilai manual kumulatif: mengubah Jumlah 2 ke 5 tidak mengubah 500.000
    And Nilai manual tidak disimpan ke Master Barang (kolom Nilai Barang master tetap "-")

  # ==========================================================================
  # NEGATIVE
  # ==========================================================================

  @negative @priority-high @REQ-009 @screen-MB-03 @TC-N-001
  Scenario: TC-N-001 — Simpan form kosong menampilkan 7 pesan required
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user click "Simpan" [role=button name="Simpan"]
    Then Pesan inline: "Kode SKU harus diisi", "Nama Barang harus diisi", "Kemasan harus dipilih", "Berat harus diisi", "Panjang harus diisi", "Lebar harus diisi", "Tinggi harus diisi"
    And Tidak ada pesan untuk Nilai Barang
    And Tidak ada POST /api/barangs; tetap di halaman

  @negative @priority-medium @REQ-009 @screen-MB-03 @TC-N-002
  Scenario: TC-N-002 — Hanya field Kode SKU dikosongkan: muncul pesan "Kode SKU harus diisi"
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Seluruh field wajib kecuali Kode SKU" [#kodeSku-N, #name-N, Pilih Kemasan, #beratKg-N, #panjangCm-N, #lebarCm-N, #tinggiCm-N]
    And user click "Simpan" [role=button name="Simpan"]
    Then Pesan "Kode SKU harus diisi" tampil pada field Kode SKU
    And Tidak ada POST /api/barangs

  @negative @priority-medium @REQ-009 @screen-MB-03 @TC-N-003
  Scenario: TC-N-003 — Hanya field Nama Barang dikosongkan: muncul pesan "Nama Barang harus diisi"
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Seluruh field wajib kecuali Nama Barang" [#kodeSku-N, #name-N, Pilih Kemasan, #beratKg-N, #panjangCm-N, #lebarCm-N, #tinggiCm-N]
    And user click "Simpan" [role=button name="Simpan"]
    Then Pesan "Nama Barang harus diisi" tampil pada field Nama Barang
    And Tidak ada POST /api/barangs

  @negative @priority-medium @REQ-009 @screen-MB-03 @TC-N-004
  Scenario: TC-N-004 — Hanya field Kemasan dikosongkan: muncul pesan "Kemasan harus dipilih"
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Seluruh field wajib kecuali Kemasan" [#kodeSku-N, #name-N, Pilih Kemasan, #beratKg-N, #panjangCm-N, #lebarCm-N, #tinggiCm-N]
    And user click "Simpan" [role=button name="Simpan"]
    Then Pesan "Kemasan harus dipilih" tampil pada field Kemasan
    And Tidak ada POST /api/barangs

  @negative @priority-medium @REQ-009 @screen-MB-03 @TC-N-005
  Scenario: TC-N-005 — Hanya field Berat dikosongkan: muncul pesan "Berat harus diisi"
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Seluruh field wajib kecuali Berat" [#kodeSku-N, #name-N, Pilih Kemasan, #beratKg-N, #panjangCm-N, #lebarCm-N, #tinggiCm-N]
    And user click "Simpan" [role=button name="Simpan"]
    Then Pesan "Berat harus diisi" tampil pada field Berat
    And Tidak ada POST /api/barangs

  @negative @priority-medium @REQ-009 @screen-MB-03 @TC-N-006
  Scenario: TC-N-006 — Hanya field Panjang dikosongkan: muncul pesan "Panjang harus diisi"
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Seluruh field wajib kecuali Panjang" [#kodeSku-N, #name-N, Pilih Kemasan, #beratKg-N, #panjangCm-N, #lebarCm-N, #tinggiCm-N]
    And user click "Simpan" [role=button name="Simpan"]
    Then Pesan "Panjang harus diisi" tampil pada field Panjang
    And Tidak ada POST /api/barangs

  @negative @priority-medium @REQ-009 @screen-MB-03 @TC-N-007
  Scenario: TC-N-007 — Hanya field Lebar dikosongkan: muncul pesan "Lebar harus diisi"
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Seluruh field wajib kecuali Lebar" [#kodeSku-N, #name-N, Pilih Kemasan, #beratKg-N, #panjangCm-N, #lebarCm-N, #tinggiCm-N]
    And user click "Simpan" [role=button name="Simpan"]
    Then Pesan "Lebar harus diisi" tampil pada field Lebar
    And Tidak ada POST /api/barangs

  @negative @priority-medium @REQ-009 @screen-MB-03 @TC-N-008
  Scenario: TC-N-008 — Hanya field Tinggi dikosongkan: muncul pesan "Tinggi harus diisi"
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Seluruh field wajib kecuali Tinggi" [#kodeSku-N, #name-N, Pilih Kemasan, #beratKg-N, #panjangCm-N, #lebarCm-N, #tinggiCm-N]
    And user click "Simpan" [role=button name="Simpan"]
    Then Pesan "Tinggi harus diisi" tampil pada field Tinggi
    And Tidak ada POST /api/barangs

  @negative @priority-high @REQ-013 @screen-MB-03 @TC-N-009
  Scenario: TC-N-009 — Kode SKU duplikat ditolak dengan pesan "Kode SKU sudah ada"
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Barang AUTOTEST-20261202-NBA sudah ada
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Kode SKU baris 1" [#kodeSku-N (N=indeks baris) | value=AUTOTEST-20261202-NBA]
    And user fill "Nama Barang baris 1" [#name-N | value=AUTOTEST-20261202-20261202 Duplikat]
    And user select "Kemasan baris 1" [dropdown "Pilih Kemasan" -> opsi "Kardus" | value=Kardus]
    And user fill "Berat (Kg) baris 1" [#beratKg-N | value=10]
    And user fill "Panjang (cm)" [#panjangCm-N | value=50]
    And user fill "Lebar (cm)" [#lebarCm-N | value=40]
    And user fill "Tinggi (cm)" [#tinggiCm-N | value=30]
    And user click "Simpan" [role=button name="Simpan"]
    Then POST /api/barangs 409
    And Pesan inline "Kode SKU sudah ada" pada field Kode SKU
    And Tetap di halaman Tambah Barang (tanpa redirect)

  @negative @priority-medium @REQ-016 @screen-MB-04 @screen-MB-01 @TC-N-010
  Scenario: TC-N-010 — Batal pada dialog Hapus tidak menghapus barang
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Barang AUTOTEST-20261202-NBB ada
    When user navigate "Master Barang" [/master/barang]
    And user fill "Filter Kode SKU" [Filter > Kode SKU = AUTOTEST-20261202-NBB]
    And user click "Terapkan" [role=button name="Terapkan"]
    And user click "Hapus data" [button "Hapus data"]
    And user click "Batal" [dialog > role=button name="Batal"]
    Then Dialog tertutup
    And Tidak ada DELETE /api/barangs; barang tetap ada di daftar

  @negative @priority-high @REQ-020 @screen-MB-06 @TC-N-011
  Scenario: TC-N-011 — Dampak Buat Order: Nilai Barang manual kosong menahan Selanjutnya
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Barang AUTOTEST-20261202-NBB (tanpa nilai master) dipilih di Step 2 FTL, asuransi dicentang
    When user click "Selanjutnya" [role=button name="Selanjutnya"]
    Then Tetap di Step 2
    And Error inline "Nilai Barang harus diisi"

  @negative @priority-high @REQ-020 @screen-MB-06 @TC-N-012
  Scenario: TC-N-012 — Dampak Buat Order: Nilai Barang manual 0 ditolak
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Barang AUTOTEST-20261202-NBB dipilih di Step 2 FTL, asuransi dicentang
    When user fill "Nilai Barang NBB" [textbox "Nilai Barang <SKU>" = 0]
    And user click "Selanjutnya" [role=button name="Selanjutnya"]
    Then Tetap di Step 2 dengan error "Nilai Barang harus diisi" (0 ditolak di Buat Order, walau 0 diterima di Master)

  # ==========================================================================
  # EDGE
  # ==========================================================================

  @edge @priority-medium @REQ-011 @screen-MB-03 @TC-E-001
  Scenario: TC-E-001 — Sanitasi Nilai Barang: ketikan "abc" menjadi (kosong)
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Nilai Barang (Rp)" [#nilaiBarang-N = abc]
    Then Isi field Nilai Barang menjadi (kosong) (hanya digit bulat; tanda minus dan titik dibuang)

  @edge @priority-medium @REQ-011 @screen-MB-03 @TC-E-002
  Scenario: TC-E-002 — Sanitasi Nilai Barang: ketikan "-500" menjadi 500
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Nilai Barang (Rp)" [#nilaiBarang-N = -500]
    Then Isi field Nilai Barang menjadi 500 (hanya digit bulat; tanda minus dan titik dibuang)

  @edge @priority-medium @REQ-011 @screen-MB-03 @TC-E-003
  Scenario: TC-E-003 — Sanitasi Nilai Barang: ketikan "12.5" menjadi 125
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Nilai Barang (Rp)" [#nilaiBarang-N = 12.5]
    Then Isi field Nilai Barang menjadi 125 (hanya digit bulat; tanda minus dan titik dibuang)

  @edge @priority-medium @REQ-010 @REQ-011 @screen-MB-03 @TC-E-004
  Scenario: TC-E-004 — Nilai Barang 0 diterima pada Master Barang
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Kode SKU AUTOTEST-20261202-ZERO belum ada
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Kode SKU baris 1" [#kodeSku-N (N=indeks baris) | value=AUTOTEST-20261202-ZERO]
    And user fill "Nama Barang baris 1" [#name-N | value=AUTOTEST-20261202-20261202 Barang Nol]
    And user select "Kemasan baris 1" [dropdown "Pilih Kemasan" -> opsi "Kardus" | value=Kardus]
    And user fill "Berat (Kg) baris 1" [#beratKg-N | value=10]
    And user fill "Panjang (cm)" [#panjangCm-N | value=50]
    And user fill "Lebar (cm)" [#lebarCm-N | value=40]
    And user fill "Tinggi (cm)" [#tinggiCm-N | value=30]
    And user fill "Nilai Barang (Rp) baris 1" [#nilaiBarang-N | value=0]
    And user click "Simpan" [role=button name="Simpan"]
    Then Nilai "0" diterima tanpa error validasi (tidak ada pesan pada Nilai Barang)
    And Tampilan kolom Nilai Barang untuk 0 (mis. "Rp. 0" atau "-") tidak diverifikasi: catat apa adanya

  @edge @priority-medium @REQ-012 @screen-MB-03 @TC-E-005
  Scenario: TC-E-005 — Field Kubikasi bersifat read-only
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user fill "Kubikasi" [field Kubikasi (m³) = 9 (coba ketik)]
    Then Field Kubikasi tidak dapat diubah manual (read-only)

  @edge @priority-medium @REQ-019 @REQ-020 @screen-MB-06 @TC-E-006
  Scenario: TC-E-006 — Jumlah kosong menampilkan nilai per koli di Buat Order
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Asuransi dicentang di Step 2 FTL; barang NBA (master 100000) dan NBB (tanpa nilai) dipilih; Jumlah kosong
    When user expect "Nilai Barang NBA" [teks "Rp 100.000"]
    And user expect "Nilai Barang NBB" [textbox "Nilai Barang <SKU>" dengan kolom "Rp" kosong]
    Then Ekspektasi (sesuai, diputuskan user 2026-12-02): saat Jumlah kosong, barang bernilai master menampilkan nilai per koli "Rp 100.000" dan barang tanpa nilai menampilkan kolom Rp kosong

  @edge @priority-high @REQ-019 @REQ-020 @screen-MB-06 @TC-E-007
  Scenario: TC-E-007 — Dampak Buat Order: nilai manual dipertahankan dan nilai master dihitung ulang saat toggle asuransi
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Step 2 FTL: NBA Jumlah 3 (Rp 300.000), NBB nilai manual 500000
    When user uncheck "Tambahkan Asuransi" [role=checkbox name="Tambahkan Asuransi"]
    And user expect "Kolom Nilai Barang" [tidak tampil]
    And user check "Tambahkan Asuransi" [role=checkbox name="Tambahkan Asuransi"]
    Then Setelah uncheck kolom Nilai Barang hilang dan validasi wajib hilang
    And Setelah check ulang: NBA "Rp 300.000" (dihitung ulang) dan NBB tetap 500.000

  @edge @priority-low @REQ-007 @screen-MB-02 @TC-E-008
  Scenario: TC-E-008 — Eksplorasi: tombol Reset pada Panel Filter
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    And Filter Kode SKU sudah diterapkan
    When user navigate "Master Barang" [/master/barang]
    And user click "Filter" [role=button name="Filter"]
    And user click "Reset" [role=button name="Reset"]
    Then Tidak error; catat apakah field filter dikosongkan dan daftar kembali ke default

  @edge @priority-low @REQ-005 @screen-MB-02 @TC-E-009
  Scenario: TC-E-009 — Eksplorasi: filter Nama Barang, Kemasan, Kubikasi, Berat, Status
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Filter" [role=button name="Filter"]
    And user fill "Nama Barang" [placeholder "Masukkan Nama Barang"]
    And user click "Terapkan" [role=button name="Terapkan"]
    Then Tidak error; catat hasil filter per field (pencocokan penuh/sebagian tidak diketahui)

  @edge @priority-low @REQ-021 @screen-MB-01 @TC-E-010
  Scenario: TC-E-010 — Eksplorasi: tombol Riwayat
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Riwayat" [teks/link "Riwayat"]
    Then Navigasi/panel Riwayat terbuka tanpa error; catat isinya

  @edge @priority-low @REQ-022 @screen-MB-03 @TC-E-011
  Scenario: TC-E-011 — Eksplorasi: tombol Import Data
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Tambah Barang" [teks "Tambah Barang"]
    And user click "Import Data" [role=button name="Import Data"]
    Then Modal/aksi impor terbuka tanpa error; catat format yang diminta. Jangan unggah data apa pun

  # ==========================================================================
  # STRESS
  # ==========================================================================

  @stress @priority-low @REQ-004 @screen-MB-01 @TC-S-001
  Scenario: TC-S-001 — Daftar dengan ukuran halaman 100 data dirender tanpa error
    Given Login sebagai Admin Utama (akun env.md #1) di staging
    When user navigate "Master Barang" [/master/barang]
    And user click "Selector Tampilkan data" [teks "Tampilkan 20 data"]
    And user click "Opsi 100" [teks "Tampilkan 100 data"]
    Then Tabel dirender dengan hingga 100 baris, ringkasan paginasi sesuai, tanpa error
