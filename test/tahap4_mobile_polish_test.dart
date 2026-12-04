import 'dart:convert';
import 'dart:ui' show Tristate;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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
import 'package:kampung_wisata_keramik_dinoyo_app/features/ai_insight/presentation/views/ai_insight_screen.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/auth/domain/usecases/get_current_user.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/auth/domain/usecases/login_user.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/auth/domain/usecases/logout_user.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/auth/domain/usecases/register_user.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/history/data/datasources/history_local_datasource.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/history/data/repositories/history_repository_impl.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/history/domain/usecases/get_history_timeline.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/history/presentation/viewmodels/history_viewmodel.dart';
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
import 'package:kampung_wisata_keramik_dinoyo_app/screens/contact_screen.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/screens/home_screen.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/widgets/app_bottom_nav.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/widgets/common.dart';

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

  group('Tahap 4B Mobile App Polish', () {
    setUp(() {
      GoogleFonts.config.allowRuntimeFetching = false;
      SharedPreferences.setMockInitialValues({});
    });

    test('P2-1: Rupiah formatter formats integers, numeric strings, zero, and fallbacks', () async {
      expect(formatRupiah(46000), 'Rp 46.000');
      expect(formatRupiah(1250000), 'Rp 1.250.000');
      expect(formatRupiah('95000'), 'Rp 95.000');
      expect(formatRupiah(0), 'Rp 0');
      expect(formatRupiah('Hubungi'), 'Rp Hubungi');

      final prefs = await SharedPreferences.getInstance();
      final ds = ShopLocalDataSourceImpl(prefs);
      final client = MockClient((_) async => http.Response(
            jsonEncode([
              {
                'id': 1,
                'nama': 'Vas Bunga',
                'kategori': 'Semi-Porselen',
                'harga': 46000,
              },
              {
                'id': 2,
                'nama': 'Guci Besar',
                'kategori': 'Gerabah',
                'harga': 1250000,
              },
            ]),
            200,
          ));

      final products = await http.runWithClient(
        () => ds.fetchPublicProducts('sari-asih'),
        () => client,
      );
      expect(products[0].price, 'Rp 46.000');
      expect(products[1].price, 'Rp 1.250.000');
    });

    test('P2-4: ShopViewModel sorts directory A-Z, Z-A, and favorites case-insensitively', () async {
      final prefs = await SharedPreferences.getInstance();
      const shopLowerA = ShopModel(
        id: 'toko-a',
        name: 'toko a',
        specialty: 'Gerabah',
        address: 'Jl. Dinoyo 1',
        hours: '08.00-16.00 WIB',
        workshop: WorkshopStatus.tersedia,
        categoryKeys: ['Gerabah'],
      );
      const shopUpperB = ShopModel(
        id: 'toko-b',
        name: 'Toko B',
        specialty: 'Semi-Porselen',
        address: 'Jl. Dinoyo 2',
        hours: '09.00-17.00 WIB',
        workshop: WorkshopStatus.tersedia,
        categoryKeys: ['Semi-Porselen'],
      );

      final repo = ShopRepositoryImpl(
        _StubShopLocalDataSource([shopUpperB, shopLowerA]),
      );
      await repo.refreshPublicLocations();

      final vm = ShopViewModel(
        getShops: GetShops(repo),
        addShopUseCase: AddShop(repo),
        updateShopUseCase: UpdateShop(repo),
        deleteShopUseCase: DeleteShop(repo),
        getProducts: GetProducts(repo),
        prefs: prefs,
      );

      expect(vm.filteredShops.map((s) => s.name).toList(), ['toko a', 'Toko B']);

      vm.toggleSort();
      expect(vm.filteredShops.map((s) => s.name).toList(), ['Toko B', 'toko a']);

      vm.toggleFavorite('toko-b');
      vm.toggleFavorite('toko-a');
      expect(vm.favoriteShops.map((s) => s.name).toList(), ['toko a', 'Toko B']);
    });

    testWidgets(
      'P2-5 & P2-2: AppBottomNav exposes single semantics label and ShopProfileScreen uses clean © OpenStreetMap contributors',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final semanticsHandle = tester.ensureSemantics();
        try {
          var tappedIndex = -1;
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                bottomNavigationBar: AppBottomNav(
                  currentIndex: 0,
                  onTap: (i) => tappedIndex = i,
                  items: const [
                    NavItem('Beranda', Icons.home_outlined, activeIcon: Icons.home_rounded),
                    NavItem('Direktori', Icons.storefront_outlined),
                  ],
                ),
              ),
            ),
          );

          final berandaNode = tester.getSemantics(find.bySemanticsLabel('Beranda'));
          expect(berandaNode.label, 'Beranda');
          expect(berandaNode.label, isNot(contains('Beranda\nBeranda')));
          expect(berandaNode.label, isNot(contains('Beranda Beranda')));
          expect(
            berandaNode.getSemanticsData().flagsCollection.isButton,
            isTrue,
          );
          expect(
            berandaNode.getSemanticsData().flagsCollection.isSelected,
            Tristate.isTrue,
          );
          expect(
            berandaNode.getSemanticsData().hasAction(SemanticsAction.tap),
            isTrue,
          );

          await tester.tap(find.text('Direktori'));
          await tester.pump();
          expect(tappedIndex, 1);
        } finally {
          semanticsHandle.dispose();
        }

        final prefs = await SharedPreferences.getInstance();
        const shop = ShopModel(
          id: 'sari-asih',
          name: 'Toko Keramik Sari Asih',
          specialty: 'Semi-Porselen',
          address: 'Jl. MT Haryono IX No.12',
          hours: '09.00 - 17.00 WIB',
          workshop: WorkshopStatus.tersedia,
          categoryKeys: ['Semi-Porselen'],
        );
        final repo = ShopRepositoryImpl(_StubShopLocalDataSource([shop]));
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
            home: ShopProfileScreen(shop: shop, shopViewModel: vm),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(tester.takeException(), isNull);
        final richAttr = tester.widget<RichAttributionWidget>(
          find.byType(RichAttributionWidget),
        );
        final attrTexts = richAttr.attributions
            .whereType<TextSourceAttribution>()
            .map((a) => a.text)
            .toList();
        expect(attrTexts, contains('© OpenStreetMap contributors'));
        expect(attrTexts.any((t) => t.contains('Â©')), isFalse);
        expect(find.textContaining('Â©', skipOffstage: false), findsNothing);
        expect(find.text('09.00–17.00'), findsOneWidget);
      },
    );

    test('P2-6: AppConstants.analyticsApiBaseUrl exposes production default', () {
      expect(AppConstants.analyticsApiBaseUrl, isNotEmpty);
      expect(
        AppConstants.analyticsApiBaseUrl,
        'https://api.keramikdinoyoweb.my.id/api',
      );
    });

    testWidgets(
      'P2-3: Narrow 360px screens render labels without ellipsis truncation or overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final prefs = await SharedPreferences.getInstance();
        const shops = [
          ShopModel(
            id: 'sari-asih',
            name: 'Toko Keramik Sari Asih',
            specialty: 'Semi-Porselen',
            address: 'Jl. MT Haryono IX No.12',
            hours: '08.00-16.00 WIB',
            workshop: WorkshopStatus.tersedia,
            categoryKeys: ['Semi-Porselen'],
          ),
          ShopModel(
            id: 'tiga-putra',
            name: 'Keramik Tiga Putra',
            specialty: 'Gerabah',
            address: 'Jl. MT Haryono IX No.78',
            hours: '09.00-16.00 WIB',
            workshop: WorkshopStatus.tidakTersedia,
            categoryKeys: ['Gerabah'],
          ),
        ];

        final shopRepo = ShopRepositoryImpl(_StubShopLocalDataSource(shops));
        await shopRepo.refreshPublicLocations();
        final shopVm = ShopViewModel(
          getShops: GetShops(shopRepo),
          addShopUseCase: AddShop(shopRepo),
          updateShopUseCase: UpdateShop(shopRepo),
          deleteShopUseCase: DeleteShop(shopRepo),
          getProducts: GetProducts(shopRepo),
          prefs: prefs,
        );

        final aiRepo = AiInsightRepositoryImpl(
          geminiService: GeminiAiService(),
          localDataSource: AiLocalDataSourceImpl(prefs),
        );
        final aiVm = AiInsightViewModel(
          generateAiInsight: GenerateAiInsight(aiRepo),
          getSavedInsights: GetSavedInsights(aiRepo),
          deleteAiInsight: DeleteAiInsight(aiRepo),
        );

        void expectNoTruncation(String label) {
          final finder = find.text(label);
          expect(finder, findsWidgets);
          for (final element in finder.evaluate()) {
            final render = element.renderObject;
            if (render is RenderParagraph) {
              expect(
                render.didExceedMaxLines,
                isFalse,
                reason: '"$label" should not truncate at 360px',
              );
            }
          }
        }

        // 1. AiInsightScreen at 360px
        await tester.pumpWidget(
          MaterialApp(home: AiInsightScreen(viewModel: aiVm, shopViewModel: shopVm)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Tanya Kurator'), findsOneWidget);
        expect(find.text('Riwayat (0)'), findsOneWidget);
        expect(find.textContaining('Riwayat Tersimpan'), findsNothing);

        // 2. DirectoryScreen at 360px (verify Spacer no longer crushes count pill)
        await tester.pumpWidget(
          MaterialApp(home: Scaffold(body: DirectoryScreen(viewModel: shopVm))),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('2 pengrajin'), findsOneWidget);
        final countPill = find.ancestor(
          of: find.text('2 pengrajin'),
          matching: find.byType(PillChip),
        );
        expect(tester.getSize(countPill).width, greaterThan(120));

        // 3. HomeScreen at 360px
        final authRepo = AuthRepositoryImpl(AuthLocalDataSourceImpl(prefs));
        final authVm = AuthViewModel(
          loginUser: LoginUser(authRepo),
          registerUser: RegisterUser(authRepo),
          getCurrentUser: GetCurrentUser(authRepo),
          logoutUser: LogoutUser(authRepo),
        );
        final historyVm = HistoryViewModel(
          getHistoryTimeline: GetHistoryTimeline(
            HistoryRepositoryImpl(HistoryLocalDataSourceImpl()),
          ),
        );
        final notificationService = NotificationService(prefs);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: HomeScreen(
                onNavigate: (_) {},
                authViewModel: authVm,
                shopViewModel: shopVm,
                historyViewModel: historyVm,
                aiViewModel: aiVm,
                notificationService: notificationService,
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('Sejarah Dinoyo'), findsOneWidget);
        expect(find.text('Lihat Direktori'), findsOneWidget);
        expect(find.text('Cek Jarak'), findsOneWidget);
        expect(find.text('Google Maps'), findsOneWidget);

        // 4. ContactScreen at 360px (verify single-line FittedBox on official website)
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ContactScreen(
                onNavigate: (_) {},
                notificationService: notificationService,
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expectNoTruncation(AppConstants.officialWebsiteDisplay);
        expect(
          find.ancestor(
            of: find.text(AppConstants.officialWebsiteDisplay),
            matching: find.byType(FittedBox),
          ),
          findsOneWidget,
        );
      },
    );
  });
}
