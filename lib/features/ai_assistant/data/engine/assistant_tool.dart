import '../models/assistant_ui_result.dart';
import 'assistant_actions.dart';
import 'dart:async';

enum ToolAccess { authenticated, prices, fullAccess }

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

enum ToolErrorCode {
  invalidArguments,

  missingParameters,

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
  actionUnavailable,
  cancelledByUser,
}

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

  final String? detail;

  final String? parameter;

  final List<String> missing;

  final List<ToolCandidate> candidates;

  final Map<String, Object?> known;

  bool get isTransient =>
      code == ToolErrorCode.timeout || code == ToolErrorCode.network;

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
    ToolErrorCode.actionUnavailable => 'action_unavailable',
    ToolErrorCode.cancelledByUser => 'cancelled_by_user',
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
    ToolErrorCode.cancelledByUser =>
      'The user declined the confirmation, so NOTHING was done. Tell them '
          'briefly that the action was cancelled. Do not retry it unless they '
          'ask again.',
    _ =>
      'Tell the user plainly that this data could not be retrieved '
          '(${codeName(code)}). Do not guess or invent values.',
  };

  @override
  String toString() =>
      'ToolError(${codeName(code)}${detail == null ? '' : ': $detail'})';
}

class ToolCandidate {
  const ToolCandidate(this.label, {this.detail});

  final String label;
  final String? detail;

  Map<String, Object?> toJson() => {
    'label': label,
    if (detail != null && detail!.isNotEmpty) 'detail': detail,
  };
}

class ToolCallContext {
  const ToolCallContext({
    required this.principal,
    required this.maxRows,
    required this.languageCode,
    required this.now,
    this.actions,
  });

  final AssistantPrincipal principal;
  final int maxRows;
  final String languageCode;

  final DateTime now;

  final AssistantActionPort? actions;

  AssistantActionPort get requireActions =>
      actions ?? (throw const ToolError(ToolErrorCode.actionUnavailable));
}

abstract class AssistantTool {
  String get name;

  String get description;

  Map<String, Object?> get parametersSchema;

  ToolAccess get access;

  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext context,
  );

  AssistantUiResult? present(
    Map<String, Object?> result,
    ToolCallContext context,
  );
}
