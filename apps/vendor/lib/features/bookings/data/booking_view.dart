enum BookingView {
  requests('REQUESTS'),
  history('HISTORY');

  const BookingView(this.apiName);

  final String apiName;
}
