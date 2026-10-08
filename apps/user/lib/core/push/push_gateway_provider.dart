import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final pushGatewayProvider = Provider<PushGateway>((ref) => FirebasePushGateway());
