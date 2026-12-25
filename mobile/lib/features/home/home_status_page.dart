import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injector.dart';
import '../../core/feature_flags/feature_flag.dart';
import '../../core/feature_flags/feature_flag_builder.dart';
import '../../core/layout/responsive.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/widgets.dart';
import '../member/data/member_repository.dart';
import '../member/data/payments_repository.dart';
import '../member/domain/merged_payment_entities.dart';
import '../member/pages/id_card_page.dart';
import '../member/presentation/widgets/pay_flow_sheet.dart';
import '../public_content/data/content_repository.dart';
import 'home_status_cards.dart';
import 'home_status_cubit.dart';

/// "আমার অবস্থা": the five-area home (nav_five_areas, Angular
/// HomeStatusComponent). Greeting, next step, dues, latest notice, next event
/// and big shortcuts. Every card loads on its own with its own retry.
class HomeStatusPage extends StatelessWidget {
  const HomeStatusPage({
    super.key,
    this.paymentsRepository,
    this.memberRepository,
    this.contentRepository,
    this.mergedPayments,
    this.can,
    this.now = DateTime.now,
    this.onOpen,
    this.onIdCard,
  });

  final PaymentsRepository? paymentsRepository;
  final MemberRepository? memberRepository;
  final ContentRepository? contentRepository;

  /// pay_merged_page; read from the flag service when null.
  final bool? mergedPayments;

  /// Defaults to the signed-in session.
  final bool Function(String)? can;
  final DateTime Function() now;

  /// Test seams; the router and the ID card page by default.
  final ValueChanged<String>? onOpen;
  final VoidCallback? onIdCard;

  @override
  Widget build(BuildContext context) {
    final payments = paymentsRepository ?? PaymentsRepository(apiClient: sl<ApiClient>());
    final merged = mergedPayments ?? flagEnabled(FeatureFlag.payMergedPage);
    return BlocProvider(
      create: (_) => HomeStatusCubit(
        memberRepository: memberRepository ?? MemberRepository(apiClient: sl<ApiClient>()),
        paymentsRepository: payments,
        contentRepository: contentRepository ?? ContentRepository(apiClient: sl<ApiClient>()),
        mergedPayments: merged,
      )..load(),
      child: _HomeView(
        payments: payments,
        merged: merged,
        hour: now().hour,
        can: can ?? sl<SessionManager>().session?.can ?? (_) => false,
        onOpen: onOpen ?? (route) => context.go(route),
        onIdCard: onIdCard ?? () => openIdCard(context),
      ),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({
    required this.payments,
    required this.merged,
    required this.hour,
    required this.can,
    required this.onOpen,
    required this.onIdCard,
  });

  final PaymentsRepository payments;
  final bool merged;
  final int hour;
  final bool Function(String) can;
  final ValueChanged<String> onOpen;
  final VoidCallback onIdCard;

  String get _payRoute => merged ? '/payments' : '/installments';

  Future<void> _pay(BuildContext context, PaymentSummary summary) async {
    if (!merged) {
      onOpen('$_payRoute?pay=1');
      return;
    }
    final cubit = context.read<HomeStatusCubit>();
    final l10n = AppLocalizations.of(context);
    final outcome = await showPayFlowSheet(context, summary: summary, repository: payments);
    if (!context.mounted) return;
    if (outcome.allSucceeded) showAppToast(context, l10n.mpaySubmitted);
    if (outcome.anySucceeded) await cubit.loadDues();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeStatusCubit>();
    return BlocBuilder<HomeStatusCubit, HomeState>(
      builder: (context, state) => PageBody(
        onRefresh: cubit.load,
        children: [
          HomeGreeting(profile: state.profile.data, hour: hour),
          HomeNextStepCard(state: state, onPay: (s) => _pay(context, s), onRetry: cubit.retryNextStep),
          HomeDuesCard(
            card: state.dues,
            knowsPaid: merged,
            onRetry: cubit.loadDues,
            onAll: () => onOpen(_payRoute),
          ),
          HomeNoticeCard(card: state.notice, onRetry: cubit.loadNotice, onOpen: (n) => onOpen('/notices/${n.id}')),
          HomeEventCard(card: state.event, onRetry: cubit.loadEvent, onOpen: (e) => onOpen('/events/${e.id}')),
          SectionTitle(AppLocalizations.of(context).homeTilesTitle),
          _Shortcuts(
            payRoute: '$_payRoute?pay=1',
            seesMap: can('boundary.view'),
            onOpen: onOpen,
            onIdCard: onIdCard,
          ),
        ],
      ),
    );
  }
}

class _Shortcut {
  const _Shortcut(this.name, this.icon, this.label, this.onTap);

  final String name;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

/// Grid of big icon buttons, two in a row.
class _Shortcuts extends StatelessWidget {
  const _Shortcuts({
    required this.payRoute,
    required this.seesMap,
    required this.onOpen,
    required this.onIdCard,
  });

  final String payRoute;
  final bool seesMap;
  final ValueChanged<String> onOpen;
  final VoidCallback onIdCard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tiles = [
      _Shortcut('payments', Icons.payments_outlined, l10n.mpayPayNow, () => onOpen(payRoute)),
      _Shortcut('id-card', Icons.badge_outlined, l10n.idCardButton, onIdCard),
      _Shortcut('land', Icons.landscape_outlined, l10n.navAreaLand, () => onOpen('/my-land')),
      if (seesMap) _Shortcut('plot-map', Icons.map_outlined, l10n.navPlotMap, () => onOpen('/plot-map')),
      _Shortcut('complaints', Icons.support_agent, l10n.homeTilesComplaints, () => onOpen('/complaints')),
      _Shortcut('resolutions', Icons.menu_book_outlined, l10n.homeTilesResolutions, () => onOpen('/resolution-book')),
    ];
    return Padding(
      key: const Key('homeGrid'),
      padding: EdgeInsets.symmetric(horizontal: context.pageGutter, vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.maxWidth - 12) / 2;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [for (final t in tiles) SizedBox(width: width, child: _ShortcutTile(tile: t))],
          );
        },
      ),
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({required this.tile});

  final _Shortcut tile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        key: Key('homeTile_${tile.name}'),
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: tile.onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 96),
          padding: const EdgeInsets.all(12),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(tile.icon, size: 36, color: theme.colorScheme.primary),
            const SizedBox(height: 8),
            Text(tile.label, textAlign: TextAlign.center, style: theme.textTheme.titleSmall),
          ]),
        ),
      ),
    );
  }
}
