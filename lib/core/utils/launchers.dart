import 'package:url_launcher/url_launcher.dart';

/// Maps link for navigation. Priority: the server's `maps_url`, then
/// coordinates, then an address search. Returns null if there is nothing to go on.
Uri? buildMapsUri({
  String? mapsUrl,
  double? latitude,
  double? longitude,
  String? query,
}) {
  final direct = mapsUrl == null ? null : Uri.tryParse(mapsUrl.trim());
  if (direct != null && isTrustedMapsUri(direct)) return direct;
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

/// Only real map links are opened from server data: `geo:`, or https on a known map
/// host. Anything else (another site, plain http) falls back to coordinates/address.
bool isTrustedMapsUri(Uri uri) {
  if (uri.scheme == 'geo') return true;
  if (uri.scheme != 'https' || uri.hasPort && uri.port != 443) return false;
  final host = uri.host.toLowerCase();
  final path = uri.path.toLowerCase();
  // google.com, google.co.ke, ... with a /maps path; maps.google.*; short links; Apple; Waze.
  final google = RegExp(r'^(www\.)?google\.[a-z]{2,3}(\.[a-z]{2})?$').hasMatch(host);
  final mapsGoogle = RegExp(r'^maps\.google\.[a-z]{2,3}(\.[a-z]{2})?$').hasMatch(host);
  return (google && path.startsWith('/maps')) ||
      mapsGoogle ||
      host == 'maps.app.goo.gl' ||
      (host == 'goo.gl' && path.startsWith('/maps')) ||
      host == 'maps.apple.com' ||
      host == 'waze.com' ||
      host == 'www.waze.com' ||
      host == 'ul.waze.com';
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
