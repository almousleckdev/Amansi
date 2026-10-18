import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/background_tracking_notice.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../settings/presentation/providers/locale_controller.dart';

final backgroundTrackingNoticeProvider = Provider<BackgroundTrackingNotice>((ref) {
  final locale = ref.watch(localeProvider).valueOrNull ?? LocaleController.defaultLocale;
  final strings = lookupAppLocalizations(locale);
  return BackgroundTrackingNotice(title: strings.trackingNoticeTitle, text: strings.trackingNoticeText);
});
