import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../theme/app_theme.dart';
import '../../../../widgets/common.dart';
import '../../../../widgets/shop_cards.dart';
import '../viewmodels/shop_viewmodel.dart';

class DirectoryScreen extends StatefulWidget {
  final ShopViewModel viewModel;
  const DirectoryScreen({super.key, required this.viewModel});

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.text = widget.viewModel.searchQuery;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.viewModel.loadPublicCatalog();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _reset(ShopViewModel vm) {
    _search.clear();
    vm.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, child) {
        final vm = widget.viewModel;
        final shops = vm.filteredShops;

        return SafeArea(
          bottom: false,
          child: Column(
            children: [
              const AppTopBar(
                title: 'Direktori Pengrajin',
                subtitle: 'Profil, galeri karya & lokasi toko di Dinoyo',
              ),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: vm.loadPublicCatalog,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const PillChip('Direktori Pengrajin & Toko'),
                            const SizedBox(height: 12),
                            Text('Sentra Galeri & Sanggar Keramik',
                                style: AppText.h2.copyWith(fontSize: 25)),
                            const SizedBox(height: 8),
                            Text(
                              'Temukan pengrajin semi-porselen, gerabah tradisional, dan suvenir khas Kampung Dinoyo.',
                              style: AppText.body13,
                            ),
                          ],
                        ),
                      ),
                      _favoritesSwitcher(vm),
                      _searchBar(vm),
                      _categoryChips(vm),
                      _resultMeta(vm, shops.length),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: vm.loading
                            ? _stateCard(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const CircularProgressIndicator(
                                        color: AppColors.primary),
                                    const SizedBox(height: 16),
                                    Text('Memuat katalog pengrajin...',
                                        style: AppText.body13),
                                  ],
                                ),
                              )
                            : vm.errorMessage != null
                                ? _stateCard(
                                    icon: Icons.cloud_off_rounded,
                                    title: 'Katalog gagal dimuat',
                                    body:
                                        'Katalog gagal dimuat. Periksa koneksi dan coba lagi.',
                                    action: AppButton(
                                      label: 'Coba lagi',
                                      icon: Icons.refresh_rounded,
                                      expand: false,
                                      onPressed: vm.loadPublicCatalog,
                                    ),
                                  )
                                : shops.isEmpty
                                    ? (vm.favoritesOnly && vm.favoriteCount == 0
                                        ? _stateCard(
                                            icon: Icons.favorite_border_rounded,
                                            title:
                                                'Belum ada pengrajin favorit',
                                            body:
                                                'Ketuk ikon hati di halaman detail pengrajin untuk menyimpannya di sini.',
                                            action: AppButton(
                                              label: 'Lihat Semua Pengrajin',
                                              variant: AppButtonVariant.outline,
                                              icon: Icons.storefront_outlined,
                                              expand: false,
                                              onPressed: () =>
                                                  vm.setFavoritesOnly(false),
                                            ),
                                          )
                                        : _stateCard(
                                            icon: Icons.search_off_rounded,
                                            title: 'Tidak ada toko yang cocok.',
                                            body:
                                                'Coba kata kunci atau kategori lain.',
                                            action: AppButton(
                                              label: 'Reset Filter',
                                              variant: AppButtonVariant.outline,
                                              icon:
                                                  Icons.filter_alt_off_rounded,
                                              expand: false,
                                              onPressed: () => _reset(vm),
                                            ),
                                          ))
                                    : Column(
                                        children: gapped([
                                          for (final s in shops)
                                            ShopListCard(
                                                shop: s, viewModel: vm),
                                        ], 16),
                                      ),
                      ),
                      const SizedBox(height: 32),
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

  Widget _stateCard({
    IconData? icon,
    String? title,
    String? body,
    Widget? action,
    Widget? child,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: child ??
          Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.tan,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 26, color: AppColors.primary),
              ),
              const SizedBox(height: 14),
              Text(title ?? '', textAlign: TextAlign.center, style: AppText.h3),
              const SizedBox(height: 6),
              Text(body ?? '',
                  textAlign: TextAlign.center, style: AppText.body13),
              if (action != null) ...[const SizedBox(height: 16), action],
            ],
          ),
    );
  }

  Widget _favoritesSwitcher(ShopViewModel vm) {
    final favActive = vm.favoritesOnly;
    final count = vm.favoriteCount;
    final hasFavs = favActive || count > 0;

    Widget segment({
      required bool active,
      required VoidCallback onTap,
      required Widget child,
      required String semanticLabel,
    }) {
      final radius = BorderRadius.circular(12);
      return Expanded(
        child: Semantics(
          button: true,
          selected: active,
          label: semanticLabel,
          child: Material(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: radius,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 42),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Center(child: child),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            segment(
              active: !favActive,
              onTap: () => vm.setFavoritesOnly(false),
              semanticLabel: 'Semua',
              child: Text(
                'Semua',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.inter(
                  size: 13,
                  weight: FontWeight.w600,
                  color: !favActive ? AppColors.white : AppColors.ink,
                ),
              ),
            ),
            const SizedBox(width: 4),
            segment(
              active: favActive,
              onTap: () => vm.setFavoritesOnly(true),
              semanticLabel: count > 0 ? 'Favorit ($count)' : 'Favorit',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    hasFavs
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 16,
                    color: favActive
                        ? AppColors.white
                        : (count > 0 ? AppColors.brick : AppColors.ink),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      count > 0 ? 'Favorit ($count)' : 'Favorit',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.inter(
                        size: 13,
                        weight: FontWeight.w600,
                        color: favActive ? AppColors.white : AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchBar(ShopViewModel vm) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Container(
        padding: const EdgeInsets.only(left: 14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded,
                size: 20, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _search,
                onChanged: (val) => vm.setSearchQuery(val),
                style: AppText.inter(size: 13),
                decoration: InputDecoration(
                  hintText: 'Cari nama pengrajin, spesialisasi, atau alamat...',
                  hintStyle: AppText.body13,
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            if (_search.text.isNotEmpty)
              SizedBox(
                width: 44,
                height: 44,
                child: IconButton(
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(Icons.close_rounded,
                      size: 18, color: AppColors.muted),
                  onPressed: () {
                    _search.clear();
                    vm.setSearchQuery('');
                  },
                ),
              )
            else
              const SizedBox(width: 14),
          ],
        ),
      ),
    );
  }

  Widget _categoryChips(ShopViewModel vm) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: gapped([
          for (final c in AppConstants.categories)
            FilterPill(
              label: c,
              selected: c == vm.selectedCategory,
              onTap: () => vm.setCategory(c),
            ),
        ], 8, horizontal: true),
      ),
    );
  }

  Widget _resultMeta(ShopViewModel vm, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: PillChip('$count pengrajin',
                icon: Icons.storefront_outlined, fontSize: 12),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'Ubah urutan',
            child: InkWell(
              onTap: () => vm.toggleSort(),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Urutan: ${vm.ascending ? 'A–Z' : 'Z–A'}',
                        style: AppText.inter(
                            size: 12,
                            weight: FontWeight.w600,
                            color: AppColors.primary)),
                    const SizedBox(width: 4),
                    Icon(
                      vm.ascending
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
