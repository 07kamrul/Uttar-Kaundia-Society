import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/governance_entities.dart';
import 'governance_labels.dart';
import 'governance_widgets.dart';

/// Votes per post with a bar per candidate.
class PostCountsCard extends StatelessWidget {
  const PostCountsCard({
    super.key,
    required this.title,
    required this.results,
    required this.postLabel,
    required this.candidateName,
    this.leadingLabel,
  });

  final String title;
  final List<PostCounts> results;
  final String Function(String postKey) postLabel;
  final String Function(CountCandidate candidate) candidateName;

  /// Badge on whoever has the most votes; none when null.
  final String? leadingLabel;

  @override
  Widget build(BuildContext context) => GovCard(
        title: title,
        icon: Icons.bar_chart_outlined,
        children: [for (final bucket in results) _post(context, bucket)],
      );

  Widget _post(BuildContext context, PostCounts bucket) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(postLabel(bucket.postKey), style: text.titleSmall),
        const SizedBox(height: 6),
        for (final c in bucket.candidates) _candidate(context, bucket, c),
        Text(l.govElectionsVotesTotal(govNumber(context, bucket.votesTotal)), style: text.bodySmall),
      ]),
    );
  }

  Widget _candidate(BuildContext context, PostCounts bucket, CountCandidate c) {
    final body = Theme.of(context).textTheme.bodyLarge;
    final isLeading = c.votes == bucket.topVotes && c.votes > 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(candidateName(c), style: isLeading ? body?.copyWith(fontWeight: FontWeight.bold) : body),
          ),
          Text(AppLocalizations.of(context).govElectionsVotes(govNumber(context, c.votes))),
        ]),
        if (isLeading && leadingLabel != null) GovBadge(GovTone.good, leadingLabel!),
        const SizedBox(height: 4),
        LinearProgressIndicator(value: bucket.topVotes == 0 ? 0 : c.votes / bucket.topVotes, minHeight: 6),
      ]),
    );
  }
}
