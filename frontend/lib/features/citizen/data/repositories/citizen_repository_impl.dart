import '../../../../core/error/failures.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/local_cache.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/citizen_repository.dart';
import '../models/product_model.dart';

class CitizenRepositoryImpl implements CitizenRepository {
  final DioClient _client;
  final LocalCache _localCache;

  CitizenRepositoryImpl(this._client, this._localCache);

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories() async {
    try {
      final res = await _client.dio.get('/categories');
      final list = (res.data['data'] as List<dynamic>)
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return Right(list);
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, SearchProductsResult>> searchProducts({
    String? query,
    int? categoryId,
    double? lat,
    double? lng,
    double? maxDistanceKm,
    ProductSortOption sort = ProductSortOption.priceAsc,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final sortStr = switch (sort) {
        ProductSortOption.priceAsc => 'price_asc',
        ProductSortOption.priceDesc => 'price_desc',
        ProductSortOption.distanceAsc => 'distance_asc',
      };

      final res = await _client.dio.get(
        '/products/search',
        queryParameters: {
          if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
          'category': ?categoryId,
          if (lat != null && lng != null) ...{'lat': lat, 'lng': lng},
          if (lat != null && lng != null && maxDistanceKm != null)
            'maxDistance': maxDistanceKm,
          'sort': sortStr,
          'page': page,
          'limit': limit,
        },
      );

      final rawItems = res.data['data'] as List<dynamic>;
      final models = rawItems
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();

      if (page == 1 && models.isNotEmpty) {
        await _localCache.cacheLastSearchResults(
          models.map((m) => m.toJson()).toList(),
        );
      }

      final meta = res.data['meta'] as Map<String, dynamic>? ?? {};
      return Right(
        SearchProductsResult(
          items: models,
          page: (meta['page'] as num?)?.toInt() ?? page,
          totalPages: (meta['totalPages'] as num?)?.toInt() ?? 1,
          total: (meta['total'] as num?)?.toInt() ?? models.length,
        ),
      );
    } catch (e) {
      final failure = DioClient.mapDioError(e);
      if (failure is NetworkFailure && page == 1) {
        final cached = _localCache.getCachedSearchResults();
        if (cached.isNotEmpty) {
          return Right(
            SearchProductsResult(
              items: cached.map(ProductModel.fromJson).toList(),
              page: 1,
              totalPages: 1,
              total: cached.length,
              isFromOfflineCache: true,
            ),
          );
        }
      }
      return Left(failure);
    }
  }

  @override
  Future<Either<Failure, ProductEntity>> getProductById(
    int id, {
    double? lat,
    double? lng,
  }) async {
    try {
      final res = await _client.dio.get(
        '/products/$id',
        queryParameters: {
          if (lat != null && lng != null) ...{'lat': lat, 'lng': lng},
        },
      );
      return Right(
        ProductModel.fromJson(res.data['data'] as Map<String, dynamic>),
      );
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }
}
