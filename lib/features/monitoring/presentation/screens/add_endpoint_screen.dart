import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_color.dart';
import '../../../../core/network/api_request_service.dart';
import '../../../../core/network/dio_client.dart';

/// Redesigned modern, intuitive, and user-friendly API Endpoint Creator screen.
class AddEndpointScreen extends StatefulWidget {
  const AddEndpointScreen({super.key});

  @override
  State<AddEndpointScreen> createState() => _AddEndpointScreenState();
}

class _AddEndpointScreenState extends State<AddEndpointScreen> {
  final _nameKey = GlobalKey<FormFieldState<String>>();
  final _urlKey = GlobalKey<FormFieldState<String>>();

  final _name = TextEditingController();
  final _url = TextEditingController();
  final _body = TextEditingController();

  final List<_KvRow> _params = [];
  final List<_KvRow> _headers = [];

  HttpMethod _method = HttpMethod.get;
  int _requestTab = 0; // 0: Params, 1: Headers, 2: Body
  int _responseTab = 0; // 0: Body, 1: Headers
  bool _sending = false;
  bool _userEditedName = false;
  ApiResponse? _response;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Default headers for convenience
    _headers.add(
      _KvRow(initialKey: 'Content-Type', initialValue: 'application/json'),
    );
    _headers.add(
      _KvRow(initialKey: 'Accept', initialValue: 'application/json'),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    _body.dispose();
    for (final row in [..._params, ..._headers]) {
      row.dispose();
    }
    super.dispose();
  }

  // ---- Logic & Helpers ----
  void _onUrlChanged(String val) {
    if (!_userEditedName) {
      final text = val.trim();
      if (text.isNotEmpty) {
        final uri = Uri.tryParse(text);
        if (uri != null && uri.host.isNotEmpty) {
          final path = uri.path.isNotEmpty && uri.path != '/'
              ? uri.path
              : uri.host;
          _name.text = '${_method.label} $path';
        }
      }
    }
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Please enter a name for this endpoint.';
    if (name.length > 60) return 'Name must be 60 characters or fewer.';
    return null;
  }

  String? _validateUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter the API target URL.';
    final uri = Uri.tryParse(text);
    final isValid =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    return isValid
        ? null
        : 'Enter a valid URL starting with http:// or https://';
  }

  int _countActive(List<_KvRow> rows) =>
      rows.where((r) => r.enabled && r.key.text.trim().isNotEmpty).length;

  Future<void> _send() async {
    if (_sending || !(_urlKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _sending = true;
      _error = null;
      _responseTab = 0;
    });

    final request = ApiRequest(
      method: _method,
      url: _url.text.trim(),
      params: _params
          .where((r) => r.enabled && r.key.text.trim().isNotEmpty)
          .map((r) => KeyValue(r.key.text.trim(), r.value.text.trim()))
          .toList(),
      headers: _headers
          .where((r) => r.enabled && r.key.text.trim().isNotEmpty)
          .map((r) => KeyValue(r.key.text.trim(), r.value.text.trim()))
          .toList(),
      body: _body.text,
    );

    try {
      const service = HttpApiRequestService();
      final response = await service.send(request);
      if (!mounted) return;
      setState(() {
        _sending = false;
        _response = response;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = e.toString();
      });
    }
  }

  void _save() {
    final nameOk = _nameKey.currentState?.validate() ?? false;
    final urlOk = _urlKey.currentState?.validate() ?? false;

    // if (!nameOk || !urlOk) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(
    //       content: const Row(
    //         children: [
    //           Icon(Icons.error_outline_rounded, color: Colors.white, size: 20),
    //           SizedBox(width: 10),
    //           Expanded(child: Text('Please fill out all required fields properly.')),
    //         ],
    //       ),
    //       backgroundColor: Colors.red.shade700,
    //       behavior: SnackBarBehavior.floating,
    //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    //     ),
    //   );
    //   return;
    // }

    final request = ApiRequest(
      method: _method,
      url: _url.text.trim(),
      params: _params
          .where((r) => r.enabled && r.key.text.trim().isNotEmpty)
          .map((r) => KeyValue(r.key.text.trim(), r.value.text.trim()))
          .toList(),
      headers: _headers
          .where((r) => r.enabled && r.key.text.trim().isNotEmpty)
          .map((r) => KeyValue(r.key.text.trim(), r.value.text.trim()))
          .toList(),
      body: _body.text,
    );

    final draft = EndpointDraft(
      name: _name.text.trim(),
      request: request,
      lastResponse: _response,
    );

    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(
    //     content: Row(
    //       children: [
    //         const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
    //         const SizedBox(width: 10),
    //         Expanded(child: Text('Endpoint "${draft.name}" saved!')),
    //       ],
    //     ),
    //     backgroundColor: const Color(0xFF059669),
    //     behavior: SnackBarBehavior.floating,
    //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    //   ),
    // );

    Navigator.of(context).pop(draft);
  }

  void _addRow(List<_KvRow> rows) => setState(() => rows.add(_KvRow()));

  void _removeRow(List<_KvRow> rows, _KvRow row) {
    setState(() => rows.remove(row));
    WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
  }

  void _addHeaderPreset(String key, String value) {
    setState(() {
      final existing = _headers.where(
        (r) => r.key.text.trim().toLowerCase() == key.toLowerCase(),
      );
      if (existing.isNotEmpty) {
        existing.first.value.text = value;
        existing.first.enabled = true;
      } else {
        _headers.add(_KvRow(initialKey: key, initialValue: value));
      }
    });
  }

  void _beautifyJson() {
    if (_body.text.trim().isEmpty) return;
    final pretty = tryPrettyJson(_body.text);
    if (pretty == null) {
      // _showToast(context, 'Invalid JSON format', isError: true);
    } else {
      setState(() => _body.text = pretty);
      // _showToast(context, 'JSON formatted successfully!');
    }
  }

  void _applyBodyTemplate(String template) {
    setState(() {
      _body.text = template;
    });
    _beautifyJson();
  }

  // void _showToast(BuildContext context, String message, {bool isError = false}) {
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(
  //       content: Row(
  //         children: [
  //           Icon(isError ? Icons.error_outline_rounded : Icons.check_circle_rounded, color: Colors.white, size: 18),
  //           const SizedBox(width: 8),
  //           Expanded(child: Text(message, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
  //         ],
  //       ),
  //       duration: const Duration(seconds: 2),
  //       backgroundColor: isError ? Colors.red.shade800 : Colors.indigo.shade800,
  //       behavior: SnackBarBehavior.floating,
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isWide = MediaQuery.of(context).size.width >= 900;
    final primary = isDark ? AppColor.darkPrimary : AppColor.primary;

    return Scaffold(
      backgroundColor: isDark ? AppColor.darkBackground : AppColor.background,
      appBar: AppBar(
        toolbarHeight: 70,
        backgroundColor: isDark ? AppColor.darkBackground : AppColor.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primary, primary.withValues(alpha: 0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.api_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Add Endpoint',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Configure, test, and save an API request',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark ? AppColor.darkMuted : AppColor.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (isWide)
            Padding(
              padding: const EdgeInsets.only(right: 24),
              child: ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_rounded, size: 18),
                label: const Text(
                  'Save Endpoint',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 22,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : Container(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                12 + MediaQuery.of(context).padding.bottom,
              ),
              decoration: BoxDecoration(
                color: isDark ? AppColor.darkSurface : Colors.white,
                border: Border(
                  top: BorderSide(
                    color: isDark ? AppColor.darkBorder : Colors.grey.shade200,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _sending ? null : _send,
                      icon: _sending
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.play_arrow_rounded, size: 20),
                      label: Text(_sending ? 'Testing...' : 'Test Request'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: primary,
                        side: BorderSide(color: primary.withValues(alpha: 0.5)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check_rounded, size: 20),
                      label: const Text(
                        'Save Endpoint',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final content = isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 12,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(28, 16, 20, 36),
                          child: _buildRequestSection(context),
                        ),
                      ),
                      Container(
                        width: 1,
                        margin: const EdgeInsets.symmetric(vertical: 20),
                        color: isDark
                            ? AppColor.darkBorder
                            : Colors.grey.shade200,
                      ),
                      Expanded(
                        flex: 10,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 16, 28, 36),
                          child: _buildResponseSection(context),
                        ),
                      ),
                    ],
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildRequestSection(context),
                        const SizedBox(height: 28),
                        _buildResponseSection(context),
                      ],
                    ),
                  );

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1550),
                child: content,
              ),
            );
          },
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Request Section
  // ---------------------------------------------------------------------------
  Widget _buildRequestSection(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppColor.darkPrimary : AppColor.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // STEP 1: Endpoint Meta Card
        _ModernCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _BadgeIcon(
                    icon: Icons.bookmark_outline_rounded,
                    color: primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Endpoint Overview',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          'Give your endpoint a descriptive name for tracking',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark ? AppColor.darkMuted : AppColor.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: _nameKey,
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                onChanged: (val) {
                  _userEditedName = val.trim().isNotEmpty;
                },
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                decoration: _buildInputDecoration(
                  context,
                  hint: 'e.g., User Authentication API',
                  prefixIcon: Icons.label_outline_rounded,
                ),
                validator: _validateName,
              ),
              const SizedBox(height: 10),
              // Preset suggestions chips for easy naming
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _PresetChip(
                    label: 'Auth Service',
                    onTap: () {
                      _name.text = 'Auth Service';
                      _userEditedName = true;
                    },
                  ),
                  _PresetChip(
                    label: 'User Profile',
                    onTap: () {
                      _name.text = 'User Profile';
                      _userEditedName = true;
                    },
                  ),
                  _PresetChip(
                    label: 'Health Check',
                    onTap: () {
                      _name.text = 'Health Check';
                      _userEditedName = true;
                    },
                  ),
                  _PresetChip(
                    label: 'Payment Gateway',
                    onTap: () {
                      _name.text = 'Payment Gateway';
                      _userEditedName = true;
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // STEP 2: Main HTTP Request Bar Card
        _ModernCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _BadgeIcon(
                    icon: Icons.swap_horiz_rounded,
                    color: _method.color,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'HTTP Request',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          'Select method and target endpoint URL',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark ? AppColor.darkMuted : AppColor.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Unified Method & URL Bar
              _buildUrlBar(context),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // STEP 3: Request Settings (Params, Headers, Body) Tabs Card
        _ModernCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                child: Row(
                  children: [
                    Text(
                      'Request Configuration',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _method.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Modern Tab Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.black.withValues(alpha: 0.2)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _buildTabButton(
                        'Params',
                        count: _countActive(_params),
                        index: 0,
                      ),
                      _buildTabButton(
                        'Headers',
                        count: _countActive(_headers),
                        index: 1,
                      ),
                      _buildTabButton(
                        'Body',
                        badge: _body.text.trim().isNotEmpty ? '•' : null,
                        index: 2,
                        isDisabled: !_method.sendsBody,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _buildTabContent(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUrlBar(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppColor.darkPrimary : AppColor.primary;

    final methodSelector = PopupMenuButton<HttpMethod>(
      tooltip: 'Select HTTP Method',
      initialValue: _method,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (m) => setState(() => _method = m),
      itemBuilder: (_) => [
        for (final m in HttpMethod.values)
          PopupMenuItem<HttpMethod>(
            value: m,
            child: Row(
              children: [
                _MethodBadge(method: m, isCompact: true),
                const SizedBox(width: 12),
                Text(
                  m.label,
                  style: TextStyle(
                    fontWeight: m == _method
                        ? FontWeight.bold
                        : FontWeight.w500,
                  ),
                ),
                if (m == _method) ...[
                  const Spacer(),
                  Icon(Icons.check_rounded, size: 18, color: primary),
                ],
              ],
            ),
          ),
      ],
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: _method.bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _method.color.withValues(alpha: 0.4),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _method.label,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: _method.color,
                fontSize: 14,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.arrow_drop_down_rounded, color: _method.color, size: 22),
          ],
        ),
      ),
    );

    final urlField = TextFormField(
      key: _urlKey,
      controller: _url,
      keyboardType: TextInputType.url,
      textInputAction: TextInputAction.go,
      autocorrect: false,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      onChanged: _onUrlChanged,
      onFieldSubmitted: (_) => _send(),
      style: const TextStyle(
        fontSize: 14,
        fontFamily: 'monospace',
        fontWeight: FontWeight.w500,
      ),
      decoration: _buildInputDecoration(
        context,
        hint: 'https://api.example.com/v1/resource',
        prefixIcon: Icons.link_rounded,
        suffixIcon: IconButton(
          icon: const Icon(Icons.content_paste_rounded, size: 18),
          tooltip: 'Paste from clipboard',
          onPressed: () async {
            final data = await Clipboard.getData(Clipboard.kTextPlain);
            if (data?.text != null) {
              _url.text = data!.text!.trim();
              _onUrlChanged(_url.text);
            }
          },
        ),
      ),
      validator: _validateUrl,
    );

    final sendBtn = ElevatedButton.icon(
      onPressed: _sending ? null : _send,
      icon: _sending
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.send_rounded, size: 18),
      label: Text(_sending ? 'Sending' : 'Send'),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(110, 50),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 1,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  methodSelector,
                  const SizedBox(width: 10),
                  Expanded(child: urlField),
                ],
              ),
              const SizedBox(height: 12),
              sendBtn,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            methodSelector,
            const SizedBox(width: 10),
            Expanded(child: urlField),
            const SizedBox(width: 10),
            sendBtn,
          ],
        );
      },
    );
  }

  Widget _buildTabButton(
    String label, {
    int? count,
    String? badge,
    required int index,
    bool isDisabled = false,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isSelected = _requestTab == index;
    final primary = isDark ? AppColor.darkPrimary : AppColor.primary;

    return Expanded(
      child: Opacity(
        opacity: isDisabled ? 0.4 : 1.0,
        child: InkWell(
          onTap: isDisabled ? null : () => setState(() => _requestTab = index),
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 9),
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
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    color: isSelected
                        ? primary
                        : (isDark ? AppColor.darkMuted : AppColor.muted),
                  ),
                ),
                if ((count ?? 0) > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? primary.withValues(alpha: 0.15)
                          : Colors.grey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? primary
                            : (isDark ? AppColor.darkMuted : AppColor.muted),
                      ),
                    ),
                  ),
                ],
                if (badge != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    badge,
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(BuildContext context) {
    switch (_requestTab) {
      case 0:
        return _KvEditor(
          key: const ValueKey('params_tab'),
          rows: _params,
          keyHint: 'Parameter key (e.g., page)',
          valueHint: 'Value (e.g., 1)',
          onAdd: () => _addRow(_params),
          onRemove: (row) => _removeRow(_params, row),
          onChanged: () => setState(() {}),
        );
      case 1:
        return Column(
          key: const ValueKey('headers_tab'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Add Presets:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColor.darkMuted
                    : AppColor.muted,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _HeaderPresetChip(
                  label: 'JSON Content-Type',
                  onTap: () =>
                      _addHeaderPreset('Content-Type', 'application/json'),
                ),
                _HeaderPresetChip(
                  label: 'Bearer Auth',
                  onTap: () =>
                      _addHeaderPreset('Authorization', 'Bearer <your_token>'),
                ),
                _HeaderPresetChip(
                  label: 'User-Agent',
                  onTap: () => _addHeaderPreset('User-Agent', 'RestManMaity/1.0'),
                ),
                _HeaderPresetChip(
                  label: 'No-Cache',
                  onTap: () => _addHeaderPreset('Cache-Control', 'no-cache'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _KvEditor(
              rows: _headers,
              keyHint: 'Header name (e.g., Authorization)',
              valueHint: 'Value',
              onAdd: () => _addRow(_headers),
              onRemove: (row) => _removeRow(_headers, row),
              onChanged: () => setState(() {}),
            ),
          ],
        );
      default:
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final isJsonValid =
            _body.text.trim().isEmpty || tryPrettyJson(_body.text) != null;

        return Column(
          key: const ValueKey('body_tab'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_method.sendsBody)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.amber.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: Colors.amber,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Note: ${_method.label} requests typically do not contain a payload.',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Toolbar for Body
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isJsonValid
                        ? const Color(0xFF10B981).withValues(alpha: 0.12)
                        : Colors.red.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isJsonValid
                            ? Icons.check_circle_rounded
                            : Icons.error_outline_rounded,
                        size: 14,
                        color: isJsonValid
                            ? const Color(0xFF10B981)
                            : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _body.text.trim().isEmpty
                            ? 'Raw JSON'
                            : (isJsonValid ? 'Valid JSON' : 'Invalid JSON'),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isJsonValid
                              ? const Color(0xFF10B981)
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                PopupMenuButton<String>(
                  tooltip: 'Templates',
                  position: PopupMenuPosition.under,
                  onSelected: _applyBodyTemplate,
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: '{\n  "name": "Jane Doe",\n  "email": "jane@example.com"\n}',
                      child: Text('User Profile Sample'),
                    ),
                    PopupMenuItem(
                      value: '{\n  "username": "user123",\n  "password": "secretpassword"\n}',
                      child: Text('Auth Login Sample'),
                    ),
                    PopupMenuItem(
                      value: '{\n  "query": "status:active"\n}',
                      child: Text('Search Query Sample'),
                    ),
                  ],
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 0, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.data_object_rounded, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Templates',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _beautifyJson,
                  icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
                  label: const Text('Format', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _body.clear()),
                  icon: const Icon(Icons.clear_rounded, size: 15),
                  tooltip: 'Clear body',
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Textfield for body
            Container(
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF0D1526)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppColor.darkBorder : Colors.grey.shade300,
                ),
              ),
              child: TextField(
                controller: _body,
                enabled: _method.sendsBody,
                minLines: 8,
                maxLines: 14,
                keyboardType: TextInputType.multiline,
                autocorrect: false,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  height: 1.4,
                ),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: '{\n  "key": "value"\n}',
                  hintStyle: TextStyle(
                    color: isDark ? AppColor.darkMuted : AppColor.muted,
                    fontFamily: 'monospace',
                    fontSize: 13,
                  ),
                  contentPadding: const EdgeInsets.all(14),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        );
    }
  }

  // ---------------------------------------------------------------------------
  // Response Section
  // ---------------------------------------------------------------------------
  Widget _buildResponseSection(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = isDark ? AppColor.darkPrimary : AppColor.primary;

    final Widget body;

    if (_sending) {
      body = _ModernCard(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Column(
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Connecting to Server...',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Sending request and waiting for response',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark ? AppColor.darkMuted : AppColor.muted,
                ),
              ),
            ],
          ),
        ),
      );
    } else if (_error != null) {
      body = _ModernCard(
        color: Colors.red.withValues(alpha: isDark ? 0.15 : 0.05),
        borderColor: Colors.red.withValues(alpha: 0.3),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                size: 30,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Request Failed',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 8),
            SelectableText(
              _error!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isDark ? Colors.red.shade200 : Colors.red.shade900,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _send,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: BorderSide(color: Colors.red.withValues(alpha: 0.4)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      );
    } else if (_response == null) {
      body = _ModernCard(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.travel_explore_rounded,
                  size: 32,
                  color: primary,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'No Response Yet',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Configure your endpoint and tap "Send" to preview real-time HTTP response status, headers, and body payload.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark ? AppColor.darkMuted : AppColor.muted,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      body = _ResponseDetailsView(
        response: _response!,
        selectedTab: _responseTab,
        onTabChanged: (i) => setState(() => _responseTab = i),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _BadgeIcon(icon: Icons.data_object_rounded, color: primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Response Inspector',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    'Inspect status codes, response time, headers & body',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark ? AppColor.darkMuted : AppColor.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        body,
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Response Details View
// ---------------------------------------------------------------------------
class _ResponseDetailsView extends StatelessWidget {
  const _ResponseDetailsView({
    required this.response,
    required this.selectedTab,
    required this.onTabChanged,
  });

  final ApiResponse response;
  final int selectedTab;
  final ValueChanged<int> onTabChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final statusColor = _getStatusColor(response.statusCode, isDark);
    final latencyColor = _getLatencyColor(response.durationMs, isDark);
    final latencyLabel = response.durationMs < 400
        ? 'Fast'
        : (response.durationMs < 1000 ? 'Normal' : 'Slow');

    return _ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Metrics Row
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _MetricTag(
                label: '${response.statusCode} ${response.reason}',
                color: statusColor,
                icon: response.isSuccess
                    ? Icons.check_circle_rounded
                    : Icons.error_rounded,
              ),
              _MetricTag(
                label: '${response.durationMs} ms ($latencyLabel)',
                color: latencyColor,
                icon: Icons.speed_rounded,
              ),
              _MetricTag(
                label: _formatBytes(response.sizeBytes),
                color: isDark ? AppColor.darkMuted : AppColor.muted,
                icon: Icons.data_usage_rounded,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Response Tabs
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.2)
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                _buildResponseTabBtn(context, 'Body Payload', index: 0),
                _buildResponseTabBtn(
                  context,
                  'Headers (${response.headers.length})',
                  index: 1,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Tab Content
          if (selectedTab == 0) ...[
            Row(
              children: [
                Text(
                  'Format: JSON',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColor.darkMuted : AppColor.muted,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: response.prettyBody));
                    // ScaffoldMessenger.of(context).showSnackBar(
                    //   SnackBar(
                    //     content: const Row(
                    //       children: [
                    //         Icon(Icons.copy_rounded, color: Colors.white, size: 18),
                    //         SizedBox(width: 8),
                    //         Text('Response body copied to clipboard!'),
                    //       ],
                    //     ),
                    //     behavior: SnackBarBehavior.floating,
                    //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    //   ),
                    // );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text(
                    'Copy Body',
                    style: TextStyle(fontSize: 12),
                  ),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              constraints: const BoxConstraints(maxHeight: 380),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF0D1526)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppColor.darkBorder : Colors.grey.shade300,
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: SelectableText(
                  response.prettyBody.isEmpty
                      ? '(Empty Response)'
                      : response.prettyBody,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ] else ...[
            Container(
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF0D1526)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppColor.darkBorder : Colors.grey.shade300,
                ),
              ),
              child: response.headers.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'No response headers',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: response.headers.length,
                      separatorBuilder: (_, index) => Divider(
                        height: 1,
                        color: isDark
                            ? AppColor.darkBorder
                            : Colors.grey.shade200,
                      ),
                      itemBuilder: (context, index) {
                        final h = response.headers[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 3,
                                child: SelectableText(
                                  h.key,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 5,
                                child: SelectableText(
                                  h.value,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'monospace',
                                    color: isDark
                                        ? AppColor.darkMuted
                                        : AppColor.muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResponseTabBtn(
    BuildContext context,
    String label, {
    required int index,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isSelected = selectedTab == index;
    final primary = isDark ? AppColor.darkPrimary : AppColor.primary;

    return Expanded(
      child: InkWell(
        onTap: () => onTabChanged(index),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? AppColor.darkSurface : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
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
}

// ---------------------------------------------------------------------------
// Key-Value Editor Component
// ---------------------------------------------------------------------------
class _KvRow {
  _KvRow({String initialKey = '', String initialValue = ''})
    : key = TextEditingController(text: initialKey),
      value = TextEditingController(text: initialValue);

  final TextEditingController key;
  final TextEditingController value;
  bool enabled = true;

  void dispose() {
    key.dispose();
    value.dispose();
  }
}

class _KvEditor extends StatelessWidget {
  const _KvEditor({
    super.key,
    required this.rows,
    required this.keyHint,
    required this.valueHint,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
  });

  final List<_KvRow> rows;
  final String keyHint;
  final String valueHint;
  final VoidCallback onAdd;
  final ValueChanged<_KvRow> onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColor.darkMuted : AppColor.muted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (rows.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.02)
                  : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppColor.darkBorder : Colors.grey.shade200,
              ),
            ),
            child: Column(
              children: [
                Icon(Icons.playlist_add_rounded, size: 28, color: muted),
                const SizedBox(height: 6),
                Text(
                  'No key-value pairs added',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: muted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              for (var i = 0; i < rows.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i == rows.length - 1 ? 0 : 8,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 28,
                        height: 28,
                        child: Checkbox(
                          value: rows[i].enabled,
                          visualDensity: VisualDensity.compact,
                          activeColor: isDark
                              ? AppColor.darkPrimary
                              : AppColor.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          onChanged: (val) {
                            rows[i].enabled = val ?? true;
                            onChanged();
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: rows[i].key,
                          enabled: rows[i].enabled,
                          onChanged: (_) => onChanged(),
                          autocorrect: false,
                          style: const TextStyle(
                            fontSize: 13,
                            fontFamily: 'monospace',
                          ),
                          decoration: _buildInputDecoration(
                            context,
                            hint: keyHint,
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: rows[i].value,
                          enabled: rows[i].enabled,
                          onChanged: (_) => onChanged(),
                          autocorrect: false,
                          style: const TextStyle(
                            fontSize: 13,
                            fontFamily: 'monospace',
                          ),
                          decoration: _buildInputDecoration(
                            context,
                            hint: valueHint,
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: () => onRemove(rows[i]),
                        tooltip: 'Remove',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text(
              'Add Pair',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable UI Components & Helpers
// ---------------------------------------------------------------------------
class _ModernCard extends StatelessWidget {
  const _ModernCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? (isDark ? AppColor.darkSurface : Colors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              borderColor ??
              (isDark ? AppColor.darkBorder : Colors.grey.shade200),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.12 : 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  const _BadgeIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? AppColor.darkBorder : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add_rounded, size: 14, color: Colors.grey),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColor.darkMuted : AppColor.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderPresetChip extends StatelessWidget {
  const _HeaderPresetChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColor.darkPrimary : AppColor.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: primary.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, size: 14, color: primary),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTag extends StatelessWidget {
  const _MetricTag({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _MethodBadge extends StatelessWidget {
  const _MethodBadge({required this.method, this.isCompact = false});

  final HttpMethod method;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 8 : 10,
        vertical: isCompact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: method.bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        method.label,
        style: TextStyle(
          fontSize: isCompact ? 11 : 12,
          fontWeight: FontWeight.w900,
          color: method.color,
        ),
      ),
    );
  }
}

extension on HttpMethod {
  Color get color => switch (this) {
    HttpMethod.get => const Color(0xFF10B981),
    HttpMethod.post => const Color(0xFFF59E0B),
    HttpMethod.put => const Color(0xFF3B82F6),
    HttpMethod.patch => const Color(0xFF8B5CF6),
    HttpMethod.delete => const Color(0xFFEF4444),
    HttpMethod.head => const Color(0xFF06B6D4),
    HttpMethod.options => const Color(0xFF64748B),
  };

  Color get bg => switch (this) {
    HttpMethod.get => const Color(0xFF10B981).withValues(alpha: 0.15),
    HttpMethod.post => const Color(0xFFF59E0B).withValues(alpha: 0.15),
    HttpMethod.put => const Color(0xFF3B82F6).withValues(alpha: 0.15),
    HttpMethod.patch => const Color(0xFF8B5CF6).withValues(alpha: 0.15),
    HttpMethod.delete => const Color(0xFFEF4444).withValues(alpha: 0.15),
    HttpMethod.head => const Color(0xFF06B6D4).withValues(alpha: 0.15),
    HttpMethod.options => const Color(0xFF64748B).withValues(alpha: 0.15),
  };
}

Color _getStatusColor(int code, bool isDark) {
  if (code >= 500) return isDark ? AppColor.darkOffline : AppColor.offline;
  if (code >= 400) return isDark ? AppColor.darkSlow : AppColor.slow;
  if (code >= 300) return isDark ? AppColor.darkPrimary : AppColor.primary;
  return isDark ? AppColor.darkOnline : AppColor.online;
}

Color _getLatencyColor(int durationMs, bool isDark) {
  if (durationMs > 1000) {
    return isDark ? AppColor.darkOffline : AppColor.offline;
  }
  if (durationMs > 400) {
    return isDark ? AppColor.darkSlow : AppColor.slow;
  }
  return isDark ? AppColor.darkOnline : AppColor.online;
}

String _formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

InputDecoration _buildInputDecoration(
  BuildContext context, {
  required String hint,
  IconData? prefixIcon,
  Widget? suffixIcon,
  bool isDense = false,
}) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  OutlineInputBorder border([
    Color color = Colors.transparent,
    double width = 1,
  ]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color, width: width),
  );

  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      color: (isDark ? AppColor.darkMuted : AppColor.muted).withValues(
        alpha: 0.7,
      ),
      fontSize: isDense ? 12.5 : 13.5,
    ),
    filled: true,
    fillColor: isDark
        ? Colors.black.withValues(alpha: 0.2)
        : Colors.grey.shade100,
    isDense: isDense,
    contentPadding: EdgeInsets.symmetric(
      horizontal: 14,
      vertical: isDense ? 10 : 14,
    ),
    prefixIcon: prefixIcon != null
        ? Icon(
            prefixIcon,
            size: 18,
            color: isDark ? AppColor.darkMuted : AppColor.muted,
          )
        : null,
    suffixIcon: suffixIcon,
    border: border(),
    enabledBorder: border(isDark ? AppColor.darkBorder : Colors.grey.shade300),
    focusedBorder: border(
      isDark ? AppColor.darkPrimary : AppColor.primary,
      1.5,
    ),
    errorBorder: border(Colors.red.shade400),
    focusedErrorBorder: border(Colors.red.shade400, 1.5),
  );
}
