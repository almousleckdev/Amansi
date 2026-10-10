import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/camera_invitation_scanner.dart';
import 'invitation_scanner_builder.dart';

final invitationScannerBuilderProvider = Provider<InvitationScannerBuilder>(
  (ref) =>
      (context, onCode, onUnavailable) => CameraInvitationScanner(onCode: onCode, onUnavailable: onUnavailable),
);
