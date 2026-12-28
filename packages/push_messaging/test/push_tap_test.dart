import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calls are never treated as ordinary alerts', () {
    expect(PushTap.isCall({'type': 'INCOMING_CALL', 'callId': 'call-1'}), isTrue);
    expect(PushTap.isCall({'type': 'CALL_ENDED', 'callId': 'call-1'}), isTrue);
    expect(PushTap.isCall({'type': 'CHAT_MESSAGE'}), isFalse);
    expect(PushTap.isCall({}), isFalse);
  });
}
