import '../../../../core/error/failures.dart';
import '../entities/category_entity.dart';
import '../entities/product_entity.dart';

enum ProductSortOption { priceAsc, priceDesc, distanceAsc }

class SearchProductsResult {
  final List<ProductEntity> items;
  final int page;
  final int totalPages;
  final int total;
  final bool isFromOfflineCache;

  const SearchProductsResult({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.total,
    this.isFromOfflineCache = false,
  });
}

abstract class CitizenRepository {
  Future<Either<Failure, List<CategoryEntity>>> getCategories();

  Future<Either<Failure, SearchProductsResult>> searchProducts({
    String? query,
    int? categoryId,
    double? lat,
    double? lng,
    double? maxDistanceKm,
    ProductSortOption sort = ProductSortOption.priceAsc,
    int page = 1,
    int limit = 20,
  });

  Future<Either<Failure, ProductEntity>> getProductById(
    int id, {
    double? lat,
    double? lng,
  });
}
