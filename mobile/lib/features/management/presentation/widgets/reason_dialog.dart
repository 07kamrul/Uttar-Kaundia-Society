import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../member/presentation/widgets/member_ui.dart' show NoticeBanner, NoticeTone;

/// Readable width on tablets.
const double _maxWidth = 480;

/// Asks for a free-text reason (reject / cancel flows). Returns the trimmed
/// text, or null when dismissed. [validator] errors are shown inline and keep
/// the dialog open.
///
/// With [onSubmit] the dialog sends the reason itself and closes only once that
/// worked; while it runs nothing can be pressed, and a failure ([onSubmit]
/// returns the message to show) keeps everything that was typed. [options] are
/// extra choices shown above the text, such as the fields to correct.
/// [suggestions] may still be loading: they appear when they arrive.
Future<String?> showReasonDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String? label,
  String? hint,
  String? summary,
  String? cancelLabel,
  int maxLength = 500,
  String? Function(String text)? validator,
  FutureOr<List<String>> suggestions = const [],
  Widget? options,
  Future<String?> Function(String text)? onSubmit,
  bool isDestructive = true,
}) {
  // It can fail before the dialog is there to handle that.
  if (suggestions is Future<List<String>>) suggestions.ignore();
  return showDialog<String>(
    context: context,
    barrierDismissible: onSubmit == null,
    builder: (_) => _ReasonDialog(
      suggestions: suggestions,
      title: title,
      confirmLabel: confirmLabel,
      label: label,
      hint: hint,
      summary: summary,
      cancelLabel: cancelLabel,
      maxLength: maxLength,
      validator: validator,
      options: options,
      onSubmit: onSubmit,
      isDestructive: isDestructive,
    ),
  );
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.confirmLabel,
    required this.maxLength,
    this.suggestions = const [],
    this.label,
    this.hint,
    this.summary,
    this.cancelLabel,
    this.validator,
    this.options,
    this.onSubmit,
    this.isDestructive = true,
  });

  /// Canned reasons (admin_console): tapping one fills the editable text.
  final FutureOr<List<String>> suggestions;
  final String title;
  final String confirmLabel;
  final String? label;
  final String? hint;
  final String? summary;
  final String? cancelLabel;
  final int maxLength;
  final String? Function(String text)? validator;
  final Widget? options;
  final Future<String?> Function(String text)? onSubmit;

  /// Red confirm button; false for a friendly step such as an approval.
  final bool isDestructive;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _controller = TextEditingController();
  String? _error;
  String? _failure;
  bool _sending = false;
  List<String> _suggestions = const [];

  @override
  void initState() {
    super.initState();
    _loadSuggestions();
  }

  /// The usual reasons are a help only: without them one can be typed.
  Future<void> _loadSuggestions() async {
    final given = widget.suggestions;
    if (given is List<String>) {
      _suggestions = given;
      return;
    }
    try {
      final reasons = await given;
      if (mounted) setState(() => _suggestions = reasons);
    } catch (e) {
      debugPrint('Usual reasons not loaded: ${e.runtimeType}');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    final error = widget.validator?.call(text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final send = widget.onSubmit;
    if (send == null) {
      Navigator.of(context).pop(text);
      return;
    }
    setState(() {
      _sending = true;
      _failure = null;
    });
    final failure = await send(text);
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(text);
      return;
    }
    setState(() {
      _sending = false;
      _failure = failure;
    });
  }

  void _useSuggestion(String reason) => setState(() {
        _controller.text = reason;
        _controller.selection = TextSelection.collapsed(offset: reason.length);
        _error = null;
      });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: !_sending,
      child: Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.title, style: theme.textTheme.titleLarge),
                if (widget.summary != null) ...[
                  const SizedBox(height: 8),
                  Text(widget.summary!,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
                const SizedBox(height: 16),
                AbsorbPointer(absorbing: _sending, child: _inputs(context)),
                if (_failure != null) ...[
                  const SizedBox(height: 8),
                  Semantics(
                    liveRegion: true,
                    child: NoticeBanner(tone: NoticeTone.error, message: _failure!, margin: EdgeInsets.zero),
                  ),
                ],
                const SizedBox(height: 8),
                _actions(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputs(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.options != null) ...[widget.options!, const SizedBox(height: 12)],
          if (_suggestions.isNotEmpty) ...[
            Text(AppLocalizations.of(context).reasonPickerLabel, style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final reason in _suggestions)
                  ActionChip(label: Text(reason), onPressed: () => _useSuggestion(reason)),
              ],
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 3,
            maxLines: 5,
            maxLength: widget.maxLength,
            decoration: InputDecoration(
              labelText: widget.label,
              hintText: widget.hint,
              errorText: _error,
              alignLabelWithHint: true,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
        ],
      );

  Widget _actions(BuildContext context) => Wrap(
        alignment: WrapAlignment.end,
        spacing: 8,
        runSpacing: 8,
        children: [
          TextButton(
            onPressed: _sending ? null : () => Navigator.of(context).pop(),
            child: Text(widget.cancelLabel ?? AppLocalizations.of(context).commonCancel),
          ),
          AppButton(
            label: widget.confirmLabel,
            variant: widget.isDestructive ? AppButtonVariant.danger : AppButtonVariant.primary,
            loading: _sending,
            onPressed: _submit,
          ),
        ],
      );
}
