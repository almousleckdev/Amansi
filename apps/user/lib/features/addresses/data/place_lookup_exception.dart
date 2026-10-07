
class PlaceLookupException implements Exception {
  const PlaceLookupException(this.message);

  final String message;

  @override
  String toString() => 'PlaceLookupException($message)';
}
