import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../governance/pages/governance_widgets.dart';
import '../../domain/finance_entities.dart';
import '../bloc/finance_bloc.dart';
import '../finance_texts.dart';
import 'management_page_kit.dart';

/// Ties an income to a payment that is already recorded, so the same money is
/// not counted twice.
class FinancePaymentLink extends StatefulWidget {
  const FinancePaymentLink({
    super.key,
    required this.bloc,
    required this.state,
    required this.selected,
    required this.onChanged,
  });

  final FinanceBloc bloc;
  final FinanceState state;
  final UnlinkedPayment? selected;
  final ValueChanged<UnlinkedPayment?> onChanged;

  @override
  State<FinancePaymentLink> createState() => _FinancePaymentLinkState();
}

class _FinancePaymentLinkState extends State<FinancePaymentLink> {
  final _search = TextEditingController();
  bool _isOn = false;
  PaymentSourceType? _source;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _load() => widget.bloc.add(FinanceUnlinkedPaymentsRequested(
        sourceType: _source,
        search: _search.text.trim().isEmpty ? null : _search.text.trim(),
      ));

  void _toggle(bool isOn) {
    setState(() => _isOn = isOn);
    if (isOn) {
      _load();
    } else {
      widget.onChanged(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        SwitchListTile(
          key: const Key('financeLink'),
          contentPadding: EdgeInsets.zero,
          value: _isOn,
          title: Text(l10n.adminFinanceManagementPaymentLinkTitle),
          onChanged: _toggle,
        ),
        if (_isOn) ...[
          LabeledDropdown<PaymentSourceType>(
            label: l10n.adminFinanceManagementPaymentLinkAllSources,
            value: _source,
            options: [
              (null, l10n.adminFinanceManagementPaymentLinkAllSources),
              for (final source in PaymentSourceType.values)
                if (source != PaymentSourceType.unknown) (source, financeSourceLabel(l10n, source)),
            ],
            onChanged: (source) {
              setState(() => _source = source);
              _load();
            },
          ),
          TextField(
            key: const Key('financeLinkSearch'),
            controller: _search,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: l10n.adminFinanceManagementPaymentLinkSearchPlaceholder,
              suffixIcon: IconButton(
                tooltip: l10n.adminFinanceManagementPaymentLinkSearchPlaceholder,
                icon: const Icon(Icons.search),
                onPressed: _load,
              ),
            ),
            onSubmitted: (_) => _load(),
          ),
          ..._payments(l10n),
        ],
      ],
    );
  }

  List<Widget> _payments(AppLocalizations l10n) {
    if (widget.state.unlinkedLoading) return const [LinearProgressIndicator()];
    final payments = widget.state.unlinkedPayments;
    if (payments.isEmpty) return [Text(l10n.adminFinanceManagementPaymentLinkEmpty)];
    return [for (final payment in payments) _payment(l10n, payment)];
  }

  Widget _payment(AppLocalizations l10n, UnlinkedPayment payment) {
    final picked = widget.selected;
    final isPicked = picked?.sourceId == payment.sourceId && picked?.sourceType == payment.sourceType;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isPicked,
      child: ListTile(
        key: Key('financePayment_${payment.sourceType.apiName}_${payment.sourceId}'),
        contentPadding: EdgeInsets.zero,
        selected: isPicked,
        leading: Icon(isPicked ? Icons.radio_button_checked : Icons.radio_button_unchecked),
        title: Text('${payment.memberName ?? '—'} · ${taka(payment.amount, locale: govLang(context))}'),
        subtitle: Text(
          '${financeSourceLabel(l10n, payment.sourceType)} · ${payment.detail} · ${govDate(context, payment.paidOn)}',
        ),
        onTap: () => widget.onChanged(payment),
      ),
    );
  }
}
