import '../models/call_api_exception.dart';

const _attempts = 3;
const _pause = Duration(seconds: 1);

Future<T> callAttempts<T>(Future<T> Function() request, {required bool Function() until}) async {
  for (var attempt = 1; ; attempt++) {
    try {
      return await request();
    } on CallApiException catch (failure) {
      if (!failure.isTemporary || attempt == _attempts || until()) rethrow;
    }
    await Future<void>.delayed(_pause);
  }
}
