# ============================================================================
# OMS017 - Penugasan Tracking
# Sumber : output/oms017-penugasan-tracking/oms017-penugasan-tracking.analysis.md
#          (105 Requirements termasuk REQ-065a..c dan REQ-081..102, 7 User Flows, 22 layar desain + 4 layar live SP-*, A-01..A-15 / D-01..D-31)
#  - Revisi 2026-11-27: improvement Simpan Parsial Penugasan (UF-07). Setelah simpan tidak ada toast;
#    dialog "Konfirmasi Penugasan" sebelum simpan dan pop-up "Penugasan Berhasil" sesudahnya.
#    Skenario bug-candidate PARSIAL-xx menulis expected = perilaku yang benar (lihat notes JSON).
# Catatan:
#  - Assertion status memakai pola alternatif/regex karena penamaan status ganda
#    (A-01 / D-02): "Belum Berangkat|Menunggu Proses", "Dalam Perjalanan|Selesai Muat",
#    "Selesai|Selesai Bongkar".
#  - Halaman "Isi Data Tracking" tidak memiliki desain (D-17) -> selector asumsi
#    (data-testid usulan) didokumentasikan pada file .scenarios.json.
#  - Teks pesan error tidak di-assert literal (D-07); yang di-assert adalah
#    kemunculan error/alert dan blokir penyimpanan.
#  - Tag: @positive|@negative|@edge|@stress + @priority-* + @REQ-* + @screen-* + @TC-*
# ============================================================================

Feature: OMS017 Penugasan Tracking
  Sebagai pengguna OMS (Shipper pengelola vendor, Vendor, atau Pengurus/Admin)
  Saya ingin mengelola penugasan armada/sopir dan mengisi data tracking order
  Sehingga status pengiriman FTL/LTL/FCL/LCL dapat dipantau sampai selesai

  Background:
    Given aplikasi TMS tersedia dan dapat diakses
    And data master kota, armada, sopir, dan pelayaran tersedia

  # ==========================================================================
  # POSITIVE - AREA 1: HAK AKSES & AKTOR (REQ-001 s.d. REQ-003, REQ-050)
  # ==========================================================================

  @positive @priority-high @REQ-001 @screen-127 @TC-P-001
  Scenario: Shipper pengelola vendor memiliki akses penuh pada order vendor kelolaannya
    Given user login sebagai "Shipper" yang mengelola vendor "JNE"
    And user berada di halaman "Penugasan Tracking"
    When user mengklik tombol "Aksi" pada baris order bervendor "JNE"
    Then sistem menampilkan "Detail Penugasan"
    And sistem menampilkan "Edit Penugasan"
    And sistem menampilkan "Isi Data Tracking"
    And sistem menampilkan "Riwayat Perubahan"
    And tombol "Tambah Penugasan" dalam keadaan enabled

  @positive @priority-high @REQ-003 @REQ-007 @screen-128 @TC-P-002
  Scenario: Akun Vendor memiliki akses penuh pada modul Penugasan Tracking
    Given user login sebagai "Vendor"
    And user berada di halaman "Penugasan Tracking"
    When user mengklik tombol "Aksi" pada baris "ORD76392092"
    Then sistem menampilkan menu aksi Penugasan Tracking sesuai jenis order dan status baris
    And seluruh menu aksi dalam keadaan enabled

  @positive @priority-medium @REQ-050 @screen-isi-data-tracking @TC-P-003
  Scenario: Pengurus/Admin web dapat membuka form pengisian data tracking
    Given user login sebagai "Pengurus" dengan akses penuh
    And user berada di halaman "Penugasan Tracking"
    When user mengklik menu aksi "Isi Data Tracking" pada baris "ORD19283005"
    Then user diarahkan ke halaman "Isi Data Tracking"
    And sistem menampilkan form pengisian tahap tracking dalam keadaan enabled

  # ==========================================================================
  # POSITIVE - AREA 2: DAFTAR PENUGASAN TRACKING (REQ-004 s.d. REQ-008)
  # ==========================================================================

  @positive @priority-high @REQ-004 @screen-127 @TC-P-004
  Scenario: Daftar penugasan menampilkan maksimal 20 baris per halaman
    Given tersedia 30 data penugasan tracking
    And user login sebagai "Vendor"
    When user berada di halaman "Penugasan Tracking"
    Then sistem menampilkan maksimal 20 baris pada tabel penugasan
    And sistem menampilkan "Menampilkan 1 - 20 data dari 30 data"
    And kontrol pagination ditampilkan

  @positive @priority-medium @REQ-004 @screen-127 @TC-P-005
  Scenario: Pindah ke halaman berikutnya melalui pagination
    Given tersedia 30 data penugasan tracking
    And user berada di halaman "Penugasan Tracking"
    When user mengklik tombol "2" pada kontrol pagination
    Then sistem menampilkan 10 baris pada tabel penugasan
    And sistem menampilkan "Menampilkan 21 - 30 data dari 30 data"

  @positive @priority-medium @REQ-005 @screen-127 @TC-P-006
  Scenario: Urutan data terbaru berada pada posisi teratas
    Given terdapat penugasan baru "ORD99999001" yang dibuat paling akhir
    When user berada di halaman "Penugasan Tracking"
    Then baris pertama tabel penugasan menampilkan "ORD99999001"

  @positive @priority-high @REQ-006 @REQ-028 @screen-127 @TC-P-007
  Scenario: Tabel menampilkan empat kolom sesuai ketentuan
    Given user berada di halaman "Penugasan Tracking"
    Then sistem menampilkan kolom "ID Order"
    And sistem menampilkan kolom "Rute"
    And sistem menampilkan kolom "No. Polisi/No. Kontainer"
    And sistem menampilkan kolom "Status"
    And baris "ORD82090192" menampilkan badge jenis shipment "LTL"
    And baris "ORD82090192" menampilkan rute "Kota Surabaya - Kota Malang"
    And baris "ORD82090192" menampilkan nopol "L 1892 PGS" dan sopir "Murtiono"

  # Revisi 2026-12-14 SPEC-DRIFT: Isi Kendala/Alihkan Armada hanya pada tenant dengan TMS.
  @positive @priority-high @REQ-007 @screen-128 @TC-P-008
  Scenario: Action menu pada baris FTL berstatus belum Selesai menampilkan lima opsi (OMS-only) atau tujuh opsi (tenant dengan TMS)
    Given user berada di halaman "Penugasan Tracking"
    When user mengklik tombol "Aksi" pada baris FTL berstatus "Belum Berangkat"
    Then sistem menampilkan "Detail"
    And sistem menampilkan "Bagikan Tracking"
    And sistem menampilkan "Edit"
    And sistem menampilkan "Isi Data Tracking"
    And sistem menampilkan "Riwayat Perubahan"
    And bila tenant memiliki produk TMS sistem menampilkan "Isi Kendala" dan "Alihkan Armada"
    But bila tenant OMS-only sistem tidak menampilkan "Isi Kendala" dan "Alihkan Armada"

  # Revisi 2026-12-14 SPEC-DRIFT: Isi Kendala hanya pada tenant dengan TMS.
  @positive @priority-medium @REQ-007 @screen-129 @TC-P-009
  Scenario: Action menu pada baris FCL/LCL Door to Door atau CY to Door belum Selesai menampilkan enam opsi (OMS-only) atau tujuh opsi (dengan TMS) termasuk Penugasan Sopir Bongkar
    Given user berada di halaman "Penugasan Tracking"
    When user mengklik tombol "Aksi" pada baris FCL "Door to Door" berstatus "Belum Berangkat"
    Then sistem menampilkan "Detail"
    And sistem menampilkan "Bagikan Tracking"
    And sistem menampilkan "Edit"
    And sistem menampilkan "Isi Data Tracking"
    And sistem menampilkan "Penugasan Sopir Bongkar"
    And sistem menampilkan "Riwayat Perubahan"
    And bila tenant memiliki produk TMS sistem menampilkan "Isi Kendala"
    But sistem tidak menampilkan "Alihkan Armada"
    And bila tenant OMS-only sistem tidak menampilkan "Isi Kendala"

  @positive @priority-high @REQ-008 @screen-127 @screen-134 @TC-P-010
  Scenario: Tombol Tambah Penugasan mengarahkan ke halaman Tambah Penugasan
    Given user login sebagai "Vendor"
    And user berada di halaman "Penugasan Tracking"
    When user mengklik tombol "Tambah Penugasan"
    Then user diarahkan ke halaman "Tambah Penugasan"
    And sistem menampilkan "Pilih Order"

  @positive @priority-medium @REQ-006 @REQ-016 @REQ-020 @REQ-021 @REQ-022 @screen-127 @TC-P-011
  Scenario: Badge status ditampilkan pada setiap baris penugasan
    Given user berada di halaman "Penugasan Tracking"
    Then baris "ORD82090192" menampilkan badge status yang cocok dengan pola "Belum Berangkat|Menunggu Proses"
    And baris "ORD19283005" menampilkan badge status yang cocok dengan pola "Dalam Perjalanan|Selesai Muat"
    And baris "ORD00986289" menampilkan badge status yang cocok dengan pola "Selesai|Selesai Bongkar"

  # Revisi 2026-12-14 SPEC-DRIFT: Isi Kendala hanya pada tenant dengan TMS.
  @positive @priority-low @REQ-007 @screen-139 @TC-P-012
  Scenario: Action menu baris FCL/LCL Door to CY belum Selesai menampilkan lima opsi (OMS-only) atau enam opsi (dengan TMS) tanpa Penugasan Sopir Bongkar
    Given user berada di halaman "Penugasan Tracking"
    When user mengklik tombol "Aksi" pada baris LCL "Door to CY" berstatus "Dalam Perjalanan"
    Then sistem menampilkan "Detail"
    And sistem menampilkan "Bagikan Tracking"
    And sistem menampilkan "Edit"
    And sistem menampilkan "Isi Data Tracking"
    And sistem menampilkan "Riwayat Perubahan"
    And bila tenant memiliki produk TMS sistem menampilkan "Isi Kendala"
    But sistem tidak menampilkan "Penugasan Sopir Bongkar"
    And sistem tidak menampilkan "Alihkan Armada"
    And bila tenant OMS-only sistem tidak menampilkan "Isi Kendala"

  # ==========================================================================
  # POSITIVE - AREA 3: FILTER DAFTAR (REQ-009 s.d. REQ-019)
  # ==========================================================================

  @positive @priority-high @REQ-009 @screen-127 @TC-P-013
  Scenario: Filter data berdasarkan ID Order
    Given user berada di halaman "Penugasan Tracking"
    When user mengisi field "ID Order" dengan "ORD76392092"
    And user mengklik tombol "Terapkan"
    Then seluruh baris tabel menampilkan ID Order "ORD76392092"

  @positive @priority-medium @REQ-011 @screen-127 @TC-P-014
  Scenario: Filter Kota Asal menggunakan opsi dari data master kota
    Given user berada di halaman "Penugasan Tracking"
    When user mengklik field "Kota Asal"
    Then opsi dropdown berasal dari data master kota
    When user memilih "Kota Surabaya" pada field "Kota Asal"
    And user mengklik tombol "Terapkan"
    Then seluruh baris tabel menampilkan kota asal "Kota Surabaya"

  @positive @priority-medium @REQ-013 @screen-127 @TC-P-015
  Scenario: Filter berdasarkan No. Polisi atau No. Kontainer
    Given user berada di halaman "Penugasan Tracking"
    When user mengisi field "No. Polisi/No. Kontainer" dengan "CNT728900287"
    And user mengklik tombol "Terapkan"
    Then seluruh baris tabel menampilkan nomor "CNT728900287"

  @positive @priority-medium @REQ-014 @screen-127 @TC-P-016
  Scenario: Filter berdasarkan nama Sopir
    Given user berada di halaman "Penugasan Tracking"
    When user mengisi field "Sopir" dengan "Murtiono"
    And user mengklik tombol "Terapkan"
    Then seluruh baris tabel menampilkan sopir "Murtiono"

  # 2026-12-14 bug-candidate REG-03: filter Tahapan Tracking = tahap terkini saja (REQ-015 dipertahankan).
  @positive @priority-high @REQ-015 @screen-127 @TC-P-017 @bug-candidate @REG-03
  Scenario: Filter Tahap Pengiriman menampilkan order yang pernah mencapai tahap tersebut
    Given order "ORD123" sudah melakukan update "Selesai Muat" dan berstatus "Dalam Perjalanan"
    And user berada di halaman "Penugasan Tracking"
    When user memilih "Selesai Muat" pada field "Tahap Pengiriman"
    And user mengklik tombol "Terapkan"
    Then tabel menampilkan baris "ORD123"
    And badge status baris "ORD123" cocok dengan pola "Dalam Perjalanan|Selesai Muat"

  @positive @priority-high @REQ-016 @screen-127 @TC-P-018
  Scenario: Filter berdasarkan Status penugasan terkini
    Given user berada di halaman "Penugasan Tracking"
    When user memilih "Dalam Perjalanan" pada field "Status"
    And user mengklik tombol "Terapkan"
    Then seluruh baris tabel menampilkan badge status yang cocok dengan pola "Dalam Perjalanan|Selesai Muat"

  @positive @priority-medium @REQ-017 @screen-127 @TC-P-019
  Scenario: Seluruh field filter default kosong dengan placeholder
    When user berada di halaman "Penugasan Tracking"
    Then field "ID Order" kosong dengan placeholder "Masukkan ID Order"
    And field "Jenis Shipment" kosong dengan placeholder "Pilih Jenis Shipment"
    And field "Kota Asal" kosong dengan placeholder "Pilih Rute"
    And field "Kota Tujuan" kosong dengan placeholder "Pilih Rute"
    And field "No. Polisi/No. Kontainer" kosong dengan placeholder "Masukkan No. Polisi/No. Kontainer"
    And field "Sopir" kosong dengan placeholder "Masukkan Nama Sopir"
    And field "Status" kosong dengan placeholder "Pilih Status"

  @positive @priority-high @REQ-018 @screen-127 @TC-P-020
  Scenario: Tombol Reset mengosongkan seluruh filter dan mengembalikan data default
    Given user berada di halaman "Penugasan Tracking"
    And user mengisi field "ID Order" dengan "ORD76392092"
    And user memilih "FCL" pada field "Jenis Shipment"
    And user mengklik tombol "Terapkan"
    When user mengklik tombol "Reset"
    Then field "ID Order" kosong dengan placeholder "Masukkan ID Order"
    And field "Jenis Shipment" kosong dengan placeholder "Pilih Jenis Shipment"
    And tabel menampilkan data default dengan maksimal 20 baris
    And baris pertama tabel adalah data terbaru

  @positive @priority-high @REQ-019 @REQ-010 @REQ-012 @screen-127 @TC-P-021
  Scenario: Kombinasi beberapa filter diterapkan secara AND
    Given user berada di halaman "Penugasan Tracking"
    When user memilih "FCL" pada field "Jenis Shipment"
    And user memilih "Kab. Bima" pada field "Kota Tujuan"
    And user mengisi field "Sopir" dengan "Reza"
    And user mengklik tombol "Terapkan"
    Then seluruh baris tabel memenuhi jenis shipment "FCL" dan kota tujuan "Kab. Bima" dan sopir "Reza"

  @positive @priority-medium @REQ-019 @REQ-017 @screen-139 @TC-P-022
  Scenario: Terapkan tanpa mengisi filter apa pun tetap menampilkan data default
    Given user berada di halaman "Penugasan Tracking"
    When user mengklik tombol "Terapkan"
    Then sistem tidak menampilkan pesan error required pada panel filter
    And tabel menampilkan data default dengan maksimal 20 baris

  # ==========================================================================
  # POSITIVE - AREA 4: STATUS PENUGASAN (REQ-020 s.d. REQ-022, REQ-052)
  # ==========================================================================

  @positive @priority-high @REQ-020 @screen-143 @screen-127 @screen-sp-konf @TC-P-023
  Scenario: Status awal penugasan adalah Belum Berangkat setelah tersimpan
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order "LKL903902399" dengan Jumlah Armada 1
    And user mengisi seluruh field required penugasan FTL
    When user mengklik tombol "Simpan" pada footer
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"
    And baris "LKL903902399" menampilkan badge status yang cocok dengan pola "Belum Berangkat|Menunggu Proses"

  @positive @priority-high @REQ-021 @REQ-052 @screen-isi-data-tracking @TC-P-024
  Scenario: Status berubah menjadi Dalam Perjalanan setelah data Selesai Muat tersimpan
    Given penugasan "ORD82090192" berstatus "Belum Berangkat"
    And user berada di halaman "Isi Data Tracking"
    When user memilih alamat muat pertama
    And user mengisi field "Tanggal Selesai Muat" dengan "01/06/2026 08:30"
    And user mengunggah 2 foto bukti berformat JPG
    And user mengklik tombol "Simpan"
    Then sistem menampilkan notifikasi data tersimpan
    And status penugasan "ORD82090192" cocok dengan pola "Dalam Perjalanan|Selesai Muat"

  @positive @priority-high @REQ-022 @screen-isi-data-tracking @TC-P-025
  Scenario: Status berubah menjadi Selesai setelah data Selesai Bongkar terakhir tersimpan
    Given penugasan "ORD82090192" berstatus "Dalam Perjalanan"
    And seluruh tahap Selesai Muat sudah terisi
    And user berada di halaman "Isi Data Tracking"
    When user mengisi field "Tanggal Selesai Bongkar" dengan "02/06/2026 16:00"
    And user mengunggah 1 foto bukti berformat PNG
    And user mengklik tombol "Simpan"
    Then sistem menampilkan notifikasi data tersimpan
    And status penugasan "ORD82090192" cocok dengan pola "Selesai|Selesai Bongkar"

  # ==========================================================================
  # POSITIVE - AREA 5: TAMBAH PENUGASAN UMUM (REQ-023 s.d. REQ-038)
  # ==========================================================================

  @positive @priority-high @REQ-023 @REQ-027 @REQ-036 @screen-143 @screen-sp-konf @TC-P-026
  Scenario: Tambah penugasan FTL berhasil dari pemilihan order sampai toast Penugasan berhasil dibuat
    Given user login sebagai "Vendor"
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "LKL903902399" pada daftar "Pilih Order"
    Then field ringkasan order terisi otomatis dan read-only
    When user memilih "Pilih Dari Master" pada "Armada"
    And user memilih "L 1892 PGS" pada field "No. Polisi"
    And user memilih "Pilih Dari Master" pada "Sopir"
    And user memilih "Murtiono" pada field "Sopir"
    And user mengklik tombol "Simpan" pada footer
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @positive @priority-high @REQ-024 @screen-134 @screen-sp-ftl @TC-P-027
  Scenario: Daftar Pilih Order hanya menampilkan order yang penugasannya belum lengkap
    Given order "LKL903901897" belum memiliki penugasan
    And order FTL "ORD-FTL-PARSIAL" berjumlah 3 armada dan baru 1 armada yang ditugaskan
    And order "ORD82090192" sudah ditugaskan penuh
    When user berada di halaman "Tambah Penugasan"
    Then daftar "Pilih Order" menampilkan "LKL903901897"
    And daftar "Pilih Order" menampilkan "ORD-FTL-PARSIAL" dengan teks jumlah total armada order
    And daftar "Pilih Order" tidak menampilkan "ORD82090192"

  @positive @priority-medium @REQ-025 @screen-134 @TC-P-028
  Scenario: Search order berdasarkan ID Order dan nama Kota
    Given user berada di halaman "Tambah Penugasan"
    When user mengisi field "Cari Order" dengan "LKL903902398"
    Then daftar "Pilih Order" hanya menampilkan order dengan ID "LKL903902398"
    When user mengisi field "Cari Order" dengan "Semarang"
    Then seluruh order pada daftar "Pilih Order" memuat kota "Semarang"

  @positive @priority-medium @REQ-026 @screen-134 @TC-P-029
  Scenario: Pemilihan order bersifat single selection
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order "LKL903901897"
    When user memilih order "LKL903902398"
    Then order "LKL903902398" dalam keadaan terpilih
    And order "LKL903901897" tidak lagi terpilih
    And jumlah order terpilih adalah 1

  @positive @priority-high @REQ-027 @REQ-028 @screen-143 @TC-P-030
  Scenario: Data order ter-draft otomatis read-only dengan prefix wilayah
    Given user berada di halaman "Tambah Penugasan"
    When user memilih order "LKL903902399"
    Then field "Kota Asal" terisi otomatis dan read-only
    And field "Kota Tujuan" terisi otomatis dan read-only
    And field "Jenis Armada" terisi otomatis dan read-only
    And field "Jumlah Armada" terisi otomatis dan read-only
    And nilai "Kota Tujuan" adalah "Kota Semarang"
    And nilai "Kota Asal" cocok dengan pola "^(Kota|Kab\.) .+"

  @positive @priority-high @REQ-029 @screen-134 @TC-P-031
  Scenario: Jumlah card armada mengikuti jumlah armada pada order
    Given order "ORD-FTL-3ARM" memiliki Jumlah Armada 3 dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "ORD-FTL-3ARM"
    Then sistem menampilkan 3 card input armada
    And sistem menampilkan "Armada 1"
    And sistem menampilkan "Armada 3"

  @positive @priority-high @REQ-030 @screen-134 @TC-P-032
  Scenario: Order LTL selalu menampilkan satu card meskipun jumlah armada lebih dari satu
    Given order "LKL903901897" berjenis "LTL" dengan Jumlah Armada 4
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "LKL903901897"
    Then sistem menampilkan 1 card input armada

  @positive @priority-high @REQ-030 @screen-134 @TC-P-033
  Scenario: Order LCL selalu menampilkan satu card kontainer
    Given order "LKL903900010" berjenis "LCL" dengan Jumlah Kontainer 2
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "LKL903900010"
    Then sistem menampilkan 1 card input kontainer

  @positive @priority-high @REQ-031 @screen-143 @TC-P-034
  Scenario: Metode Pilih Dari Master menampilkan dropdown data master
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order "LKL903902399"
    When user memilih "Pilih Dari Master" pada "Armada"
    Then sistem menampilkan dropdown "No. Polisi" dengan placeholder "Cari No. Polisi/Jenis Armada"
    When user memilih "Pilih Dari Master" pada "Sopir"
    Then sistem menampilkan dropdown "Sopir" dengan placeholder "Cari Sopir/No. WhatsApp"

  @positive @priority-high @REQ-032 @screen-144 @TC-P-035
  Scenario: Metode Isi Data Manual dapat disimpan tanpa mengisi No. WhatsApp
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order "LKL903902399"
    When user memilih "Isi Data Manual" pada "Armada"
    And user mengisi field "No. Polisi" dengan "L 1892 PGS"
    And user memilih "CDE" pada field "Jenis Armada"
    And user memilih "Isi Data Manual" pada "Sopir"
    And user mengisi field "Nama Sopir" dengan "AUTOTEST-20261127-Murtiono"
    And user mengosongkan field "No. WhatsApp (opsional)"
    And user mengklik tombol "Simpan" pada footer
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @positive @priority-high @REQ-033 @screen-143 @TC-P-036
  Scenario: Dropdown master armada hanya menampilkan jenis armada yang dipesan
    Given order "LKL903902399" memesan jenis armada "Tronton Box"
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "LKL903902399"
    When user memilih "Pilih Dari Master" pada "Armada"
    And user mengklik field "No. Polisi"
    Then seluruh opsi dropdown berjenis armada "Tronton Box"

  @positive @priority-high @REQ-035 @screen-134 @screen-sp-ftl @TC-P-037
  Scenario: Tombol Batal menampilkan konfirmasi native dan membatalkan proses
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order "LKL903902399"
    When user mengklik tombol "Batal"
    Then browser menampilkan dialog konfirmasi native dengan teks "Perubahan akan hilang. Yakin ingin membatalkan?"
    When user menerima (OK) dialog konfirmasi native
    Then user diarahkan ke halaman "Penugasan Tracking"
    And data penugasan tidak tersimpan

  @positive @priority-high @REQ-036 @screen-134 @screen-sp-konf @TC-P-038
  Scenario: Tombol simpan menampilkan dialog Konfirmasi Penugasan sebelum menyimpan
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FTL dengan Jumlah Armada 1
    And seluruh field required sudah terisi valid
    When user mengklik tombol "Simpan" pada footer
    Then sistem menampilkan dialog "Konfirmasi Penugasan"
    And dialog menampilkan teks "Pastikan data penugasan sudah benar sebelum melanjutkan"
    And dialog menampilkan tombol "Periksa Kembali" dan "Simpan"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @positive @priority-high @REQ-037 @REQ-038 @screen-143 @TC-P-039
  Scenario: Tambah penugasan FTL dengan No. Polisi dan Sopir dari master
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order "LKL903902399"
    When user memilih "Pilih Dari Master" pada "Armada"
    And user memilih "L54543 FDS - FUSO" pada field "No. Polisi"
    And user memilih "Pilih Dari Master" pada "Sopir"
    And user memilih "Alex - 62895397310385" pada field "Sopir"
    And user mengklik tombol "Simpan" pada footer
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @positive @priority-high @REQ-032 @REQ-037 @REQ-038 @screen-144 @TC-P-040
  Scenario: Tambah penugasan FTL dengan metode Isi Data Manual lengkap
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order "LKL903902399"
    When user memilih "Isi Data Manual" pada "Armada"
    And user mengisi field "No. Polisi" dengan "P 7872 UJ"
    And user memilih "CDE" pada field "Jenis Armada"
    And user memilih "Isi Data Manual" pada "Sopir"
    And user mengisi field "Nama Sopir" dengan "AUTOTEST-20261127-M. Putra"
    And user mengisi field "No. WhatsApp (opsional)" dengan "082139240985"
    And user mengklik tombol "Simpan" pada footer
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  # ==========================================================================
  # POSITIVE - AREA 6: TAMBAH PENUGASAN FCL/LCL (REQ-039 s.d. REQ-049)
  # ==========================================================================

  @positive @priority-high @REQ-039 @REQ-040 @REQ-041 @REQ-042 @REQ-043 @REQ-045 @REQ-047 @screen-134 @screen-sp-fcl @TC-P-041
  Scenario: Tambah penugasan FCL Door to Door dua kontainer dengan jadwal kapal Direct
    Given user berada di halaman "Tambah Penugasan"
    When user memilih order "LKL903902398" dengan metode pengiriman "Door to Door"
    Then sistem menampilkan section "Jadwal Kapal" di atas area card kontainer
    When user memilih "Direct" pada "Jenis Jadwal Kapal"
    And user memilih "Parade" pada field "Pelayaran"
    And user mengisi field "Nama Kapal" dengan "AUTOTEST-20261127-KM Malboure"
    And user mengisi field "Voyage" dengan "2"
    And user mengisi field "Closing Time" dengan "20/08/2026 10:00"
    And user mengisi field "Berangkat (ETD)" dengan "21/08/2026"
    And user mengisi field "Tiba (ETA)" dengan "25/08/2026"
    Then sistem menampilkan 2 card input kontainer
    And sistem tidak menampilkan tombol "Tambah Kapal Connecting"
    When user mengisi field "No. Kontainer" pada kontainer 1 dengan "CTN698383902"
    And user mengisi field "No. Segel" pada kontainer 1 dengan "SGL67930"
    And user memilih "L54543 FDS - FUSO" pada field "Armada Muat" kontainer 1
    And user memilih "Alex - 62895397310385" pada field "Sopir Muat" kontainer 1
    And user mengisi field "No. Kontainer" pada kontainer 2 dengan "CTN698383903"
    And user mengisi field "No. Segel" pada kontainer 2 dengan "SGL67931"
    And user memilih "L54544 FDS - FUSO" pada field "Armada Muat" kontainer 2
    And user memilih "Aldam - 62895397310211" pada field "Sopir Muat" kontainer 2
    And user mengklik tombol "Simpan Semua"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @positive @priority-high @REQ-046 @REQ-048 @screen-135 @screen-sp-fcl @TC-P-042
  Scenario: Jenis Jadwal Kapal Connecting dapat menambahkan lebih dari satu baris kapal
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FCL "LKL903902398"
    When user memilih "Connecting" pada "Jenis Jadwal Kapal"
    Then sistem menampilkan "Data Kapal Connecting"
    And sistem menampilkan tombol "Tambah Kapal Connecting"
    When user melengkapi data kapal utama dengan Tiba (ETA) "25/08/2026"
    And user memilih "Tanjung Emas (SMG)" pada field "Pelabuhan Connecting"
    And user mengisi field "Kapal Connecting" dengan "AUTOTEST-20261127-KM Nusantara"
    And user mengisi field "Voyage" baris connecting dengan "C1"
    And user mengisi field "ETD Connecting" dengan "24/08/2026"
    And user mengklik tombol "Tambah Kapal Connecting"
    Then sistem menampilkan 2 baris "Data Kapal Connecting"
    When user melengkapi baris connecting kedua dengan ETD "25/08/2026"
    Then sistem menampilkan card input kontainer
    When user melengkapi seluruh card kontainer
    And user mengklik tombol "Simpan Semua"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @positive @priority-high @REQ-044 @screen-137 @screen-sp-fcl @TC-P-043
  Scenario: Metode CY to Door hanya menampilkan No. Kontainer dan No. Segel
    Given user berada di halaman "Tambah Penugasan"
    When user memilih order FCL dengan metode pengiriman "CY to Door"
    And user melengkapi jadwal kapal
    Then sistem menampilkan field "No. Kontainer"
    And sistem menampilkan field "No. Segel"
    And sistem tidak menampilkan field "Armada Muat"
    And sistem tidak menampilkan field "Sopir Muat"
    When user mengisi field "No. Kontainer" dengan "CTN700000001"
    And user mengisi field "No. Segel" dengan "SGL70001"
    And user melengkapi card "Kontainer 2"
    And user mengklik tombol "Simpan Semua" (order 2 kontainer)
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @positive @priority-high @REQ-044 @screen-137 @screen-sp-fcl @TC-P-044
  Scenario: Metode CY to CY hanya menampilkan No. Kontainer dan No. Segel
    Given user berada di halaman "Tambah Penugasan"
    When user memilih order FCL dengan metode pengiriman "CY to CY"
    And user melengkapi jadwal kapal
    Then sistem tidak menampilkan field "Armada Muat"
    And sistem tidak menampilkan field "Sopir Muat"
    When user mengisi field "No. Kontainer" dengan "CTN700000002"
    And user mengisi field "No. Segel" dengan "SGL70002"
    And user melengkapi card "Kontainer 2"
    And user mengklik tombol "Simpan Semua" (order 2 kontainer)
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @positive @priority-high @REQ-044 @screen-136 @TC-P-045
  Scenario: Metode Door to CY tetap menampilkan Armada Muat dan Sopir Muat
    Given user berada di halaman "Tambah Penugasan"
    When user memilih order FCL dengan metode pengiriman "Door to CY"
    And user melengkapi jadwal kapal
    Then sistem menampilkan field "Armada Muat"
    And sistem menampilkan field "Sopir Muat"
    And sistem menampilkan field "No. Kontainer"
    And sistem menampilkan field "No. Segel"

  @positive @priority-medium @REQ-045 @screen-134 @screen-sp-fcl @TC-P-046
  Scenario: Jadwal kapal ditetapkan satu kali untuk seluruh kontainer
    Given user berada di halaman "Tambah Penugasan"
    When user memilih order FCL dengan Jumlah Kontainer 2
    And user melengkapi jadwal kapal
    Then sistem menampilkan 2 card input kontainer
    And sistem menampilkan 1 section "Jadwal Kapal"
    And section "Jadwal Kapal" berada di atas card kontainer, bukan di dalam card

  # ==========================================================================
  # POSITIVE - AREA 7: ISI DATA TRACKING (REQ-050 s.d. REQ-063) - selector asumsi D-17
  # ==========================================================================

  @positive @priority-high @REQ-053 @screen-isi-data-tracking @TC-P-047
  Scenario: Halaman Isi Data Tracking menampilkan informasi order secara read-only
    Given user berada di halaman "Penugasan Tracking"
    When user mengklik menu aksi "Isi Data Tracking" pada baris "ORD82090192"
    Then user diarahkan ke halaman "Isi Data Tracking"
    And sistem menampilkan informasi "ID Order" read-only
    And sistem menampilkan informasi "Jenis Order" read-only
    And sistem menampilkan informasi "Rute" read-only
    And sistem menampilkan informasi "Tanggal Muat" read-only
    And sistem menampilkan informasi "Nopol" read-only
    And sistem menampilkan informasi "Jenis Armada/Kontainer" read-only
    And sistem menampilkan informasi "Sopir" read-only

  @positive @priority-high @REQ-051 @screen-isi-data-tracking @TC-P-048
  Scenario: Halaman Isi Data Tracking hanya menyediakan tahap Selesai Muat dan Selesai Bongkar
    Given user berada di halaman "Isi Data Tracking"
    Then sistem menampilkan tahap "Selesai Muat"
    And sistem menampilkan tahap "Selesai Bongkar"
    And form input tidak menyediakan tahap selain "Selesai Muat" dan "Selesai Bongkar"

  @positive @priority-high @REQ-054 @screen-isi-data-tracking @TC-P-049
  Scenario: Form Isi Data Tracking dipisah per kota drop
    Given order "ORD-MULTIDROP-3" memiliki 3 kota drop
    When user berada di halaman "Isi Data Tracking" untuk order "ORD-MULTIDROP-3"
    Then sistem menampilkan 3 section form tracking terpisah
    And setiap section diberi judul sesuai nama kota drop

  @positive @priority-high @REQ-055 @screen-isi-data-tracking @TC-P-050
  Scenario: Memilih alamat membuat data pengiriman dan nama perusahaan ter-draft read-only
    Given user berada di halaman "Isi Data Tracking"
    When user memilih alamat "Jl. Raya Bandara No.1, Kota Surabaya"
    Then field data pengiriman terisi otomatis dan read-only
    And field nama perusahaan terisi otomatis dan read-only

  @positive @priority-high @REQ-056 @screen-isi-data-tracking @TC-P-051
  Scenario: Tanggal selesai muat diisi melalui datepicker dengan format DD/MM/YYYY HH:mm
    Given user berada di halaman "Isi Data Tracking"
    When user mengklik field "Tanggal Selesai Muat"
    Then sistem menampilkan date picker
    When user memilih tanggal "01/06/2026" dan waktu "08:30"
    Then nilai field "Tanggal Selesai Muat" adalah "01/06/2026 08:30"

  @positive @priority-high @REQ-057 @REQ-059 @screen-isi-data-tracking @TC-P-052
  Scenario: Upload foto JPG dan PNG berhasil serta keterangan bersifat opsional
    Given user berada di halaman "Isi Data Tracking"
    And user mengisi field "Tanggal Selesai Muat" dengan "01/06/2026 08:30"
    When user mengunggah file "bukti-1.jpg" berukuran 1 MB
    And user mengunggah file "bukti-2.png" berukuran 2 MB
    Then sistem menampilkan 2 thumbnail foto terunggah
    And sistem tidak menampilkan alert batas foto
    When user mengosongkan field "Keterangan"
    And user mengklik tombol "Simpan"
    Then sistem menampilkan notifikasi data tersimpan

  @positive @priority-high @REQ-060 @REQ-062 @screen-isi-data-tracking @TC-P-053
  Scenario: Simpan data tracking melanjutkan ke tahap berikutnya tanpa keluar halaman
    Given order "ORD-MULTIDROP-3" memiliki 3 kota drop
    And user berada di halaman "Isi Data Tracking" untuk order "ORD-MULTIDROP-3"
    And user melengkapi form tahap "Selesai Muat" untuk kota drop "Kota Semarang"
    When user mengklik tombol "Simpan"
    Then sistem menampilkan notifikasi data tersimpan
    And user tetap berada di halaman "Isi Data Tracking"
    And section "Kota Semarang" dalam keadaan ter-collapse
    And section kota/tahap berikutnya dalam keadaan terbuka

  @positive @priority-high @REQ-061 @screen-isi-data-tracking @TC-P-054
  Scenario: Tombol Kembali mengarahkan user ke halaman Penugasan Tracking
    Given user berada di halaman "Isi Data Tracking"
    When user mengklik tombol "Kembali"
    Then user diarahkan ke halaman "Penugasan Tracking"

  @positive @priority-high @REQ-063 @screen-isi-data-tracking @TC-P-055
  Scenario: FCL dapat mengubah No. Kontainer dan No. Segel pada tahap Selesai Muat
    Given penugasan FCL "ORD76392092" berada pada tahap "Selesai Muat"
    And user berada di halaman "Isi Data Tracking"
    Then field "No. Kontainer" dalam keadaan editable
    And field "No. Segel" dalam keadaan editable
    When user mengisi field "No. Kontainer" dengan "CTN999888777"
    And user mengisi field "No. Segel" dengan "SGL99988"
    And user melengkapi tanggal dan foto tahap "Selesai Muat"
    And user mengklik tombol "Simpan"
    Then sistem menampilkan notifikasi data tersimpan
    And nilai "No. Kontainer" tersimpan sebagai "CTN999888777"

  # ==========================================================================
  # POSITIVE - AREA 8: PENUGASAN SOPIR BONGKAR (REQ-064 s.d. REQ-067)
  # ==========================================================================

  @positive @priority-high @REQ-064 @REQ-065 @screen-140 @TC-P-056
  Scenario: Metode CY to Door menampilkan opsi tugaskan sopir bongkar dan tersimpan dari master
    Given penugasan FCL "ORD45672033" memiliki metode pengiriman "CY to Door"
    And penugasan berada pada tahap "Selesai Bongkar"
    And user berada di halaman "Isi Data Tracking"
    Then sistem menampilkan opsi "Penugasan Sopir Bongkar"
    When user mengklik tombol "Penugasan Sopir Bongkar"
    And user memilih "Pilih Dari Master" pada "Armada Bongkar"
    And user memilih "L54543 FDS - FUSO" pada field "No. Polisi/Jenis Armada"
    And user memilih "Pilih Dari Master" pada "Sopir Bongkar"
    And user memilih "Bahlyl Lyla - 082139240985" pada field "Sopir/No. WhatsApp"
    And user mengisi field "Tanggal Permintaan Bongkar" dengan "07/06/2026 13:30"
    And user mengklik tombol "Simpan"
    Then sistem menampilkan notifikasi data tersimpan

  @positive @priority-high @REQ-064 @REQ-065 @REQ-065b @screen-140 @TC-P-057
  Scenario: Metode Door to Door dapat menugaskan sopir bongkar dengan metode Isi Data Manual
    Given penugasan FCL "ORD45672033" memiliki metode pengiriman "Door to Door"
    And penugasan awal dibuat dengan Mode Penugasan "Tugaskan Ke Pengurus"
    And user berada di halaman "Penugasan Sopir Bongkar"
    When user memilih "Isi Data Manual" pada "Armada Bongkar"
    And user mengisi field "No. Polisi" dengan "B 7930 HD"
    And user memilih "Isi Data Manual" pada "Sopir Bongkar"
    And user mengisi field "Nama Sopir" dengan "Yunita"
    And user mengisi field "Tanggal Permintaan Bongkar" dengan "07/06/2026 13:30"
    And user mengklik tombol "Simpan"
    Then sistem menampilkan notifikasi data tersimpan

  @positive @priority-high @REQ-066 @screen-140 @screen-isi-data-tracking @TC-P-058
  Scenario: Batal pada form penugasan sopir bongkar mengembalikan user ke halaman Isi Data Tracking
    Given penugasan FCL "ORD45672033" memiliki metode pengiriman "Door to Door"
    And user berada di halaman "Isi Data Tracking" pada tahap "Selesai Bongkar"
    And user mengklik tombol "Penugasan Sopir Bongkar"
    And user berada di halaman "Penugasan Sopir Bongkar"
    When user mengklik tombol "Batal"
    And user mengonfirmasi pembatalan
    Then user diarahkan ke halaman "Isi Data Tracking"
    But user tidak diarahkan ke halaman "Penugasan Tracking"

  # ==========================================================================
  # POSITIVE - AREA 9: DETAIL PENUGASAN & RIWAYAT (REQ-068 s.d. REQ-074, REQ-080)
  # ==========================================================================

  @positive @priority-high @REQ-068 @REQ-069 @REQ-070 @REQ-071 @screen-133a @screen-146 @TC-P-059
  Scenario: Detail Penugasan LTL menampilkan seluruh bagian informasi
    Given user berada di halaman "Penugasan Tracking"
    When user mengklik menu aksi "Detail Penugasan" pada baris "LTL0152708249"
    Then user diarahkan ke halaman "Detail Penugasan"
    And sistem menampilkan "Detail Data Order"
    And sistem menampilkan field "ID Order" bernilai "LTL0152708249"
    And sistem menampilkan field "Jenis Armada" bernilai "Tronton Wing Box"
    And sistem menampilkan field "Kapasitas Armada" bernilai "5000 kg / 36 m³"
    And sistem menampilkan field "Tanggal Permintaan Muat" bernilai "31/05/2026 14:30"
    And sistem tidak menampilkan field "Metode Pengiriman"
    And sistem menampilkan "Informasi Penugasan"
    And sistem menampilkan field "No. Polisi" bernilai "GK6802BOX"
    And sistem menampilkan field "Nama Sopir" bernilai "Kenzo Nonoya"
    And sistem menampilkan field "No. WA Sopir" bernilai "082139240985"
    And sistem menampilkan "History Tracking"

  @positive @priority-high @REQ-069 @REQ-070 @REQ-064 @screen-147 @screen-148 @TC-P-060
  Scenario: Detail Penugasan FCL menampilkan Jenis Kontainer, Metode Pengiriman, serta penugasan muat dan bongkar
    Given user berada di halaman "Detail Penugasan" untuk order "FCL0152708249"
    Then sistem menampilkan field "Jenis Kontainer" bernilai "20 DRY"
    And sistem menampilkan field "Kapasitas Kontainer"
    And sistem menampilkan field "Metode Pengiriman" bernilai "Door to Door"
    And sistem menampilkan field "Pelabuhan Asal" bernilai "Tanjung Perak (SUB)"
    And sistem menampilkan field "No. Kontainer"
    And sistem menampilkan field "No. Segel"
    And sistem menampilkan informasi penugasan muat dengan "No. Polisi" bernilai "GK6802BOX"
    And sistem menampilkan informasi penugasan bongkar dengan "Nama Sopir" bernilai "Bahlyl Lyla"
    And sistem menampilkan field "Tanggal Permintaan Bongkar" bernilai "07/06/2026 13:30"

  @positive @priority-high @REQ-072 @REQ-073 @screen-pop-up-2 @TC-P-061
  Scenario: Pop-up Riwayat Penugasan menampilkan tanggal perubahan, armada, dan sopir
    Given user berada di halaman "Detail Penugasan" untuk order "LTL0152708249"
    When user mengklik pemicu riwayat penugasan "Lihat Detail"
    Then sistem menampilkan dialog "Riwayat Penugasan"
    And dialog menampilkan "Tanggal Perubahan" bernilai "16/04/2026 12:05"
    And dialog menampilkan "Armada" bernilai "L 6818 PLT • Tronton Box"
    And dialog menampilkan "Sopir" bernilai "Suwarna Warni • 0815678929332"
    And dialog bersifat read-only

  @positive @priority-high @REQ-074 @screen-pop-up-3 @TC-P-062
  Scenario: Perubahan parsial menampilkan strip pada data yang tidak berubah
    Given penugasan "LTL0152708249" pernah diubah hanya pada data armada
    And user berada di halaman "Detail Penugasan" untuk order "LTL0152708249"
    When user mengklik pemicu riwayat penugasan "Lihat Detail"
    Then baris riwayat "11/09/2026 10:05" menampilkan armada "L 1820 PLT • Tronton Box"
    And baris riwayat "11/09/2026 10:05" menampilkan sopir "-"

  @positive @priority-high @REQ-080 @screen-128 @screen-pop-up-3 @TC-P-063
  Scenario: Riwayat Perubahan dapat dibuka langsung dari action menu daftar
    Given user berada di halaman "Penugasan Tracking"
    When user mengklik menu aksi "Riwayat Perubahan" pada baris "ORD76392092"
    Then sistem menampilkan dialog "Riwayat Penugasan"
    And dialog menampilkan kolom "Tanggal Perubahan"
    And dialog menampilkan kolom "Armada"
    And dialog menampilkan kolom "Sopir"

  # ==========================================================================
  # POSITIVE - AREA 10: EDIT PENUGASAN (REQ-075 s.d. REQ-079)
  # ==========================================================================

  @positive @priority-high @REQ-075 @screen-149 @TC-P-064
  Scenario: Informasi Order pada halaman Edit untuk order FCL menampilkan seluruh field
    Given user berada di halaman "Penugasan Tracking"
    When user mengklik menu aksi "Edit Penugasan" pada baris "ORD6093390506"
    Then user diarahkan ke halaman "Edit Penugasan"
    And sistem menampilkan field "ID Order" bernilai "ORD6093390506"
    And sistem menampilkan field "Vendor" bernilai "SPS SF"
    And sistem menampilkan field "Kota Asal"
    And sistem menampilkan field "Kota Tujuan"
    And sistem menampilkan field "Pelabuhan Asal" bernilai "Tanjung Perak (SUB)"
    And sistem menampilkan field "Pelabuhan Tujuan" bernilai "Makassar (MAK)"
    And sistem menampilkan field "Jenis Kontainer" bernilai "20 DRY"
    And sistem menampilkan field "Jumlah Kontainer" bernilai "2"
    And sistem menampilkan field "Metode Pengiriman" bernilai "Door to Door"
    And sistem menampilkan field "Tanggal Permintaan Muat"

  @positive @priority-high @REQ-075 @screen-149 @TC-P-065
  Scenario: Informasi Order pada halaman Edit untuk order FTL tanpa field khusus FCL
    Given user berada di halaman "Edit Penugasan" untuk order FTL "LKL903902399"
    Then sistem menampilkan field "Jenis Armada"
    And sistem menampilkan field "Jumlah Armada"
    And sistem tidak menampilkan field "Pelabuhan Asal"
    And sistem tidak menampilkan field "Pelabuhan Tujuan"
    And sistem tidak menampilkan field "Metode Pengiriman"

  @positive @priority-high @REQ-076 @screen-149 @TC-P-066
  Scenario: Mengubah nopol dan sopir FTL saat status Belum Berangkat berhasil dan tercatat
    Given penugasan FTL "LKL903902399" berstatus "Belum Berangkat"
    And user berada di halaman "Edit Penugasan"
    Then field "No. Polisi" dalam keadaan enabled
    And field "Sopir" dalam keadaan enabled
    When user mengisi field "No. Polisi" dengan "L 6818 PLT"
    And user memilih "Isi Data Manual" pada "Sopir"
    And user mengisi field "Nama Sopir" dengan "Darmaji"
    And user mengklik tombol "Simpan"
    And user mengklik tombol "Ya" pada dialog konfirmasi
    Then sistem menampilkan notifikasi data tersimpan
    And riwayat penugasan memuat armada "L 6818 PLT"
    And riwayat penugasan memuat sopir "Darmaji"

  @positive @priority-high @REQ-077 @screen-150 @TC-P-067
  Scenario: Mengubah nopol/armada FCL sebelum status Selesai Muat berhasil
    Given penugasan FCL "ORD6093390506" berstatus "Belum Berangkat"
    And user berada di halaman "Edit Penugasan"
    Then field "No. Polisi/Jenis Armada" dalam keadaan enabled
    When user memilih "L54544 FDS - FUSO" pada field "No. Polisi/Jenis Armada"
    And user mengklik tombol "Simpan"
    And user mengklik tombol "Ya" pada dialog konfirmasi
    Then sistem menampilkan notifikasi data tersimpan

  @positive @priority-high @REQ-078 @screen-149 @TC-P-068
  Scenario: Mengubah No. Kontainer dan No. Segel saat status Menunggu Proses berhasil
    Given penugasan FCL "ORD6093390506" berstatus "Menunggu Proses"
    And user berada di halaman "Edit Penugasan"
    Then field "No. Kontainer" dalam keadaan enabled
    And field "No. Segel" dalam keadaan enabled
    When user mengisi field "No. Kontainer" dengan "KTN5778290939"
    And user mengisi field "No. Segel" dengan "SGL09892798232"
    And user mengklik tombol "Simpan"
    And user mengklik tombol "Ya" pada dialog konfirmasi
    Then sistem menampilkan notifikasi data tersimpan

  # [DEPRECATED 2026-12-14] Jadwal Kapal pada Edit Penugasan FCL kini read-only sesuai REQ-091 (revisi 2026-12-02); skenario yang mengharapkan jadwal enabled sudah digantikan TC-P-080. Catatan 2026-12-16: pada LCL jadwal DAPAT diedit sesuai aturan PO (REG-05 dilepas); FCL read-only (REQ-091)
  @positive @priority-high @REQ-079 @screen-150 @TC-P-069 @deprecated
  Scenario: [DEPRECATED] Mengubah jadwal kapal sebelum status Selesai Muat berhasil
    Given penugasan FCL "ORD6093390506" berstatus "Belum Berangkat"
    And user berada di halaman "Edit Penugasan"
    Then section "Detail Kapal Utama" dalam keadaan enabled
    When user mengisi field "Nama Kapal" dengan "KM. Sinar Jaya"
    And user mengisi field "Tiba (ETA)" dengan "27/08/2026"
    And user mengklik tombol "Simpan"
    And user mengklik tombol "Ya" pada dialog konfirmasi
    Then sistem menampilkan notifikasi data tersimpan

  # ==========================================================================
  # POSITIVE - AREA 11: SIMPAN PARSIAL PENUGASAN FTL/FCL (REQ-081 s.d. REQ-101) - improvement 2026-11
  # ==========================================================================

  @positive @priority-high @REQ-081 @REQ-036 @REQ-085 @REQ-086 @screen-sp-ftl @screen-sp-konf @screen-sp-ok @TC-P-070
  Scenario: Simpan per card FTL menyimpan hanya card tersebut dan menampilkan pop-up parsial
    Given order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "ORD-FTL-3ARM"
    Then setiap card "Armada 1", "Armada 2", "Armada 3" menampilkan tombol "Simpan"
    And footer menampilkan tombol "Batal" dan "Simpan Semua"
    When user melengkapi Armada dan Sopir pada card "Armada 1"
    And user mengklik tombol "Simpan" pada card "Armada 1"
    Then sistem menampilkan dialog "Konfirmasi Penugasan"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan pop-up "Penugasan Berhasil"
    And pop-up menampilkan teks "Penugasan untuk 1 <jenis armada order> telah ditambahkan ke dalam sistem"
    And pop-up menampilkan tombol "Daftar Penugasan" dan "Tugaskan Armada Lain"
    And sistem tidak menampilkan toast notifikasi tersimpan

  @positive @priority-high @REQ-084 @REQ-085 @REQ-029 @screen-sp-ftl @screen-sp-ok @TC-P-071
  Scenario: Tugaskan Armada Lain mempertahankan halaman dan menghilangkan card yang tersimpan
    Given user telah menyimpan card "Armada 1" order FTL 3 armada lewat Simpan per card
    And pop-up parsial "Penugasan Berhasil" sedang tampil
    When user mengklik tombol "Tugaskan Armada Lain"
    Then user tetap berada di halaman "Tambah Penugasan" dengan order yang sama
    And sistem tidak menampilkan card "Armada 1"
    And sistem menampilkan card "Armada 2" dan "Armada 3"

  @positive @priority-high @REQ-082 @REQ-102 @screen-sp-ftl @screen-sp-konf @TC-P-072
  Scenario: Simpan Semua FTL menyimpan seluruh card lalu toast dan redirect tanpa pop-up
    Given order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FTL-3ARM"
    When user melengkapi Armada dan Sopir pada ketiga card dengan armada dan sopir yang berbeda
    And user mengklik tombol "Simpan Semua"
    Then sistem menampilkan dialog "Konfirmasi Penugasan"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @positive @priority-high @REQ-024 @REQ-029 @REQ-084 @screen-sp-ftl @TC-P-073
  Scenario: Order parsial tetap tampil di Pilih Order dan hanya menampilkan card sisa dengan nomor asli
    Given order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan card "Armada 1" sudah disimpan
    And user berada di halaman "Penugasan Tracking"
    When user mengklik tombol "Tambah Penugasan"
    And user mengisi field "Cari order..." dengan "ORD-FTL-3ARM"
    Then daftar "Pilih Order" menampilkan "ORD-FTL-3ARM" dengan teks jumlah total armada order
    When user memilih order "ORD-FTL-3ARM"
    Then sistem menampilkan 2 card input armada
    And sistem menampilkan card "Armada 2" dan "Armada 3"
    And sistem tidak menampilkan card "Armada 1"

  @positive @priority-medium @REQ-083 @REQ-085 @screen-sp-ftl @screen-sp-ok @TC-P-074
  Scenario: Order dua unit yang tinggal satu card tetap menampilkan Simpan per card dan Simpan Semua
    Given order FTL "ORD-FTL-2ARM" berjumlah 2 armada dan card "Armada 1" sudah disimpan
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "ORD-FTL-2ARM"
    Then sistem menampilkan 1 card "Armada 2" dengan tombol "Simpan"
    And footer menampilkan tombol "Batal" dan "Simpan Semua"
    When user melengkapi card "Armada 2"
    And user mengklik tombol "Simpan" pada card "Armada 2"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan pop-up "Penugasan Berhasil"
    And pop-up hanya menampilkan tombol "Daftar Penugasan"

  @positive @priority-high @REQ-093 @REQ-020 @REQ-085 @screen-sp-ok @screen-127 @TC-P-075
  Scenario: Simpan parsial membuat status order Ditugaskan dan satu baris Belum Berangkat per assignment
    Given order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan belum ada unit yang ditugaskan
    And user menyimpan card "Armada 1" lewat Simpan per card
    When user mengklik tombol "Daftar Penugasan" pada pop-up "Penugasan Berhasil"
    Then user diarahkan ke halaman "Penugasan Tracking"
    And tabel menampilkan 1 baris untuk "ORD-FTL-3ARM" dengan status yang cocok dengan pola "Belum Berangkat|Menunggu Proses"
    When user membuka daftar Order dan mencari "ORD-FTL-3ARM"
    Then status order "ORD-FTL-3ARM" adalah "Ditugaskan"

  @positive @priority-high @REQ-088 @REQ-043 @REQ-046 @screen-sp-fcl @TC-P-076
  Scenario: FCL menampilkan Jadwal Kapal di atas dan memunculkan card kontainer setelah jadwal Direct lengkap
    Given order FCL "ORD-FCL-2KTN" Door to Door berjumlah 2 kontainer dan belum ada kontainer yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "ORD-FCL-2KTN"
    Then sistem menampilkan section "Jadwal Kapal" di atas area card kontainer
    And sistem menampilkan banner "Lengkapi data jadwal kapal terlebih dahulu"
    And sistem tidak menampilkan card "Kontainer 1"
    And tombol "Simpan Semua" dalam keadaan disabled
    When user melengkapi jadwal kapal Direct
    And user memilih "Direct" pada "Jenis Jadwal Kapal"
    And user memilih pelayaran pada field "Pelayaran"
    And user mengisi field "Nama Kapal" dengan "AUTOTEST-20261127-KM PARSIAL"
    And user mengisi field "Voyage" dengan "V2711"
    And user mengisi field "Closing Time" dengan tanggal dan jam
    And user mengisi field "Berangkat (ETD)" dan "Tiba (ETA)" setelah Closing Time
    Then sistem menampilkan card "Kontainer 1" dan "Kontainer 2" secara otomatis
    And setiap card kontainer menampilkan tombol "Simpan"
    And tombol "Simpan Semua" dalam keadaan enabled

  @positive @priority-high @REQ-088 @REQ-048 @screen-sp-fcl @TC-P-077
  Scenario: FCL jadwal Connecting memunculkan card setelah baris connecting lengkap
    Given order FCL "ORD-FCL-2KTN" Door to Door berjumlah 2 kontainer dan belum ada kontainer yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FCL-2KTN"
    When user memilih "Connecting" pada "Jenis Jadwal Kapal"
    And user melengkapi Pelayaran, Nama Kapal, Voyage, Closing Time, Berangkat (ETD), dan Tiba (ETA)
    Then sistem tidak menampilkan card "Kontainer 1"
    When user melengkapi Pelabuhan Connecting, Kapal Connecting, Voyage, dan ETD Connecting yang tidak melebihi Tiba (ETA)
    Then sistem menampilkan card "Kontainer 1" dan "Kontainer 2" secara otomatis

  @positive @priority-high @REQ-090 @REQ-045 @REQ-084 @REQ-081 @screen-sp-fcl @screen-sp-ok @TC-P-078
  Scenario: Simpan parsial FCL pertama menyimpan jadwal dan masuk ulang menampilkan jadwal read-only
    Given order FCL "ORD-FCL-2KTN" Door to Door berjumlah 2 kontainer dan belum ada kontainer yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FCL-2KTN"
    And user melengkapi jadwal kapal Direct dengan Nama Kapal "AUTOTEST-20261127-KM PARSIAL"
    When user melengkapi card "Kontainer 1"
    And user mengklik tombol "Simpan" pada card "Kontainer 1"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan pop-up "Penugasan Berhasil"
    When user mengklik tombol "Daftar Penugasan" pada pop-up
    And user membuka kembali halaman "Tambah Penugasan" dan memilih order "ORD-FCL-2KTN"
    Then sistem menampilkan jadwal kapal sebagai read-only dengan "Jenis Jadwal", "Pelayaran", dan "Detail Jadwal"
    And "Detail Jadwal" menampilkan Nama Kapal "AUTOTEST-20261127-KM PARSIAL", Voyage, Closing Time, Berangkat (ETD), dan Tiba (ETA)
    And sistem tidak menampilkan input jadwal kapal yang dapat diedit
    And sistem hanya menampilkan card "Kontainer 2"
    And tombol "Simpan Semua" dalam keadaan enabled

  @positive @priority-medium @REQ-090 @screen-sp-fcl @TC-P-079
  Scenario: Jadwal Connecting read-only menampilkan tabel Kapal Connecting
    Given order FCL Door to Door 3 kontainer dengan jadwal Connecting sudah tersimpan lewat simpan parsial
    And masih ada kontainer yang belum ditugaskan
    When user membuka halaman "Tambah Penugasan" dan memilih order tersebut
    Then sistem menampilkan jadwal kapal read-only dengan "Jenis Jadwal" bernilai "Connecting"
    And sistem menampilkan tabel "Kapal Connecting" berisi Pelabuhan Connecting, Kapal Connecting, Voyage, dan ETD Connecting yang tersimpan
    And label "Berangkat (ETD)" menampilkan tanggal berangkat dan label "Tiba (ETA)" menampilkan tanggal tiba

  # 2026-12-16 keputusan PO: Jadwal Kapal FCL read-only = aturan resmi; REG-05 dilepas (Jadwal Kapal LCL boleh diedit, lihat TC-N-055).
  @positive @priority-medium @REQ-091 @REQ-079 @screen-149 @screen-sp-fcl @TC-P-080
  Scenario: Jadwal kapal tampil read-only pada Edit Penugasan FCL dan tidak dapat diubah
    Given order FCL Door to Door dengan 1 kontainer sudah ditugaskan (jadwal tersimpan)
    When user membuka menu Aksi "Edit" pada baris penugasan order tersebut
    Then halaman "Edit Penugasan" menampilkan bagian "Jadwal Kapal" sebagai teks read-only
    And tidak ada isian "Voyage", "Nama Kapal", maupun pilihan "Pelayaran" pada halaman tersebut
    And berlaku sama pada penugasan "Dalam Perjalanan"

  @positive @priority-high @REQ-092 @REQ-044 @REQ-081 @screen-sp-fcl @screen-sp-ok @TC-P-081
  Scenario: FCL CY to Door menyimpan kontainer secara parsial tanpa armada dan sopir muat
    Given order FCL "ORD-FCL-CY2" metode "CY to Door" berjumlah 2 kontainer dan belum ada kontainer yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FCL-CY2"
    And user melengkapi jadwal kapal
    Then card "Kontainer 1" hanya menampilkan field "No. Kontainer" dan "No. Segel"
    And card menampilkan info "Metode pengiriman CY TO DOOR: kontainer diantar customer ke CY, jadi armada & sopir muat tidak diperlukan. Tahap stuffing diisi 1x sebagai milestone di halaman tracking."
    When user mengisi No. Kontainer dan No. Segel pada card "Kontainer 1"
    And user mengklik tombol "Simpan" pada card "Kontainer 1"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan pop-up "Penugasan Berhasil"
    And pop-up menampilkan teks "Penugasan untuk 1 kontainer"
    And pop-up menampilkan tombol "Daftar Penugasan" dan tombol untuk menugaskan unit lain

  @positive @priority-medium @REQ-082 @REQ-102 @screen-sp-fcl @TC-P-082
  Scenario: Simpan Semua FCL menyimpan seluruh kontainer lalu toast dan redirect tanpa pop-up
    Given order FCL "ORD-FCL-2KTN" Door to Door berjumlah 2 kontainer dan belum ada kontainer yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FCL-2KTN"
    And user melengkapi jadwal kapal
    When user melengkapi card "Kontainer 1" dan "Kontainer 2"
    And user mengklik tombol "Simpan Semua"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @positive @priority-high @REQ-095 @screen-sp-ftl @TC-P-083
  Scenario: Tenant OMS+TMS menampilkan Mode Penugasan per card dengan default Tugaskan ke Sopir
    Given tenant products berisi "TMS" berdasarkan /api/system/status
    And order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan belum ada unit yang ditugaskan
    And user login sebagai "Admin"
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "ORD-FTL-3ARM"
    Then setiap card armada menampilkan field "Mode Penugasan" dengan opsi "Tugaskan ke Sopir" dan "Tugaskan ke Pengurus"
    And opsi "Tugaskan ke Sopir" terpilih secara default pada setiap card

  @positive @priority-medium @REQ-095 @REQ-081 @screen-sp-ftl @screen-sp-ok @TC-P-084
  Scenario: Mode Penugasan per card independen dan tidak menghalangi Simpan per card
    Given tenant products berisi "TMS" berdasarkan /api/system/status
    And order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FTL-3ARM"
    When user memilih "Tugaskan ke Pengurus" pada card "Armada 1"
    And user melengkapi Armada dan Sopir dari master pada card "Armada 1"
    And user tidak mengisi card "Armada 2" dan "Armada 3"
    Then card "Armada 2" tetap menampilkan "Tugaskan ke Sopir" terpilih
    When user mengklik tombol "Simpan" pada card "Armada 1"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan pop-up "Penugasan Berhasil"
    And assignment "Armada 1" tersimpan dengan Mode Penugasan "Tugaskan ke Pengurus"

  @positive @priority-low @REQ-098 @screen-sp-fcl @TC-P-085
  Scenario: Banner PIC tampil pada card FCL dengan teks berspasi benar
    Given tenant products berisi "TMS" berdasarkan /api/system/status
    And order FCL "ORD-FCL-2KTN" Door to Door berjumlah 2 kontainer dan belum ada kontainer yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FCL-2KTN"
    And user melengkapi jadwal kapal
    Then card "Kontainer 1" menampilkan banner "PIC dapat mengelola seluruh tahapan tracking. Jika ditugaskan ke sopir, sopir hanya dapat mengelola tahap Berangkat Muat dan Selesai Muat. Penugasan sopir untuk proses bongkar dapat ditambahkan sesuai kebutuhan melalui menu Penugasan Sopir Bongkar."
    And teks banner tidak memuat "Muatdan" maupun "menuPenugasan"

  @positive @priority-low @REQ-101 @REQ-085 @screen-sp-fcl @screen-sp-ok @TC-P-086
  Scenario: Pop-up parsial FCL menampilkan tombol Tugaskan Kontainer Lain
    Given order FCL "ORD-FCL-2KTN" Door to Door berjumlah 2 kontainer dan belum ada kontainer yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FCL-2KTN"
    And user melengkapi jadwal kapal
    When user melengkapi card "Kontainer 1"
    And user mengklik tombol "Simpan" pada card "Kontainer 1"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan pop-up "Penugasan Berhasil"
    And pop-up menampilkan tombol "Daftar Penugasan" dan "Tugaskan Kontainer Lain"
    And pop-up tidak menampilkan tombol "Tugaskan Armada Lain"

  @positive @priority-low @REQ-100 @REQ-032 @REQ-042 @screen-sp-fcl @TC-P-087
  Scenario: Sopir Muat manual FCL menampilkan label No. WhatsApp opsional dan placeholder nama yang konsisten
    Given order FCL "ORD-FCL-2KTN" Door to Door berjumlah 2 kontainer dan belum ada kontainer yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FCL-2KTN"
    And user melengkapi jadwal kapal
    When user memilih "Isi Data Manual" pada "Sopir Muat" card "Kontainer 1"
    Then kolom nama sopir menampilkan placeholder "Masukkan Nama Sopir"
    And kolom nomor WhatsApp memiliki label "No. WhatsApp (opsional)" dengan placeholder "Contoh: 081234567898"

  @positive @priority-high @REQ-083 @REQ-085 @screen-sp-ftl @TC-P-088
  Scenario: Order FTL satu armada memakai footer Batal dan Simpan lalu toast dan redirect tanpa pop-up
    Given order FTL "ORD-FTL-1ARM" berjumlah 1 armada dan belum ditugaskan
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "ORD-FTL-1ARM"
    Then card "Armada 1" tidak menampilkan tombol "Simpan" di dalam card
    And footer menampilkan tombol "Batal" dan "Simpan"
    And sistem tidak menampilkan tombol "Simpan Semua"
    When user melengkapi card "Armada 1"
    And user mengklik tombol "Simpan" pada footer
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @positive @priority-medium @REQ-095 @screen-sp-fcl @TC-P-089
  Scenario: Akun Vendor pada tenant OMS+TMS juga melihat Mode Penugasan di card FCL
    Given tenant products berisi "TMS" berdasarkan /api/system/status
    And user login sebagai "Vendor"
    And order FCL Door to Door milik vendor tersebut berjumlah 2 kontainer dan belum ada kontainer yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    When user memilih order tersebut
    And user melengkapi jadwal kapal
    Then setiap card kontainer menampilkan field "Mode Penugasan" dengan "Tugaskan ke Sopir" terpilih

  @positive @priority-high @REQ-083 @REQ-085 @REQ-088 @REQ-045 @screen-sp-fcl @screen-sp-konf @TC-P-090
  Scenario: Order FCL satu kontainer memakai footer Simpan lalu toast dan redirect tanpa pop-up
    Given order FCL "ORD-FCL-1KTN" Door to Door berjumlah 1 kontainer dan belum ditugaskan
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "ORD-FCL-1KTN"
    And user melengkapi jadwal kapal Direct
    Then sistem menampilkan card "Kontainer 1" tanpa tombol "Simpan" di dalam card
    And footer menampilkan tombol "Batal" dan "Simpan"
    And sistem tidak menampilkan tombol "Simpan Semua"
    When user melengkapi card "Kontainer 1"
    And user mengklik tombol "Simpan" pada footer
    Then sistem menampilkan dialog "Konfirmasi Penugasan"
    When user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"
    And POST /api/penugasan memuat orderKapal berisi jadwal kapal yang diisi

  @positive @priority-high @REQ-092 @REQ-081 @REQ-082 @REQ-090 @REQ-102 @screen-sp-fcl @screen-sp-ok @TC-P-091
  Scenario: FCL CY to CY menyimpan parsial dan Simpan Semua sama seperti CY to Door
    Given order FCL "ORD-FCL-CYCY2" metode "CY to CY" berjumlah 2 kontainer dan belum ada kontainer yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FCL-CYCY2"
    And user melengkapi jadwal kapal
    Then card "Kontainer 1" hanya menampilkan field "No. Kontainer" dan "No. Segel"
    And card menampilkan info "Metode pengiriman CY TO CY: kontainer diantar customer ke CY, jadi armada & sopir muat tidak diperlukan. Tahap stuffing diisi 1x sebagai milestone di halaman tracking."
    When user mengisi No. Kontainer dan No. Segel pada card "Kontainer 1"
    And user mengklik tombol "Simpan" pada card "Kontainer 1"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan pop-up "Penugasan Berhasil" dengan tombol "Daftar Penugasan" dan "Tugaskan Armada Lain"
    When user mengklik tombol "Tugaskan Armada Lain"
    Then jadwal kapal tampil read-only dan hanya card "Kontainer 2" yang tampil
    When user mengisi No. Kontainer dan No. Segel pada card "Kontainer 2"
    And user mengklik tombol "Simpan Semua"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @positive @priority-high @REQ-102 @REQ-082 @REQ-036 @screen-sp-ftl @screen-sp-konf @TC-P-092
  Scenario: Simpan Semua dari awal pada order 2 unit menampilkan toast dan pindah ke Daftar Penugasan tanpa pop-up
    Given order FTL "ORD-FTL-2ARM" berjumlah 2 armada dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FTL-2ARM"
    When user melengkapi card "Armada 1" dan card "Armada 2" dengan armada dan sopir berbeda
    And user mengklik tombol "Simpan Semua"
    Then sistem menampilkan dialog "Konfirmasi Penugasan"
    When user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"
    And kedua assignment order "ORD-FTL-2ARM" tampil di daftar dengan status "Belum Berangkat"

  @positive @priority-high @REQ-102 @REQ-082 @REQ-085 @screen-sp-ftl @screen-sp-ok @screen-sp-konf @TC-P-093
  Scenario: Simpan Semua setelah simpan parsial menampilkan toast dan pindah ke Daftar Penugasan tanpa pop-up
    Given order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan belum ada unit yang ditugaskan
    And user menyimpan card "Armada 1" lewat Simpan per card
    And pop-up parsial "Penugasan Berhasil" tampil lalu user mengklik tombol "Tugaskan Armada Lain"
    When user melengkapi card sisa "Armada 2" dan "Armada 3"
    And user mengklik tombol "Simpan Semua"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"
    And order "ORD-FTL-3ARM" memiliki 3 assignment

  # ==========================================================================
  # NEGATIVE - HAK AKSES (REQ-001 s.d. REQ-003, REQ-050)
  # ==========================================================================

  @negative @priority-high @REQ-002 @screen-127 @TC-N-001
  Scenario: Shipper tanpa vendor kelolaan tidak dapat menambah penugasan
    Given user login sebagai "Shipper" yang tidak mengelola vendor manapun
    When user berada di halaman "Penugasan Tracking"
    Then tombol "Tambah Penugasan" tidak tersedia atau dalam keadaan disabled

  @negative @priority-high @REQ-002 @REQ-007 @screen-128 @TC-N-002
  Scenario: Shipper tanpa vendor kelolaan hanya dapat melihat detail
    Given user login sebagai "Shipper" yang tidak mengelola vendor manapun
    And user berada di halaman "Penugasan Tracking"
    When user mengklik tombol "Aksi" pada baris "ORD82090192"
    Then menu "Detail Penugasan" dalam keadaan enabled
    And menu "Edit Penugasan" hilang dari menu Aksi
    And menu "Isi Data Tracking" hilang dari menu Aksi

  @negative @priority-high @REQ-002 @screen-134 @TC-N-003
  Scenario: Shipper tanpa vendor kelolaan mengakses URL Tambah Penugasan secara langsung
    Given user login sebagai "Shipper" yang tidak mengelola vendor manapun
    When user membuka URL halaman "Tambah Penugasan" secara langsung
    Then sistem menolak akses dan menampilkan pesan tidak berwenang
    And user tidak berada di halaman "Tambah Penugasan"

  @negative @priority-high @REQ-001 @screen-127 @TC-N-004
  Scenario: Shipper pengelola vendor X tidak dapat mengubah order milik vendor Y
    Given user login sebagai "Shipper" yang mengelola vendor "JNE"
    And terdapat order "ORD-VENDOR-Y" milik vendor "SPS SF"
    And user berada di halaman "Penugasan Tracking"
    When user mengklik tombol "Aksi" pada baris "ORD-VENDOR-Y"
    Then menu "Edit Penugasan" hilang dari menu Aksi
    And menu "Isi Data Tracking" hilang dari menu Aksi
    And PUT /api/penugasan/{id} langsung oleh pihak non-pengelola ditolak 403 "OPERATIONAL_CONTROL_LOCKED"

  @negative @priority-medium @REQ-050 @screen-isi-data-tracking @TC-N-005
  Scenario: Update tracking dari Driver Hub tidak memengaruhi data tracking OMS
    Given penugasan "ORD82090192" berstatus "Belum Berangkat"
    When driver melakukan update tahap "Selesai Muat" melalui Driver Hub
    And user berada di halaman "Penugasan Tracking"
    Then badge status baris "ORD82090192" tetap cocok dengan pola "Belum Berangkat|Menunggu Proses"
    And form tahap "Selesai Muat" pada halaman "Isi Data Tracking" masih kosong

  # ==========================================================================
  # NEGATIVE - DAFTAR & FILTER (REQ-004 s.d. REQ-019)
  # ==========================================================================

  @negative @priority-low @REQ-004 @screen-127 @TC-N-006
  Scenario: Navigasi ke nomor halaman melebihi total halaman tidak menimbulkan error
    Given tersedia 30 data penugasan tracking
    And user berada di halaman "Penugasan Tracking"
    When user membuka halaman pagination nomor 99
    Then sistem tidak menampilkan error aplikasi
    And sistem menampilkan halaman terakhir yang valid atau state data kosong

  @negative @priority-medium @REQ-009 @screen-127 @TC-N-007
  Scenario: Filter ID Order yang tidak terdaftar menampilkan state data kosong
    Given user berada di halaman "Penugasan Tracking"
    When user mengisi field "ID Order" dengan "ORD00000000"
    And user mengklik tombol "Terapkan"
    Then sistem menampilkan state data kosong
    And tabel penugasan tidak menampilkan baris data

  @negative @priority-medium @REQ-019 @REQ-010 @REQ-013 @screen-127 @TC-N-008
  Scenario: Kombinasi filter yang saling bertentangan menampilkan state data kosong
    Given user berada di halaman "Penugasan Tracking"
    When user memilih "FTL" pada field "Jenis Shipment"
    And user mengisi field "No. Polisi/No. Kontainer" dengan "CNT728900287"
    And user mengklik tombol "Terapkan"
    Then sistem menampilkan state data kosong

  @negative @priority-medium @REQ-009 @screen-127 @TC-N-009
  Scenario: Input SQL injection pada filter ID Order tidak merusak sistem
    Given user berada di halaman "Penugasan Tracking"
    When user mengisi field "ID Order" dengan "' OR 1=1; DROP TABLE penugasan;--"
    And user mengklik tombol "Terapkan"
    Then sistem tidak menampilkan error aplikasi
    And sistem menampilkan state data kosong
    And data penugasan tetap utuh

  @negative @priority-medium @REQ-014 @screen-127 @TC-N-010
  Scenario: Input script XSS pada filter Sopir di-escape oleh sistem
    Given user berada di halaman "Penugasan Tracking"
    When user mengisi field "Sopir" dengan "<script>alert('xss')</script>"
    And user mengklik tombol "Terapkan"
    Then sistem tidak mengeksekusi script
    And sistem menampilkan state data kosong

  @negative @priority-low @REQ-011 @REQ-012 @screen-127 @TC-N-011
  Scenario: Filter Kota Asal tidak menerima nilai di luar data master
    Given user berada di halaman "Penugasan Tracking"
    When user mengetik "Kota Antah Berantah" pada field "Kota Asal"
    Then dropdown tidak menampilkan opsi yang cocok
    And nilai field "Kota Asal" tidak tersimpan sebagai kriteria filter

  @negative @priority-low @REQ-016 @screen-127 @TC-N-012
  Scenario: Nilai status di luar daftar ditolak oleh sistem
    Given user berada di halaman "Penugasan Tracking"
    When user mengirim permintaan filter dengan status "STATUS_TIDAK_VALID"
    Then sistem menolak nilai status tersebut
    And sistem tidak menampilkan error aplikasi

  # 2026-12-14 bug-candidate REG-03: filter Tahapan Tracking = tahap terkini saja (REQ-015 dipertahankan).
  @negative @priority-high @REQ-015 @screen-127 @TC-N-013 @bug-candidate @REG-03
  Scenario: Filter Tahap Pengiriman tidak menampilkan order yang belum pernah mencapai tahap tersebut
    Given order "ORD-BARU-001" berstatus "Belum Berangkat" dan belum pernah update tahap manapun
    And user berada di halaman "Penugasan Tracking"
    When user memilih "Selesai Muat" pada field "Tahap Pengiriman"
    And user mengklik tombol "Terapkan"
    Then tabel tidak menampilkan baris "ORD-BARU-001"

  # ==========================================================================
  # NEGATIVE - STATUS & TRANSISI (REQ-020 s.d. REQ-022, REQ-051)
  # ==========================================================================

  @negative @priority-high @REQ-021 @REQ-022 @REQ-051 @screen-isi-data-tracking @TC-N-014
  Scenario: Mengisi Selesai Bongkar sebelum Selesai Muat diblokir sistem
    Given penugasan "ORD82090192" berstatus "Belum Berangkat"
    And user berada di halaman "Isi Data Tracking"
    When user mencoba membuka form tahap "Selesai Bongkar"
    Then form tahap "Selesai Bongkar" dalam keadaan disabled atau tidak dapat disimpan
    And status penugasan tetap cocok dengan pola "Belum Berangkat|Menunggu Proses"

  @negative @priority-low @REQ-020 @screen-127 @TC-N-015
  Scenario: Penugasan berstatus Dibatalkan tidak dapat diisi data tracking
    Given penugasan "ORD0082636" berstatus "Dibatalkan"
    And user berada di halaman "Penugasan Tracking"
    When user mengklik tombol "Aksi" pada baris "ORD0082636"
    Then menu "Isi Data Tracking" tidak tersedia atau dalam keadaan disabled

  # ==========================================================================
  # NEGATIVE - TAMBAH PENUGASAN UMUM (REQ-023 s.d. REQ-038)
  # ==========================================================================

  @negative @priority-high @REQ-023 @screen-134 @TC-N-016
  Scenario: Menyimpan penugasan tanpa memilih order diblokir
    Given user berada di halaman "Tambah Penugasan"
    And user belum memilih order manapun
    When user mengklik tombol "Simpan"
    Then sistem menampilkan pesan error pada bagian "Pilih Order"
    And data penugasan tidak tersimpan
    And user tetap berada di halaman "Tambah Penugasan"

  @negative @priority-high @REQ-024 @screen-134 @TC-N-017
  Scenario: Order yang sudah ditugaskan penuh tidak muncul pada hasil pencarian
    Given order "ORD82090192" sudah ditugaskan penuh (seluruh unit)
    And user berada di halaman "Tambah Penugasan"
    When user mengisi field "Cari order..." dengan "ORD82090192"
    Then daftar "Pilih Order" tidak menampilkan "ORD82090192"
    And sistem menampilkan state hasil pencarian kosong

  @negative @priority-medium @REQ-027 @screen-143 @TC-N-018
  Scenario: Field hasil auto-draft tidak dapat diubah user
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order "LKL903902399"
    When user mencoba mengisi field "Kota Asal" dengan "Kota Malang"
    Then nilai field "Kota Asal" tidak berubah
    And field "Kota Asal" dalam keadaan read-only

  @negative @priority-high @REQ-034 @screen-143 @TC-N-019
  Scenario: Field required kosong menampilkan helper error dan border error
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order "LKL903902399"
    When user mengosongkan field "No. Polisi"
    And user mengklik tombol "Simpan"
    Then sistem menampilkan helper error di bawah field "No. Polisi"
    And border field "No. Polisi" berwarna error
    And data penugasan tidak tersimpan

  @negative @priority-medium @REQ-035 @screen-134 @screen-sp-ftl @TC-N-020
  Scenario: Membatalkan konfirmasi native Batal membuat user tetap di form dengan data utuh
    Given user berada di halaman "Tambah Penugasan"
    And user telah mengisi field "No. Polisi" dengan "L 1892 PGS"
    When user mengklik tombol "Batal"
    And user menolak (Cancel) dialog konfirmasi native "Perubahan akan hilang. Yakin ingin membatalkan?"
    Then user tetap berada di halaman "Tambah Penugasan"
    And nilai field "No. Polisi" tetap "L 1892 PGS"

  @negative @priority-high @REQ-036 @screen-134 @screen-sp-konf @TC-N-021
  Scenario: Periksa Kembali pada dialog Konfirmasi Penugasan membuat data tidak tersimpan
    Given user berada di halaman "Tambah Penugasan"
    And seluruh field required sudah terisi valid
    When user mengklik tombol "Simpan" pada footer
    And user mengklik tombol "Periksa Kembali" pada dialog "Konfirmasi Penugasan"
    Then dialog "Konfirmasi Penugasan" tertutup
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"
    And user tetap berada di halaman "Tambah Penugasan" dengan isian utuh
    And data penugasan tidak tersimpan

  @negative @priority-high @REQ-033 @screen-143 @TC-N-022
  Scenario: Dropdown master armada tidak menampilkan jenis armada di luar pesanan order
    Given order "LKL903902399" memesan jenis armada "Tronton Box"
    And terdapat armada master berjenis "Engkel Bak"
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "LKL903902399"
    When user mengklik field "No. Polisi"
    Then dropdown tidak menampilkan armada berjenis "Engkel Bak"

  @negative @priority-high @REQ-037 @screen-143 @TC-N-023
  Scenario: Menyimpan penugasan FTL tanpa No. Polisi diblokir
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FTL "LKL903902399"
    And user telah mengisi field "Nama Sopir" dengan "Murtiono"
    When user mengklik tombol "Simpan"
    Then sistem menampilkan helper error di bawah field "No. Polisi"
    And data penugasan tidak tersimpan

  @negative @priority-high @REQ-038 @screen-143 @TC-N-024
  Scenario: Menyimpan penugasan FTL tanpa Sopir diblokir
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FTL "LKL903902399"
    And user telah mengisi field "No. Polisi" dengan "L 1892 PGS"
    When user mengklik tombol "Simpan"
    Then sistem menampilkan helper error di bawah field "Sopir"
    And data penugasan tidak tersimpan

  # ==========================================================================
  # NEGATIVE - TAMBAH PENUGASAN FCL/LCL (REQ-039 s.d. REQ-049)
  # ==========================================================================

  @negative @priority-high @REQ-039 @screen-134 @screen-sp-fcl @TC-N-025
  Scenario: Menyimpan penugasan FCL tanpa No. Kontainer diblokir
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FCL "LKL903902398" dengan metode pengiriman "Door to Door"
    And user melengkapi jadwal kapal
    And user mengosongkan field "No. Kontainer" pada kontainer 1
    When user mengklik tombol "Simpan" pada card "Kontainer 1"
    Then sistem menampilkan helper error di bawah field "No. Kontainer" pada card "Kontainer 1"
    And data penugasan tidak tersimpan

  @negative @priority-high @REQ-040 @screen-134 @screen-sp-fcl @TC-N-026
  Scenario: Menyimpan penugasan FCL tanpa No. Segel diblokir
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FCL "LKL903902398" dengan metode pengiriman "Door to Door"
    And user melengkapi jadwal kapal
    And user mengosongkan field "No. Segel" pada kontainer 1
    When user mengklik tombol "Simpan" pada card "Kontainer 1"
    Then sistem menampilkan helper error di bawah field "No. Segel" pada card "Kontainer 1"
    And data penugasan tidak tersimpan

  @negative @priority-high @REQ-041 @screen-134 @screen-sp-fcl @TC-N-027
  Scenario: Menyimpan penugasan FCL Door to Door tanpa Armada Muat diblokir
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FCL "LKL903902398" dengan metode pengiriman "Door to Door"
    And user melengkapi jadwal kapal
    And user mengosongkan field "Armada Muat" pada kontainer 1
    When user mengklik tombol "Simpan" pada card "Kontainer 1"
    Then sistem menampilkan helper error pada field "Armada Muat" card "Kontainer 1"
    And data penugasan tidak tersimpan

  @negative @priority-high @REQ-042 @screen-134 @screen-sp-fcl @TC-N-028
  Scenario: Menyimpan penugasan FCL Door to Door tanpa Sopir Muat diblokir
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FCL "LKL903902398" dengan metode pengiriman "Door to Door"
    And user melengkapi jadwal kapal
    And user mengosongkan field "Sopir Muat" pada kontainer 1
    When user mengklik tombol "Simpan" pada card "Kontainer 1"
    Then sistem menampilkan helper error pada field "Sopir Muat" card "Kontainer 1"
    And data penugasan tidak tersimpan

  @negative @priority-high @REQ-043 @REQ-088 @screen-134 @screen-sp-fcl @TC-N-029
  Scenario: Penugasan FCL tidak dapat disimpan selama jadwal kapal kosong
    Given user berada di halaman "Tambah Penugasan"
    When user memilih order FCL "LKL903902398" dengan 2 kontainer
    And user belum mengisi jadwal kapal
    Then sistem menampilkan banner "Lengkapi data jadwal kapal terlebih dahulu"
    And sistem tidak menampilkan card "Kontainer 1"
    And tombol "Simpan Semua" dalam keadaan disabled
    And data penugasan tidak tersimpan

  @negative @priority-high @REQ-046 @REQ-088 @screen-134 @screen-sp-fcl @TC-N-030
  Scenario: Jenis Jadwal Kapal FCL default Direct dan Simpan Semua disabled sampai field wajib jadwal terisi
    Given user berada di halaman "Tambah Penugasan"
    When user memilih order FCL "LKL903902398"
    Then button "Direct" pada "Jenis Jadwal Kapal" sudah terpilih secara default
    And sistem tidak menampilkan card "Kontainer 1"
    And tombol "Simpan Semua" dalam keadaan disabled
    When user mengisi Pelayaran, Nama Kapal, Voyage, Closing Time, dan Berangkat (ETD) tetapi belum mengisi Tiba (ETA)
    Then sistem tetap tidak menampilkan card "Kontainer 1"
    And tombol "Simpan Semua" tetap dalam keadaan disabled
    And data penugasan tidak tersimpan

  @negative @priority-high @REQ-047 @screen-134 @TC-N-031
  Scenario: Jenis Jadwal Kapal Direct tidak menyediakan penambahan kapal connecting
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FCL "LKL903902398"
    When user memilih "Direct" pada "Jenis Jadwal Kapal"
    Then sistem tidak menampilkan tombol "Tambah Kapal Connecting"
    And sistem tidak menampilkan "Data Kapal Connecting"

  @negative @priority-high @REQ-049 @screen-135 @screen-sp-fcl @TC-N-032
  Scenario: ETD kapal connecting melebihi ETA kapal utama diblokir
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FCL "LKL903902398"
    And user melengkapi data kapal utama dengan Tiba (ETA) "25/08/2026"
    When user memilih "Connecting" pada "Jenis Jadwal Kapal"
    And user melengkapi baris connecting dengan ETD Connecting "26/08/2026"
    Then sistem langsung menampilkan pesan "ETD Connecting maksimal Tiba (ETA)" pada field "ETD Connecting"
    And sistem tidak menampilkan card "Kontainer 1"
    And tombol "Simpan Semua" dalam keadaan disabled
    And data penugasan tidak tersimpan

  @negative @priority-high @REQ-044 @screen-137 @screen-sp-fcl @TC-N-033
  Scenario: Field armada dan sopir tidak dirender pada metode CY to Door
    Given user berada di halaman "Tambah Penugasan"
    When user memilih order FCL dengan metode pengiriman "CY to Door"
    And user melengkapi jadwal kapal
    Then field "Armada Muat" tidak ada pada card kontainer
    And field "Sopir Muat" tidak ada pada card kontainer
    And sistem tidak memvalidasi required untuk Armada Muat dan Sopir Muat

  # ==========================================================================
  # NEGATIVE - ISI DATA TRACKING (REQ-053 s.d. REQ-063)
  # ==========================================================================

  @negative @priority-high @REQ-056 @screen-isi-data-tracking @TC-N-034
  Scenario: Menyimpan data tracking tanpa tanggal diblokir
    Given user berada di halaman "Isi Data Tracking"
    And user mengunggah 1 foto bukti berformat JPG
    When user mengosongkan field "Tanggal Selesai Muat"
    And user mengklik tombol "Simpan"
    Then sistem menampilkan helper error di bawah field "Tanggal Selesai Muat"
    And data tracking tidak tersimpan

  @negative @priority-high @REQ-057 @screen-isi-data-tracking @TC-N-035
  Scenario: Menyimpan data tracking tanpa foto diblokir
    Given user berada di halaman "Isi Data Tracking"
    And user mengisi field "Tanggal Selesai Muat" dengan "01/06/2026 08:30"
    When user tidak mengunggah foto apa pun
    And user mengklik tombol "Simpan"
    Then sistem menampilkan helper error pada field foto
    And data tracking tidak tersimpan

  @negative @priority-high @REQ-058 @screen-isi-data-tracking @TC-N-036
  Scenario: Mengunggah foto ketujuh memunculkan alert batas jumlah foto
    Given user berada di halaman "Isi Data Tracking"
    And user sudah mengunggah 6 foto bukti
    When user mengunggah file "bukti-7.jpg" berukuran 1 MB
    Then sistem menampilkan alert batas jumlah foto
    And jumlah foto terunggah tetap 6

  @negative @priority-high @REQ-058 @screen-isi-data-tracking @TC-N-037
  Scenario: Mengunggah foto lebih dari 4 MB memunculkan alert batas ukuran
    Given user berada di halaman "Isi Data Tracking"
    When user mengunggah file "bukti-besar.jpg" berukuran 5 MB
    Then sistem menampilkan alert batas ukuran foto
    And file tidak ditambahkan ke daftar foto terunggah

  @negative @priority-high @REQ-057 @screen-isi-data-tracking @TC-N-038
  Scenario: Mengunggah file di luar format JPG dan PNG ditolak
    Given user berada di halaman "Isi Data Tracking"
    When user mengunggah file "bukti.pdf" berukuran 1 MB
    Then sistem menolak file dan menampilkan alert format tidak didukung
    When user mengunggah file "bukti.gif" berukuran 1 MB
    Then sistem menolak file dan menampilkan alert format tidak didukung

  @negative @priority-medium @REQ-053 @screen-isi-data-tracking @TC-N-039
  Scenario: Informasi order pada halaman Isi Data Tracking tidak dapat diedit
    Given user berada di halaman "Isi Data Tracking"
    When user mencoba mengubah informasi "Nopol"
    Then nilai informasi "Nopol" tidak berubah
    And seluruh informasi order dalam keadaan read-only

  @negative @priority-medium @REQ-056 @screen-isi-data-tracking @TC-N-040
  Scenario: Mengetik tanggal dengan format tidak valid ditolak
    Given user berada di halaman "Isi Data Tracking"
    When user mengisi field "Tanggal Selesai Muat" dengan "32/13/2026 99:99"
    And user mengklik tombol "Simpan"
    Then sistem menampilkan pesan error format tanggal
    And data tracking tidak tersimpan

  @negative @priority-medium @REQ-063 @screen-isi-data-tracking @TC-N-041
  Scenario: No. Kontainer tidak dapat diubah pada tahap Selesai Bongkar
    Given penugasan FCL "ORD76392092" berada pada tahap "Selesai Bongkar"
    When user berada di halaman "Isi Data Tracking"
    Then field "No. Kontainer" tidak tersedia atau dalam keadaan disabled
    And field "No. Segel" tidak tersedia atau dalam keadaan disabled

  # ==========================================================================
  # NEGATIVE - PENUGASAN SOPIR BONGKAR (REQ-064 s.d. REQ-067)
  # ==========================================================================

  @negative @priority-high @REQ-067 @screen-isi-data-tracking @TC-N-042
  Scenario: Metode Door to CY tidak menampilkan opsi penugasan sopir bongkar
    Given penugasan FCL "ORD-DOORCY-001" memiliki metode pengiriman "Door to CY"
    And penugasan berada pada tahap "Selesai Bongkar"
    When user berada di halaman "Isi Data Tracking"
    Then sistem tidak menampilkan opsi "Penugasan Sopir Bongkar"

  @negative @priority-high @REQ-067 @screen-isi-data-tracking @TC-N-043
  Scenario: Metode CY to CY tidak menampilkan opsi penugasan sopir bongkar
    Given penugasan FCL "ORD-CYCY-001" memiliki metode pengiriman "CY to CY"
    And penugasan berada pada tahap "Selesai Bongkar"
    When user berada di halaman "Isi Data Tracking"
    Then sistem tidak menampilkan opsi "Penugasan Sopir Bongkar"

  @negative @priority-high @REQ-064 @screen-140 @TC-N-044
  Scenario: Menyimpan penugasan sopir bongkar tanpa Nopol diblokir
    Given user berada di halaman "Penugasan Sopir Bongkar"
    And user telah memilih sopir bongkar "Bahlyl Lyla"
    When user mengosongkan field "No. Polisi/Jenis Armada"
    And user mengklik tombol "Simpan"
    Then sistem menampilkan helper error pada field "Armada Bongkar"
    And data penugasan sopir bongkar tidak tersimpan

  @negative @priority-high @REQ-064 @screen-140 @TC-N-045
  Scenario: Menyimpan penugasan sopir bongkar tanpa Sopir diblokir
    Given user berada di halaman "Penugasan Sopir Bongkar"
    And user telah memilih armada bongkar "L54543 FDS - FUSO"
    When user mengosongkan field "Sopir/No. WhatsApp"
    And user mengklik tombol "Simpan"
    Then sistem menampilkan helper error pada field "Sopir Bongkar"
    And data penugasan sopir bongkar tidak tersimpan

  @negative @priority-high @REQ-066 @screen-140 @TC-N-046
  Scenario: Batal pada penugasan sopir bongkar tidak boleh mengarah ke daftar Penugasan Tracking
    Given user berada di halaman "Isi Data Tracking" pada tahap "Selesai Bongkar"
    And user mengklik tombol "Penugasan Sopir Bongkar"
    When user mengklik tombol "Batal"
    And user mengonfirmasi pembatalan
    Then user tidak berada di halaman "Penugasan Tracking"
    And URL halaman tidak mengarah ke daftar penugasan tracking
    And user berada di halaman "Isi Data Tracking"

  @negative @priority-low @REQ-064 @screen-140 @TC-N-047
  Scenario: Menyimpan penugasan sopir bongkar tanpa Tanggal Permintaan Bongkar
    Given user berada di halaman "Penugasan Sopir Bongkar"
    And user telah mengisi armada dan sopir bongkar
    When user mengosongkan field "Tanggal Permintaan Bongkar"
    And user mengklik tombol "Simpan"
    Then sistem menampilkan helper error di bawah field "Tanggal Permintaan Bongkar"
    And data penugasan sopir bongkar tidak tersimpan

  # ==========================================================================
  # NEGATIVE - DETAIL & RIWAYAT (REQ-068 s.d. REQ-074)
  # ==========================================================================

  @negative @priority-medium @REQ-068 @screen-133a @TC-N-048
  Scenario: Halaman Detail Penugasan bersifat read-only
    Given user berada di halaman "Detail Penugasan" untuk order "LTL0152708249"
    Then tidak terdapat field input yang dapat diisi pada section "Detail Data Order"
    And tidak terdapat field input yang dapat diisi pada section "Informasi Penugasan"

  @negative @priority-medium @REQ-069 @screen-133a @TC-N-049
  Scenario: Detail order FTL tidak menampilkan Metode Pengiriman dan Jenis Kontainer
    Given user berada di halaman "Detail Penugasan" untuk order FTL "LKL903902399"
    Then sistem tidak menampilkan field "Metode Pengiriman"
    And sistem tidak menampilkan field "Jenis Kontainer"

  @negative @priority-low @REQ-068 @screen-133a @TC-N-050
  Scenario: Membuka Detail Penugasan dengan ID Order tidak dikenal
    Given user login sebagai "Vendor"
    When user membuka halaman "Detail Penugasan" untuk ID Order "ORD-TIDAK-ADA"
    Then sistem menampilkan pesan data tidak ditemukan
    And sistem tidak menampilkan section "Informasi Penugasan"

  # Revisi 2026-12-14 SPEC-DRIFT: tanpa perubahan = hanya entri "Penugasan Awal".
  @negative @priority-low @REQ-072 @screen-pop-up-2 @TC-N-051
  Scenario: Pop-up Riwayat Penugasan tanpa data perubahan hanya menampilkan entri Penugasan Awal (tanpa state kosong)
    Given penugasan "ORD-BARU-001" belum pernah mengalami perubahan armada atau sopir
    And user berada di halaman "Detail Penugasan" untuk order "ORD-BARU-001"
    When user mengklik pemicu riwayat penugasan "Lihat Detail"
    Then dialog "Riwayat Penugasan" menampilkan satu entri "Penugasan Awal" dengan armada dan sopir
    And dialog tidak menampilkan state data kosong

  # ==========================================================================
  # NEGATIVE - EDIT PENUGASAN (REQ-075 s.d. REQ-079)
  # ==========================================================================

  # 2026-12-16 keputusan PO: REQ-076 DIGANTI; kunci hanya Selesai. Tag REG-04 dilepas.
  @negative @priority-high @REQ-076 @screen-149 @TC-N-052
  Scenario: Nopol dan sopir FTL tetap dapat diubah setelah Selesai Muat selama penugasan belum Selesai
    Given penugasan FTL "LKL903902399" berstatus "Dalam Perjalanan" pada tahap "Selesai Muat" dan dikelola pengguna yang login
    When user membuka menu Aksi "Edit" pada baris penugasan
    Then field "No. Polisi" dalam keadaan enabled
    And field "Sopir" dalam keadaan enabled
    When user mengisi field "No. Polisi" dengan "L 7777 SM"
    And user mengklik tombol "Simpan"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then perubahan tersimpan (PUT 200) dan tercatat pada riwayat penugasan

  # 2026-12-16 keputusan PO: REQ-077 DIGANTI; kunci hanya Selesai. Tag REG-04 dilepas.
  @negative @priority-high @REQ-077 @screen-150 @TC-N-053
  Scenario: Nopol/armada dan sopir FCL tetap dapat diubah setelah Selesai Muat selama penugasan belum Selesai
    Given penugasan FCL "ORD6093390506" metode "Door to Door" berstatus "Dalam Perjalanan" pada tahap "Selesai Muat"
    When user membuka menu Aksi "Edit" pada baris penugasan
    Then field "No. Polisi/Jenis Armada" dalam keadaan enabled
    And field "Sopir/No. WhatsApp" dalam keadaan enabled
    When user mengubah armada muat dan mengklik "Simpan" lalu mengonfirmasi
    Then perubahan tersimpan (PUT 200)

  # 2026-12-16 keputusan PO: REQ-078 DIGANTI; No. Kontainer/Segel bebas diubah sebelum Selesai. Tag REG-04 dilepas.
  @negative @priority-high @REQ-078 @screen-150 @TC-N-054
  Scenario: No. Kontainer dan No. Segel tetap dapat diubah saat penugasan Dalam Perjalanan (sebelum Selesai)
    Given penugasan FCL "ORD6093390506" berstatus "Dalam Perjalanan"
    When user membuka menu Aksi "Edit" pada baris penugasan
    Then field "No. Kontainer" dalam keadaan enabled
    And field "No. Segel" dalam keadaan enabled
    When user mengubah "No. Kontainer" dan mengklik "Simpan" lalu mengonfirmasi
    Then perubahan tersimpan (PUT 200)

  # 2026-12-16 keputusan PO: REQ-079 DIGANTI; Jadwal Kapal LCL bebas diubah sebelum Selesai, FCL read-only (REQ-091).
  @negative @priority-high @REQ-079 @REQ-091 @screen-150 @TC-N-055
  Scenario: Jadwal kapal LCL tetap dapat diubah setelah Selesai Muat sedangkan jadwal kapal FCL read-only
    Given penugasan LCL "Door to Door" berstatus "Dalam Perjalanan" pada tahap "Selesai Muat"
    When user membuka menu Aksi "Edit" pada baris penugasan
    Then field "Pelayaran", "Nama Kapal", "Voyage", "Berangkat (ETD)", "Tiba (ETA)" dan pilihan "Direct/Connecting" dalam keadaan enabled
    When user mengubah "Nama Kapal" dan "Voyage" lalu mengklik "Simpan" dan mengonfirmasi
    Then perubahan tersimpan (PUT 200) pada order dan tampil saat Edit dibuka ulang
    And perubahan ETD/ETA ikut mengubah Waktu Perjalanan order
    When user membuka menu Aksi "Edit" pada penugasan FCL
    Then bagian "Jadwal Kapal" hanya teks read-only

  @negative @priority-high @REQ-034 @REQ-075 @screen-149 @TC-N-056
  Scenario: Mengosongkan field required pada Edit Penugasan diblokir
    Given penugasan FCL "ORD6093390506" berstatus "Belum Berangkat"
    And user berada di halaman "Edit Penugasan"
    When user mengosongkan field "No. Kontainer"
    And user mengklik tombol "Simpan"
    Then sistem menampilkan helper error di bawah field "No. Kontainer"
    And border field "No. Kontainer" berwarna error
    And perubahan tidak tersimpan

  # 2026-12-16 keputusan PO: Jenis Kontainer read-only di UI = aturan; celah API jenisKontainerId (REG-10, tiket di developer) bukan aturan.
  @negative @priority-medium @REQ-075 @screen-150 @TC-N-057 @REG-10
  Scenario: Informasi Order pada halaman Edit tidak dapat diubah
    Given user berada di halaman "Edit Penugasan" untuk order "ORD6093390506"
    When user mencoba mengubah nilai "Vendor"
    Then nilai "Vendor" tetap "SPS SF"
    And seluruh field Informasi Order dalam keadaan read-only

  # 2026-12-16 keputusan PO: Selesai = kunci resmi (menu hilang, modal URL langsung, server 409).
  @negative @priority-medium @REQ-076 @REQ-079 @screen-127 @TC-N-058
  Scenario: Penugasan berstatus Selesai tidak dapat diedit (menu Edit hilang, URL langsung = modal, server 409)
    Given penugasan "ORD00986289" berstatus "Selesai"
    And user berada di halaman "Penugasan Tracking"
    When user mengklik tombol "Aksi" pada baris "ORD00986289"
    Then sistem tidak menampilkan "Edit"
    And sistem tidak menampilkan "Isi Data Tracking"
    When user membuka URL "/penugasan-tracking/{id}/edit" secara langsung
    Then sistem menampilkan modal "Tidak Bisa Edit" dan form tidak dirender
    And PUT /api/penugasan/{id} langsung ditolak 409 "CANNOT_EDIT_IN_PROGRESS"

  @negative @priority-medium @REQ-024 @REQ-081 @REQ-099 @screen-134 @screen-sp-ftl @TC-N-059
  Scenario: Menyimpan pada form basi untuk order yang unitnya sudah penuh ditolak dengan 409
    Given user A dan user B membuka halaman "Tambah Penugasan" untuk order FTL "LKL903901897" yang sama
    And user B telah menyimpan penugasan untuk seluruh unit order "LKL903901897"
    When user A mengklik tombol simpan pada form yang masih terbuka
    And user A mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then server menolak POST /api/penugasan dengan HTTP 409 kode "ORDER_ALREADY_ASSIGNED"
    And sistem menampilkan toast merah "Seluruh armada/kontainer pada order ini sudah ditugaskan"
    And user A tetap berada di halaman "Tambah Penugasan"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"
    And jumlah assignment order "LKL903901897" tidak melebihi jumlah armada order

  @negative @priority-low @REQ-057 @screen-isi-data-tracking @TC-N-060
  Scenario: Mengunggah file gambar kosong atau korup ditolak
    Given user berada di halaman "Isi Data Tracking"
    When user mengunggah file "bukti-korup.jpg" berukuran 0 byte
    Then sistem menolak file dan menampilkan alert
    And jumlah foto terunggah tetap 0

  @negative @priority-high @REQ-065a @REQ-065c @screen-140 @TC-N-061
  Scenario: Isi Data Manual dinonaktifkan pada sopir bongkar saat Mode Penugasan Tugaskan Ke Sopir
    Given penugasan FCL "ORD45672033" memiliki metode pengiriman "Door to Door"
    And penugasan awal dibuat dengan Mode Penugasan "Tugaskan Ke Sopir"
    And user berada di halaman "Penugasan Sopir Bongkar"
    Then field "Mode Penugasan" menampilkan "Tugaskan ke Sopir"
    And opsi "Isi Data Manual" pada "Armada Bongkar" tidak dapat dipilih
    And opsi "Isi Data Manual" pada "Sopir Bongkar" tidak dapat dipilih
    And hanya opsi "Pilih Dari Master" yang dapat dipilih dan disimpan

  # ==========================================================================
  # NEGATIVE - SIMPAN PARSIAL PENUGASAN FTL/FCL (REQ-081 s.d. REQ-101) - improvement 2026-11
  # ==========================================================================

  @negative @priority-high @REQ-081 @REQ-034 @screen-sp-ftl @TC-N-062
  Scenario: Simpan per card pada card tidak lengkap menampilkan error hanya di card tersebut
    Given order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FTL-3ARM"
    And user mengisi Armada pada card "Armada 1" tanpa mengisi Sopir
    And card "Armada 2" dan "Armada 3" dibiarkan kosong
    When user mengklik tombol "Simpan" pada card "Armada 1"
    Then sistem menampilkan helper error Sopir pada card "Armada 1"
    And card "Armada 2" dan "Armada 3" tidak menampilkan helper error
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"
    And data penugasan tidak tersimpan

  @negative @priority-high @REQ-081 @screen-sp-ftl @screen-sp-ok @TC-N-063
  Scenario: Simpan per card tidak ikut menyimpan card lain yang sudah terisi
    Given order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FTL-3ARM"
    And user melengkapi card "Armada 1" dan card "Armada 2"
    When user mengklik tombol "Simpan" pada card "Armada 1"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    And user mengklik tombol "Tugaskan Armada Lain" pada pop-up
    Then sistem masih menampilkan card "Armada 2" dengan isian sebelumnya
    And pop-up sebelumnya menampilkan teks "Penugasan untuk 1"
    And daftar Penugasan Tracking hanya memuat 1 assignment untuk order "ORD-FTL-3ARM"

  @negative @priority-high @REQ-082 @REQ-034 @screen-sp-ftl @TC-N-064
  Scenario: Simpan Semua dengan satu card tidak lengkap tidak menyimpan card mana pun
    Given order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FTL-3ARM"
    And user melengkapi card "Armada 1" dan card "Armada 2"
    And user mengosongkan Sopir pada card "Armada 3"
    When user mengklik tombol "Simpan Semua"
    Then sistem menampilkan helper error hanya pada card "Armada 3"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"
    And tidak ada assignment yang tersimpan untuk order "ORD-FTL-3ARM"

  @negative @priority-medium @REQ-036 @REQ-081 @screen-sp-ftl @screen-sp-konf @TC-N-065
  Scenario: Periksa Kembali pada konfirmasi Simpan per card tidak menyimpan card
    Given order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FTL-3ARM"
    And user melengkapi card "Armada 1"
    When user mengklik tombol "Simpan" pada card "Armada 1"
    And user mengklik tombol "Periksa Kembali" pada dialog "Konfirmasi Penugasan"
    Then dialog "Konfirmasi Penugasan" tertutup
    And card "Armada 1" tetap tampil dengan isian utuh
    And data penugasan tidak tersimpan

  @negative @priority-high @REQ-088 @REQ-043 @screen-sp-fcl @TC-N-066
  Scenario: Card kontainer tetap tersembunyi dan Simpan Semua disabled saat satu field jadwal kosong
    Given order FCL "ORD-FCL-2KTN" Door to Door berjumlah 2 kontainer dan belum ada kontainer yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FCL-2KTN"
    When user mengisi seluruh field jadwal kapal Direct kecuali "Voyage"
    Then sistem tetap menampilkan banner "Lengkapi data jadwal kapal terlebih dahulu"
    And sistem tidak menampilkan card "Kontainer 1"
    And tombol "Simpan Semua" dalam keadaan disabled

  @negative @priority-medium @REQ-090 @screen-sp-fcl @TC-N-067
  Scenario: Jadwal kapal read-only tidak dapat diubah dari Tambah Penugasan setelah simpan pertama
    Given order FCL Door to Door 2 kontainer dengan 1 kontainer sudah ditugaskan (jadwal tersimpan)
    When user membuka halaman "Tambah Penugasan" dan memilih order tersebut
    Then sistem tidak menampilkan input "Nama Kapal", "Voyage", "Closing Time", "Berangkat (ETD)", maupun "Tiba (ETA)" yang dapat diedit
    And sistem tidak menampilkan pilihan "Direct" / "Connecting" yang dapat diubah
    And jadwal hanya dapat diubah melalui menu Aksi "Edit" pada daftar Penugasan Tracking

  @negative @priority-high @REQ-094 @screen-sp-ftl @screen-sp-fcl @TC-N-068
  Scenario: Tenant OMS-only tidak menampilkan Mode Penugasan dan banner PIC
    Given tenant products hanya berisi "OMS" tanpa "TMS" berdasarkan /api/system/status
    And user berada di halaman "Tambah Penugasan"
    When user memilih order FTL dengan Jumlah Armada 2
    Then card armada tidak menampilkan "Mode Penugasan", "Tugaskan ke Sopir", maupun "Tugaskan ke Pengurus"
    When user memilih order FCL Door to Door dan melengkapi jadwal kapal
    Then card kontainer tidak menampilkan "Mode Penugasan" maupun banner "PIC dapat mengelola seluruh tahapan tracking"
    And penyimpanan tetap dapat dilakukan

  @negative @priority-high @REQ-096 @screen-sp-ftl @TC-N-069
  Scenario: Sopir Isi Data Manual mengunci Mode Penugasan ke Tugaskan ke Pengurus
    Given tenant products berisi "TMS" berdasarkan /api/system/status
    And user berada di halaman "Tambah Penugasan"
    And user memilih order FTL dengan Jumlah Armada 2
    When user memilih "Isi Data Manual" pada "Sopir" card "Armada 1"
    Then opsi "Tugaskan ke Sopir" pada card "Armada 1" dalam keadaan disabled
    And tooltip "Sopir manual harus pakai 'Tugaskan ke Pengurus'" tampil saat opsi tersebut di-hover
    And opsi "Tugaskan ke Pengurus" pada card "Armada 1" terpilih otomatis

  @negative @priority-high @REQ-097 @screen-sp-fcl @TC-N-070
  Scenario Outline: FCL CY to Door dan CY to CY mengunci Mode Penugasan ke Tugaskan ke Pengurus
    Given tenant products berisi "TMS" berdasarkan /api/system/status
    And user berada di halaman "Tambah Penugasan"
    And user memilih order FCL metode "<metode>" dengan Jumlah Kontainer 2
    When user melengkapi jadwal kapal
    Then opsi "Tugaskan ke Sopir" pada card "Kontainer 1" dalam keadaan disabled
    And tooltip "Asal CY tanpa sopir muat — wajib 'Tugaskan ke Pengurus'" tampil saat opsi tersebut di-hover
    And opsi "Tugaskan ke Pengurus" terpilih
    And card "Kontainer 1" menampilkan banner PIC

    Examples:
      | metode     |
      | CY to Door |
      | CY to CY   |

  @negative @priority-low @REQ-098 @screen-sp-ftl @TC-N-071
  Scenario: Banner PIC tidak tampil pada card FTL
    Given tenant products berisi "TMS" berdasarkan /api/system/status
    And user berada di halaman "Tambah Penugasan"
    When user memilih order FTL dengan Jumlah Armada 2
    Then card armada menampilkan "Mode Penugasan"
    And card armada tidak menampilkan banner "PIC dapat mengelola seluruh tahapan tracking"

  @negative @priority-high @REQ-099 @REQ-082 @screen-sp-ftl @TC-N-072
  Scenario: Simpan Semua menolak armada dan sopir yang sama pada dua card dalam satu order
    Given order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FTL-3ARM"
    And user memilih armada "L6001BB" dan sopir "Meikel" dari master pada card "Armada 1"
    When user mencoba memilih armada "L6001BB" dan sopir "Meikel" pada card "Armada 2"
    And user mengklik tombol "Simpan Semua"
    Then armada dan sopir yang sudah dipilih tidak tersedia di card "Armada 2" atau sistem menampilkan error duplikasi pada card "Armada 2"
    And tidak ada dua assignment dengan armada atau sopir yang sama pada order "ORD-FTL-3ARM"

  @negative @priority-high @REQ-099 @REQ-081 @screen-sp-ftl @screen-sp-ok @TC-N-073
  Scenario: Simpan per card berurutan menolak armada dan sopir yang sudah ditugaskan di order yang sama
    Given order FTL "ORD-FTL-2ARM" berjumlah 2 armada
    And card "Armada 1" sudah disimpan dengan armada "L6001BB" dan sopir "Meikel"
    And user berada di halaman "Tambah Penugasan" dengan card sisa "Armada 2"
    When user memilih armada "L6001BB" dan sopir "Meikel" pada card "Armada 2"
    And user mengklik tombol "Simpan" pada card "Armada 2"
    Then penyimpanan ditolak dengan error duplikasi pada card "Armada 2" atau opsi tersebut tidak tersedia
    And order "ORD-FTL-2ARM" tidak memiliki dua assignment dengan armada atau sopir yang sama

  @negative @priority-medium @REQ-083 @REQ-030 @screen-134 @TC-N-074
  Scenario: Order LTL tidak menampilkan Simpan per card maupun Simpan Semua
    Given order LTL "LKL903901897" belum ditugaskan
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "LKL903901897"
    Then sistem menampilkan 1 card input armada
    And card tidak menampilkan tombol "Simpan" di dalam card
    And sistem tidak menampilkan tombol "Simpan Semua"
    And footer menampilkan tombol "Batal" dan "Simpan"

  @negative @priority-high @REQ-037 @REQ-032 @REQ-034 @screen-sp-ftl @TC-N-075
  Scenario: Armada manual FTL tanpa Jenis Armada diblokir dengan error Jenis Armada harus diisi
    Given order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FTL-3ARM"
    When user memilih "Isi Data Manual" pada "Armada" card "Armada 1"
    And user mengisi field "No. Polisi" dengan "L 1892 PGS"
    And user tidak memilih "Jenis Armada"
    And user melengkapi Sopir pada card "Armada 1"
    And user mengklik tombol "Simpan" pada card "Armada 1"
    Then sistem menampilkan error inline "Jenis Armada harus diisi" pada card "Armada 1"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"
    And data penugasan tidak tersimpan

  @negative @priority-high @REQ-041 @REQ-032 @REQ-034 @screen-sp-fcl @TC-N-076
  Scenario: Armada Muat manual FCL tanpa Jenis Armada diblokir dengan error Jenis Armada harus diisi
    Given order FCL "ORD-FCL-2KTN" Door to Door berjumlah 2 kontainer dan belum ada kontainer yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FCL-2KTN"
    And user melengkapi jadwal kapal
    When user memilih "Isi Data Manual" pada "Armada Muat" card "Kontainer 1"
    And user mengisi field "No. Polisi" dengan "L 1892 PGS"
    And user tidak memilih "Jenis Armada"
    And user melengkapi field lain pada card "Kontainer 1"
    And user mengklik tombol "Simpan" pada card "Kontainer 1"
    Then sistem menampilkan error inline "Jenis Armada harus diisi" pada card "Kontainer 1"
    And data penugasan tidak tersimpan

  # ==========================================================================
  # EDGE - BOUNDARY, KOMBINASI LANGKA, KARAKTER SPESIAL
  # ==========================================================================

  @edge @priority-medium @REQ-001 @REQ-002 @screen-127 @TC-E-001
  Scenario: Shipper pengelola dua vendor hanya berakses penuh pada order vendor kelolaannya
    Given user login sebagai "Shipper" yang mengelola vendor "JNE" dan "SPS SF"
    And tabel memuat order dari vendor "JNE", "SPS SF", dan "Vendor Lain"
    When user membuka action menu pada baris order vendor "SPS SF"
    Then menu "Edit Penugasan" dalam keadaan enabled
    When user membuka action menu pada baris order vendor "Vendor Lain"
    Then menu "Edit Penugasan" hilang dari menu Aksi

  @edge @priority-medium @REQ-004 @screen-127 @TC-E-002
  Scenario: Total data tepat 20 hanya menghasilkan satu halaman
    Given tersedia tepat 20 data penugasan tracking
    When user berada di halaman "Penugasan Tracking"
    Then sistem menampilkan 20 baris pada tabel penugasan
    And kontrol pagination hanya menampilkan halaman 1
    And tombol next pagination dalam keadaan disabled

  @edge @priority-medium @REQ-004 @screen-127 @TC-E-003
  Scenario: Total data 21 menghasilkan halaman kedua berisi satu baris
    Given tersedia tepat 21 data penugasan tracking
    And user berada di halaman "Penugasan Tracking"
    When user mengklik tombol "2" pada kontrol pagination
    Then sistem menampilkan 1 baris pada tabel penugasan
    And sistem menampilkan "Menampilkan 21 - 21 data dari 21 data"

  @edge @priority-low @REQ-005 @screen-127 @TC-E-004
  Scenario: Dua penugasan dengan waktu pembuatan identik tetap terurut deterministik
    Given terdapat 2 penugasan dengan waktu dibuat yang sama persis
    When user berada di halaman "Penugasan Tracking"
    And user memuat ulang halaman
    Then urutan kedua baris tersebut tetap sama pada setiap pemuatan

  @edge @priority-low @REQ-006 @REQ-074 @screen-139 @TC-E-005
  Scenario: Baris tanpa data sopir menampilkan strip
    Given penugasan "ORD00986289" belum memiliki sopir
    When user berada di halaman "Penugasan Tracking"
    Then sel sopir pada baris "ORD00986289" menampilkan "-"

  # 2026-12-14 bug-candidate REG-03: filter Tahapan Tracking = tahap terkini saja (REQ-015 dipertahankan).
  @edge @priority-high @REQ-015 @REQ-016 @screen-127 @TC-E-006 @bug-candidate @REG-03
  Scenario: Filter Tahap Pengiriman historis berbeda hasil dengan filter Status terkini
    Given order "ORD123" pernah update "Selesai Muat" dan kini berstatus "Dalam Perjalanan"
    And user berada di halaman "Penugasan Tracking"
    When user memilih "Selesai Muat" pada field "Tahap Pengiriman"
    And user mengklik tombol "Terapkan"
    Then tabel menampilkan baris "ORD123"
    When user mengklik tombol "Reset"
    And user memilih "Belum Berangkat" pada field "Status"
    And user mengklik tombol "Terapkan"
    Then tabel tidak menampilkan baris "ORD123"

  # 2026-12-14 bug-candidate REG-03: filter Tahapan Tracking = tahap terkini saja (REQ-015 dipertahankan).
  @edge @priority-high @REQ-015 @screen-127 @TC-E-007 @bug-candidate @REG-03
  Scenario: Order multi pick-up tampil pada filter tahap jika salah satu pick-up sudah selesai muat
    Given order "ORD-MULTIPICKUP-1" memiliki 3 pick-up dan baru 1 pick-up yang Selesai Muat
    And user berada di halaman "Penugasan Tracking"
    When user memilih "Selesai Muat" pada field "Tahap Pengiriman"
    And user mengklik tombol "Terapkan"
    Then tabel menampilkan baris "ORD-MULTIPICKUP-1"

  @edge @priority-medium @REQ-009 @REQ-014 @screen-127 @TC-E-008
  Scenario: Filter mengabaikan spasi berlebih dan tidak membedakan huruf besar kecil
    Given user berada di halaman "Penugasan Tracking"
    When user mengisi field "ID Order" dengan "   ORD76392092   "
    And user mengklik tombol "Terapkan"
    Then seluruh baris tabel menampilkan ID Order "ORD76392092"
    When user mengklik tombol "Reset"
    And user mengisi field "Sopir" dengan "mUrTiOnO"
    And user mengklik tombol "Terapkan"
    Then seluruh baris tabel menampilkan sopir "Murtiono"

  @edge @priority-low @REQ-013 @screen-127 @TC-E-009
  Scenario: Filter nopol dengan pencarian sebagian karakter
    Given user berada di halaman "Penugasan Tracking"
    When user mengisi field "No. Polisi/No. Kontainer" dengan "CNT"
    And user mengklik tombol "Terapkan"
    Then seluruh baris tabel menampilkan nomor yang memuat "CNT"

  @edge @priority-low @REQ-018 @screen-127 @TC-E-010
  Scenario: Menekan Reset saat filter masih kosong tidak mengubah tabel
    Given user berada di halaman "Penugasan Tracking"
    And seluruh field filter dalam keadaan kosong
    When user mengklik tombol "Reset"
    Then tabel menampilkan data default dengan maksimal 20 baris
    And sistem tidak menampilkan error aplikasi

  @edge @priority-high @REQ-022 @screen-isi-data-tracking @TC-E-011
  Scenario: Status baru menjadi Selesai setelah seluruh kota drop menyelesaikan bongkar
    Given order "ORD-MULTIDROP-3" memiliki 3 kota drop
    And 2 kota drop sudah menyelesaikan tahap "Selesai Bongkar"
    When user berada di halaman "Penugasan Tracking"
    Then status penugasan cocok dengan pola "Dalam Perjalanan|Selesai Muat"
    When user melengkapi tahap "Selesai Bongkar" untuk kota drop ketiga
    And user mengklik tombol "Simpan"
    Then status penugasan cocok dengan pola "Selesai|Selesai Bongkar"

  @edge @priority-medium @REQ-016 @screen-127 @screen-133a @TC-E-012
  Scenario: Nilai status konsisten antara daftar dan halaman detail
    Given user berada di halaman "Penugasan Tracking"
    And badge status baris "ORD19283005" dicatat sebagai nilai referensi
    When user mengklik menu aksi "Detail Penugasan" pada baris "ORD19283005"
    Then badge status pada halaman "Detail Penugasan" merepresentasikan tahap yang sama dengan nilai referensi

  @edge @priority-medium @REQ-028 @screen-134 @TC-E-013
  Scenario: Order multipickup menampilkan seluruh kota asal dengan prefix wilayah
    Given order "LKL903902398" memiliki 3 kota asal
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "LKL903902398"
    Then nilai "Kota Asal" adalah "Kota Surabaya, Kab. Sidoarjo, Kab. Mojokerto"
    And setiap nama kota diawali "Kota" atau "Kab."

  @edge @priority-low @REQ-025 @screen-134 @TC-E-014
  Scenario: Pencarian order tanpa hasil menampilkan state kosong
    Given user berada di halaman "Tambah Penugasan"
    When user mengisi field "Cari Order" dengan "ZZZZZZZZZ"
    Then daftar "Pilih Order" menampilkan state hasil pencarian kosong

  @edge @priority-medium @REQ-026 @REQ-029 @screen-134 @TC-E-015
  Scenario: Mengganti order terpilih mereset card input sesuai order baru
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order "LKL903902398" dengan 2 kontainer
    And user mengisi field "No. Kontainer" pada kontainer 1 dengan "CTN111"
    When user memilih order "LKL903902399" dengan 1 armada
    Then sistem menampilkan 1 card input armada
    And nilai input pada card sebelumnya sudah tereset

  @edge @priority-medium @REQ-029 @screen-143 @TC-E-016
  Scenario: Order dengan satu armada hanya menampilkan satu card
    Given order "LKL903902399" memiliki Jumlah Armada 1
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "LKL903902399"
    Then sistem menampilkan 1 card input armada
    And sistem menampilkan "Armada 1"

  @edge @priority-medium @REQ-031 @REQ-032 @screen-135 @TC-E-017
  Scenario: Metode pengisian dapat berbeda antar card pada satu penugasan
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FCL dengan 2 kontainer
    And user melengkapi jadwal kapal
    When user memilih "Isi Data Manual" pada "Armada Muat" kontainer 1
    And user memilih "Pilih Dari Master" pada "Sopir Muat" kontainer 2
    Then kontainer 1 menampilkan input teks "No. Polisi" dan dropdown wajib "Jenis Armada"
    And kontainer 2 menampilkan dropdown sopir master

  @edge @priority-low @REQ-032 @REQ-037 @screen-144 @TC-E-018
  Scenario: Data manual dengan karakter spesial dan spasi berlebih dinormalisasi
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order "LKL903902399"
    When user memilih "Isi Data Manual" pada "Armada"
    And user mengisi field "No. Polisi" dengan "  l 1892  pgs  "
    And user memilih "CDE" pada field "Jenis Armada"
    And user memilih "Isi Data Manual" pada "Sopir"
    And user mengisi field "Nama Sopir" dengan "AUTOTEST-20261127-M. O'Brien-Sanjaya"
    And user mengklik tombol "Simpan" pada footer
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"
    And nilai nopol tersimpan tanpa spasi ganda di awal dan akhir

  @edge @priority-low @REQ-032 @screen-144 @TC-E-019
  Scenario: No. WhatsApp menerima format internasional
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order "LKL903902399"
    And user memilih "Isi Data Manual" pada "Sopir"
    When user mengisi field "No. WhatsApp (opsional)" dengan "+62 821-3924-0985"
    And user mengklik tombol "Simpan" pada footer
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @edge @priority-high @REQ-049 @screen-135 @screen-sp-fcl @TC-E-020
  Scenario: ETD kapal connecting sama dengan ETA kapal utama tetap valid
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FCL "LKL903902398"
    And user melengkapi data kapal utama dengan Tiba (ETA) "25/08/2026"
    When user memilih "Connecting" pada "Jenis Jadwal Kapal"
    And user melengkapi baris connecting dengan ETD Connecting "25/08/2026"
    Then sistem tidak menampilkan pesan "ETD Connecting maksimal Tiba (ETA)"
    And sistem menampilkan card input kontainer
    When user melengkapi seluruh card kontainer
    And user mengklik tombol "Simpan Semua"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @edge @priority-high @REQ-048 @REQ-049 @screen-135 @screen-sp-fcl @TC-E-021
  Scenario: Pelanggaran ETD pada baris connecting ketiga tetap memblokir penyimpanan
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FCL "LKL903902398"
    And user melengkapi data kapal utama dengan Tiba (ETA) "25/08/2026"
    And user memilih "Connecting" pada "Jenis Jadwal Kapal"
    And user menambahkan 3 baris data kapal connecting
    When user mengisi ETD baris 1 dengan "22/08/2026"
    And user mengisi ETD baris 2 dengan "23/08/2026"
    And user mengisi ETD baris 3 dengan "30/08/2026"
    Then sistem menampilkan pesan "ETD Connecting maksimal Tiba (ETA)" pada baris connecting ke-3
    And sistem tidak menampilkan card "Kontainer 1"
    And data penugasan tidak tersimpan

  @edge @priority-medium @REQ-047 @REQ-048 @REQ-089 @screen-136 @screen-sp-fcl @TC-E-022
  Scenario: Mengubah Connecting menjadi Direct menyembunyikan baris connecting dan tidak mengirim data connecting
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FCL "LKL903902398"
    And user memilih "Connecting" pada "Jenis Jadwal Kapal"
    And user mengisi 2 baris data kapal connecting
    When user memilih "Direct" pada "Jenis Jadwal Kapal"
    Then sistem tidak menampilkan "Data Kapal Connecting"
    And sistem tidak menampilkan tombol "Tambah Kapal Connecting"
    When user memilih kembali "Connecting" pada "Jenis Jadwal Kapal"
    Then sistem menampilkan 2 baris data kapal connecting dengan isian sebelumnya
    When user memilih "Direct" pada "Jenis Jadwal Kapal" lalu melengkapi card kontainer dan menyimpan
    Then payload orderKapal berisi jenisJadwal "DIRECT"
    And payload orderKapal tidak memuat field kapalConnecting

  # [DEPRECATED 2026-12-14] API order kini menolak LCL lebih dari 1 kontainer ("Hanya 1 Kontainer diperbolehkan untuk LCL"), premis Jumlah Kontainer 3 tidak bisa dibuat; perilaku 1 card LCL dicakup TC-E-050 (REQ-030)
  @edge @priority-high @REQ-030 @REQ-029 @screen-134 @TC-E-023 @deprecated
  Scenario: [DEPRECATED] Order LCL dengan tiga kontainer tetap hanya menampilkan satu card
    Given order "ORD-LCL-3KTN" berjenis "LCL" dengan Jumlah Kontainer 3
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "ORD-LCL-3KTN"
    Then sistem menampilkan 1 card input kontainer

  @edge @priority-high @REQ-057 @screen-isi-data-tracking @TC-E-024
  Scenario: Mengunggah tepat enam foto berhasil disimpan
    Given user berada di halaman "Isi Data Tracking"
    And user mengisi field "Tanggal Selesai Muat" dengan "01/06/2026 08:30"
    When user mengunggah 6 foto berformat JPG dan PNG
    Then sistem menampilkan 6 thumbnail foto terunggah
    And sistem tidak menampilkan alert batas foto
    When user mengklik tombol "Simpan"
    Then sistem menampilkan notifikasi data tersimpan

  @edge @priority-high @REQ-057 @REQ-058 @screen-isi-data-tracking @TC-E-025
  Scenario: Foto berukuran tepat 4 MB diterima sistem
    Given user berada di halaman "Isi Data Tracking"
    When user mengunggah file "bukti-4mb.jpg" berukuran tepat 4 MB
    Then sistem menerima file tersebut
    And sistem tidak menampilkan alert batas ukuran foto

  @edge @priority-high @REQ-058 @screen-isi-data-tracking @TC-E-026
  Scenario: Foto sedikit di atas 4 MB ditolak sistem
    Given user berada di halaman "Isi Data Tracking"
    When user mengunggah file "bukti-4mb-plus.jpg" berukuran 4 MB lebih 1 KB
    Then sistem menampilkan alert batas ukuran foto
    And file tidak ditambahkan ke daftar foto terunggah

  @edge @priority-medium @REQ-056 @screen-isi-data-tracking @TC-E-027
  Scenario: Tanggal 29 Februari hanya valid pada tahun kabisat
    Given user berada di halaman "Isi Data Tracking"
    When user mengisi field "Tanggal Selesai Muat" dengan "29/02/2028 10:00"
    Then nilai field "Tanggal Selesai Muat" adalah "29/02/2028 10:00"
    When user mengisi field "Tanggal Selesai Muat" dengan "29/02/2027 10:00"
    Then sistem menampilkan pesan error format tanggal

  @edge @priority-low @REQ-057 @screen-isi-data-tracking @TC-E-028
  Scenario: Nama file unicode dan ekstensi huruf besar tetap diterima
    Given user berada di halaman "Isi Data Tracking"
    When user mengunggah file "bukti muat — gudang #1 (東京).JPG" berukuran 1 MB
    Then sistem menerima file tersebut
    And sistem menampilkan 1 thumbnail foto terunggah

  @edge @priority-medium @REQ-054 @REQ-062 @screen-isi-data-tracking @TC-E-029
  Scenario: Order single drop hanya menampilkan satu section tracking
    Given order "ORD-SINGLEDROP" hanya memiliki 1 kota drop
    When user berada di halaman "Isi Data Tracking" untuk order "ORD-SINGLEDROP"
    Then sistem menampilkan 1 section form tracking
    When user melengkapi tahap "Selesai Muat" dan "Selesai Bongkar"
    Then status penugasan cocok dengan pola "Selesai|Selesai Bongkar"

  @edge @priority-medium @REQ-060 @REQ-062 @screen-isi-data-tracking @TC-E-030
  Scenario: Progres tahap tracking tetap tersimpan setelah halaman dimuat ulang
    Given user berada di halaman "Isi Data Tracking"
    And user telah menyimpan tahap "Selesai Muat"
    When user memuat ulang halaman
    Then tahap "Selesai Muat" tetap dalam keadaan tersimpan dan ter-collapse
    And form aktif adalah tahap berikutnya

  @edge @priority-high @REQ-066 @screen-140 @screen-isi-data-tracking @TC-E-031
  Scenario: Batal setelah mengisi sebagian data sopir bongkar tidak menghapus tahap tracking sebelumnya
    Given user berada di halaman "Isi Data Tracking" pada tahap "Selesai Bongkar"
    And tahap "Selesai Muat" sudah tersimpan
    And user mengklik tombol "Penugasan Sopir Bongkar"
    When user mengisi field "No. Polisi" dengan "B 7930 HD"
    And user mengklik tombol "Batal"
    And user mengonfirmasi pembatalan
    Then user diarahkan ke halaman "Isi Data Tracking"
    And data tahap "Selesai Muat" tetap tersimpan
    And data sopir bongkar tidak tersimpan

  @edge @priority-high @REQ-066 @REQ-035 @screen-140 @TC-E-032
  Scenario: Menolak konfirmasi Batal membuat user tetap berada di form sopir bongkar
    Given user berada di halaman "Penugasan Sopir Bongkar" dari alur Isi Data Tracking
    And user telah mengisi field "No. Polisi" dengan "B 7930 HD"
    When user mengklik tombol "Batal"
    And user mengklik tombol "Tidak" pada alert konfirmasi
    Then user tetap berada di halaman "Penugasan Sopir Bongkar"
    And nilai field "No. Polisi" tetap "B 7930 HD"

  @edge @priority-medium @REQ-064 @screen-139 @screen-140 @TC-E-033
  Scenario: Penugasan sopir bongkar yang diakses dari action menu daftar kembali ke daftar saat Batal
    Given user berada di halaman "Penugasan Tracking" versi revisi
    When user mengklik menu aksi "Penugasan Sopir Bongkar" pada baris "ORD45672033"
    Then user diarahkan ke halaman "Penugasan Sopir Bongkar"
    When user mengklik tombol "Batal"
    And user mengonfirmasi pembatalan
    Then user diarahkan ke halaman "Penugasan Tracking"

  @edge @priority-medium @REQ-064 @screen-isi-data-tracking @TC-E-034
  Scenario: Order FTL dan LTL tidak menampilkan opsi penugasan sopir bongkar
    Given penugasan "ORD19283005" berjenis "FTL"
    And penugasan berada pada tahap "Selesai Bongkar"
    When user berada di halaman "Isi Data Tracking"
    Then sistem tidak menampilkan opsi "Penugasan Sopir Bongkar"

  @edge @priority-high @REQ-044 @REQ-064 @REQ-067 @screen-134 @screen-137 @screen-140 @TC-E-035
  Scenario Outline: Matriks metode pengiriman FCL/LCL pada form penugasan dan tahap bongkar
    Given user berada di halaman "Tambah Penugasan"
    When user memilih order FCL dengan metode pengiriman "<metode>"
    And user melengkapi jadwal kapal
    Then field armada dan sopir muat "<tampil_armada_muat>" pada form penugasan
    When penugasan tersebut mencapai tahap "Selesai Bongkar"
    And user berada di halaman "Isi Data Tracking"
    Then opsi penugasan sopir bongkar "<tampil_sopir_bongkar>"

    Examples:
      | metode       | tampil_armada_muat | tampil_sopir_bongkar |
      | Door to Door | ditampilkan        | ditampilkan          |
      | Door to CY   | ditampilkan        | tidak ditampilkan    |
      | CY to Door   | tidak ditampilkan  | ditampilkan          |
      | CY to CY     | tidak ditampilkan  | tidak ditampilkan    |

  # Revisi 2026-12-14 SPEC-DRIFT: tab FCL kini sama dengan LTL.
  @edge @priority-low @REQ-071 @screen-133a @screen-147 @TC-E-036
  Scenario: Tab History Tracking sama untuk order LTL dan FCL: Per Lokasi (terpilih) dan Timeline
    Given user berada di halaman "Detail Penugasan" untuk order "LTL0152708249"
    Then sistem menampilkan tab "Per Lokasi" dalam keadaan terpilih
    And sistem menampilkan tab "Timeline"
    When user membuka halaman "Detail Penugasan" untuk order "FCL0152708249"
    Then sistem menampilkan tab "Per Lokasi" dalam keadaan terpilih
    And sistem menampilkan tab "Timeline"
    And sistem tidak menampilkan tab "Per Tahapan"

  @edge @priority-medium @REQ-072 @screen-pop-up @screen-pop-up-1 @screen-pop-up-2 @TC-E-037
  Scenario: Pemicu Riwayat Penugasan dikenali pada semua varian dan modal dapat ditutup
    Given user berada di halaman "Detail Penugasan" untuk order "LTL0152708249"
    When user mengklik pemicu riwayat penugasan "Lihat Detail"
    Then sistem menampilkan dialog "Riwayat Penugasan"
    When user mengklik tombol "Tutup" pada dialog
    Then dialog "Riwayat Penugasan" tertutup
    And user tetap berada di halaman "Detail Penugasan"

  @edge @priority-medium @REQ-074 @screen-pop-up-3 @TC-E-038
  Scenario: Perubahan hanya pada data sopir menampilkan strip pada kolom armada
    Given penugasan "LTL0152708249" pernah diubah hanya pada data sopir
    And user berada di halaman "Detail Penugasan" untuk order "LTL0152708249"
    When user mengklik pemicu riwayat penugasan "Lihat Detail"
    Then baris riwayat terkait menampilkan sopir dengan nama dan nomor WA
    And baris riwayat terkait menampilkan armada "-"

  # 2026-12-16 keputusan PO: REQ-078 DIGANTI; No. Kontainer bebas diubah di Edit sebelum Selesai. Tag REG-04 dilepas.
  @edge @priority-high @REQ-063 @REQ-078 @screen-150 @screen-isi-data-tracking @TC-E-039
  Scenario: No. Kontainer dapat diubah di halaman Edit maupun di form Selesai Muat
    Given penugasan FCL "ORD6093390506" berstatus "Dalam Perjalanan"
    When user membuka menu Aksi "Edit" pada baris penugasan
    Then field "No. Kontainer" dalam keadaan enabled
    When user membuka halaman "Isi Data Tracking" pada tahap "Selesai Muat"
    Then field "No. Kontainer" dalam keadaan editable

  # 2026-12-16 keputusan PO: REQ-076/077/079 DIGANTI; batas kunci = Selesai, bukan Selesai Muat. Tag REG-04 dilepas.
  @edge @priority-high @REQ-076 @REQ-077 @REQ-079 @REQ-091 @screen-150 @TC-E-040
  Scenario: Field tetap dapat diubah setelah status berpindah ke Selesai Muat dan baru tertutup setelah penugasan Selesai
    Given penugasan FCL "ORD6093390506" berstatus "Belum Berangkat"
    And field "No. Polisi/Jenis Armada" dalam keadaan enabled
    When user menyimpan data tracking tahap "Selesai Muat"
    And user membuka menu Aksi "Edit" pada baris penugasan
    Then field "No. Polisi/Jenis Armada" dalam keadaan enabled
    And bagian "Jadwal Kapal" hanya teks read-only (FCL)
    When user menyimpan data tracking sampai penugasan berstatus "Selesai"
    Then menu Aksi tidak lagi menampilkan "Edit" dan "Isi Data Tracking"

  @edge @priority-medium @REQ-072 @screen-149 @TC-E-041
  Scenario: Membatalkan Edit Penugasan tidak menambah entri riwayat
    Given penugasan "LKL903902399" memiliki 2 entri riwayat penugasan
    And user berada di halaman "Edit Penugasan"
    When user mengisi field "No. Polisi" dengan "L 9999 ZZ"
    And user mengklik tombol "Batal"
    And user mengonfirmasi pembatalan
    And user membuka pop-up riwayat penugasan
    Then dialog menampilkan tepat 2 entri riwayat
    And dialog tidak menampilkan armada "L 9999 ZZ"

  @edge @priority-low @REQ-059 @screen-isi-data-tracking @TC-E-042
  Scenario: Keterangan panjang 2000 karakter tetap tersimpan
    Given user berada di halaman "Isi Data Tracking"
    And user melengkapi tanggal dan foto tahap "Selesai Muat"
    When user mengisi field "Keterangan" dengan teks 2000 karakter
    And user mengklik tombol "Simpan"
    Then sistem menampilkan notifikasi data tersimpan
    And keterangan tersimpan utuh tanpa terpotong

  # ==========================================================================
  # EDGE - SIMPAN PARSIAL PENUGASAN FTL/FCL (REQ-081 s.d. REQ-101) - improvement 2026-11
  # ==========================================================================

  @edge @priority-medium @REQ-087 @screen-sp-ok @screen-sp-ftl @TC-E-043
  Scenario: Menutup pop-up parsial dengan Esc atau klik di luar sama dengan Tugaskan Armada Lain
    Given user telah menyimpan card "Armada 1" order FTL 3 armada lewat Simpan per card
    And pop-up parsial "Penugasan Berhasil" sedang tampil
    When user menekan tombol "Escape"
    Then pop-up tertutup
    And user tetap berada di halaman "Tambah Penugasan"
    And sistem menampilkan card "Armada 2" dan "Armada 3"

  @edge @priority-medium @REQ-087 @screen-sp-ok @screen-127 @TC-E-044
  Scenario: Menutup pop-up final dengan Esc atau klik di luar mengarah ke Daftar Penugasan
    Given order FTL "ORD-FTL-2ARM" berjumlah 2 armada dan card "Armada 1" sudah disimpan lewat Simpan per card
    And user menyimpan card terakhir "Armada 2" lewat tombol "Simpan" di card
    And pop-up final "Penugasan Berhasil" sedang tampil
    When user mengklik area di luar pop-up
    Then user diarahkan ke halaman "Penugasan Tracking"

  @edge @priority-high @REQ-089 @REQ-088 @screen-sp-fcl @TC-E-045
  Scenario: Mengosongkan field jadwal menyembunyikan card dan mengisinya kembali memulihkan isian card
    Given order FCL "ORD-FCL-2KTN" Door to Door berjumlah 2 kontainer dan belum ada kontainer yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FCL-2KTN"
    And user melengkapi jadwal kapal
    And user mengisi field "No. Kontainer" pada card "Kontainer 1" dengan "ATCU271102"
    When user mengosongkan field "Voyage"
    Then sistem tidak menampilkan card "Kontainer 1"
    And tombol "Simpan Semua" dalam keadaan disabled
    When user mengisi field "Voyage" dengan "V2711"
    Then sistem menampilkan card "Kontainer 1"
    And field "No. Kontainer" pada card "Kontainer 1" tetap bernilai "ATCU271102"

  @edge @priority-high @REQ-035 @REQ-024 @screen-sp-ftl @screen-127 @TC-E-046
  Scenario: Batal setelah simpan parsial tidak menghapus penugasan yang sudah tersimpan
    Given order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan card "Armada 1" sudah disimpan
    And user berada di halaman "Tambah Penugasan" dengan card sisa "Armada 2" dan "Armada 3"
    And user mengisi sebagian card "Armada 2"
    When user mengklik tombol "Batal"
    And user menerima (OK) dialog konfirmasi native "Perubahan akan hilang. Yakin ingin membatalkan?"
    Then user diarahkan ke halaman "Penugasan Tracking"
    And assignment "Armada 1" order "ORD-FTL-3ARM" tetap tampil di daftar
    And order "ORD-FTL-3ARM" tetap tampil di "Pilih Order" pada halaman "Tambah Penugasan"

  @edge @priority-medium @REQ-029 @REQ-084 @screen-sp-ftl @TC-E-047
  Scenario: Menyimpan card tengah lebih dulu mempertahankan nomor asli card sisa
    Given order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FTL-3ARM"
    When user melengkapi dan menyimpan card "Armada 2" lewat Simpan per card
    And user mengklik tombol "Tugaskan Armada Lain" pada pop-up
    Then sistem menampilkan card "Armada 1" dan "Armada 3"
    And sistem tidak menampilkan card "Armada 2"

  @edge @priority-medium @REQ-086 @REQ-081 @screen-sp-ok @screen-sp-ftl @TC-E-048
  Scenario: Teks pop-up memakai jumlah unit yang disimpan pada aksi tersebut
    Given order FTL "ORD-FTL-4ARM" berjumlah 4 armada dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FTL-4ARM"
    When user melengkapi dan menyimpan card "Armada 1" lewat Simpan per card
    Then pop-up parsial menampilkan teks "Penugasan untuk 1"
    And pop-up parsial tidak menampilkan teks "Penugasan untuk 4"
    When user mengklik tombol "Tugaskan Armada Lain"
    And user melengkapi dan menyimpan card "Armada 2" lewat Simpan per card
    Then pop-up parsial menampilkan teks "Penugasan untuk 1"
    And pop-up parsial tidak menampilkan teks "Penugasan untuk 3"

  @edge @priority-medium @REQ-086 @REQ-033 @screen-sp-ok @screen-sp-ftl @TC-E-049
  Scenario: Teks pop-up FTL memakai jenis armada order untuk armada master maupun manual
    Given order FTL "ORD-FTL-CDE" memesan jenis armada "CDE" dengan Jumlah Armada 2
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FTL-CDE"
    When user mengisi card "Armada 1" dengan armada "Isi Data Manual" (No. Polisi dan Jenis Armada "CDE") dan menyimpannya lewat Simpan per card
    Then pop-up menampilkan teks "Penugasan untuk 1 CDE telah ditambahkan ke dalam sistem"
    When user mengklik tombol "Tugaskan Armada Lain"
    And user mengisi card "Armada 2" dengan armada "Pilih Dari Master" dan menyimpannya lewat Simpan per card
    Then pop-up menampilkan teks "Penugasan untuk 1 CDE telah ditambahkan ke dalam sistem"

  @edge @priority-medium @REQ-083 @REQ-043 @REQ-030 @screen-134 @TC-E-050
  Scenario: Order LCL tetap memakai layout lama dengan jadwal kapal di bawah card
    Given order LCL "LKL903900010" belum ditugaskan
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "LKL903900010"
    Then sistem menampilkan 1 card input kontainer tanpa menunggu jadwal kapal diisi
    And section jadwal kapal berada di bawah card kontainer
    And sistem tidak menampilkan tombol "Simpan Semua" maupun tombol "Simpan" di dalam card
    And footer menampilkan tombol "Batal" dan "Simpan"

  @edge @priority-medium @REQ-007 @REQ-060 @screen-127 @TC-E-052
  Scenario: Action menu baris berstatus Selesai hanya menampilkan tiga opsi
    Given user berada di halaman "Penugasan Tracking"
    When user mengklik tombol "Aksi" pada baris berstatus "Selesai"
    Then sistem menampilkan "Detail"
    And sistem menampilkan "Bagikan Tracking"
    And sistem menampilkan "Riwayat Perubahan"
    But sistem tidak menampilkan "Edit"
    And sistem tidak menampilkan "Isi Data Tracking"
    And sistem tidak menampilkan "Isi Kendala"
    And sistem tidak menampilkan "Alihkan Armada"
    And sistem tidak menampilkan "Penugasan Sopir Bongkar"

  @edge @priority-medium @REQ-099 @REQ-081 @screen-sp-ftl @TC-E-053
  Scenario: Kapasitas order tersisa membuat dua sesi menyimpan armada dan sopir yang sama keduanya diterima
    Given order FTL "ORD-FTL-2ARM" berjumlah 2 armada dan belum ada unit yang ditugaskan
    And user A dan user B membuka halaman "Tambah Penugasan" untuk order yang sama
    When user A memilih armada "L6001BB" dan sopir "Meikel" pada card "Armada 1" lalu menyimpannya
    And user B memilih armada "L6001BB" dan sopir "Meikel" pada card "Armada 2" lalu menyimpannya
    Then penyimpanan oleh user B seharusnya ditolak karena armada dan sopir yang sama sudah ditugaskan pada order yang sama
    And order "ORD-FTL-2ARM" tidak memiliki dua assignment dengan armada atau sopir yang sama
    When kapasitas order sudah penuh dan user C menyimpan dari form basi
    Then server menolak POST dengan HTTP 409 "ORDER_ALREADY_ASSIGNED"

  @edge @priority-medium @REQ-085 @REQ-083 @screen-sp-ftl @screen-sp-ok @TC-E-054
  Scenario: Card terakhir disimpan lewat tombol Simpan card setelah parsial menampilkan pop-up Penugasan Berhasil
    Given order FTL "ORD-FTL-3ARM" berjumlah 3 armada dengan card "Armada 1" dan "Armada 2" sudah disimpan lewat Simpan per card
    And user berada di halaman "Tambah Penugasan" dengan card sisa "Armada 3"
    When user melengkapi card "Armada 3"
    And user mengklik tombol "Simpan" pada card "Armada 3"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan pop-up "Penugasan Berhasil" dengan teks "Penugasan untuk 1"
    And pop-up hanya menampilkan tombol "Daftar Penugasan"
    And sistem tidak menampilkan toast "Penugasan berhasil dibuat"

  @edge @priority-low @REQ-099 @screen-sp-ftl @TC-E-051
  Scenario: Penugasan armada dan sopir yang sama lintas order pada tanggal muat sama
    Given order FTL "ORD-A" sudah ditugaskan dengan armada "L6001BB" dan sopir "Meikel"
    And order FTL "ORD-B" memiliki tanggal muat yang sama dan belum ditugaskan
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "ORD-B"
    And user memilih armada "L6001BB" dan sopir "Meikel" pada card "Armada 1"
    And user menyimpan card tersebut dan mengonfirmasi pada dialog "Konfirmasi Penugasan"
    Then perilaku sistem dicatat sebagai observasi sampai ada keputusan PO

  # ==========================================================================
  # STRESS - VOLUME BESAR, SESI PARALEL, PAYLOAD PANJANG, TIMEOUT
  # ==========================================================================

  @stress @priority-medium @REQ-004 @screen-127 @TC-S-001
  Scenario: Lima puluh sesi paralel membuka daftar Penugasan Tracking
    Given 50 user aktif membuka halaman "Penugasan Tracking" secara bersamaan
    Then seluruh sesi menerima respons tanpa error server
    And setiap sesi menampilkan maksimal 20 baris pada tabel penugasan

  @stress @priority-medium @REQ-004 @REQ-005 @screen-127 @TC-S-002
  Scenario: Daftar dengan sepuluh ribu data tetap dibatasi dua puluh baris per halaman
    Given tersedia 10000 data penugasan tracking
    When user berada di halaman "Penugasan Tracking"
    Then sistem menampilkan maksimal 20 baris pada tabel penugasan
    And halaman selesai dimuat dalam waktu wajar
    And baris pertama tabel adalah data terbaru

  @stress @priority-low @REQ-004 @screen-127 @TC-S-003
  Scenario: Klik cepat berulang pada tombol next pagination tidak merusak state tabel
    Given tersedia 10000 data penugasan tracking
    And user berada di halaman "Penugasan Tracking"
    When user mengklik tombol next pagination 50 kali secara cepat
    Then nomor halaman aktif konsisten dengan data yang ditampilkan
    And sistem tidak menampilkan error aplikasi

  @stress @priority-low @REQ-009 @screen-127 @TC-S-004
  Scenario: Filter ID Order dengan lima ribu karakter ditangani sistem
    Given user berada di halaman "Penugasan Tracking"
    When user mengisi field "ID Order" dengan teks 5000 karakter
    And user mengklik tombol "Terapkan"
    Then sistem tidak menampilkan error aplikasi
    And sistem menampilkan state data kosong atau pesan validasi panjang input

  @stress @priority-low @REQ-019 @screen-127 @TC-S-005
  Scenario: Menekan Terapkan berulang kali tidak menghasilkan permintaan bertumpuk yang gagal
    Given user berada di halaman "Penugasan Tracking"
    And user mengisi field "ID Order" dengan "ORD76392092"
    When user mengklik tombol "Terapkan" 30 kali secara cepat
    Then hasil akhir tabel konsisten dengan kriteria filter
    And sistem tidak menampilkan error aplikasi

  @stress @priority-medium @REQ-019 @REQ-004 @screen-127 @TC-S-006
  Scenario: Filter yang menghasilkan lima ribu baris tetap terpaginasi
    Given tersedia 10000 data penugasan tracking
    And user berada di halaman "Penugasan Tracking"
    When user memilih "FTL" pada field "Jenis Shipment"
    And user mengklik tombol "Terapkan"
    Then sistem menampilkan maksimal 20 baris pada tabel penugasan
    And info paginasi menampilkan total data hasil filter

  @stress @priority-medium @REQ-029 @REQ-082 @screen-134 @screen-sp-ftl @TC-S-007
  Scenario: Order dengan dua puluh armada menampilkan dan menyimpan dua puluh card
    Given order "ORD-FTL-20ARM" memiliki Jumlah Armada 20 dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "ORD-FTL-20ARM"
    Then sistem menampilkan 20 card input armada
    When user mengisi seluruh 20 card dengan data valid
    And user mengklik tombol "Simpan Semua"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @stress @priority-low @REQ-031 @REQ-033 @screen-143 @TC-S-008
  Scenario: Dropdown master dengan lima ribu armada tetap responsif saat dicari
    Given data master memuat 5000 armada
    And user berada di halaman "Tambah Penugasan"
    When user mengklik field "No. Polisi"
    And user mengetik "L545" pada dropdown master
    Then dropdown menampilkan hasil pencarian yang terfilter
    And dropdown tidak mengalami freeze

  @stress @priority-low @REQ-024 @REQ-025 @screen-134 @TC-S-009
  Scenario: Daftar Pilih Order dengan dua ribu order tetap dapat dicari dan dipilih
    Given terdapat 2000 order yang belum ditugaskan
    And user berada di halaman "Tambah Penugasan"
    When user mengisi field "Cari Order" dengan "LKL9039023"
    Then daftar "Pilih Order" menampilkan hasil terfilter
    When user memilih order pertama pada hasil pencarian
    Then jumlah order terpilih adalah 1

  @stress @priority-high @REQ-036 @screen-134 @screen-sp-konf @TC-S-010
  Scenario: Klik ganda pada tombol Simpan tidak membuat penugasan duplikat
    Given user berada di halaman "Tambah Penugasan"
    And order FTL 1 armada terpilih dan seluruh field required sudah terisi valid
    When user mengklik tombol "Simpan" pada footer
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan" dua kali secara cepat
    Then hanya 1 penugasan yang tersimpan untuk unit tersebut
    And sistem menampilkan toast "Penugasan berhasil dibuat" satu kali lalu diarahkan ke halaman "Penugasan Tracking"

  @stress @priority-high @REQ-024 @screen-134 @TC-S-011
  Scenario: Dua sesi paralel menyimpan penugasan untuk order yang sama
    Given user A dan user B memilih order "LKL903901897" pada waktu bersamaan
    When keduanya menyimpan unit yang sama dan mengonfirmasi pada dialog "Konfirmasi Penugasan"
    Then jumlah assignment order "LKL903901897" tidak melebihi jumlah armada order
    And sesi kedua menerima pesan error bahwa unit sudah ditugaskan

  @stress @priority-medium @REQ-029 @REQ-039 @REQ-040 @screen-134 @screen-sp-fcl @TC-S-012
  Scenario: Order FCL dengan sepuluh kontainer dapat diisi dan disimpan
    Given order "ORD-FCL-10KTN" memiliki Jumlah Kontainer 10
    And user berada di halaman "Tambah Penugasan"
    When user memilih order "ORD-FCL-10KTN"
    And user melengkapi jadwal kapal
    Then sistem menampilkan 10 card input kontainer
    When user mengisi No. Kontainer, No. Segel, Armada Muat, dan Sopir Muat pada seluruh card
    And user mengklik tombol "Simpan Semua"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan"
    Then sistem menampilkan toast "Penugasan berhasil dibuat"
    And user otomatis diarahkan ke halaman "Penugasan Tracking"
    And sistem tidak menampilkan pop-up "Penugasan Berhasil"

  @stress @priority-low @REQ-048 @REQ-049 @screen-135 @screen-sp-fcl @TC-S-013
  Scenario: Menambahkan lima puluh baris kapal connecting tetap tervalidasi
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FCL "LKL903902398"
    And user melengkapi data kapal utama dengan Tiba (ETA) "25/08/2026"
    And user memilih "Connecting" pada "Jenis Jadwal Kapal"
    When user mengklik tombol "Tambah Kapal Connecting" 49 kali
    Then sistem menampilkan 50 baris "Data Kapal Connecting"
    When user mengisi ETD baris ke-50 dengan "30/08/2026"
    Then sistem menampilkan pesan "ETD Connecting maksimal Tiba (ETA)" pada baris ke-50
    And sistem tidak menampilkan card "Kontainer 1"

  @stress @priority-low @REQ-040 @screen-134 @screen-sp-fcl @TC-S-014
  Scenario: Input No. Segel sepanjang seribu karakter ditangani sistem
    Given user berada di halaman "Tambah Penugasan"
    And user memilih order FCL "LKL903902398"
    And user melengkapi jadwal kapal
    When user mengisi field "No. Segel" pada kontainer 1 dengan teks 1000 karakter
    And user melengkapi field lain pada card "Kontainer 1"
    And user mengklik tombol "Simpan" pada card "Kontainer 1"
    Then sistem menampilkan pesan validasi panjang input atau dialog "Konfirmasi Penugasan"
    And sistem tidak menampilkan error aplikasi

  @stress @priority-medium @REQ-057 @screen-isi-data-tracking @TC-S-015
  Scenario: Mengunggah enam foto berukuran empat MB sekaligus
    Given user berada di halaman "Isi Data Tracking"
    When user mengunggah 6 file JPG masing-masing berukuran 4 MB
    Then seluruh 6 foto berhasil terunggah
    And sistem tidak menampilkan alert batas foto
    When user mengklik tombol "Simpan"
    Then sistem menampilkan notifikasi data tersimpan

  @stress @priority-medium @REQ-054 @REQ-060 @REQ-062 @screen-isi-data-tracking @TC-S-016
  Scenario: Order dengan lima belas kota drop diisi berurutan sampai selesai
    Given order "ORD-MULTIDROP-15" memiliki 15 kota drop
    When user berada di halaman "Isi Data Tracking" untuk order "ORD-MULTIDROP-15"
    Then sistem menampilkan 15 section form tracking terpisah
    When user melengkapi seluruh tahap untuk 15 kota drop secara berurutan
    Then setiap section yang selesai ter-collapse otomatis
    And status penugasan cocok dengan pola "Selesai|Selesai Bongkar"

  @stress @priority-low @REQ-059 @screen-isi-data-tracking @TC-S-017
  Scenario: Keterangan sepuluh ribu karakter ditangani tanpa error
    Given user berada di halaman "Isi Data Tracking"
    And user melengkapi tanggal dan foto tahap "Selesai Muat"
    When user mengisi field "Keterangan" dengan teks 10000 karakter
    And user mengklik tombol "Simpan"
    Then sistem menampilkan notifikasi data tersimpan atau pesan validasi panjang input
    And sistem tidak menampilkan error aplikasi

  @stress @priority-high @REQ-060 @screen-isi-data-tracking @TC-S-018
  Scenario: Klik ganda pada Simpan tracking tidak menduplikasi tahap
    Given user berada di halaman "Isi Data Tracking"
    And user melengkapi form tahap "Selesai Muat"
    When user mengklik tombol "Simpan" dua kali secara cepat
    Then hanya 1 entri tahap "Selesai Muat" yang tercatat pada History Tracking
    And status penugasan cocok dengan pola "Dalam Perjalanan|Selesai Muat"

  @stress @priority-medium @REQ-050 @REQ-060 @screen-isi-data-tracking @TC-S-019
  Scenario: Dua admin mengisi data tracking order yang sama secara bersamaan
    Given admin A dan admin B membuka halaman "Isi Data Tracking" untuk order "ORD82090192"
    When keduanya menyimpan tahap "Selesai Muat" pada waktu hampir bersamaan
    Then hanya 1 entri tahap yang tercatat
    And sesi kedua menerima notifikasi konflik atau data sudah diperbarui

  @stress @priority-high @REQ-066 @screen-140 @screen-isi-data-tracking @TC-S-020
  Scenario: Navigasi bolak-balik Isi Data Tracking dan Penugasan Sopir Bongkar tiga puluh kali
    Given user berada di halaman "Isi Data Tracking" pada tahap "Selesai Bongkar"
    When user membuka form "Penugasan Sopir Bongkar" lalu mengklik "Batal" sebanyak 30 kali
    Then setiap pembatalan mengembalikan user ke halaman "Isi Data Tracking"
    And user tidak pernah diarahkan ke halaman "Penugasan Tracking"
    And data tahap tracking sebelumnya tetap utuh

  @stress @priority-low @REQ-072 @REQ-073 @screen-pop-up-3 @TC-S-021
  Scenario: Modal riwayat penugasan dengan dua ratus entri tetap dapat digulir
    Given penugasan "LTL0152708249" memiliki 200 entri riwayat perubahan
    And user berada di halaman "Detail Penugasan"
    When user mengklik pemicu riwayat penugasan "Lihat Detail"
    Then dialog "Riwayat Penugasan" menampilkan daftar entri yang dapat digulir
    And sistem tidak menampilkan error aplikasi

  @stress @priority-medium @REQ-076 @REQ-080 @screen-149 @TC-S-022
  Scenario: Tiga puluh kali perubahan penugasan tercatat seluruhnya pada riwayat
    Given penugasan "LKL903902399" berstatus "Belum Berangkat"
    When user melakukan 30 kali perubahan nopol melalui halaman "Edit Penugasan"
    And user membuka menu aksi "Riwayat Perubahan" pada baris "LKL903902399"
    Then dialog menampilkan 30 entri riwayat perubahan
    And setiap entri memuat tanggal perubahan

  @stress @priority-medium @REQ-060 @screen-isi-data-tracking @TC-S-023
  Scenario: Sesi kedaluwarsa saat mengisi form tracking panjang ditangani dengan aman
    Given user berada di halaman "Isi Data Tracking"
    And user mengisi form selama lebih dari batas waktu sesi
    When user mengklik tombol "Simpan"
    Then sistem menampilkan pesan sesi berakhir dan meminta login ulang
    And data tracking tidak tersimpan sebagian

  @stress @priority-low @REQ-071 @screen-133a @TC-S-024
  Scenario: History Tracking dengan dua puluh lima kota drop tetap dapat ditampilkan
    Given order "ORD-MULTIDROP-25" memiliki 25 kota drop yang seluruh tahapnya terisi
    When user berada di halaman "Detail Penugasan" untuk order "ORD-MULTIDROP-25"
    And user membuka section "History Tracking"
    Then seluruh grup lokasi ditampilkan tanpa error
    And halaman tetap responsif saat digulir

  # ==========================================================================
  # STRESS - SIMPAN PARSIAL PENUGASAN FTL/FCL (REQ-081 s.d. REQ-101) - improvement 2026-11
  # ==========================================================================

  @stress @priority-low @REQ-081 @REQ-084 @REQ-085 @screen-sp-ftl @screen-sp-ok @TC-S-025
  Scenario: Order dua puluh armada disimpan bertahap lewat Simpan per card
    Given order FTL "ORD-FTL-20ARM" memiliki Jumlah Armada 20 dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FTL-20ARM"
    When user menyimpan card satu per satu lewat Simpan per card sebanyak 19 kali dengan memilih "Tugaskan Armada Lain" setelah setiap simpan
    Then setiap pop-up menampilkan teks "Penugasan untuk 1" dengan tombol "Tugaskan Armada Lain"
    And jumlah card yang tampil berkurang satu setiap kali simpan
    When user menyimpan card terakhir lewat Simpan per card
    Then pop-up final hanya menampilkan tombol "Daftar Penugasan"
    And order "ORD-FTL-20ARM" memiliki 20 assignment tanpa duplikasi

  @stress @priority-high @REQ-081 @REQ-036 @screen-sp-ftl @screen-sp-konf @TC-S-026
  Scenario: Klik ganda tombol Simpan pada dialog konfirmasi Simpan per card tidak menggandakan assignment
    Given order FTL "ORD-FTL-3ARM" berjumlah 3 armada dan belum ada unit yang ditugaskan
    And user berada di halaman "Tambah Penugasan"
    And user memilih order "ORD-FTL-3ARM"
    And user melengkapi card "Armada 1"
    When user mengklik tombol "Simpan" pada card "Armada 1"
    And user mengklik tombol "Simpan" pada dialog "Konfirmasi Penugasan" dua kali secara cepat
    Then hanya 1 POST /api/penugasan (201) terkirim dan hanya 1 assignment tersimpan untuk "Armada 1"
    And pop-up "Penugasan Berhasil" menampilkan teks "Penugasan untuk 1"
