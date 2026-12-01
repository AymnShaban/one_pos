import '../engine/assistant_actions.dart';
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'action_outcomes.dart';

class OpenScreenTool implements AssistantTool, AppActionTool {
  const OpenScreenTool();

  static const String toolName = 'open_screen';

  @override
  String get name => toolName;

  @override
  String get description =>
      'Opens a screen of the app for the user. Use ONLY when the user asks to '
      'open / go to / show a screen ("افتح تقرير المبيعات", "open settings", '
      '"روح للمخزون"). destination must be one of the listed ids: tabs '
      '(home, pos, entries, employee_affairs, settings), report screens '
      '(live_sales_report = sales report, branch_profit_report, '
      'invoice_profit_report, invoice_items_profit_report, revenue_analysis, '
      'expense_analysis, items_movement_report, vouchers_movement_report, '
      'inventory = stock taking, items_balance_report = stock balance, '
      'account_statement) and help screens (support, faq). Never invent a '
      'destination; if none fits, say so.';

  @override
  Map<String, Object?> get parametersSchema => {
    'type': 'object',
    'properties': {
      'destination': {
        'type': 'string',
        'enum': AssistantDestination.ids,
        'description': 'The screen to open.',
      },
    },
    'required': ['destination'],
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.authenticated;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final destination = AssistantDestination.byId(
      args['destination'] as String?,
    );
    if (destination == null) {
      throw const ToolError(
        ToolErrorCode.invalidArguments,
        parameter: 'destination',
        detail: 'unknown destination',
      );
    }
    final outcome = await ctx.requireActions.navigate(destination);
    ActionOutcomes.raise(outcome);
    return {
      'opened': destination.id,
      'title_key': destination.titleKey,
      'note':
          'The screen is now open for the user. Confirm it in one short '
          'line; do not describe its contents.',
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) =>
      ActionResult(
        titleKey: 'ai_assistant.action.navigated',
        kind: ActionKind.navigation,
        detailKey: '${r['title_key']}',
      );
}
