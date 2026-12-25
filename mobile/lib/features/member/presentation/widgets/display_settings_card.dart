import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/accessibility/display_prefs.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/feature_flags/feature_flag.dart';
import '../../../../core/feature_flags/feature_flag_builder.dart';
import '../../../../core/storage/app_preferences.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../settings/settings_bloc.dart';

/// Profile > "প্রদর্শন": theme and language, with ui_a11y_v2 also the text size
/// and with data_saver "ডেটা সাশ্রয়". Each shows the choice that is on.
class DisplaySettingsCard extends StatelessWidget {
  const DisplaySettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsBloc>();
    final prefs = sl.isRegistered<DisplayPrefs>() ? sl<DisplayPrefs>() : null;
    return AppCard(
      title: l10n.profileDisplay,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ChoiceRow<String>(
            label: l10n.profileDisplayTheme,
            value: settings.state.themeMode,
            choices: {'light': l10n.themeLight, 'dark': l10n.themeDark, 'system': l10n.themeSystem},
            onChanged: (mode) => settings.add(SettingsThemeChanged(mode)),
          ),
          if (prefs != null) _TextSizeRow(prefs: prefs),
          _ChoiceRow<String>(
            label: l10n.navLanguage,
            value: settings.state.languageCode,
            choices: {'bn': l10n.langBn, 'en': l10n.langEn},
            onChanged: (code) => settings.add(SettingsLanguageChanged(code)),
          ),
          if (prefs != null) _DataSaverRow(prefs: prefs),
        ],
      ),
    );
  }
}

class _TextSizeRow extends StatelessWidget {
  const _TextSizeRow({required this.prefs});

  final DisplayPrefs prefs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FeatureFlagBuilder(
      flag: FeatureFlag.uiA11yV2,
      builder: (_, on) => !on
          ? const SizedBox.shrink()
          : ListenableBuilder(
              listenable: prefs,
              builder: (_, __) => _ChoiceRow<double>(
                label: l10n.profileDisplayTextSizeLabel,
                value: prefs.textScale,
                choices: {
                  AppPreferences.textScaleSmall: l10n.profileDisplayTextSizeSm,
                  AppPreferences.textScaleNormal: l10n.profileDisplayTextSizeMd,
                  AppPreferences.textScaleLarge: l10n.profileDisplayTextSizeLg,
                },
                onChanged: prefs.setTextScale,
              ),
            ),
    );
  }
}

class _DataSaverRow extends StatelessWidget {
  const _DataSaverRow({required this.prefs});

  final DisplayPrefs prefs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FeatureFlagBuilder(
      flag: FeatureFlag.dataSaver,
      builder: (_, on) => !on
          ? const SizedBox.shrink()
          : ListenableBuilder(
              listenable: prefs,
              builder: (_, __) => _SwitchRow(
                switchKey: const Key('dataSaverSwitch'),
                icon: Icons.data_saver_on,
                title: l10n.settingsDataSaver,
                subtitle: l10n.settingsDataSaverHint,
                value: prefs.dataSaver,
                onChanged: prefs.setDataSaver,
              ),
            ),
    );
  }
}

class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({required this.label, required this.value, required this.choices, required this.onChanged});

  final String label;
  final T value;
  final Map<T, String> choices;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            Semantics(
              container: true,
              explicitChildNodes: true,
              label: label,
              child: SegmentedButton<T>(
                showSelectedIcon: false,
                segments: [
                  for (final MapEntry(key: choice, value: text) in choices.entries)
                    ButtonSegment(value: choice, label: Text(text)),
                ],
                selected: {value},
                onSelectionChanged: (picked) => onChanged(picked.first),
              ),
            ),
          ],
        ),
      );
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.switchKey,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final Key switchKey;
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final Future<void> Function(bool) onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          minTileHeight: 56,
          leading: Icon(icon),
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle!),
          trailing: Switch(key: switchKey, value: value, onChanged: onChanged),
          onTap: () => onChanged(!value),
        ),
      );
}
