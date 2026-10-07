import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

class DocumentPathPicker {
  const DocumentPathPicker();

  Future<String?> pick(BuildContext context) async {
    final source = await showAmansiDocumentActionSheet(context);
    if (source == null) return null;
    if (source == DocumentAction.pdf) {
      final result = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
      return result?.files.single.path;
    }
    final image = await ImagePicker().pickImage(
      source: source == DocumentAction.camera ? ImageSource.camera : ImageSource.gallery,
    );
    return image?.path;
  }
}
