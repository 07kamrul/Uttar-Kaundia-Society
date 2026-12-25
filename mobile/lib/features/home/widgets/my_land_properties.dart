import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/responsive.dart';
import '../../../core/network/api_error_messages.dart';
import '../../../core/validation/bd_input.dart' show toAsciiDigits;
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/pages/governance_widgets.dart' show govNumber;
import '../../governance/presentation/list_form_cubit.dart';
import '../../member/domain/member_entities.dart';
import '../../member/presentation/property_type_label.dart';
import '../../member/presentation/widgets/member_ui.dart';
import '../domain/my_land.dart';
import '../my_land_cubit.dart';

String _editRoute(String propertyId) => '/property-requests/$propertyId/edit';

/// Property cards and the "কাগজপত্র" checklist of the "আমার জমি" hub
/// (Angular MyLandPropertiesComponent).
class MyLandProperties extends StatelessWidget {
  const MyLandProperties({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocBuilder<MyLandCubit, ListFormState<MyLandData>>(
      builder: (context, state) {
        final data = state.data;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(loc.hubMyLandPropertiesTitle),
            if (data != null)
              ..._content(loc, data)
            else if (state.loadError != null)
              InlineError(
                message: apiErrorMessage(loc, state.loadError!),
                onRetry: context.read<MyLandCubit>().load,
              )
            else
              const SkeletonLoader(lines: 4),
          ],
        );
      },
    );
  }

  List<Widget> _content(AppLocalizations loc, MyLandData data) {
    final properties = data.properties;
    if (properties.isEmpty) {
      return [
        EmptyState(
          message: loc.hubMyLandEmpty,
          icon: Icons.map_outlined,
          action: Text(loc.hubMyLandEmptyHint, textAlign: TextAlign.center),
        ),
      ];
    }
    return [
      Gutter(
        child: ResponsiveGrid(
          minItemWidth: 300,
          maxColumns: 2,
          children: [
            for (var i = 0; i < properties.length; i++)
              _PropertyCard(
                property: properties[i],
                number: i + 1,
                status: propertyStatus(properties[i], data.requests),
              ),
          ],
        ),
      ),
      if (properties.any((p) => p.applicableDocs.isNotEmpty)) _DocsCard(properties: properties),
    ];
  }
}

class _PropertyCard extends StatelessWidget {
  const _PropertyCard({required this.property, required this.number, required this.status});

  final MemberProperty property;

  /// 1-based position, used when the property has no type.
  final int number;
  final PropertyCardStatus status;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final other = property.propertyTypeOther ?? '';
    final type = [
      for (final t in property.propertyType) propertyTypeLabel(loc, t),
      if (other.isNotEmpty) other,
    ].join(' / ');
    final coOwners = property.jointOwnerCount ?? property.coOwners.length;
    final (kind, label) = switch (status) {
      PropertyCardStatus.approved => (StatusKind.approved, loc.memberProfileStatusApproved),
      PropertyCardStatus.pending => (StatusKind.pending, loc.hubMyLandStatusPending),
      PropertyCardStatus.needsDag => (StatusKind.rejected, loc.hubMyLandStatusNeedsDag),
    };
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  type.isEmpty ? loc.hubMyLandPropertyLabel(govNumber(context, number)) : type,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(kind: kind, label: label),
            ],
          ),
          const SizedBox(height: 8),
          _Fact(label: loc.hubMyLandKhatian, value: property.khatianNo),
          _Fact(label: loc.memberProfileDagNoCsLabel, value: property.dagNoCs),
          _Fact(label: loc.memberProfileDagNoRsLabel, value: property.dagNoRs),
          _Fact(label: loc.memberProfileLandQuantityLabel, value: property.landQuantity),
          _Fact(label: loc.memberProfileMyShareQuantityLabel, value: property.myShareQuantity),
          _Fact(label: loc.hubMyLandCoOwners, value: loc.hubMyLandCoOwnersCount(govNumber(context, coOwners))),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              key: Key('propertyEdit_${property.id}'),
              onPressed: () => context.push(_editRoute(property.id)),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(loc.hubMyLandRequestEdit),
            ),
          ),
        ],
      ),
    );
  }
}

/// One label/value line; an empty value shows a dash.
class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = value ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              text.isEmpty ? '—' : govNumber(context, toAsciiDigits(text)),
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocsCard extends StatelessWidget {
  const _DocsCard({required this.properties});

  final List<MemberProperty> properties;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return AppCard(
      title: loc.hubMyLandDocsTitle,
      child: Column(
        children: [
          for (var i = 0; i < properties.length; i++)
            for (final doc in properties[i].applicableDocs)
              _DocRow(
                doc: doc,
                propertyId: properties[i].id,
                propertyLabel:
                    properties.length > 1 ? loc.hubMyLandDocProperty(govNumber(context, i + 1)) : null,
              ),
        ],
      ),
    );
  }
}

class _DocRow extends StatelessWidget {
  const _DocRow({required this.doc, required this.propertyId, this.propertyLabel});

  final MemberPropertyDoc doc;
  final String propertyId;

  /// Which property the paper belongs to; only with several properties.
  final String? propertyLabel;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isUploaded = (doc.filePath ?? '').isNotEmpty;
    final property = propertyLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doc.docType),
                    if (property != null) Text(property, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(
                kind: isUploaded ? StatusKind.approved : StatusKind.pending,
                label: isUploaded ? loc.hubMyLandDocUploaded : loc.hubMyLandDocMissing,
              ),
            ],
          ),
          if (!isUploaded)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                key: Key('docUpload_${doc.id}'),
                onPressed: () => context.push(_editRoute(propertyId)),
                icon: const Icon(Icons.add, size: 18),
                label: Text(loc.hubMyLandUpload),
              ),
            ),
        ],
      ),
    );
  }
}
