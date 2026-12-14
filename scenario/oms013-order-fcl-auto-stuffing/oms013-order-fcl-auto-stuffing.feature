# Catatan bahasa: keywords Gherkin dalam Inggris (Feature/Background/Scenario/Given/When/Then/And/Examples); teks langkah dalam Bahasa Indonesia.
# Modul: OMS013 — Order FCL Auto Stuffing (OMS)
# Sumber: output/oms013-order-fcl-auto-stuffing/oms013-order-fcl-auto-stuffing.analysis.md
# Catatan: teks alert kapasitas mengikuti desain ("... kapasitas armada"); istilah status mengikuti spec
#          (alias desain: "Isi Data Dasar"="Isi Data Pengiriman", "Terkirim"="Selesai").

# Revisi 2026-12-14 (spec-drift regresi): skenario bertanda @revisi-2026-12-14 disesuaikan dengan aplikasi live; @bug-candidate-REG-xx = bug nyata, ekspektasi spec dipertahankan. Rincian: results/_revisi-dok__oms012-013__20261214.md

@oms013 @order-fcl @auto-stuffing
Feature: Order FCL dengan Auto Stuffing pada OMS
  Sebagai Staff Operasional Shipper
  Saya ingin membuat, mengelola, dan memantau Order FCL yang barangnya diambil dari Master Barang
  Agar order terkirim dengan muatan tervisualisasi (auto stuffing) dan dapat dilacak via No. Perjalanan

  Background:
    Given saya login sebagai "Staff Operasional" pada OMS shipper "Mentari Sumber Kertas"
    And saya berada di halaman "Daftar Order"

  # ============================================================
  # POSITIVE
  # ============================================================

  @positive @e2e @REQ-001 @REQ-031 @REQ-032 @step1 @step2 @step3 @step4
  Scenario: OMS013-POS-001 — Buat Order FCL Normal end-to-end hingga status Menunggu Penugasan
    When saya klik button "Buat Order"
    And saya memilih jenis pengiriman "FCL"
    And saya mengisi seluruh field wajib Step 1 dengan tipe pengiriman "Normal"
    And saya klik button "Selanjutnya"
    And saya menambahkan barang dari Master Barang ke setiap kontainer dan mengisi Jumlah
    And saya klik button "Selanjutnya"
    And saya mengisi Vendor, Tanggal Permintaan Muat, dan Harga
    And saya klik button "Selanjutnya"
    And saya klik button "Simpan" pada Step Review
    Then order baru tampil di Daftar Order dengan status "Menunggu Penugasan"

  # revisi 2026-12-14 (SPEC-DRIFT) — Tipe Pengiriman bukan dropdown: paragraf read-only auto-derive ("Tipe Pengiriman: Normal — mengikuti jumlah baris Data Pengirim & Data Penerima"); langkah memilih Tipe dihapus.
  @positive @REQ-004 @REQ-005 @REQ-006 @REQ-007 @REQ-008 @spec-conflict @step1 @revisi-2026-12-14
  Scenario: OMS013-POS-002 — Step 1: mengisi field wajib lalu lanjut ke Step 2
    When saya klik button "Buat Order"
    And saya memilih jenis pengiriman "FCL"
    And saya memilih Pelabuhan Asal "Tanjung Perak (SUB)"
    And saya memilih Pelabuhan Tujuan "Panjang (PNJ)"
    And saya memilih Jenis Kontainer "20 DRY"
    And saya mengisi Jumlah Kontainer "2"
    Then paragraf "Tipe Pengiriman: Normal" tampil (otomatis, bukan dropdown)
    When saya memilih Metode Pengiriman "Door to Door"
    And saya mengisi Data Pengirim dan Data Penerima dengan data valid
    And saya klik button "Selanjutnya"
    Then stepper menunjukkan langkah aktif "Data Barang"

  @positive @REQ-004 @step1
  Scenario: OMS013-POS-003 — Step 1: auto-draft Data Pengirim dari Master Droppoint
    When saya klik button "Buat Order" dan memilih jenis pengiriman "FCL" dengan tipe "Normal"
    And saya memilih Drop Point Asal "Gudang MSK Region 2"
    Then field "Pengirim" terisi otomatis
    And field Provinsi Asal, Kota/Kab. Asal, Kecamatan Asal, Desa/Kelurahan Asal, Kode Pos, dan Alamat Asal terisi otomatis dan bersifat read-only

  @positive @REQ-004 @step1
  Scenario: OMS013-POS-004 — Step 1: auto-draft Data Penerima dari Master Droppoint
    When saya klik button "Buat Order" dan memilih jenis pengiriman "FCL" dengan tipe "Normal"
    And saya memilih Drop Point Tujuan "Gudang Jaya Retail Lampung"
    Then field "Penerima" terisi otomatis
    And field alamat tujuan terisi otomatis dan bersifat read-only

  @positive @REQ-002 @REQ-009 @REQ-010 @REQ-011 @REQ-014 @step2 @modal-pilih-barang
  Scenario: OMS013-POS-005 — Step 2: memilih barang dari Master Barang via modal Pilih Barang
    Given saya berada di Step 2 "Data Barang" pada order FCL baru
    When saya klik button "Pilih Barang" pada card "Kontainer 1"
    And saya mencari barang dengan kata kunci "Kertas HVS"
    And saya mencentang checkbox barang "SKU-PPR-001" dan "SKU-PPR-002"
    And saya klik button "Simpan" pada modal
    Then tabel barang Kontainer 1 menampilkan baris "SKU-PPR-001" dan "SKU-PPR-002"

  @positive @REQ-015 @step2
  Scenario: OMS013-POS-006 — Step 2: field barang ter-draft read-only dari Master Barang
    Given saya berada di Step 2 dengan barang "SKU-PPR-001" pada Kontainer 1
    Then kolom Kode SKU, Nama Barang, Kemasan, Kubikasi, Dimensi, dan Berat terisi dari Master Barang
    And kolom-kolom tersebut tidak dapat diubah

  @positive @REQ-012 @step2 @modal-pilih-barang
  Scenario: OMS013-POS-007 — Step 2: label "Sudah Ditambahkan" pada barang yang sudah masuk kontainer
    Given Kontainer 1 sudah memuat barang "SKU-PPR-001"
    When saya klik button "Pilih Barang" pada card "Kontainer 1"
    Then barang "SKU-PPR-001" pada modal berlabel "Sudah Ditambahkan"

  @positive @REQ-013 @step2 @modal-pilih-barang
  Scenario: OMS013-POS-008 — Step 2: counter jumlah barang terpilih pada modal
    Given saya membuka modal "Pilih Barang" pada Kontainer 1
    When saya mencentang 3 barang
    Then counter modal menampilkan jumlah barang terpilih "3"

  @positive @REQ-016 @REQ-023 @step2
  Scenario: OMS013-POS-009 — Step 2: mengisi Jumlah per baris barang lalu lanjut
    Given saya berada di Step 2 dengan 2 barang pada Kontainer 1
    When saya mengisi Jumlah "200" untuk setiap baris barang
    And saya klik button "Selanjutnya"
    Then stepper menampilkan langkah aktif "Vendor dan Harga"

  # revisi 2026-12-02 — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @positive @REQ-017 @REQ-018 @REQ-051 @REQ-052 @step2
  Scenario: OMS013-POS-010 — Step 2: centang Tambahkan Asuransi memunculkan kolom Nilai Barang per kontainer (nilai master teks, master kosong input wajib)
    Given saya berada di Step 2 dengan Kontainer 1 berisi barang bernilai master dan barang tanpa nilai master, serta barang pada Kontainer 2
    When saya mencentang checkbox "Tambahkan Asuransi" pada Kontainer 1
    Then kolom "Nilai Barang" tampil pada Kontainer 1
    And kolom "Nilai Barang" tidak tampil pada Kontainer 2
    And nilai barang bernilai master tampil sebagai teks "Rp 100.000"
    When saya mengisi textbox Nilai Barang barang tanpa nilai master dengan "365000"
    And saya klik button "Selanjutnya"
    Then stepper menampilkan langkah aktif "Vendor dan Harga"

  @positive @REQ-019 @step2
  Scenario: OMS013-POS-011 — Step 2: Nomor DO multi-nilai dipisah koma tampil sebagai chip
    Given saya berada di Step 2 pada Kontainer 1
    When saya mengisi Nomor DO "TGK783898202U,TBL28371302"
    Then field Nomor DO menampilkan 2 chip "TGK783898202U" dan "TBL28371302"
    And setiap chip memiliki tombol hapus "×"

  @positive @REQ-020 @step2
  Scenario: OMS013-POS-012 — Step 2: menghapus barang per baris
    Given Kontainer 1 memuat 3 baris barang
    When saya klik icon hapus pada baris "SKU-BKU-001"
    Then baris "SKU-BKU-001" hilang dari tabel Kontainer 1
    And total kubikasi dan total berat Kontainer 1 terhitung ulang

  # revisi 2026-12-02 (catatan saja, langkah tidak berubah): lihat OMS013-POS-039
  @positive @REQ-024 @step3
  Scenario: OMS013-POS-013 — Step 3: mengisi Vendor, Tanggal Permintaan Muat, dan Harga
    Given saya berada di Step 3 "Vendor dan Harga"
    When saya memilih Vendor "PT Logistik Transportasi Nusantara"
    And saya mengisi Tanggal Permintaan Muat "24/07/2026 14:30"
    And saya mengisi Harga "12.000.000"
    Then ringkasan menampilkan Drop Point Asal, Drop Point Tujuan, dan Jenis Kontainer
    And tabel ringkasan muatan menampilkan Total Berat, Total Kubikasi, dan Total Nilai Barang per kontainer

  # revisi 2026-12-14 (SPEC-DRIFT) — Default PPN/PPh Step 3 bukan tetap 1,1%/2%, melainkan nilai order terakhir (GET /api/order/price-components/last; draf & order dibatalkan ikut dihitung; nilai 0 dipakai apa adanya). Skenario kini mengisi persentase eksplisit agar kalkulasi deterministik; checkbox dipastikan tercentang (live default tercentang, FND-OMS015-05 tetap dilacak terpisah).
  @positive @REQ-024 @step3 @revisi-2026-12-14
  Scenario: OMS013-POS-014 — Step 3: komponen harga PPN dan PPh via checkbox Gunakan komponen harga
    Given saya berada di Step 3 dengan Harga "30.000.000"
    And checkbox "Gunakan komponen harga" tercentang
    Then input "PPN" dan "PPh" tampil dengan nilai awal sama dengan PPN/PPh order terakhir
    When saya mengisi PPN "1,1" dan PPh "2"
    Then panel kalkulasi menampilkan "Harga DPP", "PPN (1,1%)", "PPh (2%)", dan "Total Harga"
    And Total Harga terhitung "Rp. 29.730.000"

  # revisi 2026-12-02 — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @positive @REQ-026 @REQ-055 @step3
  Scenario: OMS013-POS-015 — Step 3: tidak ada baris komponen Asuransi (0,2%) meski ada kontainer diasuransikan
    Given Kontainer 2 diasuransikan dan saya berada di Step 3
    When saya mencentang checkbox "Gunakan komponen harga"
    Then ringkasan harga menampilkan Harga DPP, PPN, PPh, dan Total Harga
    And ringkasan harga tidak menampilkan baris "Asuransi (0,2%)"
    And Total Harga sama dengan Harga DPP ditambah PPN dikurangi PPh

  # revisi 2026-12-02 — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @positive @REQ-028 @REQ-029 @step4
  Scenario: OMS013-POS-016 — Step 4: review read-only dengan struktur Data Barang OMS dan label Diasuransikan
    Given saya berada di Step 4 "Review" dengan Kontainer 2 diasuransikan
    Then seluruh section Review bersifat read-only
    And section Data Barang menampilkan Kode SKU, Nama Barang, Kemasan, Kubikasi/Dimensi, Berat, dan Jumlah
    And kolom "Nilai Barang" hanya tampil pada Kontainer 2 dengan nilai sama seperti Step 2
    And judul Kontainer 2 menampilkan label "Diasuransikan"
    And ringkasan Vendor dan Harga tidak menampilkan baris "Asuransi (0,2%)"

  @positive @REQ-003 @REQ-030 @step4 @visualisasi
  Scenario: OMS013-POS-017 — Step 4: membuka pop up Visualisasi Muatan dari card Data Barang
    Given saya berada di Step 4 "Review"
    When saya klik button "Visualisasi Muatan" pada card Data Barang
    Then pop up visualisasi muatan tampil
    And pop up menampilkan Total Kubikasi, Total Berat, tab per kontainer, progress "Berat Terpakai" dan "Ruang Terpakai", serta canvas muatan 3D

  @positive @REQ-031 @REQ-032 @step4
  Scenario: OMS013-POS-018 — Step 4: Simpan mengubah status menjadi Menunggu Penugasan
    Given saya berada di Step 4 "Review" dengan seluruh data valid
    When saya klik button "Simpan"
    Then status order menjadi "Menunggu Penugasan"
    And order tampil di Daftar Order dengan badge status "Menunggu Penugasan"

  @positive @REQ-033 @draft
  Scenario Outline: OMS013-POS-019 — Simpan ke Draf pada tiap step menghasilkan status draft yang sesuai
    Given saya berada di Step <step> pada pengisian Order FCL
    When saya klik button "Simpan ke Draf"
    Then order tersimpan dengan status "<status>"
    And order tampil di Daftar Order dengan badge status "<status>"

    Examples:
      | step | status              |
      | 1    | Isi Data Pengiriman |
      | 2    | Isi Data Muatan     |
      | 3    | Isi Data Vendor     |
      | 4    | Review Order        |

  @positive @REQ-033 @REQ-042 @daftar-order
  Scenario: OMS013-POS-020 — Lanjutkan Pengisian membuka draft pada step terakhir
    Given terdapat order draft berstatus "Isi Data Muatan"
    When saya membuka action menu order tersebut dan memilih "Lanjutkan Pengisian"
    Then wizard Buat Order terbuka pada Step 2 "Data Barang" dengan data tersimpan

  @positive @REQ-034 @REQ-036 @REQ-037 @REQ-038 @edit-order
  Scenario: OMS013-POS-021 — Edit order berstatus Menunggu Penugasan lalu simpan dengan konfirmasi
    Given terdapat order berstatus "Menunggu Penugasan"
    When saya membuka action menu order tersebut dan memilih "Edit"
    Then halaman Edit Order menampilkan Jenis Pengiriman dan Tipe Pengiriman sebagai read-only
    And Jenis Kontainer, Jumlah Kontainer, Data Pengirim, Data Penerima, Data Barang, serta Vendor dan Harga dapat diubah
    When saya mengubah Jumlah Kontainer menjadi "1" dan klik button "Simpan"
    Then pop up konfirmasi simpan tampil
    When saya mengonfirmasi simpan
    Then perubahan tersimpan dan halaman kembali ke Detail Order

  @positive @REQ-039 @REQ-040 @REQ-041 @pembatalan
  Scenario: OMS013-POS-022 — Membatalkan order draft dengan Alasan Pembatalan
    Given terdapat order berstatus "Review Order"
    When saya membuka action menu order tersebut dan memilih "Batalkan Order"
    And saya mengisi "Alasan Pembatalan" dengan "Perubahan jadwal produksi"
    And saya mengonfirmasi pembatalan
    Then status order menjadi "Dibatalkan"

  @positive @REQ-039 @pembatalan
  Scenario: OMS013-POS-023 — Membatalkan order berstatus Ditugaskan
    Given terdapat order berstatus "Ditugaskan"
    When saya membuka action menu order tersebut dan memilih "Batalkan Order"
    And saya mengisi "Alasan Pembatalan" dengan "Vendor tidak tersedia"
    And saya mengonfirmasi pembatalan
    Then status order menjadi "Dibatalkan"

  # revisi 2026-12-14 (SPEC-DRIFT) — Keputusan PO: Nomor DO menjadi identitas order; aksi "Lihat No. Perjalanan"/nomor TRC sudah tidak ada, diganti aksi "Lihat Nomor DO" dan pop up "Data Nomor DO" (per kontainer "<No. Kontainer>•<Jenis Kontainer>" + Nomor DO).
  @positive @REQ-046 @REQ-047 @REQ-048 @no-perjalanan @revisi-2026-12-14
  Scenario: OMS013-POS-024 — Lihat Nomor DO menampilkan pop up Data Nomor DO per kontainer
    Given terdapat order FCL berstatus "Ditugaskan" dengan 2 kontainer dan Nomor DO terisi
    When saya klik menu "Lihat Nomor DO"
    Then pop up "Data Nomor DO" tampil dengan ID Order dan badge FCL
    And pop up menampilkan 2 baris "<No. Kontainer>•<Jenis Kontainer>" beserta Nomor DO

  # revisi 2026-12-14 (SPEC-DRIFT) — Keputusan PO: Nomor DO menjadi identitas order; aksi "Lihat No. Perjalanan"/nomor TRC sudah tidak ada, diganti aksi "Lihat Nomor DO" dan pop up "Data Nomor DO" (per kontainer "<No. Kontainer>•<Jenis Kontainer>" + Nomor DO). Tombol salin kini "Salin <ID Order>", "Salin link tracking", "Salin <Nomor DO>"; perilaku clipboard "Salin <Nomor DO>" belum diverifikasi live pada FCL (hanya tombol terdeteksi).
  @positive @REQ-044 @REQ-049 @no-perjalanan @revisi-2026-12-14
  Scenario: OMS013-POS-025 — Menyalin Nomor DO via tombol salin
    Given pop up "Data Nomor DO" terbuka
    When saya klik tombol "Salin <Nomor DO>" pada baris 1
    Then clipboard berisi Nomor DO baris 1

  # revisi 2026-12-14 (SPEC-DRIFT) — Keputusan PO: Nomor DO menjadi identitas order; aksi "Lihat No. Perjalanan"/nomor TRC sudah tidak ada, diganti aksi "Lihat Nomor DO" dan pop up "Data Nomor DO" (per kontainer "<No. Kontainer>•<Jenis Kontainer>" + Nomor DO). Detail Order tidak memuat nomor TRC; hanya judul "Kontainer n - <No. Kontainer>" dan Nomor DO pada Data Barang.
  @positive @REQ-050 @no-perjalanan @detail-order @revisi-2026-12-14
  Scenario: OMS013-POS-026 — Nomor DO dapat dilihat pada halaman Detail Order
    Given terdapat order FCL berstatus "Ditugaskan" dengan Nomor DO terisi
    When saya klik menu "Detail"
    Then Detail Order menampilkan Nomor DO per kontainer
    And Detail Order tidak menampilkan nomor "No. Perjalanan" (TRC)

  # revisi 2026-12-14 (SPEC-DRIFT) — Tombol toolbar bernama "Riwayat Pembatalan" (route /order/riwayat-pembatalan, heading "Riwayat Pembatalan Order"), bukan "Order Tidak Aktif" (keputusan PO final).
  @positive @REQ-043 @daftar-order @revisi-2026-12-14
  Scenario: OMS013-POS-027 — Riwayat Pembatalan menampilkan seluruh order yang pernah dibatalkan
    Given terdapat minimal 1 order "Dibatalkan"
    When saya klik button "Riwayat Pembatalan"
    Then halaman "Riwayat Pembatalan Order" menampilkan seluruh order yang pernah dibatalkan

  @positive @REQ-042 @daftar-order
  Scenario: OMS013-POS-028 — Riwayat Perubahan menampilkan histori perubahan order tertentu
    Given terdapat order berstatus "Menunggu Penugasan" yang pernah diedit
    When saya membuka action menu order tersebut dan memilih "Riwayat Perubahan"
    Then histori perubahan order tersebut tampil

  # revisi 2026-12-14 (SPEC-DRIFT) — Label "Pick Up n" -> "Muat n"/"Alamat Muat n"; link "Tambah Baris Input" -> tombol "Tambah Lokasi Muat"; Tipe Pengiriman auto-derive (tidak dipilih).
  @positive @REQ-004 @REQ-005 @multipickup @step1 @step2 @revisi-2026-12-14
  Scenario: OMS013-POS-029 — Buat Order FCL Multipickup dengan 2 titik pick up
    Given wizard terbuka
    When saya klik button "Tambah Lokasi Muat"
    Then "Tipe Pengiriman" otomatis "Multipickup" dan blok "Muat 1" serta "Muat 2" tampil
    When saya mengisi kedua blok muat dan klik button "Selanjutnya"
    Then Step 2 menampilkan sub-section "Alamat Muat 1" dan "Alamat Muat 2" dengan tabel barang masing-masing

  # revisi 2026-12-14 (SPEC-DRIFT) — Label "Drop Off n" -> "Bongkar n"/"Alamat Bongkar n"; tombol "Tambah Lokasi Bongkar"; Tipe Pengiriman auto-derive.
  @positive @REQ-004 @REQ-005 @multidrop @step1 @step2 @revisi-2026-12-14
  Scenario: OMS013-POS-030 — Buat Order FCL Multidrop dengan 2 titik drop off
    Given wizard terbuka
    When saya klik button "Tambah Lokasi Bongkar"
    Then "Tipe Pengiriman" otomatis "Multidrop" dan blok "Bongkar 1" serta "Bongkar 2" tampil
    When saya mengisi kedua blok bongkar dan klik button "Selanjutnya"
    Then Step 2 menampilkan sub-section "Alamat Bongkar 1" dan "Alamat Bongkar 2" dengan tabel barang masing-masing

  # revisi 2026-12-14 (SPEC-DRIFT) — Label "Pick Up i – Drop Off j" -> "Alamat Muat i / Alamat Bongkar j"; Tipe auto-derive.
  @positive @REQ-004 @REQ-005 @multipoint @step1 @step2 @revisi-2026-12-14
  Scenario: OMS013-POS-031 — Buat Order FCL Multipoint dengan kombinasi pick up dan drop off
    Given wizard terbuka
    When saya menambah lokasi Muat dan lokasi Bongkar sehingga 2 muat dan 2 bongkar
    Then "Tipe Pengiriman" otomatis "Multipoint"
    When saya mengisi seluruh blok dan klik button "Selanjutnya"
    Then Step 2 menampilkan 4 sub-section kombinasi "Alamat Muat i" / "Alamat Bongkar j"

  # revisi 2026-12-14 (SPEC-DRIFT) — Judul modal live "Data Pengirim"/"Data Penerima" (bukan "Detail Multipickup"/"Detail Multidrop"); item bernomor Muat/Bongkar (keputusan 2026-09-05, sesuaikan assertion).
  @positive @REQ-024 @multipickup @multidrop @step3 @revisi-2026-12-14
  Scenario: OMS013-POS-032 — Step 3: link Lihat Detail menampilkan modal Data Pengirim/Data Penerima
    Given saya berada di Step 3 pada order Multipoint
    When saya klik link "Lihat Detail" pada baris Drop Point Asal
    Then modal "Data Pengirim" menampilkan daftar alamat Muat beserta nama gudang dan alamat lengkap
    When saya menutup modal dan klik link "Lihat Detail" pada baris Drop Point Tujuan
    Then modal "Data Penerima" menampilkan daftar alamat Bongkar beserta nama gudang dan alamat lengkap

  # bug-candidate REG-06 (regresi 2026-12-14) — FND-OMS012-R1 varian FCL: Terapkan ke Order tidak menyalin Jumlah/Jenis drawer ke Data Unit/blok Step 2.
  @positive @REQ-003 @visualisasi @auto-stuffing @bug-candidate-REG-06
  Scenario: OMS013-POS-033 — Hitung Ulang Kontainer: simulasi ubah jumlah kontainer lalu Terapkan ke Order
    Given panel "Hitung Ulang Kontainer" terbuka dari Step 2
    When saya menambah Jumlah Kontainer menggunakan stepper "+"
    Then visualisasi muatan dan persentase "Berat Terpakai"/"Ruang Terpakai" terhitung ulang
    When saya klik button "Terapkan ke Order"
    Then data order diperbarui sesuai hasil simulasi

  # revisi 2026-12-14 (SPEC-DRIFT) — Menu Aksi live (MATRIKS PO 2026-11-26): draft = Detail, Lanjutkan Pengisian, Edit, Batalkan Order, Riwayat Perubahan (Order Kembali disabled); Menunggu Penugasan = Detail, Edit, Batalkan, Order Kembali, Riwayat Perubahan; Ditugaskan menambah "Lihat Nomor DO" (bukan "Lihat No. Perjalanan"). Lanjutkan Pengisian disabled pada status non-draft.
  @positive @REQ-042 @daftar-order @revisi-2026-12-14
  Scenario Outline: OMS013-POS-034 — Action menu per-baris sesuai status order
    Given terdapat order berstatus "<status>"
    When saya membuka action menu order tersebut
    Then aksi yang tampil adalah <aksi>

    Examples:
      | status              | aksi                                                                                                      |
      | Isi Data Pengiriman | "Detail, Lanjutkan Pengisian, Edit, Batalkan Order, Riwayat Perubahan (Order Kembali disabled)"          |
      | Isi Data Muatan     | "Detail, Lanjutkan Pengisian, Edit, Batalkan Order, Riwayat Perubahan (Order Kembali disabled)"          |
      | Isi Data Vendor     | "Detail, Lanjutkan Pengisian, Edit, Batalkan Order, Riwayat Perubahan (Order Kembali disabled)"          |
      | Review Order        | "Detail, Lanjutkan Pengisian, Edit, Batalkan Order, Riwayat Perubahan (Order Kembali disabled)"          |
      | Menunggu Penugasan  | "Detail, Edit, Batalkan Order, Order Kembali, Riwayat Perubahan (Lanjutkan Pengisian disabled)"          |
      | Ditugaskan          | "Detail, Lihat Nomor DO, Edit, Batalkan Order, Order Kembali, Riwayat Perubahan (Lanjutkan Pengisian disabled)" |

  @positive @daftar-order @filter
  Scenario: OMS013-POS-035 — Filter Daftar Order berdasarkan status
    When saya klik button "Filter"
    And saya memilih Status "Menunggu Penugasan"
    And saya klik button "Terapkan"
    Then tabel hanya menampilkan order berstatus "Menunggu Penugasan"
    When saya klik button "Reset"
    Then seluruh filter kembali kosong

  # revisi 2026-12-02 (baru) — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @positive @REQ-051 @step2
  Scenario: OMS013-POS-036 — Step 2: nilai master tampil sebagai teks master x Jumlah dan dihitung ulang saat Jumlah berubah
    Given Kontainer 1 berisi barang bernilai master "Rp 100.000" per koli dan asuransi dicentang
    When saya mengisi Jumlah barang tersebut dengan "3"
    Then Nilai Barang tampil sebagai teks "Rp 300.000"
    When saya mengubah Jumlah menjadi "6"
    Then Nilai Barang tampil sebagai teks "Rp 600.000"
    When saya mengosongkan Jumlah
    Then Nilai Barang tampil "Rp 100.000"

  # revisi 2026-12-02 (baru) — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @positive @REQ-052 @step2
  Scenario: OMS013-POS-037 — Step 2: barang tanpa nilai master memakai input manual wajib bernilai kumulatif (tidak dikali Jumlah)
    Given Kontainer 1 berisi barang tanpa nilai master dengan Jumlah "2" dan asuransi dicentang
    When saya mengisi Nilai Barang "500000" lalu klik "Selanjutnya"
    Then saya berada di Step 3
    When saya kembali ke Step 2 dan mengubah Jumlah menjadi "5"
    Then Nilai Barang manual tetap "500.000"

  # revisi 2026-12-02 (baru) — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @positive @REQ-053 @step2
  Scenario: OMS013-POS-038 — Step 2: toggle asuransi menghitung ulang nilai master dan mempertahankan nilai manual
    Given Kontainer 1 berisi barang bernilai master Jumlah "3" dan barang tanpa nilai master bernilai manual "500000"
    When saya menghapus centang lalu mencentang ulang "Tambahkan Asuransi"
    Then nilai barang bernilai master tampil "Rp 300.000"
    And nilai manual barang lain tetap "500.000"

  # revisi 2026-12-02 (baru) — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @positive @REQ-054 @step3 @step4
  Scenario: OMS013-POS-039 — Step 3 dan Detail Order: Total Nilai Barang rekap = jumlah seluruh baris barang
    Given Kontainer 1 berisi barang bernilai master Jumlah "3" dan barang manual "500000" dengan asuransi dicentang
    When saya klik "Selanjutnya" ke Step 3
    Then rekap menampilkan Total Nilai Barang "Rp. 800.000"
    When order disimpan final
    Then Detail Order menampilkan Total Nilai Barang yang sama

  # revisi 2026-12-02 (baru) — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @positive @REQ-055 @step3 @step4
  Scenario: OMS013-POS-040 — Tidak ada komponen Asuransi (0,2%) pada Harga di Step 3, Step 4, dan Detail Order
    Given order berisi kontainer diasuransikan
    Then ringkasan harga Step 3 tidak menampilkan baris "Asuransi (0,2%)"
    And ringkasan harga Step 4 tidak menampilkan baris "Asuransi (0,2%)"
    And Detail Order tidak menampilkan baris "Asuransi (0,2%)"

  # revisi 2026-12-02 (baru) — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @positive @REQ-056 @edit-order
  Scenario: OMS013-POS-041 — Edit Order: nilai master teks dihitung ulang saat Jumlah berubah dan nilai manual dipertahankan
    Given order Menunggu Penugasan dengan barang bernilai master Jumlah "3" dan barang manual "500000"
    When saya membuka Edit Order dan mengubah Jumlah barang bernilai master menjadi "6"
    Then Nilai Barang tampil teks "Rp 600.000"
    And Total Nilai Barang rekap menjadi "1.100.000"
    And nilai manual tetap "500.000"

  # revisi 2026-12-02 (baru) — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @positive @REQ-056 @draft
  Scenario: OMS013-POS-042 — Lanjutkan Pengisian: nilai master teks dihitung ulang saat Jumlah berubah dan nilai manual dipertahankan
    Given draft berisi barang bernilai master Jumlah "3" dan barang manual "500000" dengan asuransi
    When saya memilih "Lanjutkan Pengisian"
    Then nilai master tampil teks "Rp 300.000"
    When saya mengubah Jumlah menjadi "6"
    Then nilai master tampil "Rp 600.000"
    And nilai manual tetap "500.000"

  # ============================================================
  # NEGATIVE
  # ============================================================

  # revisi 2026-12-14 (SPEC-DRIFT) — Tombol Selanjutnya enabled sejak field kosong; validasi dijalankan saat diklik (bukan disabled).
  @negative @REQ-006 @step1 @validasi @revisi-2026-12-14
  Scenario: OMS013-NEG-001 — Step 1: field wajib kosong memblokir lanjut ke Step 2
    Given saya berada di Step 1 dengan jenis pengiriman "FCL" dan semua field wajib kosong
    When saya klik button "Selanjutnya"
    Then pesan error muncul pada field wajib ("Kontainer harus dipilih", "Jumlah Kontainer harus diisi", "PIC Pengirim harus diisi", "No. WhatsApp PIC harus diisi")
    And saya tetap berada di Step 1

  @negative @REQ-016 @REQ-022 @step2 @validasi
  Scenario: OMS013-NEG-002 — Step 2: Jumlah kosong menampilkan helper error dan border merah
    Given Kontainer 1 memuat barang dengan field Jumlah kosong
    When saya klik button "Selanjutnya"
    Then helper error "Jumlah harus diisi" tampil pada baris tersebut
    And border field Jumlah berubah menjadi warna error
    And saya tetap berada di Step 2

  # revisi 2026-12-02 — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @negative @REQ-017 @REQ-022 @REQ-052 @step2 @validasi
  Scenario: OMS013-NEG-003 — Step 2: Nilai Barang kosong untuk barang tanpa nilai master saat asuransi aktif menampilkan error
    Given checkbox "Tambahkan Asuransi" Kontainer 1 dicentang dan barang tanpa nilai master memiliki textbox Nilai Barang kosong
    When saya klik button "Selanjutnya"
    Then helper error "Nilai Barang harus diisi" tampil pada baris tersebut
    And saya tetap berada di Step 2

  @negative @REQ-027 @step3 @validasi
  Scenario: OMS013-NEG-004 — Step 3: Vendor, Tanggal Permintaan Muat, atau Harga kosong memblokir lanjut
    Given saya berada di Step 3 tanpa mengisi Vendor, Tanggal Permintaan Muat, dan Harga
    When saya klik button "Selanjutnya"
    Then indikasi error tampil pada field wajib yang kosong
    And saya tetap berada di Step 3

  @negative @REQ-041 @pembatalan @validasi
  Scenario: OMS013-NEG-005 — Pembatalan tanpa Alasan Pembatalan ditolak
    Given dialog pembatalan order terbuka
    When saya mengosongkan field "Alasan Pembatalan" dan mengonfirmasi pembatalan
    Then pembatalan tidak diproses
    And indikasi error tampil pada field "Alasan Pembatalan"

  @negative @REQ-036 @edit-order
  Scenario: OMS013-NEG-006 — Edit Order: Jenis Pengiriman dan Tipe Pengiriman tidak dapat diubah
    Given saya membuka halaman Edit Order pada order berstatus "Menunggu Penugasan"
    Then field Jenis Pengiriman ditampilkan read-only tanpa kontrol input
    And field Tipe Pengiriman ditampilkan read-only tanpa kontrol input

  # revisi 2026-12-14 (SPEC-DRIFT) — Edit aktif di Ditugaskan (MATRIKS PO 2026-11-26): Jumlah Kontainer dan Vendor terkunci; Pelabuhan, Jenis Kontainer, Metode Pengiriman masih bisa diubah.
  @negative @REQ-035 @REQ-042 @daftar-order @spec-conflict @revisi-2026-12-14
  Scenario: OMS013-NEG-007 — Order berstatus Ditugaskan menyediakan aksi Edit aktif dengan field terkunci sebagian
    Given terdapat order FCL berstatus "Ditugaskan"
    When saya membuka action menu order tersebut
    Then aksi "Edit" tampil dan aktif
    When saya membuka Edit Order
    Then "Jumlah Kontainer" dan Vendor dalam keadaan terkunci

  @negative @REQ-039 @daftar-order @pembatalan
  Scenario: OMS013-NEG-008 — Order berstatus Proses Pengiriman tidak dapat dibatalkan
    Given terdapat order berstatus "Proses Pengiriman"
    When saya membuka action menu order tersebut
    Then aksi "Batalkan Order" tidak tampil pada menu

  # revisi 2026-12-02 — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @negative @REQ-017 @REQ-018 @step2
  Scenario: OMS013-NEG-009 — Menghapus centang Tambahkan Asuransi menyembunyikan kolom Nilai Barang
    Given checkbox "Tambahkan Asuransi" Kontainer 1 dicentang dan kolom Nilai Barang tampil
    When saya menghapus centang checkbox "Tambahkan Asuransi" pada Kontainer 1
    Then kolom "Nilai Barang" tidak lagi tampil pada Kontainer 1
    And validasi Nilai Barang tidak diberlakukan saat klik "Selanjutnya"

  # revisi 2026-12-14 (SPEC-DRIFT) — Keputusan PO: Nomor DO menjadi identitas order; aksi "Lihat No. Perjalanan"/nomor TRC sudah tidak ada, diganti aksi "Lihat Nomor DO" dan pop up "Data Nomor DO" (per kontainer "<No. Kontainer>•<Jenis Kontainer>" + Nomor DO).
  @negative @REQ-047 @no-perjalanan @daftar-order @revisi-2026-12-14
  Scenario: OMS013-NEG-010 — Aksi Lihat Nomor DO tidak tampil sebelum status Ditugaskan
    Given terdapat order FCL berstatus "Menunggu Penugasan"
    When saya membuka action menu order tersebut
    Then aksi "Lihat Nomor DO" tidak tampil pada menu

  @negative @step2 @validasi @assumption-20
  Scenario: OMS013-NEG-011 — Step 2: kontainer tanpa barang tidak dapat lanjut
    Given Kontainer 2 belum memiliki barang dan menampilkan pesan "Belum ada barang. Klik 'Pilih Barang'"
    When saya klik button "Selanjutnya"
    Then saya tetap berada di Step 2
    And indikasi kontainer belum berisi barang tampil

  @negative @REQ-007 @REQ-038 @step1
  Scenario: OMS013-NEG-012 — Batal pengisian menampilkan konfirmasi dan tidak menyimpan order
    Given saya berada di Step 1 dengan sebagian field terisi tanpa pernah menyimpan draf
    When saya klik button "Batal"
    Then pop up konfirmasi pembatalan pengisian tampil
    When saya mengonfirmasi batal
    Then saya kembali ke Daftar Order
    And tidak ada order baru yang tersimpan

  @negative @REQ-010 @step2 @modal-pilih-barang
  Scenario: OMS013-NEG-013 — Modal Pilih Barang: pencarian tanpa hasil menampilkan keadaan kosong
    Given saya membuka modal "Pilih Barang"
    When saya mencari barang dengan kata kunci "zzz-tidak-ada"
    Then daftar barang kosong dan pesan tidak ada hasil tampil
    And counter barang terpilih tetap "0"

  @negative @REQ-040 @pembatalan @role @assumption-21
  Scenario: OMS013-NEG-014 — Pembatalan hanya tersedia bagi admin shipper, bukan vendor
    Given saya login pada aplikasi vendor untuk order yang sama
    Then aksi "Batalkan Order" tidak tersedia bagi akun vendor

  # revisi 2026-12-14 (SPEC-DRIFT) — MATRIKS PO 2026-11-26: Terkirim (alias Selesai) Edit aktif, Batalkan Order disabled; hanya Dibatalkan yang Edit dan Batalkan-nya disabled.
  @negative @REQ-034 @REQ-035 @daftar-order @revisi-2026-12-14
  Scenario Outline: OMS013-NEG-015 — Order berstatus akhir: Terkirim memiliki Edit aktif dan Batalkan nonaktif; Dibatalkan menonaktifkan Edit dan Batalkan
    Given terdapat order berstatus "<status>"
    When saya membuka action menu order tersebut
    Then aksi "Edit" <edit>
    And aksi "Batalkan Order" tampil dalam keadaan disabled

    Examples:
      | status     | edit              |
      | Terkirim   | aktif             |
      | Dibatalkan | disabled          |

  # revisi 2026-12-02 (baru) — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @negative @REQ-056 @edit-order
  Scenario: OMS013-NEG-016 — Edit Order tidak menampilkan checkbox Tambahkan Asuransi
    Given order Menunggu Penugasan dengan barang berasuransi
    When saya membuka Edit Order
    Then checkbox "Tambahkan Asuransi" tidak tampil

  # revisi 2026-12-02 (baru) — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @negative @REQ-057 @step2 @validasi
  Scenario: OMS013-NEG-017 — Nilai Barang manual berisi huruf dikosongkan sehingga validasi wajib menahan navigasi
    Given kontainer berisi barang tanpa nilai master dengan asuransi dicentang
    When saya mengetik "abc" pada Nilai Barang
    Then field Nilai Barang kosong
    When saya klik "Selanjutnya"
    Then helper error "Nilai Barang harus diisi" tampil

  # ============================================================
  # EDGE
  # ============================================================

  @edge @REQ-021 @step2 @alert-kapasitas
  Scenario: OMS013-EDG-001 — Alert kubikasi melebihi kapasitas bersifat informasional dan tidak memblokir
    Given total kubikasi barang Kontainer 1 melebihi kapasitas kontainer
    Then alert "Kubikasi melebihi kapasitas armada" tampil pada Kontainer 1
    When saya klik button "Selanjutnya"
    Then stepper menampilkan langkah aktif "Vendor dan Harga"

  @edge @REQ-021 @step2 @alert-kapasitas
  Scenario: OMS013-EDG-002 — Alert berat melebihi kapasitas bersifat informasional dan tidak memblokir
    Given total berat barang Kontainer 1 melebihi kapasitas kontainer
    Then alert "Berat melebihi kapasitas armada" tampil pada Kontainer 1
    When saya klik button "Selanjutnya"
    Then stepper menampilkan langkah aktif "Vendor dan Harga"

  @edge @REQ-021 @step2 @alert-kapasitas
  Scenario: OMS013-EDG-003 — Alert kubikasi dan berat melebihi kapasitas tampil sekaligus
    Given total kubikasi dan total berat barang Kontainer 1 melebihi kapasitas kontainer
    Then alert "Kubikasi dan Berat melebihi kapasitas armada" tampil pada Kontainer 1
    And user tetap dapat melanjutkan ke step berikutnya

  # bug-candidate REG-11 (regresi 2026-12-14) — Nomor DO duplikat dalam satu kontainer tidak dibuang (3 chip, DO-1 dua kali); koma ganda/chip kosong sudah benar. Catatan: Nomor DO sama di kontainer/unit BERBEDA diperbolehkan (keputusan PO).
  @edge @REQ-019 @step2 @bug-candidate-REG-11
  Scenario: OMS013-EDG-004 — Nomor DO dengan koma berlebih dan duplikat dinormalisasi menjadi chip
    Given saya berada di Step 2 pada Kontainer 1
    When saya mengisi Nomor DO "DO-1,,DO-2, DO-1 ,"
    Then chip yang terbentuk hanya "DO-1" dan "DO-2" tanpa chip kosong maupun duplikat

  @edge @REQ-020 @step2
  Scenario: OMS013-EDG-005 — Menghapus seluruh barang mengembalikan keadaan kosong kontainer
    Given Kontainer 1 memuat 2 baris barang
    When saya menghapus seluruh baris barang pada Kontainer 1
    Then pesan "Belum ada barang. Klik 'Pilih Barang'" tampil pada Kontainer 1
    And total kubikasi dan total berat Kontainer 1 menjadi "0"

  # revisi 2026-12-02 — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @edge @REQ-017 @REQ-052 @step2 @validasi
  Scenario: OMS013-EDG-006 — Nilai Barang manual bernilai 0 untuk barang tanpa nilai master ditolak
    Given checkbox "Tambahkan Asuransi" Kontainer 1 dicentang dan kontainer berisi barang tanpa nilai master
    When saya mengisi Nilai Barang "0" lalu klik button "Selanjutnya"
    Then helper error "Nilai Barang harus diisi" tampil
    And saya tetap berada di Step 2

  # revisi 2026-12-14 (SPEC-DRIFT) — Keputusan PO: Nomor DO menjadi identitas order; aksi "Lihat No. Perjalanan"/nomor TRC sudah tidak ada, diganti aksi "Lihat Nomor DO" dan pop up "Data Nomor DO" (per kontainer "<No. Kontainer>•<Jenis Kontainer>" + Nomor DO). Pop up memuat satu baris per kontainer (2/2/2/1 baris pada order 2 kontainer uji); order 3 kontainer belum tersedia di staging.
  @edge @REQ-045 @no-perjalanan @visualisasi @revisi-2026-12-14
  Scenario: OMS013-EDG-007 — Jumlah baris Nomor DO mengikuti jumlah kontainer order
    Given terdapat order FCL berstatus "Ditugaskan" dengan N kontainer
    When saya membuka pop up "Data Nomor DO"
    Then pop up menampilkan tepat N baris kontainer

  # revisi 2026-12-14 (SPEC-DRIFT) — Label sub-section kombinasi "Pick Up i – Drop Off j" -> "Alamat Muat i x Alamat Bongkar j" (live: "Muat i x Bongkar j").
  @edge @multipoint @step2 @revisi-2026-12-14
  Scenario: OMS013-EDG-008 — Multipoint: setiap kombinasi Pick Up × Drop Off memiliki tabel barang terpisah
    Given order Multipoint memiliki 2 titik muat dan 2 titik bongkar
    When saya berada di Step 2
    Then setiap kontainer menampilkan 4 sub-section kombinasi: "Muat 1 x Bongkar 1", "Muat 1 x Bongkar 2", "Muat 2 x Bongkar 1", dan "Muat 2 x Bongkar 2"
    And setiap sub-section memiliki Nomor DO, tabel barang, button "Pilih Barang", dan total masing-masing

  # revisi 2026-12-02 — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @edge @REQ-026 @REQ-029 @REQ-055 @step3 @step4
  Scenario: OMS013-EDG-009 — Asuransi parsial: rekap kontainer terasuransi menampilkan nominal dan tidak ada komponen Asuransi
    Given Kontainer 1 tanpa asuransi dan Kontainer 2 diasuransikan
    When saya berada di Step 3
    Then tabel ringkasan menampilkan "Tanpa Asuransi" untuk Kontainer 1 dan nominal Total Nilai Barang untuk Kontainer 2
    And ringkasan harga tidak menampilkan baris "Asuransi (0,2%)"
    When saya lanjut ke Step 4
    Then hanya Kontainer 2 yang berlabel "Diasuransikan"

  @edge @visualisasi @auto-stuffing @assumption-19
  Scenario: OMS013-EDG-010 — Visualisasi muatan menandai koli yang melebihi kapasitas dengan outline merah
    Given muatan Kontainer 1 melebihi kapasitas unit
    When saya membuka panel visualisasi muatan
    Then canvas menampilkan indikator "koli melebihi kapasitas (outline merah)"
    And koli berlebih digambarkan dengan outline merah pada canvas 3D

  @edge @REQ-025 @detail-order
  Scenario: OMS013-EDG-011 — Waktu Perjalanan hanya tampil pada Detail Order berstatus Ditugaskan
    Given terdapat order berstatus "Menunggu Penugasan" dan order lain berstatus "Ditugaskan"
    When saya membuka Detail Order pada order "Menunggu Penugasan"
    Then baris "Waktu Perjalanan" tidak tampil
    When saya membuka Detail Order pada order "Ditugaskan"
    Then baris "Waktu Perjalanan" tampil dengan nilai durasi

  # bug-candidate REG-06 (regresi 2026-12-14) — Bagian Terapkan ke Order terkena FND-OMS012-R1 (tidak dijalankan pada run 2026-12-13); kapasitas drawer dinilai terpisah.
  @edge @visualisasi @auto-stuffing @bug-candidate-REG-06
  Scenario: OMS013-EDG-012 — Hitung Ulang Kontainer: mengubah jenis kontainer memperbarui kapasitas maksimal
    Given panel "Hitung Ulang Kontainer" terbuka
    When saya mengganti Jenis Kontainer melalui button "Pilih Jenis Kontainer"
    Then informasi "Berat Maksimal 1 Kontainer" dan "Kubikasi Maksimal 1 Kontainer" diperbarui
    And persentase keterpakaian dihitung ulang terhadap kapasitas baru

  # revisi 2026-12-14 (SPEC-DRIFT) — Label "Pick Up n/Drop Off n" -> "Muat n/Bongkar n"; tautan "Tambah Baris Input" -> tombol "Tambah Lokasi Muat/Bongkar"; tombol hapus blok = ikon tanpa aria-label.
  @edge @REQ-005 @multipickup @multipoint @step1 @revisi-2026-12-14
  Scenario: OMS013-EDG-013 — Tambah dan hapus baris lokasi Muat/Bongkar
    Given order Multipoint dengan 2 muat dan 2 bongkar
    When saya klik button "Tambah Lokasi Muat"
    Then blok "Muat 3" tampil
    When saya klik ikon hapus pada blok "Muat 3"
    Then blok "Muat 3" hilang
    And "Data Penerima" dapat ditambah/dihapus dengan cara sama (button "Tambah Lokasi Bongkar")

  @edge @REQ-032 @status-lifecycle
  Scenario: OMS013-EDG-014 — Siklus status penuh dari draft hingga Selesai
    Given order FCL disubmit hingga berstatus "Menunggu Penugasan"
    When vendor melakukan penugasan
    Then status order menjadi "Ditugaskan"
    When seluruh armada berstatus penugasan "Dalam Perjalanan"
    Then status order menjadi "Proses Pengiriman"
    When seluruh armada selesai bongkar
    Then status order menjadi "Selesai"

  @edge @REQ-012 @step2 @modal-pilih-barang @assumption-15
  Scenario: OMS013-EDG-015 — Barang berlabel Sudah Ditambahkan tidak dapat ditambahkan ganda ke kontainer yang sama
    Given Kontainer 1 sudah memuat barang "SKU-PPR-001"
    When saya membuka modal "Pilih Barang" pada Kontainer 1
    Then barang "SKU-PPR-001" berlabel "Sudah Ditambahkan" dan tidak dapat dicentang ulang
    And menutup lalu menyimpan modal tidak menghasilkan baris duplikat "SKU-PPR-001"

  # revisi 2026-12-02 — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @edge @REQ-033 @REQ-056 @draft
  Scenario: OMS013-EDG-016 — Draft menyimpan seluruh isian dan Lanjutkan Pengisian menghitung ulang Nilai Barang master
    Given saya mengisi Step 1 dan Step 2 (barang bernilai master Jumlah 3, asuransi dicentang) lalu klik "Simpan ke Draf" pada Step 2
    When saya logout lalu login kembali dan memilih "Lanjutkan Pengisian" pada order tersebut
    Then wizard terbuka pada Step 2 dengan barang, jumlah, asuransi, dan Nomor DO tetap tersimpan
    And nilai barang bernilai master tampil sebagai teks "Rp 300.000"

  # revisi 2026-12-02 (baru) — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @edge @REQ-051 @step2 @observasi
  Scenario: OMS013-EDG-017 — Jumlah kosong menampilkan nilai master per koli dan kolom Rp barang tanpa nilai master kosong
    Given asuransi dicentang dan Jumlah barang dikosongkan
    Then nilai barang bernilai master tampil "Rp 100.000" (nilai per koli)
    And textbox Nilai Barang barang tanpa nilai master kosong

  # revisi 2026-12-02 (baru) — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @edge @REQ-057 @step2
  Scenario: OMS013-EDG-018 — Sanitasi input Nilai Barang: minus dan titik dibuang
    Given kontainer berisi barang tanpa nilai master dengan asuransi dicentang
    When saya mengetik "-500" pada Nilai Barang
    Then field menampilkan "500"
    When saya mengetik "12.5"
    Then field menampilkan "125"

  # ============================================================
  # STRESS
  # ============================================================

  @stress @REQ-016 @step2
  Scenario: OMS013-STR-001 — Step 2 memuat 50 baris barang per kontainer
    Given Master Barang memiliki minimal 50 barang aktif
    When saya menambahkan 50 barang ke Kontainer 1 dan mengisi Jumlah setiap baris
    Then seluruh 50 baris tampil tanpa kegagalan render
    And total kubikasi dan total berat terhitung benar sesuai penjumlahan seluruh baris

  @stress @REQ-019 @step2
  Scenario: OMS013-STR-002 — Nomor DO dengan 20 nomor sekaligus
    Given saya berada di Step 2 pada Kontainer 1
    When saya mengisi Nomor DO berisi 20 nomor dipisah koma
    Then 20 chip tampil pada field Nomor DO
    And setiap chip tetap dapat dihapus satu per satu

  @stress @REQ-045 @no-perjalanan @step2
  Scenario: OMS013-STR-003 — Order dengan 10 kontainer
    When saya membuat Order FCL dengan Jumlah Kontainer "10" dan melengkapinya hingga submit
    Then Step 2 menampilkan 10 card kontainer
    And setelah order ditugaskan, pop up "Data No. Perjalanan" menampilkan 10 baris

  @stress @multipoint @step1 @step2
  Scenario: OMS013-STR-004 — Multipoint dengan 5 pick up dan 5 drop off
    When saya membuat Order FCL Multipoint dengan 5 titik pick up dan 5 titik drop off
    Then Step 1 menampilkan 5 blok Pick Up dan 5 blok Drop Off
    And Step 2 menampilkan 25 sub-section kombinasi per kontainer tanpa kegagalan render

  @stress @daftar-order @pagination
  Scenario: OMS013-STR-005 — Navigasi pagination Daftar Order dengan banyak data
    Given Daftar Order memiliki lebih dari 200 order
    When saya mengubah Tampilkan menjadi nilai terbesar dan menavigasi ke halaman terakhir via "»"
    Then tabel tetap responsif dan menampilkan data halaman terakhir dengan benar
    And navigasi "«" kembali ke halaman pertama

  # revisi 2026-12-02 — aturan Nilai Barang baru (master x Jumlah; tanpa komponen Asuransi); diverifikasi FTL 2026-12-02, FCL berdasar pengamatan 2026-11-20/23
  @stress @REQ-026 @REQ-054 @step3
  Scenario: OMS013-STR-006 — Nilai Barang manual bernominal sangat besar
    Given seluruh baris Kontainer 1 diasuransikan dengan Nilai Barang manual "999.999.999.999"
    When saya berada di Step 3 dengan komponen harga aktif
    Then Total Nilai Barang terhitung tanpa overflow
    And format pemisah ribuan tampil konsisten di seluruh ringkasan
    And ringkasan harga tidak menampilkan baris "Asuransi (0,2%)"

  @stress @REQ-021 @step2 @visualisasi
  Scenario: OMS013-STR-007 — Muatan 500% dari kapasitas tetap non-blocking
    Given total kubikasi dan berat Kontainer 1 mencapai 5 kali kapasitas maksimal
    Then alert "Kubikasi dan Berat melebihi kapasitas armada" tampil
    And panel visualisasi menampilkan jumlah koli berlebih dengan outline merah tanpa crash
    And saya tetap dapat melanjutkan hingga Step 4 dan submit

  # bug-candidate REG-01 (regresi 2026-12-14) — Simpan final klik ganda dengan jeda >=100 ms membuat order ganda (FTL/FCL/LTL); skenario stress ini belum dijalankan ulang.
  @stress @REQ-031 @step4 @bug-candidate-REG-01
  Scenario: OMS013-STR-008 — Klik Simpan berulang kali pada Review tidak membuat order ganda
    Given saya berada di Step 4 "Review" dengan seluruh data valid
    When saya klik button "Simpan" 5 kali secara cepat
    Then hanya 1 order berstatus "Menunggu Penugasan" yang terbentuk
    And kuota order hanya berkurang 1

  @stress @visualisasi @auto-stuffing
  Scenario: OMS013-STR-009 — Interaksi canvas visualisasi dengan ribuan koli
    Given Kontainer 1 memuat lebih dari 1.300 koli sesuai baseline desain
    When saya membuka panel visualisasi dan melakukan drag putar 360°, scroll zoom, dan klik 2× reset
    Then canvas merespons setiap interaksi tanpa macet
    And overlay informasi alokasi ("N koli • N kg dialokasikan ke unit ini") tetap akurat
