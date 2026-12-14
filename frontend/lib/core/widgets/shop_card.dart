import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/formatters.dart';

/// بطاقة معلومات المتجر القابلة لإعادة الاستخدام
class ShopCard extends StatelessWidget {
  final String shopName;
  final String city;
  final String address;
  final double? distanceKm;
  final Widget? trailing;
  final VoidCallback? onTap;

  const ShopCard({
    super.key,
    required this.shopName,
    required this.city,
    required this.address,
    this.distanceKm,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppSpacing.borderRadiusLg,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: AppSpacing.borderRadiusMd,
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(shopName, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '$city - $address',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    if (distanceKm != null) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        AppFormatters.formatDistance(distanceKm!),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
