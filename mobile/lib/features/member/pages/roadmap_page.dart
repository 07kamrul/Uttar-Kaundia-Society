import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_filex/open_filex.dart';

import '../../../core/di/injector.dart';
import '../../../core/format/bn_format.dart';
import '../../../core/layout/responsive.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/capture_image.dart';
import '../../../shared/utils/download_utils.dart';
import '../../../shared/widgets/widgets.dart';
import '../data/roadmap_repository.dart';
import '../../registers/domain/registers_entities.dart';
import '../domain/roadmap_entities.dart';
import '../presentation/bloc/roadmap_bloc.dart';
import '../presentation/widgets/member_ui.dart';
import '../presentation/widgets/roadmap_share_image.dart';
import '../presentation/widgets/roadmap_slides.dart';

/// Port of Angular RoadmapComponent (+ slides): overall progress, status
/// filters, per-timeframe collapsible item sections and PDF export. The
/// projector slides are adapted to a full-screen page-turn dialog.
class RoadmapPage extends StatelessWidget {
  const RoadmapPage({
    super.key,
    this.repository,
    this.capture = captureBoundary,
    this.openFile = saveAndOpenFile,
  });

  final BoundaryCapture capture;
  final FileOpener openFile;

  /// Injected in tests; defaults to the shared [ApiClient].
  final RoadmapRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RoadmapBloc(
          repository: repository ?? RoadmapRepository(apiClient: sl<ApiClient>()))
        ..add(const RoadmapLoadRequested()),
      child: _RoadmapView(capture: capture, openFile: openFile),
    );
  }
}

class _RoadmapView extends StatefulWidget {
  const _RoadmapView({required this.capture, required this.openFile});

  final BoundaryCapture capture;
  final FileOpener openFile;

  @override
  State<_RoadmapView> createState() => _RoadmapViewState();
}

class _RoadmapViewState extends State<_RoadmapView> {
  final _picture = GlobalKey();
  bool _isDrawing = false;

  Future<void> _shareImage() async {
    if (_isDrawing) return;
    final failedMessage = AppLocalizations.of(context).memberRoadmapExportError;
    setState(() => _isDrawing = true);
    var hasFailed = false;
    try {
      // The picture is only built for the download; wait until it is there.
      await WidgetsBinding.instance.endOfFrame;
      final bytes = await widget.capture(_picture);
      await widget.openFile(bytes, 'roadmap-${isoDate(DateTime.now())}.png');
    } catch (_) {
      hasFailed = true;
    }
    if (!mounted) return;
    setState(() => _isDrawing = false);
    if (hasFailed) showAppToast(context, failedMessage, error: true);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      body: BlocConsumer<RoadmapBloc, RoadmapState>(
        listener: (context, state) {
          final path = state.pdfSavedPath;
          if (path != null) {
            OpenFilex.open(path);
            context.read<RoadmapBloc>().add(const RoadmapPdfSavedPathCleared());
          }
        },
        builder: (context, state) {
          final bloc = context.read<RoadmapBloc>();
          return switch (state.status) {
            RoadmapPageStatus.loading when state.roadmap == null => const SkeletonLoader(lines: 8),
            RoadmapPageStatus.failure => InlineError(
                message: loc.memberRoadmapLoadError,
                onRetry: () => bloc.add(const RoadmapLoadRequested()),
              ),
            _ => Stack(children: [
                // Painted outside the visible area, never read out.
                if (_isDrawing && state.roadmap != null)
                  Positioned(
                    left: -roadmapImageSize.width * 2,
                    top: 0,
                    child: ExcludeSemantics(
                      child: RoadmapShareImage(boundaryKey: _picture, roadmap: state.roadmap!),
                    ),
                  ),
                _loaded(context, state, loc, bloc),
              ]),
          };
        },
      ),
    );
  }

  Widget _loaded(
    BuildContext context,
    RoadmapState state,
    AppLocalizations loc,
    RoadmapBloc bloc,
  ) {
    final roadmap = state.roadmap;
    final header = PageHeader(
      title: loc.memberRoadmapTitle,
      subtitle: loc.memberRoadmapSubtitle,
      icon: Icons.map_outlined,
    );
    Future<void> refresh() => reloadAndWait<RoadmapState>(
          bloc,
          () => bloc.add(const RoadmapLoadRequested()),
          (s) => s.status != RoadmapPageStatus.loading,
        );
    if (roadmap == null || roadmap.timeframes.isEmpty) {
      return PageBody(
        onRefresh: refresh,
        children: [header, EmptyState(message: loc.memberRoadmapEmpty, icon: Icons.map_outlined)],
      );
    }
    final isBn = Localizations.localeOf(context).languageCode == 'bn';
    final current = roadmap.timeframes[state.currentIndex];
    return PageBody(
      onRefresh: refresh,
      children: [
        header,
        _OverallCard(roadmap: roadmap, currentName: isBn ? current.nameBn : current.nameEn),
        _Actions(
          state: state,
          bloc: bloc,
          roadmap: roadmap,
          isBn: isBn,
          isDrawing: _isDrawing,
          onShareImage: _shareImage,
        ),
        if (state.exportError)
          NoticeBanner(
            tone: NoticeTone.error,
            message: loc.memberRoadmapExportError,
            action: TextButton(
              onPressed: () => bloc.add(const RoadmapPdfDownloadRequested()),
              child: Text(loc.commonRetry),
            ),
          ),
        _Filters(state: state, bloc: bloc),
        Gutter(
          vertical: 6,
          child: ResponsiveGrid(
            minItemWidth: 420,
            maxColumns: 2,
            children: [
              for (final tf in roadmap.timeframes)
                _TimeframeCard(
                  timeframe: tf,
                  state: state,
                  isBn: isBn,
                  isCurrent: identical(tf, current),
                ),
            ],
          ),
        ),
        if (state.activities.isNotEmpty)
          Gutter(vertical: 6, child: _ActivitiesCard(activities: state.activities)),
        if ((roadmap.lastUpdated ?? '').isNotEmpty)
          Gutter(
            vertical: 8,
            child: Text(
              loc.memberRoadmapLastUpdated(
                  bnDate(DateTime.parse(roadmap.lastUpdated!), locale: _lang(context))),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

class _OverallCard extends StatelessWidget {
  const _OverallCard({required this.roadmap, required this.currentName});

  final Roadmap roadmap;
  final String currentName;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final totals = roadmap.totals;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(loc.memberRoadmapOverallProgress, style: theme.textTheme.titleMedium),
              ),
              Text(
                '${bnNumber(totals.percent.round(), locale: _lang(context))}%',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (totals.percent.toDouble() / 100).clamp(0, 1),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            loc.memberRoadmapWhereSummary(
                bnNumber(totals.done, locale: _lang(context)),
                bnNumber(totals.total, locale: _lang(context))),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 10),
          Chip(
            avatar: Icon(Icons.place_outlined, size: 18, color: AppTones.of(context).warning.color),
            label: Text(
              '${loc.memberRoadmapWeAreHere}: $currentName',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            backgroundColor: theme.colorScheme.secondaryContainer,
            side: BorderSide.none,
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.state,
    required this.bloc,
    required this.roadmap,
    required this.isBn,
    required this.isDrawing,
    required this.onShareImage,
  });

  final bool isDrawing;
  final VoidCallback onShareImage;
  final RoadmapState state;
  final RoadmapBloc bloc;
  final Roadmap roadmap;
  final bool isBn;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Gutter(
      vertical: 6,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          AppButton(
            label: state.pdfDownloading ? loc.commonLoading : loc.memberRoadmapActionsPdf,
            variant: AppButtonVariant.secondary,
            icon: Icons.picture_as_pdf_outlined,
            loading: state.pdfDownloading,
            onPressed: () => bloc.add(const RoadmapPdfDownloadRequested()),
          ),
          AppButton(
            label: loc.memberRoadmapActionsImage,
            variant: AppButtonVariant.secondary,
            icon: Icons.image_outlined,
            loading: isDrawing,
            onPressed: onShareImage,
          ),
          AppButton(
            label: loc.memberRoadmapActionsSlides,
            variant: AppButtonVariant.secondary,
            icon: Icons.slideshow,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              fullscreenDialog: true,
              builder: (_) => RoadmapSlides(roadmap: roadmap, isBn: isBn),
            )),
          ),
        ],
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.state, required this.bloc});

  final RoadmapState state;
  final RoadmapBloc bloc;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final gutter = context.pageGutter;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 4),
      child: Row(
        children: [
          for (final f in RoadmapStatusFilter.values) ...[
            if (f != RoadmapStatusFilter.values.first) const SizedBox(width: 8),
            ChoiceChip(
              label: Text('${_filterLabel(f, loc)} (${bnNumber(state.filterCount(f), locale: loc.localeName)})'),
              selected: state.filter == f,
              onSelected: (_) => bloc.add(RoadmapFilterChanged(f)),
            ),
          ],
        ],
      ),
    );
  }

  String _filterLabel(RoadmapStatusFilter f, AppLocalizations loc) => switch (f) {
        RoadmapStatusFilter.all => loc.memberRoadmapFilterAll,
        RoadmapStatusFilter.inProgress => loc.memberRoadmapFilterInProgress,
        RoadmapStatusFilter.done => loc.memberRoadmapFilterDone,
        RoadmapStatusFilter.planned => loc.memberRoadmapFilterPlanned,
      };
}

class _TimeframeCard extends StatelessWidget {
  const _TimeframeCard({
    required this.timeframe,
    required this.state,
    required this.isBn,
    required this.isCurrent,
  });

  final RoadmapTimeframe timeframe;
  final RoadmapState state;
  final bool isBn;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final visible = timeframe.items.where((i) => state.itemMatches(i.status)).toList();
    final progress = timeframe.progress;
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(isBn ? timeframe.nameBn : timeframe.nameEn, style: theme.textTheme.titleMedium),
              if (isCurrent) StatusBadge(kind: StatusKind.pending, label: loc.memberRoadmapFocusNow),
            ],
          ),
          Text(isBn ? timeframe.windowBn : timeframe.windowEn, style: theme.textTheme.bodySmall),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (progress.percent.toDouble() / 100).clamp(0, 1),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            loc.memberRoadmapProgressShort(
                bnNumber(progress.done, locale: _lang(context)),
                bnNumber(progress.percent.round(), locale: _lang(context)),
                bnNumber(progress.total, locale: _lang(context))),
            style: theme.textTheme.bodySmall,
          ),
          const Divider(height: 20),
          if (visible.isEmpty)
            Text(
              loc.memberRoadmapEmptyFiltered,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )
          else
            for (final item in visible) _ItemRow(item: item),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final RoadmapItem item;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (IconData icon, Color color, StatusKind kind, String label) = switch (item.status) {
      RoadmapStatus.done => (Icons.check_circle, theme.colorScheme.primary, StatusKind.approved, loc.memberRoadmapStatusDone),
      RoadmapStatus.inProgress => (Icons.autorenew, AppTones.of(context).gold, StatusKind.pending, loc.memberRoadmapStatusInProgress),
      _ => (Icons.radio_button_unchecked, theme.colorScheme.onSurfaceVariant, StatusKind.neutral, loc.memberRoadmapStatusPlanned),
    };
    final hasTarget = (item.targetDate ?? '').isNotEmpty;
    final hasNote = (item.note ?? '').isNotEmpty;
    final completed = item.status == RoadmapStatus.done && item.completedAt != null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.text, style: theme.textTheme.bodyMedium),
                if (hasNote) Text(item.note!, style: theme.textTheme.bodySmall),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge(kind: kind, label: label),
                    if (hasTarget)
                      MetaChip(icon: Icons.flag_outlined, text: loc.memberRoadmapTarget(bnIsoDate(item.targetDate!, locale: _lang(context)))),
                    if (completed)
                      MetaChip(icon: Icons.event_available, text: loc.memberRoadmapCompletedOn(bnIsoDate(item.completedAt!, locale: _lang(context)))),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _lang(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'bn' ? 'bn' : 'en';

/// Recent welfare activities (read-only), most recent first.
class _ActivitiesCard extends StatelessWidget {
  const _ActivitiesCard({required this.activities});

  final List<WelfareActivity> activities;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = _lang(context);
    return AppCard(
      title: loc.welfareActivitiesMemberTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.welfareActivitiesMemberHint,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          for (final a in activities) ...[
            if (a != activities.first) const Divider(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LeadingIcon(icon: Icons.volunteer_activism_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.title, style: theme.textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          MetaChip(
                            icon: Icons.event_outlined,
                            text: _date(a.activityDate, lang),
                          ),
                          MetaChip(
                            icon: Icons.category_outlined,
                            text: _typeLabel(loc, a.activityType),
                          ),
                          MetaChip(
                            icon: Icons.groups_outlined,
                            text: loc.welfareActivitiesParticipants(
                                bnNumber(a.participantsCount, locale: lang)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _date(String iso, String lang) {
    final date = DateTime.tryParse(iso);
    return date == null ? iso : bnDate(date, locale: lang);
  }

  String _typeLabel(AppLocalizations loc, String type) => switch (type) {
        'training' => loc.welfareActivitiesTypesTraining,
        'welfare' => loc.welfareActivitiesTypesWelfare,
        _ => loc.welfareActivitiesTypesOther,
      };
}
