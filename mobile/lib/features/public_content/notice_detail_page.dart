import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/di/injector.dart';
import '../../core/layout/responsive.dart';
import '../../core/network/api_client.dart';
import 'data/content_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/widgets.dart';
import 'bloc/notices_bloc.dart';
import 'content_feed_widgets.dart';
import 'domain/content_entities.dart';
import 'public_content_widgets.dart';

/// Port of Angular `notice-detail-page.component.*`: there is no single-row
/// public endpoint, so the detail view reads the same list feed and picks its
/// row out of it.
class NoticeDetailPage extends StatelessWidget {
  final String? id;
  final String? propertyId;
  final String? returnUrl;
  final String webBaseUrl;
  const NoticeDetailPage({
    super.key,
    this.id,
    this.propertyId,
    this.returnUrl,
    this.webBaseUrl = AppConfig.webBaseUrl,
  });

  static const _moreLimit = 3;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final noticeId = id ?? '';
    return BlocProvider(
      create: (_) =>
          NoticesBloc(repository: ContentRepository(apiClient: sl<ApiClient>()))
            ..add(const NoticesRequested()),
      child: Scaffold(
        appBar: publicAppBar(
          context,
          title: loc.noticesTitle,
          fallbackRoute: '/notices',
          fallbackTooltip: loc.noticesBackToList,
        ),
        body: BlocBuilder<NoticesBloc, NoticesState>(
          builder: (context, state) {
            if (state is NoticesFailure) {
              return InlineError(
                message: loc.noticesErrorsLoadFailed,
                onRetry: () => context.read<NoticesBloc>().add(const NoticesRequested()),
              );
            }
            if (state is! NoticesLoaded) {
              return const PageBody(
                maxWidth: Breakpoints.formMaxWidth,
                children: [SizedBox(height: 16), SkeletonLoader(lines: 1, height: 280)],
              );
            }
            final matches = state.notices.where((row) => row.id == noticeId);
            final more = state.notices.where((row) => row.id != noticeId).take(_moreLimit).toList();
            return PageBody(
              maxWidth: Breakpoints.formMaxWidth,
              children: [
                BackToListLink(label: loc.noticesBackToList, route: '/notices'),
                if (matches.isEmpty)
                  EmptyState(message: loc.noticesNotFound, icon: Icons.search_off_rounded)
                else
                  _NoticeArticle(
                    notice: matches.first,
                    category: state.categories[matches.first.categoryId],
                    webBaseUrl: webBaseUrl,
                  ),
                if (more.isNotEmpty) _MoreNotices(notices: more),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NoticeArticle extends StatelessWidget {
  const _NoticeArticle({required this.notice, required this.category, required this.webBaseUrl});

  final Notice notice;
  final String? category;
  final String webBaseUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: EdgeInsets.all(context.responsive<double>(compact: 16, medium: 24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NoticeMeta(notice: notice, category: category),
          const SizedBox(height: 8),
          SelectableText(
            notice.title,
            style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.primary),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1),
          ),
          SelectableText(
            notice.body,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
          ),
          if (webBaseUrl.isNotEmpty) ...[
            const SizedBox(height: 16),
            _CopyLink(url: '$webBaseUrl/notices/${notice.id}'),
          ],
        ],
      ),
    );
  }
}

class _CopyLink extends StatelessWidget {
  const _CopyLink({required this.url});

  final String url;

  Future<void> _copy(BuildContext context) async {
    final loc = AppLocalizations.of(context);
    var copied = true;
    try {
      await Clipboard.setData(ClipboardData(text: url));
    } on PlatformException {
      copied = false;
    }
    if (!context.mounted) return;
    showAppToast(context, copied ? loc.noticesLinkCopied : loc.noticesCopyFailed, error: !copied);
  }

  @override
  Widget build(BuildContext context) => AppButton(
        label: AppLocalizations.of(context).noticesCopyLink,
        icon: Icons.copy_outlined,
        variant: AppButtonVariant.secondary,
        onPressed: () => _copy(context),
      );
}

/// "আরও নোটিশ": date and title of a few other notices.
class _MoreNotices extends StatelessWidget {
  const _MoreNotices({required this.notices});

  final List<Notice> notices;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(AppLocalizations.of(context).noticesMoreNotices),
        for (final notice in notices)
          AppCard(
            onTap: () => context.go('/notices/${notice.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NoticeMeta(notice: notice),
                const SizedBox(height: 4),
                Text(notice.title, style: Theme.of(context).textTheme.titleSmall),
              ],
            ),
          ),
      ],
    );
  }
}
