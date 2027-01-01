import 'dart:async';
import 'dart:convert';

import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/promotion_details.dart';
import '../../data/promotion_preview.dart';

class PromotionPreviewController extends AutoDisposeNotifier<AsyncValue<PromotionPreview?>> {
  static const _pause = Duration(milliseconds: 400);

  Timer? _waiting;
  String? _question;

  @override
  AsyncValue<PromotionPreview?> build() {
    ref.onDispose(() {
      _waiting?.cancel();
      _question = null;
    });
    return const AsyncData(null);
  }

  void show(PromotionDetails? details) {
    final question = details == null ? null : jsonEncode([details.terms.toJson(), details.selection.toJson()]);
    if (question == _question) return;
    _question = question;
    _waiting?.cancel();
    if (details == null) {
      state = const AsyncData(null);
      return;
    }
    state = const AsyncLoading();
    _waiting = Timer(_pause, () => unawaited(_ask(details, question)));
  }

  Future<void> _ask(PromotionDetails details, String? question) async {
    AsyncValue<PromotionPreview?> answer;
    try {
      answer = AsyncData(await ref.read(offerRepositoryProvider).preview(details));
    } on ApiException catch (failure, trace) {
      answer = AsyncError(failure, trace);
    }
    if (question == _question) state = answer;
  }
}
