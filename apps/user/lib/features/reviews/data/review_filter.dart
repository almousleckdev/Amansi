
enum ReviewFilter {
  all('ALL'),
  recent('RECENT'),
  positive('POSITIVE'),
  negative('NEGATIVE');

  const ReviewFilter(this.apiValue);

  final String apiValue;
}
