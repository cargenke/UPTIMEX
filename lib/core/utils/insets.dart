import 'package:flutter/widgets.dart';

extension SafeBottomPadding on EdgeInsets {
  /// Adds the system bottom inset (gesture bar / 3-button nav) to this padding, so the
  /// last item of a scrolling page clears it when Android draws edge to edge.
  /// Zero inside a shell with a bottom NavigationBar (it already took the inset) and
  /// while the keyboard is open.
  EdgeInsets withSafeBottom(BuildContext context) => copyWith(bottom: bottom + MediaQuery.paddingOf(context).bottom);
}
