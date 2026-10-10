import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_role.dart';

final chatSelfRoleProvider = Provider<ChatRole>(
  (ref) => throw UnimplementedError('chatSelfRoleProvider must be overridden'),
);
