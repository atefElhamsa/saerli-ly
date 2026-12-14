import '../../../../core/error/failures.dart';
import '../../../../core/network/dio_client.dart';
import '../../../citizen/data/models/product_model.dart';
import '../../../citizen/domain/entities/category_entity.dart';
import '../../domain/entities/admin_entities.dart';
import '../../domain/repositories/admin_repository.dart';
import '../models/admin_models.dart';

class AdminRepositoryImpl implements AdminRepository {
  final DioClient _client;

  AdminRepositoryImpl(this._client);

  @override
  Future<Either<Failure, AdminStatsEntity>> getStats() async {
    try {
      final res = await _client.dio.get('/admin/stats');
      return Right(
        AdminStatsModel.fromJson(res.data['data'] as Map<String, dynamic>),
      );
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, List<AdminMerchantEntity>>> getMerchants({
    String? search,
    AdminMerchantFilter status = AdminMerchantFilter.all,
    int page = 1,
  }) async {
    try {
      final statusStr = switch (status) {
        AdminMerchantFilter.all => 'all',
        AdminMerchantFilter.active => 'active',
        AdminMerchantFilter.expired => 'expired',
      };
      final res = await _client.dio.get(
        '/admin/merchants',
        queryParameters: {
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
          'status': statusStr,
          'page': page,
          'limit': 50,
        },
      );
      final items = (res.data['data'] as List<dynamic>)
          .map((e) => AdminMerchantModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return Right(items);
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, AdminMerchantEntity>> getMerchantDetails(int id) async {
    try {
      final res = await _client.dio.get('/admin/merchants/$id');
      return Right(
        AdminMerchantModel.fromJson(res.data['data'] as Map<String, dynamic>),
      );
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, void>> activateMerchant(
    int id, {
    required int days,
    String? note,
    bool renew = false,
  }) async {
    try {
      await _client.dio.post(
        '/admin/merchants/$id/activate',
        data: {
          'days': days,
          if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
          'renew': renew,
        },
      );
      return const Right(null);
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, void>> deactivateMerchant(int id) async {
    try {
      await _client.dio.post('/admin/merchants/$id/deactivate');
      return const Right(null);
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories() async {
    try {
      final res = await _client.dio.get('/admin/categories');
      final list = (res.data['data'] as List<dynamic>)
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return Right(list);
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, CategoryEntity>> createCategory(String name) async {
    try {
      final res = await _client.dio.post(
        '/admin/categories',
        data: {'name': name},
      );
      return Right(
        CategoryModel.fromJson(res.data['data'] as Map<String, dynamic>),
      );
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, CategoryEntity>> updateCategory(
    int id,
    String name,
  ) async {
    try {
      final res = await _client.dio.patch(
        '/admin/categories/$id',
        data: {'name': name},
      );
      return Right(
        CategoryModel.fromJson(res.data['data'] as Map<String, dynamic>),
      );
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCategory(int id) async {
    try {
      await _client.dio.delete('/admin/categories/$id');
      return const Right(null);
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }
}
