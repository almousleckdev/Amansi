import 'dart:io';

import 'package:record/record.dart';

import 'chat_voice_recorder.dart';

class DeviceChatVoiceRecorder implements ChatVoiceRecorder {
  static const _config = RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 64000, sampleRate: 44100, numChannels: 1);

  final AudioRecorder _recorder = AudioRecorder();
  File? _recording;

  @override
  Future<bool> start() async {
    if (!await _recorder.hasPermission()) return false;
    final recording = File('${Directory.systemTemp.path}/voice_${DateTime.now().microsecondsSinceEpoch}.m4a');
    _recording = recording;
    await _recorder.start(_config, path: recording.path);
    return true;
  }

  @override
  Future<String?> stop() async {
    final path = await _recorder.stop();
    await _releaseMicrophone();
    return path;
  }

  @override
  Future<void> cancel() async {
    await _recorder.cancel();
    await _releaseMicrophone();
    final recording = _recording;
    _recording = null;
    if (recording != null && recording.existsSync()) await recording.delete();
  }

  Future<void> _releaseMicrophone() async => _recorder.ios?.setAudioSessionActive(false);

  @override
  Future<void> dispose() => _recorder.dispose();
}
