import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/format/bn_format.dart';
import '../../../core/layout/responsive.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/pages/governance_labels.dart' show GovTone;
import '../../governance/pages/governance_widgets.dart' show GovBadge;
import '../domain/committee_registry_entities.dart';
import '../presentation/committee_strings.dart';

/// The council posts with their numbers, a filter and a search; the standing
/// council comes under its own heading (Angular committee-board).
class CommitteeBoard extends StatefulWidget {
  const CommitteeBoard({super.key, required this.posts, required this.postCard});

  final List<RegistryPost> posts;
  final Widget Function(RegistryPost post) postCard;

  @override
  State<CommitteeBoard> createState() => _CommitteeBoardState();
}

class _CommitteeBoardState extends State<CommitteeBoard> {
  BoardFilter _filter = BoardFilter.all;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shown = boardPosts(widget.posts, _filter, _query);
    final standing = shown.where((p) => p.isStanding);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _BoardHeader(posts: widget.posts),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: context.pageGutter, vertical: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final filter in BoardFilter.values)
              ChoiceChip(
                key: Key('boardFilter_${filter.name}'),
                label: Text(switch (filter) {
                  BoardFilter.all => l10n.committeeRegistryFilterAll,
                  BoardFilter.filled => l10n.committeeBoardFilterFilled,
                  BoardFilter.vacant => l10n.committeeBoardFilterVacant,
                }),
                selected: _filter == filter,
                onSelected: (_) => setState(() => _filter = filter),
              ),
          ]),
          TextField(
            key: const Key('boardSearch'),
            textInputAction: TextInputAction.search,
            onChanged: (text) => setState(() => _query = text),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              labelText: l10n.committeeBoardSearchPlaceholder,
            ),
          ),
        ]),
      ),
      if (shown.isEmpty) EmptyState(icon: Icons.search_off, message: l10n.committeeBoardNoMatch),
      for (final post in shown.where((p) => !p.isStanding)) widget.postCard(post),
      if (standing.isNotEmpty) SectionTitle(l10n.committeeBoardStandingCouncil),
      for (final post in standing) widget.postCard(post),
    ]);
  }
}

class _BoardHeader extends StatelessWidget {
  const _BoardHeader({required this.posts});

  final List<RegistryPost> posts;

  /// "২০২৬ – ২০২৮", or only the first year of a term without an end.
  String? _years(String locale) {
    final term = boardTerm(posts);
    if (term == null) return null;
    final years = [term.termStart, term.termEnd ?? ''].map(DateTime.tryParse).nonNulls.map((d) => '${d.year}');
    return years.isEmpty ? null : bnNumber(years.join(' – '), locale: locale);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final stats = BoardStats(posts);
    final years = _years(l10n.localeName);
    String count(int n, String label) => '${bnNumber(n, locale: l10n.localeName)} · $label';
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 4, children: [
        Text(l10n.committeeBoardTitle, style: theme.textTheme.titleLarge),
        if (years != null) Text(years, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 4),
        Wrap(spacing: 8, runSpacing: 6, children: [
          GovBadge(GovTone.neutral, count(stats.total, l10n.committeeBoardStatPosts)),
          GovBadge(GovTone.good, count(stats.filled, l10n.committeeBoardStatFilled)),
          GovBadge(GovTone.warn, count(stats.vacant, l10n.committeeBoardStatVacant)),
          if (stats.attention > 0) GovBadge(GovTone.bad, count(stats.attention, l10n.committeeBoardStatAttention)),
        ]),
      ]),
    );
  }
}

/// One person in a post: photo (or initials), name and member number.
class SeatTile extends StatelessWidget {
  const SeatTile({super.key, required this.seat});

  final SeatHolder seat;

  static const _photoSize = 48.0;

  @override
  Widget build(BuildContext context) {
    final s = CommitteeStrings.of(context);
    final theme = Theme.of(context);
    final memberId = seat.memberId ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        ClipOval(child: SizedBox.square(dimension: _photoSize, child: _photo(theme))),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(seat.fullName, style: theme.textTheme.titleSmall),
            if (memberId.isNotEmpty)
              Text(
                '${s.l.committeeBoardMemberId}: ${bnNumber(memberId, locale: s.lang)}',
                style: theme.textTheme.bodySmall,
              ),
          ]),
        ),
        if (seat.needsAttention) GovBadge(GovTone.warn, s.termStatus(seat.status)),
      ]),
    );
  }

  Widget _photo(ThemeData theme) {
    final path = seat.photoPath ?? '';
    final initials = ColoredBox(
      color: theme.colorScheme.primaryContainer,
      child: Center(
        child: Text(
          _initials(seat.fullName),
          style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer),
        ),
      ),
    );
    if (path.isEmpty) return ExcludeSemantics(child: initials);
    return Image.network(
      AppConfig.fileUrl(path),
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, __, ___) => initials,
    );
  }

  static String _initials(String name) =>
      name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(2).map((w) => w.characters.first.toUpperCase()).join();
}
