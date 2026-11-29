import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/launcher.dart';
import '../../../../widgets/common.dart';
import '../../../../widgets/shop_cards.dart' show openShopProfile;
import '../../../shops/domain/entities/shop.dart';
import '../../../shops/presentation/viewmodels/shop_viewmodel.dart';
import '../../domain/entities/ai_insight.dart';
import '../viewmodels/ai_insight_viewmodel.dart';

class AiInsightScreen extends StatefulWidget {
  final AiInsightViewModel viewModel;
  final ShopViewModel? shopViewModel;
  const AiInsightScreen({
    super.key,
    required this.viewModel,
    this.shopViewModel,
  });

  @override
  State<AiInsightScreen> createState() => _AiInsightScreenState();
}

class _AiInsightScreenState extends State<AiInsightScreen> {
  final _queryController = TextEditingController();
  int _tabIndex = 0; // 0 = Tanya Kurator, 1 = Riwayat Tersimpan

  static const _quickPrompts = [
    'Rekomendasi souvenir pernikahan semi-porselen untuk 300 tamu',
    'Paket workshop edukasi keramik untuk siswa sekolah SMP',
    'Peralatan makan tableware porselen tahan microwave untuk kafe',
    'Vas bunga klasik motif miring khas Dinoyo untuk dekorasi ruang tamu',
  ];

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _submitQuery(String query) async {
    if (query.trim().isEmpty) {
      showToast(context, 'Tulis pertanyaan atau pilih topik di bawah.');
      return;
    }
    _queryController.text = query;
    FocusScope.of(context).unfocus();

    final ok = await widget.viewModel.askCurator(query);
    if (ok && mounted) {
      showToast(
        context,
        'Insight kurator keramik berhasil digenerate & disimpan!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, child) {
            return Column(
              children: [
                _topBar(),
                _tabSwitch(),
                Expanded(
                  child: _tabIndex == 0 ? _consultationView() : _historyView(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _topBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
              borderRadius: BorderRadius.circular(13),
              boxShadow: AppShadows.primaryButton,
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 19,
              color: AppColors.background,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Kurator Keramik',
                  style: AppText.serif(size: 19, weight: FontWeight.w700),
                ),
                Text(
                  'Konsultan cerdas karya & budaya Dinoyo',
                  style: AppText.body12,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabSwitch() {
    final count = widget.viewModel.savedInsights.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: _segmentTab(
                index: 0,
                icon: Icons.auto_awesome_outlined,
                label: 'Tanya Kurator',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _segmentTab(
                index: 1,
                icon: Icons.bookmarks_outlined,
                label: 'Riwayat ($count)',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _segmentTab({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final active = _tabIndex == index;
    final radius = BorderRadius.circular(12);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: active ? AppColors.white : Colors.transparent,
        borderRadius: radius,
        border: active ? Border.all(color: AppColors.border) : null,
        boxShadow: active ? AppShadows.card : const [],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: () => setState(() => _tabIndex = index),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 16,
                    color: active ? AppColors.primary : AppColors.muted,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.inter(
                        size: 12,
                        weight: active ? FontWeight.w700 : FontWeight.w600,
                        color: active ? AppColors.ink : AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _consultationView() {
    final vm = widget.viewModel;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _promptComposerCard(vm.isLoading),
          const SizedBox(height: 20),
          if (vm.isLoading)
            _loadingState()
          else if (vm.errorMessage != null)
            _errorBanner(vm.errorMessage!)
          else if (vm.currentInsight != null)
            _insightResultCard(vm.currentInsight!),
        ],
      ),
    );
  }

  Widget _promptComposerCard(bool isLoading) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.tan,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.psychology_outlined,
                  size: 23,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Konsultasi Karya & Workshop',
                      style: AppText.serif(
                        size: 18,
                        weight: FontWeight.w700,
                        height: 1.24,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ceritakan kebutuhan suvenir, tableware, dekorasi, budget, atau rencana workshop edukasi Anda.',
                      style: AppText.body12,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: TextField(
              controller: _queryController,
              maxLines: 3,
              style: AppText.inter(size: 13, height: 1.5),
              decoration: InputDecoration(
                hintText: 'Tuliskan kebutuhan keramik Anda di sini...',
                hintStyle: AppText.body13,
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Topik Cepat Kurator',
            style: AppText.inter(
              size: 12,
              weight: FontWeight.w700,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 8),
          Column(
            children: gapped(
              [
                for (final p in _quickPrompts) _quickPromptPill(p),
              ],
              8,
            ),
          ),
          const SizedBox(height: 16),
          AppButton(
            label: isLoading ? 'Menganalisis Tradisi...' : 'Tanya Kurator AI',
            icon: Icons.auto_awesome_rounded,
            minHeight: 48,
            fontSize: 14,
            onPressed:
                isLoading ? null : () => _submitQuery(_queryController.text),
          ),
        ],
      ),
    );
  }

  Widget _quickPromptPill(String prompt) {
    final radius = BorderRadius.circular(14);
    return Material(
      color: AppColors.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: () => _submitQuery(prompt),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome_outlined,
                  size: 15,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    prompt,
                    style: AppText.inter(
                      size: 12,
                      weight: FontWeight.w500,
                      color: AppColors.ink,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.north_west_rounded,
                  size: 14,
                  color: AppColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _loadingState() {
    return Container(
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.6,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Kurator AI sedang merangkai rekomendasi...',
            textAlign: TextAlign.center,
            style: AppText.serif(size: 16, weight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Memvalidasi skema JSON & mencocokkan sanggar pengrajin Dinoyo.',
            textAlign: TextAlign.center,
            style: AppText.body12,
          ),
        ],
      ),
    );
  }

  Widget _errorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.offBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.brick.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, size: 18, color: AppColors.offFg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppText.inter(
                size: 12,
                weight: FontWeight.w500,
                color: AppColors.offFg,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _insightResultCard(AiInsight insight) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF2C1D16), Color(0xFF432B1F)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          size: 16,
                          color: AppColors.tan,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Kurasi Terverifikasi',
                          style: AppText.inter(
                            size: 11,
                            weight: FontWeight.w700,
                            color: AppColors.tan,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                    PillChip(
                      insight.category,
                      background: const Color(0x2EF2E4D6),
                      foreground: AppColors.tan,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  insight.title,
                  style: AppText.serif(
                    size: 20,
                    weight: FontWeight.w700,
                    color: AppColors.background,
                    height: 1.26,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _insightSection(
                  icon: Icons.palette_outlined,
                  title: 'Rekomendasi Keramik',
                  body: insight.ceramicRecommendation,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(height: 1, color: AppColors.border),
                ),
                _insightSection(
                  icon: Icons.auto_stories_outlined,
                  title: 'Makna Budaya',
                  body: insight.culturalSignificance,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(height: 1, color: AppColors.border),
                ),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _compactMetaRow(
                        icon: Icons.payments_outlined,
                        label: 'Estimasi Budget',
                        value: insight.estimatedBudget,
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(height: 1, color: AppColors.border),
                      ),
                      _compactMetaRow(
                        icon: Icons.spa_outlined,
                        label: 'Tips Perawatan',
                        value: insight.careTips,
                      ),
                    ],
                  ),
                ),
                if (insight.recommendedShops.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Sanggar & Toko Rekomendasi',
                    style: AppText.inter(
                      size: 12,
                      weight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final shopName in insight.recommendedShops)
                        _shopActionChip(shopName, insight.title),
                    ],
                  ),
                ],
                if (insight.keyPoints.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Poin Kunci Kurator',
                    style: AppText.inter(
                      size: 12,
                      weight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final point in insight.keyPoints)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.check_circle_outline_rounded,
                              size: 15,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              point,
                              style: AppText.body12.copyWith(height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _insightSection({
    required IconData icon,
    required String title,
    required String body,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.tan,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 17, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppText.inter(
                  size: 13,
                  weight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                body,
                style: AppText.body13.copyWith(height: 1.56),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _compactMetaRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppText.inter(
                  size: 11,
                  weight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppText.inter(
                  size: 12,
                  color: AppColors.ink,
                  height: 1.48,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Shop? _findMatchedShop(String name) {
    final shops = widget.shopViewModel?.allShops ?? const <Shop>[];
    final target = name.trim().toLowerCase();
    if (target.isEmpty || shops.isEmpty) return null;
    for (final shop in shops) {
      if (shop.name.trim().toLowerCase() == target) return shop;
    }
    for (final shop in shops) {
      final candidate = shop.name.trim().toLowerCase();
      if (candidate.isNotEmpty &&
          (candidate.contains(target) || target.contains(candidate))) {
        return shop;
      }
    }
    return null;
  }

  Widget _shopActionChip(String shopName, String insightTitle) {
    final matched = _findMatchedShop(shopName);
    final shopVm = widget.shopViewModel;
    final canOpenShop = matched != null && shopVm != null;
    final radius = BorderRadius.circular(12);
    return Material(
      color: AppColors.tan,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: () {
          if (canOpenShop) {
            openShopProfile(context, matched, shopVm);
          } else {
            openWhatsApp(
              context,
              sumber: 'mobile-ai-kurator',
              message:
                  'Halo Paguyuban Keramik Dinoyo, saya ingin informasi tentang $shopName dari rekomendasi AI Kurator untuk $insightTitle.',
            );
          }
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.storefront_outlined,
                  size: 15,
                  color: AppColors.primaryDark,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    shopName,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.inter(
                      size: 12,
                      weight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  canOpenShop
                      ? Icons.chevron_right_rounded
                      : Icons.chat_bubble_outline_rounded,
                  size: 15,
                  color: AppColors.primaryDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _historyView() {
    final list = widget.viewModel.savedInsights;
    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.tan,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.bookmarks_outlined,
                  size: 28,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text('Belum Ada Insight Tersimpan', style: AppText.h3),
              const SizedBox(height: 6),
              Text(
                'Mulai konsultasi pada tab "Tanya Kurator" untuk menyimpan kurasi karya keramik Dinoyo.',
                textAlign: TextAlign.center,
                style: AppText.body13,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = list[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: PillChip(item.category),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SquareIconButton(
                    icon: Icons.delete_outline_rounded,
                    tooltip: 'Hapus insight',
                    size: 44,
                    background: AppColors.surfaceMuted,
                    color: AppColors.brick,
                    onPressed: () => widget.viewModel.removeInsight(item.id),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                item.title,
                style: AppText.serif(
                  size: 17,
                  weight: FontWeight.w700,
                  height: 1.26,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.ceramicRecommendation,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.body12.copyWith(height: 1.5),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: AppColors.border),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.estimatedBudget,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.inter(
                        size: 12,
                        weight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppButton(
                    label: 'Buka Detail',
                    variant: AppButtonVariant.outline,
                    trailingIcon: Icons.arrow_forward_rounded,
                    expand: false,
                    minHeight: 44,
                    fontSize: 12,
                    onPressed: () {
                      widget.viewModel.selectInsight(item);
                      setState(() => _tabIndex = 0);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
