import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/pages/governance_widgets.dart';
import '../../data/fee_types_repository.dart';
import '../../domain/fee_type_entities.dart';
import '../bloc/fee_history_cubit.dart';
import '../fee_type_texts.dart';
import 'management_page_kit.dart';
import 'management_widgets.dart';

/// One fee: its rate, whether members see it, and the rates it has had.
class FeeTypeCard extends StatefulWidget {
  const FeeTypeCard({
    super.key,
    required this.fee,
    required this.repository,
    required this.today,
    required this.onToggle,
    required this.onEdit,
  });

  final AdminFeeType fee;
  final FeeTypesRepository repository;

  /// `yyyy-MM-dd`.
  final String today;

  /// Null while another action runs.
  final VoidCallback? onToggle;
  final VoidCallback onEdit;

  @override
  State<FeeTypeCard> createState() => _FeeTypeCardState();
}

class _FeeTypeCardState extends State<FeeTypeCard> {
  bool _isOpen = false;

  AdminFeeType get _fee => widget.fee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rate = _fee.latestRate;
    return KeyedSubtree(
      key: Key('feeCard_${_fee.key}'),
      child: AppCard(
        margin: EdgeInsets.zero,
        title: feeTypeLabel(l10n, _fee),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(_fee.key, style: Theme.of(context).textTheme.labelSmall),
            Wrap(spacing: 6, runSpacing: 6, children: _badges(l10n)),
            Text(feeSummary(l10n, _fee), style: Theme.of(context).textTheme.titleSmall),
            InfoRow(label: l10n.adminFeeSettingsTableUnit, value: feeUnitLabel(l10n, _fee.unit)),
            if (rate != null)
              InfoRow(label: l10n.adminFeeSettingsTableStartDate, value: govDate(context, rate.startDate)),
            _activeSwitch(l10n),
            _buttons(l10n),
            if (_isOpen) _history(),
          ],
        ),
      ),
    );
  }

  List<Widget> _badges(AppLocalizations l10n) => [
        for (final (isShown, kind, label) in [
          (_fee.isMissingRate, StatusKind.pending, l10n.adminFeeSettingsNoVersion),
          (_fee.latestRate?.startsAfter(widget.today) ?? false, StatusKind.pending, l10n.adminNoticesStatusScheduled),
          (_fee.isRecurring, StatusKind.neutral, l10n.adminFeeSettingsNewFeeRecurring),
          (_fee.isPayOnce, StatusKind.neutral, l10n.adminFeeSettingsNewFeePayOnce),
        ])
          if (isShown) FitBadge(child: StatusBadge(kind: kind, label: label)),
      ];

  Widget _activeSwitch(AppLocalizations l10n) => SwitchListTile(
        key: Key('feeActive_${_fee.key}'),
        contentPadding: EdgeInsets.zero,
        value: _fee.isActive,
        title: Text(_fee.isActive ? l10n.adminFeeSettingsActive : l10n.adminFeeSettingsInactive),
        onChanged: widget.onToggle == null ? null : (_) => widget.onToggle?.call(),
      );

  Widget _buttons(AppLocalizations l10n) => Wrap(
        spacing: 8,
        children: [
          AppButton(
            key: Key('feeHistory_${_fee.key}'),
            label: _isOpen ? l10n.adminFeeSettingsHideHistory : l10n.adminFeeSettingsViewHistory,
            icon: Icons.history,
            variant: AppButtonVariant.ghost,
            onPressed: () => setState(() => _isOpen = !_isOpen),
          ),
          AppButton(
            key: Key('feeEdit_${_fee.key}'),
            label: l10n.adminFeeSettingsTableEdit,
            icon: Icons.edit_outlined,
            variant: AppButtonVariant.ghost,
            onPressed: widget.onEdit,
          ),
        ],
      );

  /// Read again when a new rate was saved.
  Widget _history() => BlocProvider(
        key: ValueKey(_fee.latestRate),
        create: (_) => FeeHistoryCubit(widget.repository, _fee)..load(),
        child: _FeeHistory(fee: _fee, today: widget.today),
      );
}

class _FeeHistory extends StatelessWidget {
  const _FeeHistory({required this.fee, required this.today});

  final AdminFeeType fee;
  final String today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<FeeHistoryCubit, FeeHistoryState>(
      builder: (context, state) {
        final rates = state.rates;
        if (state.error != null) {
          return InlineError(
            message: l10n.adminFeeSettingsErrorsLoadHistoryFailed,
            onRetry: context.read<FeeHistoryCubit>().load,
          );
        }
        if (rates == null) return const LinearProgressIndicator();
        if (rates.isEmpty) return Text(l10n.commonNoData);
        final running = feeRateInForce(rates, today);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final rate in rates) _rate(context, l10n, rate, isRunning: identical(rate, running))],
        );
      },
    );
  }

  Widget _rate(BuildContext context, AppLocalizations l10n, FeeRate rate, {required bool isRunning}) {
    final lang = govLang(context);
    final (kind, label) = rate.startsAfter(today)
        ? (StatusKind.pending, l10n.adminNoticesStatusScheduled)
        : isRunning
            ? (StatusKind.approved, l10n.adminFeeSettingsActive)
            : (StatusKind.neutral, l10n.adminFeeSettingsInactive);
    return Padding(
      key: Key('feeRate_${rate.startDate}'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          FitBadge(child: StatusBadge(kind: kind, label: label)),
          Text('${govDate(context, rate.startDate)} – ${govDate(context, rate.endDate)}'),
          for (final MapEntry(key: part, value: value) in rate.parts.entries)
            Text('${feeRatePartLabel(l10n, part)}: ${_figure(part, value, lang)}'),
        ],
      ),
    );
  }

  /// The threshold is land, not money.
  String _figure(FeeRatePart part, num value, String lang) {
    if (part == FeeRatePart.baseThreshold) return bnNumber(value, locale: lang);
    if (fee.unit == FeeUnit.percent) return '${bnNumber(value, locale: lang)}%';
    return taka(value, locale: lang);
  }
}
