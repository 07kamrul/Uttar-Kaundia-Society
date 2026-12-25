import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/application_review.dart';

String correctionFieldLabel(AppLocalizations l10n, CorrectionField field) => switch (field) {
      CorrectionField.personalInfo => l10n.applicationFieldsPersonalInfo,
      CorrectionField.photo => l10n.applicationFieldsPhoto,
      CorrectionField.nid => l10n.applicationFieldsNid,
      CorrectionField.contact => l10n.applicationFieldsContact,
      CorrectionField.address => l10n.applicationFieldsAddress,
      CorrectionField.properties => l10n.applicationFieldsProperties,
      CorrectionField.documents => l10n.applicationFieldsDocuments,
      CorrectionField.nominees => l10n.applicationFieldsNominees,
      CorrectionField.urgentContact => l10n.applicationFieldsUrgentContact,
      CorrectionField.payment => l10n.applicationFieldsPayment,
      CorrectionField.signature => l10n.applicationFieldsSignature,
    };

/// Rejection reason and sections to fix, above the wizard while correcting.
class CorrectionBanner extends StatelessWidget {
  const CorrectionBanner({super.key, required this.correction});

  final CorrectionContext correction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final error = theme.colorScheme.error;
    final reason = correction.reason;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: error),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.applicationEditBannerTitle(bnNumber(correction.round, locale: l10n.localeName)),
            style: theme.textTheme.titleMedium?.copyWith(color: error),
          ),
          if (reason != null && reason.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('${l10n.applicationStatusReasonLabel}: $reason'),
          ],
          if (correction.fields.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(l10n.applicationEditFixThese, style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final field in correction.fields)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: error),
                    ),
                    child: Text(correctionFieldLabel(l10n, field), style: theme.textTheme.labelMedium),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Text(l10n.applicationEditStepHint, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
