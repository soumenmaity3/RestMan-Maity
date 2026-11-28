import 'package:flutter/material.dart';

import '../../domain/endpoint_status.dart';

class EndpointCard extends StatelessWidget {
  const EndpointCard({super.key, required this.endpoint, this.onTap});

  final EndPointModel endpoint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardBg = isDark ? const Color(0xFF151F30) : theme.colorScheme.surface;
    final borderColor = isDark ? const Color(0xFF253248) : theme.colorScheme.outlineVariant;
    final textColor = theme.textTheme.titleMedium?.color ?? (isDark ? Colors.white : Colors.black87);
    final mutedColor = isDark ? const Color(0xFF94A3B8) : theme.colorScheme.onSurfaceVariant;

    final (statusIcon, statusLabel) = _getStatusDetails(endpoint.status);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        endpoint.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        endpoint.url,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: mutedColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),

                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: endpoint.statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, color: endpoint.statusColor, size: 13),
                      const SizedBox(width: 3),
                      Text(
                        statusLabel,
                        style: TextStyle(
                          color: endpoint.statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Footer
            Row(
              children: [
                Icon(
                  Icons.monitor_heart_outlined,
                  color: mutedColor,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  endpoint.responseTime,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(width: 16),

                Icon(Icons.access_time, color: mutedColor, size: 16),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _timeAgo(endpoint.lastCheck),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: mutedColor, fontSize: 13),
                  ),
                ),

                IconButton(
                  onPressed: () {
                    // Refresh endpoint
                  },
                  icon: Icon(Icons.refresh, color: mutedColor, size: 18),
                  tooltip: 'Refresh endpoint',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  (IconData, String) _getStatusDetails(EndpointStatus status) {
    switch (status) {
      case EndpointStatus.online:
        return (Icons.check_circle_outline, 'Online');
      case EndpointStatus.offline:
        return (Icons.error_outline, 'Offline');
      case EndpointStatus.slow:
        return (Icons.access_time, 'Slow');
      case EndpointStatus.checking:
        return (Icons.refresh, 'Checking');
      case EndpointStatus.unknown:
        return (Icons.help_outline, 'Unknown');
    }
  }

  String _timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class EndPointModel {
  final String name;
  final String url;
  final EndpointStatus status;
  final String responseTime;
  final String responseCode;
  final DateTime lastCheck;
  final String requestMethod;
  final Color statusColor;
  final String? responseBody;
  final Map<String, String>? responseHeaders;

  EndPointModel({
    required this.name,
    required this.url,
    required this.status,
    required this.responseTime,
    required this.responseCode,
    required this.lastCheck,
    required this.requestMethod,
    required this.statusColor,
    this.responseBody,
    this.responseHeaders,
  });
}
