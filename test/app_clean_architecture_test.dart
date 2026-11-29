import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/core/constants/app_constants.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/core/services/gemini_ai_service.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/core/services/notification_service.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/ai_insight/data/datasources/ai_local_datasource.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/ai_insight/data/repositories/ai_insight_repository_impl.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/ai_insight/domain/usecases/delete_ai_insight_usecase.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/ai_insight/domain/usecases/generate_ai_insight_usecase.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/ai_insight/domain/usecases/get_saved_insights_usecase.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/ai_insight/presentation/viewmodels/ai_insight_viewmodel.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/auth/domain/entities/user.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/auth/domain/usecases/get_current_user.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/auth/domain/usecases/login_user.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/auth/domain/usecases/logout_user.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/auth/domain/usecases/register_user.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/history/data/datasources/history_local_datasource.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/history/data/repositories/history_repository_impl.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/history/domain/usecases/get_history_timeline.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/history/presentation/viewmodels/history_viewmodel.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/history/presentation/views/history_screen.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/shops/data/datasources/shop_local_datasource.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/shops/data/models/product_model.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/shops/data/models/shop_model.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/shops/data/repositories/shop_repository_impl.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/shops/domain/entities/shop.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/shops/domain/usecases/add_shop_usecase.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/shops/domain/usecases/delete_shop_usecase.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/shops/domain/usecases/get_products_usecase.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/shops/domain/usecases/get_shops_usecase.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/shops/domain/usecases/update_shop_usecase.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/shops/presentation/viewmodels/shop_viewmodel.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/shops/presentation/views/directory_screen.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/shops/presentation/views/shop_profile_screen.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/screens/home_screen.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/screens/main_shell.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/utils/launcher.dart';

class _StubShopLocalDataSource implements ShopLocalDataSource {
  final List<ShopModel> shops;
  _StubShopLocalDataSource(this.shops);

  @override
  List<ShopModel> getShops() => List.unmodifiable(shops);

  @override
  void addShop(ShopModel shop) => shops.add(shop);

  @override
  void updateShop(ShopModel shop) {}

  @override
  void deleteShop(String id) => shops.removeWhere((s) => s.id == id);

  @override
  List<ProductModel> getProducts() => const [];

  @override
  Future<List<ShopModel>> fetchPublicLocations() async =>
      List.unmodifiable(shops);

  @override
  Future<List<ProductModel>> fetchPublicProducts(String slug) async => const [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Clean Architecture - Auth Feature Tests', () {
    late SharedPreferences prefs;
    late AuthViewModel authViewModel;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();

      final localDataSource = AuthLocalDataSourceImpl(prefs);
      final repo = AuthRepositoryImpl(localDataSource);

      authViewModel = AuthViewModel(
        loginUser: LoginUser(repo),
        registerUser: RegisterUser(repo),
        getCurrentUser: GetCurrentUser(repo),
        logoutUser: LogoutUser(repo),
      );
    });

    test('Default seed users are present and can login', () async {
      final success = await authViewModel.login('admin@dinoyo.id', 'admin123');
      expect(success, isTrue);
      expect(authViewModel.currentUser, isNotNull);
      expect(authViewModel.currentUser!.role, UserRole.admin);
      expect(authViewModel.currentUser!.name, 'Admin Paguyuban');
    });

    test('Can register a new visitor user and login', () async {
      final registered = await authViewModel.register(
        name: 'Budi Santoso',
        email: 'budi@gmail.com',
        password: 'password123',
        role: UserRole.visitor,
        phone: '081298765432',
      );
      expect(registered, isTrue);
      expect(authViewModel.currentUser!.email, 'budi@gmail.com');
      expect(authViewModel.currentUser!.role, UserRole.visitor);

      // Logout and re-login
      await authViewModel.logout();
      expect(authViewModel.currentUser, isNull);

      final loginOk = await authViewModel.login('budi@gmail.com', 'password123');
      expect(loginOk, isTrue);
      expect(authViewModel.currentUser!.name, 'Budi Santoso');
    });
  });

  group('Clean Architecture - Shops & Products Feature Tests', () {
    late SharedPreferences prefs;
    late ShopViewModel shopViewModel;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();

      final localDataSource = ShopLocalDataSourceImpl(prefs);
      final repo = ShopRepositoryImpl(localDataSource);

      shopViewModel = ShopViewModel(
        getShops: GetShops(repo),
        addShopUseCase: AddShop(repo),
        updateShopUseCase: UpdateShop(repo),
        deleteShopUseCase: DeleteShop(repo),
        getProducts: GetProducts(repo),
      );
    });

    test('Public shops and products do not silently use local fixtures', () {
      final shops = shopViewModel.allShops;
      expect(shops, isEmpty);

      final products = shopViewModel.allProducts;
      expect(products, isEmpty);
    });

    test('Can add a new shop and filter by search query', () {
      const newShop = Shop(
        id: 'shop_test_1',
        name: 'Keramik Dinoyo Berkah',
        specialty: 'Semi-Porselen',
        address: 'Jl. MT Haryono IX No.99',
        hours: '08.00 - 17.00 WIB',
        workshop: WorkshopStatus.tersedia,
        categoryKeys: ['Semi-Porselen'],
        about: 'Toko keramik baru di Dinoyo',
      );

      shopViewModel.addShop(newShop);
      expect(shopViewModel.allShops.any((s) => s.id == 'shop_test_1'), isTrue);

      shopViewModel.setSearchQuery('Berkah');
      expect(shopViewModel.filteredShops.length, 1);
      expect(shopViewModel.filteredShops.first.name, 'Keramik Dinoyo Berkah');
    });

    test('ShopModel.fromPublicApi parses full API payload and fallback address', () {
      final fullModel = ShopModel.fromPublicApi({
        'slug': 'sari-asih',
        'nama': 'Toko Keramik Sari Asih',
        'alamat': 'Jl. MT Haryono IX No.12',
        'lokasiGang': 'Gang IX',
        'wilayah': 'Dinoyo',
        'koordinat': {'latitude': -7.9432, 'longitude': 112.6115},
        'foto': 'https://cdn.example.com/sari-asih.jpg',
        'deskripsi': 'Pelopor keramik rumahan Dinoyo.',
        'jamBuka': '08.00 - 16.00 WIB',
        'tahunBerdiri': 1962,
        'whatsapp': '082317771300',
        'spesialisasi': 'Semi-Porselen',
        'kategori': ['Semi-Porselen', 'Workshop Edukasi'],
        'galeri': [
          'https://cdn.example.com/galeri-1.jpg',
          '  https://cdn.example.com/galeri-2.jpg  ',
          '   ',
          null,
          123,
        ],
      });

      expect(fullModel.id, 'sari-asih');
      expect(fullModel.name, 'Toko Keramik Sari Asih');
      expect(fullModel.address, 'Jl. MT Haryono IX No.12');
      expect(fullModel.coordinates, '-7.9432,112.6115');
      expect(fullModel.imageAsset, 'https://cdn.example.com/sari-asih.jpg');
      expect(fullModel.about, 'Pelopor keramik rumahan Dinoyo.');
      expect(fullModel.hours, '08.00 - 16.00 WIB');
      expect(fullModel.established, '1962');
      expect(fullModel.whatsapp, '082317771300');
      expect(fullModel.specialty, 'Semi-Porselen');
      expect(fullModel.categoryKeys, ['Semi-Porselen', 'Workshop Edukasi']);
      expect(fullModel.workshop, WorkshopStatus.tersedia);
      expect(fullModel.galleryImages, [
        'https://cdn.example.com/galeri-1.jpg',
        'https://cdn.example.com/galeri-2.jpg',
      ]);

      final fallbackModel = ShopModel.fromPublicApi(
        {
          'slug': 'tiga-putra',
          'nama': 'Keramik Tiga Putra',
          'alamat': '   ',
          'lokasiGang': 'Gang XI',
          'wilayah': 'Dinoyo Utara',
          'koordinat': '-7.9401, 112.6102',
          'foto': '',
          'tahunBerdiri': 0,
          'kategori': ['Gerabah'],
        },
      );

      expect(fallbackModel.address, 'Gang XI, Dinoyo Utara');
      expect(fallbackModel.coordinates, '-7.9401,112.6102');
      expect(fallbackModel.imageAsset, isNull);
      expect(fallbackModel.established, isNull);
      expect(fallbackModel.workshop, WorkshopStatus.tidakTersedia);
      expect(fallbackModel.galleryImages, isEmpty);

      final dashFallback = ShopModel.fromPublicApi({
        'slug': 'melati',
        'nama': 'Melati',
        'alamat': '',
        'lokasiGang': '-',
        'wilayah': 'Dinoyo',
      }, coordinates: '-7.95,112.62');
      expect(dashFallback.address, 'Dinoyo');
      expect(dashFallback.coordinates, '-7.95,112.62');
    });

    test('ShopModel.toDomainWithCoordinates preserves all shop fields', () {
      const model = ShopModel(
        id: 'sari-asih',
        name: 'Toko Keramik Sari Asih',
        specialty: 'Semi-Porselen',
        address: 'Jl. MT Haryono IX No.12',
        hours: '08.00-16.00 WIB',
        workshop: WorkshopStatus.tersedia,
        categoryKeys: ['Semi-Porselen', 'Workshop Edukasi'],
        established: '1962',
        about: 'Deskripsi toko lengkap',
        whatsapp: '6281234567890',
        active: false,
        imageAsset: 'https://cdn.example.com/photo.jpg',
        coordinates: '-7.94,112.61',
        galleryImages: [
          'https://cdn.example.com/g1.jpg',
          'https://cdn.example.com/g2.jpg',
        ],
      );

      final overridden = model.toDomainWithCoordinates('-7.95,112.62');
      expect(overridden.id, 'sari-asih');
      expect(overridden.name, 'Toko Keramik Sari Asih');
      expect(overridden.specialty, 'Semi-Porselen');
      expect(overridden.address, 'Jl. MT Haryono IX No.12');
      expect(overridden.hours, '08.00-16.00 WIB');
      expect(overridden.workshop, WorkshopStatus.tersedia);
      expect(overridden.categoryKeys, ['Semi-Porselen', 'Workshop Edukasi']);
      expect(overridden.established, '1962');
      expect(overridden.about, 'Deskripsi toko lengkap');
      expect(overridden.whatsapp, '6281234567890');
      expect(overridden.active, isFalse);
      expect(overridden.imageAsset, 'https://cdn.example.com/photo.jpg');
      expect(overridden.coordinates, '-7.95,112.62');
      expect(overridden.galleryImages, [
        'https://cdn.example.com/g1.jpg',
        'https://cdn.example.com/g2.jpg',
      ]);

      final retained = model.toDomainWithCoordinates(null);
      expect(retained.coordinates, '-7.94,112.61');
      expect(retained.galleryImages, [
        'https://cdn.example.com/g1.jpg',
        'https://cdn.example.com/g2.jpg',
      ]);
    });

    testWidgets(
      'Mounting DirectoryScreen alongside sibling ListenableBuilder does not throw setState/markNeedsBuild during build',
      (tester) async {
        GoogleFonts.config.allowRuntimeFetching = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: IndexedStack(
                index: 0,
                children: [
                  ListenableBuilder(
                    listenable: shopViewModel,
                    builder: (_, _) =>
                        Text('Count: ${shopViewModel.allShops.length}'),
                  ),
                  DirectoryScreen(viewModel: shopViewModel),
                ],
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    test('normalizeWhatsAppPhone normalizes Indonesian numbers and rejects placeholders', () {
      expect(normalizeWhatsAppPhone('082317771300'), '6282317771300');
      expect(normalizeWhatsAppPhone('+62 822-4411-9870'), '6282244119870');
      expect(normalizeWhatsAppPhone('6285109821209'), '6285109821209');
      expect(normalizeWhatsAppPhone('81234567890'), '6281234567890');
      expect(normalizeWhatsAppPhone(''), isNull);
      expect(normalizeWhatsAppPhone('08xx-xxxx'), isNull);
    });

    test('ShopViewModel toggles favorites, persists to SharedPreferences, filters, and resets', () async {
      final stubSource = _StubShopLocalDataSource([
        const ShopModel(
          id: 'sari-asih',
          name: 'Toko Keramik Sari Asih',
          specialty: 'Semi-Porselen',
          address: 'Jl. MT Haryono IX No.12',
          hours: '08.00-16.00 WIB',
          workshop: WorkshopStatus.tersedia,
          categoryKeys: ['Semi-Porselen'],
        ),
        const ShopModel(
          id: 'galeri-porselen',
          name: 'Galeri Porselen Dinoyo',
          specialty: 'Porselen Halus',
          address: 'Jl. MT Haryono IX No.45',
          hours: '09.00-17.00 WIB',
          workshop: WorkshopStatus.reservasi,
          categoryKeys: ['Porselen Halus'],
        ),
      ]);
      final repo = ShopRepositoryImpl(stubSource);
      await repo.refreshPublicLocations();

      final vm = ShopViewModel(
        getShops: GetShops(repo),
        addShopUseCase: AddShop(repo),
        updateShopUseCase: UpdateShop(repo),
        deleteShopUseCase: DeleteShop(repo),
        getProducts: GetProducts(repo),
        prefs: prefs,
      );

      expect(vm.favoriteIds, isEmpty);
      expect(vm.favoriteCount, 0);
      expect(vm.filteredShops.length, 2);

      vm.toggleFavorite('sari-asih');
      expect(vm.isFavorite('sari-asih'), isTrue);
      expect(vm.favoriteCount, 1);
      expect(vm.favoriteShops.map((s) => s.id).toList(), ['sari-asih']);
      expect(prefs.getStringList('dinoyo_favorite_shop_ids'), ['sari-asih']);

      // Re-instantiating ShopViewModel restores persisted favorites
      final restoredVm = ShopViewModel(
        getShops: GetShops(repo),
        addShopUseCase: AddShop(repo),
        updateShopUseCase: UpdateShop(repo),
        deleteShopUseCase: DeleteShop(repo),
        getProducts: GetProducts(repo),
        prefs: prefs,
      );
      expect(restoredVm.isFavorite('sari-asih'), isTrue);

      vm.setFavoritesOnly(true);
      expect(vm.favoritesOnly, isTrue);
      expect(vm.filteredShops.map((s) => s.id).toList(), ['sari-asih']);

      vm.resetFilters();
      expect(vm.favoritesOnly, isFalse);
      expect(vm.filteredShops.length, 2);

      vm.toggleFavorite('sari-asih');
      expect(vm.isFavorite('sari-asih'), isFalse);
      expect(prefs.getStringList('dinoyo_favorite_shop_ids'), isEmpty);
    });

    testWidgets(
      'ShopProfileScreen has no share button, toggles shared favorite, and DirectoryScreen shows Favorit list',
      (tester) async {
        GoogleFonts.config.allowRuntimeFetching = false;
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        const shopA = ShopModel(
          id: 'sari-asih',
          name: 'Toko Keramik Sari Asih',
          specialty: 'Semi-Porselen',
          address: 'Jl. MT Haryono IX No.12',
          hours: '08.00-16.00 WIB',
          workshop: WorkshopStatus.tersedia,
          categoryKeys: ['Semi-Porselen'],
        );
        const shopB = ShopModel(
          id: 'tiga-putra',
          name: 'Keramik Tiga Putra',
          specialty: 'Gerabah',
          address: 'Jl. MT Haryono IX No.78',
          hours: '09.00-16.00 WIB',
          workshop: WorkshopStatus.tidakTersedia,
          categoryKeys: ['Gerabah'],
        );

        final repo = ShopRepositoryImpl(_StubShopLocalDataSource([shopA, shopB]));
        await repo.refreshPublicLocations();

        final vm = ShopViewModel(
          getShops: GetShops(repo),
          addShopUseCase: AddShop(repo),
          updateShopUseCase: UpdateShop(repo),
          deleteShopUseCase: DeleteShop(repo),
          getProducts: GetProducts(repo),
          prefs: prefs,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: ShopProfileScreen(shop: shopA, shopViewModel: vm),
          ),
        );
        await tester.pump();

        expect(find.byIcon(Icons.share_outlined), findsNothing);
        expect(find.byTooltip('Bagikan'), findsNothing);
        expect(vm.isFavorite('sari-asih'), isFalse);

        await tester.tap(find.byTooltip('Favorit'));
        await tester.pump();

        expect(vm.isFavorite('sari-asih'), isTrue);
        expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            key: const ValueKey('directory_app'),
            home: Scaffold(body: DirectoryScreen(viewModel: vm)),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(find.text('Toko Keramik Sari Asih'), findsOneWidget);
        expect(find.text('Keramik Tiga Putra'), findsOneWidget);

        await tester.tap(find.text('Favorit (1)'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(vm.favoritesOnly, isTrue);
        expect(find.text('Toko Keramik Sari Asih'), findsOneWidget);
        expect(find.text('Keramik Tiga Putra'), findsNothing);

        await tester.ensureVisible(find.byTooltip('Hapus dari favorit'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Hapus dari favorit'));
        await tester.pumpAndSettle();
        expect(find.text('Belum ada pengrajin favorit'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Lihat Semua Pengrajin'),
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lihat Semua Pengrajin'));
        await tester.pumpAndSettle();
        expect(vm.favoritesOnly, isFalse);
        expect(find.text('Toko Keramik Sari Asih'), findsOneWidget);
        expect(find.text('Keramik Tiga Putra'), findsOneWidget);
      },
    );
  });

  group('Clean Architecture - History Feature Tests', () {
    test('History timeline contains all eras including 8th century Kanjuruhan & 1957', () {
      final localDataSource = HistoryLocalDataSourceImpl();
      final repo = HistoryRepositoryImpl(localDataSource);
      final vm = HistoryViewModel(getHistoryTimeline: GetHistoryTimeline(repo));

      final eras = vm.eras;
      expect(eras.length, greaterThanOrEqualTo(7));
      expect(eras.any((e) => e.chip.contains('Abad ke-8')), isTrue);
      expect(eras.any((e) => e.chip == '1957'), isTrue);
      expect(eras.any((e) => e.title.contains('Motif Miring')), isTrue);
    });

    testWidgets(
      'HistoryScreen renders all eras without RenderFlex overflow at narrow mobile viewport',
      (tester) async {
        GoogleFonts.config.allowRuntimeFetching = false;
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final localDataSource = HistoryLocalDataSourceImpl();
        final repo = HistoryRepositoryImpl(localDataSource);
        final vm = HistoryViewModel(
          getHistoryTimeline: GetHistoryTimeline(repo),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: HistoryScreen(viewModel: vm),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        for (final era in vm.eras) {
          expect(find.text(era.title), findsOneWidget);
        }
      },
    );
  });

  group('Clean Architecture - AI Insight Feature Tests', () {
    late SharedPreferences prefs;
    late AiInsightViewModel aiViewModel;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();

      final localDataSource = AiLocalDataSourceImpl(prefs);
      final geminiService = GeminiAiService();
      final repo = AiInsightRepositoryImpl(
        geminiService: geminiService,
        localDataSource: localDataSource,
      );

      aiViewModel = AiInsightViewModel(
        generateAiInsight: GenerateAiInsight(repo),
        getSavedInsights: GetSavedInsights(repo),
        deleteAiInsight: DeleteAiInsight(repo),
      );
    });

    test('Gemini prompt must contain Role, Constraint, and Output Schema', () {
      final geminiService = GeminiAiService();
      final prompt = geminiService.buildStructuredPrompt('Rekomendasi souvenir pernikahan');

      expect(prompt, contains('[ROLE]'));
      expect(prompt, contains(AppConstants.geminiRole));
      expect(prompt, contains('[CONSTRAINT]'));
      expect(prompt, contains(AppConstants.geminiConstraint));
      expect(prompt, contains('[OUTPUT SCHEMA]'));
      expect(prompt, contains('"ceramic_recommendation"'));
      expect(prompt, contains('"cultural_significance"'));
    });

    test('Generates validated JSON insight and stores it locally', () async {
      final ok = await aiViewModel.askCurator('Rekomendasi souvenir pernikahan 300 tamu');
      expect(ok, isTrue);
      expect(aiViewModel.currentInsight, isNotNull);

      final insight = aiViewModel.currentInsight!;
      expect(insight.title.isNotEmpty, isTrue);
      expect(insight.category.isNotEmpty, isTrue);
      expect(insight.ceramicRecommendation.isNotEmpty, isTrue);
      expect(insight.culturalSignificance.isNotEmpty, isTrue);
      expect(insight.rawJson.isNotEmpty, isTrue);

      // Verify stored in history
      expect(aiViewModel.savedInsights.length, 1);
      expect(aiViewModel.savedInsights.first.id, insight.id);
    });
  });

  group('MainShell & HomeScreen Top-Bar / Drawer Cleanup Tests', () {
    testWidgets(
      'MainShell and HomeScreen render without Drawer, menu, notification, or login buttons',
      (tester) async {
        GoogleFonts.config.allowRuntimeFetching = false;
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final authRepo = AuthRepositoryImpl(AuthLocalDataSourceImpl(prefs));
        final authViewModel = AuthViewModel(
          loginUser: LoginUser(authRepo),
          registerUser: RegisterUser(authRepo),
          getCurrentUser: GetCurrentUser(authRepo),
          logoutUser: LogoutUser(authRepo),
        );

        final shopRepo = ShopRepositoryImpl(_StubShopLocalDataSource([]));
        final shopViewModel = ShopViewModel(
          getShops: GetShops(shopRepo),
          addShopUseCase: AddShop(shopRepo),
          updateShopUseCase: UpdateShop(shopRepo),
          deleteShopUseCase: DeleteShop(shopRepo),
          getProducts: GetProducts(shopRepo),
          prefs: prefs,
        );

        final historyViewModel = HistoryViewModel(
          getHistoryTimeline: GetHistoryTimeline(
            HistoryRepositoryImpl(HistoryLocalDataSourceImpl()),
          ),
        );

        final aiRepo = AiInsightRepositoryImpl(
          geminiService: GeminiAiService(),
          localDataSource: AiLocalDataSourceImpl(prefs),
        );
        final aiViewModel = AiInsightViewModel(
          generateAiInsight: GenerateAiInsight(aiRepo),
          getSavedInsights: GetSavedInsights(aiRepo),
          deleteAiInsight: DeleteAiInsight(aiRepo),
        );

        final notificationService = NotificationService(prefs);

        await tester.pumpWidget(
          MaterialApp(
            home: MainShell(
              authViewModel: authViewModel,
              shopViewModel: shopViewModel,
              historyViewModel: historyViewModel,
              aiViewModel: aiViewModel,
              notificationService: notificationService,
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.text('Kampung Dinoyo'), findsOneWidget);
        expect(
          find.text('Portofolio digital & direktori budaya'),
          findsOneWidget,
        );

        final mainScaffold = tester.widget<Scaffold>(
          find.descendant(
            of: find.byType(MainShell),
            matching: find.byType(Scaffold),
          ).first,
        );
        expect(mainScaffold.drawer, isNull);
        expect(find.byType(Drawer, skipOffstage: false), findsNothing);
        expect(
          find.byIcon(Icons.menu_rounded, skipOffstage: false),
          findsNothing,
        );
        expect(
          find.byIcon(Icons.notifications_none_rounded, skipOffstage: false),
          findsNothing,
        );
        expect(
          find.byIcon(Icons.login_rounded, skipOffstage: false),
          findsNothing,
        );
      },
    );
  });
}
