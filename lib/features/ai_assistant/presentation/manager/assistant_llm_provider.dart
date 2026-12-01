import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_ai_toolkit/flutter_ai_toolkit.dart';

import '../../data/models/assistant_config.dart';
import '../../data/engine/assistant_engine.dart';
import '../../data/models/assistant_media.dart';
import 'assistant_chat_messages.dart';
import 'assistant_message_meta.dart';

export 'assistant_message_meta.dart'
    show AssistantActivity, AssistantMessageMeta;

class AssistantLlmProvider extends LlmProvider with ChangeNotifier {
  AssistantLlmProvider({
    required AssistantEngine engine,
    required this.config,
    required this.failureMessage,
    DateTime Function()? clock,
  }) : _engine = engine,
       _clock = clock ?? DateTime.now;

  final AssistantEngine _engine;
  final AssistantConfig config;
  final DateTime Function() _clock;

  final String Function(AssistantFailureKind kind) failureMessage;

  final List<ChatMessage> _history = [];
  final Expando<AssistantMessageMeta> _meta = Expando('assistant_meta');
  DateTime? _lastSentAt;
  StreamSubscription<String>? _uiTurn;

  String? lastPrompt;
  List<AssistantImage> lastImages = const [];

  bool get supportsMedia => config.supportsMedia;

  AssistantFailureKind? lastFailure;

  final ValueNotifier<AssistantActivity> activity = ValueNotifier(
    AssistantActivity.idle,
  );

  bool get isBusy => activity.value != AssistantActivity.idle;

  @override
  Iterable<ChatMessage> get history => _history;

  @override
  set history(Iterable<ChatMessage> history) {
    _history
      ..clear()
      ..addAll(history);
    if (_history.isEmpty) _engine.clear();
    notifyListeners();
  }

  AssistantQuestion? get openQuestion {
    if (isBusy || _history.isEmpty || !_history.last.origin.isLlm) return null;
    final meta = metaOf(_history.last);
    return meta.failure == null ? meta.question : null;
  }

  AssistantMessageMeta metaOf(ChatMessage message) =>
      _meta[message] ??= AssistantMessageMeta(_clock());

  void clear() {
    stop();
    _engine.clear();
    _history.clear();
    lastPrompt = null;
    lastImages = const [];
    lastFailure = null;
    activity.value = AssistantActivity.idle;
    notifyListeners();
  }

  void send(String text, {List<AssistantImage> images = const []}) {
    if (isBusy) return;
    _uiTurn = _answer(text, record: true, images: images).listen(
      (_) {},
      onError: (_) {},
      onDone: () => _uiTurn = null,
      cancelOnError: true,
    );
  }

  void stop() {
    _uiTurn?.cancel();
    _uiTurn = null;
  }

  Future<void> retry() async {
    final prompt = lastPrompt;
    if (prompt == null || lastFailure == null || isBusy) return;
    if (_history.length >= 2 &&
        _history.last.origin.isLlm &&
        _history[_history.length - 2].origin.isUser) {
      _history.removeRange(_history.length - 2, _history.length);
    }
    _lastSentAt = null;
    final done = Completer<void>();
    _uiTurn = _answer(prompt, record: true, images: lastImages).listen(
      (_) {},
      onError: (_) {},
      onDone: () {
        _uiTurn = null;
        done.complete();
      },
      cancelOnError: false,
    );
    await done.future;
  }

  @override
  Stream<String> generateStream(
    String prompt, {
    Iterable<Attachment> attachments = const [],
  }) => _answer(
    prompt,
    record: false,
    images: AssistantChatMessages.imagesOf(attachments),
  );

  @override
  Stream<String> sendMessageStream(
    String prompt, {
    Iterable<Attachment> attachments = const [],
  }) => _answer(
    prompt,
    record: true,
    images: AssistantChatMessages.imagesOf(attachments),
  );

  static String visibleText(ChatMessage m) =>
      AssistantChatMessages.visibleText(m);

  Future<TranscriptionResult> transcribe(
    Uint8List audio, {
    required String mimeType,
  }) => _engine.transcribe(audio, mimeType: mimeType);

  Stream<String> _answer(
    String prompt, {
    required bool record,
    List<AssistantImage> images = const [],
  }) {
    final text = prompt.trim();
    if (text.isEmpty && images.isEmpty) {
      lastFailure = AssistantFailureKind.invalidInput;
      notifyListeners();
      return Stream<String>.error(
        LlmFailureException(failureMessage(AssistantFailureKind.invalidInput)),
      );
    }
    final user = AssistantChatMessages.user(text, images);
    final llm = ChatMessage.llm();
    metaOf(user);
    final meta = metaOf(llm);
    if (record) {
      _history.addAll([user, llm]);
      notifyListeners();
    }

    final out = StreamController<String>();
    final local = AssistantInputGuard.check(
      config,
      text,
      images,
      lastSentAt: _lastSentAt,
      now: _clock(),
    );
    if (local != null) {
      lastFailure = local;
      meta.failure = local;
      llm.text = failureMessage(local);
      notifyListeners();
      out
        ..addError(LlmFailureException(failureMessage(local)))
        ..close();
      return out.stream;
    }

    StreamSubscription<AssistantEvent>? engineSub;
    var finished = false;
    void finish() {
      if (finished) return;
      finished = true;
      if (meta.settle(llm, text, _history.map(metaOf), _clock())) {
        lastFailure = meta.failure;
        llm.text = failureMessage(meta.failure!);
      }
      activity.value = AssistantActivity.idle;
      notifyListeners();
      if (!out.isClosed) out.close();
    }

    out.onListen = () {
      _lastSentAt = _clock();
      lastPrompt = text;
      lastImages = images;
      lastFailure = null;
      activity.value = AssistantActivity.thinking;
      engineSub = _engine.send(text, images: images).listen((event) {
        switch (event) {
          case AssistantTextDelta(:final text):
            llm.append(text);
            if (!meta.hasRunningTool) {
              activity.value = AssistantActivity.thinking;
            }
            notifyListeners();
            if (!out.isClosed) out.add(text);
          case AssistantToolActivity(:final running):
            activity.value = running
                ? AssistantActivity.checkingData
                : AssistantActivity.thinking;
          case AssistantToolStatus() ||
              AssistantQuestionAsked() ||
              AssistantRetrying() ||
              AssistantAnsweredBy():
            if (meta.apply(event)) notifyListeners();
          case AssistantFailed(:final kind):
            lastFailure = kind;
            meta.failure = kind;
            llm.text = failureMessage(kind);
            if (!out.isClosed) {
              out.addError(LlmFailureException(failureMessage(kind)));
            }
        }
      }, onDone: finish);
    };
    out.onCancel = () {
      if (!finished) _engine.cancel();
      engineSub?.cancel();
      meta.tools.removeWhere(AssistantMessageMeta.isPending);
      finish();
    };
    return out.stream;
  }

  @override
  void dispose() {
    _uiTurn?.cancel();
    _engine.cancel();
    activity.dispose();
    super.dispose();
  }
}
