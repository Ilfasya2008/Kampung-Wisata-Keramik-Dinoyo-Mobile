import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/launcher.dart';
import '../../../../widgets/common.dart';
import '../../../../widgets/shop_cards.dart' show ShopImage;
import '../../domain/entities/product.dart';
import '../../domain/entities/shop.dart';
import '../viewmodels/shop_viewmodel.dart';

class ShopProfileScreen extends StatefulWidget {
  final Shop shop;
  final ShopViewModel shopViewModel;
  const ShopProfileScreen({
    super.key,
    required this.shop,
    required this.shopViewModel,
  });

  @override
  State<ShopProfileScreen> createState() => _ShopProfileScreenState();
}

class _ShopProfileScreenState extends State<ShopProfileScreen> {
  late Shop _shop;
  List<Product>? _products;
  Object? _productsError;
  bool _productsLoading = true;

  @override
  void initState() {
    super.initState();
    _shop = widget.shop;
    widget.shopViewModel.getShopWithPublicLocation(widget.shop.id).then((shop) {
      if (mounted && shop != null) setState(() => _shop = shop);
    }).catchError((_) {});
    _loadProducts();
  }
  Future<void> _loadProducts() async {
    if (mounted && (!_productsLoading || _productsError != null)) {
      setState(() {
        _productsLoading = true;
        _productsError = null;
      });
    }
    try {
      final products = await widget.shopViewModel.getPublicProducts(widget.shop.id);
      if (mounted) setState(() { _products = products; _productsLoading = false; });
    } catch (error) {
      if (mounted) setState(() { _productsError = error; _productsLoading = false; });
    }
  }
  final _keys = List.generate(4, (_) => GlobalKey());
  int _tab = 0;

  static const _tabs = ['Tentang', 'Galeri', 'Katalog', 'Kunjungan'];

  void _goToTab(int i) {
    setState(() => _tab = i);
    final ctx = _keys[i].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = _shop;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _hero(context, shop),
                  _tabBar(),
                  _section(_keys[0], _about(shop)),
                  _section(_keys[1], _gallery(shop)),
                  _section(_keys[2], _catalog()),
                  _section(_keys[3], _visitInfo(shop)),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          _actionBar(context, shop),
        ],
      ),
    );
  }

  Widget _section(GlobalKey key, Widget child) =>
      Container(key: key, child: child);

  String _compactHours(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '-';
    final match = RegExp(r'(\d{1,2}[.:]\d{2})\s*[-–]\s*(\d{1,2}[.:]\d{2})')
        .firstMatch(trimmed);
    if (match != null) return '${match.group(1)}–${match.group(2)}';
    return trimmed
        .replaceAll(RegExp(r'\s*WIB\b', caseSensitive: false), '')
        .trim();
  }

  Widget _hero(BuildContext context, Shop shop) {
    final hoursShort = _compactHours(shop.hours);
    final subtitleParts = [
      if (shop.specialty.isNotEmpty)
        'Spesialis ${shop.specialty}'
      else if (shop.address.isNotEmpty)
        shop.address,
      if (shop.established != null && shop.established!.isNotEmpty)
        'Est. ${shop.established}',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            ShopImage(
              src: shop.imageAsset,
              label: '[ FOTO SAMPUL TOKO / WORKSHOP ]',
              height: 270,
              width: double.infinity,
            ),
            const Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 100,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x66000000), Colors.transparent],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: -1,
              height: 24,
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(28)),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              top: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      SquareIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Kembali',
                        shadow: true,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      const Spacer(),
                      ListenableBuilder(
                        listenable: widget.shopViewModel,
                        builder: (context, _) {
                          final isFav =
                              widget.shopViewModel.isFavorite(shop.id);
                          return SquareIconButton(
                            icon: isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFav ? AppColors.brick : AppColors.ink,
                            tooltip: 'Favorit',
                            shadow: true,
                            onPressed: () {
                              widget.shopViewModel.toggleFavorite(shop.id);
                              showToast(
                                context,
                                widget.shopViewModel.isFavorite(shop.id)
                                    ? 'Ditambahkan ke favorit'
                                    : 'Dihapus dari favorit',
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                shop.name,
                style: AppText.serif(size: 24, weight: FontWeight.w700),
              ),
              if (subtitleParts.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  subtitleParts.join(' • '),
                  style: AppText.body13,
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  PillChip(
                    shop.workshop.label,
                    icon: shop.workshop == WorkshopStatus.tersedia
                        ? Icons.check_circle_outline_rounded
                        : Icons.info_outline_rounded,
                    background: shop.workshop.background,
                    foreground: shop.workshop.foreground,
                    fontSize: 11,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                  ),
                  if (shop.address.isNotEmpty)
                    PillChip(
                      shop.address,
                      icon: Icons.place_outlined,
                      fontSize: 11,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: gapped(
                    [
                      _quickInfo(Icons.schedule_rounded, hoursShort, 'Jam buka'),
                      _quickInfo(
                        Icons.groups_outlined,
                        shop.workshop == WorkshopStatus.tersedia
                            ? 'Tersedia'
                            : 'Tidak ada',
                        'Workshop',
                      ),
                      _quickInfo(
                        Icons.storefront_outlined,
                        shop.established != null &&
                                shop.established!.isNotEmpty
                            ? 'Sejak ${shop.established}'
                            : '-',
                        'Berdiri',
                      ),
                    ],
                    8,
                    horizontal: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quickInfo(IconData icon, String value, String label) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.tan,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: AppText.inter(size: 12, weight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppText.inter(size: 10, color: AppColors.muted)),
        ],
      ),
    ),
  );

  Widget _tabBar() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(color: AppColors.border),
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _tabs.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == _tab,
                label: _tabs[i],
                child: InkWell(
                  onTap: () => _goToTab(i),
                  child: SizedBox(
                    height: 48,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          _tabs[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.inter(
                            size: 13,
                            weight:
                                i == _tab ? FontWeight.w700 : FontWeight.w600,
                            color:
                                i == _tab ? AppColors.primary : AppColors.muted,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            width: i == _tab ? 32 : 0,
                            height: 3,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
  Widget _about(Shop shop) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Tentang Toko', fontSize: 18),
          const SizedBox(height: 10),
          Text(
                shop.about.isNotEmpty ? shop.about : 'Informasi toko lainnya belum tersedia.',
            style: AppText.body14.copyWith(height: 1.6),
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Lokasi Toko',
            fontSize: 18,
            actionLabel: 'Buka Maps',
            onAction: () => openMaps(
              context,
              '${shop.name}, ${shop.address}, Dinoyo, Kota Malang',
              coordinates: shop.coordinates,
            ),
          ),
          const SizedBox(height: 10),
          _shopMap(shop),
          if (shop.address.isNotEmpty || shop.coordinates != null) ...[
            const SizedBox(height: 10),
            if (shop.address.isNotEmpty)
              Text(shop.address, style: AppText.body12),
            if (shop.coordinates != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.my_location,
                      size: 14, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text('Koordinat: ${shop.coordinates}',
                      style: AppText.inter(size: 11, color: AppColors.muted)),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  LatLng _center(Shop shop) {
    final parts = shop.coordinates?.split(',');
    if (parts != null && parts.length == 2) {
      final lat = double.tryParse(parts[0].trim());
      final lng = double.tryParse(parts[1].trim());
      if (lat != null && lng != null) return LatLng(lat, lng);
    }
    return const LatLng(
        AppConstants.dinoyoLatitude, AppConstants.dinoyoLongitude);
  }

  Widget _shopMap(Shop shop) {
    final center = _center(shop);
    return Container(
      height: 210,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(child: Semantics(
        label:
            'Peta OpenStreetMap lokasi ${shop.name}. Geser dan cubit untuk menggeser atau memperbesar peta.',
        child: ExcludeSemantics(
          child: FlutterMap(
            key: ValueKey('${center.latitude},${center.longitude}'),
            options: MapOptions(
              initialCenter: center,
              initialZoom: 17,
              interactionOptions:
                  const InteractionOptions(flags: InteractiveFlag.all),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'kampung_wisata_keramik_dinoyo_app',
                errorTileCallback: (_, _, _) {},
                tileDisplay: const TileDisplay.fadeIn(),
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: center,
                    width: 42,
                    height: 48,
                    alignment: Alignment.topCenter,
                    child: const Icon(
                      Icons.location_pin,
                      color: AppColors.primary,
                      size: 42,
                      shadows: [Shadow(color: Colors.black38, blurRadius: 6)],
                    ),
                  ),
                ],
              ),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('© OpenStreetMap contributors'),
                ],
                alignment: AttributionAlignment.bottomRight,
              ),
            ],
          ),
        ),
      )),
          Positioned(
            left: 12,
            bottom: 12,
            child: Material(
              color: AppColors.white,
              elevation: 2,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => openMaps(
                  context,
                  '${shop.name}, ${shop.address}, Dinoyo, Kota Malang',
                  coordinates: shop.coordinates,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.map_outlined,
                            size: 16, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Text('Google Maps',
                            style: AppText.inter(
                                size: 12,
                                weight: FontWeight.w600,
                                color: AppColors.primaryDark)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gallery(Shop shop) {
    final images = shop.galleryImages;
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Text('Galeri Workshop & Karya',
                      style: AppText.serif(size: 19, weight: FontWeight.w700)),
                ),
                if (images.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  PillChip('${images.length} foto'),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (images.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.tan,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.photo_library_outlined,
                        size: 22,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Belum ada foto galeri workshop & karya untuk toko ini.',
                        style: AppText.body13,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SizedBox(
              height: 148,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: images.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final url = images[index];
                  return Semantics(
                    button: true,
                    label: 'Lihat foto galeri ${index + 1}',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _openGalleryLightbox(context, url),
                      child: Container(
                        width: 148,
                        height: 148,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ShopImage(
                              src: url,
                              label: 'Foto Galeri',
                              width: 148,
                              height: 148,
                            ),
                            Positioned(
                              right: 8,
                              bottom: 8,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: const BoxDecoration(
                                  color: Color(0x99261A14),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.zoom_in_rounded,
                                    size: 18, color: AppColors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
  void _openGalleryLightbox(BuildContext context, String url) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(dialogContext).pop(),
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: Center(
                    child: GestureDetector(
                      onTap: () {},
                      child: _lightboxImage(url),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: IconButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      tooltip: 'Tutup',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                        foregroundColor: AppColors.white,
                      ),
                      icon: const Icon(Icons.close),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lightboxImage(String url) {
    Widget err(BuildContext _, Object _, StackTrace? _) =>
        const ImagePlaceholder(label: 'Foto Galeri', width: 260, height: 260, radius: 16);
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(url, fit: BoxFit.contain, errorBuilder: err);
    }
    if (url.startsWith('assets/')) {
      return Image.asset(url, fit: BoxFit.contain, errorBuilder: err);
    }
    return const ImagePlaceholder(label: 'Foto Galeri', width: 260, height: 260, radius: 16);
  }

  Widget _catalog() {
    final products = _products;
    Widget stateCard(IconData icon, String text, {Widget? action}) => Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Icon(icon, size: 28, color: AppColors.primary),
              const SizedBox(height: 10),
              Text(text, textAlign: TextAlign.center, style: AppText.body13),
              if (action != null) ...[const SizedBox(height: 12), action],
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Katalog Produk Pilihan',
                  style: AppText.serif(size: 19, weight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              PillChip('${products?.length ?? 0} produk'),
            ],
          ),
          const SizedBox(height: 14),
          if (_productsLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (_productsError != null)
            stateCard(
              Icons.cloud_off_rounded,
              'Katalog gagal dimuat.',
              action: AppButton(
                label: 'Coba lagi',
                icon: Icons.refresh_rounded,
                expand: false,
                minHeight: 44,
                onPressed: _loadProducts,
              ),
            )
          else if (products == null || products.isEmpty)
            stateCard(Icons.inventory_2_outlined, 'Belum ada produk publik.')
          else
            LayoutBuilder(
              builder: (context, c) {
                final w = (c.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final p in products)
                      SizedBox(width: w, child: _productCard(p)),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _productCard(Product p) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ShopImage(
                src: p.imageAsset.isNotEmpty ? p.imageAsset : null,
                label: '[ Foto Produk ]',
                height: 136,
                width: double.infinity,
              ),
              Positioned(
                left: 8,
                top: 8,
                right: 8,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: PillChip(
                    p.category,
                    background: const Color(0xE6FFFFFF),
                    foreground: AppColors.primaryDark,
                    fontSize: 10,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.inter(size: 13, weight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  [p.material, p.technique, p.stockStatus]
                      .where((value) => value.isNotEmpty)
                      .join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.inter(size: 11, color: AppColors.muted),
                ),
                const SizedBox(height: 8),
                Text(
                  p.price ?? 'Hubungi pengrajin',
                  style: AppText.inter(
                    size: p.price != null ? 14 : 12,
                    weight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _visitInfo(Shop shop) {
    Widget row(IconData icon, String text) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.tan,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(text, style: AppText.body13.copyWith(height: 1.55)),
          ),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Informasi Kunjungan & Edukasi',
              style: AppText.serif(size: 19, weight: FontWeight.w700)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.sand,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: gapped([
                row(Icons.schedule_rounded,
                    'Jam operasional: ${shop.hours.isNotEmpty ? shop.hours : "Belum tersedia"}'),
                row(
                  Icons.groups_outlined,
                  shop.workshop == WorkshopStatus.tersedia
                      ? 'Workshop edukasi tersedia untuk rombongan sekolah, instansi & keluarga. Hubungi via WhatsApp untuk reservasi.'
                      : 'Saat ini pengrajin berfokus pada galeri & penjualan produk (belum membuka sesi workshop).',
                ),
              ], 14),
            ),
          ),
        ],
      ),
    );
  }
  Widget _actionBar(BuildContext context, Shop shop) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: AppShadows.bottomBar,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: AppButton(
            label: 'Hubungi via WhatsApp',
            variant: AppButtonVariant.whatsapp,
            icon: Icons.chat_bubble_outline_rounded,
            minHeight: 50,
            expand: true,
            onPressed: () => openWhatsApp(
              context,
              phone: shop.whatsapp,
              tokoSlug: shop.id,
              sumber: 'mobile-shop-profile-kontak',
              message:
                  'Halo ${shop.name}, saya tertarik dengan produk keramik Anda.',
            ),
          ),
        ),
      ),
    );
  }
}
