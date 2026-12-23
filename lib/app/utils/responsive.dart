import 'package:flutter/widgets.dart';

/// Responsive helpers ensuring comfortable layout across small Android phones,
/// tall iPhones, foldables, and tablets without overflow issues.
class Responsive {
  Responsive._();

  static const double maxContentWidth = 640;
  static const double compactBreakpoint = 360;

  static bool isCompactWidth(BuildContext context) =>
      MediaQuery.sizeOf(context).width < compactBreakpoint;

  static EdgeInsets horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 768) {
      return const EdgeInsets.symmetric(horizontal: 24);
    }
    if (width < compactBreakpoint) {
      return const EdgeInsets.symmetric(horizontal: 12);
    }
    return const EdgeInsets.symmetric(horizontal: 16);
  }

  /// Centers content on wide tablets/web while remaining full-width on phones.
  static Widget centeredContainer({required Widget child}) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxContentWidth),
        child: child,
      ),
    );
  }
}
