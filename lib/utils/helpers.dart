import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/item_model.dart';
import '../theme/app_theme.dart';
import 'constants.dart';

/// Date formatting helpers
class DateHelper {
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy', 'id_ID');
  static final DateFormat _dbFormat = DateFormat('yyyy-MM-dd');

  /// Format for display: "07 Mei 2026"
  static String formatDisplay(DateTime date) => _dateFormat.format(date);

  /// Format for database: "2026-05-07"
  static String formatDb(DateTime date) => _dbFormat.format(date);

  /// Parse from database string
  static DateTime parseDb(String dateStr) => _dbFormat.parse(dateStr);

  /// Days until expiry (negative = expired)
  static int daysUntilExpiry(DateTime expiryDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    return expiry.difference(today).inDays;
  }

  /// Calculate retur date (30 days before expiry)
  static DateTime calcReturDate(DateTime expiryDate) {
    return expiryDate.subtract(
      const Duration(days: AppConstants.returOffsetDays),
    );
  }
}

/// Status calculation helpers
class StatusHelper {
  /// Compute display status from expiry date (only for active items)
  static ItemStatus computeStatus(DateTime expiryDate) {
    final days = DateHelper.daysUntilExpiry(expiryDate);
    if (days < 0) return ItemStatus.expired;
    if (days <= AppConstants.warningDays) return ItemStatus.warning;
    return ItemStatus.safe;
  }

  /// Get status label in Bahasa Indonesia
  static String statusLabel(ItemStatus status) {
    switch (status) {
      case ItemStatus.safe:
        return AppConstants.labelSafe;
      case ItemStatus.warning:
        return AppConstants.labelWarning;
      case ItemStatus.expired:
        return AppConstants.labelExpired;
      case ItemStatus.sold:
        return AppConstants.labelSold;
      case ItemStatus.returned:
        return AppConstants.labelReturned;
    }
  }

  /// Get status color
  static Color statusColor(ItemStatus status) {
    switch (status) {
      case ItemStatus.safe:
        return AppTheme.statusSafe;
      case ItemStatus.warning:
        return AppTheme.statusWarning;
      case ItemStatus.expired:
        return AppTheme.statusExpired;
      case ItemStatus.sold:
        return AppTheme.statusSold;
      case ItemStatus.returned:
        return AppTheme.statusReturned;
    }
  }

  /// Get status background color (light)
  static Color statusBgColor(ItemStatus status) {
    switch (status) {
      case ItemStatus.safe:
        return AppTheme.statusSafeLight;
      case ItemStatus.warning:
        return AppTheme.statusWarningLight;
      case ItemStatus.expired:
        return AppTheme.statusExpiredLight;
      case ItemStatus.sold:
        return AppTheme.statusSoldLight;
      case ItemStatus.returned:
        return AppTheme.statusReturnedLight;
    }
  }

  /// Get status icon
  static IconData statusIcon(ItemStatus status) {
    switch (status) {
      case ItemStatus.safe:
        return Icons.check_circle_outline;
      case ItemStatus.warning:
        return Icons.warning_amber_rounded;
      case ItemStatus.expired:
        return Icons.error_outline;
      case ItemStatus.sold:
        return Icons.sell_outlined;
      case ItemStatus.returned:
        return Icons.assignment_return_outlined;
    }
  }

  /// Get expiry progress (0.0 to 1.0) based on days remaining
  /// 0.0 = expired, 1.0 = very far from expiry
  static double expiryProgress(DateTime expiryDate) {
    final days = DateHelper.daysUntilExpiry(expiryDate);
    if (days <= 0) return 0.0;
    if (days >= 90) return 1.0;
    return days / 90.0;
  }
}

/// Share text builder
class ShareHelper {
  static String shareAsText(ItemModel item) {
    final status = StatusHelper.statusLabel(item.displayStatus);
    final expiry = DateHelper.formatDisplay(item.expiryDate);
    final category = item.category ?? '-';
    final days = DateHelper.daysUntilExpiry(item.expiryDate);
    final daysText = days < 0 ? '(${days.abs()} hari lalu)' : '($days hari lagi)';

    return '''📦 *ExReport - Info Barang*
━━━━━━━━━━━━━━━━━━
📋 Nama: *${item.name}*
🏷️ Kategori: $category
📅 Expired: $expiry $daysText
📊 Status: *$status*
━━━━━━━━━━━━━━━━━━
_Dikirim dari ExReport App_''';
  }

  static String shareReportIntro(int total, int safe, int warning, int expired) {
    return '''📊 *ExReport - Laporan Barang*
━━━━━━━━━━━━━━━━━━
📦 Total: $total
✅ Aman: $safe
⚠️ Mendekati: $warning
❌ Expired: $expired
━━━━━━━━━━━━━━━━━━''';
  }
}
