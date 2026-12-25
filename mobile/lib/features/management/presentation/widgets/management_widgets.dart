import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../core/feature_flags/feature_flag.dart';
import '../../../../core/feature_flags/feature_flag_builder.dart' show flagEnabled;
import '../../../../core/layout/responsive.dart';
import '../../../../core/network/api_error_messages.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/phone_display.dart';
import '../../../../shared/widgets/plain_confirm.dart';

export 'management_record_widgets.dart';
export 'reason_dialog.dart';

/// Max width of management dialogs so they never stretch across tablets.
const double _dialogMaxWidth = 480;

/// Pull-to-refresh gives up waiting after this long (the bloc still reports
/// its own errors).
const Duration _refreshTimeout = Duration(seconds: 20);

/// Localized text for an [ApiException] (mirrors the Angular error boxes).
String describeApiError(BuildContext context, Object? error) =>
    apiErrorMessage(AppLocalizations.of(context), error ?? Object());

/// Pull-to-refresh helper: dispatches [event] and completes once
/// [whileLoading] is no longer true, so the [RefreshIndicator] spinner tracks the
/// real request.
Future<void> reloadAndWait<E, S>(
  Bloc<E, S> bloc,
  E event, {
  required bool Function(S state) whileLoading,
}) async {
  final finished =
      bloc.stream.firstWhere((s) => !whileLoading(s)).timeout(_refreshTimeout);
  bloc.add(event);
  try {
    await finished;
  } on TimeoutException {
    // Slow network: stop the spinner; the bloc surfaces its own outcome.
  } on StateError {
    // The bloc closed (page left) before the reload finished.
  }
}

/// Small label/value row used by detail screens (dt/dd grid in Angular).
/// [expanded] stacks the label above the value for long text (addresses).
class InfoRow extends StatelessWidget {
  const InfoRow(
      {super.key,
      required this.label,
      required this.value,
      this.expanded = false,
      this.valueWidget});

  /// Phone number row: formatted number with call / WhatsApp / copy actions
  /// (icon-only when [compact]); blank numbers show the usual dash.
  factory InfoRow.phone({
    Key? key,
    required String label,
    required String? phone,
    bool compact = false,
  }) {
    final blank = (phone ?? '').trim().isEmpty;
    return InfoRow(
      key: key,
      label: label,
      value: phone ?? '',
      valueWidget: blank ? null : PhoneDisplay(phone, compact: compact),
    );
  }

  final String label;
  final String value;
  final bool expanded;

  /// Replaces the plain [value] text (e.g. a [PhoneDisplay]).
  final Widget? valueWidget;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelText = Text(
      label,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    final valueText = valueWidget ??
        Text(
          value.trim().isEmpty ? '—' : value,
          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: expanded
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [labelText, const SizedBox(height: 2), valueText],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: labelText),
                const SizedBox(width: 12),
                Expanded(flex: 3, child: valueText),
              ],
            ),
    );
  }
}

/// Section heading inside a detail page: gold accent bar + emerald title.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: theme.colorScheme.secondary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-screen image preview dialog (zoomable) with error fallback.
Future<void> showImagePreview(BuildContext context, String url, String alt) {
  return showDialog<void>(
    context: context,
    builder: (_) => _ImagePreviewDialog(url: url, alt: alt),
  );
}

class _ImagePreviewDialog extends StatelessWidget {
  const _ImagePreviewDialog({required this.url, required this.alt});

  final String url;
  final String alt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context);
    return Dialog(
      insetPadding: EdgeInsets.all(context.isCompact ? 12 : 32),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 960,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
              child: Row(
                children: [
                  Icon(Icons.image_outlined, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(alt,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium),
                  ),
                  IconButton(
                    tooltip: loc.commonClose,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: InteractiveViewer(
                maxScale: 5,
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => _PreviewMissing(
                      message: loc.adminSubmissionDetailFileMissing),
                  loadingBuilder: (_, child, progress) => progress == null
                      ? child
                      : const SizedBox(
                          height: 240,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewMissing extends StatelessWidget {
  const _PreviewMissing({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.broken_image_outlined, size: 40, color: muted),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// Single-select dropdown field with label.
class SelectField<T> extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: items,
      onChanged: onChanged,
    );
  }
}

/// Date field backed by showDatePicker (yyyy-MM-dd string values).
class DateField extends StatefulWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final String? hint;

  @override
  State<DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<DateField> {
  final TextEditingController _controller = TextEditingController();

  void _showValue() =>
      _controller.text = bnIsoDate(widget.value, locale: AppLocalizations.of(context).localeName);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _showValue();
  }

  @override
  void didUpdateWidget(DateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) _showValue();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final initial = DateTime.tryParse(widget.value) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      widget.onChanged(DateFormat('yyyy-MM-dd').format(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.hint,
        suffixIcon: const Icon(Icons.event_outlined),
      ),
      onTap: _pick,
    );
  }
}

/// A locally picked file ready for upload.
class UploadTarget {
  const UploadTarget({required this.path, required this.fileName});

  final String path;
  final String fileName;
}

/// Same look as AppDialog.confirm but returns the result (AppDialog.confirm
/// is typed `Future<void>`, pages need the boolean).
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) {
  // ui_a11y_v2: a question, one sentence, "হ্যাঁ, …" / "না, ফিরে যান".
  if (flagEnabled(FeatureFlag.uiA11yV2)) {
    return showPlainConfirm(
      context,
      title: title,
      consequence: message,
      action: confirmLabel ?? AppLocalizations.of(context).commonConfirmAction,
      destructive: destructive,
    );
  }
  final loc = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _dialogMaxWidth),
        child: Text(message),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(cancelLabel ?? loc.commonCancel),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error)
              : null,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel ?? loc.commonConfirmAction),
        ),
      ],
    ),
  ).then((value) => value == true);
}
