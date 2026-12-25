import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/domain/governance_entities.dart';
import '../../governance/pages/governance_widgets.dart' show govDate;

const _activeStatuses = {'nominations_open', 'voting'};

/// The election members can act on right now, if any.
Election? activeElection(List<Election> elections) {
  for (final e in elections) {
    if (_activeStatuses.contains(e.status)) return e;
  }
  return null;
}

/// "নির্বাচন চলছে" banner: which deadline is next depends on the phase.
class ElectionBanner extends StatelessWidget {
  const ElectionBanner({super.key, required this.election});

  final Election election;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final closes = election.status == 'voting'
        ? loc.hubElectionVotingClose(govDate(context, election.votingEnd))
        : loc.hubElectionNominationsClose(govDate(context, election.nominationEnd));
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.how_to_vote_outlined, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(loc.hubElectionActive, style: theme.textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 8),
          Text(election.title, style: theme.textTheme.bodyLarge),
          Text(closes, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => context.go('/elections'),
            child: Text(loc.hubElectionViewDetails),
          ),
        ],
      ),
    );
  }
}
