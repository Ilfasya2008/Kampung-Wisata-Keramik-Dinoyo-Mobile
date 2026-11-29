import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
import '../../../../widgets/common.dart';
import '../../domain/entities/history_era.dart';
import '../viewmodels/history_viewmodel.dart';

class HistoryScreen extends StatefulWidget {
  final HistoryViewModel viewModel;
  final VoidCallback? onOpenDirectory;
  const HistoryScreen({
    super.key,
    required this.viewModel,
    this.onOpenDirectory,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final List<GlobalKey> _keys;

  @override
  void initState() {
    super.initState();
    _keys = List.generate(
      widget.viewModel.eras.length,
      (_) => GlobalKey(),
    );
  }

  void _select(int i) {
    widget.viewModel.selectEra(i);
    if (i < _keys.length) {
      final ctx = _keys[i].currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
          alignment: 0.05,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, child) {
        final eras = widget.viewModel.eras;
        return SafeArea(
          bottom: false,
          child: Column(
            children: [
              const AppTopBar(
                title: 'Sejarah Keramik Dinoyo',
                subtitle: 'Linimasa warisan budaya sejak abad ke-8 hingga kini',
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _header(),
                      _timelineIntro(),
                      _eraChips(eras),
                      _timeline(eras),
                      WorkshopCta(
                        description:
                            'Telusuri langsung jejak sejarah di Kampung Wisata Keramik Dinoyo. Ikuti workshop meja putar dan temui maestro pengrajin di sanggar mereka.',
                        onPressed: widget.onOpenDirectory,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _header() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PillChip(
              'Sentra Warisan Budaya Kota Malang',
              icon: Icons.museum_outlined,
            ),
            const SizedBox(height: 12),
            Text(
              'Jejak Sejarah Keramik Dinoyo',
              style: AppText.h2.copyWith(fontSize: 26, height: 1.18),
            ),
            const SizedBox(height: 10),
            Text(
              'Menyusuri narasi peradaban dari artefak tanah liat era Kerajaan Kanjuruhan (760 M), sentra gerabah kolonial 1930, pabrik percontohan semi-porselen 1957, hingga menjadi Kampung Tematik Edu-Wisata unggulan di Kota Malang.',
              style: AppText.body14.copyWith(height: 1.58),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.card,
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Image.asset(
                    'assets/images/hero_dinoyo.jpg',
                    height: 196,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const ImagePlaceholder(
                      label: '[ Foto Arsip Kampung Keramik Dinoyo ]',
                      height: 196,
                      radius: 0,
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    right: 12,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.ink.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.history_edu_rounded,
                              size: 14,
                              color: AppColors.tan,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Arsip Pameran · Tradisi Tanah Liat & Glasir',
                                overflow: TextOverflow.ellipsis,
                                style: AppText.inter(
                                  size: 11,
                                  weight: FontWeight.w600,
                                  color: AppColors.background,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _timelineIntro() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Garis Waktu Perjalanan Warisan', style: AppText.h3),
            const SizedBox(height: 6),
            Text(
              'Pilih era di bawah ini untuk menelusuri transformasi teknologi tungku, estetika motif miring, dan ketangguhan pengrajin Dinoyo lintas zaman.',
              style: AppText.body13.copyWith(height: 1.55),
            ),
          ],
        ),
      );

  Widget _eraChips(List<HistoryEra> eras) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: Row(
          children: gapped(
            [
              for (var i = 0; i < eras.length; i++)
                FilterPill(
                  label: eras[i].chip,
                  selected: i == widget.viewModel.selectedEraIndex,
                  onTap: () => _select(i),
                ),
            ],
            8,
            horizontal: true,
          ),
        ),
      );

  Widget _timeline(List<HistoryEra> eras) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        children: [
          for (var i = 0; i < eras.length; i++)
            Stack(
              key: i < _keys.length ? _keys[i] : null,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: 46,
                    bottom: i < eras.length - 1 ? 20 : 0,
                  ),
                  child: _eraCard(eras[i], i, eras.length),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  child: _eraBadge(
                    index: i,
                    selected: i == widget.viewModel.selectedEraIndex,
                  ),
                ),
                if (i < eras.length - 1)
                  Positioned(
                    left: 16,
                    top: 38,
                    bottom: 4,
                    child: Container(
                      width: 2,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _eraBadge({required int index, required bool selected}) {
    final label = '${index + 1}'.padLeft(2, '0');
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : AppColors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.primaryDark : AppColors.primary,
          width: 1.5,
        ),
        boxShadow: selected ? AppShadows.primaryButton : const [],
      ),
      child: Text(
        label,
        style: AppText.serif(
          size: 12,
          weight: FontWeight.w700,
          color: selected ? AppColors.background : AppColors.primary,
          height: 1,
        ),
      ),
    );
  }

  Widget _eraCard(HistoryEra era, int i, int total) {
    final isSelected = i == widget.viewModel.selectedEraIndex;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 1.5 : 1,
        ),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: PillChip(
                  era.period,
                  background: isSelected ? AppColors.tan : AppColors.surfaceMuted,
                  foreground: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Era ${i + 1}/$total',
                style: AppText.inter(
                  size: 11,
                  weight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            era.title,
            style: AppText.serif(
              size: 19,
              weight: FontWeight.w700,
              height: 1.26,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              era.imageAsset,
              height: 152,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => ImagePlaceholder(
                label: '[ Foto: ${era.title} ]',
                height: 152,
                radius: 0,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            era.description,
            style: AppText.inter(
              size: 13,
              color: AppColors.muted,
              height: 1.58,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.tan,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.auto_stories_outlined,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Makna Warisan Budaya',
                        style: AppText.inter(
                          size: 11,
                          weight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        era.culturalSignificance,
                        style: AppText.inter(
                          size: 12,
                          weight: FontWeight.w500,
                          color: AppColors.ink,
                          height: 1.48,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: AppColors.border),
          ),
          Text(
            'Catatan Sejarah Kunci',
            style: AppText.inter(
              size: 12,
              weight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          for (final m in era.keyMilestones)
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
                      m,
                      style: AppText.body12.copyWith(height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
