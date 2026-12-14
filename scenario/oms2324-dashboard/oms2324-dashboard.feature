Feature: Dashboard OMS2324
  Dashboard Monitoring, Operasional, dan Distribusi & Muatan menampilkan status armada berjalan, jangkauan distribusi, profil barang, dan utilitas armada.

  @positive @priority-high @REQ-001 @screen-monitoring
  Scenario: OMS2324-DASHBOARD-POS-001 - Admin melihat score card Monitoring
    Given user berada di halaman "Monitoring"
    When sistem memuat data order berjalan yang sudah ditugaskan
    Then sistem menampilkan "Total Armada"
    And sistem menampilkan "Melewati SLA"
    And sistem menampilkan nilai "8" pada "Total Armada"
    And sistem menampilkan nilai "4" pada "Melewati SLA"

  @negative @priority-high @REQ-001 @screen-monitoring
  Scenario: OMS2324-DASHBOARD-NEG-001 - Order belum ditugaskan tidak dihitung pada score card Monitoring
    Given user berada di halaman "Monitoring"
    When sistem memuat data order dengan status belum ditugaskan
    Then sistem tidak menghitung order tersebut pada "Total Armada"
    And sistem tidak menghitung order tersebut pada "Melewati SLA"

  @positive @priority-high @REQ-002 @screen-monitoring
  Scenario: OMS2324-DASHBOARD-POS-002 - Admin melihat daftar armada berjalan per nopol
    Given user berada di halaman "Monitoring"
    When sistem menampilkan section "Daftar Armada Berjalan"
    Then sistem menampilkan card armada dengan nopol "L 1234 KP"
    And sistem menampilkan "ID Order: TRC46135584"
    And sistem menampilkan "Multipickup -> Multidrop"
    And sistem menampilkan "PT Andalan Trans Nusantara"
    And sistem menampilkan "Selesai bongkar"
    And sistem menampilkan "Detail"

  @negative @priority-high @REQ-002 @screen-monitoring
  Scenario: OMS2324-DASHBOARD-NEG-002 - Daftar armada berjalan tidak menampilkan order dibatalkan atau belum ditugaskan
    Given user berada di halaman "Monitoring"
    When sistem memuat data order dibatalkan dan order belum ditugaskan
    Then sistem tidak menampilkan card untuk order dibatalkan
    And sistem tidak menampilkan card untuk order belum ditugaskan

  @positive @priority-high @REQ-003 @screen-monitoring
  Scenario: OMS2324-DASHBOARD-POS-003 - Admin memfilter armada dengan status Melewati SLA
    Given user berada di halaman "Monitoring"
    When user mengklik tombol "Melewati SLA"
    Then sistem menampilkan card armada yang memiliki badge "Melewati SLA"
    And sistem menyembunyikan card yang tidak melewati SLA

  # 2026-12-14 bug-candidate FND-OMS2324-03: ekspektasi REQ-003 (H-1) dipertahankan.
  @negative @priority-high @REQ-003 @screen-monitoring @bug-candidate @FND-OMS2324-03
  Scenario: OMS2324-DASHBOARD-NEG-003 - Filter Belum Ada Pencatatan menolak order yang belum H-1 tanggal pemuatan
    Given user berada di halaman "Monitoring"
    When user mengklik tombol "Belum Ada Pencatatan"
    Then sistem tidak menampilkan order yang tanggal pemuatannya belum H-1
    And sistem hanya menampilkan order ditugaskan yang belum "Selesai Muat" dan sudah H-1

  @positive @priority-medium @REQ-004 @screen-monitoring
  Scenario: OMS2324-DASHBOARD-POS-004 - Admin mencari daftar armada berdasarkan nopol
    Given user berada di halaman "Monitoring"
    When user mengisi field "Cari nopol, sopir, atau ID order" dengan "L 8888 RO"
    And user mengklik tombol "Cari"
    Then sistem menampilkan card armada dengan nopol "L 8888 RO"
    And sistem menyembunyikan card armada yang tidak cocok dengan pencarian

  @negative @priority-medium @REQ-004 @screen-monitoring
  Scenario: OMS2324-DASHBOARD-NEG-004 - Pencarian yang tidak ditemukan menampilkan empty state
    Given user berada di halaman "Monitoring"
    When user mengisi field "Cari nopol, sopir, atau ID order" dengan "ZZZ9999"
    And user mengklik tombol "Cari"
    Then sistem menampilkan "Tidak ada armada yang cocok dengan filter."
    And sistem tidak menampilkan card armada berjalan

  @positive @priority-high @REQ-005 @screen-monitoring
  Scenario: OMS2324-DASHBOARD-POS-005 - Admin membuka detail penugasan dari card armada
    Given user berada di halaman "Monitoring"
    When user mengklik tombol "Detail" pada card "TRC46135584"
    Then user diarahkan ke halaman "Detail Penugasan Tracking"
    And sistem menampilkan "TRC46135584"
    And sistem menampilkan "L 1234 KP"

  @negative @priority-high @REQ-005 @screen-monitoring
  Scenario: OMS2324-DASHBOARD-NEG-005 - User tanpa akses tidak dapat membuka detail penugasan
    Given user berada di halaman "Monitoring" sebagai "User tanpa akses detail penugasan"
    When user mengklik tombol "Detail" pada card "TRC46135584"
    Then sistem menampilkan "Anda tidak memiliki akses"
    And user tetap berada di halaman "Monitoring"

  @positive @priority-high @REQ-006 @screen-distribusi-muatan
  Scenario: OMS2324-DASHBOARD-POS-006 - Shipper melihat Dashboard Distribusi & Muatan dengan default Mingguan
    Given user berada di halaman "Distribusi & Muatan"
    When sistem memuat dashboard distribusi
    Then sistem menampilkan "Periode Permintaan Muat"
    And sistem menampilkan chip periode "Harian", "Mingguan", "Bulanan", "Pilih Tanggal" secara berurutan
    And sistem tidak menampilkan chip "Tahunan"
    And sistem memilih tombol "Mingguan"
    And sistem menampilkan "Data periode" dari tanggal 1 sampai akhir bulan berjalan
    And sistem menampilkan "Jangkauan Distribusi"
    And sistem menampilkan "Utilitas Armada"
    And sistem menampilkan tombol "Export"

  @negative @priority-high @REQ-006 @screen-distribusi-muatan
  Scenario: OMS2324-DASHBOARD-NEG-006 - Custom tanggal yang dipilih terbalik dinormalisasi menjadi rentang valid
    Given user berada di halaman "Distribusi & Muatan"
    When user mengklik tombol "Pilih Tanggal"
    And user mengklik tanggal "18" lalu tanggal "10" pada kalender bulan berjalan
    Then tombol periode menampilkan rentang "10/MM/YYYY - 18/MM/YYYY"
    And sistem menampilkan "Data periode" "10 – 18" bulan berjalan
    And sistem tidak pernah mengirim rentang dengan tanggal akhir sebelum tanggal awal

  @positive @priority-high @REQ-007 @screen-distribusi-muatan
  Scenario: OMS2324-DASHBOARD-POS-007 - Shipper melihat Jangkauan Distribusi dan peta choropleth
    Given user berada di halaman "Distribusi & Muatan"
    When sistem memuat section "Jangkauan Distribusi"
    Then sistem menampilkan "Kota Terjangkau"
    And sistem menampilkan "Jumlah Pengirim Aktif"
    And sistem menampilkan "Jumlah Penerima Aktif"
    And sistem menampilkan peta "Jangkauan Distribusi"
    And sistem menampilkan legend "Jumlah Order"
    And sistem menampilkan filter "Kota Tujuan (Penerima)"

  @negative @priority-medium @REQ-007 @screen-distribusi-muatan
  Scenario: OMS2324-DASHBOARD-NEG-007 - Peta tidak menghitung order batal pada jangkauan distribusi
    Given user berada di halaman "Distribusi & Muatan"
    When sistem memuat data berisi order batal pada provinsi "Jawa Barat"
    Then sistem tidak menambahkan order batal ke label provinsi "Jawa Barat"
    And sistem tidak menaikkan gradasi warna peta karena order batal tersebut

  @positive @priority-high @REQ-008 @screen-distribusi-muatan
  Scenario: OMS2324-DASHBOARD-POS-008 - Shipper melihat Utilitas Armada lengkap
    Given user berada di halaman "Distribusi & Muatan"
    When sistem memuat section "Utilitas Armada"
    Then sistem menampilkan "Rata-rata Barang per Pengiriman"
    And sistem menampilkan "Pengiriman < 50% Kapasitas"
    And sistem menampilkan "Kelebihan Muatan"
    And sistem menampilkan chart "Profil Barang Terkirim"
    And sistem menampilkan "Tingkat Keterisian Armada"

  @negative @priority-high @REQ-008 @screen-distribusi-muatan
  Scenario: OMS2324-DASHBOARD-NEG-008 - Kelebihan kapasitas ditandai sebagai kesalahan data
    Given user berada di halaman "Distribusi & Muatan"
    When sistem menghitung keterisian ruang lebih dari "100%"
    Then sistem menampilkan bar pembatas berwarna "merah"
    And sistem menampilkan keterangan "Melebihi kapasitas"
    And sistem tidak menandai kondisi tersebut sebagai overload operasional armada

  @edge @priority-medium @REQ-003 @screen-monitoring
  Scenario: OMS2324-DASHBOARD-EDG-001 - Filter Semua Tahapan tetap menampilkan seluruh status aktif ketika jumlah tiap chip berbeda
    Given user berada di halaman "Monitoring"
    When user mengklik tombol "Semua Tahapan"
    Then sistem menampilkan card status "Selesai Muat"
    And sistem menampilkan card status "Selesai Bongkar"
    And sistem menampilkan card status "Belum Ada Pencatatan"
    And sistem menampilkan card dengan badge "Melewati SLA"

  @edge @priority-medium @REQ-006 @screen-distribusi-muatan
  Scenario: OMS2324-DASHBOARD-EDG-002 - Harian memakai pekan ISO berjalan Senin sampai Minggu
    Given user berada di halaman "Distribusi & Muatan"
    When user mengklik tombol "Harian"
    Then sistem memfilter data dari hari "Senin" sampai "Minggu" pada pekan ISO berjalan
    And sistem menghitung dashboard berdasarkan "Tanggal Permintaan Muat"

  @edge @priority-medium @REQ-007 @screen-distribusi-muatan
  Scenario: OMS2324-DASHBOARD-EDG-003 - Zoom peta menampilkan detail kota dan opsi Kota Asal
    Given user berada di halaman "Distribusi & Muatan"
    When user mengklik tombol "Perbesar" pada peta
    And user memilih opsi "Kota Asal (Pengirim)"
    Then sistem menampilkan label kota atau kabupaten pada peta
    And sistem memperbarui gradasi warna berdasarkan lokasi pengirim

  @edge @priority-medium @REQ-008 @screen-distribusi-muatan
  Scenario: OMS2324-DASHBOARD-EDG-004 - Selisih keterisian ruang dan berat kurang dari 5 poin membuat kedua bar non-pembatas
    Given user berada di halaman "Distribusi & Muatan"
    When sistem menghitung keterisian ruang "82%" dan keterisian berat "79%"
    Then sistem memperlakukan kedua bar sebagai non-pembatas
    And sistem mengosongkan keterangan pembatas pada kedua bar

  @stress @priority-medium @REQ-004 @screen-monitoring
  Scenario: OMS2324-DASHBOARD-STR-001 - Refresh berulang tidak menduplikasi card armada
    Given user berada di halaman "Monitoring"
    When user mengklik tombol "Muat ulang" sebanyak "10" kali
    Then sistem tetap menampilkan jumlah card sesuai data terakhir
    And sistem memperbarui "Pembaruan terakhir"
    And sistem tidak menampilkan card duplikat untuk ID order yang sama

  @stress @priority-medium @REQ-006 @screen-distribusi-muatan
  Scenario: OMS2324-DASHBOARD-STR-002 - Export PDF tetap berhasil untuk dashboard dengan data besar
    Given user berada di halaman "Distribusi & Muatan"
    When sistem memuat dashboard dengan "10000" order valid
    And user mengklik tombol "Export"
    Then sistem menghasilkan file PDF dashboard
    And isi PDF mengikuti periode yang sedang terpilih
    And sistem tetap menampilkan data dashboard setelah export selesai

  @stress @priority-medium @REQ-007 @screen-distribusi-muatan
  Scenario: OMS2324-DASHBOARD-STR-003 - Peta tetap responsif saat zoom dan pan pada banyak label kota
    Given user berada di halaman "Distribusi & Muatan"
    When user mengklik tombol "Perbesar" sebanyak "5" kali
    And user menggeser peta ke area "Jawa Timur"
    Then sistem menampilkan label kota tanpa saling tumpang tindih kritis
    And sistem tetap dapat membuka dropdown "Kota Asal (Pengirim)"

  @stress @priority-low @REQ-008 @screen-distribusi-muatan
  Scenario: OMS2324-DASHBOARD-STR-004 - Profil Barang Terkirim menggabungkan banyak jenis barang menjadi Lainnya
    Given user berada di halaman "Distribusi & Muatan"
    When sistem memuat "50" jenis barang terkirim pada periode terpilih
    Then sistem menampilkan maksimal "10" batang pada chart "Profil Barang Terkirim"
    And sistem menggabungkan sisa jenis barang menjadi "Lainnya"

  # --- Improvement filter Periode Permintaan Muat (2026-11-20) ---

  @positive @priority-high @REQ-009 @screen-operasional
  Scenario: OMS2324-DASHBOARD-POS-009 - Admin melihat Dashboard Operasional dengan filter periode baru dan default Mingguan
    Given user berada di halaman "Operasional"
    Then sistem menampilkan chip periode "Harian", "Mingguan", "Bulanan", "Pilih Tanggal" secara berurutan
    And sistem tidak menampilkan chip "Tahunan"
    And sistem memilih tombol "Mingguan"
    And grafik "Tren Volume Order" menampilkan sumbu "Minggu 1" sampai "Minggu N" untuk bulan berjalan

  @positive @priority-high @REQ-009 @screen-operasional
  Scenario: OMS2324-DASHBOARD-POS-010 - Filter Harian Operasional menampilkan hari Senin–Minggu dalam pekan berjalan
    Given user berada di halaman "Operasional"
    When user mengklik tombol "Harian"
    Then grafik "Tren Volume Order" menampilkan sumbu "Senin" sampai "Minggu"
    And rentang data adalah pekan ISO berjalan dan pembanding adalah pekan sebelumnya
    And nilai "Total Order" sama dengan jumlah ketujuh titik grafik

  @positive @priority-high @REQ-009 @screen-operasional
  Scenario: OMS2324-DASHBOARD-POS-011 - Filter Mingguan dan Bulanan Operasional menampilkan pekan dalam bulan dan bulan dalam tahun
    Given user berada di halaman "Operasional"
    When user mengklik tombol "Mingguan"
    Then grafik "Tren Volume Order" menampilkan pekan dalam bulan berjalan dengan pembanding bulan lalu
    When user mengklik tombol "Bulanan"
    Then grafik "Tren Volume Order" menampilkan sumbu "Jan" sampai "Des" tahun berjalan dengan pembanding tahun lalu

  @positive @priority-high @REQ-006 @screen-distribusi-muatan
  Scenario: OMS2324-DASHBOARD-POS-012 - Chip periode Distribusi & Muatan mengubah rentang data sesuai aturan baru
    Given user berada di halaman "Distribusi & Muatan"
    When user mengklik tombol "Harian"
    Then sistem menampilkan "Data periode" Senin sampai Minggu pekan berjalan
    When user mengklik tombol "Mingguan"
    Then sistem menampilkan "Data periode" tanggal 1 sampai akhir bulan berjalan
    When user mengklik tombol "Bulanan"
    Then sistem menampilkan "Data periode" 01 Jan sampai 31 Des tahun berjalan

  @positive @priority-medium @REQ-006 @screen-distribusi-muatan
  Scenario: OMS2324-DASHBOARD-POS-013 - Desain filter waktu Distribusi & Muatan sama dengan Dashboard Operasional
    Given user membuka halaman "Operasional" dan "Distribusi & Muatan"
    Then label, urutan chip, style aktif dan non-aktif, serta kalender "Pilih Tanggal" identik di kedua halaman
    And dropdown "Tipe Order" hanya ada di halaman "Operasional"

  @positive @priority-medium @REQ-009 @screen-operasional
  Scenario: OMS2324-DASHBOARD-POS-014 - Export PDF mengikuti periode yang terpilih
    Given user berada di halaman "Operasional"
    When user mengklik tombol "Harian" lalu tombol "Export"
    Then sistem mengunduh PDF berisi data pekan berjalan
    When user mengklik tombol "Bulanan" lalu tombol "Export"
    Then sistem mengunduh PDF berisi data Jan sampai Des tahun berjalan

  @positive @priority-high @REQ-010 @screen-operasional
  Scenario: OMS2324-DASHBOARD-POS-015 - Pilih Tanggal custom menampilkan data sesuai rentang di kedua dashboard
    Given user berada di halaman "Operasional"
    When user memilih rentang tanggal "3" sampai "25" bulan berjalan pada "Pilih Tanggal"
    Then grafik "Tren Volume Order" menampilkan data per pekan untuk rentang tersebut
    And pembanding adalah rentang dengan panjang sama tepat sebelum tanggal awal
    When user memilih rentang yang sama di halaman "Distribusi & Muatan"
    Then sistem menampilkan "Data periode" "03 – 25" bulan berjalan

  @negative @priority-high @REQ-009 @screen-operasional
  Scenario: OMS2324-DASHBOARD-NEG-009 - Chip Tahunan dan perhitungan Harian lama tidak tersedia lagi
    Given user berada di halaman "Operasional"
    Then sistem tidak menampilkan chip "Tahunan"
    When user mengklik tombol "Harian"
    Then grafik tidak hanya menampilkan hari berjalan
    And halaman "Distribusi & Muatan" juga tidak menampilkan chip "Tahunan"

  @negative @priority-medium @REQ-009 @screen-operasional
  Scenario: OMS2324-DASHBOARD-NEG-010 - Order Dibatalkan tidak dihitung pada Total Order Operasional di setiap chip
    Given terdapat order "Dibatalkan" dengan Tanggal Permintaan Muat di periode uji
    When user memilih tombol "Harian", "Mingguan", dan "Bulanan" bergantian
    Then order "Dibatalkan" tidak dihitung pada "Total Order" dan "Tren Volume Order"

  @negative @priority-medium @REQ-010 @screen-operasional
  Scenario: OMS2324-DASHBOARD-NEG-011 - Pilih Tanggal terbalik di Operasional dinormalisasi menjadi rentang valid
    Given user berada di halaman "Operasional"
    When user mengklik tanggal "18" lalu tanggal "10" pada kalender "Pilih Tanggal"
    Then tombol periode menampilkan rentang "10/MM/YYYY - 18/MM/YYYY"

  @edge @priority-medium @REQ-010 @screen-operasional
  Scenario: OMS2324-DASHBOARD-EDG-005 - Ambang granularitas custom: 8 hari per hari, 9 hari per pekan
    Given user berada di halaman "Operasional"
    When user memilih rentang custom "8" hari
    Then grafik "Tren Volume Order" menampilkan "8" titik harian
    When user memilih rentang custom "9" hari
    Then grafik "Tren Volume Order" menampilkan titik per pekan

  @edge @priority-medium @REQ-010 @screen-operasional
  Scenario: OMS2324-DASHBOARD-EDG-006 - Ambang granularitas custom: 31 hari per pekan, 32 hari per bulan, ≥366 hari berlabel tahun
    Given user berada di halaman "Operasional"
    When user memilih rentang custom "31" hari
    Then grafik menampilkan titik per pekan
    When user memilih rentang custom "32" hari
    Then grafik menampilkan titik per bulan berlabel nama bulan
    When user memilih rentang custom "366" hari
    Then grafik menampilkan titik per bulan berlabel bulan dan tahun

  @edge @priority-medium @REQ-009 @screen-operasional
  Scenario: OMS2324-DASHBOARD-EDG-007 - Pekan di batas bulan hanya menghitung tanggal di dalam rentang
    Given user memilih rentang custom "01/09/2026 - 30/09/2026" di halaman "Operasional"
    Then nilai "Minggu 1" hanya menghitung order 1 sampai 6 Sep
    And nilai "Minggu 5" hanya menghitung order 28 sampai 30 Sep
    And tooltip "Minggu 1" menampilkan keterangan tanggal sesuai rentang yang dihitung

  @edge @priority-medium @REQ-009 @screen-operasional
  Scenario: OMS2324-DASHBOARD-EDG-008 - Periode mencakup tanggal mendatang sampai akhir periode
    Given terdapat order dengan Tanggal Permintaan Muat setelah hari ini di periode berjalan
    When user mengklik tombol "Bulanan"
    Then rentang data berakhir pada 31 Des tahun berjalan
    And bulan mendatang ikut menampilkan jumlah order

  @edge @priority-low @REQ-006 @screen-distribusi-muatan
  Scenario: OMS2324-DASHBOARD-EDG-009 - Pilihan periode kembali ke default Mingguan setelah reload atau pindah dashboard
    Given user berada di halaman "Distribusi & Muatan" dan memilih tombol "Bulanan"
    When user memuat ulang halaman
    Then sistem memilih tombol "Mingguan"
    When user memilih "Bulanan" lalu membuka halaman "Operasional"
    Then sistem memilih tombol "Mingguan"
