import 'package:flutter/material.dart';

import '../../../../core/network/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/pages/governance_widgets.dart';
import 'code_point_limit_formatter.dart';
import 'management_widgets.dart';

/// Longest reason the server takes, in code points.
const kReasonMaxLength = 500;

/// Asks for a written reason and sends it while the dialog stays open: it
/// closes only once the request succeeded, so a failure never costs the typed
/// text. [send] answers null when done, otherwise the error to show. True when
/// it was sent.
Future<bool> showReasonRequestDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  required String requiredMessage,
  required Future<Object?> Function(String reason) send,
  String? summary,
  String? hint,
  String? label,
  String? placeholder,
  int minLength = 1,
  Future<List<String>>? suggestions,
}) async {
  final sent = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => ReasonRequestDialog(
      title: title,
      confirmLabel: confirmLabel,
      requiredMessage: requiredMessage,
      send: send,
      summary: summary,
      hint: hint,
      label: label,
      placeholder: placeholder,
      minLength: minLength,
      suggestions: suggestions,
    ),
  );
  return sent ?? false;
}

class ReasonRequestDialog extends StatefulWidget {
  const ReasonRequestDialog({
    super.key,
    required this.title,
    required this.confirmLabel,
    required this.requiredMessage,
    required this.send,
    required this.minLength,
    this.summary,
    this.hint,
    this.label,
    this.placeholder,
    this.suggestions,
  });

  final String title;
  final String confirmLabel;
  final String requiredMessage;
  final Future<Object?> Function(String reason) send;
  final int minLength;
  final String? summary;
  final String? hint;
  final String? label;
  final String? placeholder;

  /// Canned reasons; tapping one fills the text, which stays editable.
  final Future<List<String>>? suggestions;

  @override
  State<ReasonRequestDialog> createState() => _ReasonRequestDialogState();
}

class _ReasonRequestDialogState extends State<ReasonRequestDialog> {
  final _text = TextEditingController();
  bool _busy = false;
  bool _tooShort = false;
  Object? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reason = _text.text.trim();
    if (_busy) return;
    if (reason.length < widget.minLength) return setState(() => _tooShort = true);
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.send(reason);
    if (!mounted) return;
    if (error == null) return Navigator.of(context).pop(true);
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        scrollable: true,
        title: Text(widget.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (widget.summary case final summary?) Text(summary, style: theme.textTheme.bodyLarge),
            if (widget.hint case final hint?) Text(hint, style: muted),
            _suggestions(l10n),
            _field(context),
            if (_error case final error?)
              ManagementCallout(message: apiErrorMessage(l10n, error), icon: Icons.error_outline, error: true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(false),
            child: Text(l10n.adminConsoleBulkConfirmNo),
          ),
          AppButton(
            key: const Key('reasonSend'),
            label: widget.confirmLabel,
            variant: AppButtonVariant.danger,
            loading: _busy,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }

  Widget _suggestions(AppLocalizations l10n) => FutureBuilder<List<String>>(
        future: widget.suggestions,
        builder: (context, snapshot) {
          final reasons = snapshot.data ?? const <String>[];
          if (reasons.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.reasonPickerLabel, style: Theme.of(context).textTheme.labelMedium),
              Wrap(
                spacing: 8,
                children: [
                  for (final reason in reasons)
                    ActionChip(label: Text(reason), onPressed: _busy ? null : () => _fill(reason)),
                ],
              ),
            ],
          );
        },
      );

  void _fill(String reason) => setState(() {
        _text.value = TextEditingValue(text: reason, selection: TextSelection.collapsed(offset: reason.length));
        _tooShort = false;
      });

  Widget _field(BuildContext context) => TextField(
        key: const Key('reasonField'),
        controller: _text,
        readOnly: _busy,
        minLines: 3,
        maxLines: 5,
        inputFormatters: const [CodePointLimitFormatter(kReasonMaxLength)],
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.placeholder,
          errorText: _tooShort ? widget.requiredMessage : null,
          errorMaxLines: 3,
          alignLabelWithHint: true,
          counterText: '${govNumber(context, _text.text.runes.length)}/${govNumber(context, kReasonMaxLength)}',
        ),
        onChanged: (_) => setState(() => _tooShort = false),
      );
}
