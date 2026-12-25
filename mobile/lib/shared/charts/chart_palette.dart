import 'package:flutter/material.dart';

/// Chart colours that stay apart for colour-blind readers. The theme's own
/// success/danger/gold tones do not, so charts must not use those for series.
/// Text next to a mark stays in the normal text colour.
class ChartPalette {
  const ChartPalette._({
    required this.income,
    required this.expense,
    required this.net,
    required this.categories,
    required this.other,
  });

  final Color income;
  final Color expense;
  final Color net;

  /// Fixed order, never repeated; anything beyond goes into [other].
  final List<Color> categories;
  final Color other;

  static const _light = ChartPalette._(
    income: Color(0xFF1AA179),
    expense: Color(0xFFB71C1C),
    net: Color(0xFF6A4CE2),
    categories: [
      Color(0xFF257DE0), Color(0xFFF47230), Color(0xFF00B894),
      Color(0xFFF2A600), Color(0xFFEE7FAC), Color(0xFF008A17),
    ],
    other: Color(0xFF8A8F8C),
  );

  static const _dark = ChartPalette._(
    income: Color(0xFF1FAE85),
    expense: Color(0xFFC93A3A),
    net: Color(0xFF9887EF),
    categories: [
      Color(0xFF338CED), Color(0xFFE76624), Color(0xFF00A888),
      Color(0xFFD28E05), Color(0xFFE24D8B), Color(0xFF0AAC23),
    ],
    other: Color(0xFF8A8F8C),
  );

  static ChartPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _dark : _light;
}
