import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'main_shell.dart';

/// Screen 06 - Tentang Kami.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key, required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final _paguyubanKey = GlobalKey();

  void _openHistoryTab() {
    widget.onNavigate(AppTab.sejarah);
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppTopBar(
              title: 'Tentang Kami',
              subtitle: 'Paguyuban Pengrajin Keramik Dinoyo',
              showBack: canPop,
              trailing: const ShareButton(),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _hero(),
                    _stats(),
                    _sejarah(),
                    _paguyuban(),
                    _misi(),
                    WorkshopCta(
                      onPressed: () {
                        widget.onNavigate(AppTab.direktori);
                        Navigator.of(context).maybePop();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hero() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.card,
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/paguyuban_banner.jpg',
                height: 204,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ImagePlaceholder(
                  label: '[ Foto Paguyuban Pengrajin Keramik Dinoyo ]',
                  height: 204,
                  radius: 0,
                ),
              ),
            ),
            const SizedBox(height: 18),
            const PillChip(
              'Paguyuban Pengrajin Keramik Dinoyo',
              icon: Icons.verified_outlined,
            ),
            const SizedBox(height: 12),
            Text(
              'Tentang Kampung Wisata Keramik Dinoyo',
              style: AppText.h2.copyWith(fontSize: 26, height: 1.18),
            ),
            const SizedBox(height: 10),
            Text(
              'Platform ini dikelola oleh Paguyuban Pengrajin Keramik Dinoyo — sebuah organisasi lokal yang mewadahi para pengrajin keramik di kawasan Dinoyo sebagai jembatan antara sanggar kriya dan pengunjung dengan visibilitas yang adil serta informasi akurat.',
              style: AppText.body14.copyWith(height: 1.58),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Jelajahi Sejarah',
                    trailingIcon: Icons.arrow_forward_rounded,
                    minHeight: 48,
                    onPressed: _openHistoryTab,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    label: 'Lihat Paguyuban',
                    variant: AppButtonVariant.outline,
                    minHeight: 48,
                    onPressed: () {
                      final ctx = _paguyubanKey.currentContext;
                      if (ctx != null) {
                        Scrollable.ensureVisible(
                          ctx,
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _stats() {
    Widget stat(String value, String label) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.serif(
                    size: 21,
                    weight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppText.body12,
                ),
              ],
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: gapped(
          [
            stat('1930-an', 'Awal Sejarah'),
            stat('30+', 'Pengrajin'),
            stat('12', 'Workshop'),
          ],
          10,
          horizontal: true,
        ),
      ),
    );
  }

  Widget _sejarah() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.card,
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/history_golden.jpg',
                height: 184,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ImagePlaceholder(
                  label: '[ Foto Sejarah Kampung Keramik Dinoyo ]',
                  height: 184,
                  radius: 0,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text('Sejarah Kampung Keramik Dinoyo', style: AppText.h2),
            const SizedBox(height: 10),
            Text(
              'Kampung Wisata Keramik Dinoyo terletak di Jl. MT Haryono IX, Kelurahan Dinoyo, Kota Malang. Sejak era 1950-an, kawasan ini menjadi sentra produksi keramik yang dikenal luas di Jawa Timur. Puluhan pengrajin yang tinggal dan berkarya di kampung ini mewarisi teknik pembuatan keramik dari generasi ke generasi.',
              style: AppText.body13.copyWith(height: 1.58),
            ),
            const SizedBox(height: 10),
            Text(
              'Platform digital ini hadir untuk memperkenalkan kekayaan budaya keramik Dinoyo kepada wisatawan, pelajar, dan masyarakat luas — sekaligus memudahkan mereka menemukan dan menghubungi langsung para pengrajin di kampung ini.',
              style: AppText.body13.copyWith(height: 1.58),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Selengkapnya',
              variant: AppButtonVariant.outline,
              trailingIcon: Icons.arrow_forward_rounded,
              expand: false,
              minHeight: 46,
              onPressed: _openHistoryTab,
            ),
          ],
        ),
      );

  Widget _paguyuban() => Container(
        key: _paguyubanKey,
        width: double.infinity,
        decoration: const BoxDecoration(
          color: AppColors.sand,
          border: Border.symmetric(
            horizontal: BorderSide(color: AppColors.border),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: AppShadows.primaryButton,
                  ),
                  child: const Icon(
                    Icons.groups_outlined,
                    size: 21,
                    color: AppColors.background,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Paguyuban Pengrajin Keramik Dinoyo',
                    style: AppText.h3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Paguyuban berfungsi sebagai wadah kolaborasi pengrajin dan ruang sambut pengunjung, memastikan setiap sanggar mendapat visibilitas setara dan informasi direktori selalu terjaga.',
              style: AppText.body13.copyWith(height: 1.58),
            ),
            const SizedBox(height: 10),
            Text(
              'Selain itu, paguyuban mengoordinasikan kegiatan workshop edukasi sekolah, pameran kriya bersama, dan program pelestarian teknik keramik tradisional.',
              style: AppText.body13.copyWith(height: 1.58),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.card,
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/workshop_action.jpg',
                height: 176,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ImagePlaceholder(
                  label: '[ Foto Kegiatan Paguyuban Pengrajin ]',
                  height: 176,
                  radius: 0,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _misi() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PillChip('Nilai & Komitmen'),
            const SizedBox(height: 10),
            Text('Misi Platform', style: AppText.h2),
            const SizedBox(height: 8),
            Text(
              'Kami menghubungkan pengunjung dengan cerita, pengrajin, dan karya asli Dinoyo melalui pengalaman digital yang jelas, rapi, dan mudah diakses.',
              style: AppText.body13.copyWith(height: 1.58),
            ),
            const SizedBox(height: 16),
            ...gapped(const [
              FeatureCard(
                icon: Icons.menu_book_outlined,
                iconBackground: AppColors.primary,
                title: 'Pelestarian Budaya',
                description:
                    'Mendokumentasikan dan mempromosikan warisan keramik tradisional Dinoyo agar tetap dikenal generasi mendatang.',
              ),
              FeatureCard(
                icon: Icons.chat_bubble_outline_rounded,
                iconBackground: AppColors.sage,
                title: 'Koneksi Langsung',
                description:
                    'Memudahkan pengunjung menemukan dan menghubungi pengrajin secara langsung tanpa perantara.',
              ),
              FeatureCard(
                icon: Icons.grid_view_rounded,
                iconBackground: AppColors.brick,
                title: 'Edukasi & Workshop',
                description:
                    'Menyediakan informasi workshop edukasi bagi pelajar, wisatawan, dan masyarakat yang ingin belajar membuat keramik.',
              ),
            ], 12),
          ],
        ),
      );
}
