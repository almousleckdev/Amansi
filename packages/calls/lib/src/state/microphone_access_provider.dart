import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/microphone_access.dart';

final microphoneAccessProvider = Provider<MicrophoneAccess>(
  (ref) => throw UnimplementedError('microphoneAccessProvider must be overridden'),
);
