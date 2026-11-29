import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/location_service.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/launcher.dart';
import '../../../../widgets/common.dart';

class DinoyoMapCard extends StatefulWidget {
  const DinoyoMapCard({super.key});

  @override
  State<DinoyoMapCard> createState() => _DinoyoMapCardState();
}

class _DinoyoMapCardState extends State<DinoyoMapCard> {
  static const _dinoyo = LatLng(-7.942721, 112.607425);
  final LocationService _locationService = LocationService();
  bool _isCheckingDistance = false;
  String? _distanceInfo;

  Future<void> _checkDistance() async {
    setState(() => _isCheckingDistance = true);
    final result = await _locationService.calculateDistanceToDinoyo();
    if (mounted) {
      setState(() {
        _isCheckingDistance = false;
        if (result.isSuccess) {
          _distanceInfo = 'Jarak Anda ke Dinoyo: ${result.formattedDistance}';
        } else {
          _distanceInfo = result.statusMessage;
        }
      });
      showToast(context, result.statusMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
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
          Stack(
            children: [
              SizedBox(
                height: 190,
                width: double.infinity,
                child: Semantics(
                  label:
                      'Peta OpenStreetMap Kampung Wisata Keramik Dinoyo. Geser dan cubit untuk menggeser atau memperbesar peta.',
                  child: ExcludeSemantics(
                    child: FlutterMap(
                      options: const MapOptions(
                        initialCenter: _dinoyo,
                        initialZoom: 15,
                        interactionOptions: InteractionOptions(
                          flags: InteractiveFlag.all,
                        ),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName:
                              'kampung_wisata_keramik_dinoyo_app',
                          errorTileCallback: (_, _, _) {},
                          tileDisplay: const TileDisplay.fadeIn(),
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _dinoyo,
                              width: 48,
                              height: 48,
                              child: Center(
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.white,
                                      width: 2.5,
                                    ),
                                    boxShadow: AppShadows.primaryButton,
                                  ),
                                  child: const Icon(
                                    Icons.location_on_rounded,
                                    color: AppColors.background,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        RichAttributionWidget(
                          attributions: [
                            TextSourceAttribution(
                              '© OpenStreetMap contributors',
                            ),
                          ],
                          alignment: AttributionAlignment.bottomRight,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppShadows.card,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.place_rounded,
                          size: 15,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Jl. MT Haryono IX, Dinoyo',
                            overflow: TextOverflow.ellipsis,
                            style: AppText.inter(
                              size: 11,
                              weight: FontWeight.w700,
                              color: AppColors.ink,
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kampung Wisata Keramik Dinoyo',
                  style: AppText.serif(size: 17, weight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(AppConstants.dinoyoAddress, style: AppText.body12),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.my_location_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '-7.942721, 112.607425 · Kota Malang',
                          overflow: TextOverflow.ellipsis,
                          style: AppText.inter(
                            size: 11,
                            weight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_distanceInfo != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.tan,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.near_me_rounded,
                          size: 16,
                          color: AppColors.primaryDark,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _distanceInfo!,
                            style: AppText.inter(
                              size: 12,
                              weight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: _isCheckingDistance
                            ? 'Mendeteksi...'
                            : 'Cek Jarak',
                        icon: Icons.gps_fixed_rounded,
                        variant: AppButtonVariant.outline,
                        fontSize: 12,
                        minHeight: 48,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        onPressed: _isCheckingDistance ? null : _checkDistance,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppButton(
                        label: 'Google Maps',
                        icon: Icons.map_outlined,
                        fontSize: 12,
                        minHeight: 48,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        onPressed: () =>
                            openMaps(context, AppConstants.dinoyoAddress),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
