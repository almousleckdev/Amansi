import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amansi_env_config/amansi_env_config.dart';

final envConfigProvider = Provider<EnvConfig>((ref) {
  return EnvConfig.fromDartDefines();
});
