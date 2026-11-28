import 'package:flutter/material.dart';

import '../../../../core/constants/app_color.dart';
import '../../../../core/constants/app_constants.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  // Local UI state for pure design preview
  bool _autoMonitoring = true;
  int _intervalSeconds = AppDefaults.monitoringIntervalSeconds;
  int _timeoutSeconds = AppDefaults.requestTimeoutSeconds;
  ThemeMode _themeMode = ThemeMode.system;
  bool _notifyOnDowntime = true;
  bool _soundAlerts = false;

  void _showIntervalSelector() {
    _showSelectorBottomSheet(
      context: context,
      title: 'Monitoring Interval',
      subtitle: 'Select how often endpoints are automatically checked.',
      options: AppDefaults.intervalOptions,
      selectedValue: _intervalSeconds,
      labelBuilder: (value) => 'Every $value seconds',
      onSelected: (value) {
        setState(() => _intervalSeconds = value);
        _showSnackBar('Interval updated to $value seconds');
      },
    );
  }

  void _showTimeoutSelector() {
    _showSelectorBottomSheet(
      context: context,
      title: 'Request Timeout',
      subtitle: 'Select the maximum waiting time for server responses.',
      options: AppDefaults.timeoutOptions,
      selectedValue: _timeoutSeconds,
      labelBuilder: (value) => '$value seconds',
      onSelected: (value) {
        setState(() => _timeoutSeconds = value);
        _showSnackBar('Timeout updated to $value seconds');
      },
    );
  }

  void _showResetConfirmDialog() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? AppColor.darkSurface : theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColor.offline.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.restart_alt_rounded,
                    size: 36,
                    color: AppColor.offline,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Reset Settings?',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'This will restore all monitoring, theme, and notification preferences to their default values.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColor.darkMuted : AppColor.muted,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          setState(() {
                            _autoMonitoring = true;
                            _intervalSeconds = AppDefaults.monitoringIntervalSeconds;
                            _timeoutSeconds = AppDefaults.requestTimeoutSeconds;
                            _themeMode = ThemeMode.system;
                            _notifyOnDowntime = true;
                            _soundAlerts = false;
                          });
                          _showSnackBar('Settings reset to defaults');
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColor.offline,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Reset',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAboutDialog() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? AppColor.darkSurface : scheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.analytics_rounded,
                    size: 40,
                    color: isDark ? AppColor.darkPrimary : AppColor.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  AppDefaults.appName,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isDark ? AppColor.darkPrimary : AppColor.primary).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Version ${AppDefaults.appVersion}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: isDark ? AppColor.darkPrimary : AppColor.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'API Monitor helps developers and system admins track API health, response latencies, and uptime in real time.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColor.darkMuted : AppColor.muted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: isDark ? AppColor.darkPrimary : AppColor.primary,
                      foregroundColor: isDark ? AppColor.darkOnPrimary : AppColor.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColor.darkBackground : AppColor.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text(
          'Settings',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppDefaults.maxContentWidth),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section 1: Monitoring Configuration
                  const _SectionHeader(
                    title: 'MONITORING',
                    icon: Icons.speed_rounded,
                  ),
                  _SettingsCard(
                    children: [
                      _SettingsTile(
                        icon: Icons.sync_rounded,
                        title: 'Auto Monitoring',
                        subtitle: 'Check all endpoints automatically in background',
                        trailing: Switch(
                          value: _autoMonitoring,
                          activeTrackColor: isDark ? AppColor.darkPrimary : AppColor.primary,
                          activeThumbColor: Colors.white,
                          onChanged: (val) {
                            setState(() => _autoMonitoring = val);
                            _showSnackBar(val ? 'Auto monitoring enabled' : 'Auto monitoring disabled');
                          },
                        ),
                        onTap: () {
                          setState(() => _autoMonitoring = !_autoMonitoring);
                          _showSnackBar(!_autoMonitoring ? 'Auto monitoring disabled' : 'Auto monitoring enabled');
                        },
                      ),
                      const _TileDivider(),
                      _SettingsTile(
                        icon: Icons.access_time_rounded,
                        title: 'Monitoring Interval',
                        subtitle: 'Every $_intervalSeconds seconds',
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: isDark ? AppColor.darkMuted : AppColor.muted,
                        ),
                        onTap: _showIntervalSelector,
                      ),
                      const _TileDivider(),
                      _SettingsTile(
                        icon: Icons.timer_outlined,
                        title: 'Request Timeout',
                        subtitle: '$_timeoutSeconds seconds maximum wait',
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: isDark ? AppColor.darkMuted : AppColor.muted,
                        ),
                        onTap: _showTimeoutSelector,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Section 2: Appearance & Theme
                  const _SectionHeader(
                    title: 'APPEARANCE',
                    icon: Icons.palette_outlined,
                  ),
                  _SettingsCard(
                    children: [
                      const _SettingsTile(
                        icon: Icons.wb_sunny_outlined,
                        title: 'Theme Mode',
                        subtitle: 'Select your preferred visual style',
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                        child: _ThemeSegmentedSelector(
                          selectedMode: _themeMode,
                          onSelected: (mode) {
                            setState(() => _themeMode = mode);
                            _showSnackBar('Theme set to ${mode.name}');
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Section 3: Notifications & Alerts
                  const _SectionHeader(
                    title: 'NOTIFICATIONS',
                    icon: Icons.notifications_none_rounded,
                  ),
                  _SettingsCard(
                    children: [
                      _SettingsTile(
                        icon: Icons.error_outline_rounded,
                        title: 'Alert on Downtime',
                        subtitle: 'Notify when an API goes offline',
                        trailing: Switch(
                          value: _notifyOnDowntime,
                          activeTrackColor: isDark ? AppColor.darkPrimary : AppColor.primary,
                          activeThumbColor: Colors.white,
                          onChanged: (val) {
                            setState(() => _notifyOnDowntime = val);
                          },
                        ),
                        onTap: () {
                          setState(() => _notifyOnDowntime = !_notifyOnDowntime);
                        },
                      ),
                      const _TileDivider(),
                      _SettingsTile(
                        icon: Icons.volume_up_outlined,
                        title: 'Sound Alerts',
                        subtitle: 'Play sound for failure notifications',
                        trailing: Switch(
                          value: _soundAlerts,
                          activeTrackColor: isDark ? AppColor.darkPrimary : AppColor.primary,
                          activeThumbColor: Colors.white,
                          onChanged: (val) {
                            setState(() => _soundAlerts = val);
                          },
                        ),
                        onTap: () {
                          setState(() => _soundAlerts = !_soundAlerts);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Section 4: Data & System
                  const _SectionHeader(
                    title: 'SYSTEM & DATA',
                    icon: Icons.tune_rounded,
                  ),
                  _SettingsCard(
                    children: [
                      _SettingsTile(
                        icon: Icons.restart_alt_rounded,
                        iconColor: AppColor.offline,
                        title: 'Reset All Settings',
                        subtitle: 'Restore application defaults',
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColor.offline,
                        ),
                        onTap: _showResetConfirmDialog,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Section 5: About
                  const _SectionHeader(
                    title: 'ABOUT',
                    icon: Icons.info_outline_rounded,
                  ),
                  _SettingsCard(
                    children: [
                      _SettingsTile(
                        icon: Icons.analytics_outlined,
                        title: 'About API Monitor',
                        subtitle: 'Version ${AppDefaults.appVersion} · Release build',
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: isDark ? AppColor.darkMuted : AppColor.muted,
                        ),
                        onTap: _showAboutDialog,
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section Header & Card Wrappers
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.icon,
  });

  final String title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = isDark ? AppColor.darkMuted : AppColor.muted;

    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
          ],
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColor.darkSurface : scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColor.darkBorder : scheme.outlineVariant.withValues(alpha: 0.6),
          width: 1,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _TileDivider extends StatelessWidget {
  const _TileDivider();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Divider(
      height: 1,
      thickness: 1,
      color: isDark ? AppColor.darkBorder : theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
    );
  }
}

// ---------------------------------------------------------------------------
// Settings Tile
// ---------------------------------------------------------------------------

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.iconColor,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color? iconColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final effectiveIconColor = iconColor ?? (isDark ? AppColor.darkPrimary : AppColor.primary);
    final iconBg = iconColor != null
        ? iconColor!.withValues(alpha: 0.1)
        : (isDark ? const Color(0xFF1E293B) : scheme.primary.withValues(alpha: 0.08));
    final titleColor = isDark ? AppColor.darkText : AppColor.text;
    final subtitleColor = isDark ? AppColor.darkMuted : AppColor.muted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Icon box
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 22, color: effectiveIconColor),
            ),
            const SizedBox(width: 14),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: subtitleColor,
                    ),
                  ),
                ],
              ),
            ),

            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Theme Segmented Selector
// ---------------------------------------------------------------------------

class _ThemeSegmentedSelector extends StatelessWidget {
  const _ThemeSegmentedSelector({
    required this.selectedMode,
    required this.onSelected,
  });

  final ThemeMode selectedMode;
  final ValueChanged<ThemeMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final containerBg = isDark ? const Color(0xFF0F172A) : scheme.onSurface.withValues(alpha: 0.05);
    final borderBorder = isDark ? AppColor.darkBorder : scheme.outlineVariant.withValues(alpha: 0.5);

    final segments = [
      (ThemeMode.system, 'System', Icons.desktop_windows_outlined),
      (ThemeMode.light, 'Light', Icons.wb_sunny_outlined),
      (ThemeMode.dark, 'Dark', Icons.dark_mode_outlined),
    ];

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: containerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderBorder, width: 1),
      ),
      child: Row(
        children: [
          for (final (mode, label, icon) in segments)
            Expanded(
              child: InkWell(
                onTap: () => onSelected(mode),
                borderRadius: BorderRadius.circular(9),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selectedMode == mode
                        ? (isDark ? const Color(0xFF2D3A54) : scheme.primary.withValues(alpha: 0.15))
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    border: selectedMode == mode && isDark
                        ? Border.all(color: const Color(0xFF3B4D70), width: 1)
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        size: 18,
                        color: selectedMode == mode
                            ? (isDark ? const Color(0xFF93C5FD) : AppColor.primary)
                            : (isDark ? AppColor.darkMuted : AppColor.muted),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: selectedMode == mode ? FontWeight.bold : FontWeight.w500,
                          color: selectedMode == mode
                              ? (isDark ? const Color(0xFF93C5FD) : AppColor.primary)
                              : (isDark ? AppColor.darkMuted : AppColor.muted),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Option Selector Bottom Sheet
// ---------------------------------------------------------------------------

void _showSelectorBottomSheet({
  required BuildContext context,
  required String title,
  required String subtitle,
  required List<int> options,
  required int selectedValue,
  required String Function(int) labelBuilder,
  required ValueChanged<int> onSelected,
}) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final isDark = theme.brightness == Brightness.dark;

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: isDark ? AppColor.darkSurface : scheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark ? AppColor.darkMuted : AppColor.muted,
                ),
              ),
              const SizedBox(height: 16),
              for (final val in options)
                InkWell(
                  onTap: () {
                    onSelected(val);
                    Navigator.of(context).pop();
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: val == selectedValue
                          ? (isDark ? const Color(0xFF1E2A40) : scheme.primary.withValues(alpha: 0.1))
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: val == selectedValue
                          ? Border.all(
                              color: isDark ? const Color(0xFF3B4D70) : scheme.primary.withValues(alpha: 0.3))
                          : null,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            labelBuilder(val),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: val == selectedValue ? FontWeight.bold : FontWeight.w500,
                              color: val == selectedValue
                                  ? (isDark ? const Color(0xFF93C5FD) : AppColor.primary)
                                  : (isDark ? AppColor.darkText : AppColor.text),
                            ),
                          ),
                        ),
                        if (val == selectedValue)
                          Icon(
                            Icons.check_rounded,
                            size: 20,
                            color: isDark ? const Color(0xFF93C5FD) : AppColor.primary,
                          ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}
