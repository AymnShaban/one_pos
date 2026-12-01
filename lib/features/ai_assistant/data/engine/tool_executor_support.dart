import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../models/assistant_ui_result.dart';
import '../models/tool_parameters.dart';
import 'assistant_actions.dart';
import 'assistant_tool.dart';
import 'generic_result_mapper.dart';
import 'pending_request.dart';

class ToolExecutorSupport {
  const ToolExecutorSupport._();

  static const Map<String, Object?> secretRefusal = {
    'ok': false,
    'error': 'not_allowed',
    'instruction':
        'Never ask the user for passwords, codes or any secret. Do not '
        'ask this question.',
  };

  static const Map<String, Object?> unavailableTarget = {
    'ok': false,
    'error': 'permission_denied',
    'instruction':
        'That information is not available to this user. Do not ask for '
        'it; say it is not available for their account.',
  };

  static String evidence(Map<String, Object?> result) {
    try {
      return jsonEncode(result);
    } catch (_) {
      return result.toString();
    }
  }

  static Future<bool> confirm(
    AssistantActionPort port,
    SensitiveActionRequest request,
  ) async {
    try {
      return await port.confirm(request);
    } catch (e) {
      log('confirmation failed: ${e.runtimeType}');
      return false;
    }
  }

  static AssistantUiResult present(
    AssistantTool tool,
    Map<String, Object?> result,
    ToolCallContext ctx,
  ) {
    try {
      return tool.present(result, ctx) ??
          GenericResultMapper.map(tool.name, result);
    } catch (e) {
      log('${tool.name} card mapping failed: ${e.runtimeType}');
      return GenericResultMapper.map(tool.name, result);
    }
  }

  static Map<String, Object?> success(
    Map<String, Object?> capped,
    Map<String, String> assumed,
  ) => {
    'ok': true,
    ...capped,
    if (assumed.isNotEmpty) ...{
      'assumed_defaults': assumed,
      'assumed_note':
          'These defaults were used because the user did not say '
          'otherwise: mention them in one short phrase.',
    },
  };

  static Map<String, Object?> needsInput({
    required String tool,
    required ToolError error,
    required PendingRequest pending,
    required bool exhausted,
    required int repeats,
    required String languageCode,
  }) {
    final json = error.toJson();
    final hints = [
      for (final k
          in error.missing.isNotEmpty ? error.missing : [?error.parameter])
        ?ToolParamCatalog.forKey(tool, k)?.hint(languageCode),
    ];
    if (hints.isNotEmpty) json['hints'] = hints;
    if (pending.known.isNotEmpty) json['known_arguments'] = pending.known;
    if (exhausted) {
      json['instruction'] =
          'The user has given an invalid value ${pending.failures} times. Do '
          'NOT ask again and do not call this tool again now. Say briefly that '
          'it is still not valid and offer to cancel or try something else.';
    } else if (repeats > 1) {
      json['instruction'] =
          'You already got this same error in this message. STOP calling '
          'tools now: ask the user (ask_user) for the missing value.';
    }
    return json;
  }

  static Map<String, Object?> capRows(
    Map<String, Object?> result,
    int maxRows,
  ) {
    final out = <String, Object?>{};
    for (final e in result.entries) {
      final v = e.value;
      if (v is List && v.length > maxRows) {
        out[e.key] = v.take(maxRows).toList();
        out['${e.key}_truncated'] = true;
        out['${e.key}_total_count'] = v.length;
      } else {
        out[e.key] = v;
      }
    }
    return out;
  }

  static void log(String msg) {
    if (kDebugMode) developer.log(msg, name: 'ai_assistant.tools');
  }

  static String preview(Object o) {
    final s = o.toString();
    return s.length > 300 ? '${s.substring(0, 300)}…' : s;
  }
}
