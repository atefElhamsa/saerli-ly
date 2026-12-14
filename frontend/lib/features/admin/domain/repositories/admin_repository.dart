import '../../../../core/error/failures.dart';
import '../../../citizen/domain/entities/category_entity.dart';
import '../entities/admin_entities.dart';

enum AdminMerchantFilter { all, active, expired }

abstract class AdminRepository {
  Future<Either<Failure, AdminStatsEntity>> getStats();

  Future<Either<Failure, List<AdminMerchantEntity>>> getMerchants({
    String? search,
    AdminMerchantFilter status = AdminMerchantFilter.all,
    int page = 1,
  });

  Future<Either<Failure, AdminMerchantEntity>> getMerchantDetails(int id);

  Future<Either<Failure, void>> activateMerchant(
    int id, {
    required int days,
    String? note,
    bool renew = false,
  });

  Future<Either<Failure, void>> deactivateMerchant(int id);

  Future<Either<Failure, List<CategoryEntity>>> getCategories();
  Future<Either<Failure, CategoryEntity>> createCategory(String name);
  Future<Either<Failure, CategoryEntity>> updateCategory(int id, String name);
  Future<Either<Failure, void>> deleteCategory(int id);
}
