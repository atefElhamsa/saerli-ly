import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/saerli_logo.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/repositories/citizen_repository.dart';
import '../cubit/citizen_search_cubit.dart';
import '../cubit/citizen_search_state.dart';

class CitizenHomeScreen extends StatefulWidget {
  const CitizenHomeScreen({super.key});

  @override
  State<CitizenHomeScreen> createState() => _CitizenHomeScreenState();
}

class _CitizenHomeScreenState extends State<CitizenHomeScreen> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final Map<int?, GlobalKey> _categoryKeys = {};
  Timer? _debounce;

  GlobalKey _keyForCategory(int? categoryId) =>
      _categoryKeys.putIfAbsent(categoryId, () => GlobalKey());

  void _scrollCategoryToCenter(int? categoryId) {
    final targetContext = _categoryKeys[categoryId]?.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      alignment: 0.5,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _initLocationAndLoad());
  }

  Future<void> _initLocationAndLoad() async {
    final cubit = context.read<CitizenSearchCubit>();
    if (cubit.state.status != CitizenLoadStatus.initial) return;
    final coords = await sl<LocationService>().getUserLocationWithPrompt(context);
    if (!mounted) return;
    await cubit.initialize(lat: coords?.lat, lng: coords?.lng);
  }

  Future<void> _requestLocationManually() async {
    final coords = await sl<LocationService>().getUserLocationWithPrompt(
      context,
      showPromptIfDenied: true,
    );
    if (!mounted || coords == null) return;
    context.read<CitizenSearchCubit>().setCoordinates(coords.lat, coords.lng);
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      context.read<CitizenSearchCubit>().loadMore();
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      context.read<CitizenSearchCubit>().search(
            query: value,
            saveToHistory: value.trim().isNotEmpty,
          );
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SaerliLogo(size: 32, showWordmark: false),
            SizedBox(width: AppSpacing.xs),
            Text(AppStrings.appName),
          ],
        ),
        actions: [
          IconButton(
            tooltip: AppStrings.profileAndSettings,
            icon: const Icon(Icons.person_outline_rounded),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: BlocBuilder<CitizenSearchCubit, CitizenSearchState>(
        builder: (context, state) {
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => context
                .read<CitizenSearchCubit>()
                .search(saveToHistory: false),
            child: CustomScrollView(
              controller: _scrollCtrl,
              slivers: [
                SliverToBoxAdapter(
                  child: ResponsiveContainer(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.xs,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.citizenHomeTitle,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextField(
                          controller: _searchCtrl,
                          onChanged: _onSearchChanged,
                          onSubmitted: (val) => context
                              .read<CitizenSearchCubit>()
                              .search(query: val, saveToHistory: true),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: AppStrings.searchHint,
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _searchCtrl.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      context
                                          .read<CitizenSearchCubit>()
                                          .search(query: '', saveToHistory: false);
                                      setState(() {});
                                    },
                                  )
                                : null,
                          ),
                        ),
                        if (!state.hasLocation) ...[
                          const SizedBox(height: AppSpacing.xs),
                          InkWell(
                            onTap: _requestLocationManually,
                            borderRadius: AppSpacing.borderRadiusMd,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: AppSpacing.borderRadiusMd,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.my_location_rounded,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: Text(
                                      AppStrings.allowLocation,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AppColors.primaryDark,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_left_rounded,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        if (state.isFromOfflineCache) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.xs),
                            decoration: BoxDecoration(
                              color: AppColors.warningLight,
                              borderRadius: AppSpacing.borderRadiusMd,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.cloud_off_rounded,
                                  size: 18,
                                  color: AppColors.accentDark,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    AppStrings.offlineCacheNotice,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: AppColors.accentDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (state.categories.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            AppStrings.categoriesTitle,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          SizedBox(
                            height: 44,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  KeyedSubtree(
                                    key: _keyForCategory(null),
                                    child: ChoiceChip(
                                      label: const Text(AppStrings.all),
                                      selected: state.selectedCategoryId == null,
                                      onSelected: (_) {
                                        _scrollCategoryToCenter(null);
                                        context
                                            .read<CitizenSearchCubit>()
                                            .search(
                                              clearCategory: true,
                                              saveToHistory: false,
                                            );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  ...state.categories.map(
                                    (cat) => Padding(
                                      padding: const EdgeInsetsDirectional.only(
                                        end: AppSpacing.xs,
                                      ),
                                      child: KeyedSubtree(
                                        key: _keyForCategory(cat.id),
                                        child: ChoiceChip(
                                          label: Text(cat.name),
                                          selected:
                                              state.selectedCategoryId == cat.id,
                                          onSelected: (_) {
                                            _scrollCategoryToCenter(cat.id);
                                            context
                                                .read<CitizenSearchCubit>()
                                                .search(
                                                  categoryId: cat.id,
                                                  saveToHistory: false,
                                                );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        if (state.recentSearches.isNotEmpty &&
                            state.query.isEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppStrings.recentSearches,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              TextButton(
                                onPressed: () => context
                                    .read<CitizenSearchCubit>()
                                    .clearRecentSearches(),
                                child: const Text(AppStrings.clearRecent),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: state.recentSearches.map((term) {
                              return ActionChip(
                                avatar: const Icon(Icons.history_rounded, size: 16),
                                label: Text(term),
                                onPressed: () {
                                  _searchCtrl.text = term;
                                  context
                                      .read<CitizenSearchCubit>()
                                      .search(query: term, saveToHistory: true);
                                },
                              );
                            }).toList(),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        // Sort & Distance Filters
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _SortChip(
                                label: AppStrings.sortCheapest,
                                selected: state.sort == ProductSortOption.priceAsc,
                                onTap: () => context
                                    .read<CitizenSearchCubit>()
                                    .search(
                                      sort: ProductSortOption.priceAsc,
                                      saveToHistory: false,
                                    ),
                              ),
                              if (state.hasLocation) ...[
                                const SizedBox(width: AppSpacing.xs),
                                _SortChip(
                                  label: AppStrings.sortNearest,
                                  selected:
                                      state.sort == ProductSortOption.distanceAsc,
                                  onTap: () => context
                                      .read<CitizenSearchCubit>()
                                      .search(
                                        sort: ProductSortOption.distanceAsc,
                                        saveToHistory: false,
                                      ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                _DistanceDropdownChip(
                                  selectedKm: state.maxDistanceKm,
                                  onChanged: (km) {
                                    context.read<CitizenSearchCubit>().search(
                                          maxDistanceKm: km,
                                          clearMaxDistance: km == null,
                                          saveToHistory: false,
                                        );
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ),
                  ),
                ),
                if (state.status == CitizenLoadStatus.loading ||
                    state.status == CitizenLoadStatus.initial)
                  const SliverToBoxAdapter(
                    child: ResponsiveContainer(child: ProductListShimmer()),
                  )
                else if (state.status == CitizenLoadStatus.error)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppErrorView(
                      message: state.errorMessage ?? AppStrings.errUnexpected,
                      onRetry: () => context
                          .read<CitizenSearchCubit>()
                          .search(saveToHistory: false),
                    ),
                  )
                else if (state.products.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppEmptyView(
                      title: AppStrings.noProductsFound,
                      subtitle: AppStrings.noProductsSub,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.xl,
                    ),
                    sliver: SliverList.separated(
                      itemCount:
                          state.products.length + (state.isLoadingMore ? 1 : 0),
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        if (index >= state.products.length) {
                          return const Padding(
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final product = state.products[index];
                        return ResponsiveContainer(
                          child: ProductCard(
                            id: product.id,
                            name: product.name,
                            price: product.price,
                            unit: product.unit,
                            expiryDate: product.expiryDate,
                            shopName: product.merchant.shopName,
                            imageUrl: product.imageUrl,
                            distanceKm: product.distanceKm,
                            onTap: () => context.push(
                              '/citizen/product/${product.id}',
                              extra: product,
                            ),
                          )
                              .animate()
                              .fadeIn(
                                delay: Duration(milliseconds: (index % 6) * 40),
                                duration: 250.ms,
                              )
                              .slideY(begin: 0.06, end: 0),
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

class _SortChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _DistanceDropdownChip extends StatelessWidget {
  final double? selectedKm;
  final ValueChanged<double?> onChanged;

  const _DistanceDropdownChip({
    required this.selectedKm,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<double?>(
      onSelected: onChanged,
      itemBuilder: (_) => const [
        PopupMenuItem<double?>(value: null, child: Text(AppStrings.anyDistance)),
        PopupMenuItem<double?>(
            value: 5, child: Text('${AppStrings.withinKm} 5 ${AppStrings.kmUnit}')),
        PopupMenuItem<double?>(
            value: 10,
            child: Text('${AppStrings.withinKm} 10 ${AppStrings.kmUnit}')),
        PopupMenuItem<double?>(
            value: 20,
            child: Text('${AppStrings.withinKm} 20 ${AppStrings.kmUnit}')),
      ],
      child: Chip(
        avatar: const Icon(Icons.radar_rounded, size: 18, color: AppColors.primary),
        label: Text(
          selectedKm == null
              ? AppStrings.filterDistance
              : '${AppStrings.withinKm} ${selectedKm!.toInt()} ${AppStrings.kmUnit}',
        ),
      ),
    );
  }
}
