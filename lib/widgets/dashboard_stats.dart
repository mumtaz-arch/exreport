import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/item_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';


/// Horizontal scrollable dashboard stats bar.
class DashboardStats extends StatelessWidget {
  const DashboardStats({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ItemProvider>(
      builder: (context, provider, _) {
        final stats = provider.stats;
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _StatCard(
                  icon: Icons.inventory_2_outlined,
                  label: AppConstants.labelTotalItems,
                  value: stats['total'] ?? 0,
                  color: AppTheme.primaryBlue,
                  bgColor: AppTheme.primaryLight,
                ),
                const SizedBox(width: 10),
                _StatCard(
                  icon: Icons.check_circle_outline,
                  label: AppConstants.labelSafe,
                  value: stats['safe'] ?? 0,
                  color: AppTheme.statusSafe,
                  bgColor: AppTheme.statusSafeLight,
                ),
                const SizedBox(width: 10),
                _StatCard(
                  icon: Icons.warning_amber_rounded,
                  label: AppConstants.labelWarning,
                  value: stats['warning'] ?? 0,
                  color: AppTheme.statusWarning,
                  bgColor: AppTheme.statusWarningLight,
                ),
                const SizedBox(width: 10),
                _StatCard(
                  icon: Icons.error_outline,
                  label: AppConstants.labelExpired,
                  value: stats['expired'] ?? 0,
                  color: AppTheme.statusExpired,
                  bgColor: AppTheme.statusExpiredLight,
                ),
                const SizedBox(width: 10),
                _StatCard(
                  icon: Icons.sell_outlined,
                  label: AppConstants.labelSold,
                  value: stats['sold'] ?? 0,
                  color: AppTheme.statusSold,
                  bgColor: AppTheme.statusSoldLight,
                ),
                const SizedBox(width: 10),
                _StatCard(
                  icon: Icons.assignment_return_outlined,
                  label: AppConstants.labelReturned,
                  value: stats['returned'] ?? 0,
                  color: AppTheme.statusReturned,
                  bgColor: AppTheme.statusReturnedLight,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final Color color;
  final Color bgColor;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const Spacer(),
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color.withValues(alpha: 0.8),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
