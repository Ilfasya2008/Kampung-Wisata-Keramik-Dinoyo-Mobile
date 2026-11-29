import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'dart:async';
import 'dart:convert';

import 'package:url_launcher/url_launcher.dart';
import 'package:kampung_wisata_keramik_dinoyo_app/core/constants/app_constants.dart';

/// Official Paguyuban Pengrajin Keramik Dinoyo WhatsApp contact (digits with country code).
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

String? normalizeWhatsAppPhone(String raw) {
  if (raw.toLowerCase().contains('x')) return null; // still a placeholder
  var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.length < 9) return null;
  if (digits.startsWith('0')) {
    digits = '62${digits.substring(1)}';
  } else if (digits.startsWith('8')) {
    digits = '62$digits';
  }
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
  final rawPhone = phone ?? kVillageWhatsApp;
  final number = normalizeWhatsAppPhone(rawPhone);
  if (number == null) {
    showToast(
      context,
      phone != null
          ? 'Nomor WhatsApp pemilik toko belum tersedia.'
          : 'Nomor WhatsApp belum diisi.',
    );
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

Future<void> openExternalUrl(
  BuildContext context,
  String url, {
  String? label,
}) async {
  final uri = Uri.tryParse(url);
  if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
    if (context.mounted) {
      showToast(context, 'Tautan ${label ?? 'resmi'} tidak valid.');
    }
    return;
  }
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    showToast(context, 'Tidak bisa membuka ${label ?? 'tautan'}.');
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
