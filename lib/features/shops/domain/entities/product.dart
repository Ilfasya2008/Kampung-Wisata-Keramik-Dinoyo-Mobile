class Product {
  final String id;
  final String name;
  final String description;
  final String material;
  final String technique;
  final String stockStatus;
  final String category;
  final String? price;
  final String imageAsset;
  final String? shopId;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    this.material = '',
    this.technique = '',
    this.stockStatus = '',
    required this.category,
    this.price,
    required this.imageAsset,
    this.shopId,
  });
}
