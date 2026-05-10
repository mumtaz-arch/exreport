import 'package:workmanager/workmanager.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../utils/constants.dart';
import 'notification_service.dart';

/// Top-level callback for Workmanager — MUST be a top-level function.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      final notifService = NotificationService();
      await notifService.initialize();

      // If it's a test task, show a test notification and return
      if (task == 'test_notif_task') {
        await notifService.showNotification(
          id: 888,
          title: '🔔 Uji Coba Berhasil',
          body: 'Notifikasi latar belakang berfungsi dengan baik!',
        );
        return Future.value(true);
      }

      // Open DB directly (no Flutter engine context)
      final dbPath = join(await getDatabasesPath(), AppConstants.dbName);
      final db = await openDatabase(dbPath);

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day)
          .toIso8601String()
          .substring(0, 10);
      final warningDate = DateTime(now.year, now.month, now.day)
          .add(const Duration(days: AppConstants.warningDays))
          .toIso8601String()
          .substring(0, 10);

      // Query expired items
      final expiredRows = await db.query(
        'items',
        columns: ['nama_barang'],
        where: "status = 'active' AND expired_date <= ?",
        whereArgs: [today],
      );

      // Query near-expiry items
      final warningRows = await db.query(
        'items',
        columns: ['nama_barang'],
        where:
            "status = 'active' AND expired_date > ? AND expired_date <= ?",
        whereArgs: [today, warningDate],
      );

      await db.close();

      if (expiredRows.isNotEmpty || warningRows.isNotEmpty) {
        await notifService.showExpiryAlerts(
          expiredItems: expiredRows
              .map((r) => r['nama_barang'] as String)
              .toList(),
          warningItems: warningRows
              .map((r) => r['nama_barang'] as String)
              .toList(),
        );
      }

      return Future.value(true);
    } catch (e) {
      return Future.value(false);
    }
  });
}

/// Service to register background tasks.
class BackgroundService {
  static Future<void> initialize() async {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false,
    );
  }

  /// Register a periodic daily check task.
  static Future<void> registerDailyCheck() async {
    await Workmanager().registerPeriodicTask(
      AppConstants.bgTaskName,
      AppConstants.bgTaskTag,
      frequency: const Duration(hours: 24),
      initialDelay: _calculateInitialDelay(),
      constraints: Constraints(
        networkType: NetworkType.not_required,
        requiresBatteryNotLow: false,
        requiresCharging: false,
        requiresDeviceIdle: false,
        requiresStorageNotLow: false,
      ),
      existingWorkPolicy: ExistingWorkPolicy.replace,
      backoffPolicy: BackoffPolicy.linear,
      backoffPolicyDelay: const Duration(minutes: 15),
    );
  }

  /// Register a one-off task for immediate testing.
  static Future<void> registerTestTask() async {
    await Workmanager().registerOneOffTask(
      'test_notif_task',
      AppConstants.bgTaskTag,
      initialDelay: const Duration(seconds: 5), // short delay
      existingWorkPolicy: ExistingWorkPolicy.replace,
    );
  }

  /// Calculate delay to fire around 08:00 tomorrow morning.
  static Duration _calculateInitialDelay() {
    final now = DateTime.now();
    var target = DateTime(now.year, now.month, now.day, 8, 0);
    if (target.isBefore(now)) {
      target = target.add(const Duration(days: 1));
    }
    return target.difference(now);
  }

  /// Cancel all background tasks.
  static Future<void> cancelAll() async {
    await Workmanager().cancelAll();
  }
}
