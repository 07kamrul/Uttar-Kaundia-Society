import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injector.dart';
import '../../core/layout/responsive.dart';
import '../../core/network/api_client.dart';
import 'data/content_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/widgets.dart';
import 'bloc/notices_bloc.dart';
import 'content_feed_widgets.dart';
import 'domain/content_entities.dart';
import 'domain/content_search.dart';
import 'public_content_widgets.dart';

/// Port of Angular `notices-page.component.*`: published notices feed with
/// loading skeleton, empty state, error-with-retry and pull-to-refresh.
/// Search runs over the loaded list, ten notices at a time.
class NoticesPage extends StatefulWidget {
  final String? id;
  final String? propertyId;
  final String? returnUrl;
  const NoticesPage({super.key, this.id, this.propertyId, this.returnUrl});

  @override
  State<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends State<NoticesPage> {
  static const _pageSize = 10;

  String _query = '';
  int _visible = _pageSize;

  void _search(String value) => setState(() {
        _query = value;
        _visible = _pageSize;
      });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) =>
          NoticesBloc(repository: ContentRepository(apiClient: sl<ApiClient>()), withEvents: true)
            ..add(const NoticesRequested()),
      child: Scaffold(
        appBar: publicAppBar(
          context,
          title: loc.noticesTitle,
          fallbackRoute: '/',
          fallbackTooltip: loc.authLoginBackToHome,
        ),
        body: BlocBuilder<NoticesBloc, NoticesState>(
          // A pull-to-refresh keeps the current list on screen while reloading.
          buildWhen: (prev, curr) => !(prev is NoticesLoaded && curr is NoticesLoading),
          builder: (context, state) => PageBody(
            onRefresh: () => _refresh(context),
            children: [
              PublicIntro(text: loc.noticesSubtitle, icon: Icons.campaign_outlined),
              const ContentTabs(active: ContentTab.notices),
              Padding(
                padding: EdgeInsets.fromLTRB(context.pageGutter, 12, context.pageGutter, 12),
                child: TextField(
                  textInputAction: TextInputAction.search,
                  onChanged: _search,
                  decoration: InputDecoration(
                    labelText: loc.noticesSearchLabel,
                    hintText: loc.noticesSearchPlaceholder,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ),
              _content(context, loc, state),
              if (state case NoticesLoaded(:final events?)) UpcomingEventsCard(events: events),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<NoticesBloc>();
    bloc.add(const NoticesRequested());
    await bloc.stream.firstWhere((s) => s is NoticesLoaded || s is NoticesFailure);
  }

  Widget _content(BuildContext context, AppLocalizations loc, NoticesState state) {
    return switch (state) {
      NoticesFailure() => InlineError(
          message: loc.noticesErrorsLoadFailed,
          onRetry: () => context.read<NoticesBloc>().add(const NoticesRequested()),
        ),
      NoticesLoaded(:final notices) when notices.isEmpty => EmptyState(
          message: loc.noticesEmpty,
          icon: Icons.campaign_outlined,
        ),
      NoticesLoaded(:final notices, :final categories) => _list(context, loc, notices, categories),
      _ => const SkeletonLoader(lines: 5, height: 96),
    };
  }

  Widget _list(
    BuildContext context,
    AppLocalizations loc,
    List<Notice> notices,
    Map<String, String> categories,
  ) {
    final found = notices.where((n) => matchesQuery(_query, [n.title, n.body])).toList();
    if (found.isEmpty) return EmptyState(message: loc.noticesNoMatch, icon: Icons.search_off_rounded);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.pageGutter),
      child: Column(
        children: [
          ResponsiveGrid(
            minItemWidth: 340,
            maxColumns: 3,
            children: [
              for (final notice in found.take(_visible))
                NoticeCard(notice: notice, category: categories[notice.categoryId]),
            ],
          ),
          if (found.length > _visible) ...[
            const SizedBox(height: 12),
            AppButton(
              label: loc.noticesLoadMore,
              variant: AppButtonVariant.secondary,
              onPressed: () => setState(() => _visible += _pageSize),
            ),
          ],
        ],
      ),
    );
  }
}

/// One notice in a list: date, category, title, the first lines and "details".
class NoticeCard extends StatelessWidget {
  const NoticeCard({super.key, required this.notice, this.category});

  final Notice notice;
  final String? category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      margin: EdgeInsets.zero,
      onTap: () => context.go('/notices/${notice.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NoticeMeta(notice: notice, category: category),
          const SizedBox(height: 6),
          Text(
            notice.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            notice.body,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ReadMore(label: AppLocalizations.of(context).noticesReadMore),
          ),
        ],
      ),
    );
  }
}
