import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/camera_code_scanner.dart';
import 'code_scanner_builder.dart';

final codeScannerBuilderProvider = Provider<CodeScannerBuilder>(
  (ref) =>
      ({required onCode, required onUnavailable, required hasRead}) =>
          CameraCodeScanner(onCode: onCode, onUnavailable: onUnavailable, hasRead: hasRead),
);
