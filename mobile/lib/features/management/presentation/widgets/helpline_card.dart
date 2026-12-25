import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/helpline/helpline_repository.dart';
import '../../../../core/network/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/presentation/list_form_cubit.dart';
import '../bloc/helpline_form_cubit.dart';

/// The helpline shown on the members' help button (manage_system_config).
class HelplineCard extends StatelessWidget {
  const HelplineCard({super.key, this.repository});

  /// Test seam; the shared repository by default.
  final HelplineRepository? repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => HelplineFormCubit(repository: repository ?? sl<HelplineRepository>())..load(),
        child: const _Form(),
      );
}

class _Form extends StatefulWidget {
  const _Form();

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  static const _hoursMaxLength = 200;

  final _phone = TextEditingController();
  final _whatsapp = TextEditingController();
  final _hours = TextEditingController();
  bool _saved = false;

  @override
  void dispose() {
    _phone.dispose();
    _whatsapp.dispose();
    _hours.dispose();
    super.dispose();
  }

  void _show(Helpline h) {
    _phone.text = h.phone ?? '';
    _whatsapp.text = h.whatsapp ?? '';
    _hours.text = h.hoursText ?? '';
  }

  Future<void> _save() async {
    setState(() => _saved = false);
    final stored = await context
        .read<HelplineFormCubit>()
        .save(phone: _phone.text, whatsapp: _whatsapp.text, hoursText: _hours.text);
    if (!mounted || stored == null) return;
    _show(stored);
    setState(() => _saved = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppCard(
      title: l.adminHelplineTitle,
      child: BlocConsumer<HelplineFormCubit, ListFormState<Helpline>>(
        listenWhen: (before, after) => before.data != after.data && after.data != null,
        listener: (_, state) => _show(state.data!),
        builder: (context, state) {
          if (state.loadError != null) {
            return InlineError(message: l.adminHelplineLoadError, onRetry: context.read<HelplineFormCubit>().load);
          }
          if (state.data == null) return const SkeletonLoader(lines: 2);
          return _fields(l, state);
        },
      ),
    );
  }

  Widget _fields(AppLocalizations l, ListFormState<Helpline> state) {
    final theme = Theme.of(context);
    final error = state.actionError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.adminHelplineHint, style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        TextField(
          key: const Key('helplinePhone'),
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(labelText: l.adminHelplinePhone),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('helplineWhatsapp'),
          controller: _whatsapp,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(labelText: l.adminHelplineWhatsapp),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('helplineHours'),
          controller: _hours,
          maxLength: _hoursMaxLength,
          decoration: InputDecoration(labelText: l.adminHelplineHours, counterText: ''),
        ),
        const SizedBox(height: 12),
        if (error != null)
          Padding(
            key: const Key('helplineError'),
            padding: const EdgeInsets.only(bottom: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(apiErrorMessage(l, error), style: TextStyle(color: theme.colorScheme.error)),
            ),
          ),
        if (_saved)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Semantics(liveRegion: true, child: Text(l.adminHelplineSaved)),
          ),
        AppButton(
          key: const Key('helplineSave'),
          label: l.adminHelplineSave,
          expanded: true,
          loading: state.busy,
          onPressed: _save,
        ),
      ],
    );
  }
}
