import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'number_list_controller.dart';

void main() {
  late ProviderContainer container;
  late NumberListController list;

  setUp(() async {
    container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(numberListProvider, (_, _) {});
    await container.read(numberListProvider.future);
    list = container.read(numberListProvider.notifier);
  });

  PagedList<int> shown() => container.read(numberListProvider).requireValue;

  test('adds the next page without repeating an item', () async {
    expect(await list.loadMore(), isTrue);

    expect(shown().items, [1, 2, 3]);
    expect(shown().hasMore, isFalse);
  });

  test('says when the next page could not be loaded, and keeps the list', () async {
    list.failing = true;

    expect(await list.loadMore(), isFalse);
    expect(shown().items, [1, 2]);
    expect((shown().loadingMore, shown().hasMore), (false, true));
  });

  test('a change shown at once is taken back when the server refuses it', () async {
    final change = list.changeAtOnce(
      (current) => current.without((item) => item == 1),
      () async => throw const ApiException(kind: ApiErrorKind.network),
    );

    expect(shown().items, [2]);
    await expectLater(change, throwsA(isA<ApiException>()));
    expect(shown().items, [1, 2]);
  });
}
