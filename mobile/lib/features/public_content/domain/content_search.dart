/// True when every word of [query] appears somewhere in [fields], ignoring
/// case. An empty query matches everything (Angular `content-search.ts`).
bool matchesQuery(String query, List<String?> fields) {
  final words = query.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final text = fields.whereType<String>().join(' ').toLowerCase();
  return words.every(text.contains);
}
