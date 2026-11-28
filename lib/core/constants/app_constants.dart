import 'package:restman_maity/core/constants/app_color.dart';
import 'package:flutter/material.dart';

final lightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: AppColor.background,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColor.primary,
    brightness: Brightness.light,
    surface: AppColor.surface,
    onSurface: AppColor.text,
  ),
  dividerColor: AppColor.border,
);

final darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: AppColor.darkBackground,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColor.darkPrimary,
    brightness: Brightness.dark,
    surface: AppColor.darkSurface,
    onSurface: AppColor.darkText,
  ),
  dividerColor: AppColor.darkBorder,
);


/// Spacing scale used for padding and gaps.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

/// Border radius scale.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;
}

/// App-wide defaults and option lists.
abstract final class AppDefaults {
  static const String appName = 'API Monitor';
  static const String appVersion = '1.0.0';
  static const String requestMethod = 'GET';

  static const int monitoringIntervalSeconds = 60;
  static const int requestTimeoutSeconds = 5;

  /// Responses slower than this are reported as "Slow".
  static const int slowThresholdMs = 1000;

  static const List<int> intervalOptions = [30, 60, 120, 300];
  static const List<int> timeoutOptions = [3, 5, 10, 15, 30];

  /// Keeps content readable on tablets and landscape phones.
  static const double maxContentWidth = 640;
}

