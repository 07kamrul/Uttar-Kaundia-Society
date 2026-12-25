import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/boundary_review_entities.dart';
import 'boundary_review_texts.dart';

Future<void> showBoundaryVersions(
  BuildContext context, {
  required Future<List<AdminBoundaryVersion>> Function() load,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _VersionsSheet(load: load),
    );

class _VersionsSheet extends StatefulWidget {
  const _VersionsSheet({required this.load});

  final Future<List<AdminBoundaryVersion>> Function() load;

  @override
  State<_VersionsSheet> createState() => _VersionsSheetState();
}

class _VersionsSheetState extends State<_VersionsSheet> {
  late Future<List<AdminBoundaryVersion>> _versions = widget.load();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(l.plotBoundariesVersions),
            FutureBuilder(
              future: _versions,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) return const SkeletonLoader(lines: 3);
                if (snapshot.hasError) {
                  return InlineError(
                    message: reviewErrorText(l, snapshot.error!),
                    onRetry: () => setState(() => _versions = widget.load()),
                  );
                }
                final versions = snapshot.data ?? const [];
                if (versions.isEmpty) return EmptyState(message: l.plotBoundariesVersionsEmpty);
                return Column(children: [for (final v in versions) _VersionTile(version: v)]);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _VersionTile extends StatelessWidget {
  const _VersionTile({required this.version});

  final AdminBoundaryVersion version;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final v = version;
    String n(Object value) => bnNumber(value, locale: l.localeName);
    final actor = v.actorId == null ? '—' : n(v.actorId!);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(child: Text(n(v.version))),
      title: Text([changeTypeText(l, v.changeType), versionStatusText(l, v.status)].whereType<String>().join(' · ')),
      subtitle: Text([
        v.isByAdmin ? l.plotBoundariesByAdmin(actor) : l.plotBoundariesByMember(actor),
        if (v.createdAt case final at?) bnDateTime(at, locale: l.localeName),
        if (v.note case final note?) note,
      ].join('\n')),
    );
  }
}
