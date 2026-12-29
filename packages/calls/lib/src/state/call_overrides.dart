import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_realtime/amansi_realtime.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/device_microphone_access.dart';
import '../audio/livekit_call_room.dart';
import '../audio/livekit_sound_system.dart';
import '../audio/room_call_audio.dart';
import '../data/http_call_api.dart';
import '../phone/android_call_phone.dart';
import '../phone/apple_call_bridge.dart';
import '../phone/device_full_screen_call_access.dart';
import '../phone/iphone_call_phone.dart';
import '../realtime/call_ticket_source.dart';
import '../registration/apple_call_token_source.dart';
import '../registration/call_registration.dart';
import '../registration/push_call_token_source.dart';
import '../tone/apple_call_tone.dart';
import '../tone/device_call_tone.dart';
import 'call_api_provider.dart';
import 'call_audio_provider.dart';
import 'call_availability_controller.dart';
import 'call_connection_provider.dart';
import 'call_controller.dart';
import 'call_phone_provider.dart';
import 'call_registration_provider.dart';
import 'call_settings_provider.dart';
import 'call_starter.dart';
import 'call_tone_provider.dart';
import 'full_screen_call_access_provider.dart';
import 'microphone_access_provider.dart';

List<Override> callOverrides({
  required String basePath,
  required Dio Function(Ref ref) dio,
  required String Function(Ref ref) serverUrl,
  required PushGateway Function(Ref ref) pushes,
  required String Function(Ref ref) language,
  required Future<void> Function(Ref ref) openSettings,
}) {
  final apple = defaultTargetPlatform == TargetPlatform.iOS ? AppleCallBridge() : null;
  return [
    callApiProvider.overrideWith((ref) => HttpCallApi(dio: dio(ref), basePath: basePath)),
    callAudioProvider.overrideWith((ref) {
      final audio = RoomCallAudio(
        sound: LiveKitSoundSystem(apple: apple),
        createRoom: LiveKitCallRoom.new,
      );
      ref.onDispose(audio.dispose);
      return audio;
    }),
    callToneProvider.overrideWith((ref) => apple == null ? DeviceCallTone() : AppleCallTone(apple)),
    callPhoneProvider.overrideWith(
      (ref) => apple == null
          ? AndroidCallPhone(language: () => language(ref), pushes: pushes(ref).callArrivals)
          : IphoneCallPhone(apple),
    ),
    callRegistrationProvider.overrideWith(
      (ref) => CallRegistration(
        api: ref.watch(callApiProvider),
        source: apple == null
            ? PushCallTokenSource(pushes(ref))
            : AppleCallTokenSource(apple, language: () => language(ref)),
      ),
    ),
    callConnectionProvider.overrideWith(
      (ref) =>
          (topic) => StompTopicConnection(
            tickets: CallTicketSource(ref.read(chatApiProvider)),
            serverUrl: serverUrl(ref),
            topic: topic,
          ),
    ),
    microphoneAccessProvider.overrideWithValue(DeviceMicrophoneAccess()),
    fullScreenCallAccessProvider.overrideWithValue(DeviceFullScreenCallAccess()),
    callSettingsProvider.overrideWith(
      (ref) =>
          () => openSettings(ref),
    ),
    chatCallActionProvider.overrideWith(
      (ref) => (ref.watch(callAvailabilityProvider)?.available ?? false) ? CallStarter(ref) : null,
    ),
    chatAudioBusyProvider.overrideWith((ref) => ref.watch(callProvider.select((call) => call?.isLive ?? false))),
  ];
}
