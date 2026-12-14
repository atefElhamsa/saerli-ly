import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/storage/local_cache.dart';
import '../../domain/repositories/citizen_repository.dart';
import 'citizen_search_state.dart';

class CitizenSearchCubit extends Cubit<CitizenSearchState> {
  final CitizenRepository _repository;
  final LocalCache _localCache;

  CitizenSearchCubit(this._repository, this._localCache)
      : super(
          CitizenSearchState(
            recentSearches: _localCache.getRecentSearches(),
          ),
        );

  Future<void> initialize({double? lat, double? lng}) async {
    emit(
      state.copyWith(
        status: CitizenLoadStatus.loading,
        userLat: lat ?? state.userLat,
        userLng: lng ?? state.userLng,
        hasAskedLocation: true,
        clearError: true,
      ),
    );

    final categoriesRes = await _repository.getCategories();
    final categories = categoriesRes.fold((_) => state.categories, (c) => c);
    emit(state.copyWith(categories: categories));

    await search(saveToHistory: false);
  }

  void setCoordinates(double? lat, double? lng) {
    emit(
      state.copyWith(
        userLat: lat,
        userLng: lng,
        hasAskedLocation: true,
      ),
    );
    search(saveToHistory: false);
  }

  Future<void> search({
    String? query,
    int? categoryId,
    bool clearCategory = false,
    double? maxDistanceKm,
    bool clearMaxDistance = false,
    ProductSortOption? sort,
    bool saveToHistory = true,
  }) async {
    final nextQuery = query ?? state.query;
    final nextCat = clearCategory ? null : (categoryId ?? state.selectedCategoryId);
    final nextMaxDist =
        clearMaxDistance ? null : (maxDistanceKm ?? state.maxDistanceKm);
    final nextSort = sort ?? state.sort;

    if (saveToHistory && nextQuery.trim().isNotEmpty) {
      await _localCache.addRecentSearch(nextQuery);
    }

    emit(
      state.copyWith(
        status: CitizenLoadStatus.loading,
        query: nextQuery,
        selectedCategoryId: nextCat,
        clearCategory: clearCategory,
        maxDistanceKm: nextMaxDist,
        clearMaxDistance: clearMaxDistance,
        sort: nextSort,
        recentSearches: _localCache.getRecentSearches(),
        page: 1,
        clearError: true,
      ),
    );

    final result = await _repository.searchProducts(
      query: nextQuery,
      categoryId: nextCat,
      lat: state.userLat,
      lng: state.userLng,
      maxDistanceKm: nextMaxDist,
      sort: nextSort,
      page: 1,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CitizenLoadStatus.error,
          errorMessage: failure.message,
          isFromOfflineCache: false,
        ),
      ),
      (data) => emit(
        state.copyWith(
          status: CitizenLoadStatus.loaded,
          products: data.items,
          page: data.page,
          totalPages: data.totalPages,
          isFromOfflineCache: data.isFromOfflineCache,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;
    emit(state.copyWith(isLoadingMore: true));

    final nextPage = state.page + 1;
    final result = await _repository.searchProducts(
      query: state.query,
      categoryId: state.selectedCategoryId,
      lat: state.userLat,
      lng: state.userLng,
      maxDistanceKm: state.maxDistanceKm,
      sort: state.sort,
      page: nextPage,
    );

    result.fold(
      (_) => emit(state.copyWith(isLoadingMore: false)),
      (data) => emit(
        state.copyWith(
          products: [...state.products, ...data.items],
          page: data.page,
          totalPages: data.totalPages,
          isLoadingMore: false,
        ),
      ),
    );
  }

  Future<void> clearRecentSearches() async {
    await _localCache.clearRecentSearches();
    emit(state.copyWith(recentSearches: const []));
  }
}
