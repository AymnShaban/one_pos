import 'dart:async';
import 'dart:typed_data';

import 'package:genkit/genkit.dart';

import '../models/assistant_config.dart';
import '../models/assistant_media.dart';
import 'assistant_engine.dart';
import 'assistant_error_diagnostics.dart';
import 'genkit_failure_mapper.dart';

typedef AssistantModel = ({String name, ModelRef ref});

class GenkitTranscriber {
  GenkitTranscriber({
    required Genkit ai,
    required List<AssistantModel> models,
    required Object? modelConfig,
    required AssistantConfig config,
    required DateTime Function() clock,
    required bool Function(String model) isCircuitOpen,
  }) : _ai = ai,
       _models = models,
       _modelConfig = modelConfig,
       _config = config,
       _clock = clock,
       _isCircuitOpen = isCircuitOpen;

  final Genkit _ai;
  final List<AssistantModel> _models;
  final Object? _modelConfig;
  final AssistantConfig _config;
  final DateTime Function() _clock;
  final bool Function(String model) _isCircuitOpen;

  bool _transcribing = false;
  DateTime? _lastTranscriptionAt;

  static const String instruction =
      'Transcribe this voice message exactly as spoken, in the language '
      'spoken (Arabic incl. Egyptian dialect, or English; keep mixed words as '
      'spoken). Output ONLY the transcript text: no quotes, no translation, '
      'no comments. If there is no intelligible speech, output nothing.';

  Future<TranscriptionResult> transcribe(
    Uint8List audio,
    String mimeType, {
    required bool busy,
  }) async {
    if (audio.isEmpty || !_config.supportsMedia) {
      return const TranscriptionResult.failed(
        AssistantFailureKind.invalidInput,
      );
    }
    final last = _lastTranscriptionAt;
    if (busy ||
        _transcribing ||
        (last != null &&
            _clock().difference(last) < _config.minIntervalBetweenMessages)) {
      return const TranscriptionResult.failed(AssistantFailureKind.rateLimited);
    }
    _transcribing = true;
    _lastTranscriptionAt = _clock();
    try {
      return await _run(audio, mimeType);
    } finally {
      _transcribing = false;
    }
  }

  Future<TranscriptionResult> _run(Uint8List audio, String mimeType) async {
    final media = MediaPart(
      media: Media(
        url: AssistantImage(bytes: audio, mimeType: mimeType).dataUrl,
        contentType: mimeType,
      ),
    );
    var last = AssistantFailureKind.unknown;
    for (final model in _models) {
      if (_isCircuitOpen(model.name) && model != _models.last) continue;
      try {
        final r = await _ai
            .generate<dynamic, dynamic>(
              model: model.ref,
              promptParts: [
                TextPart(text: instruction),
                media,
              ],
              config: _modelConfig,
            )
            .timeout(_config.toolTimeout);
        final failure = GenkitFailureMapper.mapFinish(
          r.finishReason,
          r.error?.status,
          r.error?.message,
        );
        if (failure == null) {
          return TranscriptionResult.text(r.text.trim());
        }
        last = failure;
      } on TimeoutException {
        last = AssistantFailureKind.unavailable;
      } catch (e) {
        last = AssistantErrorDiagnosis.diagnose(cause: e).kind;
      }
      GenkitFailureMapper.log(
        '[${model.name}] transcription failed → ${last.name}',
      );
      if (!GenkitFailureMapper.isOverload(last) &&
          last != AssistantFailureKind.modelUnavailable) {
        break;
      }
    }
    return TranscriptionResult.failed(last);
  }
}
