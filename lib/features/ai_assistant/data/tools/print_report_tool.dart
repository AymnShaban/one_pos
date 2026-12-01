import '../engine/assistant_actions.dart';
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'action_outcomes.dart';
import 'sales_report_query.dart';
import 'tool_dates.dart';
import 'tool_support.dart';

class PrintReportTool implements AssistantTool, AppActionTool {
  const PrintReportTool(this._query);

  final SalesReportQuery _query;

  static const String salesReport = 'sales_report';

  @override
  String get name => 'print_report';

  @override
  String get description =>
      'Prepares a report for PRINTING with the app\'s printing system and '
      'opens the print sheet (the user picks the printer and taps print). '
      'Use when the user asks to print a report ("اطبع تقرير مبيعات اليوم", '
      '"print today\'s sales report"). Supported report: sales_report (live '
      'sales report) for a period and optional branch. Default period: '
      'today. For any other report, open its screen with open_screen and '
      'tell the user to use its print button.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'report': {
        'type': 'string',
        'enum': [salesReport],
        'description': 'Which report to print.',
      },
      ...ToolDates.properties,
      'branch_name': SalesReportQuery.branchProperty,
    },
    'required': ['report'],
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.prices;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final port = ctx.requireActions;
    final fetched = await _query.fetch(args, ctx);
    final pages = fetched.response.pages;
    final from = ToolSupport.displayDate(fetched.range.from);
    final to = ToolSupport.displayDate(fetched.range.to);
    if (pages.isEmpty) {
      return {
        'printed': false,
        'from': from,
        'to': to,
        'reason': 'no_data',
        'note': 'There is no data for this period, so nothing was printed.',
      };
    }
    final outcome = await port.printReport(
      ReportPrintRequest(
        reportId: salesReport,
        from: fetched.range.from,
        to: fetched.range.to,
        payload: pages,
        branchNames: [
          for (final b in fetched.branches)
            ToolSupport.name(b.branchArName, b.branchEnName, ctx.languageCode),
        ],
      ),
    );
    ActionOutcomes.raise(outcome);
    return {
      'printed': true,
      'from': from,
      'to': to,
      'note':
          'The print sheet is open with the real report data; the user '
          'chooses the printer and taps print. Say this in one short line.',
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    if (r['printed'] != true) {
      return const EmptyResult(
        titleKey: 'ai_assistant.action.print_title',
        messageKey: 'ai_assistant.card_empty_period',
      );
    }
    return ActionResult(
      titleKey: 'ai_assistant.action.print_ready',
      kind: ActionKind.print,
      detail: '${r['from']} – ${r['to']}',
    );
  }
}
