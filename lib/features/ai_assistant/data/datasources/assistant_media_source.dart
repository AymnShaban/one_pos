import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';

import '../models/assistant_media.dart';

class MediaAccessDenied implements Exception {
  const MediaAccessDenied(this.what);

  final String what;

  @override
  String toString() => 'MediaAccessDenied($what)';
}

abstract interface class AssistantMediaSource {
  bool get canUseCamera;

  Future<({Uint8List bytes, String name})?> pickImage({
    required bool camera,
    required AssistantMediaPolicy policy,
  });

  Future<List<({Uint8List bytes, String name})>> pickImages({
    required AssistantMediaPolicy policy,
    required int limit,
  });

  VoiceRecorder createRecorder();
}

abstract interface class VoiceRecorder {
  Future<bool> requestPermission();

  Future<void> start();

  Future<Uint8List?> stop();

  Future<void> cancel();

  Stream<double> get level;

  Future<void> dispose();
}

class DeviceAssistantMediaSource implements AssistantMediaSource {
  DeviceAssistantMediaSource({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  bool get canUseCamera =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<({Uint8List bytes, String name})?> pickImage({
    required bool camera,
    required AssistantMediaPolicy policy,
  }) async {
    try {
      final file = await _picker.pickImage(
        source: camera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: policy.maxImageDimension,
        maxHeight: policy.maxImageDimension,
        imageQuality: policy.imageQuality,
        requestFullMetadata: false,
      );
      if (file == null) return null;
      return (bytes: await file.readAsBytes(), name: file.name);
    } on PlatformException catch (e) {
      if (e.code.contains('access_denied') || e.code.contains('denied')) {
        throw MediaAccessDenied(camera ? 'camera' : 'photos');
      }
      rethrow;
    }
  }

  @override
  Future<List<({Uint8List bytes, String name})>> pickImages({
    required AssistantMediaPolicy policy,
    required int limit,
  }) async {
    try {
      final files = await _picker.pickMultiImage(
        maxWidth: policy.maxImageDimension,
        maxHeight: policy.maxImageDimension,
        imageQuality: policy.imageQuality,
        limit: limit > 1 ? limit : null,
        requestFullMetadata: false,
      );
      return [
        for (final f in files.take(limit))
          (bytes: await f.readAsBytes(), name: f.name),
      ];
    } on PlatformException catch (e) {
      if (e.code.contains('denied')) throw const MediaAccessDenied('photos');
      rethrow;
    }
  }

  @override
  VoiceRecorder createRecorder() => _RecordVoiceRecorder();
}

class _RecordVoiceRecorder implements VoiceRecorder {
  final AudioRecorder _rec = AudioRecorder();
  final BytesBuilder _pcm = BytesBuilder(copy: false);
  StreamSubscription<Uint8List>? _sub;
  StreamSubscription<Amplitude>? _ampSub;
  final _level = StreamController<double>.broadcast();

  static const _config = RecordConfig(
    encoder: AudioEncoder.pcm16bits,
    sampleRate: 16000,
    numChannels: 1,
  );

  @override
  Stream<double> get level => _level.stream;

  @override
  Future<bool> requestPermission() => _rec.hasPermission();

  @override
  Future<void> start() async {
    _pcm.clear();
    final stream = await _rec.startStream(_config);
    _sub = stream.listen(_pcm.add);
    _ampSub = _rec.onAmplitudeChanged(const Duration(milliseconds: 120)).listen(
      (a) {
        final v = ((a.current + 60) / 60).clamp(0.0, 1.0);
        if (!_level.isClosed) _level.add(v);
      },
    );
  }

  Future<void> _end() async {
    await _ampSub?.cancel();
    _ampSub = null;
    await _sub?.cancel();
    _sub = null;
  }

  @override
  Future<Uint8List?> stop() async {
    await _rec.stop();
    await _end();
    final pcm = _pcm.takeBytes();
    return pcm.isEmpty ? null : pcm16ToWav(pcm);
  }

  @override
  Future<void> cancel() async {
    await _rec.cancel();
    await _end();
    _pcm.clear();
  }

  @override
  Future<void> dispose() async {
    await _end();
    await _level.close();
    await _rec.dispose();
  }
}
