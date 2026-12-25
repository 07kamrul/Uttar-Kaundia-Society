import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/helpline/helpline_repository.dart';
import '../../../core/layout/responsive.dart';
import '../../../core/phone/phone.dart' show telUri, whatsAppUri;
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/external_link_launcher.dart';
import '../../../shared/widgets/widgets.dart';
import '../../public_content/bloc/events_bloc.dart';
import '../../public_content/bloc/notices_bloc.dart';
import '../../public_content/content_feed_widgets.dart';
import '../../public_content/notices_page.dart' show NoticeCard;

/// The three newest notices on the landing page.
class LandingNotices extends StatelessWidget {
  const LandingNotices({super.key});

  static const _limit = 3;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocBuilder<NoticesBloc, NoticesState>(
      builder: (context, state) => switch (state) {
        NoticesFailure() => InlineError(
            message: loc.noticesErrorsLoadFailed,
            onRetry: () => context.read<NoticesBloc>().add(const NoticesRequested()),
          ),
        NoticesLoaded(:final notices) when notices.isEmpty =>
          EmptyState(message: loc.homeNoNotice, icon: Icons.campaign_outlined),
        NoticesLoaded(:final notices) => ResponsiveGrid(
            minItemWidth: 260,
            maxColumns: 3,
            children: [for (final notice in notices.take(_limit)) NoticeCard(notice: notice)],
          ),
        _ => const SkeletonLoader(lines: _limit, height: 96),
      },
    );
  }
}

/// The next two events on the landing page.
class LandingEvents extends StatelessWidget {
  const LandingEvents({super.key});

  static const _limit = 2;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocBuilder<EventsBloc, EventsState>(
      builder: (context, state) => switch (state) {
        EventsFailure() => InlineError(
            message: loc.eventsErrorsLoadFailed,
            onRetry: () => context.read<EventsBloc>().add(const EventsRequested()),
          ),
        EventsLoaded(:final upcoming) when upcoming.isEmpty =>
          EmptyState(message: loc.homeNoEvent, icon: Icons.event_outlined),
        EventsLoaded(:final upcoming) => ResponsiveGrid(
            minItemWidth: 300,
            maxColumns: 2,
            children: [
              for (final event in upcoming.take(_limit))
                AppCard(margin: EdgeInsets.zero, child: EventRow(event: event)),
            ],
          ),
        _ => const SkeletonLoader(lines: _limit, height: 88),
      },
    );
  }
}

/// Phone and WhatsApp of the office; nothing until a number is set.
class LandingHelp extends StatefulWidget {
  const LandingHelp({super.key, this.launcher = const UrlLauncherExternalLinkLauncher()});

  final ExternalLinkLauncher launcher;

  @override
  State<LandingHelp> createState() => _LandingHelpState();
}

class _LandingHelpState extends State<LandingHelp> {
  late final Future<Helpline> _helpline = sl<HelplineRepository>().load();

  Future<void> _open(Uri uri) async {
    final opened = await widget.launcher.open(uri);
    if (opened || !mounted) return;
    showAppToast(context, AppLocalizations.of(context).phoneDisplayOpenFailed, error: true);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Helpline>(
      future: _helpline,
      builder: (context, snapshot) {
        final helpline = snapshot.data;
        if (helpline == null || !helpline.enabled) return const SizedBox.shrink();
        final loc = AppLocalizations.of(context);
        final call = telUri(helpline.phone);
        final chat = whatsAppUri(helpline.whatsapp);
        return Padding(
          padding: const EdgeInsets.only(top: 24),
          child: AppCard(
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(loc.helpFab, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(helpline.hoursText ?? loc.homeLandingHelpSubtitle),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    if (call != null)
                      AppButton(
                        label: loc.helpCall,
                        icon: Icons.call_outlined,
                        onPressed: () => _open(call),
                      ),
                    if (chat != null)
                      AppButton(
                        label: loc.helpWhatsapp,
                        icon: Icons.chat_outlined,
                        variant: AppButtonVariant.secondary,
                        onPressed: () => _open(chat),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
