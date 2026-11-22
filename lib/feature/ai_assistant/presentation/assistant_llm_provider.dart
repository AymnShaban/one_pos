import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_ai_toolkit/flutter_ai_toolkit.dart';

import '../domain/assistant_config.dart';
import '../domain/assistant_engine.dart';
import '../domain/assistant_media.dart';
import '../domain/assistant_ui_result.dart';

/// What the assistant is doing right now.
enum AssistantActivity { idle, thinking, checkingData }

/// Per-message data the chat renders besides the toolkit's text: time, the
/// tool calls with their result cards, the failure and the answering model.
class AssistantMessageMeta {
  AssistantMessageMeta(this.time);

  final DateTime time;
  final List<ToolStatus> tools = [];
  AssistantFailureKind? failure;
  String? model;

  /// The question this message asks the user (quick-reply chips), if any.
  AssistantQuestion? question;

  bool get hasRunningTool => tools.any((t) => t.state == ToolRunState.running);
}

/// Implements flutter_ai_toolkit's [LlmProvider] contract (history of
/// [ChatMessage]s, `sendMessageStream`, Listenable) over an
/// [AssistantEngine] (Genkit tool-calling pipeline with retry/fallback).
///
/// Contract kept from the toolkit (verified in flutter_ai_toolkit 1.0.0
/// `llm_chat_view.dart`): the user + llm messages are added to [history]
/// BEFORE the first chunk/error, every chunk is appended to that llm message,
/// listeners are notified as it changes.
///
/// Extra per-message data (cards, tool chips, timestamps) is attached with an
/// [Expando] keyed by the [ChatMessage] object, so it stays tied to its
/// message across rebuilds, scrolling and retry.
///
/// History is in memory only — never persisted.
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

  /// Localized, user-facing text for each failure kind.
  final String Function(AssistantFailureKind kind) failureMessage;

  final List<ChatMessage> _history = [];
  final Expando<AssistantMessageMeta> _meta = Expando('assistant_meta');
  DateTime? _lastSentAt;
  StreamSubscription<String>? _uiTurn;

  /// The last prompt sent (for "retry").
  String? lastPrompt;

  /// The images of the last prompt (re-sent by "retry").
  List<AssistantImage> lastImages = const [];

  /// Whether the configured model can read images / audio.
  bool get supportsMedia => config.supportsMedia;

  /// The failure of the last turn, if it failed.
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

  /// The question of the LAST assistant message, while it is unanswered and
  /// nothing is running (null otherwise). Sending anything — a chip or
  /// typed text — makes it disappear, because the message is no longer last.
  AssistantQuestion? get openQuestion {
    if (isBusy || _history.isEmpty || !_history.last.origin.isLlm) return null;
    final meta = metaOf(_history.last);
    return meta.failure == null ? meta.question : null;
  }

  /// Metadata of [message] (created on demand).
  AssistantMessageMeta metaOf(ChatMessage message) =>
      _meta[message] ??= AssistantMessageMeta(_clock());

  /// "Clear chat": drops the UI history AND the model context.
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

  /// Sends [text] from the chat UI (the turn is owned by the provider so
  /// [stop] can cancel it). Ignored while a turn is running (single in-flight
  /// turn).
  void send(String text, {List<AssistantImage> images = const []}) {
    if (isBusy) return;
    _uiTurn = _answer(text, record: true, images: images).listen(
      (_) {},
      onError: (_) {}, // shown in the bubble + banner via meta/lastFailure
      onDone: () => _uiTurn = null,
      cancelOnError: true,
    );
  }

  /// Stop button: cancels the running turn (aborts the request).
  void stop() {
    _uiTurn?.cancel();
    _uiTurn = null;
  }

  /// Re-sends the last prompt after a failure. The failed exchange is
  /// REPLACED (the user message is not duplicated). Explicit user action, so
  /// the client-side rate limit does not apply.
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
  }) => _answer(prompt, record: false, images: imagesOf(attachments));

  @override
  Stream<String> sendMessageStream(
    String prompt, {
    Iterable<Attachment> attachments = const [],
  }) => _answer(prompt, record: true, images: imagesOf(attachments));

  /// Text of an image-only user message (zero-width space): satisfies the
  /// toolkit's non-empty assertion, renders as nothing.
  static const String imageOnlyText = '\u200B';

  /// The user-visible text of a user message ('' for image-only).
  static String visibleText(ChatMessage m) {
    final t = m.text ?? '';
    return t == imageOnlyText ? '' : t;
  }

  /// Toolkit image attachments → assistant images (other kinds ignored).
  static List<AssistantImage> imagesOf(Iterable<Attachment> attachments) => [
    for (final a in attachments)
      if (a is ImageFileAttachment)
        AssistantImage(bytes: a.bytes, mimeType: a.mimeType, name: a.name),
  ];

  /// Voice note → text, by the configured AI provider (see
  /// [AssistantEngine.transcribe]). The text is NOT sent: the input bar puts
  /// it in the text field for the user to review.
  Future<TranscriptionResult> transcribe(
    Uint8List audio, {
    required String mimeType,
  }) => _engine.transcribe(audio, mimeType: mimeType);

  /// Uses a [StreamController] (not `async*`) so that cancelling the
  /// subscription — the Stop button — cancels the engine at once, even while
  /// it is waiting on the network.
  Stream<String> _answer(
    String prompt, {
    required bool record,
    List<AssistantImage> images = const [],
  }) {
    final text = prompt.trim();
    // Nothing to send: reject before creating messages (the toolkit asserts
    // a user message has text) — no empty bubble is recorded.
    if (text.isEmpty && images.isEmpty) {
      lastFailure = AssistantFailureKind.invalidInput;
      notifyListeners();
      return Stream<String>.error(
        LlmFailureException(failureMessage(AssistantFailureKind.invalidInput)),
      );
    }
    // The images are kept on the message (toolkit attachments) so the user
    // bubble can show them. An image-only message carries an invisible
    // marker as its text (the toolkit requires user text); the engine gets
    // the real (empty) text.
    final user = ChatMessage.user(text.isEmpty ? imageOnlyText : text, [
      for (final img in images)
        ImageFileAttachment(
          name: img.name,
          mimeType: img.mimeType,
          bytes: img.bytes,
        ),
    ]);
    final llm = ChatMessage.llm();
    metaOf(user);
    final meta = metaOf(llm);
    // History is updated synchronously, before anyone listens (contract).
    if (record) {
      _history.addAll([user, llm]);
      notifyListeners();
    }

    final out = StreamController<String>();
    final local = _localCheck(text, images);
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
      // The model asked (ask_user) but wrote no text: show the question.
      final q = meta.question;
      if (meta.failure == null &&
          q != null &&
          (llm.text ?? '').trim().isEmpty &&
          q.text.isNotEmpty) {
        llm.text = q.text;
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
          case AssistantToolStatus(:final status):
            _applyStatus(meta, status);
            notifyListeners();
          case AssistantQuestionAsked(:final question):
            meta.question = question;
            notifyListeners();
          case AssistantRetrying():
            // Nothing of the failed attempt was shown; drop its tool chips
            // and question (the committed pending request is kept).
            meta.tools.clear();
            meta.question = null;
            notifyListeners();
          case AssistantAnsweredBy(:final model):
            meta.model = model;
          case AssistantFailed(:final kind):
            lastFailure = kind;
            meta.failure = kind;
            // No fake success: the failure replaces any partial answer.
            llm.text = failureMessage(kind);
            if (!out.isClosed) {
              out.addError(LlmFailureException(failureMessage(kind)));
            }
        }
      }, onDone: finish);
    };
    out.onCancel = () {
      if (!finished) _engine.cancel(); // Stop pressed / view disposed
      engineSub?.cancel();
      // A stopped turn keeps no half-running chips.
      meta.tools.removeWhere((t) => t.state == ToolRunState.running);
      finish();
    };
    return out.stream;
  }

  static void _applyStatus(AssistantMessageMeta meta, ToolStatus s) {
    if (s.state == ToolRunState.needsInput) {
      // The call stopped to ask the user: no chip (the question shows).
      final i = meta.tools.lastIndexWhere(
        (t) => t.toolName == s.toolName && t.state == ToolRunState.running,
      );
      if (i >= 0) meta.tools.removeAt(i);
      return;
    }
    if (s.state == ToolRunState.running) {
      meta.tools.add(s);
      return;
    }
    final i = meta.tools.lastIndexWhere(
      (t) => t.toolName == s.toolName && t.state == ToolRunState.running,
    );
    if (i >= 0) {
      meta.tools[i] = s;
    } else {
      meta.tools.add(s);
    }
  }

  AssistantFailureKind? _localCheck(String text, List<AssistantImage> images) {
    // An image without text is a valid message.
    if ((text.isEmpty && images.isEmpty) ||
        text.length > config.maxInputChars ||
        images.length > config.media.maxImagesPerMessage ||
        (images.isNotEmpty && !config.supportsMedia)) {
      return AssistantFailureKind.invalidInput;
    }
    final last = _lastSentAt;
    if (last != null &&
        _clock().difference(last) < config.minIntervalBetweenMessages) {
      return AssistantFailureKind.rateLimited;
    }
    return null;
  }

  @override
  void dispose() {
    _uiTurn?.cancel();
    _engine.cancel();
    activity.dispose();
    super.dispose();
  }
}
