import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injector.dart';
import '../../../core/layout/responsive.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../core/validation/bd_input.dart' show toAsciiDigits;
import '../../registration/data/config_list_repository.dart';
import '../../registration/domain/registration_form.dart' show defaultDocumentOptions;
import '../data/member_repository.dart';
import '../presentation/bloc/property_request_form_bloc.dart';
import '../presentation/property_type_label.dart';
import '../presentation/widgets/member_ui.dart';

/// Port of Angular PropertyRequestFormComponent: add/edit property change
/// request — property details, kept existing docs + new doc uploads,
/// submitted as multipart (action / property_id / payload JSON / doc_files[]).
class PropertyRequestFormPage extends StatelessWidget {
  final String? id;
  final String? propertyId;
  final String? returnUrl;

  const PropertyRequestFormPage({super.key, this.id, this.propertyId, this.returnUrl, this.repository, this.configLists});

  /// Injected in tests; default to the app ApiClient.
  final MemberRepository? repository;
  final ConfigListRepository? configLists;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PropertyRequestFormBloc(
        repository: repository ?? MemberRepository(apiClient: sl<ApiClient>()),
        configLists: configLists ?? ConfigListRepository(apiClient: sl<ApiClient>()),
      )..add(PropertyRequestFormInitialized(propertyId: propertyId)),
      child: const _FormView(),
    );
  }
}

class _FormView extends StatelessWidget {
  const _FormView();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      body: BlocConsumer<PropertyRequestFormBloc, PropertyRequestFormState>(
        listener: (context, state) {
          if (state.status == PropertyRequestFormStatus.submitted) {
            showAppToast(context, loc.memberPropertyRequestsSuccessSent);
            Future<void>.delayed(const Duration(milliseconds: 1200), () {
              if (context.mounted) context.go('/profile');
            });
          }
          final err = state.submitError;
          if (err != null) {
            showAppToast(
              context,
              switch (err) {
                'submitFailed' => loc.memberPropertyRequestsErrorsSubmitFailed,
                'docFileSizeError' => loc.registrationPropertyDocFileSizeError(10),
                _ => err,
              },
              error: true,
            );
          }
        },
        builder: (context, state) {
          final bloc = context.read<PropertyRequestFormBloc>();
          if (state.status == PropertyRequestFormStatus.loading) {
            return const SkeletonLoader(lines: 6);
          }
          if (state.error) {
            return InlineError(
              message: loc.memberPropertyRequestsErrorsPropertyNotFound,
              onRetry: () => bloc.add(
                  PropertyRequestFormInitialized(propertyId: state.propertyId)),
            );
          }
          return _form(context, state, loc, bloc);
        },
      ),
    );
  }

  Widget _form(
    BuildContext context,
    PropertyRequestFormState state,
    AppLocalizations loc,
    PropertyRequestFormBloc bloc,
  ) {
    final submitting = state.status == PropertyRequestFormStatus.submitting;
    return PageBody(
      maxWidth: Breakpoints.formMaxWidth,
      children: [
        PageHeader(
          title: state.isEdit
              ? loc.memberPropertyRequestsEditTitle
              : loc.memberPropertyRequestsAddTitle,
          subtitle: loc.memberPropertyRequestsFormSubtitle,
          icon: Icons.home_work_outlined,
        ),
        _PropertyCard(state: state, bloc: bloc),
        if (state.isEdit) _ExistingDocsCard(state: state, bloc: bloc),
        _NewDocsCard(state: state, bloc: bloc),
        Gutter(
          vertical: 12,
          child: AppButton(
            label: submitting ? loc.commonLoading : loc.memberPropertyRequestsSubmitButton,
            icon: Icons.send_outlined,
            expanded: true,
            loading: submitting,
            onPressed: () => bloc.add(const PropertyRequestFormSubmitted()),
          ),
        ),
      ],
    );
  }
}

class _PropertyCard extends StatelessWidget {
  const _PropertyCard({required this.state, required this.bloc});

  final PropertyRequestFormState state;
  final PropertyRequestFormBloc bloc;

  void _set(PropertyRequestFormFieldChanged event) => bloc.add(event);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return AppCard(
      title: loc.memberPropertyRequestsPropertySectionTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _typeSection(context, loc),
          const SizedBox(height: 12),
          FieldGrid(children: _fields(loc)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('ownershipField'),
            initialValue: state.ownership.isEmpty ? null : state.ownership,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: loc.memberProfileOwnershipLabel,
              prefixIcon: const Icon(Icons.people_outline),
              errorText: state.ownershipMissing ? loc.registrationPropertyOwnershipRequired : null,
            ),
            items: [
              DropdownMenuItem(value: 'একক', child: Text(loc.registrationPropertyOwnershipOptionsSingle)),
              DropdownMenuItem(value: jointOwnership, child: Text(loc.registrationPropertyOwnershipOptionsJoint)),
            ],
            onChanged: (v) => _set(PropertyRequestFormFieldChanged(ownership: v ?? '')),
          ),
          if (state.isJoint) ...[
            const SizedBox(height: 12),
            SyncedTextField(
              key: const Key('jointOwnerCount'),
              label: loc.registrationPropertyJointOwnerCountLabel,
              value: state.jointOwnerCount?.toString() ?? '',
              icon: Icons.groups_outlined,
              keyboardType: TextInputType.number,
              errorText: state.jointOwnerCountMissing ? loc.registrationPropertyJointOwnerCountRequired : null,
              onChanged: (v) => _set(PropertyRequestFormFieldChanged(
                jointOwnerCount: () => int.tryParse(toAsciiDigits(v).trim()),
              )),
            ),
          ],
        ],
      ),
    );
  }

  Widget _typeSection(BuildContext context, AppLocalizations loc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(loc.registrationPropertyTypeLabel, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in {...state.propertyTypes, ...state.propertyType})
              FilterChip(
                label: Text(propertyTypeLabel(loc, t)),
                selected: state.propertyType.contains(t),
                onSelected: (sel) {
                  final next = [...state.propertyType];
                  sel ? next.add(t) : next.remove(t);
                  _set(PropertyRequestFormFieldChanged(propertyType: next));
                },
              ),
          ],
        ),
        if (state.propertyTypeMissing) _ErrorText(loc.registrationPropertyTypeRequired),
        if (state.propertyType.contains(otherPropertyType)) ...[
          const SizedBox(height: 12),
          SyncedTextField(
            label: loc.registrationPropertyTypeOtherPlaceholder,
            value: state.propertyTypeOther,
            icon: Icons.edit_outlined,
            onChanged: (v) => _set(PropertyRequestFormFieldChanged(propertyTypeOther: v)),
          ),
        ],
      ],
    );
  }

  List<Widget> _fields(AppLocalizations loc) {
    const decimal = TextInputType.numberWithOptions(decimal: true);
    return [
      SyncedTextField(
        label: loc.memberProfileKhatianLabel,
        value: state.khatianNo,
        icon: Icons.description_outlined,
        errorText: state.khatianNoMissing ? loc.registrationPropertyKhatianNoRequired : null,
        onChanged: (v) => _set(PropertyRequestFormFieldChanged(khatianNo: v)),
      ),
      SyncedTextField(
        label: loc.memberProfileHoldingNumberLabel,
        value: state.holdingNumber,
        icon: Icons.home_outlined,
        onChanged: (v) => _set(PropertyRequestFormFieldChanged(holdingNumber: v)),
      ),
      SyncedTextField(
        label: 'CS ${loc.memberProfileDagNoCsLabel}',
        value: state.dagNoCs,
        icon: Icons.tag,
        errorText: state.dagNoCsMissing ? loc.registrationPropertyDagNoCsRequired : null,
        onChanged: (v) => _set(PropertyRequestFormFieldChanged(dagNoCs: v)),
      ),
      SyncedTextField(
        label: 'RS ${loc.memberProfileDagNoRsLabel}',
        value: state.dagNoRs,
        icon: Icons.tag,
        errorText: state.dagNoRsMissing ? loc.registrationPropertyDagNoRsRequired : null,
        onChanged: (v) => _set(PropertyRequestFormFieldChanged(dagNoRs: v)),
      ),
      SyncedTextField(
        label: loc.memberProfileLandQuantityLabel,
        value: state.landQuantity,
        icon: Icons.square_foot,
        keyboardType: decimal,
        errorText: state.landQuantityMissing
            ? loc.registrationPropertyLandQuantityRequired
            : (state.landQuantityInvalid ? loc.registrationPropertyLandQuantityInvalid : null),
        onChanged: (v) => _set(PropertyRequestFormFieldChanged(landQuantity: v)),
      ),
      SyncedTextField(
        label: loc.memberProfileMyShareQuantityLabel,
        value: state.myShareQuantity,
        icon: Icons.pie_chart_outline,
        keyboardType: decimal,
        errorText: state.myShareQuantityMissing
            ? loc.registrationPropertyMyShareQuantityRequired
            : (state.myShareQuantityInvalid
                ? loc.registrationPropertyMyShareQuantityInvalid
                : null),
        onChanged: (v) => _set(PropertyRequestFormFieldChanged(myShareQuantity: v)),
      ),
    ];
  }
}

class _ExistingDocsCard extends StatelessWidget {
  const _ExistingDocsCard({required this.state, required this.bloc});

  final PropertyRequestFormState state;
  final PropertyRequestFormBloc bloc;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final docs = state.existingDocs;
    return AppCard(
      title: loc.memberPropertyRequestsExistingDocsLabel,
      child: docs.isEmpty
          ? Text(loc.memberPropertyRequestsNoExistingDocs)
          : Column(
              children: [
                for (var i = 0; i < docs.length; i++)
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    secondary: LeadingIcon(
                      icon: docs[i].keep ? Icons.description_outlined : Icons.block,
                      color: docs[i].keep ? null : Theme.of(context).colorScheme.error,
                      size: 36,
                    ),
                    title: Text(docs[i].docType),
                    subtitle: Text(docs[i].keep
                        ? loc.memberPropertyRequestsDocKept
                        : loc.memberPropertyRequestsDocDropped),
                    value: docs[i].keep,
                    onChanged: (v) =>
                        bloc.add(PropertyRequestFormExistingDocKeepChanged(i, keep: v ?? true)),
                  ),
              ],
            ),
    );
  }
}

class _NewDocsCard extends StatelessWidget {
  const _NewDocsCard({required this.state, required this.bloc});

  final PropertyRequestFormState state;
  final PropertyRequestFormBloc bloc;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return AppCard(
      title: loc.memberPropertyRequestsNewDocsLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < state.newDocs.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _NewDocRow(index: i, row: state.newDocs[i], bloc: bloc),
          ],
          if (state.docsInvalid) _ErrorText(loc.memberPropertyRequestsDocIncomplete),
          AddItemButton(
            label: loc.memberPropertyRequestsAddDocButton,
            icon: Icons.note_add_outlined,
            onPressed: () => bloc.add(const PropertyRequestFormDocAdded()),
          ),
        ],
      ),
    );
  }
}

class _NewDocRow extends StatelessWidget {
  const _NewDocRow({required this.index, required this.row, required this.bloc});

  final int index;
  final FormDocRow row;
  final PropertyRequestFormBloc bloc;

  Future<void> _pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    final path = result?.files.single.path;
    if (path == null) return;
    bloc.add(PropertyRequestFormDocChanged(
      index,
      row.copyWith(localPath: path, clearError: true),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final fileName = row.localPath?.split(RegExp(r'[\\/]')).last;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outline),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: Key('newDocType_$index'),
                  initialValue: row.docType.isEmpty ? null : row.docType,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: loc.memberProfileDocumentLabel,
                    prefixIcon: const Icon(Icons.description_outlined),
                  ),
                  items: [
                    for (final d in {...defaultDocumentOptions, if (row.docType.isNotEmpty) row.docType})
                      DropdownMenuItem(value: d, child: Text(d)),
                  ],
                  onChanged: (v) =>
                      bloc.add(PropertyRequestFormDocChanged(index, row.copyWith(docType: v ?? ''))),
                ),
              ),
              IconButton(
                tooltip: loc.registrationPropertyRemoveFileButton,
                icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                onPressed: () => bloc.add(PropertyRequestFormDocRemoved(index)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pick,
            icon: Icon(fileName == null ? Icons.attach_file : Icons.check_circle_outline),
            label: Text(
              fileName ?? loc.registrationPropertyAttachFileButton,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (row.error != null) _ErrorText(row.error!),
        ],
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Text(
        message,
        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
      ),
    );
  }
}
