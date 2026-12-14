import 'package:flutter/widgets.dart';

/// نظام المسافات المبني على شبكة 8 نقاط وحواف مستديرة 16-20
abstract final class AppSpacing {
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  // Touch target minimum for accessibility
  static const double minTouchTarget = 48.0;

  // Border Radius (16 - 20)
  static const double radiusSm = 12.0;
  static const double radiusMd = 16.0;
  static const double radiusLg = 20.0;
  static const double radiusPill = 100.0;

  static const BorderRadius borderRadiusMd = BorderRadius.all(
    Radius.circular(radiusMd),
  );
  static const BorderRadius borderRadiusLg = BorderRadius.all(
    Radius.circular(radiusLg),
  );

  // Responsive Breakpoints
  static const double mobileMaxWidth = 600.0;
  static const double tabletMaxWidth = 1024.0;
  static const double maxContentWidth = 1200.0;
}
