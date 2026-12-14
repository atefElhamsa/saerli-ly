import 'package:equatable/equatable.dart';

enum UserRole { citizen, merchant, admin }

class MerchantSummaryEntity extends Equatable {
  final int id;
  final String shopName;
  final String city;
  final String address;
  final double lat;
  final double lng;
  final bool isActive;
  final String? subscriptionEnd;
  final int daysLeft;

  const MerchantSummaryEntity({
    required this.id,
    required this.shopName,
    required this.city,
    required this.address,
    required this.lat,
    required this.lng,
    required this.isActive,
    required this.subscriptionEnd,
    required this.daysLeft,
  });

  @override
  List<Object?> get props => [
        id,
        shopName,
        city,
        address,
        lat,
        lng,
        isActive,
        subscriptionEnd,
        daysLeft,
      ];
}

class UserEntity extends Equatable {
  final int id;
  final String name;
  final String phone;
  final UserRole? role;
  final MerchantSummaryEntity? merchant;

  const UserEntity({
    required this.id,
    required this.name,
    required this.phone,
    this.role,
    this.merchant,
  });

  bool get needsRoleSelection => role == null;
  bool get needsShopSetup => role == UserRole.merchant && merchant == null;
  bool get isMerchantBlocked =>
      role == UserRole.merchant && merchant != null && !merchant!.isActive;

  UserEntity copyWith({
    int? id,
    String? name,
    String? phone,
    UserRole? role,
    MerchantSummaryEntity? merchant,
  }) {
    return UserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      merchant: merchant ?? this.merchant,
    );
  }

  @override
  List<Object?> get props => [id, name, phone, role, merchant];
}

class PublicConfigEntity extends Equatable {
  final bool otpEnabled;
  final String adminPhone;
  final String adminWhatsapp;

  const PublicConfigEntity({
    required this.otpEnabled,
    required this.adminPhone,
    required this.adminWhatsapp,
  });

  @override
  List<Object?> get props => [otpEnabled, adminPhone, adminWhatsapp];
}
