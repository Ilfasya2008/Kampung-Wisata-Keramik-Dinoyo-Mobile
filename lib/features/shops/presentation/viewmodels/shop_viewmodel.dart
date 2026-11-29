import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/shop.dart';
import '../../domain/usecases/add_shop_usecase.dart';
import '../../domain/usecases/delete_shop_usecase.dart';
import '../../domain/usecases/get_products_usecase.dart';
import '../../domain/usecases/get_shops_usecase.dart';
import '../../domain/usecases/update_shop_usecase.dart';

class ShopViewModel extends ChangeNotifier {
  static const String _favoriteShopIdsKey = 'dinoyo_favorite_shop_ids';

  final GetShops getShops;
  final AddShop addShopUseCase;
  final UpdateShop updateShopUseCase;
  final DeleteShop deleteShopUseCase;
  final GetProducts getProducts;
  final SharedPreferences? _prefs;
  final Set<String> _favoriteIds;

  ShopViewModel({
    required this.getShops,
    required this.addShopUseCase,
    required this.updateShopUseCase,
    required this.deleteShopUseCase,
    required this.getProducts,
    SharedPreferences? prefs,
  })  : _prefs = prefs,
        _favoriteIds = {
          ...(prefs?.getStringList(_favoriteShopIdsKey) ?? const []),
        };

  String _searchQuery = '';
  String _selectedCategory = 'Semua Kategori';
  WorkshopStatus? _workshopFilter;
  bool? _activeFilter;
  bool _favoritesOnly = false;
  bool _ascending = true;
  String? _errorMessage;
  bool _loading = false;
  bool get loading => _loading;
  Future<void> loadPublicCatalog() async {
    if (_loading) return;
    _loading = true;
    notifyListeners();
    try { await getShops.repository.refreshPublicLocations(); _errorMessage = null; }
    catch (e) { _errorMessage = e.toString(); }
    _loading = false;
    notifyListeners();
  }
  Future<List<Product>> getPublicProducts(String slug) async =>
      getShops.repository.getPublicProducts(slug);

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  WorkshopStatus? get workshopFilter => _workshopFilter;
  bool? get activeFilter => _activeFilter;
  bool get favoritesOnly => _favoritesOnly;
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  List<Shop> get favoriteShops =>
      allShops.where((s) => _favoriteIds.contains(s.id)).toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  int get favoriteCount => favoriteShops.length;
  bool isFavorite(String shopId) => _favoriteIds.contains(shopId);
  bool get ascending => _ascending;
  String? get errorMessage => _errorMessage;

  List<Shop> get allShops => getShops.execute();
  Future<Shop?> getShopWithPublicLocation(String id) async {
    await getShops.repository.refreshPublicLocations();
    return getShops.repository.getShopById(id);
  }
  List<Product> get allProducts => getProducts.execute();

  List<Shop> get filteredShops {
    final q = _searchQuery.trim().toLowerCase();
    final list = allShops.where((s) {
      final matchFavorite = !_favoritesOnly || _favoriteIds.contains(s.id);
      final matchCategory = _selectedCategory == 'Semua Kategori' ||
          s.categoryKeys.contains(_selectedCategory);
      final matchWorkshop =
          _workshopFilter == null || s.workshop == _workshopFilter;
      final matchActive = _activeFilter == null || s.active == _activeFilter;
      final matchQuery = q.isEmpty ||
          s.name.toLowerCase().contains(q) ||
          s.specialty.toLowerCase().contains(q) ||
          s.address.toLowerCase().contains(q);

      return matchFavorite &&
          matchCategory &&
          matchWorkshop &&
          matchActive &&
          matchQuery;
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return _ascending ? list : list.reversed.toList();
  }

  void toggleFavorite(String shopId) {
    if (!_favoriteIds.remove(shopId)) {
      _favoriteIds.add(shopId);
    }
    _prefs?.setStringList(_favoriteShopIdsKey, _favoriteIds.toList());
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    _favoritesOnly = value;
    notifyListeners();
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setWorkshopFilter(WorkshopStatus? status) {
    _workshopFilter = status;
    notifyListeners();
  }

  void setActiveFilter(bool? active) {
    _activeFilter = active;
    notifyListeners();
  }

  void toggleSort() {
    _ascending = !_ascending;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = 'Semua Kategori';
    _workshopFilter = null;
    _activeFilter = null;
    _favoritesOnly = false;
    notifyListeners();
  }

  void addShop(Shop shop) {
    try {
      addShopUseCase.execute(shop);
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void updateShop(Shop shop) {
    try {
      updateShopUseCase.execute(shop);
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void deleteShop(String id) {
    try {
      deleteShopUseCase.execute(id);
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
