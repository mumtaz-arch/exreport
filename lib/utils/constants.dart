/// Application-wide constants for the ExReport app.
class AppConstants {
  // ─── App Info ──────────────────────────────────────────
  static const String appName = 'ExReport';
  static const String appVersion = '2.0.0';
  static const String appTagline = 'Monitor Expired Barang';

  // ─── Expiry Thresholds (days) ─────────────────────────
  /// Items expiring within this many days are "Warning"
  static const int warningDays = 30;

  /// Items expiring within this many days are "Critical"
  static const int criticalDays = 7;

  /// Default retur offset (days before expiry)
  static const int returOffsetDays = 30;

  // ─── Database ──────────────────────────────────────────
  static const String dbName = 'exreport_v2.db';
  static const int dbVersion = 1;

  // ─── Notification ──────────────────────────────────────
  static const String notifChannelId = 'exreport_expiry_alerts';
  static const String notifChannelName = 'Peringatan Expired';
  static const String notifChannelDesc = 'Notifikasi untuk barang mendekati atau sudah expired';

  // ─── Background Task ───────────────────────────────────
  static const String bgTaskName = 'exreport_daily_check';
  static const String bgTaskTag = 'daily_expiry_check';

  // ─── Default Categories ────────────────────────────────
  static const List<String> defaultCategories = [
    'Makanan',
    'Minuman',
    'Obat-obatan',
    'Kosmetik',
    'Bahan Baku',
    'Lainnya',
  ];

  // ─── UI Strings (Bahasa Indonesia) ─────────────────────
  static const String labelLogin = 'Masuk';
  static const String labelUsername = 'Nama Pengguna';
  static const String labelPassword = 'Kata Sandi';
  static const String labelLoginError = 'Nama pengguna atau kata sandi salah';
  static const String labelLogout = 'Keluar';

  static const String labelHome = 'Beranda';
  static const String labelScan = 'Scan Barcode';
  static const String labelExport = 'Ekspor';
  static const String labelSettings = 'Pengaturan';

  static const String labelTotalItems = 'Total Barang';
  static const String labelSafe = 'Aman';
  static const String labelWarning = 'Mendekati';
  static const String labelExpired = 'Expired';
  static const String labelSold = 'Dijual';
  static const String labelReturned = 'Diretur';

  static const String labelAddItem = 'Tambah Barang';
  static const String labelEditItem = 'Edit Barang';
  static const String labelItemName = 'Nama Barang';
  static const String labelCategory = 'Kategori';
  static const String labelExpiryDate = 'Tanggal Expired';
  static const String labelReturnDate = 'Tanggal Retur';
  static const String labelPhoto = 'Foto Barang';
  static const String labelSave = 'Simpan';
  static const String labelCancel = 'Batal';
  static const String labelDelete = 'Hapus';
  static const String labelDeleteConfirm = 'Yakin ingin menghapus barang ini?';
  static const String labelSavedSuccess = 'Data berhasil disimpan';
  static const String labelDeletedSuccess = 'Data berhasil dihapus';
  static const String labelNoData = 'Belum ada data barang';

  static const String labelSort = 'Urutkan';
  static const String labelFilter = 'Filter';
  static const String labelSortByExpiry = 'Tanggal Expired';
  static const String labelSortByName = 'Nama Barang';
  static const String labelSortByCategory = 'Kategori';
  static const String labelSortByStatus = 'Status';
  static const String labelFilterAll = 'Semua';

  static const String labelChangeUsername = 'Ubah Nama Pengguna';
  static const String labelChangePassword = 'Ubah Kata Sandi';
  static const String labelOldPassword = 'Kata Sandi Lama';
  static const String labelNewPassword = 'Kata Sandi Baru';
  static const String labelConfirmPassword = 'Konfirmasi Kata Sandi';
  static const String labelPasswordChanged = 'Kata sandi berhasil diubah';
  static const String labelUsernameChanged = 'Nama pengguna berhasil diubah';

  static const String labelShare = 'Bagikan';
  static const String labelExportExcel = 'Ekspor ke Excel';

  static const String labelSearchHint = 'Cari barang...';
  static const String labelPickImage = 'Pilih Foto';
  static const String labelCamera = 'Kamera';
  static const String labelGallery = 'Galeri';

  static const String labelNotifPermTitle = 'Izinkan Notifikasi';
  static const String labelNotifPermDesc =
      'ExReport membutuhkan izin notifikasi untuk memberi tahu Anda tentang barang yang mendekati atau sudah melewati tanggal expired.';
  static const String labelAllow = 'Izinkan';
  static const String labelDeny = 'Nanti Saja';
}
