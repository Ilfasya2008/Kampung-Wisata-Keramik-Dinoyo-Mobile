import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/core/services/gemini_ai_service.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/ai_insight/data/datasources/ai_local_datasource.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/ai_insight/data/repositories/ai_insight_repository_impl.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/ai_insight/domain/entities/ai_insight.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/ai_insight/domain/usecases/delete_ai_insight_usecase.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/ai_insight/domain/usecases/generate_ai_insight_usecase.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/ai_insight/domain/usecases/get_saved_insights_usecase.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/ai_insight/presentation/viewmodels/ai_insight_viewmodel.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/features/ai_insight/presentation/views/ai_insight_screen.dart';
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
import 'package:kampung_wisata_keramik_dinoyo_app/features/shops/presentation/views/shop_profile_screen.dart';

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

  group('Tahap 3 Mobile Fixes', () {
    setUp(() {
      GoogleFonts.config.allowRuntimeFetching = false;
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets(
      'AiInsightScreen renders insight card without ExpansionTile/Material errors and navigates matched shop chip to ShopProfileScreen',
      (tester) async {
        tester.view.physicalSize = const Size(390, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final prefs = await SharedPreferences.getInstance();
        final aiRepo = AiInsightRepositoryImpl(
          geminiService: GeminiAiService(),
          localDataSource: AiLocalDataSourceImpl(prefs),
        );
        final aiVm = AiInsightViewModel(
          generateAiInsight: GenerateAiInsight(aiRepo),
          getSavedInsights: GetSavedInsights(aiRepo),
          deleteAiInsight: DeleteAiInsight(aiRepo),
        );

        const matchedShop = ShopModel(
          id: 'sari-asih',
          name: 'Toko Keramik Sari Asih',
          specialty: 'Semi-Porselen',
          address: 'Jl. MT Haryono IX No.12',
          hours: '08.00-16.00 WIB',
          workshop: WorkshopStatus.tersedia,
          categoryKeys: ['Semi-Porselen', 'Workshop Edukasi'],
        );

        final shopRepo = ShopRepositoryImpl(
          _StubShopLocalDataSource([matchedShop]),
        );
        await shopRepo.refreshPublicLocations();
        final shopVm = ShopViewModel(
          getShops: GetShops(shopRepo),
          addShopUseCase: AddShop(shopRepo),
          updateShopUseCase: UpdateShop(shopRepo),
          deleteShopUseCase: DeleteShop(shopRepo),
          getProducts: GetProducts(shopRepo),
          prefs: prefs,
        );

        aiVm.selectInsight(
          AiInsight(
            id: 'insight-1',
            title: 'Suvenir Pernikahan Semi-Porselen',
            category: 'Semi-Porselen',
            ceramicRecommendation: 'Cangkir teh motif miring Dinoyo.',
            culturalSignificance: 'Akulturasi seni keramik sejak 1930.',
            estimatedBudget: 'Rp 75.000 - Rp 150.000',
            careTips: 'Cuci lembut menggunakan spons halus.',
            recommendedShops: ['Sari Asih', 'Sanggar Non Direktori'],
            keyPoints: ['Tahan panas', 'Glasir halus'],
            createdAt: DateTime(2026, 11, 29),
            rawJson: '{"title":"Suvenir Pernikahan Semi-Porselen"}',
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: AiInsightScreen(
              viewModel: aiVm,
              shopViewModel: shopVm,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Lihat Keluaran JSON Tervalidasi'), findsNothing);
        expect(find.byType(ExpansionTile), findsNothing);
        expect(find.text('Sari Asih'), findsOneWidget);
        expect(find.text('Sanggar Non Direktori'), findsOneWidget);
        expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
        expect(find.byIcon(Icons.chat_bubble_outline_rounded), findsOneWidget);

        await tester.ensureVisible(find.text('Sari Asih'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sari Asih'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(tester.takeException(), isNull);
        expect(find.byType(ShopProfileScreen), findsOneWidget);
        expect(find.text('Toko Keramik Sari Asih'), findsOneWidget);
      },
    );

    testWidgets(
      'ShopProfileScreen hides hardcoded workshop claims and avoids dangling bullet when address and specialty are empty',
      (tester) async {
        tester.view.physicalSize = const Size(390, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final prefs = await SharedPreferences.getInstance();
        const galleryOnlyShop = ShopModel(
          id: 'galeri-murni',
          name: 'Galeri Keramik Murni',
          specialty: '',
          address: '',
          hours: '09.00 - 17.00 WIB',
          workshop: WorkshopStatus.tidakTersedia,
          categoryKeys: ['Keramik Hias'],
          established: '2026',
        );

        final shopRepo = ShopRepositoryImpl(
          _StubShopLocalDataSource([galleryOnlyShop]),
        );
        await shopRepo.refreshPublicLocations();
        final shopVm = ShopViewModel(
          getShops: GetShops(shopRepo),
          addShopUseCase: AddShop(shopRepo),
          updateShopUseCase: UpdateShop(shopRepo),
          deleteShopUseCase: DeleteShop(shopRepo),
          getProducts: GetProducts(shopRepo),
          prefs: prefs,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: ShopProfileScreen(
              shop: galleryOnlyShop,
              shopViewModel: shopVm,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(tester.takeException(), isNull);
        expect(find.text('Est. 2026'), findsOneWidget);
        expect(find.textContaining('•'), findsNothing);
        expect(find.byIcon(Icons.place_outlined), findsNothing);
        expect(find.text('Rombongan'), findsNothing);
        expect(find.textContaining('Workshop edukasi tersedia'), findsNothing);
        expect(find.text('Tidak ada'), findsOneWidget);
        expect(find.text('Workshop Tidak Tersedia'), findsOneWidget);
        expect(
          find.text(
            'Saat ini pengrajin berfokus pada galeri & penjualan produk (belum membuka sesi workshop).',
          ),
          findsOneWidget,
        );
      },
    );
  });
}
