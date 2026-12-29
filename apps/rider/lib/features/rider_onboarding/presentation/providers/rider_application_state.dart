import '../../../../core/network/api_exception.dart';

class RiderApplicationState {
  const RiderApplicationState({this.uploadedUrls = const {}, this.uploadingDocument, this.saving = false, this.error});

  final Map<String, String> uploadedUrls;
  final String? uploadingDocument;
  final bool saving;
  final ApiException? error;

  bool get busy => saving || uploadingDocument != null;

  RiderApplicationState copyWith({
    Map<String, String>? uploadedUrls,
    String? uploadingDocument,
    bool clearUploading = false,
    bool? saving,
    ApiException? error,
    bool clearError = false,
  }) {
    return RiderApplicationState(
      uploadedUrls: uploadedUrls ?? this.uploadedUrls,
      uploadingDocument: clearUploading ? null : (uploadingDocument ?? this.uploadingDocument),
      saving: saving ?? this.saving,
      error: clearError ? null : (error ?? this.error),
    );
  }
}
