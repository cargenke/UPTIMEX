import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Status-bar icons that read on [background]: light icons on a dark colour, dark on
/// a light one. AppBars pick this themselves; screens without one (photo headers,
/// login, splash) set it with [StatusBarStyle], or they inherit whatever the previous
/// screen left, e.g. dark icons on Today's red header.
SystemUiOverlayStyle statusBarStyleOn(Color background) {
  final dark = ThemeData.estimateBrightnessForColor(background) == Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    // Android uses the icon brightness; iOS uses the bar (background) brightness.
    statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
    statusBarBrightness: dark ? Brightness.dark : Brightness.light,
  );
}

/// Sets the status-bar icon style for the screen area under it.
class StatusBarStyle extends StatelessWidget {
  const StatusBarStyle({required this.background, required this.child, super.key});

  /// The colour the status bar sits on.
  final Color background;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      AnnotatedRegion<SystemUiOverlayStyle>(value: statusBarStyleOn(background), child: child);
}
