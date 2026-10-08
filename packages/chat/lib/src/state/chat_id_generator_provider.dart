import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'chat_id_generator.dart';

final chatIdGeneratorProvider = Provider<ChatIdGenerator>((ref) => ChatIdGenerator());
