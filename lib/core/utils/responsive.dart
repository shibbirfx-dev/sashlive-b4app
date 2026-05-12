import 'package:flutter/material.dart';

/// Responsive layout breakpoints for SashLive.
///
/// Usage:
/// ```dart
/// if (Responsive.isTablet(context)) {
///   // tablet layout
/// }
/// ```
class Responsive {
  static const double kPhoneBreakpoint = 600.0;
  static const double kTabletBreakpoint = 900.0;

  static bool isPhone(BuildContext context) =>
      MediaQuery.of(context).size.width < kPhoneBreakpoint;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= kPhoneBreakpoint &&
      MediaQuery.of(context).size.width < kTabletBreakpoint;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= kTabletBreakpoint;

  /// Returns a value based on screen size.
  static T value<T>(BuildContext context,
      {required T phone, T? tablet, T? desktop,}) {
    if (isDesktop(context) && desktop != null) return desktop;
    if (isTablet(context) && tablet != null) return tablet;
    return phone;
  }
}
