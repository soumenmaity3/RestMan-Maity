import 'package:flutter/material.dart';

/// Asks the user to confirm deleting an endpoint.
///
/// [onConfirm] does the actual delete. While it runs, the dialog shows
/// "Deleting…" and can't be closed. If it throws, the dialog stays open with an
/// error message. Returns true if the endpoint was deleted, false if the user
/// cancelled.
Future<bool> showDeleteEndpointDialog(
  BuildContext context, {
  required String name,
  required String url,
  required Future<void> Function() onConfirm,
}) async {
  final deleted = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (_) => _DeleteEndpointDialog(name: name, url: url, onConfirm: onConfirm),
  );
  return deleted ?? false;
}

class _DeleteEndpointDialog extends StatefulWidget {
  const _DeleteEndpointDialog({
    required this.name,
    required this.url,
    required this.onConfirm,
  });

  final String name;
  final String url;
  final Future<void> Function() onConfirm;

  @override
  State<_DeleteEndpointDialog> createState() => _DeleteEndpointDialogState();
}

class _DeleteEndpointDialogState extends State<_DeleteEndpointDialog> {
  bool _deleting = false;
  String? _error;

  Future<void> _delete() async {
    final navigator = Navigator.of(context);
    setState(() {
      _deleting = true;
      _error = null;
    });
    try {
      await widget.onConfirm();
      if (mounted) navigator.pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _error = 'Couldn’t delete this endpoint. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final redColor = isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
    final redBg = redColor.withValues(alpha: 0.12);
    final redBorder = redColor.withValues(alpha: 0.3);

    final cardBg = isDark ? const Color(0xFF131C2E) : scheme.surface;
    final borderColor = isDark ? const Color(0xFF243044) : scheme.outlineVariant.withValues(alpha: 0.6);
    final previewBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);

    return PopScope(
      canPop: !_deleting,
      child: Dialog(
        backgroundColor: cardBg,
        elevation: 12,
        shadowColor: Colors.black.withValues(alpha: 0.4),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: borderColor, width: 1),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header with glowing danger badge & close button
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: redBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: redBorder),
                      ),
                      child: Icon(
                        Icons.delete_forever_rounded,
                        color: redColor,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Delete Endpoint?',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: isDark ? const Color(0xFFF1F5F9) : scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'This action is permanent.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDark ? const Color(0xFF94A3B8) : scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _deleting ? null : () => Navigator.of(context).pop(false),
                      tooltip: 'Close',
                      icon: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: isDark ? const Color(0xFF94A3B8) : scheme.onSurfaceVariant,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                Text(
                  'Are you sure you want to delete this endpoint? It will stop being monitored immediately.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? const Color(0xFFCBD5E1) : scheme.onSurface.withValues(alpha: 0.8),
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),

                // Target Endpoint Info Preview Box
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: previewBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? const Color(0xFF1E293B) : scheme.outlineVariant.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.dns_outlined,
                          size: 20,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: isDark ? const Color(0xFFF1F5F9) : scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.url,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontFamily: 'monospace',
                                color: isDark ? const Color(0xFF94A3B8) : scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Error Message (if any)
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: redBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: redBorder),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline_rounded, size: 18, color: redColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _error!,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: redColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 22),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        autofocus: true,
                        onPressed: _deleting ? null : () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          side: BorderSide(
                            color: isDark ? const Color(0xFF334155) : scheme.outlineVariant,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: isDark ? const Color(0xFFCBD5E1) : scheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _deleting ? null : _delete,
                        icon: _deleting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.delete_outline_rounded, size: 18),
                        label: Text(
                          _deleting ? 'Deleting…' : 'Delete',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          backgroundColor: redColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}