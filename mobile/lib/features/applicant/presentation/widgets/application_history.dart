import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/applicant_application.dart';
import 'correction_banner.dart' show correctionFieldLabel;

class ApplicationHistory extends StatelessWidget {
  const ApplicationHistory({super.key, required this.entries});

  final List<HistoryEntry> entries;

  @override
  Widget build(BuildContext context) => AppCard(
        title: AppLocalizations.of(context).applicationTimelineTitle,
        child: Column(children: [for (final e in entries) _Entry(entry: e)]),
      );
}

class _Entry extends StatelessWidget {
  const _Entry({required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final date = entry.date;
    final when = entry.isUpcoming
        ? l10n.applicationHistoryUpcoming
        : (date == null ? null : bnDate(date, locale: l10n.localeName));
    final title = switch (entry.kind) {
      HistoryKind.submitted => l10n.applicationHistorySubmitted,
      HistoryKind.returned => l10n.applicationHistoryReturned,
      HistoryKind.resubmitted => l10n.applicationHistoryResubmitted,
      HistoryKind.approved => l10n.applicationHistoryApproved,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            entry.isUpcoming ? Icons.radio_button_unchecked : Icons.check_circle,
            size: 20,
            color: entry.isUpcoming ? theme.colorScheme.outline : theme.colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                if (when != null) Text(when, style: theme.textTheme.bodySmall),
                if (entry.reason?.isNotEmpty ?? false) Text(entry.reason!),
                if (entry.fields.isNotEmpty)
                  Text(
                    entry.fields.map((f) => correctionFieldLabel(l10n, f)).join(', '),
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
