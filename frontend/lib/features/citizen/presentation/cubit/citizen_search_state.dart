import 'package:equatable/equatable.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/citizen_repository.dart';

enum CitizenLoadStatus { initial, loading, loaded, error }

class CitizenSearchState extends Equatable {
  final CitizenLoadStatus status;
  final List<CategoryEntity> categories;
  final List<ProductEntity> products;
  final List<String> recentSearches;
  final String query;
  final int? selectedCategoryId;
  final double? maxDistanceKm;
  final ProductSortOption sort;
  final double? userLat;
  final double? userLng;
  final bool hasAskedLocation;
  final bool isLoadingMore;
  final int page;
  final int totalPages;
  final bool isFromOfflineCache;
  final String? errorMessage;

  const CitizenSearchState({
    this.status = CitizenLoadStatus.initial,
    this.categories = const [],
    this.products = const [],
    this.recentSearches = const [],
    this.query = '',
    this.selectedCategoryId,
    this.maxDistanceKm,
    this.sort = ProductSortOption.priceAsc,
    this.userLat,
    this.userLng,
    this.hasAskedLocation = false,
    this.isLoadingMore = false,
    this.page = 1,
    this.totalPages = 1,
    this.isFromOfflineCache = false,
    this.errorMessage,
  });

  bool get hasLocation => userLat != null && userLng != null;
  bool get hasMore => page < totalPages;

  CitizenSearchState copyWith({
    CitizenLoadStatus? status,
    List<CategoryEntity>? categories,
    List<ProductEntity>? products,
    List<String>? recentSearches,
    String? query,
    int? selectedCategoryId,
    bool clearCategory = false,
    double? maxDistanceKm,
    bool clearMaxDistance = false,
    ProductSortOption? sort,
    double? userLat,
    double? userLng,
    bool? hasAskedLocation,
    bool? isLoadingMore,
    int? page,
    int? totalPages,
    bool? isFromOfflineCache,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CitizenSearchState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      products: products ?? this.products,
      recentSearches: recentSearches ?? this.recentSearches,
      query: query ?? this.query,
      selectedCategoryId:
          clearCategory ? null : (selectedCategoryId ?? this.selectedCategoryId),
      maxDistanceKm:
          clearMaxDistance ? null : (maxDistanceKm ?? this.maxDistanceKm),
      sort: sort ?? this.sort,
      userLat: userLat ?? this.userLat,
      userLng: userLng ?? this.userLng,
      hasAskedLocation: hasAskedLocation ?? this.hasAskedLocation,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      isFromOfflineCache: isFromOfflineCache ?? this.isFromOfflineCache,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        categories,
        products,
        recentSearches,
        query,
        selectedCategoryId,
        maxDistanceKm,
        sort,
        userLat,
        userLng,
        hasAskedLocation,
        isLoadingMore,
        page,
        totalPages,
        isFromOfflineCache,
        errorMessage,
      ];
}
