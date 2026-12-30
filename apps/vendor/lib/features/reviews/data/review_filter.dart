enum ReviewFilter {
  all(null),
  unanswered(false),
  answered(true);

  const ReviewFilter(this.isAnswered);

  final bool? isAnswered;
}
