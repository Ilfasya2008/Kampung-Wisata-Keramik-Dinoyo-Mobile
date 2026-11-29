import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/services/notification_service.dart';
import '../features/home/presentation/widgets/dinoyo_map_card.dart';
import '../theme/app_theme.dart';
import '../utils/launcher.dart';
import '../widgets/common.dart';
import 'main_shell.dart';

class ContactScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  final NotificationService notificationService;
  const ContactScreen({
    super.key,
    required this.onNavigate,
    required this.notificationService,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const AppTopBar(
            title: 'Kontak & Lokasi',
            subtitle: 'Peta, navigasi Google Maps, dan pusat informasi kampung',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PillChip(
                    'Kontak Resmi & Titik Kunjungan',
                    icon: Icons.place_outlined,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Kunjungi & Hubungi Kampung Keramik Dinoyo',
                    style: AppText.h2.copyWith(fontSize: 25, height: 1.2),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Pusat informasi umum sekretariat Paguyuban Pengrajin Keramik Dinoyo. Untuk transaksi karya atau reservasi workshop toko individual, silakan kunjungi profil sanggar terkait.',
                    style: AppText.body14.copyWith(height: 1.56),
                  ),
                  const SizedBox(height: 16),
                  _directoryCallout(),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'Peta & Navigasi Lokasi'),
                  const SizedBox(height: 12),
                  const DinoyoMapCard(),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'Informasi Sekretariat'),
                  const SizedBox(height: 12),
                  ...gapped([
                    _contactCard(
                      icon: Icons.place_outlined,
                      label: 'Alamat Kampung',
                      value: AppConstants.dinoyoAddress,
                      trailingIcon: Icons.map_outlined,
                      tooltip: 'Buka di Maps',
                      onTrailing: () =>
                          openMaps(context, AppConstants.dinoyoAddress),
                    ),
                    _contactCard(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: 'WhatsApp Paguyuban Dinoyo',
                      value:
                          '${AppConstants.defaultWhatsAppDisplay} · Informasi kunjungan & study tour',
                      trailingIcon: Icons.arrow_outward_rounded,
                      tooltip: 'Chat WhatsApp',
                      onTrailing: () => openWhatsApp(context),
                    ),
                    _contactCard(
                      icon: Icons.language_rounded,
                      label: 'Website Resmi',
                      value: AppConstants.officialWebsiteDisplay,
                      singleLineValue: true,
                      trailingIcon: Icons.arrow_outward_rounded,
                      tooltip: 'Buka website resmi',
                      onTrailing: () => openExternalUrl(
                        context,
                        AppConstants.officialWebsiteUrl,
                        label: 'Website Resmi',
                      ),
                    ),
                    _contactCard(
                      icon: Icons.schedule_rounded,
                      label: 'Jam Layanan Kunjungan',
                      value: AppConstants.operatingHours,
                      statusBadge: const PillChip(
                        'Buka Harian',
                        background: AppColors.okBg,
                        foreground: AppColors.okFg,
                        fontSize: 10,
                      ),
                    ),
                  ], 12),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'Kanal Media Sosial'),
                  const SizedBox(height: 12),
                  Row(
                    children: gapped(
                      [
                        _social(
                          context,
                          Icons.camera_alt_outlined,
                          'Instagram',
                          AppConstants.instagramUrl,
                        ),
                        _social(
                          context,
                          Icons.facebook_outlined,
                          'Facebook',
                          AppConstants.facebookUrl,
                        ),
                        _social(
                          context,
                          Icons.music_note_outlined,
                          'TikTok',
                          AppConstants.tiktokUrl,
                        ),
                      ],
                      8,
                      horizontal: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _directoryCallout() => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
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
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.storefront_outlined,
                    size: 21,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pesan Karya atau Workshop Langsung?',
                        style: AppText.cardTitle,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Buka Direktori Pengrajin untuk menghubungi WhatsApp masing-masing sanggar tanpa perantara.',
                        style: AppText.body12,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Buka Direktori Pengrajin',
              variant: AppButtonVariant.outline,
              trailingIcon: Icons.arrow_forward_rounded,
              minHeight: 46,
              onPressed: () => onNavigate(AppTab.direktori),
            ),
          ],
        ),
      );

  Widget _contactCard({
    required IconData icon,
    required String label,
    required String value,
    bool singleLineValue = false,
    IconData? trailingIcon,
    String? tooltip,
    VoidCallback? onTrailing,
    Widget? statusBadge,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.tan,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 21, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.cardTitle.copyWith(fontSize: 14)),
                const SizedBox(height: 3),
                if (singleLineValue)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      maxLines: 1,
                      softWrap: false,
                      style: AppText.body12.copyWith(height: 1.48),
                    ),
                  )
                else
                  Text(value, style: AppText.body12.copyWith(height: 1.48)),
                if (statusBadge != null) ...[
                  const SizedBox(height: 8),
                  statusBadge,
                ],
              ],
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 8),
            SquareIconButton(
              icon: trailingIcon,
              tooltip: tooltip,
              size: 44,
              background: AppColors.surfaceMuted,
              color: AppColors.primary,
              onPressed: onTrailing,
            ),
          ],
        ],
      ),
    );
  }

  Widget _social(
    BuildContext context,
    IconData icon,
    String label,
    String url,
  ) {
    final radius = BorderRadius.circular(14);
    return Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: AppShadows.card,
        ),
        child: Material(
          color: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: const BorderSide(color: AppColors.border),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: () => openExternalUrl(context, url, label: label),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.inter(
                          size: 12,
                          weight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
