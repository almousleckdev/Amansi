import 'chat_role.dart';

class ChatCounterpart {
  const ChatCounterpart({required this.role, required this.displayName, required this.online, this.avatarUrl});

  factory ChatCounterpart.fromJson(Map<String, dynamic> json) => ChatCounterpart(
    role: ChatRole.parse(json['role'] as String?),
    displayName: json['displayName'] as String? ?? '',
    avatarUrl: json['avatarUrl'] as String?,
    online: json['online'] as bool? ?? false,
  );

  final ChatRole role;
  final String displayName;
  final String? avatarUrl;
  final bool online;

  ChatCounterpart copyWith({bool? online}) =>
      ChatCounterpart(role: role, displayName: displayName, avatarUrl: avatarUrl, online: online ?? this.online);
}
