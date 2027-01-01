import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/promotion_preview.dart';
import 'promotion_preview_controller.dart';

final promotionPreviewProvider =
    NotifierProvider.autoDispose<PromotionPreviewController, AsyncValue<PromotionPreview?>>(
      PromotionPreviewController.new,
    );
