import '../../domain/entities/user_entity.dart';

class MerchantSummaryModel extends MerchantSummaryEntity {
  const MerchantSummaryModel({
    required super.id,
    required super.shopName,
    required super.city,
    required super.address,
    required super.lat,
    required super.lng,
    required super.isActive,
    required super.subscriptionEnd,
    required super.daysLeft,
  });

  factory MerchantSummaryModel.fromJson(Map<String, dynamic> json) {
    return MerchantSummaryModel(
      id: (json['id'] as num).toInt(),
      shopName: json['shopName'] as String,
      city: json['city'] as String,
      address: json['address'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      isActive: json['isActive'] as bool? ?? false,
      subscriptionEnd: json['subscriptionEnd'] as String?,
      daysLeft: (json['daysLeft'] as num?)?.toInt() ?? 0,
    );
  }
}

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.phone,
    super.role,
    super.merchant,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final roleStr = json['role'] as String?;
    UserRole? parsedRole;
    if (roleStr == 'citizen') parsedRole = UserRole.citizen;
    if (roleStr == 'merchant') parsedRole = UserRole.merchant;
    if (roleStr == 'admin') parsedRole = UserRole.admin;

    final merchantJson = json['merchant'] as Map<String, dynamic>?;

    return UserModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      phone: json['phone'] as String,
      role: parsedRole,
      merchant: merchantJson != null
          ? MerchantSummaryModel.fromJson(merchantJson)
          : null,
    );
  }
}
