import 'package:flutter/material.dart' show ThemeMode;

import '../../../core/constants/app_constants.dart';

class AppSettings {
  const AppSettings({
    this.autoMonitoring = false,
    this.intervalSeconds = AppDefaults.monitoringIntervalSeconds,
    this.timeoutSeconds = AppDefaults.requestTimeoutSeconds,
    this.themeMode = ThemeMode.system,
  });

  final bool autoMonitoring;
  final int intervalSeconds;
  final int timeoutSeconds;
  final ThemeMode themeMode;

  AppSettings copyWith({
    bool? autoMonitoring,
    int? intervalSeconds,
    int? timeoutSeconds,
    ThemeMode? themeMode,
  }) =>
      AppSettings(
        autoMonitoring: autoMonitoring ?? this.autoMonitoring,
        intervalSeconds: intervalSeconds ?? this.intervalSeconds,
        timeoutSeconds: timeoutSeconds ?? this.timeoutSeconds,
        themeMode: themeMode ?? this.themeMode,
      );
}
