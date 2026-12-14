import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/merchant_profile_entity.dart';
import '../../domain/repositories/merchant_repository.dart';
import '../models/merchant_models.dart';

class MerchantRepositoryImpl implements MerchantRepository {
  final DioClient _client;

  MerchantRepositoryImpl(this._client);

  @override
  Future<Either<Failure, MerchantDashboardEntity>> getMerchantDashboard() async {
    try {
      final res = await _client.dio.get('/merchant/me');
      return Right(
        MerchantDashboardModel.fromJson(
          res.data['data'] as Map<String, dynamic>,
        ),
      );
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, MerchantSummaryEntity>> saveShopInfo({
    required String shopName,
    required String city,
    required String address,
    required double lat,
    required double lng,
  }) async {
    try {
      final res = await _client.dio.patch(
        '/merchant/me',
        data: {
          'shopName': shopName,
          'city': city,
          'address': address,
          'lat': lat,
          'lng': lng,
        },
      );
      return Right(
        MerchantSummaryModel.fromJson(res.data['data'] as Map<String, dynamic>),
      );
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, List<MerchantProductEntity>>> getMyProducts({
    String? search,
    int page = 1,
  }) async {
    try {
      final res = await _client.dio.get(
        '/merchant/products',
        queryParameters: {
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
          'page': page,
          'limit': 50,
        },
      );
      final items = (res.data['data'] as List<dynamic>)
          .map((e) => MerchantProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return Right(items);
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, String>> uploadImage(XFile file) async {
    try {
      final bytes = await file.readAsBytes();
      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(
          bytes,
          filename: file.name.isNotEmpty ? file.name : 'product.jpg',
        ),
      });
      final res = await _client.dio.post(
        '/upload/image',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return Right(res.data['data']['imageUrl'] as String);
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, MerchantProductEntity>> createProduct({
    required String name,
    required double price,
    required String unit,
    required int categoryId,
    required String expiryDate,
    String? imageUrl,
    String? description,
  }) async {
    try {
      final res = await _client.dio.post(
        '/merchant/products',
        data: {
          'name': name,
          'price': price,
          'unit': unit,
          'categoryId': categoryId,
          'expiryDate': expiryDate,
          if (imageUrl != null && imageUrl.isNotEmpty) 'imageUrl': imageUrl,
          if (description != null && description.isNotEmpty)
            'description': description,
        },
      );
      return Right(
        MerchantProductModel.fromJson(res.data['data'] as Map<String, dynamic>),
      );
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, MerchantProductEntity>> updateProduct(
    int id, {
    required String name,
    required double price,
    required String unit,
    required int categoryId,
    required String expiryDate,
    String? imageUrl,
    String? description,
  }) async {
    try {
      final res = await _client.dio.patch(
        '/merchant/products/$id',
        data: {
          'name': name,
          'price': price,
          'unit': unit,
          'categoryId': categoryId,
          'expiryDate': expiryDate,
          'imageUrl': imageUrl,
          'description': description,
        },
      );
      return Right(
        MerchantProductModel.fromJson(res.data['data'] as Map<String, dynamic>),
      );
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProduct(int id) async {
    try {
      await _client.dio.delete('/merchant/products/$id');
      return const Right(null);
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }
}
