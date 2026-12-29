import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_push_gateway.dart';
import 'push_gateway.dart';

final pushGatewayProvider = Provider<PushGateway>((ref) => FirebasePushGateway());
