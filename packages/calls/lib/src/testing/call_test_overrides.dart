import 'package:amansi_realtime/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/call_api.dart';
import '../phone/call_phone.dart';
import '../registration/call_registration.dart';
import '../state/call_api_provider.dart';
import '../state/call_audio_provider.dart';
import '../state/call_connection_provider.dart';
import '../state/call_phone_provider.dart';
import '../state/call_registration_provider.dart';
import '../state/call_tone_provider.dart';
import '../state/full_screen_call_access_provider.dart';
import '../state/microphone_access_provider.dart';
import 'fake_call_api.dart';
import 'fake_call_audio.dart';
import 'fake_call_phone.dart';
import 'fake_call_token_source.dart';
import 'fake_call_tone.dart';
import 'fake_full_screen_call_access.dart';
import 'fake_microphone_access.dart';

List<Override> callTestOverrides({
  CallApi? api,
  FakeCallAudio? audio,
  FakeCallTone? tone,
  CallPhone? phone,
  FakeMicrophoneAccess? microphone,
  FakeCallTokenSource? tokens,
  FakeTopicConnection? connection,
  FakeFullScreenCallAccess? fullScreen,
}) {
  final calls = api ?? FakeCallApi();
  final live = connection ?? FakeTopicConnection();
  return [
    callApiProvider.overrideWithValue(calls),
    callAudioProvider.overrideWithValue(audio ?? FakeCallAudio()),
    callToneProvider.overrideWithValue(tone ?? FakeCallTone()),
    callPhoneProvider.overrideWithValue(phone ?? FakeCallPhone()),
    microphoneAccessProvider.overrideWithValue(microphone ?? FakeMicrophoneAccess()),
    callRegistrationProvider.overrideWithValue(CallRegistration(api: calls, source: tokens ?? FakeCallTokenSource())),
    fullScreenCallAccessProvider.overrideWithValue(fullScreen ?? FakeFullScreenCallAccess()),
    callConnectionProvider.overrideWithValue((topic) => live),
  ];
}
