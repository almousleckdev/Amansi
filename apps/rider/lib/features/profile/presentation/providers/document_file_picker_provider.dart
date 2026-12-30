import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef DocumentFilePicker = Future<String?> Function(BuildContext context);

final documentFilePickerProvider = Provider<DocumentFilePicker>((ref) => const DocumentPathPicker().pick);
