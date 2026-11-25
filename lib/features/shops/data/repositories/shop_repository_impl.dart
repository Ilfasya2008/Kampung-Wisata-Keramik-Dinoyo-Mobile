import '../../domain/entities/product.dart';
import '../../domain/entities/shop.dart';
import '../../domain/repositories/shop_repository.dart';
import '../datasources/shop_local_datasource.dart';
import '../models/shop_model.dart';

class ShopRepositoryImpl implements ShopRepository {
  final ShopLocalDataSource localDataSource;
  List<ShopModel>? _publicLocations;
  String? _publicLocationsError;
  String? get publicLocationsError => _publicLocationsError;

  ShopRepositoryImpl(this.localDataSource);

  @override
  List<Shop> getShops() {
    return (_publicLocations ?? const <ShopModel>[]).map((shop) => shop.toDomainWithCoordinates(shop.coordinates)).toList();
  }

  Future<Shop?> getShopByIdWithPublicLocation(String id) async {
    await refreshPublicLocations();
    return getShopById(id);
  }

  @override
  Future<void> refreshPublicLocations() async {
    try {
      _publicLocations = await localDataSource.fetchPublicLocations();
      _publicLocationsError = null;
    } catch (error) {
      _publicLocations = null;
      _publicLocationsError = error.toString();
      rethrow;
    }
  }

  @override
  Future<List<Product>> getPublicProducts(String slug) async =>
      (await localDataSource.fetchPublicProducts(slug)).map((m) => m.toDomain()).toList();

  @override
  Shop? getShopById(String id) {
    final list = getShops();
    try {
      return list.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  void addShop(Shop shop) {
    localDataSource.addShop(ShopModel.fromDomain(shop));
    _publicLocations ??= localDataSource.getShops();
  }

  @override
  void updateShop(Shop shop) {
    localDataSource.updateShop(ShopModel.fromDomain(shop));
  }

  @override
  void deleteShop(String id) {
    localDataSource.deleteShop(id);
  }

  @override
  List<Product> getProducts() {
    return const [];
  }

  @override
  List<Product> getProductsByShopId(String shopId) {
    return const [];
  }
}
