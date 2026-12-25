import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/roadmap_entities.dart';

/// Size of the shared picture, the same as on the web.
const roadmapImageSize = Size(1600, 1000);

const _pad = 56.0;
const _columnGap = 28.0;
const _itemGap = 14.0;
const _markerSpace = 30.0;
const _moreHeight = 34.0;

/// Print palette, the same in light and dark mode.
abstract final class _Ink {
  static const background = Color(0xFFF3EFE3);
  static const green = Color(0xFF1F3D2A);
  static const greenSoft = Color(0xFF2E5138);
  static const gold = Color(0xFFC9A34C);
  static const goldText = Color(0xFF8A611A);
  static const maroon = Color(0xFF8A2F22);
  static const text = Color(0xFF1A2A20);
  static const textSoft = Color(0xFF47564A);
  static const track = Color(0xFFE2DBC5);
}

TextStyle _style(double size, Color color, [FontWeight weight = FontWeight.w500]) =>
    TextStyle(fontSize: size, color: color, fontWeight: weight, height: 1.4);

/// The plan as one picture for the members' group: a header and one card per
/// timeframe. Port of the web `roadmap-share-image.ts`.
class RoadmapShareImage extends StatelessWidget {
  const RoadmapShareImage({super.key, required this.boundaryKey, required this.roadmap});

  final GlobalKey boundaryKey;
  final Roadmap roadmap;

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
        child: RepaintBoundary(
          key: boundaryKey,
          child: Material(
            color: _Ink.background,
            child: SizedBox.fromSize(
              size: roadmapImageSize,
              child: Column(children: [
                _Header(roadmap: roadmap),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(_pad, 40, _pad, _pad),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, timeframe) in roadmap.timeframes.indexed) ...[
                          if (i > 0) const SizedBox(width: _columnGap),
                          Expanded(child: _TimeframeColumn(timeframe: timeframe)),
                        ],
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      );
}

class _Header extends StatelessWidget {
  const _Header({required this.roadmap});

  final Roadmap roadmap;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final updated = DateTime.tryParse(roadmap.lastUpdated ?? '');
    return Container(
      height: 190,
      color: _Ink.green,
      padding: const EdgeInsets.symmetric(horizontal: _pad),
      child: Row(children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(loc.memberRoadmapTitle, maxLines: 1, style: _style(52, Colors.white, FontWeight.w700)),
              Text(loc.memberRoadmapSubtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: _style(24, _Ink.track)),
            ],
          ),
        ),
        const SizedBox(width: _columnGap),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${bnNumber(roadmap.totals.percent.round(), locale: loc.localeName)}%',
              style: _style(56, _Ink.gold, FontWeight.w700),
            ),
            if (updated != null)
              Text(
                loc.memberRoadmapLastUpdated(bnDate(updated, locale: loc.localeName)),
                style: _style(20, _Ink.track),
              ),
          ],
        ),
      ]),
    );
  }
}

class _TimeframeColumn extends StatelessWidget {
  const _TimeframeColumn({required this.timeframe});

  final RoadmapTimeframe timeframe;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isBn = loc.localeName == 'bn';
    final progress = timeframe.progress;
    String number(num value) => bnNumber(value, locale: loc.localeName);
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isBn ? timeframe.windowBn : timeframe.windowEn,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _style(30, _Ink.maroon, FontWeight.w700),
          ),
          Text(
            isBn ? timeframe.nameBn : timeframe.nameEn,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _style(20, _Ink.textSoft),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (progress.percent / 100).clamp(0, 1).toDouble(),
            minHeight: 12,
            color: _Ink.greenSoft,
            backgroundColor: _Ink.track,
            borderRadius: BorderRadius.circular(6),
          ),
          const SizedBox(height: 10),
          Text(
            loc.memberRoadmapProgressShort(
                number(progress.done), number(progress.total), number(progress.percent.round())),
            style: _style(20, _Ink.green, FontWeight.w700),
          ),
          const SizedBox(height: 18),
          Expanded(child: _Items(items: timeframe.items)),
        ],
      ),
    );
  }
}

/// As many plans as fit, then how many more there are.
class _Items extends StatelessWidget {
  const _Items({required this.items});

  final List<RoadmapItem> items;

  static TextStyle _textStyle(RoadmapItem item) =>
      _style(21, item.status == RoadmapStatus.done ? _Ink.textSoft : _Ink.text);

  int _fitting(BuildContext context, BoxConstraints box) {
    final base = DefaultTextStyle.of(context).style;
    var used = 0.0;
    for (final (i, item) in items.indexed) {
      final painter = TextPainter(
        text: TextSpan(text: item.text, style: base.merge(_textStyle(item))),
        textDirection: TextDirection.ltr,
        maxLines: 2,
        ellipsis: '…',
      )..layout(maxWidth: box.maxWidth - _markerSpace);
      used += painter.height + _itemGap;
      painter.dispose();
      if (used > box.maxHeight - _moreHeight) return i;
    }
    return items.length;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return LayoutBuilder(builder: (context, box) {
      final count = _fitting(context, box);
      final hidden = items.length - count;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in items.take(count))
            Padding(
              padding: const EdgeInsets.only(bottom: _itemGap),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                  width: _markerSpace,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Align(alignment: Alignment.topLeft, child: _marker(item.status)),
                  ),
                ),
                Expanded(
                  child: Text(item.text, maxLines: 2, overflow: TextOverflow.ellipsis, style: _textStyle(item)),
                ),
              ]),
            ),
          if (hidden > 0)
            Text(
              loc.memberRoadmapImageMore(bnNumber(hidden, locale: loc.localeName)),
              style: _style(19, _Ink.goldText, FontWeight.w600),
            ),
        ],
      );
    });
  }

  Widget _marker(RoadmapStatus status) => switch (status) {
        RoadmapStatus.done => const Icon(Icons.check_circle, size: 21, color: _Ink.greenSoft),
        RoadmapStatus.inProgress => const Icon(Icons.radio_button_checked, size: 21, color: _Ink.gold),
        _ => const Icon(Icons.radio_button_unchecked, size: 21, color: _Ink.track),
      };
}
