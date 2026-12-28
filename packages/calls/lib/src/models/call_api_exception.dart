import 'call_problem.dart';

class CallApiException implements Exception {
  const CallApiException({required this.status, this.code});

  static const networkStatus = 0;

  final int status;
  final String? code;

  bool get isTemporary => status == networkStatus || (status >= 500 && status != 503);

  bool get isRefused => const {400, 401, 403, 404}.contains(status);

  bool get isGone => status == 404;

  CallProblem get problem => switch (code) {
    'CALL_BUSY' => CallProblem.busy,
    'CALL_NOT_SUPPORTED' => CallProblem.notSupported,
    'CALLS_UNAVAILABLE' => CallProblem.unavailable,
    _ => switch (status) {
      networkStatus => CallProblem.network,
      429 => CallProblem.tooMany,
      503 => CallProblem.unavailable,
      >= 500 => CallProblem.network,
      _ => CallProblem.notAllowed,
    },
  };

  @override
  String toString() => 'CallApiException(status: $status, code: $code)';
}
