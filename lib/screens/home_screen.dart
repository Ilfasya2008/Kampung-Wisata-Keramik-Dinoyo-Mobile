import 'package:flutter/material.dart';
import '../core/services/notification_service.dart';
import '../features/ai_insight/presentation/viewmodels/ai_insight_viewmodel.dart';
import '../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../features/history/presentation/viewmodels/history_viewmodel.dart';
import '../features/home/presentation/widgets/dinoyo_map_card.dart';
import '../features/shops/presentation/viewmodels/shop_viewmodel.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/shop_cards.dart';
import 'main_shell.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  final AuthViewModel authViewModel;
  final ShopViewModel shopViewModel;
  final HistoryViewModel historyViewModel;
  final AiInsightViewModel aiViewModel;
  final NotificationService notificationService;

  const HomeScreen({
    super.key,
    required this.onNavigate,
    required this.authViewModel,
    required this.shopViewModel,
    required this.historyViewModel,
    required this.aiViewModel,
    required this.notificationService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _heroController = PageController();
  int _heroPage = 0;

  static const _heroImages = [
    ('assets/images/hero_dinoyo.jpg', 'Gerbang Utama & Sentra Budaya Dinoyo'),
    ('assets/images/workshop_action.jpg', 'Aktivitas Workshop Edukasi Meja Putar'),
    ('assets/images/paguyuban_banner.jpg', 'Paguyuban Pengrajin Keramik Dinoyo'),
  ];

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          AppTopBar(
            title: 'Kampung Dinoyo',
            subtitle: 'Portofolio digital & direktori budaya',
            leading: ClipOval(
              child: Image.asset(
                'assets/images/logo_kwkd.png',
                width: 42,
                height: 42,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _search(),
                  _hero(),
                  _quickMenu(),
                  _aiAdvisorBanner(),
                  _about(),
                  _timelinePreview(),
                  _mapSection(),
                  _directoryPreview(),
                  WorkshopCta(
                    onPressed: () => widget.onNavigate(AppTab.direktori),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _search() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Semantics(
        button: true,
        label: 'Cari pengrajin, keramik, atau sejarah',
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.card,
          ),
          child: Material(
            color: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => widget.onNavigate(AppTab.direktori),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.tan,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.search_rounded,
                            size: 19, color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Cari pengrajin, keramik, atau sejarah...',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _hero() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 248,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              boxShadow: AppShadows.card,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    controller: _heroController,
                    itemCount: _heroImages.length,
                    onPageChanged: (i) => setState(() => _heroPage = i),
                    itemBuilder: (_, i) => Image.asset(
                      _heroImages[i].$1,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      errorBuilder: (_, _, _) => const ImagePlaceholder(
                        label: '[ Foto Banner Keramik Dinoyo ]',
                        height: 248,
                        radius: 0,
                      ),
                    ),
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 130,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Color(0xB8261A14)],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 18,
                    right: 18,
                    bottom: 16,
                    child: IgnorePointer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _heroImages[_heroPage].$2,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.inter(
                              size: 13,
                              weight: FontWeight.w600,
                              color: AppColors.white,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              for (var i = 0; i < _heroImages.length; i++)
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.only(right: 6),
                                  width: i == _heroPage ? 22 : 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: i == _heroPage
                                        ? AppColors.white
                                        : const Color(0x80FFFFFF),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const PillChip('Sentra Budaya & Kerajinan Malang'),
          const SizedBox(height: 12),
          Text('Kampung Wisata\nKeramik Dinoyo', style: AppText.h1),
          const SizedBox(height: 10),
          Text(
            'Karya semi-porselen, gerabah otentik, dan workshop edukasi sejak 1930-an, perpaduan tradisi Jawa dan ornamen Tiongkok.',
            style: AppText.body14,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Sejarah Dinoyo',
                  trailingIcon: Icons.arrow_forward_rounded,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  onPressed: () => widget.onNavigate(AppTab.sejarah),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: 'Lihat Direktori',
                  variant: AppButtonVariant.outline,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  onPressed: () => widget.onNavigate(AppTab.direktori),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickMenu() {
    Widget item(IconData icon, String label, int tab) => Expanded(
          child: Semantics(
            button: true,
            label: label,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                boxShadow: AppShadows.card,
              ),
              child: Material(
                color: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => widget.onNavigate(tab),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 2, vertical: 12),
                    child: Column(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.tan,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(icon, size: 21, color: AppColors.primary),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.inter(
                              size: 11, weight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Row(
        children: gapped([
          item(Icons.history_edu_outlined, 'Sejarah', AppTab.sejarah),
          item(Icons.storefront_outlined, 'Direktori', AppTab.direktori),
          item(Icons.auto_awesome_outlined, 'AI Kurator', AppTab.aiKurator),
          item(Icons.location_on_outlined, 'Lokasi', AppTab.kontak),
        ], 10, horizontal: true),
      ),
    );
  }

  Widget _aiAdvisorBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2A1C15), Color(0xFF452B1E)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -40,
                top: -40,
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      width: 18,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.auto_awesome_outlined,
                              size: 24, color: AppColors.background),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Konsultasi AI Kurator',
                            style: AppText.serif(
                              size: 19,
                              color: AppColors.background,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Bingung memilih keramik atau suvenir? Dapatkan rekomendasi berbasis AI.',
                      style: AppText.inter(
                          size: 13, color: AppColors.tan, height: 1.5),
                    ),
                    const SizedBox(height: 16),
                    Material(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => widget.onNavigate(AppTab.aiKurator),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Tanya AI',
                                    style: AppText.inter(
                                        size: 13, weight: FontWeight.w700)),
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward_rounded,
                                    size: 16, color: AppColors.ink),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _about() {
    Widget stat(String value, String label) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.serif(
                        size: 16, color: AppColors.primaryDark)),
                const SizedBox(height: 2),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.inter(size: 10, color: AppColors.muted)),
              ],
            ),
          ),
        );

    return Container(
      width: double.infinity,
      color: AppColors.sand,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Tentang Kampung Keramik Dinoyo'),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppShadows.card,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/workshop_action.jpg',
                height: 190,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ImagePlaceholder(
                  label: '[ Foto Workshop ]',
                  height: 190,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: gapped([
              stat('1930-an', 'Awal Sejarah'),
              stat('24+', 'Toko Aktif'),
              stat('1.200°C', 'Tungku Bakar'),
            ], 8, horizontal: true),
          ),
          const SizedBox(height: 16),
          Text(
            'Sentra industri & wisata bersejarah di kawasan Dinoyo yang dirintis secara swadaya sejak 1930 dan berkembang menjadi sentra semi-porselen sejak pendirian pabrik percontohan tahun 1957 dengan tungku 1.200°C serta motif miring khas.',
            style: AppText.body13.copyWith(height: 1.6),
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Pelajari Sejarah Lengkap',
            variant: AppButtonVariant.outline,
            trailingIcon: Icons.arrow_forward_rounded,
            expand: false,
            onPressed: () => widget.onNavigate(AppTab.sejarah),
          ),
        ],
      ),
    );
  }

  Widget _timelinePreview() {
    final eras = widget.historyViewModel.eras;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Jejak Sejarah Dinoyo',
            fontSize: 18,
            actionLabel: 'Semua Era',
            onAction: () => widget.onNavigate(AppTab.sejarah),
            padding: const EdgeInsets.symmetric(horizontal: 20),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: gapped([
                  for (var i = 0; i < eras.length; i++)
                    Semantics(
                      button: true,
                      label: 'Era ${eras[i].chip}',
                      child: Container(
                        width: 184,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: AppShadows.card,
                        ),
                        child: Material(
                          color: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: const BorderSide(color: AppColors.border),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => widget.onNavigate(AppTab.sejarah),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  PillChip(
                                    (i + 1).toString().padLeft(2, '0'),
                                    background: AppColors.primary,
                                    foreground: AppColors.white,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(eras[i].chip,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.serif(size: 16)),
                                  const SizedBox(height: 6),
                                  Text(eras[i].title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.body12),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ], 12, horizontal: true),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _mapSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Lokasi & Peta Google Maps', fontSize: 18),
          const SizedBox(height: 12),
          const DinoyoMapCard(),
        ],
      ),
    );
  }

  Widget _directoryPreview() {
    return ListenableBuilder(
      listenable: widget.shopViewModel,
      builder: (context, _) {
    final shops = widget.shopViewModel.allShops;
    return Container(
      width: double.infinity,
      color: AppColors.sand,
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Direktori Pengrajin & Toko',
            fontSize: 18,
            actionLabel: 'Semua Toko',
            onAction: () => widget.onNavigate(AppTab.direktori),
            padding: const EdgeInsets.symmetric(horizontal: 20),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: gapped([
                for (final shop in shops.take(4))
                  ShopPreviewCard(
                    shop: shop,
                    onTap: () => openShopProfile(
                        context, shop, widget.shopViewModel),
                  ),
              ], 12, horizontal: true),
            ),
          ),
        ],
      ),
    );
      },
    );
  }
}