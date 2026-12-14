import 'package:equatable/equatable.dart';

class AdminStatsEntity extends Equatable {
  final int totalMerchants;
  final int activeMerchants;
  final int expiringWithin7Days;
  final int totalProducts;
  final int totalCitizens;

  const AdminStatsEntity({
    required this.totalMerchants,
    required this.activeMerchants,
    required this.expiringWithin7Days,
    required this.totalProducts,
    required this.totalCitizens,
  });

  @override
  List<Object?> get props => [
        totalMerchants,
        activeMerchants,
        expiringWithin7Days,
        totalProducts,
        totalCitizens,
      ];
}

class AdminMerchantOwnerEntity extends Equatable {
  final int id;
  final String name;
  final String phone;

  const AdminMerchantOwnerEntity({
    required this.id,
    required this.name,
    required this.phone,
  });

  @override
  List<Object?> get props => [id, name, phone];
}

class SubscriptionLogEntity extends Equatable {
  final int id;
  final String startsAt;
  final String endsAt;
  final String? note;
  final String createdAt;
  final String activatedByName;

  const SubscriptionLogEntity({
    required this.id,
    required this.startsAt,
    required this.endsAt,
    this.note,
    required this.createdAt,
    required this.activatedByName,
  });

  @override
  List<Object?> get props => [id, startsAt, endsAt, note, createdAt, activatedByName];
}

class AdminMerchantEntity extends Equatable {
  final int id;
  final String shopName;
  final String city;
  final String address;
  final bool isActive;
  final String? subscriptionEnd;
  final int daysLeft;
  final int productsCount;
  final AdminMerchantOwnerEntity owner;
  final List<SubscriptionLogEntity> subscriptions;

  const AdminMerchantEntity({
    required this.id,
    required this.shopName,
    required this.city,
    required this.address,
    required this.isActive,
    required this.subscriptionEnd,
    required this.daysLeft,
    required this.productsCount,
    required this.owner,
    this.subscriptions = const [],
  });

  @override
  List<Object?> get props => [
        id,
        shopName,
        city,
        address,
        isActive,
        subscriptionEnd,
        daysLeft,
        productsCount,
        owner,
        subscriptions,
      ];
}
