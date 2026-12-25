import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/download_utils.dart';
import '../../../../shared/widgets/download_button.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/resolution_book_entities.dart';
import 'meeting_vote_controls.dart' show MeetingActionError;
import 'member_ui.dart';

/// Recordings and attachments of one meeting, each with its own download.
class MeetingRecordingsCard extends StatelessWidget {
  const MeetingRecordingsCard({
    super.key,
    required this.recordings,
    required this.fetch,
    required this.openFile,
    this.onUpload,
    this.uploading = false,
    this.uploadError,
  });

  final List<Recording> recordings;
  final Future<List<int>> Function(int recordingId) fetch;
  final FileOpener openFile;

  /// Null hides the upload button.
  final VoidCallback? onUpload;
  final bool uploading;
  final String? uploadError;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AppCard(
      title: loc.rbRecordingsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (recordings.isEmpty)
            Text(
              loc.rbRecordingsEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          for (final rec in recordings) ...[
            if (rec != recordings.first) const Divider(height: 20),
            _RecordingRow(recording: rec, fetch: fetch, openFile: openFile),
          ],
          if (uploadError != null) MeetingActionError(uploadError!),
          if (onUpload != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: AppButton(
                key: const Key('uploadRecording'),
                label: loc.rbRecordingsUpload,
                icon: Icons.upload_file_outlined,
                variant: AppButtonVariant.secondary,
                loading: uploading,
                onPressed: onUpload,
              ),
            ),
        ],
      ),
    );
  }
}

typedef MeetingFilePicker = Future<MeetingFile?> Function();

/// Any file: the server checks what it really is (video, audio, picture or
/// chat text). Only the path is kept, so a long video never sits in memory.
Future<MeetingFile?> pickMeetingFile() async {
  final picked = (await FilePicker.platform.pickFiles())?.files.singleOrNull;
  final path = picked?.path;
  return picked == null || path == null ? null : MeetingFile(path: path, name: picked.name, size: picked.size);
}

class _RecordingRow extends StatelessWidget {
  const _RecordingRow({
    required this.recording,
    required this.fetch,
    required this.openFile,
  });

  final Recording recording;
  final Future<List<int>> Function(int recordingId) fetch;
  final FileOpener openFile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LeadingIcon(icon: _icon(recording.fileType)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                recording.originalName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(_meta(context), style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 8),
        DownloadButton(
          label: AppLocalizations.of(context).rbRecordingsDownload,
          fetch: () => fetch(int.parse(recording.id)),
          fileName: recording.originalName,
          failedMessage: AppLocalizations.of(context).rbRecordingsDownloadError,
          openFile: openFile,
        ),
      ],
    );
  }

  /// "ভিডিও · ১.৫ MB · রহিম · ৫ মার্চ ২০২৬" — the same order as the web.
  String _meta(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode == 'bn' ? 'bn' : 'en';
    final date = DateTime.tryParse(recording.uploadedAt ?? '')?.toLocal();
    return [
      _typeLabel(loc),
      formatFileSize(recording.fileSize, lang),
      if ((recording.uploadedBy ?? '').isNotEmpty) recording.uploadedBy!,
      if (date != null) bnDate(date, locale: lang),
    ].join(' · ');
  }

  String _typeLabel(AppLocalizations loc) => switch (recording.fileType) {
        RecordingType.video => loc.rbRecordingTypeVideo,
        RecordingType.audio => loc.rbRecordingTypeAudio,
        RecordingType.screenshot => loc.rbRecordingTypeScreenshot,
        RecordingType.chatLog => loc.rbRecordingTypeChatLog,
        RecordingType.unknown => recording.originalName.split('.').last,
      };

  IconData _icon(RecordingType type) => switch (type) {
        RecordingType.video => Icons.videocam_outlined,
        RecordingType.audio => Icons.graphic_eq,
        RecordingType.screenshot => Icons.image_outlined,
        RecordingType.chatLog => Icons.chat_outlined,
        RecordingType.unknown => Icons.insert_drive_file_outlined,
      };
}

/// `১.৫ MB`.
String formatFileSize(int bytes, String lang) {
  const units = ['B', 'KB', 'MB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit += 1;
  }
  final number = unit == 0 ? value.toStringAsFixed(0) : ((value * 10).round() / 10).toString();
  return '${bnNumber(number, locale: lang)} ${units[unit]}';
}
