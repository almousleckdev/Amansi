class ReorderResult {
  const ReorderResult({required this.added, required this.skipped});

  final int added;
  final int skipped;

  bool get isComplete => skipped == 0 && added > 0;
}
