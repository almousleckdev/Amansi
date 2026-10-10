import 'document_state.dart';

class DriverDocumentDto {
  const DriverDocumentDto({
    required this.type,
    required this.uploaded,
    required this.renewable,
    required this.state,
    this.expiresOn,
  });

  factory DriverDocumentDto.fromJson(Map<String, dynamic> json) => DriverDocumentDto(
    type: json['type'] as String,
    uploaded: json['uploaded'] as bool,
    renewable: json['renewable'] as bool,
    state: DocumentState.parse(json['status'] as String),
    expiresOn: json['expiresOn'] == null ? null : DateTime.parse(json['expiresOn'] as String),
  );

  final String type;
  final bool uploaded;
  final bool renewable;
  final DocumentState state;
  final DateTime? expiresOn;
}
