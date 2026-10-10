import '../../data/attach_result_dto.dart';

class AttachOutcome {
  const AttachOutcome.joined(AttachResultDto this.result) : error = null;

  const AttachOutcome.refused(String this.error) : result = null;

  final AttachResultDto? result;
  final String? error;

  bool get succeeded => result != null;
}
