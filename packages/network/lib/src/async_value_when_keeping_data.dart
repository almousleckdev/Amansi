import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_error_kind.dart';
import 'api_exception.dart';

extension AsyncValueWhenKeepingData<T> on AsyncValue<T> {
  bool get _needsSignIn {
    final failure = error;
    return failure is ApiException && failure.kind == ApiErrorKind.sessionExpired;
  }

  R whenKeepingData<R>({
    required R Function(T data) data,
    required R Function(Object error, StackTrace stackTrace) error,
    required R Function() loading,
  }) => when(skipLoadingOnReload: true, skipError: !_needsSignIn, data: data, error: error, loading: loading);
}
