import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';

import '../domain/assistant_media.dart';

/// The user refused the camera / photos / microphone permission.
class MediaAccessDenied implements Exception {
  const MediaAccessDenied(this.what);

  /// camera | photos | microphone
  final String what;

  @override
  String toString() => 'MediaAccessDenied($what)';
}

/// Device media for the assistant composer: image picking and voice-note
/// recording. Behind an interface (registered in GetIt by
/// `AiAssistantServiceLocator`) so widget tests use a fake.
abstract interface class AssistantMediaSource {
  /// Camera capture is available on this platform (mobile only).
  bool get canUseCamera;

  /// Picks ONE image (resized / compressed on the device per [policy]).
  /// Null = the user cancelled. Throws [MediaAccessDenied].
  Future<({Uint8List bytes, String name})?> pickImage({
    required bool camera,
    required AssistantMediaPolicy policy,
  });

  /// Several gallery images at once (up to [limit]). Empty = cancelled.
  Future<List<({Uint8List bytes, String name})>> pickImages({
    required AssistantMediaPolicy policy,
    required int limit,
  });

  /// A new recorder (owned and disposed by the caller).
  VoiceRecorder createRecorder();
}

/// Records one voice note in memory (PCM16 16 kHz mono → WAV).
abstract interface class VoiceRecorder {
  /// Asks for the microphone permission if needed.
  Future<bool> requestPermission();

  Future<void> start();

  /// Stops and returns the recording as WAV bytes (null if nothing).
  Future<Uint8List?> stop();

  /// Stops and drops the recording.
  Future<void> cancel();

  /// Normalized input level 0..1 while recording (for the animation).
  Stream<double> get level;

  Future<void> dispose();
}

/// image_picker + record implementation.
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
        requestFullMetadata: false, // no location / EXIF needed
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
    _ampSub = _rec
        .onAmplitudeChanged(const Duration(milliseconds: 120))
        .listen((a) {
          // dBFS (-60..0) → 0..1
          final v = ((a.current + 60) / 60).clamp(0.0, 1.0);
          if (!_level.isClosed) _level.add(v);
        });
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
