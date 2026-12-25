import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/download_utils.dart';
import '../../../../shared/widgets/download_button.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/presentation/list_form_cubit.dart';
import '../../../registers/domain/fund_controls_entities.dart';
import '../bloc/audit_reports_cubit.dart';

/// Annual audit summaries with their files. Loads on its own, so a failure
/// here leaves the fund figures alone.
class FundAuditSection extends StatelessWidget {
  const FundAuditSection({super.key, required this.lang, required this.openFile});

  final String lang;
  final FileOpener openFile;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return BlocBuilder<AuditReportsCubit, ListFormState<List<AuditReport>>>(
      builder: (context, state) {
        final reports = state.data;
        return AppCard(
          title: loc.auditReportsMemberTitle,
          trailing: reports == null || reports.isEmpty
              ? null
              : Text(
                  loc.auditReportsMemberCount(bnNumber(reports.length, locale: lang)),
                  style: theme.textTheme.bodySmall,
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(loc.auditReportsMemberHint, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              if (reports != null && reports.isNotEmpty)
                for (final report in reports)
                  _Report(report: report, lang: lang, openFile: openFile)
              else if (state.loading)
                const SkeletonLoader(lines: 2)
              else if (state.loadError != null)
                InlineError(
                  message: loc.auditReportsLoadError,
                  onRetry: context.read<AuditReportsCubit>().load,
                )
              else
                EmptyState(
                  icon: Icons.fact_check_outlined,
                  message: '${loc.auditReportsMemberEmpty}\n${loc.auditReportsMemberEmptyHint}',
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Report extends StatelessWidget {
  const _Report({required this.report, required this.lang, required this.openFile});

  final AuditReport report;
  final String lang;
  final FileOpener openFile;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final date = DateTime.tryParse(report.publishedAt ?? report.reportDate)?.toLocal();
    final summary = (report.summaryText ?? '').trim();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.auditReportsFyLabel(bnNumber(report.fiscalYear, locale: lang)),
            style: theme.textTheme.titleSmall,
          ),
          Text(
            [
              if (report.isPublished) loc.auditReportsPublished,
              if (date != null) bnDate(date, locale: lang),
            ].join(' · '),
            style: muted,
          ),
          const SizedBox(height: 6),
          Text(
            summary.isEmpty ? loc.auditReportsNoSummary : summary,
            style: summary.isEmpty ? muted : null,
          ),
          const SizedBox(height: 8),
          if (report.hasFile)
            DownloadButton(
              label: loc.auditReportsDownload,
              fetch: () => context.read<AuditReportsCubit>().download(report.id),
              fileName: 'audit-report-${report.fiscalYear}.pdf',
              failedMessage: loc.auditReportsDownloadError,
              openFile: openFile,
            )
          else
            Text(loc.auditReportsNoFile, style: muted),
        ],
      ),
    );
  }
}
