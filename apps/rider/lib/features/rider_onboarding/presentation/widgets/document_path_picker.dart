import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

class DocumentPathPicker {
  const DocumentPathPicker();

  Future<String?> pick(BuildContext context) async {
    final source = await showAmansiDocumentActionSheet(context);
    if (source == null) return null;
    if (source == DocumentAction.pdf) {
      const pdf = XTypeGroup(
        label: 'PDF',
        extensions: ['pdf'],
        mimeTypes: ['application/pdf'],
        uniformTypeIdentifiers: ['com.adobe.pdf'],
      );
      final file = await openFile(acceptedTypeGroups: [pdf]);
      return file?.path;
    }
    final image = await ImagePicker().pickImage(
      source: source == DocumentAction.camera ? ImageSource.camera : ImageSource.gallery,
    );
    return image?.path;
  }
}
