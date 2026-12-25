import 'dart:math' as math;

import 'package:flutter/material.dart';

class DonutSlice {
  const DonutSlice({
    required this.label,
    required this.value,
    required this.color,
    required this.valueText,
    required this.shareText,
  });

  final String label;
  final num value;
  final Color color;
  final String valueText;
  final String shareText;
}

/// Shares of a whole. Every slice is also listed with its amount and share, so
/// nothing depends on telling colours apart.
class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.slices,
    required this.centerTitle,
    required this.centerValue,
  });

  final List<DonutSlice> slices;
  final String centerTitle;
  final String centerValue;

  static const _size = 180.0;
  static const _sideBySideWidth = 480.0;

  @override
  Widget build(BuildContext context) {
    final ring = Center(child: _ring(context));
    final list = Column(children: [for (final s in slices) _SliceRow(slice: s)]);
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < _sideBySideWidth
          ? Column(children: [ring, const SizedBox(height: 12), list])
          : Row(children: [ring, const SizedBox(width: 24), Expanded(child: list)]),
    );
  }

  Widget _ring(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox.square(
      dimension: _size,
      child: CustomPaint(
        painter: _RingPainter(slices),
        child: Padding(
          padding: const EdgeInsets.all(_RingPainter.thickness + 10),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(centerTitle, style: text.bodySmall),
                Text(centerValue, style: text.titleMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SliceRow extends StatelessWidget {
  const _SliceRow({required this.slice});

  final DonutSlice slice;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: slice.color, borderRadius: BorderRadius.circular(3)),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(slice.label, style: text.bodyMedium)),
            const SizedBox(width: 8),
            Text(slice.valueText, style: text.labelLarge),
            const SizedBox(width: 8),
            Text(slice.shareText, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.slices);

  static const thickness = 24.0;
  static const _gap = 2.0;

  final List<DonutSlice> slices;

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold<num>(0, (sum, s) => sum + s.value);
    if (total <= 0) return;
    final radius = (size.shortestSide - thickness) / 2;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: radius);
    final gap = slices.length > 1 ? _gap / radius : 0.0;
    var start = -math.pi / 2;
    for (final slice in slices) {
      final sweep = 2 * math.pi * slice.value / total;
      canvas.drawArc(
        rect,
        start + gap / 2,
        math.max(sweep - gap, 0.01),
        false,
        Paint()
          ..color = slice.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = thickness,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.slices != slices;
}
