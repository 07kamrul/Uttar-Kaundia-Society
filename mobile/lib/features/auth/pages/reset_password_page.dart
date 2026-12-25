import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/feature_flags/feature_flag.dart';
import '../../../core/feature_flags/feature_flag_builder.dart' show flagEnabled;
import '../../../core/network/api_error_messages.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../bloc/auth_bloc.dart';
import 'auth_scaffold.dart';

/// Port of Angular `reset-password.component.*`: token comes from the `token`
/// query parameter (same contract as the emailed reset link), missing token ->
/// error box, mismatched confirm -> field error, 422 -> weak password,
/// 400 -> invalid/expired token.
class ResetPasswordPage extends StatefulWidget {
  final String? id;
  final String? propertyId;
  final String? returnUrl;
  const ResetPasswordPage({
    super.key,
    this.id,
    this.propertyId,
    this.returnUrl,
    this.passwordPolicyV2,
  });

  /// password_policy_v2 (length-only client check and hint); the flag when null.
  final bool? passwordPolicyV2;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  static const _minLength = 8;

  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _confirmFocus = FocusNode();
  bool _submitAttempted = false;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _resetDone = false;
  String? _error;

  late final bool _v2 = widget.passwordPolicyV2 ?? flagEnabled(FeatureFlag.passwordPolicyV2);

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  String get _token =>
      GoRouterState.of(context).uri.queryParameters['token'] ?? '';

  bool get _tokenMissing => _token.trim().isEmpty;

  bool get _mismatch =>
      _newPasswordController.text != _confirmPasswordController.text;

  /// v2 only: the blocklist stays on the server, the client checks length.
  bool get _tooShort => _v2 && _newPasswordController.text.length < _minLength;

  String? _newPasswordError(AppLocalizations loc) {
    if (!_submitAttempted) return null;
    if (_newPasswordController.text.isEmpty) return loc.authResetPasswordPasswordHint;
    if (_tooShort) return loc.apiErrorPasswordTooShort;
    return null;
  }

  String? _confirmError(AppLocalizations loc) {
    if (!_submitAttempted) return null;
    if (_confirmPasswordController.text.isEmpty) {
      return loc.authResetPasswordPasswordRequiredError;
    }
    if (_mismatch) return loc.authResetPasswordMismatchError;
    return null;
  }

  /// Every rule with whether it is met. The digit rule went away with v2.
  List<(String, bool)> _rules(AppLocalizations loc) => [
        (loc.authPasswordRulesMinLength, _newPasswordController.text.length >= _minLength),
        if (!_v2) (loc.authPasswordRulesHasDigit, _newPasswordController.text.contains(RegExp(r'\d'))),
        (loc.authPasswordRulesMatches, _confirmPasswordController.text.isNotEmpty && !_mismatch),
      ];

  void _submit() {
    setState(() {
      _submitAttempted = true;
      _error = null;
    });
    if (_newPasswordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty ||
        _tooShort ||
        _mismatch) {
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(AuthResetPasswordRequested(
          token: _token,
          newPassword: _newPasswordController.text,
        ));
  }

  String _mapFailure(AppLocalizations loc, ApiException error) {
    final byCode = apiErrorCodeMessage(loc, error.errorCode);
    if (byCode != null && error.statusCode == 422) return byCode;
    if (error.statusCode == 422) return loc.authResetPasswordWeakPasswordError;
    if (error.statusCode == 400) return loc.authResetPasswordInvalidTokenError;
    return loc.authResetPasswordErrorsResetFailed;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final showForm = !_tokenMissing && !_resetDone;
    return AuthScaffold(
      title: loc.authResetPasswordTitle,
      subtitle: showForm ? loc.authResetPasswordSubtitle : null,
      footer: [
        if (_resetDone) ...[
          AppButton(
            label: loc.navLogin,
            icon: Icons.login,
            onPressed: () => context.go('/login'),
            expanded: true,
          ),
          const SizedBox(height: 4),
        ] else
          AuthFooterLink(
            label: loc.authForgotPasswordBackToLogin,
            onPressed: () => context.go('/login'),
          ),
      ],
      child: _buildBody(loc),
    );
  }

  Widget _buildBody(AppLocalizations loc) {
    if (_tokenMissing) {
      return AuthNotice(message: loc.authResetPasswordMissingTokenError);
    }
    if (_resetDone) {
      return AuthNotice(message: loc.authResetPasswordSuccessMessage, isError: false);
    }
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthActionSucceeded) {
          setState(() => _resetDone = true);
        } else if (state is AuthFailure) {
          setState(() => _error = _mapFailure(loc, state.error));
        }
      },
      builder: (context, state) => _buildForm(loc, state is AuthLoading),
    );
  }

  Widget _buildForm(AppLocalizations loc, bool loading) {
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            AuthNotice(message: _error!),
            const SizedBox(height: 16),
          ],
          _PasswordField(
            controller: _newPasswordController,
            label: loc.authResetPasswordNewPasswordLabel,
            helper: _v2 ? loc.apiErrorPasswordTooShort : loc.authResetPasswordPasswordHint,
            error: _newPasswordError(loc),
            obscure: _obscureNew,
            enabled: !loading,
            textInputAction: TextInputAction.next,
            onToggle: () => setState(() => _obscureNew = !_obscureNew),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _confirmFocus.requestFocus(),
          ),
          const SizedBox(height: 16),
          _PasswordField(
            controller: _confirmPasswordController,
            focusNode: _confirmFocus,
            label: loc.authResetPasswordConfirmPasswordLabel,
            error: _confirmError(loc),
            obscure: _obscureConfirm,
            enabled: !loading,
            textInputAction: TextInputAction.done,
            onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          _PasswordRules(rules: _rules(loc)),
          const SizedBox(height: 20),
          AppButton(
            label: loading
                ? loc.authResetPasswordResettingButton
                : loc.authResetPasswordSubmitButton,
            icon: Icons.lock_reset,
            loading: loading,
            onPressed: _submit,
            expanded: true,
          ),
        ],
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.controller,
    required this.label,
    required this.obscure,
    required this.enabled,
    required this.textInputAction,
    required this.onToggle,
    required this.onChanged,
    required this.onSubmitted,
    this.focusNode,
    this.helper,
    this.error,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String label;
  final String? helper;
  final String? error;
  final bool obscure;
  final bool enabled;
  final TextInputAction textInputAction;
  final VoidCallback onToggle;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return TextField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscure,
      autofillHints: const [AutofillHints.newPassword],
      keyboardType: TextInputType.visiblePassword,
      textInputAction: textInputAction,
      enabled: enabled,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label,
        helperText: error == null ? helper : null,
        helperMaxLines: 2,
        errorText: error,
        errorMaxLines: 2,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: obscure ? loc.authLoginShowPassword : loc.authLoginHidePassword,
          icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
          onPressed: onToggle,
        ),
      ),
    );
  }
}

/// The rules, ticked off while the person types.
class _PasswordRules extends StatelessWidget {
  const _PasswordRules({required this.rules});

  final List<(String, bool)> rules;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(loc.authPasswordRulesTitle, style: theme.textTheme.titleSmall),
        for (final (text, isMet) in rules)
          Semantics(
            container: true,
            label: '$text: ${isMet ? loc.authPasswordRulesMet : loc.authPasswordRulesUnmet}',
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(children: [
                Icon(
                  isMet ? Icons.check_circle : Icons.radio_button_unchecked,
                  size: 18,
                  color: isMet ? scheme.primary : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
              ]),
            ),
          ),
      ],
    );
  }
}
