import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'dart:async';
import 'dart:convert';

import 'package:url_launcher/url_launcher.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/core/constants/app_constants.dart';

/// TODO: put the village's general WhatsApp number here (digits only, with
/// country code), e.g. '6281234567890'. The Figma design only has the
/// placeholder "08xx-xxxx-xxxx".
const String kVillageWhatsApp = AppConstants.defaultWhatsApp;
void _trackWhatsappClick(String tokoSlug, String sumber) {
  unawaited(
    http
        .post(
          Uri.parse('${AppConstants.analyticsApiBaseUrl}/analytics/whatsapp'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'tokoSlug': tokoSlug, 'sumber': sumber}),
        )
        .catchError((_) => http.Response('', 204)),
  );
}

String? _normalizePhone(String raw) {
  if (raw.toLowerCase().contains('x')) return null; // still a placeholder
  var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.length < 9) return null;
  if (digits.startsWith('0')) digits = '62${digits.substring(1)}';
  return digits;
}

void showToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<void> openWhatsApp(
  BuildContext context, {
  String? phone,
  String? tokoSlug,
  String sumber = 'mobile',
  String message =
      'Halo, saya ingin bertanya tentang Kampung Wisata Keramik Dinoyo.',
}) async {
  final number = _normalizePhone(phone ?? kVillageWhatsApp);
  if (number == null) {
    showToast(context, 'Nomor WhatsApp belum diisi.');
    return;
  }
  final uri = Uri.parse(
    'https://wa.me/$number?text=${Uri.encodeComponent(message)}',
  );
  if (tokoSlug != null && tokoSlug.isNotEmpty) {
    _trackWhatsappClick(tokoSlug, sumber);
  }
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    showToast(context, 'Tidak bisa membuka WhatsApp.');
  }
}

Future<void> openMaps(BuildContext context, String query, {String? coordinates}) async {
  final target = _validCoordinates(coordinates) ? coordinates! : query;
  final uri = Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(target)}',
  );
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    showToast(context, 'Tidak bisa membuka Maps.');
  }
}

bool _validCoordinates(String? value) {
  if (value == null) return false;
  final parts = value.split(',');
  if (parts.length != 2) return false;
  final lat = double.tryParse(parts[0].trim());
  final lng = double.tryParse(parts[1].trim());
  return lat != null && lng != null && lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180;
}
