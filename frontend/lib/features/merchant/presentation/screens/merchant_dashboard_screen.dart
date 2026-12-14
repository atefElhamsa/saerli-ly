import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback_dialog.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/merchant_profile_entity.dart';
import '../cubit/merchant_cubit.dart';
import '../cubit/merchant_state.dart';

class MerchantDashboardScreen extends StatefulWidget {
  const MerchantDashboardScreen({super.key});

  @override
  State<MerchantDashboardScreen> createState() =>
      _MerchantDashboardScreenState();
}

class _MerchantDashboardScreenState extends State<MerchantDashboardScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MerchantCubit>().loadDashboard();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(MerchantProductEntity product) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.delete),
        content: const Text(AppStrings.deleteProductConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      final success = await context.read<MerchantCubit>().deleteProduct(product.id);
      if (success && mounted) {
        await AppFeedbackDialog.showSuccess(context, AppStrings.productDeleted);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.merchantDashboard),
        actions: [
          IconButton(
            tooltip: AppStrings.shopEditTitle,
            icon: const Icon(Icons.storefront_outlined),
            onPressed: () => context.push('/merchant/shop/edit'),
          ),
          IconButton(
            tooltip: AppStrings.profileAndSettings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      floatingActionButton: BlocBuilder<MerchantCubit, MerchantState>(
        builder: (context, state) {
          final active = state.dashboard?.subscriptionActive ?? false;
          if (!active) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: () => context.push('/merchant/product/new'),
            backgroundColor: AppColors.accent,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_rounded),
            label: const Text(AppStrings.addProduct),
          );
        },
      ),
      body: BlocConsumer<MerchantCubit, MerchantState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            final msg = state.errorMessage!;
            context.read<MerchantCubit>().clearError();
            AppFeedbackDialog.showError(context, msg);
          }
        },
        builder: (context, state) {
          if (state.status == MerchantLoadStatus.loading &&
              state.dashboard == null) {
            return const ResponsiveContainer(child: ProductListShimmer());
          }
          if (state.status == MerchantLoadStatus.error &&
              state.dashboard == null) {
            return AppErrorView(
              message: state.errorMessage ?? AppStrings.errUnexpected,
              onRetry: () => context.read<MerchantCubit>().loadDashboard(),
            );
          }

          final dash = state.dashboard;

          return RefreshIndicator(
            onRefresh: () => context.read<MerchantCubit>().loadDashboard(),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: ResponsiveContainer(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (dash != null) _SubscriptionBanner(dash: dash),
                        const SizedBox(height: AppSpacing.md),
                        if (dash != null)
                          Row(
                            children: [
                              Expanded(
                                child: _StatTile(
                                  label: AppStrings.daysLeftLabel,
                                  value: '${dash.daysLeft} ${AppStrings.dayUnit}',
                                  icon: Icons.calendar_today_rounded,
                                  color: dash.daysLeft <= 7
                                      ? AppColors.accent
                                      : AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: _StatTile(
                                  label: AppStrings.productsCountLabel,
                                  value: '${dash.productsCount}',
                                  icon: Icons.inventory_2_outlined,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: AppSpacing.md),
                        if (dash?.subscriptionActive == true)
                          AppButton(
                            label: AppStrings.addProduct,
                            icon: Icons.add_circle_outline_rounded,
                            variant: AppButtonVariant.accent,
                            onPressed: () =>
                                context.push('/merchant/product/new'),
                          ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          AppStrings.myProducts,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextField(
                          controller: _searchCtrl,
                          onChanged: (q) =>
                              context.read<MerchantCubit>().searchProducts(q),
                          decoration: const InputDecoration(
                            hintText: AppStrings.searchMyProducts,
                            prefixIcon: Icon(Icons.search_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (state.products.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppEmptyView(
                      icon: Icons.inventory_2_outlined,
                      title: AppStrings.noMerchantProducts,
                      subtitle: AppStrings.noMerchantProductsSub,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      96,
                    ),
                    sliver: SliverList.separated(
                      itemCount: state.products.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, i) {
                        final p = state.products[i];
                        return ResponsiveContainer(
                          child: _MerchantProductTile(
                            product: p,
                            onEdit: () => context.push(
                              '/merchant/product/edit/${p.id}',
                              extra: p,
                            ),
                            onDelete: () => _confirmDelete(p),
                          ).animate().fadeIn(duration: 220.ms),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SubscriptionBanner extends StatelessWidget {
  final MerchantDashboardEntity dash;

  const _SubscriptionBanner({required this.dash});

  @override
  Widget build(BuildContext context) {
    final active = dash.subscriptionActive;
    final bgColor = active ? AppColors.primary : AppColors.error;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppSpacing.borderRadiusLg,
      ),
      child: Row(
        children: [
          Icon(
            active ? Icons.verified_rounded : Icons.warning_amber_rounded,
            color: Colors.white,
            size: 36,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dash.merchant?.shopName ?? AppStrings.merchantDashboard,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  active
                      ? AppStrings.subscriptionActive
                      : AppStrings.subscriptionExpired,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: AppSpacing.borderRadiusMd,
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MerchantProductTile extends StatelessWidget {
  final MerchantProductEntity product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _MerchantProductTile({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: AppSpacing.borderRadiusMd,
              child: Container(
                width: 72,
                height: 72,
                color: AppColors.surfaceVariant,
                child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: product.imageUrl!,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => const Icon(
                          Icons.fastfood_outlined,
                          color: AppColors.primary,
                        ),
                      )
                    : const Icon(
                        Icons.fastfood_outlined,
                        color: AppColors.primary,
                      ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (product.isExpired)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.errorLight,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            AppStrings.expiredBadge,
                            style:
                                Theme.of(context).textTheme.labelMedium?.copyWith(
                                      color: AppColors.error,
                                    ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${AppFormatters.formatPrice(product.price)} / ${product.unit}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.accentDark,
                        ),
                  ),
                  Text(
                    '${AppStrings.expiryPrefix} ${AppFormatters.formatDateString(product.expiryDate)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: AppStrings.edit,
              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: AppStrings.delete,
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
