import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'session_restarter.dart';

final SessionRestarter appSessionRestarter = SessionRestarter();

final sessionRestarterProvider = Provider<SessionRestarter>((ref) => appSessionRestarter);
