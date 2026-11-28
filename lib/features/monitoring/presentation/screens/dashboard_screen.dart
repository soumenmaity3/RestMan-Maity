import 'package:restman_maity/core/constants/app_color.dart';
import 'package:restman_maity/core/network/api_request_service.dart';
import 'package:restman_maity/features/monitoring/presentation/screens/add_endpoint_screen.dart';
import 'package:restman_maity/features/monitoring/presentation/screens/response_details_screen.dart';
import 'package:restman_maity/features/monitoring/presentation/screens/setting_screen.dart';
import 'package:restman_maity/features/monitoring/presentation/widgets/endpoint_card.dart';
import 'package:flutter/material.dart';

import '../../domain/endpoint_status.dart';
import '../widgets/status_badge.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<EndPointModel> _endPoints = [];

  List<StatusBadgeModel> get _statusBadges {
    final total = _endPoints.length;
    final online = _endPoints
        .where((e) => e.status == EndpointStatus.online)
        .length;
    final slow = _endPoints
        .where((e) => e.status == EndpointStatus.slow)
        .length;
    final offline = _endPoints
        .where((e) => e.status == EndpointStatus.offline)
        .length;

    return [
      StatusBadgeModel(
        const Icon(Icons.dns_outlined),
        'Total Endpoints',
        AppColor.primary,
        total,
      ),
      StatusBadgeModel(
        const Icon(Icons.check_circle_outline),
        'Online',
        AppColor.online,
        online,
      ),
      StatusBadgeModel(
        const Icon(Icons.watch_later_outlined),
        'Slow',
        AppColor.slow,
        slow,
      ),
      StatusBadgeModel(
        const Icon(Icons.error_outline),
        'Offline',
        AppColor.offline,
        offline,
      ),
    ];
  }

  Future<void> _navigateToAddEndpoint() async {
    final result = await Navigator.push<EndpointDraft>(
      context,
      MaterialPageRoute(builder: (_) => const AddEndpointScreen()),
    );

    if (result != null) {
      final res = result.lastResponse;
      final status = res == null
          ? EndpointStatus.unknown
          : (res.isSuccess
                ? (res.durationMs > 1000
                      ? EndpointStatus.slow
                      : EndpointStatus.online)
                : EndpointStatus.offline);

      final statusColor = status == EndpointStatus.online
          ? AppColor.online
          : (status == EndpointStatus.slow
                ? AppColor.slow
                : (status == EndpointStatus.offline
                      ? AppColor.offline
                      : AppColor.primary));

      final Map<String, String> headersMap = {};
      if (res != null) {
        for (final h in res.headers) {
          headersMap[h.key] = h.value;
        }
      }

      final newEndpoint = EndPointModel(
        name: result.name,
        url: result.request.url,
        status: status,
        responseTime: res != null ? '${res.durationMs} ms' : '—',
        responseCode: res != null ? '${res.statusCode}' : '—',
        lastCheck: DateTime.now(),
        requestMethod: result.request.method.label,
        statusColor: statusColor,
        responseBody: res?.prettyBody,
        responseHeaders: headersMap,
      );

      setState(() {
        _endPoints.add(newEndpoint);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final statusBadges = _statusBadges;

    return SafeArea(
      child: Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _navigateToAddEndpoint,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Endpoint'),
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1400),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'API Monitor',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.settings),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Your API health at a glance',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Data Persistence Notice Banner
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColor.primary.withValues(alpha: 0.12)
                          : AppColor.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColor.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColor.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: isDark
                                ? AppColor.darkPrimary
                                : AppColor.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'In-Memory Mode',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColor.darkPrimary
                                      : AppColor.primary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Data is not saved on a server or your device. Endpoints remain in memory for this session only (local storage persistence coming soon).',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isDark
                                      ? const Color(0xFF94A3B8)
                                      : const Color(0xFF64748B),
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Status Badges
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final crossAxisCount = width < 550 ? 2 : 4;

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: statusBadges.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 125,
                        ),
                        itemBuilder: (context, index) {
                          return StatusBadge(
                            statusBadgeItem: statusBadges[index],
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Endpoints Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Endpoints',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_endPoints.isNotEmpty)
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              for (var i = 0; i < _endPoints.length; i++) {
                                final e = _endPoints[i];
                                _endPoints[i] = EndPointModel(
                                  name: e.name,
                                  url: e.url,
                                  status: e.status,
                                  responseTime: e.responseTime,
                                  responseCode: e.responseCode,
                                  lastCheck: DateTime.now(),
                                  requestMethod: e.requestMethod,
                                  statusColor: e.statusColor,
                                  responseBody: e.responseBody,
                                  responseHeaders: e.responseHeaders,
                                );
                              }
                            });
                          },
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Refresh All'),
                          style: ButtonStyle(
                            foregroundColor: const WidgetStatePropertyAll(
                              Colors.blueAccent,
                            ),
                            backgroundColor: const WidgetStatePropertyAll(
                              Colors.transparent,
                            ),
                            overlayColor: const WidgetStatePropertyAll(
                              Colors.transparent,
                            ),
                            elevation: const WidgetStatePropertyAll(0),
                            padding: const WidgetStatePropertyAll(
                              EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            shape: WidgetStatePropertyAll(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Endpoints Grid or Empty State
                  if (_endPoints.isEmpty)
                    _buildEmptyState(context, theme, isDark)
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final crossAxisCount = width < 600
                            ? 1
                            : width < 950
                            ? 2
                            : width < 1300
                            ? 3
                            : 4;

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _endPoints.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent: 135,
                              ),
                          itemBuilder: (context, index) {
                            final item = _endPoints[index];
                            return EndpointCard(
                              endpoint: item,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ResponseDetailsScreen(
                                      endpointModel: item,
                                      onDelete: () {
                                        setState(() {
                                          _endPoints.remove(item);
                                        });
                                      },
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, ThemeData theme, bool isDark) {
    final cardBg = isDark ? const Color(0xFF151F30) : theme.colorScheme.surface;
    final borderColor = isDark
        ? const Color(0xFF253248)
        : theme.colorScheme.outlineVariant;
    final textColor =
        theme.textTheme.titleMedium?.color ??
        (isDark ? Colors.white : Colors.black87);
    final mutedColor = isDark
        ? const Color(0xFF94A3B8)
        : theme.colorScheme.onSurfaceVariant;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColor.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: AppColor.primary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No Endpoints Monitored',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You haven\'t added any API endpoints yet.\nAdd your first endpoint to start tracking response times and health status.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: mutedColor,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _navigateToAddEndpoint,
            icon: const Icon(Icons.add_rounded, size: 20),
            label: const Text(
              'Add Endpoint',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColor.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

