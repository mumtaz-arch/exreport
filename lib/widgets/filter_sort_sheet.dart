import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/item_provider.dart';
import '../providers/category_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

/// Bottom sheet for filtering and sorting items.
class FilterSortSheet extends StatefulWidget {
  const FilterSortSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const FilterSortSheet(),
    );
  }

  @override
  State<FilterSortSheet> createState() => _FilterSortSheetState();
}

class _FilterSortSheetState extends State<FilterSortSheet> {
  late SortOption _sort;
  late String _filter;
  late String _categoryFilter;

  @override
  void initState() {
    super.initState();
    final provider = context.read<ItemProvider>();
    _sort = provider.sortOption;
    _filter = provider.filterStatus;
    _categoryFilter = provider.filterCategory;
  }

  void _apply() {
    final provider = context.read<ItemProvider>();
    provider.setSortOption(_sort);
    provider.setFilterStatus(_filter);
    provider.setFilterCategory(_categoryFilter);
    Navigator.pop(context);
  }

  void _reset() {
    context.read<ItemProvider>().clearFilters();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.read<CategoryProvider>().categoryNames;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Urutkan & Filter',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 20),

          // Sort
          const Text('Urutkan berdasarkan',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 6, children: [
            _sortChip('Expired ↑', SortOption.expiryDateAsc),
            _sortChip('Expired ↓', SortOption.expiryDateDesc),
            _sortChip('Nama A-Z', SortOption.nameAsc),
            _sortChip('Nama Z-A', SortOption.nameDesc),
            _sortChip('Kategori', SortOption.categoryAsc),
            _sortChip('Status', SortOption.statusAsc),
          ]),
          const SizedBox(height: 20),

          // Filter Status
          const Text('Filter status',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 6, children: [
            _filterChip(AppConstants.labelFilterAll, 'all'),
            _filterChip(AppConstants.labelSafe, 'safe'),
            _filterChip(AppConstants.labelWarning, 'warning'),
            _filterChip(AppConstants.labelExpired, 'expired'),
            _filterChip(AppConstants.labelSold, 'sold'),
            _filterChip(AppConstants.labelReturned, 'returned'),
          ]),
          const SizedBox(height: 20),

          // Filter Category
          if (categories.isNotEmpty) ...[
            const Text('Filter kategori',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 6, children: [
              _catChip('Semua', ''),
              ...categories.map((c) => _catChip(c, c)),
            ]),
            const SizedBox(height: 20),
          ],

          // Buttons
          Row(children: [
            Expanded(
              child: OutlinedButton(onPressed: _reset, child: const Text('Reset')),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(onPressed: _apply, child: const Text('Terapkan')),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _sortChip(String label, SortOption option) {
    final selected = _sort == option;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _sort = option),
      selectedColor: AppTheme.primaryLight,
      labelStyle: TextStyle(
        color: selected ? AppTheme.primaryBlue : AppTheme.textSecondary,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final selected = _filter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = value),
      selectedColor: AppTheme.primaryLight,
      labelStyle: TextStyle(
        color: selected ? AppTheme.primaryBlue : AppTheme.textSecondary,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
    );
  }

  Widget _catChip(String label, String value) {
    final selected = _categoryFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _categoryFilter = value),
      selectedColor: AppTheme.primaryLight,
      labelStyle: TextStyle(
        color: selected ? AppTheme.primaryBlue : AppTheme.textSecondary,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
    );
  }
}
