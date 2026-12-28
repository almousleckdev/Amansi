import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/background_tracking_notice.dart';
import '../../../../core/location/tracking_mode.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../settings/presentation/providers/locale_controller.dart';

final backgroundTrackingNoticeProvider = Provider.family<BackgroundTrackingNotice, TrackingMode>((ref, mode) {
  final locale = ref.watch(localeProvider).valueOrNull ?? LocaleController.defaultLocale;
  final strings = lookupAppLocalizations(locale);
  return switch (mode) {
    TrackingMode.idle => BackgroundTrackingNotice(title: strings.onlineNoticeTitle, text: strings.onlineNoticeText),
    TrackingMode.delivery => BackgroundTrackingNotice(
      title: strings.trackingNoticeTitle,
      text: strings.trackingNoticeText,
    ),
  };
});
