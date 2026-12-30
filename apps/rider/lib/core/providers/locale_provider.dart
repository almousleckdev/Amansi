import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final localeProvider = AsyncNotifierProvider<LanguageNotifier, Locale>(
  () => LanguageNotifier(storageKey: 'amansi.driver.locale'),
);
