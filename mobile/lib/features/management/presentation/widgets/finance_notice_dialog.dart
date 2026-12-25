import 'package:flutter/material.dart';

import '../../../../core/network/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/finance_entities.dart';
import '../bloc/bloc_actions.dart';
import '../bloc/finance_bloc.dart';
import 'management_widgets.dart';

/// Every member sees the notice, so the period is chosen and confirmed first.
Future<void> showFinanceNoticeDialog(BuildContext context, FinanceBloc bloc) => showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _FinanceNoticeDialog(bloc: bloc),
    );

class _FinanceNoticeDialog extends StatefulWidget {
  const _FinanceNoticeDialog({required this.bloc});

  final FinanceBloc bloc;

  @override
  State<_FinanceNoticeDialog> createState() => _FinanceNoticeDialogState();
}

class _FinanceNoticeDialogState extends State<_FinanceNoticeDialog> {
  FinancePeriod _period = FinancePeriod.month;
  bool _isBusy = false;
  Object? _error;

  Future<void> _send() async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });
    final isDone = await dispatchForBool(
        widget.bloc, (done) => FinanceReportNoticePublished(period: _period, completer: done));
    if (!mounted) return;
    if (isDone) return Navigator.of(context).pop();
    setState(() {
      _isBusy = false;
      _error = widget.bloc.state.actionError;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.adminFinanceManagementNoticePublish),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(l10n.adminFinanceManagementNoticePeriod),
          Wrap(
            spacing: 8,
            children: [
              for (final (period, label) in [
                (FinancePeriod.month, l10n.adminFinanceManagementNoticeMonth),
                (FinancePeriod.year, l10n.adminFinanceManagementNoticeYear),
                (FinancePeriod.all, l10n.adminFinanceManagementNoticeAll),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _period == period,
                  onSelected: _isBusy ? null : (_) => setState(() => _period = period),
                ),
            ],
          ),
          if (_error case final error?)
            ManagementCallout(message: apiErrorMessage(l10n, error), icon: Icons.error_outline, error: true),
        ],
      ),
      actions: [
        TextButton(onPressed: _isBusy ? null : () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        AppButton(
          key: const Key('financeNoticeSend'),
          label: l10n.adminFinanceManagementNoticePublish,
          loading: _isBusy,
          onPressed: _send,
        ),
      ],
    );
  }
}
