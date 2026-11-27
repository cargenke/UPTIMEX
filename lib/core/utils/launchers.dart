import 'package:url_launcher/url_launcher.dart';

/// Maps link for navigation. Priority: the server's `maps_url`, then
/// coordinates, then an address search. Returns null if there is nothing to go on.
Uri? buildMapsUri({
  String? mapsUrl,
  double? latitude,
  double? longitude,
  String? query,
}) {
  final direct = mapsUrl == null ? null : Uri.tryParse(mapsUrl);
  if (direct != null && (direct.scheme == 'https' || direct.scheme == 'http' || direct.scheme == 'geo')) {
    return direct;
  }
  if (latitude != null && longitude != null) {
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '$latitude,$longitude',
    });
  }
  final q = query?.trim();
  if (q != null && q.isNotEmpty) {
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': q,
    });
  }
  return null;
}

/// `tel:` link with spaces and punctuation removed. Null unless it looks like a number.
Uri? buildTelUri(String? phone) {
  if (phone == null) return null;
  final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
  if (RegExp(r'^\+?\d{6,15}$').hasMatch(cleaned)) return Uri(scheme: 'tel', path: cleaned);
  return null;
}

/// Opens [uri] in an external app (dialler, Google Maps, browser).
Future<bool> openExternal(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object {
    return false;
  }
}
