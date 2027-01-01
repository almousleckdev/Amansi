import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api_exception.dart';

abstract class RefreshableController<T> extends AutoDisposeAsyncNotifier<T> {
  int _changes = 0;

  Future<T> load();

  @override
  Future<T> build() {
    _changes++;
    return load();
  }

  Future<void> refresh() async {
    final link = ref.keepAlive();
    final changesBefore = _changes;
    try {
      final latest = await load();
      if (changesBefore == _changes) state = AsyncData(latest);
    } finally {
      link.close();
    }
  }

  Future<bool> refreshQuietly() async {
    try {
      await refresh();
      return true;
    } on ApiException {
      return false;
    }
  }

  Future<void> change(Future<void> Function() send, T Function(T current) apply) async {
    final link = ref.keepAlive();
    try {
      await send();
      _changes++;
      if (state.valueOrNull case final current?) state = AsyncData(apply(current));
    } finally {
      link.close();
    }
  }

  Future<void> changeAtOnce(T Function(T current) apply, Future<void> Function() send) async {
    final before = state.valueOrNull;
    if (before == null) return;
    final link = ref.keepAlive();
    _changes++;
    state = AsyncData(apply(before));
    try {
      await send();
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    } finally {
      link.close();
    }
  }

  Future<void> changeAndReload(Future<void> Function() send) async {
    final link = ref.keepAlive();
    try {
      await send();
    } finally {
      _changes++;
      if (!await refreshQuietly()) ref.invalidateSelf();
      link.close();
    }
  }
}
