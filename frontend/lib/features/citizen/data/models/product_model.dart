import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_entity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.name,
    super.productsCount,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      productsCount: (json['productsCount'] as num?)?.toInt(),
    );
  }
}

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.name,
    required super.price,
    required super.unit,
    required super.expiryDate,
    super.imageUrl,
    super.description,
    required super.categoryId,
    required super.categoryName,
    required super.merchant,
    super.distanceKm,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final categoryJson = json['category'] as Map<String, dynamic>? ?? {};
    final merchantJson = json['merchant'] as Map<String, dynamic>? ?? {};

    return ProductModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      unit: json['unit'] as String,
      expiryDate: json['expiryDate'] as String,
      imageUrl: json['imageUrl'] as String?,
      description: json['description'] as String?,
      categoryId: (categoryJson['id'] as num?)?.toInt() ?? 0,
      categoryName: (categoryJson['name'] as String?) ?? '',
      merchant: ProductMerchantEntity(
        id: (merchantJson['id'] as num?)?.toInt() ?? 0,
        shopName: (merchantJson['shopName'] as String?) ?? '',
        city: (merchantJson['city'] as String?) ?? '',
        address: (merchantJson['address'] as String?) ?? '',
        lat: (merchantJson['lat'] as num?)?.toDouble() ?? 32.8872,
        lng: (merchantJson['lng'] as num?)?.toDouble() ?? 13.1913,
      ),
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'unit': unit,
        'expiryDate': expiryDate,
        'imageUrl': imageUrl,
        'description': description,
        'category': {'id': categoryId, 'name': categoryName},
        'merchant': {
          'id': merchant.id,
          'shopName': merchant.shopName,
          'city': merchant.city,
          'address': merchant.address,
          'lat': merchant.lat,
          'lng': merchant.lng,
        },
        'distanceKm': distanceKm,
      };
}
