import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NumberListController extends PagedListController<int> {
  static const _pages = [
    ApiPage(items: [1, 2], page: 0, size: 2, total: 4),
    ApiPage(items: [2, 3], page: 1, size: 2, total: 4),
  ];

  bool failing = false;

  @override
  Future<ApiPage<int>> loadPage(int page) async {
    if (failing) throw const ApiException(kind: ApiErrorKind.network);
    return _pages[page];
  }

  @override
  Object idOf(int item) => item;
}

final numberListProvider = AsyncNotifierProvider.autoDispose<NumberListController, PagedList<int>>(
  NumberListController.new,
);
