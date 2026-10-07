import '../../../../core/network/api_exception.dart';

class ApplicationCorrectionState {
  const ApplicationCorrectionState({
    this.uploadedUrls = const {},
    this.uploadingDocument,
    this.saving = false,
    this.resubmitted = false,
    this.error,
  });

  final Map<String, String> uploadedUrls;
  final String? uploadingDocument;
  final bool saving;
  final bool resubmitted;
  final ApiException? error;

  bool get busy => saving || uploadingDocument != null;

  ApplicationCorrectionState copyWith({
    Map<String, String>? uploadedUrls,
    String? uploadingDocument,
    bool clearUploading = false,
    bool? saving,
    bool? resubmitted,
    ApiException? error,
    bool clearError = false,
  }) {
    return ApplicationCorrectionState(
      uploadedUrls: uploadedUrls ?? this.uploadedUrls,
      uploadingDocument: clearUploading ? null : (uploadingDocument ?? this.uploadingDocument),
      saving: saving ?? this.saving,
      resubmitted: resubmitted ?? this.resubmitted,
      error: clearError ? null : (error ?? this.error),
    );
  }
}
