import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_color.dart';
import '../../../../core/network/api_request_service.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/endpoint_status.dart';
import '../../domain/monitored_endpoint_model.dart';
import '../widgets/delete_dialog.dart';
import '../widgets/endpoint_card.dart';
import 'edit_response_details_screen.dart';

/// Redesigned modern, responsive, and user-friendly Endpoint Response Details screen.
class ResponseDetailsScreen extends StatefulWidget {
  const ResponseDetailsScreen({
    super.key,
    this.endpoint,
    this.endpointModel,
    this.onDelete,
    this.onRefresh,
  });

  final MonitoredEndpointModel? endpoint;
  final EndPointModel? endpointModel;
  final VoidCallback? onDelete;
  final VoidCallback? onRefresh;

  @override
  State<ResponseDetailsScreen> createState() => _ResponseDetailsScreenState();
}

class _ResponseDetailsScreenState extends State<ResponseDetailsScreen> {
  int _selectedTab = 0; // 0: Body, 1: Headers, 2: Request Info
  bool _isChecking = false;
  String _filterText = '';
  final TextEditingController _searchController = TextEditingController();

  late String _name;
  late String _url;
  late EndpointStatus _status;
  late String _responseTime;
  late String _statusCode;
  late String _method;
  late DateTime _lastChecked;

  Map<String, String> _headers = {};
  String? _prettyJsonBody;

  @override
  void initState() {
    super.initState();
    _extractData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _extractData() {
    if (widget.endpoint != null) {
      final e = widget.endpoint!;
      _name = e.name;
      _url = e.url;
      _status = e.status;
      _responseTime = e.responseTimeMs != null ? '${e.responseTimeMs} ms' : '—';
      _statusCode = e.statusCode != null ? '${e.statusCode}' : '—';
      _method = 'GET';
      _lastChecked = e.lastChecked ?? DateTime.now();
      _headers = {};
      _prettyJsonBody = null;
    } else if (widget.endpointModel != null) {
      final e = widget.endpointModel!;
      _name = e.name;
      _url = e.url;
      _status = e.status;
      _responseTime = e.responseTime.isEmpty ? '—' : e.responseTime;
      _statusCode = e.responseCode.isEmpty ? '—' : e.responseCode;
      _method = e.requestMethod.isEmpty ? 'GET' : e.requestMethod;
      _lastChecked = e.lastCheck;
      _headers = e.responseHeaders ?? {};
      _prettyJsonBody = e.responseBody;
    } else {
      _name = 'Endpoint Details';
      _url = '';
      _status = EndpointStatus.unknown;
      _responseTime = '—';
      _statusCode = '—';
      _method = 'GET';
      _lastChecked = DateTime.now();
      _headers = {};
      _prettyJsonBody = null;
    }
  }

  HttpMethod _parseHttpMethod(String methodStr) {
    final clean = methodStr.trim().toUpperCase();
    for (final m in HttpMethod.values) {
      if (m.label == clean) return m;
    }
    return HttpMethod.get;
  }

  Future<void> _runLiveCheck() async {
    if (_isChecking || _url.isEmpty) return;
    setState(() => _isChecking = true);

    try {
      const service = HttpApiRequestService();
      final request = ApiRequest(method: _parseHttpMethod(_method), url: _url);

      final response = await service.send(request);
      if (!mounted) return;

      final newStatus = response.isSuccess
          ? (response.durationMs > 1000
                ? EndpointStatus.slow
                : EndpointStatus.online)
          : EndpointStatus.offline;

      final headersMap = <String, String>{};
      for (final h in response.headers) {
        headersMap[h.key] = h.value;
      }

      setState(() {
        _isChecking = false;
        _status = newStatus;
        _responseTime = '${response.durationMs} ms';
        _statusCode = '${response.statusCode}';
        _lastChecked = DateTime.now();
        _headers = headersMap;
        _prettyJsonBody = response.prettyBody;
      });

      // _showSnackBar('Health check completed! Status: ${response.statusCode}');
      widget.onRefresh?.call();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isChecking = false;
        _status = EndpointStatus.offline;
        _statusCode = 'ERR';
        _lastChecked = DateTime.now();
      });
      // _showSnackBar('Health check failed: ${e.toString()}', isError: true);
    }
  }

  // void _showSnackBar(String message, {bool isError = false}) {
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(
  //       content: Row(
  //         children: [
  //           Icon(
  //             isError
  //                 ? Icons.error_outline_rounded
  //                 : Icons.check_circle_rounded,
  //             color: Colors.white,
  //             size: 18,
  //           ),
  //           const SizedBox(width: 8),
  //           Expanded(
  //             child: Text(
  //               message,
  //               style: const TextStyle(
  //                 fontSize: 13,
  //                 fontWeight: FontWeight.w600,
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //       backgroundColor: isError
  //           ? Colors.red.shade800
  //           : const Color(0xFF059669),
  //       behavior: SnackBarBehavior.floating,
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  //     ),
  //   );
  // }

  Future<void> _navigateToEdit() async {
    final result = await Navigator.push<EndpointDraft>(
      context,
      MaterialPageRoute(
        builder: (_) => EditResponseDetailsScreen(
          name: _name,
          url: _url,
          method: _method,
          headers: _headers,
          body: _prettyJsonBody,
          endpointModel: widget.endpointModel,
          monitoredEndpoint: widget.endpoint,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _name = result.name;
        _url = result.request.url;
        _method = result.request.method.label;
        if (result.lastResponse != null) {
          _prettyJsonBody = result.lastResponse!.prettyBody;
          _statusCode = '${result.lastResponse!.statusCode}';
          _responseTime = '${result.lastResponse!.durationMs} ms';
        }
      });

      // _showSnackBar('Endpoint details updated!');
      widget.onRefresh?.call();
    }
  }

  Color _getStatusColor(EndpointStatus status, bool isDark) {
    switch (status) {
      case EndpointStatus.online:
        return isDark ? AppColor.darkOnline : AppColor.online;
      case EndpointStatus.offline:
        return isDark ? AppColor.darkOffline : AppColor.offline;
      case EndpointStatus.slow:
        return isDark ? AppColor.darkSlow : AppColor.slow;
      default:
        return isDark ? AppColor.darkPrimary : AppColor.primary;
    }
  }

  Color _getMethodColor(String method) {
    switch (method.toUpperCase()) {
      case 'GET':
        return const Color(0xFF10B981);
      case 'POST':
        return const Color(0xFFF59E0B);
      case 'PUT':
        return const Color(0xFF3B82F6);
      case 'PATCH':
        return const Color(0xFF8B5CF6);
      case 'DELETE':
        return const Color(0xFFEF4444);
      case 'HEAD':
        return const Color(0xFF06B6D4);
      default:
        return const Color(0xFF64748B);
    }
  }

  String _timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inSeconds < 45) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final statusColor = _getStatusColor(_status, isDark);
    final cardBg = isDark ? AppColor.darkSurface : AppColor.surface;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.border;
    final textColor = isDark ? AppColor.darkText : AppColor.text;
    final mutedColor = isDark ? AppColor.darkMuted : AppColor.muted;

    return Scaffold(
      backgroundColor: isDark ? AppColor.darkBackground : AppColor.background,
      appBar: AppBar(
        toolbarHeight: 68,
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.black.withValues(alpha: 0.04),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.dns_rounded, color: statusColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Endpoint Details',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      letterSpacing: -0.2,
                    ),
                  ),
                  Text(
                    _name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: mutedColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Edit Endpoint',
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: _navigateToEdit,
          ),
          if (_url.isNotEmpty)
            IconButton(
              tooltip: 'Copy URL',
              icon: const Icon(Icons.copy_rounded, size: 18),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _url));
                // _showSnackBar('URL copied to clipboard!');
              },
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 880;

            final hero = _buildHeroCard(
              cardBg,
              borderColor,
              textColor,
              mutedColor,
              statusColor,
              isDark,
            );
            final kpiGrid = _buildKpiGrid(
              cardBg,
              borderColor,
              textColor,
              mutedColor,
              statusColor,
              isDark,
            );
            final actions = _buildActionsRow(isDark);
            final inspector = _buildResponseInspector(
              cardBg,
              borderColor,
              textColor,
              mutedColor,
              statusColor,
              isDark,
            );

            if (isWide) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1500),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left Column (Meta & Actions)
                        Expanded(
                          flex: 10,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              hero,
                              const SizedBox(height: 18),
                              kpiGrid,
                              const SizedBox(height: 18),
                              actions,
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        // Right Column (Response Inspector)
                        Expanded(flex: 13, child: inspector),
                      ],
                    ),
                  ),
                ),
              );
            }

            // Compact Mobile View
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 650),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      hero,
                      const SizedBox(height: 16),
                      kpiGrid,
                      const SizedBox(height: 16),
                      actions,
                      const SizedBox(height: 20),
                      inspector,
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Hero Card
  // ---------------------------------------------------------------------------
  Widget _buildHeroCard(
    Color bg,
    Color border,
    Color text,
    Color muted,
    Color statusColor,
    bool isDark,
  ) {
    final methodColor = _getMethodColor(_method);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.12 : 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: methodColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  _method,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: methodColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _status.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                'Updated ${_timeAgo(_lastChecked)}',
                style: TextStyle(
                  fontSize: 12,
                  color: muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            _name,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: text,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0D1526) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark ? AppColor.darkBorder : Colors.grey.shade300,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.link_rounded, size: 16, color: muted),
                const SizedBox(width: 8),
                Expanded(
                  child: SelectableText(
                    _url.isEmpty ? 'No URL specified' : _url,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontFamily: 'monospace',
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Copy URL',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _url));
                    // _showSnackBar('URL copied to clipboard!');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // KPI Grid
  // ---------------------------------------------------------------------------
  Widget _buildKpiGrid(
    Color bg,
    Color border,
    Color text,
    Color muted,
    Color statusColor,
    bool isDark,
  ) {
    final latencyVal =
        int.tryParse(_responseTime.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final latencyLabel = latencyVal > 0
        ? (latencyVal < 400 ? 'Fast' : (latencyVal < 1000 ? 'Normal' : 'Slow'))
        : '—';

    return LayoutBuilder(
      builder: (context, constraints) {
        final items = [
          _kpiTile(
            title: 'Response Time',
            value: _responseTime,
            subtitle: latencyLabel,
            icon: Icons.speed_rounded,
            color: isDark ? AppColor.darkOnline : AppColor.online,
            bg: bg,
            border: border,
            text: text,
            muted: muted,
          ),
          _kpiTile(
            title: 'HTTP Status',
            value: _statusCode == '—' ? '—' : '$_statusCode Code',
            subtitle: _statusCode.startsWith('2') ? 'Success' : 'Check Code',
            icon: Icons.numbers_rounded,
            color: statusColor,
            bg: bg,
            border: border,
            text: text,
            muted: muted,
          ),
          _kpiTile(
            title: 'Last Health Check',
            value: _timeAgo(_lastChecked),
            subtitle:
                '${_lastChecked.hour.toString().padLeft(2, '0')}:${_lastChecked.minute.toString().padLeft(2, '0')}',
            icon: Icons.schedule_rounded,
            color: isDark ? AppColor.darkPrimary : AppColor.primary,
            bg: bg,
            border: border,
            text: text,
            muted: muted,
          ),
          _kpiTile(
            title: 'Timeout Policy',
            value: '10 sec',
            subtitle: 'Standard Limit',
            icon: Icons.timer_outlined,
            color: isDark ? AppColor.darkSlow : AppColor.slow,
            bg: bg,
            border: border,
            text: text,
            muted: muted,
          ),
        ];

        return Column(
          children: [
            Row(
              children: [
                Expanded(child: items[0]),
                const SizedBox(width: 12),
                Expanded(child: items[1]),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: items[2]),
                const SizedBox(width: 12),
                Expanded(child: items[3]),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _kpiTile({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bg,
    required Color border,
    required Color text,
    required Color muted,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: text,
            ),
          ),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(fontSize: 11, color: muted)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Action Bar
  // ---------------------------------------------------------------------------
  Widget _buildActionsRow(bool isDark) {
    final primary = isDark ? AppColor.darkPrimary : AppColor.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isChecking ? null : _runLiveCheck,
            icon: _isChecking
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.bolt_rounded, size: 20),
            label: Text(
              _isChecking ? 'Checking...' : 'Health Check',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 18),
              elevation: 1,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _navigateToEdit,
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text(
                  'Edit',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primary,
                  side: BorderSide(color: primary.withValues(alpha: 0.5)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  final deleted = await showDeleteEndpointDialog(
                    context,
                    name: _name,
                    url: _url,
                    onConfirm: () async => widget.onDelete?.call(),
                  );
                  if (deleted) {
                    navigator.pop();
                  }
                },
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: AppColor.offline,
                ),
                label: const Text(
                  'Delete',
                  style: TextStyle(
                    color: AppColor.offline,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: AppColor.offline.withValues(alpha: 0.5),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Response Inspector Panel
  // ---------------------------------------------------------------------------
  Widget _buildResponseInspector(
    Color bg,
    Color border,
    Color text,
    Color muted,
    Color statusColor,
    bool isDark,
  ) {
    final primary = isDark ? AppColor.darkPrimary : AppColor.primary;
    final hasBody =
        _prettyJsonBody != null && _prettyJsonBody!.trim().isNotEmpty;
    final hasHeaders = _headers.isNotEmpty;

    final filteredHeaders = _headers.entries.where((e) {
      if (_filterText.isEmpty) return true;
      return e.key.toLowerCase().contains(_filterText.toLowerCase()) ||
          e.value.toLowerCase().contains(_filterText.toLowerCase());
    }).toList();

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.12 : 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header & Tab Strip
          Row(
            children: [
              Text(
                'Response Payload',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: text,
                ),
              ),
              const Spacer(),
              if ((_selectedTab == 0 && hasBody) ||
                  (_selectedTab == 1 && hasHeaders))
                IconButton(
                  tooltip: 'Copy Content',
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(
                        text: _selectedTab == 0
                            ? (_prettyJsonBody ?? '')
                            : _headers.toString(),
                      ),
                    );
                    // _showSnackBar('Copied to clipboard!');
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Custom Tab Switcher
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.2)
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _buildTabBtn('Body', index: 0, isDark: isDark),
                _buildTabBtn(
                  'Headers (${_headers.length})',
                  index: 1,
                  isDark: isDark,
                ),
                _buildTabBtn('Request Info', index: 2, isDark: isDark),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Filter bar for headers or body
          if (_selectedTab == 1 && hasHeaders) ...[
            TextField(
              controller: _searchController,
              style: const TextStyle(fontSize: 13),
              onChanged: (val) => setState(() => _filterText = val.trim()),
              decoration: InputDecoration(
                hintText: 'Filter headers by key or value...',
                hintStyle: TextStyle(fontSize: 12.5, color: muted),
                prefixIcon: Icon(Icons.search_rounded, size: 18, color: muted),
                suffixIcon: _filterText.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 16),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _filterText = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: isDark
                    ? const Color(0xFF0D1526)
                    : const Color(0xFFF8FAFC),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: isDark ? AppColor.darkBorder : Colors.grey.shade300,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: isDark ? AppColor.darkBorder : Colors.grey.shade300,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Content Viewer Box
          Container(
            constraints: const BoxConstraints(minHeight: 220, maxHeight: 440),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0D1526) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppColor.darkBorder : Colors.grey.shade300,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AnimatedCrossFade(
                duration: const Duration(milliseconds: 180),
                crossFadeState: _selectedTab == 0
                    ? CrossFadeState.showFirst
                    : (_selectedTab == 1
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst),
                firstChild: _selectedTab == 0
                    ? _buildBodyView(hasBody, text, muted, isDark)
                    : _buildRequestSummaryView(text, muted, isDark, primary),
                secondChild: _buildHeadersView(
                  filteredHeaders,
                  hasHeaders,
                  text,
                  muted,
                  isDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBtn(
    String label, {
    required int index,
    required bool isDark,
  }) {
    final isSelected = _selectedTab == index;
    final primary = isDark ? AppColor.darkPrimary : AppColor.primary;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = index),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? AppColor.darkSurface : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.15 : 0.05,
                      ),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              color: isSelected
                  ? primary
                  : (isDark ? AppColor.darkMuted : AppColor.muted),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBodyView(bool hasBody, Color text, Color muted, bool isDark) {
    if (!hasBody) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.code_off_rounded, size: 40, color: muted),
              const SizedBox(height: 12),
              Text(
                'No Response Body Recorded',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap "Run Health Check" to perform a live request and inspect response data.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: muted),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: SelectableText(
        _prettyJsonBody!,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 12.5,
          height: 1.45,
          color: text,
        ),
      ),
    );
  }

  Widget _buildHeadersView(
    List<MapEntry<String, String>> filteredHeaders,
    bool hasHeaders,
    Color text,
    Color muted,
    bool isDark,
  ) {
    if (!hasHeaders) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.layers_clear_rounded, size: 40, color: muted),
              const SizedBox(height: 12),
              Text(
                'No Headers Available',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'No HTTP headers returned for this check.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: muted),
              ),
            ],
          ),
        ),
      );
    }

    if (filteredHeaders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No matching headers found for "$_filterText"',
            style: TextStyle(color: muted, fontSize: 13),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(),
      itemCount: filteredHeaders.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        color: isDark ? AppColor.darkBorder : Colors.grey.shade200,
      ),
      itemBuilder: (context, index) {
        final entry = filteredHeaders[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: SelectableText(
                  entry.key,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    fontFamily: 'monospace',
                    color: text,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 6,
                child: SelectableText(
                  entry.value,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'monospace',
                    color: muted,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRequestSummaryView(
    Color text,
    Color muted,
    bool isDark,
    Color primary,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _summaryRow('HTTP Method', _method, text, muted),
          _summaryRow('Target URL', _url, text, muted),
          _summaryRow('Timeout Limit', '10 Seconds', text, muted),
          _summaryRow(
            'Protocol Scheme',
            _url.startsWith('https') ? 'HTTPS (Secure)' : 'HTTP',
            text,
            muted,
          ),
          _summaryRow(
            'Status Evaluation',
            _status.name.toUpperCase(),
            text,
            muted,
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, Color text, Color muted) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12.5,
                color: muted,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SelectableText(
              value.isEmpty ? '—' : value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: text,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
