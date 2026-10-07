import 'package:flutter/widgets.dart';
import 'package:rider_app/features/rider_onboarding/presentation/widgets/document_path_picker.dart';

class FixedDocumentPicker extends DocumentPathPicker {
  const FixedDocumentPicker();

  @override
  Future<String?> pick(BuildContext context) async => '/tmp/new-photo.jpg';
}
