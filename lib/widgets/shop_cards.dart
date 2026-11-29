import 'package:flutter/material.dart';

import '../features/shops/domain/entities/shop.dart';
import '../features/shops/presentation/views/shop_profile_screen.dart';
import '../features/shops/presentation/viewmodels/shop_viewmodel.dart';
import '../theme/app_theme.dart';
import '../utils/launcher.dart';
import 'common.dart';

void openShopProfile(
  BuildContext context,
  Shop shop,
  ShopViewModel shopViewModel,
) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) =>
          ShopProfileScreen(shop: shop, shopViewModel: shopViewModel),
    ),
  );
}

/// Network for http(s), asset for assets/, placeholder otherwise or on error.
class ShopImage extends StatelessWidget {
  final String? src;
  final String label;
  final double? width;
  final double height;
  final double radius;
  const ShopImage({
    super.key,
    required this.src,
    required this.label,
    required this.height,
    this.width,
    this.radius = 0,
  });

  @override
  Widget build(BuildContext context) {
    final s = src;
    final placeholder = ImagePlaceholder(
      label: label,
      width: width,
      height: height,
      radius: radius,
    );
    if (s == null) return placeholder;
    Widget err(BuildContext _, Object _, StackTrace? _) => placeholder;
    Widget fade(BuildContext _, Widget child, int? frame, bool sync) {
      if (sync) return child;
      return AnimatedOpacity(
        opacity: frame == null ? 0 : 1,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: child,
      );
    }

    if (s.startsWith('http://') || s.startsWith('https://')) {
      return Image.network(s,
          width: width,
          height: height,
          fit: BoxFit.cover,
          frameBuilder: fade,
          errorBuilder: err);
    }
    if (s.startsWith('assets/')) {
      return Image.asset(s,
          width: width, height: height, fit: BoxFit.cover, errorBuilder: err);
    }
    return placeholder;
  }
}

void _openProfile(BuildContext context, Shop shop, ShopViewModel? vm) {
  if (vm != null) {
    openShopProfile(context, shop, vm);
  } else {
    Navigator.of(context).pushNamed('/profile_shop', arguments: shop);
  }
}

class ShopListCard extends StatelessWidget {
  final Shop shop;
  final ShopViewModel? viewModel;
  const ShopListCard({super.key, required this.shop, this.viewModel});

  Widget _meta(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 14, color: AppColors.primary),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.body12,
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: radius,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () => _openProfile(context, shop, viewModel),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: ShopImage(
                          src: shop.imageAsset,
                          label: '[ Foto Toko ]',
                          width: 108,
                          height: 118,
                          radius: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  shop.name,
                                  style: AppText.serif(
                                    size: 16.5,
                                    weight: FontWeight.w700,
                                    height: 1.25,
                                  ),
                                ),
                              ),
                              if (viewModel != null) ...[
                                const SizedBox(width: 4),
                                ListenableBuilder(
                                  listenable: viewModel!,
                                  builder: (context, _) {
                                    final isFav =
                                        viewModel!.isFavorite(shop.id);
                                    return IconButton(
                                      onPressed: () =>
                                          viewModel!.toggleFavorite(shop.id),
                                      tooltip: isFav
                                          ? 'Hapus dari favorit'
                                          : 'Tambah ke favorit',
                                      visualDensity: VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 36,
                                        minHeight: 36,
                                      ),
                                      icon: Icon(
                                        isFav
                                            ? Icons.favorite_rounded
                                            : Icons.favorite_border_rounded,
                                        size: 20,
                                        color: isFav
                                            ? AppColors.brick
                                            : AppColors.muted,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (shop.specialty.isNotEmpty)
                            _meta(Icons.sell_outlined, shop.specialty),
                          const SizedBox(height: 4),
                          _meta(Icons.place_outlined, shop.address),
                          const SizedBox(height: 4),
                          if (shop.hours.isNotEmpty)
                            _meta(Icons.schedule, shop.hours),
                          if (shop.workshop != WorkshopStatus.tidakTersedia) ...[
                            const SizedBox(height: 8),
                            WorkshopChip(shop.workshop),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 1, indent: 14, endIndent: 14),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Lihat Profil Toko',
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: () => _openProfile(context, shop, viewModel),
                  ),
                ),
                const SizedBox(width: 8),
                WhatsAppIconButton(
                  semanticLabel: 'Hubungi ${shop.name} via WhatsApp',
                  onPressed: () => openWhatsApp(
                    context,
                    phone: shop.whatsapp,
                    tokoSlug: shop.id,
                    sumber: 'mobile-shop-card',
                    message:
                        'Halo ${shop.name}, saya ingin bertanya seputar keramik.',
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

class ShopPreviewCard extends StatelessWidget {
  final Shop shop;
  final VoidCallback? onTap;
  const ShopPreviewCard({super.key, required this.shop, this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    return Container(
      width: 264,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: radius,
        boxShadow: AppShadows.card,
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ShopImage(
                    src: shop.imageAsset,
                    label: '[ Foto Toko / Workshop ]',
                    height: 148,
                    width: double.infinity,
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              AppColors.ink.withValues(alpha: 0.45),
                            ],
                            stops: const [0.55, 1],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (shop.established != null)
                    Positioned(
                      left: 12,
                      bottom: 10,
                      child: PillChip(
                        'Est. ${shop.established}',
                        background: AppColors.white.withValues(alpha: 0.88),
                        foreground: AppColors.primaryDark,
                      ),
                    )
                  else if (shop.workshop != WorkshopStatus.tidakTersedia)
                    Positioned(
                      left: 12,
                      bottom: 10,
                      child: WorkshopChip(shop.workshop, short: true),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.serif(size: 16.5, height: 1.25),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Spesialis ${shop.specialty.toLowerCase()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body12,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: 'Lihat Profil',
                            variant: AppButtonVariant.outline,
                            fontSize: 12,
                            onPressed: onTap,
                          ),
                        ),
                        const SizedBox(width: 8),
                        WhatsAppIconButton(
                          semanticLabel: 'Hubungi ${shop.name} via WhatsApp',
                          onPressed: () => openWhatsApp(
                            context,
                            phone: shop.whatsapp,
                            tokoSlug: shop.id,
                            sumber: 'mobile-shop-preview',
                            message:
                                'Halo ${shop.name}, saya ingin bertanya seputar keramik.',
                          ),
                        ),
                      ],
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
}