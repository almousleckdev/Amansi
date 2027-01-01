enum FeedbackKind {
  issue('ISSUE'),
  improvement('IMPROVEMENT'),
  review('REVIEW');

  const FeedbackKind(this.apiValue);

  final String apiValue;
}
