import 'package:flutter/material.dart';
import '../models/item_model.dart';
import '../services/database_service.dart';


/// Sort options for item list.
enum SortOption {
  expiryDateAsc,
  expiryDateDesc,
  nameAsc,
  nameDesc,
  categoryAsc,
  statusAsc,
}

/// Provider for managing items state.
class ItemProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  List<ItemModel> _items = [];
  Map<String, int> _stats = {
    'total': 0,
    'safe': 0,
    'warning': 0,
    'expired': 0,
    'sold': 0,
    'returned': 0,
  };
  bool _isLoading = false;
  String _searchQuery = '';
  String _filterStatus = 'all';
  String _filterCategory = '';
  SortOption _sortOption = SortOption.expiryDateAsc;

  // ─── Getters ──────────────────────────────────────────
  List<ItemModel> get items => _items;
  Map<String, int> get stats => _stats;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get filterStatus => _filterStatus;
  String get filterCategory => _filterCategory;
  SortOption get sortOption => _sortOption;

  // ─── Load Data ─────────────────────────────────────────
  Future<void> loadItems() async {
    _isLoading = true;
    notifyListeners();

    try {
      final orderBy = _getOrderBy();
      String? statusFilter;

      // Map filter status
      if (_filterStatus == 'safe' ||
          _filterStatus == 'warning' ||
          _filterStatus == 'expired') {
        statusFilter = 'active'; // we filter further in-memory
      } else if (_filterStatus == 'sold' || _filterStatus == 'returned') {
        statusFilter = _filterStatus;
      }

      _items = await _db.getItems(
        orderBy: orderBy,
        filterStatus: statusFilter,
        filterCategory:
            _filterCategory.isNotEmpty ? _filterCategory : null,
        searchQuery: _searchQuery.isNotEmpty ? _searchQuery : null,
      );

      // Apply in-memory expiry-based filter for safe/warning/expired
      if (_filterStatus == 'safe') {
        _items = _items
            .where((i) => i.displayStatus == ItemStatus.safe)
            .toList();
      } else if (_filterStatus == 'warning') {
        _items = _items
            .where((i) => i.displayStatus == ItemStatus.warning)
            .toList();
      } else if (_filterStatus == 'expired') {
        _items = _items
            .where((i) => i.displayStatus == ItemStatus.expired)
            .toList();
      }

      // Sort by status if selected
      if (_sortOption == SortOption.statusAsc) {
        _items.sort((a, b) {
          final order = {
            ItemStatus.expired: 0,
            ItemStatus.warning: 1,
            ItemStatus.safe: 2,
            ItemStatus.sold: 3,
            ItemStatus.returned: 4,
          };
          return (order[a.displayStatus] ?? 5)
              .compareTo(order[b.displayStatus] ?? 5);
        });
      }

      await _loadStats();
    } catch (e) {
      debugPrint('Error loading items: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadStats() async {
    _stats = await _db.getItemStats();
  }

  // ─── CRUD ──────────────────────────────────────────────
  Future<void> addItem(ItemModel item) async {
    await _db.insertItem(item);
    await loadItems();
  }

  Future<void> updateItem(int id, ItemModel item) async {
    await _db.updateItem(id, item);
    await loadItems();
  }

  Future<void> deleteItem(int id) async {
    await _db.deleteItem(id);
    await loadItems();
  }

  Future<void> markAsSold(int id) async {
    await _db.updateItemStatus(id, 'sold');
    await loadItems();
  }

  Future<void> markAsReturned(int id) async {
    await _db.updateItemStatus(id, 'returned');
    await loadItems();
  }

  // ─── Search & Filter ──────────────────────────────────
  void setSearchQuery(String query) {
    _searchQuery = query;
    loadItems();
  }

  void setFilterStatus(String status) {
    _filterStatus = status;
    loadItems();
  }

  void setFilterCategory(String category) {
    _filterCategory = category;
    loadItems();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    loadItems();
  }

  void clearFilters() {
    _searchQuery = '';
    _filterStatus = 'all';
    _filterCategory = '';
    _sortOption = SortOption.expiryDateAsc;
    loadItems();
  }

  String _getOrderBy() {
    switch (_sortOption) {
      case SortOption.expiryDateAsc:
        return 'expired_date ASC';
      case SortOption.expiryDateDesc:
        return 'expired_date DESC';
      case SortOption.nameAsc:
        return 'nama_barang ASC';
      case SortOption.nameDesc:
        return 'nama_barang DESC';
      case SortOption.categoryAsc:
        return 'category ASC';
      case SortOption.statusAsc:
        return 'expired_date ASC'; // will sort in-memory
    }
  }
}
