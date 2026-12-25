import 'dart:math' as math;

import 'package:flutter/material.dart';

class TrendSeries {
  const TrendSeries({
    required this.label,
    required this.color,
    required this.values,
    this.dashed = false,
  });

  final String label;
  final Color color;
  final List<num> values;

  /// A second cue besides colour.
  final bool dashed;
}

const _targetSteps = 3;

/// Round axis values that cover [min]..[max] and always include zero.
List<num> axisTicks(num min, num max) {
  final low = math.min(min, 0);
  final high = math.max(max, 0);
  if (low == high) return const [0, 1];
  final raw = (high - low) / _targetSteps;
  final magnitude = math.pow(10, (math.log(raw) / math.ln10).floor());
  final step = magnitude * const [1, 2, 5, 10].firstWhere((f) => f * magnitude >= raw, orElse: () => 10);
  return [
    for (var i = (low / step).floor(); i <= (high / step).ceil(); i++) i * step,
  ];
}

/// Line chart over time. The readout above the plot doubles as the legend: it
/// lists every series at the chosen point (the latest one at first). Tap or
/// drag across the plot to choose another point.
class TrendChart extends StatefulWidget {
  const TrendChart({
    super.key,
    required this.pointLabels,
    required this.series,
    required this.formatValue,
    this.formatAxis,
    this.height = 200,
  });

  final List<String> pointLabels;
  final List<TrendSeries> series;
  final String Function(num value) formatValue;

  /// Shorter form for the axis; defaults to [formatValue].
  final String Function(num value)? formatAxis;
  final double height;

  @override
  State<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<TrendChart> {
  int? _picked;

  int get _count => widget.pointLabels.length;
  int get _selected => (_picked ?? _count - 1).clamp(0, _count - 1);

  String get _description => [
        for (var i = 0; i < _count; i++)
          '${widget.pointLabels[i]}: '
              '${widget.series.map((s) => '${s.label} ${widget.formatValue(s.values[i])}').join(', ')}',
      ].join('. ');

  @override
  Widget build(BuildContext context) {
    if (_count == 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.pointLabels[_selected], style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            for (final s in widget.series)
              _Readout(series: s, value: widget.formatValue(s.values[_selected])),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          label: _description,
          child: LayoutBuilder(builder: (context, box) => _plot(context, box.maxWidth)),
        ),
      ],
    );
  }

  Widget _plot(BuildContext context, double width) {
    final theme = Theme.of(context);
    final painter = _TrendPainter(
      pointLabels: widget.pointLabels,
      series: widget.series,
      selected: _selected,
      formatAxis: widget.formatAxis ?? widget.formatValue,
      labelStyle: (theme.textTheme.bodySmall ?? const TextStyle(fontSize: 12))
          .copyWith(color: theme.colorScheme.onSurfaceVariant),
      scaler: MediaQuery.textScalerOf(context),
      gridColor: theme.colorScheme.outlineVariant,
      axisColor: theme.colorScheme.outline,
      surface: theme.cardTheme.color ?? theme.colorScheme.surface,
    );
    void pick(double dx) => setState(() => _picked = painter.indexAt(dx, width));
    return GestureDetector(
      key: const Key('trendPlot'),
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapDown: (d) => pick(d.localPosition.dx),
      onHorizontalDragUpdate: (d) => pick(d.localPosition.dx),
      child: CustomPaint(size: Size(width, widget.height), painter: painter),
    );
  }
}

class _Readout extends StatelessWidget {
  const _Readout({required this.series, required this.value});

  final TrendSeries series;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(size: const Size(18, 2), painter: _KeyPainter(series)),
        const SizedBox(width: 6),
        Flexible(child: Text(series.label, style: text.bodySmall)),
        const SizedBox(width: 6),
        Text(value, style: text.labelLarge),
      ],
    );
  }
}

Paint _linePaint(Color color) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = 2
  ..strokeJoin = StrokeJoin.round
  ..strokeCap = StrokeCap.round;

void _drawLine(Canvas canvas, Path path, TrendSeries series) {
  final paint = _linePaint(series.color);
  if (!series.dashed) {
    canvas.drawPath(path, paint);
    return;
  }
  const dash = 5.0;
  const gap = 5.0;
  for (final metric in path.computeMetrics()) {
    for (var at = 0.0; at < metric.length; at += dash + gap) {
      canvas.drawPath(metric.extractPath(at, at + dash), paint);
    }
  }
}

class _KeyPainter extends CustomPainter {
  const _KeyPainter(this.series);

  final TrendSeries series;

  @override
  void paint(Canvas canvas, Size size) => _drawLine(
        canvas,
        Path()
          ..moveTo(0, size.height / 2)
          ..lineTo(size.width, size.height / 2),
        series,
      );

  @override
  bool shouldRepaint(_KeyPainter old) =>
      old.series.color != series.color || old.series.dashed != series.dashed;
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.pointLabels,
    required this.series,
    required this.selected,
    required this.formatAxis,
    required this.labelStyle,
    required this.scaler,
    required this.gridColor,
    required this.axisColor,
    required this.surface,
  }) {
    final all = [for (final s in series) ...s.values];
    ticks = axisTicks(all.fold(0, math.min), all.fold(0, math.max));
    _tickText = [for (final t in ticks) _text(formatAxis(t))];
    _plotLeft = _tickText.map((t) => t.width).reduce(math.max) + 8;
  }

  static const _edge = 8.0;

  final List<String> pointLabels;
  final List<TrendSeries> series;
  final int selected;
  final String Function(num) formatAxis;
  final TextStyle labelStyle;
  final TextScaler scaler;
  final Color gridColor;
  final Color axisColor;
  final Color surface;

  late final List<num> ticks;
  late final List<TextPainter> _tickText;
  late final double _plotLeft;

  TextPainter _text(String value) => TextPainter(
        text: TextSpan(text: value, style: labelStyle),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1,
      )..layout();

  double _x(int index, double width) {
    final left = _plotLeft + _edge;
    final right = width - _edge;
    if (pointLabels.length == 1) return (left + right) / 2;
    return left + (right - left) * index / (pointLabels.length - 1);
  }

  int indexAt(double dx, double width) {
    if (pointLabels.length < 2) return 0;
    final step = _x(1, width) - _x(0, width);
    if (step <= 0) return 0;
    return ((dx - _x(0, width)) / step).round().clamp(0, pointLabels.length - 1);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final labelHeight = _tickText.first.height;
    final top = labelHeight / 2;
    final bottom = size.height - labelHeight - 6;
    double y(num value) =>
        bottom - (bottom - top) * (value - ticks.first) / (ticks.last - ticks.first);

    for (var i = 0; i < ticks.length; i++) {
      final ty = y(ticks[i]);
      canvas.drawLine(
        Offset(_plotLeft, ty),
        Offset(size.width, ty),
        Paint()
          ..color = ticks[i] == 0 ? axisColor : gridColor
          ..strokeWidth = 1,
      );
      final text = _tickText[i];
      text.paint(canvas, Offset(_plotLeft - 8 - text.width, ty - text.height / 2));
    }
    _paintPointLabels(canvas, size, bottom + 6);

    final sx = _x(selected, size.width);
    canvas.drawLine(Offset(sx, top), Offset(sx, bottom), Paint()..color = axisColor);

    for (final s in series) {
      final path = Path();
      for (var i = 0; i < s.values.length; i++) {
        final point = Offset(_x(i, size.width), y(s.values[i]));
        i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
      }
      _drawLine(canvas, path, s);
    }
    for (final s in series) {
      final center = Offset(sx, y(s.values[selected]));
      canvas.drawCircle(center, 6, Paint()..color = surface);
      canvas.drawCircle(center, 4, Paint()..color = s.color);
    }
  }

  /// Labels from the latest point backwards, skipping those without room.
  void _paintPointLabels(Canvas canvas, Size size, double top) {
    var free = size.width;
    for (var i = pointLabels.length - 1; i >= 0; i--) {
      final text = _text(pointLabels[i]);
      final left = (_x(i, size.width) - text.width / 2)
          .clamp(0.0, math.max(0.0, size.width - text.width))
          .toDouble();
      if (left + text.width > free) continue;
      text.paint(canvas, Offset(left, top));
      free = left - 12;
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) => true;
}
