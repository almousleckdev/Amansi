const _notes = [1000, 5000, 10000];

List<int> cashSuggestions(int due) => [
  due,
  ...{for (final note in _notes) (due / note).ceil() * note}.where((given) => given > due),
];
