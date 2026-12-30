import 'team_role.dart';

class TeamMember {
  const TeamMember({required this.id, required this.phoneNumber, required this.role, required this.active});

  factory TeamMember.fromJson(Map<String, dynamic> json) => TeamMember(
    id: json['id'] as String,
    phoneNumber: json['phoneNumber'] as String,
    role: TeamRole.fromApi(json['role'] as String),
    active: json['active'] as bool,
  );

  final String id;
  final String phoneNumber;
  final TeamRole role;
  final bool active;
}
