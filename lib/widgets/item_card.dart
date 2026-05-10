import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../models/item_model.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import 'status_badge.dart';

/// Compact item card with slide actions for Dijual/Diretur.
class ItemCard extends StatelessWidget {
  final ItemModel item;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onMarkSold;
  final VoidCallback onMarkReturned;
  final VoidCallback onShare;

  const ItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
    required this.onMarkSold,
    required this.onMarkReturned,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final status = item.displayStatus;
    final statusColor = StatusHelper.statusColor(status);
    final days = DateHelper.daysUntilExpiry(item.expiryDate);
    final progress = StatusHelper.expiryProgress(item.expiryDate);
    final isActive = item.isActive;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Slidable(
        key: ValueKey(item.id),
        // ── Slide Right → Mark Sold ──
        startActionPane: isActive
            ? ActionPane(
                motion: const BehindMotion(),
                children: [
                  SlidableAction(
                    onPressed: (_) => onMarkSold(),
                    backgroundColor: AppTheme.statusSold,
                    foregroundColor: Colors.white,
                    icon: Icons.sell_outlined,
                    label: 'Dijual',
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(16),
                    ),
                  ),
                ],
              )
            : null,
        // ── Slide Left → Return / Delete ──
        endActionPane: ActionPane(
          motion: const BehindMotion(),
          children: [
            if (isActive)
              SlidableAction(
                onPressed: (_) => onMarkReturned(),
                backgroundColor: AppTheme.statusReturned,
                foregroundColor: Colors.white,
                icon: Icons.assignment_return_outlined,
                label: 'Diretur',
              ),
            SlidableAction(
              onPressed: (_) => onDelete(),
              backgroundColor: AppTheme.statusExpired,
              foregroundColor: Colors.white,
              icon: Icons.delete_outline,
              label: 'Hapus',
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(16),
              ),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusL),
              border: Border.all(color: AppTheme.divider),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  // ── Left color indicator ──
                  Container(
                    width: 4,
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(16),
                      ),
                    ),
                  ),

                  // ── Photo thumbnail ──
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: _buildThumbnail(),
                  ),

                  // ── Content ──
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Name + Status
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              StatusBadge(status: status, compact: true),
                            ],
                          ),
                          const SizedBox(height: 4),

                          // Category + expiry info
                          Row(
                            children: [
                              if (item.category != null &&
                                  item.category!.isNotEmpty) ...[
                                Icon(Icons.label_outline,
                                    size: 12, color: AppTheme.textHint),
                                const SizedBox(width: 3),
                                Text(
                                  item.category!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textHint,
                                  ),
                                ),
                                const SizedBox(width: 10),
                              ],
                              Icon(Icons.event_outlined,
                                  size: 12, color: AppTheme.textHint),
                              const SizedBox(width: 3),
                              Text(
                                DateHelper.formatDisplay(item.expiryDate),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textHint,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),

                          // Progress bar + days text
                          if (isActive) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      backgroundColor:
                                          statusColor.withValues(alpha: 0.15),
                                      valueColor: AlwaysStoppedAnimation(
                                          statusColor),
                                      minHeight: 4,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  days < 0
                                      ? '${days.abs()} hari lalu'
                                      : days == 0
                                          ? 'Hari ini!'
                                          : '$days hari lagi',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: statusColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // ── Share button ──
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: IconButton(
                      onPressed: onShare,
                      icon: const Icon(Icons.share_outlined, size: 18),
                      color: AppTheme.textHint,
                      splashRadius: 20,
                      tooltip: 'Bagikan',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    if (item.photoPath != null && item.photoPath!.isNotEmpty) {
      final file = File(item.photoPath!);
      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.file(
            file,
            width: 44,
            height: 44,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _placeholderIcon(),
          ),
        );
      }
    }
    return _placeholderIcon();
  }

  Widget _placeholderIcon() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.inventory_2_outlined,
        size: 22,
        color: AppTheme.textHint,
      ),
    );
  }
}
