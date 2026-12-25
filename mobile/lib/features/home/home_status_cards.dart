import 'package:flutter/material.dart';

import '../../core/format/bn_format.dart';
import '../../core/layout/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/widgets.dart';
import '../member/domain/member_entities.dart';
import '../member/domain/merged_payment_entities.dart';
import '../public_content/domain/content_entities.dart';
import 'home_status_cubit.dart';

const _noon = 12;
const _evening = 17;

/// "শুভ সকাল" before noon, "শুভ অপরাহ্ন" until five, "শুভ সন্ধ্যা" after.
String greetingFor(AppLocalizations l10n, int hour) {
  if (hour < _noon) return l10n.homeGreetingMorning;
  return hour < _evening ? l10n.homeGreetingAfternoon : l10n.homeGreetingEvening;
}

/// Notice bodies may carry markup; the card shows plain text.
String plainExcerpt(String body) =>
    body.replaceAll(RegExp('<[^>]*>'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

class HomeGreeting extends StatelessWidget {
  const HomeGreeting({super.key, required this.profile, required this.hour});

  final MemberProfile? profile;
  final int hour;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final greeting = greetingFor(l10n, hour);
    final name = profile?.fullName ?? '';
    final memberId = profile?.memberId ?? '';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader(title: name.isEmpty ? greeting : '$greeting, $name', subtitle: l10n.homeMyStatus),
      if (memberId.isNotEmpty)
        Padding(
          padding: EdgeInsets.fromLTRB(context.pageGutter, 0, context.pageGutter, 8),
          child: Semantics(
            label: l10n.homeMemberIdLabel,
            child: Chip(
              key: const Key('homeMemberId'),
              avatar: const Icon(Icons.badge_outlined, size: 18),
              label: Text(memberId),
            ),
          ),
        ),
    ]);
  }
}

/// What the member should do next; a failed load offers a retry instead.
class HomeNextStepCard extends StatelessWidget {
  const HomeNextStepCard({super.key, required this.state, required this.onPay, required this.onRetry});

  final HomeState state;
  final ValueChanged<PaymentSummary> onPay;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      key: const Key('homeStatusCard'),
      title: l10n.homeNextStep,
      child: switch (state.nextStep) {
        HomeNextStep.loading => const SkeletonLoader(key: Key('homeStatusSkeleton'), lines: 1, height: 40),
        HomeNextStep.unknown => HomeCardError(name: 'status', onRetry: onRetry),
        HomeNextStep.pending => _Step(l10n.homeStatusPending, Icons.manage_search),
        HomeNextStep.needsDag => _Step(l10n.homeStatusNeedsDag, Icons.description_outlined),
        HomeNextStep.allGood => _Step(l10n.homeStatusAllGood, Icons.check_circle_outline),
        HomeNextStep.dues => _duesStep(l10n, state.dues.data!),
      },
    );
  }

  Widget _duesStep(AppLocalizations l10n, PaymentSummary summary) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Step(
            l10n.homeStatusDues(taka(summary.totalDue, locale: l10n.localeName)),
            Icons.account_balance_wallet_outlined,
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('homePayButton'),
            icon: const Icon(Icons.payments_outlined),
            label: Text(l10n.mpayPayNow),
            onPressed: () => onPay(summary),
          ),
        ],
      );
}

class _Step extends StatelessWidget {
  const _Step(this.text, this.icon);

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(children: [
      Icon(icon, size: 28, color: theme.colorScheme.primary),
      const SizedBox(width: 12),
      Expanded(child: Text(text, key: const Key('homeStatusText'), style: theme.textTheme.titleMedium)),
    ]);
  }
}

class HomeCardError extends StatelessWidget {
  const HomeCardError({super.key, required this.name, required this.onRetry});

  final String name;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(children: [
      Expanded(child: Text(l10n.homeCardError)),
      TextButton.icon(
        key: Key('homeRetry_$name'),
        icon: const Icon(Icons.refresh, size: 18),
        label: Text(l10n.commonRetry),
        onPressed: onRetry,
      ),
    ]);
  }
}

/// A right-pointing text link at the foot of a card.
class _CardLink extends StatelessWidget {
  const _CardLink(this.label, {required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        iconAlignment: IconAlignment.end,
        icon: const Icon(Icons.chevron_right, size: 18),
        label: Text(label),
        onPressed: onTap,
      );
}

class HomeDuesCard extends StatelessWidget {
  const HomeDuesCard({
    super.key,
    required this.card,
    required this.knowsPaid,
    required this.onRetry,
    required this.onAll,
  });

  final AsyncCard<PaymentSummary> card;

  /// Only the merged summary knows what was paid; the old endpoint does not.
  final bool knowsPaid;
  final VoidCallback onRetry;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      key: const Key('homeDuesCard'),
      title: l10n.mpayMyDue,
      child: switch (card.status) {
        CardStatus.loading => const SkeletonLoader(key: Key('homeDuesSkeleton'), lines: 1, height: 40),
        CardStatus.error => HomeCardError(name: 'dues', onRetry: onRetry),
        CardStatus.loaded => _amounts(context, l10n, card.data!),
      },
    );
  }

  Widget _amounts(BuildContext context, AppLocalizations l10n, PaymentSummary summary) {
    final theme = Theme.of(context);
    String money(num amount) => taka(amount, locale: l10n.localeName);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        money(summary.totalDue),
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: summary.totalDue > 0 ? theme.colorScheme.error : null,
        ),
      ),
      if (knowsPaid) Text('${l10n.mpayPaid} ${money(summary.totalPaid)}', style: theme.textTheme.bodyMedium),
      if (summary.pendingCount > 0)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: StatusBadge(
            kind: StatusKind.pending,
            label: '${l10n.mpayVerifying} ${money(summary.pendingAmount)}',
          ),
        ),
      _CardLink(l10n.homeAllPayments, onTap: onAll),
    ]);
  }
}

class HomeNoticeCard extends StatelessWidget {
  const HomeNoticeCard({super.key, required this.card, required this.onRetry, required this.onOpen});

  final AsyncCard<Notice?> card;
  final VoidCallback onRetry;
  final ValueChanged<Notice> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final notice = card.data;
    return AppCard(
      key: const Key('homeNoticeCard'),
      title: l10n.homeLatestNotice,
      onTap: notice == null ? null : () => onOpen(notice),
      child: switch (card.status) {
        CardStatus.loading => const SkeletonLoader(lines: 1, height: 40),
        CardStatus.error => HomeCardError(name: 'notice', onRetry: onRetry),
        CardStatus.loaded => notice == null ? Text(l10n.homeNoNotice) : _content(context, l10n, notice),
      },
    );
  }

  Widget _content(BuildContext context, AppLocalizations l10n, Notice notice) {
    final theme = Theme.of(context);
    final date = DateTime.tryParse(notice.publishAt ?? notice.createdAt)?.toLocal();
    final excerpt = plainExcerpt(notice.body);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (date != null) Text(bnDate(date, locale: l10n.localeName), style: theme.textTheme.bodySmall),
      Text(notice.title, style: theme.textTheme.titleSmall),
      if (excerpt.isNotEmpty)
        Text(excerpt, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
      _CardLink(l10n.homeDetails, onTap: () => onOpen(notice)),
    ]);
  }
}

class HomeEventCard extends StatelessWidget {
  const HomeEventCard({super.key, required this.card, required this.onRetry, required this.onOpen});

  final AsyncCard<EventItem?> card;
  final VoidCallback onRetry;
  final ValueChanged<EventItem> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final event = card.data;
    return AppCard(
      key: const Key('homeEventCard'),
      title: l10n.homeNextEvent,
      onTap: event == null ? null : () => onOpen(event),
      child: switch (card.status) {
        CardStatus.loading => const SkeletonLoader(lines: 1, height: 40),
        CardStatus.error => HomeCardError(name: 'event', onRetry: onRetry),
        CardStatus.loaded => event == null ? Text(l10n.homeNoEvent) : _content(context, l10n, event),
      },
    );
  }

  Widget _content(BuildContext context, AppLocalizations l10n, EventItem event) {
    final theme = Theme.of(context);
    final start = DateTime.tryParse(event.startAt)?.toLocal();
    final whenAndWhere = [
      if (start != null) ...[
        bnDate(start, locale: l10n.localeName),
        MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(start)),
      ],
      if ((event.location ?? '').isNotEmpty) event.location!,
    ].join(' · ');
    return Row(children: [
      if (start != null) ...[_DateBlock(date: start), const SizedBox(width: 12)],
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(event.title, style: theme.textTheme.titleSmall),
          Text(whenAndWhere, style: theme.textTheme.bodyMedium),
        ]),
      ),
    ]);
  }
}

/// Calendar leaf with day and month; the text beside it says the same.
class _DateBlock extends StatelessWidget {
  const _DateBlock({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = AppLocalizations.of(context).localeName;
    final ink = theme.colorScheme.onPrimaryContainer;
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Column(children: [
          Text(
            bnNumber(date.day, locale: locale),
            style: theme.textTheme.titleLarge?.copyWith(color: ink, fontWeight: FontWeight.w700),
          ),
          Text(bnMonthName(date.month, locale: locale), style: theme.textTheme.labelSmall?.copyWith(color: ink)),
        ]),
      ),
    );
  }
}
