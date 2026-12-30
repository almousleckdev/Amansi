import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:flutter/widgets.dart';

class FixedDocumentPicker extends DocumentPathPicker {
  const FixedDocumentPicker();

  @override
  Future<String?> pick(BuildContext context, {bool allowPdf = true}) async => '/tmp/new-photo.jpg';
}
