/// Status enum for items in ExReport.
enum ItemStatus {
  safe,      // >30 days until expiry
  warning,   // <=30 days until expiry
  expired,   // past expiry date
  sold,      // manually marked as sold
  returned,  // manually marked as returned
}

/// Data model for an inventory item.
class ItemModel {
  final int? id;
  final String name;
  final String? barcode;
  final String? category;
  final DateTime expiryDate;
  final DateTime returnDate;
  final String? photoPath;
  final ItemStatus status;
  final DateTime? scannedAt;
  final DateTime createdAt;

  const ItemModel({
    this.id,
    required this.name,
    this.barcode,
    this.category,
    required this.expiryDate,
    required this.returnDate,
    this.photoPath,
    this.status = ItemStatus.safe,
    this.scannedAt,
    required this.createdAt,
  });

  /// Get display status: if item is sold/returned, show that;
  /// otherwise compute from expiry date.
  ItemStatus get displayStatus {
    if (status == ItemStatus.sold || status == ItemStatus.returned) {
      return status;
    }
    // Compute from expiry
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    final diff = expiry.difference(today).inDays;
    if (diff <= 0) return ItemStatus.expired;
    if (diff <= 30) return ItemStatus.warning;
    return ItemStatus.safe;
  }

  /// Whether this item is still "active" (not sold/returned)
  bool get isActive =>
      status != ItemStatus.sold && status != ItemStatus.returned;

  /// Create from database row map
  factory ItemModel.fromMap(Map<String, dynamic> map) {
    return ItemModel(
      id: map['id'] as int?,
      name: map['nama_barang'] as String,
      barcode: map['barcode'] as String?,
      category: map['category'] as String?,
      expiryDate: DateTime.parse(map['expired_date'] as String),
      returnDate: DateTime.parse(map['tanggal_retur'] as String),
      photoPath: map['photo_path'] as String?,
      status: _parseStatus(map['status'] as String?),
      scannedAt: map['scanned_at'] != null
          ? DateTime.tryParse(map['scanned_at'] as String)
          : null,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
    );
  }

  /// Convert to database row map
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama_barang': name,
      'barcode': barcode ?? '',
      'category': category ?? '',
      'expired_date': expiryDate.toIso8601String().substring(0, 10),
      'tanggal_retur': returnDate.toIso8601String().substring(0, 10),
      'photo_path': photoPath ?? '',
      'status': _statusToString(status),
      'scanned_at': scannedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String().substring(0, 10),
    };
  }

  /// Copy with modified fields
  ItemModel copyWith({
    int? id,
    String? name,
    String? barcode,
    String? category,
    DateTime? expiryDate,
    DateTime? returnDate,
    String? photoPath,
    ItemStatus? status,
    DateTime? scannedAt,
    DateTime? createdAt,
  }) {
    return ItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      category: category ?? this.category,
      expiryDate: expiryDate ?? this.expiryDate,
      returnDate: returnDate ?? this.returnDate,
      photoPath: photoPath ?? this.photoPath,
      status: status ?? this.status,
      scannedAt: scannedAt ?? this.scannedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static ItemStatus _parseStatus(String? s) {
    switch (s) {
      case 'sold':
        return ItemStatus.sold;
      case 'returned':
        return ItemStatus.returned;
      default:
        return ItemStatus.safe; // will be recomputed via displayStatus
    }
  }

  static String _statusToString(ItemStatus s) {
    switch (s) {
      case ItemStatus.sold:
        return 'sold';
      case ItemStatus.returned:
        return 'returned';
      default:
        return 'active';
    }
  }
}
