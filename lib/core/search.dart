/// Filters [items] to those containing every word of [query] in any order,
/// ignoring case. Items that start with the query come first.
List<T> searchItems<T>(
  List<T> items,
  String query, {
  required String Function(T item) textOf,
}) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return items;

  final words = needle.split(RegExp(r'\s+'));
  final starting = <T>[];
  final containing = <T>[];
  for (final item in items) {
    final text = textOf(item).toLowerCase();
    if (!words.every(text.contains)) continue;
    (text.startsWith(needle) ? starting : containing).add(item);
  }
  return [...starting, ...containing];
}
