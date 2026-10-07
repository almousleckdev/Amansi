
enum BookingStatus {
  pending('PENDING'),
  accepted('ACCEPTED'),
  declined('DECLINED'),
  cancelled('CANCELLED');

  const BookingStatus(this.apiValue);

  final String apiValue;

  bool get isOpen => this == pending || this == accepted;

  static BookingStatus parse(String value) => values.firstWhere((status) => status.apiValue == value);
}
