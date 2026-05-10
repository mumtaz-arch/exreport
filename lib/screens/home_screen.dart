import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/item_provider.dart';
import '../providers/category_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/dashboard_stats.dart';
import '../widgets/item_card.dart';
import '../widgets/add_edit_sheet.dart';
import '../widgets/filter_sort_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  final _searchC = TextEditingController();
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final itemProvider = context.read<ItemProvider>();
      await itemProvider.loadItems();
      
      if (mounted) {
        context.read<CategoryProvider>().loadCategories();
        _checkNotifPermission();
        
        // Show expired overlay if there are expired items
        if ((itemProvider.stats['expired'] ?? 0) > 0) {
          _showExpiredWarningOverlay();
        }
      }
    });
  }

  Future<void> _checkNotifPermission() async {
    await NotificationService().requestPermission();
  }

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  void _showExpiredWarningOverlay() {
    showDialog(
      context: context,
      barrierDismissible: false, // user must interact with it
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 10,
                spreadRadius: 5,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_rounded, color: AppTheme.statusExpired, size: 80),
              const SizedBox(height: 16),
              const Text(
                'PERINGATAN!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.statusExpired,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Wajib diselesaikan!\n\nTerdapat barang yang sudah kedaluwarsa dan harus segera diretur.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    // Optionally, set filter to show only expired items
                    context.read<ItemProvider>().setFilterStatus('expired');
                  },
                  child: const Text('LIHAT BARANG', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _showSearch ? _buildSearchField() : const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchC.clear();
                  context.read<ItemProvider>().setSearchQuery('');
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.tune_outlined),
            onPressed: () => FilterSortSheet.show(context),
            tooltip: 'Filter & Urutkan',
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: _navIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => AddEditSheet.show(context),
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIndex,
        onTap: (i) {
          if (i == 1) {
            Navigator.pushNamed(context, '/scan');
          } else if (i == 2) {
            Navigator.pushNamed(context, '/export');
          } else if (i == 3) {
            Navigator.pushNamed(context, '/settings');
          } else {
            setState(() => _navIndex = i);
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner_outlined), activeIcon: Icon(Icons.qr_code_scanner), label: 'Scan'),
          BottomNavigationBarItem(icon: Icon(Icons.file_download_outlined), activeIcon: Icon(Icons.file_download), label: 'Ekspor'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: 'Pengaturan'),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchC,
      autofocus: true,
      decoration: InputDecoration(
        hintText: AppConstants.labelSearchHint,
        border: InputBorder.none,
        filled: false,
        contentPadding: EdgeInsets.zero,
        hintStyle: TextStyle(color: AppTheme.textHint),
      ),
      style: const TextStyle(fontSize: 16),
      onChanged: (q) => context.read<ItemProvider>().setSearchQuery(q),
    );
  }

  Widget _buildBody() {
    return Consumer<ItemProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadItems(),
          child: CustomScrollView(
            slivers: [
              // Dashboard stats
              const SliverToBoxAdapter(child: DashboardStats()),

              // Active filters indicator
              if (provider.filterStatus != 'all' || provider.filterCategory.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.filter_alt_outlined, size: 14, color: AppTheme.primaryBlue),
                        const SizedBox(width: 4),
                        Text(
                          'Filter aktif',
                          style: TextStyle(fontSize: 12, color: AppTheme.primaryBlue, fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => provider.clearFilters(),
                          child: const Text('Hapus filter',
                              style: TextStyle(fontSize: 12, color: AppTheme.statusExpired, fontWeight: FontWeight.w500)),
                        ),
                      ],
                    ),
                  ),
                ),

              // Item count
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    '${provider.items.length} barang',
                    style: const TextStyle(fontSize: 13, color: AppTheme.textHint, fontWeight: FontWeight.w500),
                  ),
                ),
              ),

              // Items list
              if (provider.items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 64, color: AppTheme.textHint.withValues(alpha: 0.3)),
                        const SizedBox(height: 12),
                        const Text(AppConstants.labelNoData, style: TextStyle(color: AppTheme.textHint, fontSize: 15)),
                      ],
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = provider.items[index];
                      return ItemCard(
                        item: item,
                        onTap: () => AddEditSheet.show(context, item: item),
                        onDelete: () => _confirmDelete(context, provider, item.id!),
                        onMarkSold: () => provider.markAsSold(item.id!),
                        onMarkReturned: () => provider.markAsReturned(item.id!),
                        onShare: () => Share.share(ShareHelper.shareAsText(item)),
                      );
                    },
                    childCount: provider.items.length,
                  ),
                ),

              // Bottom padding
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, ItemProvider provider, int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Barang'),
        content: const Text(AppConstants.labelDeleteConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.statusExpired),
            onPressed: () {
              provider.deleteItem(id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(AppConstants.labelDeletedSuccess)),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
