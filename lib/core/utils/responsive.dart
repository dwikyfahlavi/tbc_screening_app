import 'package:flutter/material.dart';

/// Standard viewport buckets matching `docs/ENGINEERING_STANDARDS.md`.
enum ScreenSize { mobile, tablet, desktop }

/// Centralized responsive breakpoints and max-width constraints.
class Responsive {
  const Responsive._();

  static const double mobileBreakpoint = 600.0;
  static const double desktopBreakpoint = 1024.0;

  static const double authMaxWidth = 460.0;
  static const double dialogMaxWidth = 520.0;
  static const double settingsMaxWidth = 840.0;
  static const double formMaxWidth = 920.0;
  static const double dashboardMaxWidth = 1200.0;

  static ScreenSize screenSizeOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= desktopBreakpoint) return ScreenSize.desktop;
    if (width >= mobileBreakpoint) return ScreenSize.tablet;
    return ScreenSize.mobile;
  }

  static bool isMobile(BuildContext context) =>
      screenSizeOf(context) == ScreenSize.mobile;

  static bool isTablet(BuildContext context) =>
      screenSizeOf(context) == ScreenSize.tablet;

  static bool isDesktop(BuildContext context) =>
      screenSizeOf(context) == ScreenSize.desktop;

  static bool isTabletOrDesktop(BuildContext context) =>
      screenSizeOf(context) != ScreenSize.mobile;

  static double horizontalPadding(BuildContext context) {
    switch (screenSizeOf(context)) {
      case ScreenSize.desktop:
        return 32.0;
      case ScreenSize.tablet:
        return 24.0;
      case ScreenSize.mobile:
        return 16.0;
    }
  }
}

/// Convenience getters on [BuildContext] for responsive layout decisions.
extension ResponsiveContext on BuildContext {
  ScreenSize get screenSize => Responsive.screenSizeOf(this);
  bool get isMobile => Responsive.isMobile(this);
  bool get isTablet => Responsive.isTablet(this);
  bool get isDesktop => Responsive.isDesktop(this);
  bool get isTabletOrDesktop => Responsive.isTabletOrDesktop(this);
}
