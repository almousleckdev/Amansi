class RealtimeTicketException implements Exception {
  const RealtimeTicketException({required this.unauthorized});

  final bool unauthorized;

  @override
  String toString() => 'RealtimeTicketException(unauthorized: $unauthorized)';
}
