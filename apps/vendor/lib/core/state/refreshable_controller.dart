import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class RefreshableController<T> extends AutoDisposeAsyncNotifier<T> {
  int _changes = 0;

  Future<T> load();

  @override
  Future<T> build() => load();

  Future<bool> refreshQuietly() async {
    final link = ref.keepAlive();
    final changesBefore = _changes;
    try {
      final latest = await load();
      if (changesBefore == _changes) state = AsyncData(latest);
      return true;
    } on ApiException {
      return false;
    } finally {
      link.close();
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
