import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/ai_assistant/data/engine/assistant_actions.dart';
import 'package:one_pos/features/ai_assistant/data/engine/assistant_tool.dart';
import 'package:one_pos/features/ai_assistant/data/engine/system_instruction.dart';
import 'package:one_pos/features/ai_assistant/data/engine/tool_executor.dart';
import 'package:one_pos/features/ai_assistant/data/engine/tool_registry.dart';
import 'package:one_pos/features/ai_assistant/data/models/assistant_config.dart';
import 'package:one_pos/features/ai_assistant/data/models/assistant_ui_result.dart';
import 'package:one_pos/features/ai_assistant/data/tools/company_info_tool.dart';
import 'package:one_pos/features/ai_assistant/data/tools/company_knowledge.dart';
import 'package:one_pos/features/ai_assistant/data/tools/open_screen_tool.dart';
import 'package:one_pos/features/ai_assistant/data/tools/session_action_tools.dart';

const _owner = AssistantPrincipal(
  isAuthenticated: true,
  isFullAccess: true,
  canSeePrices: true,
);

class _Port implements AssistantActionPort {
  _Port({this.approve = true});

  bool approve;
  final confirmations = <SensitiveActionRequest>[];
  final performed = <SensitiveActionKind>[];
  final opened = <AssistantDestination>[];

  @override
  Future<bool> confirm(SensitiveActionRequest request) async {
    confirmations.add(request);
    return approve;
  }

  @override
  Future<ActionOutcome> navigate(AssistantDestination destination) async {
    opened.add(destination);
    return ActionOutcome.done;
  }

  @override
  Future<ActionOutcome> perform(SensitiveActionKind kind) async {
    performed.add(kind);
    return ActionOutcome.done;
  }

  @override
  Future<ActionOutcome> printReport(ReportPrintRequest request) async =>
      ActionOutcome.done;
}

ToolExecutor _executor(_Port? port, List<ToolStatus> statuses) {
  final e = ToolExecutor(
    tools: ToolRegistry.forPrincipal(const [
      LogoutTool(),
      DeactivateDeviceTool(),
      OpenScreenTool(),
      CompanyInfoTool(),
    ], _owner),
    principal: () => _owner,
    config: const AssistantConfig(),
    languageCode: () => 'en',
    actions: port,
  );
  e.onStatus = statuses.add;
  return e;
}

void main() {
  group('Sensitive actions are gated at the executor', () {
    test('declining the confirmation runs nothing', () async {
      final port = _Port(approve: false);
      final statuses = <ToolStatus>[];
      final r = await _executor(port, statuses).execute('deactivate_device', {});
      expect(r['ok'], isFalse);
      expect(r['error'], 'cancelled_by_user');
      expect(port.confirmations.single.kind, SensitiveActionKind.deactivateDevice);
      expect(port.performed, isEmpty);
      expect(statuses.map((s) => s.state), [
        ToolRunState.awaitingConfirmation,
        ToolRunState.cancelled,
      ]);
    });

    test('approving the confirmation performs the action once', () async {
      final port = _Port();
      final r = await _executor(port, []).execute('logout', {});
      expect(r['ok'], isTrue);
      expect(port.confirmations.single.kind, SensitiveActionKind.logout);
      expect(port.performed, [SensitiveActionKind.logout]);
    });

    test('without an action port nothing can be confirmed or run', () async {
      final r = await _executor(null, []).execute('logout', {});
      expect(r['error'], 'action_unavailable');
    });

    test('navigation does not ask for confirmation', () async {
      final port = _Port();
      final r = await _executor(
        port,
        [],
      ).execute('open_screen', {'destination': 'live_sales_report'});
      expect(r['ok'], isTrue);
      expect(port.confirmations, isEmpty);
      expect(port.opened, [AssistantDestination.liveSalesReport]);
    });

    test('an unknown destination is rejected before navigating', () async {
      final port = _Port();
      final r = await _executor(
        port,
        [],
      ).execute('open_screen', {'destination': 'admin_panel'});
      expect(r['ok'], isFalse);
      expect(port.opened, isEmpty);
    });
  });

  group('Website-grounded company info', () {
    test('returns facts with the website as source', () async {
      final r = await _executor(
        _Port(),
        [],
      ).execute('get_company_info', {'topic': 'contact'});
      expect(r['ok'], isTrue);
      expect(r['source'], 'website');
      expect(
        (r['source_urls'] as List).first,
        startsWith(CompanyKnowledge.website),
      );
      expect((r['facts'] as List).join(), contains('sales@theonesystemco.com'));
    });

    test('every topic has facts in English and Arabic', () {
      for (final t in CompanyKnowledge.topics) {
        expect(t.en, isNotEmpty);
        expect(t.ar.length, t.en.length);
        expect(t.sources, isNotEmpty);
      }
    });
  });

  test('destination ids are unique', () {
    expect(
      AssistantDestination.ids.toSet().length,
      AssistantDestination.values.length,
    );
  });

  test('instruction describes actions only when supported', () {
    String build(bool actions) => AssistantSystemInstruction.build(
      languageCode: 'en',
      toolNames: const [],
      today: '2026-11-30',
      canSeePrices: true,
      isFullAccess: true,
      actionsSupported: actions,
    );
    expect(build(true), contains('SENSITIVE'));
    expect(build(false), contains('can only LOOK THINGS UP'));
  });
}
