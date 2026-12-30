String shortRestaurantName(String name) {
  const longestShown = 12;
  const shortestKept = 5;
  final trimmed = name.trim();
  if (trimmed.length <= longestShown) return trimmed;
  final kept = StringBuffer();
  for (final word in trimmed.split(RegExp(r'\s+'))) {
    if (kept.isNotEmpty) kept.write(' ');
    kept.write(word);
    if (kept.length >= shortestKept) break;
  }
  return kept.length == trimmed.length ? trimmed : '$kept…';
}
