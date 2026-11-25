import '../entities/product.dart';
import '../entities/shop.dart';

abstract class ShopRepository {
  Future<void> refreshPublicLocations();
  Future<List<Product>> getPublicProducts(String slug);
  List<Shop> getShops();
  Shop? getShopById(String id);
  void addShop(Shop shop);
  void updateShop(Shop shop);
  void deleteShop(String id);
  List<Product> getProducts();
  List<Product> getProductsByShopId(String shopId);
}
