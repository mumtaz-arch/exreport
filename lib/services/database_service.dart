import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/item_model.dart';
import '../models/category_model.dart';
import '../utils/constants.dart';

/// Centralized SQLite database service for ExReport.
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  // ─── Table Names ───────────────────────────────────────
  static const String tableUsers = 'users';
  static const String tableItems = 'items';
  static const String tableCategories = 'categories';

  // ─── Database Access ───────────────────────────────────
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), AppConstants.dbName);
    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE $tableUsers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    // Items table (enhanced schema)
    await db.execute('''
      CREATE TABLE $tableItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        barcode TEXT DEFAULT '',
        nama_barang TEXT NOT NULL,
        category TEXT DEFAULT '',
        expired_date TEXT NOT NULL,
        tanggal_retur TEXT NOT NULL,
        photo_path TEXT DEFAULT '',
        status TEXT DEFAULT 'active',
        scanned_at TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Categories table
    await db.execute('''
      CREATE TABLE $tableCategories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    // Insert default user
    await db.insert(tableUsers, {'username': 'admin', 'password': 'admin123'});

    // Insert default categories
    for (final cat in AppConstants.defaultCategories) {
      await db.insert(tableCategories, {'name': cat});
    }
  }

  // ══════════════════════════════════════════════════════
  //  AUTH OPERATIONS
  // ══════════════════════════════════════════════════════

  Future<bool> login(String username, String password) async {
    final db = await database;
    final res = await db.query(
      tableUsers,
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return res.isNotEmpty;
  }

  Future<Map<String, dynamic>?> getUser() async {
    final db = await database;
    final res = await db.query(tableUsers, limit: 1);
    return res.isNotEmpty ? res.first : null;
  }

  Future<bool> updateUsername(String oldUsername, String newUsername) async {
    final db = await database;
    final count = await db.update(
      tableUsers,
      {'username': newUsername},
      where: 'username = ?',
      whereArgs: [oldUsername],
    );
    return count > 0;
  }

  Future<bool> updatePassword(
      String username, String oldPassword, String newPassword) async {
    final db = await database;
    // Verify old password first
    final check = await db.query(
      tableUsers,
      where: 'username = ? AND password = ?',
      whereArgs: [username, oldPassword],
    );
    if (check.isEmpty) return false;

    final count = await db.update(
      tableUsers,
      {'password': newPassword},
      where: 'username = ?',
      whereArgs: [username],
    );
    return count > 0;
  }

  // ══════════════════════════════════════════════════════
  //  ITEM OPERATIONS
  // ══════════════════════════════════════════════════════

  Future<int> insertItem(ItemModel item) async {
    final db = await database;
    return await db.insert(tableItems, item.toMap());
  }

  Future<int> updateItem(int id, ItemModel item) async {
    final db = await database;
    return await db.update(
      tableItems,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteItem(int id) async {
    final db = await database;
    return await db.delete(tableItems, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateItemStatus(int id, String status) async {
    final db = await database;
    return await db.update(
      tableItems,
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<ItemModel>> getItems({
    String orderBy = 'expired_date ASC',
    String? filterStatus,
    String? filterCategory,
    String? searchQuery,
  }) async {
    final db = await database;

    String? where;
    List<dynamic>? whereArgs;
    final conditions = <String>[];
    final args = <dynamic>[];

    if (filterStatus != null && filterStatus != 'all') {
      if (filterStatus == 'active') {
        conditions.add("status = 'active'");
      } else {
        conditions.add('status = ?');
        args.add(filterStatus);
      }
    }

    if (filterCategory != null && filterCategory.isNotEmpty) {
      conditions.add('category = ?');
      args.add(filterCategory);
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      conditions.add('nama_barang LIKE ?');
      args.add('%$searchQuery%');
    }

    if (conditions.isNotEmpty) {
      where = conditions.join(' AND ');
      whereArgs = args;
    }

    final results = await db.query(
      tableItems,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
    );

    return results.map((map) => ItemModel.fromMap(map)).toList();
  }

  /// Get dashboard statistics (counts)
  Future<Map<String, int>> getItemStats() async {
    final db = await database;
    final now = DateTime.now();
    final today =
        DateTime(now.year, now.month, now.day).toIso8601String().substring(0, 10);
    final warningDate = DateTime(now.year, now.month, now.day)
        .add(Duration(days: AppConstants.warningDays))
        .toIso8601String()
        .substring(0, 10);

    final total = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM $tableItems'),
        ) ??
        0;

    final sold = Sqflite.firstIntValue(
          await db.rawQuery(
              "SELECT COUNT(*) FROM $tableItems WHERE status = 'sold'"),
        ) ??
        0;

    final returned = Sqflite.firstIntValue(
          await db.rawQuery(
              "SELECT COUNT(*) FROM $tableItems WHERE status = 'returned'"),
        ) ??
        0;

    // Active items only for expiry stats
    final expired = Sqflite.firstIntValue(
          await db.rawQuery(
              "SELECT COUNT(*) FROM $tableItems WHERE status = 'active' AND expired_date < ?",
              [today]),
        ) ??
        0;

    final warning = Sqflite.firstIntValue(
          await db.rawQuery(
              "SELECT COUNT(*) FROM $tableItems WHERE status = 'active' AND expired_date >= ? AND expired_date <= ?",
              [today, warningDate]),
        ) ??
        0;

    final safe = total - sold - returned - expired - warning;

    return {
      'total': total,
      'safe': safe < 0 ? 0 : safe,
      'warning': warning,
      'expired': expired,
      'sold': sold,
      'returned': returned,
    };
  }

  /// Get items that are expired or near expiry (for notifications)
  Future<List<ItemModel>> getExpiringItems() async {
    final db = await database;
    final now = DateTime.now();
    final warningDate = now
        .add(const Duration(days: AppConstants.warningDays))
        .toIso8601String()
        .substring(0, 10);

    final results = await db.query(
      tableItems,
      where: "status = 'active' AND expired_date <= ?",
      whereArgs: [warningDate],
      orderBy: 'expired_date ASC',
    );

    return results.map((map) => ItemModel.fromMap(map)).toList();
  }

  // ══════════════════════════════════════════════════════
  //  CATEGORY OPERATIONS
  // ══════════════════════════════════════════════════════

  Future<List<CategoryModel>> getCategories() async {
    final db = await database;
    final results = await db.query(tableCategories, orderBy: 'name ASC');
    return results.map((map) => CategoryModel.fromMap(map)).toList();
  }

  Future<int> insertCategory(String name) async {
    final db = await database;
    return await db.insert(
      tableCategories,
      {'name': name},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return await db.delete(tableCategories, where: 'id = ?', whereArgs: [id]);
  }
}
