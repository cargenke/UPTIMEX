// Builds the generated branding images from the official sources in
// assets/branding/ (logo1.png, app_icon_1024.png). The sources are never changed,
// and nothing is redrawn: the logo and badge are only cropped, scaled and centred.
//
//   dart run tool/make_brand_images.dart
//   dart run flutter_native_splash:create
//   dart run flutter_launcher_icons
//
// The sources are small (logo 300 px wide, badge 81 px), so the enlarged images
// are slightly soft. Re-run this when marketing supplies high-resolution files.
import 'dart:io';
import 'dart:math';

import 'package:image/image.dart' as img;

const _dir = 'assets/branding';

img.Image _read(String name) => img.decodePng(File('$_dir/$name').readAsBytesSync())!;

void _write(String name, img.Image image, String note) {
  File('$_dir/$name').writeAsBytesSync(img.encodePng(image));
  stdout.writeln('$_dir/$name: $note');
}

img.Image _centre(img.Image src, int canvas, int width, {img.Color? background}) {
  final h = (src.height * width / src.width).round();
  final scaled = img.copyResize(src, width: width, height: h, interpolation: img.Interpolation.cubic);
  final out = img.Image(width: canvas, height: canvas, numChannels: 4);
  if (background != null) img.fill(out, color: background);
  img.compositeImage(out, scaled, dstX: (canvas - width) ~/ 2, dstY: (canvas - h) ~/ 2);
  return out;
}

/// The round C&G badge: the bounding box of its red pixels (which leaves out any
/// stray marks), plus a small margin for the dark rim.
img.Image _badge(img.Image src) {
  var minX = src.width;
  var minY = src.height;
  var maxX = 0;
  var maxY = 0;
  for (final p in src) {
    if (p.a > 100 && p.r > 120 && p.r > p.g + 60 && p.r > p.b + 60) {
      minX = min(minX, p.x);
      minY = min(minY, p.y);
      maxX = max(maxX, p.x);
      maxY = max(maxY, p.y);
    }
  }
  final m = ((maxX - minX) * 0.06).round();
  final x = max(0, minX - m);
  final y = max(0, minY - m);
  final w = min(src.width - x, maxX - minX + 1 + 2 * m);
  final h = min(src.height - y, maxY - minY + 1 + 2 * m);
  return img.copyCrop(src, x: x, y: y, width: w, height: h);
}

void main() {
  // Android 12+ splash: shown inside a circle (the inner 2/3 of the square), so the
  // wide logo is scaled to fit that circle with a small margin.
  final logo = _read('logo1.png');
  const splash = 960;
  final halfDiagonal = sqrt(pow(logo.width / 2, 2) + pow(logo.height / 2, 2));
  final splashWidth = (logo.width * (splash / 3 * 0.92) / halfDiagonal).round();
  _write('splash_android12.png', _centre(logo, splash, splashWidth), 'logo $splashWidth px wide on $splash');

  // Launcher icon: the badge fills ~70% of the icon, on white (iOS has no transparency).
  final badge = _badge(_read('app_icon_1024.png'));
  final white = img.ColorRgba8(255, 255, 255, 255);
  _write('launcher_icon.png', _centre(badge, 1024, 720, background: white), 'badge 720 px on white 1024');

  // Android adaptive icon foreground: inside the 66% safe zone that every mask shape keeps.
  _write('launcher_icon_foreground.png', _centre(badge, 1024, 600), 'badge 600 px on transparent 1024');
}
