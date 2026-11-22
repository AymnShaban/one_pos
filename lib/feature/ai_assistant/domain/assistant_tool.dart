import 'assistant_ui_result.dart';
import 'dart:async';

/// What a user must be allowed to do for a tool to be registered AND executed.
///
/// Grounded only on the app's VERIFIED permission signals
/// (`PermissionService`: authenticated, `showPrice`, `fullAccess`, branch
/// scope). The ERP's opaque per-feature permission string is not decodable yet
/// (QA_PHASE_01_RBAC.md BLOCKER-1), so finer gating is not possible today.
enum ToolAccess {
  /// Any logged-in user (no money values beyond what POS users already see).
  authenticated,

  /// Prices / sales amounts: requires the `showPrice` flag (or full access).
  prices,

  /// Cost / profit / other users' performance: full-access users only.
  fullAccess,
}

/// The current user's verified capabilities, as seen by the assistant.
class AssistantPrincipal {
  const AssistantPrincipal({
    required this.isAuthenticated,
    required this.isFullAccess,
    required this.canSeePrices,
    this.allowedBranchIds = const {},
  });

  const AssistantPrincipal.guest()
    : isAuthenticated = false,
      isFullAccess = false,
      canSeePrices = false,
      allowedBranchIds = const {};

  final bool isAuthenticated;
  final bool isFullAccess;
  final bool canSeePrices;

  /// Empty = no explicit scope (unrestricted), same rule as PermissionService.
  final Set<int> allowedBranchIds;

  bool allows(ToolAccess access) {
    if (!isAuthenticated) return false;
    switch (access) {
      case ToolAccess.authenticated:
        return true;
      case ToolAccess.prices:
        return isFullAccess || canSeePrices;
      case ToolAccess.fullAccess:
        return isFullAccess;
    }
  }

  bool isBranchAllowed(int id) =>
      isFullAccess || allowedBranchIds.isEmpty || allowedBranchIds.contains(id);
}

/// Machine-readable error codes the model is told how to explain.
enum ToolErrorCode {
  invalidArguments,

  /// A REQUIRED argument was not given (the model must ask the user).
  missingParameters,

  /// A name matched several records (the user must choose).
  ambiguousMatch,
  permissionDenied,
  branchNotAllowed,
  notFound,
  timeout,
  network,
  server,
  unauthorized,
  tooManyToolCalls,
  unknownTool,
  internal,
}

/// The ONLY error shape a tool ever returns to the model. Never contains raw
/// exception text, stack traces, URLs, tokens or ids.
class ToolError implements Exception {
  const ToolError(
    this.code, {
    this.detail,
    this.parameter,
    this.missing = const [],
    this.candidates = const [],
    this.known = const {},
  });

  final ToolErrorCode code;

  /// Short, safe, model-facing detail (e.g. which argument is invalid).
  final String? detail;

  /// The argument the error is about (invalid / not found / ambiguous).
  final String? parameter;

  /// [ToolErrorCode.missingParameters]: the required arguments not given.
  final List<String> missing;

  /// [ToolErrorCode.ambiguousMatch]: the matching records to choose from.
  final List<ToolCandidate> candidates;

  /// Arguments that WERE given and valid (kept for the pending request).
  final Map<String, Object?> known;

  bool get isTransient =>
      code == ToolErrorCode.timeout || code == ToolErrorCode.network;

  /// The model must ask the user something before calling again.
  bool get needsUserInput =>
      code == ToolErrorCode.missingParameters ||
      code == ToolErrorCode.ambiguousMatch ||
      (parameter != null &&
          (code == ToolErrorCode.invalidArguments ||
              code == ToolErrorCode.notFound));

  static String codeName(ToolErrorCode c) => switch (c) {
    ToolErrorCode.invalidArguments => 'invalid_arguments',
    ToolErrorCode.missingParameters => 'missing_parameters',
    ToolErrorCode.ambiguousMatch => 'ambiguous_match',
    ToolErrorCode.permissionDenied => 'permission_denied',
    ToolErrorCode.branchNotAllowed => 'branch_not_allowed',
    ToolErrorCode.notFound => 'not_found',
    ToolErrorCode.timeout => 'timeout',
    ToolErrorCode.network => 'network_unavailable',
    ToolErrorCode.server => 'server_error',
    ToolErrorCode.unauthorized => 'session_expired',
    ToolErrorCode.tooManyToolCalls => 'too_many_tool_calls',
    ToolErrorCode.unknownTool => 'unknown_tool',
    ToolErrorCode.internal => 'internal_error',
  };

  Map<String, Object?> toJson() => {
    'ok': false,
    'error': codeName(code),
    if (detail != null) 'detail': detail,
    if (parameter != null) 'parameter': parameter,
    if (missing.isNotEmpty) 'missing': missing,
    if (candidates.isNotEmpty)
      'candidates': [for (final c in candidates) c.toJson()],
    'instruction': _instruction,
  };

  String get _instruction => switch (code) {
    ToolErrorCode.missingParameters =>
      'Required information is missing: ${missing.join(', ')}. Do NOT guess '
          'or invent values and do NOT call this tool again yet. Ask the user '
          'ONE short question for all missing values together (call ask_user; '
          'pass options as choices when listed), then call this tool again '
          'with the answer plus the arguments you already have.',
    ToolErrorCode.ambiguousMatch =>
      'Several records match "${detail ?? ''}". Do NOT pick one. Call '
          'ask_user with the candidate labels as choices (mention the detail '
          'that tells them apart), then call this tool again with the exact '
          'label the user chooses.',
    ToolErrorCode.notFound when parameter != null =>
      'Nothing matches the given $parameter. Tell the user briefly and ask '
          'for another spelling or value (ask_user). Do not guess.',
    ToolErrorCode.invalidArguments when parameter != null =>
      'The value for $parameter is invalid (${detail ?? 'invalid'}). '
          'Explain briefly and ask the user for it again (ask_user). Do not '
          'guess or fix it yourself.',
    _ =>
      'Tell the user plainly that this data could not be retrieved '
          '(${codeName(code)}). Do not guess or invent values.',
  };

  @override
  String toString() =>
      'ToolError(${codeName(code)}${detail == null ? '' : ': $detail'})';
}

/// One record the user can choose among (name + a small distinguishing
/// detail such as a code or a masked phone). Never an internal id.
class ToolCandidate {
  const ToolCandidate(this.label, {this.detail});

  /// Exact name; passed back verbatim when chosen.
  final String label;
  final String? detail;

  Map<String, Object?> toJson() => {
    'label': label,
    if (detail != null && detail!.isNotEmpty) 'detail': detail,
  };
}

/// Per-call context handed to a tool handler.
class ToolCallContext {
  const ToolCallContext({
    required this.principal,
    required this.maxRows,
    required this.languageCode,
    required this.now,
  });

  final AssistantPrincipal principal;
  final int maxRows;
  final String languageCode;

  /// Injected clock (tests use a fixed date).
  final DateTime now;
}

/// One READ-ONLY assistant capability. Implementations call existing
/// datasources through get_it — never raw HTTP — and return a small,
/// trimmed, JSON-serializable map (never ids, tokens or internal fields).
abstract class AssistantTool {
  /// Stable snake_case name the model calls.
  String get name;

  /// Written FOR THE MODEL: when to use it and when not.
  String get description;

  /// Strict JSON schema (object) of the arguments.
  Map<String, Object?> get parametersSchema;

  ToolAccess get access;

  /// Runs with ALREADY-VALIDATED arguments. Throw [ToolError] for expected
  /// failures; anything else is mapped to `internal_error`.
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext context,
  );

  /// Maps the (capped) result of [run] to the card the chat shows. Return
  /// null to use the generic card (`GenericResultMapper`).
  AssistantUiResult? present(
    Map<String, Object?> result,
    ToolCallContext context,
  );
}
