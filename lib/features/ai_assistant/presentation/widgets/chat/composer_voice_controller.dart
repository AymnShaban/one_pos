import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/datasources/assistant_media_source.dart';
import 'composer_field.dart';
import 'composer_image_intake.dart';

class ComposerVoiceController extends ChangeNotifier {
  ComposerVoice _voice = ComposerVoice.idle;
  VoiceRecorder? _recorder;
  Timer? _ticker;
  Duration _elapsed = Duration.zero;
  bool _disposed = false;

  ComposerVoice get voice => _voice;
  Duration get elapsed => _elapsed;
  Stream<double>? get level => _recorder?.level;
  bool get isIdle => _voice == ComposerVoice.idle;

  void _set(ComposerVoice voice) {
    _voice = voice;
    if (!_disposed) notifyListeners();
  }

  Future<ComposerNotice?> start(
    AssistantMediaSource media, {
    required Duration maxRecording,
    required VoidCallback onLimitReached,
  }) async {
    final rec = media.createRecorder();
    try {
      if (!await rec.requestPermission()) {
        await rec.dispose();
        return const ComposerNotice('ai_assistant.voice_permission_denied');
      }
      await rec.start();
    } catch (_) {
      await rec.dispose();
      return const ComposerNotice('ai_assistant.voice_failed');
    }
    if (_disposed) {
      await rec.cancel();
      await rec.dispose();
      return null;
    }
    _recorder = rec;
    _elapsed = Duration.zero;
    _set(ComposerVoice.recording);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_disposed) return;
      _elapsed += const Duration(seconds: 1);
      notifyListeners();
      if (_elapsed >= maxRecording) onLimitReached();
    });
    return null;
  }

  Future<void> cancel() async {
    _ticker?.cancel();
    final rec = _recorder;
    _recorder = null;
    _set(ComposerVoice.idle);
    if (rec != null) {
      await rec.cancel();
      await rec.dispose();
    }
  }

  Future<Uint8List?> stop() async {
    _ticker?.cancel();
    final rec = _recorder;
    if (rec == null || _voice != ComposerVoice.recording) return null;
    _recorder = null;
    _set(ComposerVoice.transcribing);
    try {
      return await rec.stop();
    } catch (_) {
      return null;
    } finally {
      await rec.dispose();
    }
  }

  void finish() => _set(ComposerVoice.idle);

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    final r = _recorder;
    _recorder = null;
    if (r != null) {
      r.cancel().whenComplete(r.dispose);
    }
    super.dispose();
  }
}
