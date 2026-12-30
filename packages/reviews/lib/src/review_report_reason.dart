enum ReviewReportReason {
  spam('SPAM'),
  offensive('OFFENSIVE'),
  fake('FAKE'),
  privacy('PRIVACY'),
  other('OTHER');

  const ReviewReportReason(this.apiValue);

  final String apiValue;
}
