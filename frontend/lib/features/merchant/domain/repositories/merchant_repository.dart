import 'package:image_picker/image_picker.dart';
import '../../../../core/error/failures.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../entities/merchant_profile_entity.dart';

abstract class MerchantRepository {
  Future<Either<Failure, MerchantDashboardEntity>> getMerchantDashboard();

  Future<Either<Failure, MerchantSummaryEntity>> saveShopInfo({
    required String shopName,
    required String city,
    required String address,
    required double lat,
    required double lng,
  });

  Future<Either<Failure, List<MerchantProductEntity>>> getMyProducts({
    String? search,
    int page = 1,
  });

  Future<Either<Failure, String>> uploadImage(XFile file);

  Future<Either<Failure, MerchantProductEntity>> createProduct({
    required String name,
    required double price,
    required String unit,
    required int categoryId,
    required String expiryDate,
    String? imageUrl,
    String? description,
  });

  Future<Either<Failure, MerchantProductEntity>> updateProduct(
    int id, {
    required String name,
    required double price,
    required String unit,
    required int categoryId,
    required String expiryDate,
    String? imageUrl,
    String? description,
  });

  Future<Either<Failure, void>> deleteProduct(int id);
}
