import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/background_tracking_notice.dart';
import '../../../../core/location/tracking_mode.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/providers/locale_provider.dart';

final backgroundTrackingNoticeProvider = Provider.family<BackgroundTrackingNotice, TrackingMode>((ref, mode) {
  final locale = AppLanguage.of(ref.watch(localeProvider).valueOrNull).locale;
  final strings = lookupAppLocalizations(locale);
  return switch (mode) {
    TrackingMode.idle => BackgroundTrackingNotice(title: strings.onlineNoticeTitle, text: strings.onlineNoticeText),
    TrackingMode.delivery => BackgroundTrackingNotice(
      title: strings.trackingNoticeTitle,
      text: strings.trackingNoticeText,
    ),
  };
});
