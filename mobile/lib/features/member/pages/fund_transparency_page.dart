import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_filex/open_filex.dart';

import '../../../core/di/injector.dart';
import '../../../core/format/bn_format.dart';
import '../../../core/layout/responsive.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/download_utils.dart';
import '../../../shared/widgets/widgets.dart';
import '../data/finance_repository.dart';
import '../domain/finance_entities.dart';
import '../presentation/bloc/audit_reports_cubit.dart';
import '../presentation/bloc/fund_transparency_bloc.dart';
import '../presentation/widgets/fund_audit_section.dart';
import '../presentation/widgets/fund_charts_section.dart';
import '../presentation/widgets/fund_ledger_section.dart';
import '../presentation/widgets/fund_summary_section.dart';
import '../presentation/widgets/member_ui.dart';

/// Port of Angular FundTransparencyComponent: period choice, totals, charts,
/// the filterable ledger, the PDF report and the audit summaries.
class FundTransparencyPage extends StatelessWidget {
  const FundTransparencyPage({super.key, this.repository, this.openFile = saveAndOpenFile});

  final FinanceRepository? repository;
  final FileOpener openFile;

  @override
  Widget build(BuildContext context) {
    final repo = repository ?? FinanceRepository(apiClient: sl<ApiClient>());
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              FundTransparencyBloc(repository: repo)..add(const FundStarted(FinancePeriod.month)),
        ),
        BlocProvider(create: (_) => AuditReportsCubit(repo)..load()),
      ],
      child: _FundView(openFile: openFile),
    );
  }
}

class _FundView extends StatelessWidget {
  const _FundView({required this.openFile});

  final FileOpener openFile;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: BlocConsumer<FundTransparencyBloc, FundTransparencyState>(
          listenWhen: (_, state) => state.pdfSavedPath != null,
          listener: (context, state) {
            OpenFilex.open(state.pdfSavedPath!);
            context.read<FundTransparencyBloc>().add(const FundPdfSavedPathCleared());
          },
          builder: _body,
        ),
      );

  Widget _body(BuildContext context, FundTransparencyState state) {
    final loc = AppLocalizations.of(context);
    final bloc = context.read<FundTransparencyBloc>();
    final lang = Localizations.localeOf(context).languageCode == 'bn' ? 'bn' : 'en';
    return PageBody(
      onRefresh: () => Future.wait([
        context.read<AuditReportsCubit>().load(),
        reloadAndWait<FundTransparencyState>(
          bloc,
          () => bloc.add(const FundReloaded()),
          (s) => s.status != FundStatus.loading && !s.ledgerLoading,
        ),
      ]),
      children: [
        PageHeader(
          title: loc.memberFundTransparencyTitle,
          subtitle: loc.memberFundTransparencySubtitle,
          icon: Icons.account_balance_outlined,
        ),
        Gutter(
          child: MetaChip(
            icon: Icons.visibility_outlined,
            text: loc.memberFundTransparencyReadOnlyNote,
          ),
        ),
        _pdfButton(loc, bloc, state),
        if (state.pdfError)
          NoticeBanner(tone: NoticeTone.error, message: loc.memberFundTransparencyErrorsPdfFailed),
        _PeriodChips(state: state, onPick: (p) => _onPeriod(context, bloc, p)),
        if (state.period == FinancePeriod.custom && state.customFrom != null)
          Gutter(
            child: MetaChip(
              icon: Icons.date_range,
              text: '${_date(state.customFrom, lang)} – ${_date(state.customTo, lang)}',
            ),
          ),
        ..._figures(state, loc, bloc, lang),
        FundAuditSection(lang: lang, openFile: openFile),
      ],
    );
  }

  Widget _pdfButton(AppLocalizations loc, FundTransparencyBloc bloc, FundTransparencyState state) =>
      Gutter(
        vertical: 8,
        child: Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: loc.memberFundTransparencyDownloadPdf,
            icon: Icons.picture_as_pdf_outlined,
            variant: AppButtonVariant.secondary,
            loading: state.pdfDownloading,
            onPressed: state.status == FundStatus.loading
                ? null
                : () => bloc.add(const FundReportDownloaded()),
          ),
        ),
      );

  List<Widget> _figures(
    FundTransparencyState state,
    AppLocalizations loc,
    FundTransparencyBloc bloc,
    String lang,
  ) {
    final summary = state.summary;
    if (state.status == FundStatus.failure) {
      return [
        InlineError(
          message: loc.memberFundTransparencyErrorsLoadFailed,
          onRetry: () => bloc.add(const FundReloaded()),
        ),
      ];
    }
    // Never show one period's figures under another period's name.
    if (state.status == FundStatus.loading || summary == null) {
      return const [SkeletonLoader(lines: 8)];
    }
    return [
      FundSummarySection(summary: summary, lang: lang),
      if (state.isEmptyState)
        EmptyState(
          icon: Icons.volunteer_activism_outlined,
          message: '${loc.memberFundTransparencyEmptyTitle}\n${loc.memberFundTransparencyEmptyHint}',
        ),
      FundChartsSection(summary: summary, lang: lang),
      FundLedgerSection(state: state, lang: lang),
    ];
  }

  String _date(String? iso, String lang) {
    final date = DateTime.tryParse(iso ?? '');
    return date == null ? '' : bnDate(date, locale: lang);
  }

  void _onPeriod(BuildContext context, FundTransparencyBloc bloc, FinancePeriod period) {
    if (period == FinancePeriod.custom) {
      _pickCustomRange(context, bloc);
    } else {
      bloc.add(FundPeriodChanged(period));
    }
  }

  Future<void> _pickCustomRange(BuildContext context, FundTransparencyBloc bloc) async {
    final loc = AppLocalizations.of(context);
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: now,
      helpText: loc.memberFundTransparencyFiltersDateRange,
      fieldStartLabelText: loc.memberFundTransparencyFiltersDateFrom,
      fieldEndLabelText: loc.memberFundTransparencyFiltersDateTo,
      builder: (context, child) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 760),
          child: child,
        ),
      ),
    );
    if (range == null || !context.mounted) return;
    bloc.add(FundPeriodChanged(
      FinancePeriod.custom,
      dateFrom: range.start.toIso8601String().substring(0, 10),
      dateTo: range.end.toIso8601String().substring(0, 10),
    ));
  }
}

class _PeriodChips extends StatelessWidget {
  const _PeriodChips({required this.state, required this.onPick});

  final FundTransparencyState state;
  final ValueChanged<FinancePeriod> onPick;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final gutter = context.pageGutter;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 8),
      child: Row(
        children: [
          for (final period in FinancePeriod.values) ...[
            if (period != FinancePeriod.values.first) const SizedBox(width: 8),
            ChoiceChip(
              avatar: period == FinancePeriod.custom ? const Icon(Icons.date_range, size: 18) : null,
              label: Text(_periodLabel(period, loc)),
              selected: state.period == period,
              onSelected: (_) => onPick(period),
            ),
          ],
        ],
      ),
    );
  }

  String _periodLabel(FinancePeriod period, AppLocalizations loc) => switch (period) {
        FinancePeriod.month => loc.memberFundTransparencyPeriodMonth,
        FinancePeriod.year => loc.memberFundTransparencyPeriodYear,
        FinancePeriod.custom => loc.memberFundTransparencyPeriodCustom,
        FinancePeriod.all => loc.memberFundTransparencyPeriodAll,
      };
}
