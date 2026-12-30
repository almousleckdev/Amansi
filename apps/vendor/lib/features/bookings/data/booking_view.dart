enum BookingView {
  requests('REQUESTS'),
  upcoming('UPCOMING'),
  history('HISTORY');

  const BookingView(this.apiName);

  final String apiName;
}
