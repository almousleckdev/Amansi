import 'package:amansi_chat/amansi_chat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:amansi_chat/testing.dart';
import 'package:amansi_network/amansi_network.dart';

class ChatHarness {
  final FakeChatApi api = FakeChatApi();
  final FakeChatSocket socket = FakeChatSocket();
  final FakeChatImagePicker picker = FakeChatImagePicker();
  final FakeChatVoiceRecorder recorder = FakeChatVoiceRecorder();
  final FakeChatVoicePlayer player = FakeChatVoicePlayer();
  final List<String> ids = [];
  int _id = 0;
  DateTime now = chatNow.add(const Duration(hours: 3));

  List<Override> extra = const [];

  List<Override> get overrides => [
    ...extra,
    chatApiProvider.overrideWithValue(api),
    chatSocketProvider.overrideWithValue(socket),
    chatSelfRoleProvider.overrideWithValue(ChatRole.customer),
    chatImagePickerProvider.overrideWithValue(picker),
    chatVoiceRecorderProvider.overrideWithValue(recorder),
    chatVoicePlayerProvider.overrideWithValue(player),
    chatClockProvider.overrideWithValue(() => now),
    chatIdGeneratorProvider.overrideWithValue(_SequentialIds(() => 'client-new-${++_id}')),
  ];

  ProviderContainer container() => ProviderContainer(overrides: overrides);

  Widget app(Widget home, {Locale locale = const Locale('en'), TargetPlatform platform = TargetPlatform.android}) {
    return ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: ThemeData(platform: platform),
        locale: locale,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('en'), Locale('fr')],
        home: home,
      ),
    );
  }
}

class _SequentialIds extends RequestIdGenerator {
  _SequentialIds(this._next);

  final String Function() _next;

  @override
  String next() => _next();
}
