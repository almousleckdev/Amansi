import 'inbox_strings.dart';

class EnglishInboxStrings extends InboxStrings {
  const EnglishInboxStrings();

  @override
  String get clearAll => 'Clear all';
  @override
  String get clearTitle => 'Clear all notifications?';
  @override
  String get clearMessage => 'They will disappear from your list. Your orders do not change.';
  @override
  String get clearForTeamMessage => 'They will disappear for your whole team. Your orders do not change.';
  @override
  String get cancel => 'Cancel';
}
