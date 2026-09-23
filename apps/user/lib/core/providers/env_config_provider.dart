import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/env_config.dart';

final envConfigProvider = Provider<EnvConfig>((ref) {
  return EnvConfig.fromDartDefines();
});
