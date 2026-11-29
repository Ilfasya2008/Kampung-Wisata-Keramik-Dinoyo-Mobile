import '../../domain/entities/shop.dart';

class ShopModel extends Shop {
  const ShopModel({
    required super.id,
    required super.name,
    required super.specialty,
    required super.address,
    required super.hours,
    required super.workshop,
    super.categoryKeys,
    super.established,
    super.about,
    super.whatsapp,
    super.active,
    super.imageAsset,
    super.coordinates,
    super.galleryImages,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'specialty': specialty,
        'address': address,
        'hours': hours,
        'workshop': workshop.name,
        'categoryKeys': categoryKeys,
        'established': established,
        'about': about,
        'whatsapp': whatsapp,
        'active': active,
        'imageAsset': imageAsset,
        'coordinates': coordinates,
        'galleryImages': galleryImages,
      };

  factory ShopModel.fromJson(Map<String, dynamic> json) {
    WorkshopStatus parseWorkshop(String? val) {
      return WorkshopStatus.values.firstWhere(
        (e) => e.name == val,
        orElse: () => WorkshopStatus.tersedia,
      );
    }

    return ShopModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      specialty: json['specialty'] ?? '',
      address: json['address'] ?? '',
      hours: json['hours'] ?? '08.00 - 16.00 WIB',
      workshop: parseWorkshop(json['workshop']),
      categoryKeys: (json['categoryKeys'] as List?)?.map((e) => e.toString()).toList() ?? [],
      established: json['established'],
      about: json['about'] ?? '',
      whatsapp: json['whatsapp'] ?? '',
      active: json['active'] ?? true,
      imageAsset: json['imageAsset'],
      coordinates: json['coordinates'],
      galleryImages: (json['galleryImages'] as List?)
              ?.whereType<String>()
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const <String>[],
    );
  }

  Shop toDomain() => Shop(
        id: id,
        name: name,
        specialty: specialty,
        address: address,
        hours: hours,
        workshop: workshop,
        categoryKeys: categoryKeys,
        established: established,
        about: about,
        whatsapp: whatsapp,
        active: active,
        imageAsset: imageAsset,
        coordinates: coordinates,
        galleryImages: galleryImages,
      );

  Shop toDomainWithCoordinates(String? publicCoordinates) => Shop(
        id: id,
        name: name,
        specialty: specialty,
        address: address,
        hours: hours,
        workshop: workshop,
        categoryKeys: categoryKeys,
        established: established,
        about: about,
        whatsapp: whatsapp,
        active: active,
        imageAsset: imageAsset,
        coordinates: publicCoordinates ?? coordinates,
        galleryImages: galleryImages,
      );

  factory ShopModel.fromPublicApi(
    Map<String, dynamic> row, {
    String? coordinates,
  }) {
    final rawAddress = row['alamat']?.toString().trim() ?? '';
    final address = rawAddress.isNotEmpty
        ? rawAddress
        : [row['lokasiGang'], row['wilayah']]
            .map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty && e != '-')
            .join(', ');

    final rawFoto = row['foto']?.toString().trim() ?? '';
    final categories = (row['kategori'] as List?)
            ?.map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty)
            .toList() ??
        const <String>[];
    final gallery = (row['galeri'] as List?)
            ?.whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList() ??
        const <String>[];

    final hasWorkshop =
        categories.any((c) => c.toLowerCase().contains('workshop'));

    return ShopModel(
      id: row['slug']?.toString().trim() ?? '',
      name: row['nama']?.toString().trim() ?? '',
      specialty: row['spesialisasi']?.toString().trim() ?? '',
      address: address,
      hours: row['jamBuka']?.toString().trim() ?? '',
      workshop:
          hasWorkshop ? WorkshopStatus.tersedia : WorkshopStatus.tidakTersedia,
      categoryKeys: categories,
      established: _parseEstablished(row['tahunBerdiri']),
      about: row['deskripsi']?.toString().trim() ?? '',
      whatsapp: row['whatsapp']?.toString().trim() ?? '',
      imageAsset: rawFoto.isNotEmpty ? rawFoto : null,
      coordinates: coordinates ?? _parseCoordinates(row['koordinat']),
      galleryImages: gallery,
    );
  }

  static String? _parseEstablished(Object? raw) {
    if (raw is int) return raw > 0 ? raw.toString() : null;
    if (raw is num) return raw > 0 ? raw.toInt().toString() : null;
    final str = raw?.toString().trim() ?? '';
    if (str.isEmpty || str == '0') return null;
    final parsed = int.tryParse(str);
    if (parsed != null) return parsed > 0 ? parsed.toString() : null;
    return str;
  }

  static String? _parseCoordinates(Object? raw) {
    final text = raw is Map
        ? '${raw['latitude']},${raw['longitude']}'
        : raw?.toString();
    if (text == null) return null;
    final parts = text.split(',');
    if (parts.length != 2) return null;
    final lat = double.tryParse(parts[0].trim());
    final lng = double.tryParse(parts[1].trim());
    return lat != null &&
            lng != null &&
            lat >= -90 &&
            lat <= 90 &&
            lng >= -180 &&
            lng <= 180
        ? '$lat,$lng'
        : null;
  }

  factory ShopModel.fromDomain(Shop s) => ShopModel(
        id: s.id,
        name: s.name,
        specialty: s.specialty,
        address: s.address,
        hours: s.hours,
        workshop: s.workshop,
        categoryKeys: s.categoryKeys,
        established: s.established,
        about: s.about,
        whatsapp: s.whatsapp,
        active: s.active,
        imageAsset: s.imageAsset,
        coordinates: s.coordinates,
        galleryImages: s.galleryImages,
      );
}
