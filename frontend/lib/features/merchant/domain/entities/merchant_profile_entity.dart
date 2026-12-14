import 'package:equatable/equatable.dart';
import '../../../auth/domain/entities/user_entity.dart';

class AdminContactEntity extends Equatable {
  final String phone;
  final String whatsapp;

  const AdminContactEntity({
    required this.phone,
    required this.whatsapp,
  });

  @override
  List<Object?> get props => [phone, whatsapp];
}

class MerchantDashboardEntity extends Equatable {
  final MerchantSummaryEntity? merchant;
  final bool isSetupComplete;
  final bool subscriptionActive;
  final int daysLeft;
  final int productsCount;
  final int expiredProductsCount;
  final AdminContactEntity adminContact;

  const MerchantDashboardEntity({
    required this.merchant,
    required this.isSetupComplete,
    required this.subscriptionActive,
    required this.daysLeft,
    required this.productsCount,
    required this.expiredProductsCount,
    required this.adminContact,
  });

  @override
  List<Object?> get props => [
        merchant,
        isSetupComplete,
        subscriptionActive,
        daysLeft,
        productsCount,
        expiredProductsCount,
        adminContact,
      ];
}

class MerchantProductEntity extends Equatable {
  final int id;
  final int categoryId;
  final String categoryName;
  final String name;
  final double price;
  final String unit;
  final String expiryDate;
  final bool isExpired;
  final String? imageUrl;
  final String? description;

  const MerchantProductEntity({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.name,
    required this.price,
    required this.unit,
    required this.expiryDate,
    required this.isExpired,
    this.imageUrl,
    this.description,
  });

  @override
  List<Object?> get props => [
        id,
        categoryId,
        categoryName,
        name,
        price,
        unit,
        expiryDate,
        isExpired,
        imageUrl,
        description,
      ];
}
