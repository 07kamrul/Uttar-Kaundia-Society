import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/pages/governance_labels.dart';
import '../../governance/pages/governance_widgets.dart';
import '../../member/presentation/widgets/member_ui.dart';
import '../data/payment_accounts_repository.dart';
import '../domain/payment_account_admin_entities.dart';
import '../presentation/bloc/payment_accounts_cubit.dart';
import '../presentation/payment_account_texts.dart';
import '../presentation/widgets/management_page_kit.dart';
import '../presentation/widgets/management_widgets.dart';
import 'payment_account_form.dart';

export 'payment_account_form.dart' show QrImagePicker;

/// Bank accounts and mobile-banking numbers members pay into (Angular
/// payment-accounts): add, edit, order, switch on and off.
class PaymentAccountsPage extends StatelessWidget {
  const PaymentAccountsPage({super.key, this.repository, this.pickImage});

  /// Test seams.
  final PaymentAccountsRepository? repository;
  final QrImagePicker? pickImage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) =>
          PaymentAccountsCubit(repository ?? PaymentAccountsRepository(apiClient: sl<ApiClient>()))..load(),
      child: GovPage<PaymentAccountsCubit, PaymentAccountsData>(
        title: l10n.paymentAccountsTitle,
        subtitle: l10n.paymentAccountsSubtitle,
        icon: Icons.account_balance_wallet_outlined,
        builder: (context, data, state) => [
          Gutter(
            vertical: 6,
            child: AppButton(
              key: const Key('newPaymentAccount'),
              label: l10n.paymentAccountsNew,
              icon: Icons.add,
              onPressed: () => showPaymentAccountForm(context, pickImage: pickImage),
            ),
          ),
          _TypeChips(selected: data.type),
          _StatusChips(selected: data.active),
          ReloadingBar(visible: state.loading || state.busy),
          if (state.loadError != null)
            NoticeBanner(tone: NoticeTone.error, message: l10n.paymentAccountsErrorsLoadFailed),
          ..._accounts(context, data, busy: state.busy),
        ],
      ),
    );
  }

  List<Widget> _accounts(BuildContext context, PaymentAccountsData data, {required bool busy}) {
    final l10n = AppLocalizations.of(context);
    if (data.accounts.isEmpty) return [EmptyState(message: l10n.paymentAccountsEmpty)];
    final visible = data.visible;
    if (visible.isEmpty) return [EmptyState(message: l10n.commonNoData)];
    return [
      CardGrid(
        maxColumns: 1,
        children: [
          for (final account in visible)
            _AccountCard(
              key: ValueKey('paymentAccount_${account.id}'),
              account: account,
              data: data,
              busy: busy,
              pickImage: pickImage,
            ),
        ],
      ),
    ];
  }
}

class _TypeChips extends StatelessWidget {
  const _TypeChips({required this.selected});

  final PaymentAccountType? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _ChipRow<PaymentAccountType?>(
      selected: selected,
      options: [
        (null, 'accountType_all', l10n.paymentAccountsTypeTabsAll),
        (PaymentAccountType.bank, 'accountType_bank', l10n.paymentAccountsTypeTabsBank),
        (PaymentAccountType.mfs, 'accountType_mfs', l10n.paymentAccountsTypeTabsMfs),
      ],
      onSelected: context.read<PaymentAccountsCubit>().setType,
    );
  }
}

class _StatusChips extends StatelessWidget {
  const _StatusChips({required this.selected});

  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _ChipRow<bool?>(
      selected: selected,
      options: [
        (null, 'accountStatus_all', l10n.paymentAccountsStatusFiltersAll),
        (true, 'accountStatus_active', l10n.paymentAccountsStatusFiltersActive),
        (false, 'accountStatus_inactive', l10n.paymentAccountsStatusFiltersInactive),
      ],
      onSelected: context.read<PaymentAccountsCubit>().setActive,
    );
  }
}

class _ChipRow<T> extends StatelessWidget {
  const _ChipRow({required this.options, required this.selected, required this.onSelected});

  final List<(T, String, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Gutter(
        vertical: 4,
        child: Wrap(
          spacing: 8,
          children: [
            for (final (value, key, label) in options)
              ChoiceChip(
                key: Key(key),
                label: Text(label),
                selected: value == selected,
                onSelected: (_) => onSelected(value),
              ),
          ],
        ),
      );
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    super.key,
    required this.account,
    required this.data,
    required this.busy,
    required this.pickImage,
  });

  final AdminPaymentAccount account;
  final PaymentAccountsData data;
  final bool busy;
  final QrImagePicker? pickImage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ManagementRecordCard(
      title: account.label,
      subtitle: paymentAccountIdentity(l10n, account),
      leading: Icon(
        account.isBank ? Icons.account_balance_outlined : Icons.phone_android_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
      actions: [
        _moveButton(context, -1, 'accountUp', Icons.arrow_upward, l10n.adminConfigListsActionsMoveUp),
        _moveButton(context, 1, 'accountDown', Icons.arrow_downward, l10n.adminConfigListsActionsMoveDown),
        AppButton(
          key: Key('accountEdit_${account.id}'),
          label: l10n.commonEdit,
          icon: Icons.edit_outlined,
          variant: AppButtonVariant.secondary,
          onPressed: busy ? null : () => showPaymentAccountForm(context, editing: account, pickImage: pickImage),
        ),
        AppButton(
          key: Key('accountToggle_${account.id}'),
          label: account.isActive ? l10n.paymentAccountsActionsDeactivate : l10n.paymentAccountsActionsActivate,
          variant: account.isActive ? AppButtonVariant.danger : AppButtonVariant.secondary,
          onPressed: busy ? null : () => _toggle(context),
        ),
      ],
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: FitBadge(
            child: GovBadge(
              account.isActive ? GovTone.good : GovTone.neutral,
              account.isActive ? l10n.paymentAccountsStatusActive : l10n.paymentAccountsStatusInactive,
            ),
          ),
        ),
      ],
    );
  }

  Widget _moveButton(BuildContext context, int delta, String key, IconData icon, String tooltip) {
    final cubit = context.read<PaymentAccountsCubit>();
    final possible = !busy && data.canMove(account, delta);
    return IconButton(
      key: Key('${key}_${account.id}'),
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: possible ? () => _report(context, cubit, cubit.move(account, delta)) : null,
    );
  }

  Future<void> _toggle(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PaymentAccountsCubit>();
    final confirmed = await confirmDialog(
      context,
      title: account.isActive ? l10n.paymentAccountsConfirmDeactivateTitle : l10n.paymentAccountsConfirmActivateTitle,
      message: _question(l10n),
      confirmLabel: account.isActive ? l10n.paymentAccountsActionsDeactivate : l10n.paymentAccountsActionsActivate,
      destructive: account.isActive,
    );
    if (!confirmed || !context.mounted) return;
    await _report(context, cubit, cubit.toggle(account));
  }

  String _question(AppLocalizations l10n) {
    if (!account.isActive) return l10n.paymentAccountsConfirmActivateMessage(account.label);
    return data.isLastActiveOfType(account)
        ? l10n.paymentAccountsConfirmDeactivateLastWarning(account.label)
        : l10n.paymentAccountsConfirmDeactivateMessage(account.label);
  }

  /// Tells the admin when [action] failed; the list itself is unchanged.
  static Future<void> _report(BuildContext context, PaymentAccountsCubit cubit, Future<bool> action) async {
    final done = await action;
    final error = cubit.state.actionError;
    if (done || error == null || !context.mounted) return;
    showAppToast(context, paymentAccountErrorMessage(AppLocalizations.of(context), error), error: true);
  }
}
