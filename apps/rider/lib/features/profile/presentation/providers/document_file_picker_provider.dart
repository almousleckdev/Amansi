import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../rider_onboarding/presentation/widgets/document_path_picker.dart';

typedef DocumentFilePicker = Future<String?> Function(BuildContext context);

final documentFilePickerProvider = Provider<DocumentFilePicker>((ref) => const DocumentPathPicker().pick);
