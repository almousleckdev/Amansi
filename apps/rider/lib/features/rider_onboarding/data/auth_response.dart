
class AuthResponse {
  final bool approved;
  final String? accessToken;
  final String? refreshToken;
  final String? statusToken;
  final String? status;
  final bool onboardingCompleted;
  final String? statusReason;
  final bool canResubmit;

  AuthResponse({
    required this.approved,
    this.accessToken,
    this.refreshToken,
    this.statusToken,
    this.status,
    this.onboardingCompleted = false,
    this.statusReason,
    this.canResubmit = false,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      approved: json['approved'] as bool,
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
      statusToken: json['statusToken'] as String?,
      status: json['status'] as String?,
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      statusReason: json['statusReason'] as String?,
      canResubmit: json['canResubmit'] as bool? ?? false,
    );
  }
}
