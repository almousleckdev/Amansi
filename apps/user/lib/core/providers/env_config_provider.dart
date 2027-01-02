import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/customer_env_config.dart';

final envConfigProvider = Provider<CustomerEnvConfig>((ref) {
  return CustomerEnvConfig.fromDartDefines();
});
