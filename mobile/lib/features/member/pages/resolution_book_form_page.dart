import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injector.dart';
import '../../../core/enums/enums.dart';
import '../../../core/layout/responsive.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_error_messages.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../management/data/admin_repository.dart';
import '../data/resolution_book_repository.dart';
import '../domain/resolution_book_entities.dart';
import '../presentation/bloc/resolution_book_form_bloc.dart';
import '../presentation/widgets/meeting_form_cards.dart';
import '../presentation/widgets/meeting_recordings_card.dart' show MeetingFilePicker, pickMeetingFile;
import '../presentation/widgets/meeting_resolutions_editor.dart';
import '../presentation/widgets/member_ui.dart';

/// Port of Angular MeetingFormComponent (reachable only with
/// manage_resolution_book, enforced by the router guards): meeting core
/// fields + resolution rows, create and edit.
class ResolutionBookFormPage extends StatelessWidget {
  final String? id;
  final String? propertyId;
  final String? returnUrl;

  const ResolutionBookFormPage({
    super.key,
    this.id,
    this.propertyId,
    this.returnUrl,
    this.repository,
    this.loadMembers,
    this.preferences,
    this.pickFile = pickMeetingFile,
    this.onSaved,
  });

  /// Test seams: the live client, member list, phone storage, file chooser
  /// and the way to the saved meeting by default.
  final ResolutionBookRepository? repository;
  final Future<List<MemberRef>> Function()? loadMembers;
  final AppPreferences? preferences;
  final MeetingFilePicker pickFile;
  final ValueChanged<String>? onSaved;

  static Future<List<MemberRef>> _approvedMembers() async => [
        for (final m in await AdminRepository(apiClient: sl<ApiClient>()).listMembers())
          if (m.status == SubmissionStatus.approved) MemberRef(id: m.id, fullName: m.fullName, memberId: m.memberId),
      ];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ResolutionBookFormBloc(
        repository: repository ?? ResolutionBookRepository(apiClient: sl<ApiClient>()),
        loadMembers: loadMembers ?? _approvedMembers,
        drafts: MeetingDraftStore(preferences ?? sl<AppPreferences>()),
      )..add(ResolutionBookFormInitialized(editId: id)),
      child: _FormView(
        pickFile: pickFile,
        onSaved: onSaved ?? (id) => context.go('/resolution-book/meeting/$id'),
      ),
    );
  }
}

class _FormView extends StatelessWidget {
  const _FormView({required this.pickFile, required this.onSaved});

  final MeetingFilePicker pickFile;
  final ValueChanged<String> onSaved;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      body: BlocConsumer<ResolutionBookFormBloc, ResolutionBookFormState>(
        listenWhen: (before, after) => before.status != after.status,
        listener: (context, state) {
          if (state.status != ResolutionBookFormStatus.success) return;
          showAppToast(context, loc.rbFormSaved);
          onSaved(state.editId ?? state.createdMeetingId!);
        },
        builder: (context, state) {
          final bloc = context.read<ResolutionBookFormBloc>();
          return switch (state.status) {
            ResolutionBookFormStatus.idle ||
            ResolutionBookFormStatus.loading =>
              const SkeletonLoader(lines: 6),
            ResolutionBookFormStatus.failure => InlineError(
                message: loc.rbLoadError,
                onRetry: () => bloc.add(ResolutionBookFormInitialized(editId: state.editId)),
              ),
            _ => _form(context, state, loc, bloc),
          };
        },
      ),
    );
  }

  Widget _form(
    BuildContext context,
    ResolutionBookFormState state,
    AppLocalizations loc,
    ResolutionBookFormBloc bloc,
  ) {
    final submitting = state.status == ResolutionBookFormStatus.submitting;
    // Saved on the server: only its files can still be sent from here.
    final savedId = state.createdMeetingId;
    final isSaved = savedId != null;
    return PageBody(
      maxWidth: Breakpoints.formMaxWidth,
      children: [
        PageHeader(
          title: state.isEdit ? loc.rbFormEditTitle : loc.rbFormTitle,
          subtitle: loc.rbFormSubtitle,
          icon: state.isEdit ? Icons.edit_note : Icons.post_add,
        ),
        if (isSaved) ...[
          NoticeBanner(message: loc.rbFormSavedFilesLeft),
          MeetingFilesCard(state: state, bloc: bloc, pickFile: pickFile),
        ] else
          ..._fields(state, loc, bloc),
        if (_message(loc, state) case final message?) NoticeBanner(tone: NoticeTone.error, message: message),
        Gutter(
          vertical: 12,
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: isSaved ? loc.rbFormOpenMeeting : loc.commonCancel,
                  variant: AppButtonVariant.secondary,
                  onPressed: submitting
                      ? null
                      : () => savedId != null
                          ? onSaved(savedId)
                          : (context.canPop() ? context.pop() : context.go('/resolution-book')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: AppButton(
                  key: const Key('meetingSubmit'),
                  label: submitting ? loc.commonLoading : (state.isEdit ? loc.rbFormSave : loc.rbFormSubmit),
                  icon: Icons.save_outlined,
                  loading: submitting,
                  onPressed: () => bloc.add(const ResolutionBookFormSubmitted()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _fields(ResolutionBookFormState state, AppLocalizations loc, ResolutionBookFormBloc bloc) => [
        if (state.isDraftRestored)
          NoticeBanner(
            message: loc.registrationDraftDraftRestoredToast,
            action: TextButton(
              onPressed: () => bloc.add(const ResolutionBookFormDraftDiscarded()),
              child: Text(loc.registrationDraftDiscardDraft),
            ),
          ),
        MeetingInfoCard(state: state, bloc: bloc),
        MeetingSittingFields(state: state, bloc: bloc),
        MeetingAgendaCard(state: state, bloc: bloc),
        if (!state.isEdit) ...[
          MeetingAttendanceEditor(state: state, bloc: bloc),
          MeetingResolutionsEditor(state: state, bloc: bloc),
          MeetingFilesCard(state: state, bloc: bloc, pickFile: pickFile),
          Gutter(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(loc.rbFormNotify),
              value: state.notify,
              onChanged: (v) => bloc.add(ResolutionBookFormChanged(notify: v)),
            ),
          ),
        ],
      ];

  static String? _message(AppLocalizations loc, ResolutionBookFormState state) {
    final error = state.submitError;
    return switch (error) {
      null => state.submitAttempted && !state.formValid ? loc.rbFormIncomplete : null,
      MeetingFormProblem.duplicateNo => loc.rbFormDuplicateNo,
      MeetingFormProblem.noticeLocked => loc.rbFormNoticeLocked,
      MeetingFormProblem.upload => loc.rbRecordingsUploadError,
      // Explained next to its checkbox.
      MeetingFormProblem.quorum => null,
      _ => apiErrorMessage(loc, error),
    };
  }
}
