import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/team_member.dart';
import 'team_controller.dart';

final teamProvider = AsyncNotifierProvider.autoDispose<TeamController, List<TeamMember>>(TeamController.new);
