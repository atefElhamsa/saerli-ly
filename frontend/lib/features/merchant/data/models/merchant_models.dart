import '../../../../core/config/app_config.dart';
import '../../../auth/data/models/user_model.dart';
import '../../domain/entities/merchant_profile_entity.dart';

class MerchantDashboardModel extends MerchantDashboardEntity {
  const MerchantDashboardModel({
    required super.merchant,
    required super.isSetupComplete,
    required super.subscriptionActive,
    required super.daysLeft,
    required super.productsCount,
    required super.expiredProductsCount,
    required super.adminContact,
  });

  factory MerchantDashboardModel.fromJson(Map<String, dynamic> json) {
    final merchantJson = json['merchant'] as Map<String, dynamic>?;
    final contactJson = json['adminContact'] as Map<String, dynamic>? ?? {};

    return MerchantDashboardModel(
      merchant: merchantJson != null
          ? MerchantSummaryModel.fromJson(merchantJson)
          : null,
      isSetupComplete: json['isSetupComplete'] as bool? ?? false,
      subscriptionActive: json['subscriptionActive'] as bool? ?? false,
      daysLeft: (json['daysLeft'] as num?)?.toInt() ?? 0,
      productsCount: (json['productsCount'] as num?)?.toInt() ?? 0,
      expiredProductsCount:
          (json['expiredProductsCount'] as num?)?.toInt() ?? 0,
      adminContact: AdminContactEntity(
        phone: (contactJson['phone'] as String?) ?? AppConfig.defaultAdminPhone,
        whatsapp: (contactJson['whatsapp'] as String?) ??
            AppConfig.defaultAdminWhatsapp,
      ),
    );
  }
}

class MerchantProductModel extends MerchantProductEntity {
  const MerchantProductModel({
    required super.id,
    required super.categoryId,
    required super.categoryName,
    required super.name,
    required super.price,
    required super.unit,
    required super.expiryDate,
    required super.isExpired,
    super.imageUrl,
    super.description,
  });

  factory MerchantProductModel.fromJson(Map<String, dynamic> json) {
    final cat = json['category'] as Map<String, dynamic>? ?? {};
    return MerchantProductModel(
      id: (json['id'] as num).toInt(),
      categoryId: (json['categoryId'] as num?)?.toInt() ??
          (cat['id'] as num?)?.toInt() ??
          0,
      categoryName: (cat['name'] as String?) ?? '',
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      unit: json['unit'] as String,
      expiryDate: json['expiryDate'] as String,
      isExpired: json['isExpired'] as bool? ?? false,
      imageUrl: json['imageUrl'] as String?,
      description: json['description'] as String?,
    );
  }
}
