import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/format/bn_format.dart';
import '../../core/layout/responsive.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/widgets.dart';
import 'domain/content_entities.dart';
import 'public_content_widgets.dart';

/// Pieces shared by the notices, events and landing pages.

enum ContentTab { notices, events }

/// "নোটিশ | অনুষ্ঠান": switches between the two public lists.
class ContentTabs extends StatelessWidget {
  const ContentTabs({super.key, required this.active});

  final ContentTab active;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(context.pageGutter, 12, context.pageGutter, 0),
      child: SegmentedButton<ContentTab>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(
            value: ContentTab.notices,
            label: Text(loc.noticesEventsTabNotices, key: const Key('contentTab_notices')),
          ),
          ButtonSegment(
            value: ContentTab.events,
            label: Text(loc.noticesEventsTabEvents, key: const Key('contentTab_events')),
          ),
        ],
        selected: {active},
        onSelectionChanged: (tab) => context.go('/${tab.first.name}'),
      ),
    );
  }
}

/// Small text label: a category, "upcoming" or "done".
class ContentChip extends StatelessWidget {
  const ContentChip(this.label, {super.key, this.muted = false});

  final String label;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: muted ? scheme.surfaceContainerHighest : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: muted ? scheme.onSurfaceVariant : scheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

/// Date of a notice and, when known, its category.
class NoticeMeta extends StatelessWidget {
  const NoticeMeta({super.key, required this.notice, this.category});

  final Notice notice;
  final String? category;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context).localeName;
    return Row(
      children: [
        Expanded(
          child: MetaLine(
            icon: Icons.calendar_today_outlined,
            text: bnIsoDate(notice.shownDate, locale: locale),
          ),
        ),
        if (category != null) Flexible(child: ContentChip(category!)),
      ],
    );
  }
}

/// "বিস্তারিত ›" at the end of a card that is tappable as a whole.
class ReadMore extends StatelessWidget {
  const ReadMore({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: theme.textTheme.labelLarge?.copyWith(color: color)),
        Icon(Icons.chevron_right, size: 18, color: color),
      ],
    );
  }
}

/// `১৮:৩০ · মাঠ`; the day is shown by the [DateBadge] beside it.
String eventTimeAndPlace(EventItem event, String locale) {
  final start = event.start;
  final location = event.location ?? '';
  return [
    if (start != null) bnTime(start, locale: locale),
    if (location.isNotEmpty) location,
  ].join(' · ');
}

/// Date block, title, time and place of an event; opens its details.
class EventRow extends StatelessWidget {
  const EventRow({super.key, required this.event});

  final EventItem event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final start = event.start;
    return InkWell(
      onTap: () => context.go('/events/${event.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            if (start != null) ...[DateBadge(date: start), const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    eventTimeAndPlace(event, AppLocalizations.of(context).localeName),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "আসন্ন অনুষ্ঠান" under the notices: the next few events.
class UpcomingEventsCard extends StatelessWidget {
  const UpcomingEventsCard({super.key, required this.events});

  static const _limit = 3;

  final List<EventItem> events;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final now = DateTime.now();
    final upcoming = events.where((e) => e.isUpcoming(now)).take(_limit).toList();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(loc.homeLandingUpcomingEvents, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (upcoming.isEmpty) Text(loc.eventsNoUpcoming),
            for (final event in upcoming) EventRow(event: event),
            TextButton(
              onPressed: () => context.go('/events'),
              child: ReadMore(label: loc.homeLandingAllEvents),
            ),
          ],
        ),
      ),
    );
  }
}
