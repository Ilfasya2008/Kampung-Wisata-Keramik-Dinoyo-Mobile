import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.description,
    super.material,
    super.technique,
    super.stockStatus,
    required super.category,
    super.price,
    required super.imageAsset,
    super.shopId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'material': material,
        'technique': technique,
        'stockStatus': stockStatus,
        'category': category,
        'price': price,
        'imageAsset': imageAsset,
        'shopId': shopId,
      };

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        material: json['material'] ?? '',
        technique: json['technique'] ?? '',
        stockStatus: json['stockStatus'] ?? '',
        category: json['category'] ?? '',
        price: json['price'],
        imageAsset: json['imageAsset'] ?? 'assets/images/product_vas_bunga.jpg',
        shopId: json['shopId'],
      );

  Product toDomain() => Product(
        id: id,
        name: name,
        description: description,
        material: material,
        technique: technique,
        stockStatus: stockStatus,
        category: category,
        price: price,
        imageAsset: imageAsset,
        shopId: shopId,
      );
}
