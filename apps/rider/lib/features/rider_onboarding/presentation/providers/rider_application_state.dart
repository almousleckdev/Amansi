import '../../../../core/network/api_exception.dart';

class RiderApplicationState {
  const RiderApplicationState({
    this.uploadedUrls = const {},
    this.pickedPaths = const {},
    this.uploadingDocument,
    this.saving = false,
    this.error,
  });

  final Map<String, String> uploadedUrls;
  final Map<String, String> pickedPaths;
  final String? uploadingDocument;
  final bool saving;
  final ApiException? error;

  bool get busy => saving || uploadingDocument != null;

  RiderApplicationState copyWith({
    Map<String, String>? uploadedUrls,
    Map<String, String>? pickedPaths,
    String? uploadingDocument,
    bool clearUploading = false,
    bool? saving,
    ApiException? error,
    bool clearError = false,
  }) {
    return RiderApplicationState(
      uploadedUrls: uploadedUrls ?? this.uploadedUrls,
      pickedPaths: pickedPaths ?? this.pickedPaths,
      uploadingDocument: clearUploading ? null : (uploadingDocument ?? this.uploadingDocument),
      saving: saving ?? this.saving,
      error: clearError ? null : (error ?? this.error),
    );
  }
}
