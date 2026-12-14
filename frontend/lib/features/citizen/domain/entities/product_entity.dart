import 'package:equatable/equatable.dart';

class ProductMerchantEntity extends Equatable {
  final int id;
  final String shopName;
  final String city;
  final String address;
  final double lat;
  final double lng;

  const ProductMerchantEntity({
    required this.id,
    required this.shopName,
    required this.city,
    required this.address,
    required this.lat,
    required this.lng,
  });

  @override
  List<Object?> get props => [id, shopName, city, address, lat, lng];
}

class ProductEntity extends Equatable {
  final int id;
  final String name;
  final double price;
  final String unit;
  final String expiryDate;
  final String? imageUrl;
  final String? description;
  final int categoryId;
  final String categoryName;
  final ProductMerchantEntity merchant;
  final double? distanceKm;

  const ProductEntity({
    required this.id,
    required this.name,
    required this.price,
    required this.unit,
    required this.expiryDate,
    this.imageUrl,
    this.description,
    required this.categoryId,
    required this.categoryName,
    required this.merchant,
    this.distanceKm,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        price,
        unit,
        expiryDate,
        imageUrl,
        description,
        categoryId,
        categoryName,
        merchant,
        distanceKm,
      ];
}
