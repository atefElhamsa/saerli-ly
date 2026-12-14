import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback_dialog.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/saerli_logo.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../citizen/domain/entities/category_entity.dart';
import '../../domain/entities/admin_entities.dart';
import '../../domain/repositories/admin_repository.dart';
import '../cubit/admin_cubit.dart';
import '../cubit/admin_state.dart';
import 'admin_merchant_details_dialog.dart';

class AdminShellScreen extends StatefulWidget {
  const AdminShellScreen({super.key});

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminCubit>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = !ResponsiveContainer.isMobile(context);

    final pages = [
      const _StatsView(),
      const _MerchantsView(),
      const _CategoriesView(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SaerliLogo(size: 30, showWordmark: false),
            SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                AppStrings.adminPanelTitle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: AppStrings.retry,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => context.read<AdminCubit>().loadAll(),
          ),
          IconButton(
            tooltip: AppStrings.logout,
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => context.read<AuthCubit>().logout(),
          ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _tabIndex,
              onDestinationSelected: (i) => setState(() => _tabIndex = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.analytics_outlined),
                  label: AppStrings.adminDashboard,
                ),
                NavigationDestination(
                  icon: Icon(Icons.storefront_outlined),
                  label: AppStrings.adminMerchants,
                ),
                NavigationDestination(
                  icon: Icon(Icons.category_outlined),
                  label: AppStrings.adminCategories,
                ),
              ],
            ),
      body: BlocConsumer<AdminCubit, AdminState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            final msg = state.errorMessage!;
            context.read<AdminCubit>().clearError();
            AppFeedbackDialog.showError(context, msg);
          }
        },
        builder: (context, state) {
          if (state.status == AdminLoadStatus.loading && state.stats == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == AdminLoadStatus.error && state.stats == null) {
            return AppErrorView(
              message: state.errorMessage ?? AppStrings.errUnexpected,
              onRetry: () => context.read<AdminCubit>().loadAll(),
            );
          }

          return Row(
            children: [
              if (isWide)
                NavigationRail(
                  selectedIndex: _tabIndex,
                  onDestinationSelected: (i) => setState(() => _tabIndex = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.analytics_outlined),
                      label: Text(AppStrings.adminDashboard),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.storefront_outlined),
                      label: Text(AppStrings.adminMerchants),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.category_outlined),
                      label: Text(AppStrings.adminCategories),
                    ),
                  ],
                ),
              Expanded(child: pages[_tabIndex]),
            ],
          );
        },
      ),
    );
  }
}

class _StatsView extends StatelessWidget {
  const _StatsView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final s = state.stats;
        if (s == null) return const SizedBox.shrink();

        final cards = [
          _KpiCard(
            label: AppStrings.statTotalMerchants,
            value: '${s.totalMerchants}',
            icon: Icons.storefront_rounded,
            color: AppColors.primary,
          ),
          _KpiCard(
            label: AppStrings.statActiveMerchants,
            value: '${s.activeMerchants}',
            icon: Icons.verified_rounded,
            color: AppColors.success,
          ),
          _KpiCard(
            label: AppStrings.statExpiringSoon,
            value: '${s.expiringWithin7Days}',
            icon: Icons.schedule_rounded,
            color: AppColors.accent,
          ),
          _KpiCard(
            label: AppStrings.statTotalProducts,
            value: '${s.totalProducts}',
            icon: Icons.inventory_2_rounded,
            color: AppColors.info,
          ),
          _KpiCard(
            label: AppStrings.statTotalCitizens,
            value: '${s.totalCitizens}',
            icon: Icons.people_alt_rounded,
            color: AppColors.primaryDark,
          ),
        ];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.adminDashboard,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.md),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact = constraints.maxWidth < 540;
                    final cols = constraints.maxWidth > 900 ? 3 : 2;
                    return GridView.count(
                      crossAxisCount: cols,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: AppSpacing.sm,
                      mainAxisSpacing: AppSpacing.sm,
                      childAspectRatio: isCompact ? 1.25 : 2.2,
                      children: cards,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 230;
          if (isCompact) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: AppSpacing.borderRadiusMd,
                        ),
                        child: Icon(icon, color: color, size: 22),
                      ),
                      Text(
                        value,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                      ),
                    ],
                  ),
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: AppSpacing.borderRadiusMd,
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        value,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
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

class _MerchantsView extends StatefulWidget {
  const _MerchantsView();

  @override
  State<_MerchantsView> createState() => _MerchantsViewState();
}

class _MerchantsViewState extends State<_MerchantsView> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        return ResponsiveContainer(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 320,
                    child: TextField(
                      controller: _searchCtrl,
                      onSubmitted: (v) =>
                          context.read<AdminCubit>().fetchMerchants(search: v),
                      decoration: InputDecoration(
                        hintText: 'ابحث باسم المتجر أو المالك أو الهاتف...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.arrow_forward_rounded),
                          onPressed: () => context
                              .read<AdminCubit>()
                              .fetchMerchants(search: _searchCtrl.text),
                        ),
                      ),
                    ),
                  ),
                  ChoiceChip(
                    label: const Text(AppStrings.filterAll),
                    selected: state.filter == AdminMerchantFilter.all,
                    onSelected: (_) => context
                        .read<AdminCubit>()
                        .fetchMerchants(filter: AdminMerchantFilter.all),
                  ),
                  ChoiceChip(
                    label: const Text(AppStrings.filterActive),
                    selected: state.filter == AdminMerchantFilter.active,
                    onSelected: (_) => context
                        .read<AdminCubit>()
                        .fetchMerchants(filter: AdminMerchantFilter.active),
                  ),
                  ChoiceChip(
                    label: const Text(AppStrings.filterExpired),
                    selected: state.filter == AdminMerchantFilter.expired,
                    onSelected: (_) => context
                        .read<AdminCubit>()
                        .fetchMerchants(filter: AdminMerchantFilter.expired),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: state.merchants.isEmpty
                    ? const AppEmptyView(
                        icon: Icons.store_mall_directory_outlined,
                        title: 'لا يوجد تجار مطابقون',
                      )
                    : ListView.separated(
                        itemCount: state.merchants.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, i) {
                          final m = state.merchants[i];
                          return _AdminMerchantRow(
                            merchant: m,
                            onOpenDetails: () => showDialog(
                              context: context,
                              builder: (_) => BlocProvider.value(
                                value: context.read<AdminCubit>(),
                                child: AdminMerchantDetailsDialog(
                                  merchantId: m.id,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AdminMerchantRow extends StatelessWidget {
  final AdminMerchantEntity merchant;
  final VoidCallback onOpenDetails;

  const _AdminMerchantRow({
    required this.merchant,
    required this.onOpenDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onOpenDetails,
        leading: CircleAvatar(
          backgroundColor: merchant.isActive
              ? AppColors.primaryLight
              : AppColors.errorLight,
          child: Icon(
            merchant.isActive ? Icons.verified_rounded : Icons.block_rounded,
            color: merchant.isActive ? AppColors.primary : AppColors.error,
          ),
        ),
        title: Text(merchant.shopName),
        subtitle: Text(
          '${merchant.owner.name} • ${merchant.owner.phone} • ${merchant.city} (${merchant.productsCount} منتج)',
        ),
        trailing: Wrap(
          spacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Chip(
              backgroundColor: merchant.isActive
                  ? AppColors.primaryLight
                  : AppColors.errorLight,
              label: Text(
                merchant.isActive
                    ? '${merchant.daysLeft} ${AppStrings.dayUnit}'
                    : AppStrings.filterExpired,
              ),
            ),
            const Icon(Icons.chevron_left_rounded),
          ],
        ),
      ),
    );
  }
}

class _CategoriesView extends StatelessWidget {
  const _CategoriesView();

  Future<void> _showCategoryDialog(
    BuildContext context, {
    CategoryEntity? existing,
  }) async {
    final ctrl = TextEditingController(text: existing?.name ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          existing == null ? AppStrings.addCategory : AppStrings.editCategory,
        ),
        content: AppTextField(
          controller: ctrl,
          label: AppStrings.categoryName,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
    if (saved == true && context.mounted && ctrl.text.trim().length >= 2) {
      await context.read<AdminCubit>().saveCategory(
            id: existing?.id,
            name: ctrl.text.trim(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        return ResponsiveContainer(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.adminCategories,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  AppButton(
                    label: AppStrings.addCategory,
                    icon: Icons.add_rounded,
                    width: 180,
                    onPressed: () => _showCategoryDialog(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: ListView.separated(
                  itemCount: state.categories.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.xs),
                  itemBuilder: (context, i) {
                    final cat = state.categories[i];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.category_outlined,
                            color: AppColors.primary),
                        title: Text(cat.name),
                        subtitle: Text(
                          '${AppStrings.productsCountLabel}: ${cat.productsCount ?? 0}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () =>
                                  _showCategoryDialog(context, existing: cat),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded,
                                  color: AppColors.error),
                              onPressed: () => context
                                  .read<AdminCubit>()
                                  .deleteCategory(cat.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
