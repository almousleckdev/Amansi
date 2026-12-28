import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_error_kind.dart';
import '../network/api_exception.dart';

extension AsyncValueWhenKeepingData<T> on AsyncValue<T> {
  bool get _needsSignIn {
    final failure = error;
    return failure is ApiException && failure.kind == ApiErrorKind.sessionExpired;
  }

  Widget whenKeepingData({
    required Widget Function(T data) data,
    required Widget Function(Object error, StackTrace stackTrace) error,
    required Widget Function() loading,
  }) => when(skipLoadingOnReload: true, skipError: !_needsSignIn, data: data, error: error, loading: loading);
}
