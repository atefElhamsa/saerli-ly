import '../../domain/entities/admin_entities.dart';

class AdminStatsModel extends AdminStatsEntity {
  const AdminStatsModel({
    required super.totalMerchants,
    required super.activeMerchants,
    required super.expiringWithin7Days,
    required super.totalProducts,
    required super.totalCitizens,
  });

  factory AdminStatsModel.fromJson(Map<String, dynamic> json) {
    return AdminStatsModel(
      totalMerchants: (json['totalMerchants'] as num?)?.toInt() ?? 0,
      activeMerchants: (json['activeMerchants'] as num?)?.toInt() ?? 0,
      expiringWithin7Days: (json['expiringWithin7Days'] as num?)?.toInt() ?? 0,
      totalProducts: (json['totalProducts'] as num?)?.toInt() ?? 0,
      totalCitizens: (json['totalCitizens'] as num?)?.toInt() ?? 0,
    );
  }
}

class AdminMerchantModel extends AdminMerchantEntity {
  const AdminMerchantModel({
    required super.id,
    required super.shopName,
    required super.city,
    required super.address,
    required super.isActive,
    required super.subscriptionEnd,
    required super.daysLeft,
    required super.productsCount,
    required super.owner,
    super.subscriptions,
  });

  factory AdminMerchantModel.fromJson(Map<String, dynamic> json) {
    final ownerJson = json['owner'] as Map<String, dynamic>? ?? {};
    final subsList = (json['subscriptions'] as List<dynamic>?) ?? [];

    return AdminMerchantModel(
      id: (json['id'] as num).toInt(),
      shopName: json['shopName'] as String,
      city: json['city'] as String,
      address: json['address'] as String,
      isActive: json['isActive'] as bool? ?? false,
      subscriptionEnd: json['subscriptionEnd'] as String?,
      daysLeft: (json['daysLeft'] as num?)?.toInt() ?? 0,
      productsCount: (json['productsCount'] as num?)?.toInt() ?? 0,
      owner: AdminMerchantOwnerEntity(
        id: (ownerJson['id'] as num?)?.toInt() ?? 0,
        name: (ownerJson['name'] as String?) ?? '',
        phone: (ownerJson['phone'] as String?) ?? '',
      ),
      subscriptions: subsList.map((e) {
        final s = e as Map<String, dynamic>;
        final actBy = s['activatedBy'] as Map<String, dynamic>? ?? {};
        return SubscriptionLogEntity(
          id: (s['id'] as num).toInt(),
          startsAt: s['startsAt'] as String,
          endsAt: s['endsAt'] as String,
          note: s['note'] as String?,
          createdAt: s['createdAt'] as String,
          activatedByName: (actBy['name'] as String?) ?? '',
        );
      }).toList(),
    );
  }
}
