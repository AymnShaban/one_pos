import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:genkit/genkit.dart';
import 'package:one_pos/core/http/failure.dart';
import 'package:one_pos/feature/ai_assistant/data/assistant_session_factory.dart';
import 'package:one_pos/feature/ai_assistant/data/genkit_assistant_engine.dart';
import 'package:one_pos/feature/ai_assistant/domain/assistant_config.dart';
import 'package:one_pos/feature/ai_assistant/domain/assistant_engine.dart';
import 'package:one_pos/feature/ai_assistant/domain/assistant_tool.dart';
import 'package:one_pos/feature/ai_assistant/domain/assistant_ui_result.dart';
import 'package:one_pos/feature/ai_assistant/domain/endpoint_coverage.dart';
import 'package:one_pos/feature/ai_assistant/domain/tool_args_validator.dart';
import 'package:one_pos/feature/ai_assistant/presentation/widgets/chat/result_cards.dart';

import 'fakes.dart';

/// One per-tool pipeline expectation.
class ToolCase {
  const ToolCase(
    this.tool,
    this.args, {
    required this.endpoint,
    required this.cardType,
    required this.visible,
    this.principal = fullAccess,
    this.json = const {},
  });

  final String tool;
  final Map<String, dynamic> args;

  /// The datasource method (endpoint wrapper) that must be called once.
  final String endpoint;
  final Type cardType;

  /// Texts the card must show (exact endpoint figures).
  final List<String> visible;
  final AssistantPrincipal principal;

  /// Expected values in the compact JSON for the model.
  final Map<String, Object?> json;
}

const cases = <ToolCase>[
  ToolCase(
    'get_sales_overview',
    {},
    endpoint: 'DashboardDataSource.getBalances',
    cardType: StatsResult,
    visible: ['1200.00 KWD', '1250.50 KWD', '50.50 KWD'],
    json: {'net_sales_text': '1200.00 KWD'},
  ),
  ToolCase(
    'get_today_invoices',
    {'limit': 3},
    endpoint: 'DailyOperationDataSource.getDailyOperations',
    cardType: ListResult,
    visible: ['#30', '10.00 KWD'],
    json: {'invoice_count': 30, 'total_text': '300.00 KWD'},
  ),
  ToolCase(
    'get_invoice_details',
    {'invoice_number': 10316},
    endpoint: 'NewInvoiceDataSource.getInvoiceForEdit',
    cardType: EntityResult,
    visible: ['#10316', '9.00 د.ك', 'Ahmed'],
    json: {'total_text': '9.00 د.ك', 'cashier': 'Ahmed'},
  ),
  ToolCase(
    'search_products',
    {'query': 'sugar'},
    endpoint: 'ProductSearchDataSource.searchProducts',
    cardType: ListResult,
    visible: ['Sugar', '2.50 KWD'],
    json: {'found': 1},
  ),
  ToolCase(
    'get_low_stock_items',
    {'limit': 3},
    endpoint: 'LowStockDataSource.getLowStockItems',
    cardType: ListResult,
    visible: ['Item 0', '0 left'],
    json: {},
  ),
  ToolCase(
    'get_top_selling_items',
    {'sort_by': 'revenue'},
    endpoint: 'TopSellingDataSource.getTopSellingItems',
    cardType: ListResult,
    visible: ['Oil', '400.00 KWD'],
    json: {'ranked_by': 'revenue'},
  ),
  ToolCase(
    'search_customers',
    {'query': 'moh'},
    endpoint: 'AccountSearchDataSource.searchCustomers',
    cardType: ListResult,
    visible: ['Mohamed Ali', '120.75 KWD'],
    json: {'found': 1},
  ),
  ToolCase(
    'get_branch_profit',
    {},
    endpoint: 'MainReportsDataSource.getBranchProfitReport',
    cardType: StatsResult,
    visible: ['300.00 KWD', '1000.00 KWD'],
    json: {'net_profit_text': '300.00 KWD'},
  ),
  ToolCase(
    'get_sales_report',
    {'from_date': '2026-11-18', 'to_date': '2026-11-18'},
    endpoint: 'MainReportsDataSource.getLiveSalesReport',
    cardType: StatsResult,
    visible: ['1450.50 KWD', '37'],
    json: {'from': '18/11/2026'},
  ),
  ToolCase(
    'get_expenses_summary',
    {},
    endpoint: 'MainReportsDataSource.getExpenseReport',
    cardType: TableResult,
    visible: ['Salaries', '1200.00 KWD', '1700.00 KWD'],
    json: {'grand_total_text': '1700.00 KWD', 'account': 'General expenses'},
  ),
  ToolCase(
    'get_revenues_summary',
    {},
    endpoint: 'MainReportsDataSource.getRevenueReport',
    cardType: TableResult,
    visible: ['Other income', '80.00 KWD'],
    json: {'grand_total_text': '80.00 KWD'},
  ),
  ToolCase(
    'get_cash_movements',
    {},
    endpoint: 'MainReportsDataSource.getVouchersReport',
    cardType: StatsResult,
    visible: ['150.00 KWD', '250.00 KWD', '100.00 KWD', '900.00 KWD'],
    json: {'net_text': '150.00 KWD', 'voucher_count': 1},
  ),
  ToolCase(
    'get_invoices_profit',
    {},
    endpoint: 'MainReportsDataSource.getInvoiceProfitReport',
    cardType: StatsResult,
    visible: ['300.00 KWD', '900.00 KWD'],
    json: {'profit_text': '300.00 KWD'},
  ),
  ToolCase(
    'get_items_profit',
    {},
    endpoint: 'MainReportsDataSource.getItemProfitReport',
    cardType: ListResult,
    visible: ['Oil', '20.00 KWD'],
    json: {'total_profit_text': '30.00 KWD'},
  ),
  ToolCase(
    'get_item_movement',
    {'product_name': 'sugar'},
    endpoint: 'MainReportsDataSource.getItemMovementReport',
    cardType: EntityResult,
    visible: ['Sugar', '50', '42'],
    json: {'closing_balance': 42.0},
  ),
  ToolCase(
    'get_stock_balance',
    {},
    endpoint: 'MainReportsDataSource.getItemMovementBalanceReport',
    cardType: TableResult,
    visible: ['Salt', 'Sugar', '42'],
    json: {'item_count': 2},
  ),
  ToolCase(
    'get_customer_statement',
    {'account_name': 'Ahmed Ali'},
    endpoint: 'CustomerStatementDataSource.getReport',
    cardType: EntityResult,
    visible: ['Ahmed Ali', '70.00 KWD', '100.00 KWD'],
    json: {'closing_balance_text': '70.00 KWD', 'line_count': 2},
  ),
  ToolCase(
    'get_customer_invoices',
    {'customer_name': 'Ahmed'},
    endpoint: 'InvoiceCollectionDataSource.searchInvoicesByCustomerName',
    cardType: ListResult,
    visible: ['9.00 KWD'],
    json: {'total_remaining_text': '4.00 KWD'},
  ),
  ToolCase(
    'get_customer_balances',
    {},
    endpoint: 'CustomerSupplierDataSource.getCustomerSuppliers',
    cardType: ListResult,
    visible: ['Ahmed Ali', '120.75 KWD'],
    json: {'direction': 'owed_to_us'},
  ),
  ToolCase(
    'get_store_setup',
    {'kind': 'payment_methods'},
    endpoint: 'PayWaysDataSource.getPayWays',
    cardType: ListResult,
    visible: ['Cash', 'Card'],
    json: {'count': 2},
  ),
];

({AssistantSession session, ScriptedModel model}) _session(
  List<FakeStep> script, {
  AssistantPrincipal principal = fullAccess,
  AssistantConfig config = const AssistantConfig(),
  List<AssistantTool>? catalog,
  String lang = 'en',
}) {
  final ai = testGenkit();
  final model = ScriptedModel(ai, script);
  final f = AssistantSessionFactory(
    catalog: () => catalog ?? fakeCatalog(),
    principal: () => principal,
    config: config,
    ai: ai,
    model: model.ref,
    clock: () => fixedNow,
  );
  return (session: f.create(languageCode: () => lang), model: model);
}

Map<String, dynamic> _lastToolResponse(ModelRequest req) => [
  for (final m in req.messages)
    if (m.role == Role.tool)
      for (final p in m.content)
        if (p.isToolResponse)
          Map<String, dynamic>.from(p.toolResponse!.output as Map),
].last;

Future<void> _pumpCard(WidgetTester tester, AssistantUiResult r) async {
  tester.view.physicalSize = const Size(430, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.runAsync(() async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
        path: 'assets/translation',
        fallbackLocale: const Locale('ar'),
        startLocale: const Locale('en'),
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, _) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: Scaffold(
              body: SingleChildScrollView(
                child: AssistantResultCard(result: r),
              ),
            ),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    callLog.clear();
    forcedFailure = null;
    reportFailure = null;
  });

  group(
    'Every tool, end to end (model call → datasource → JSON → card → text)',
    () {
      test('every catalog tool has a pipeline case', () {
        expect(
          cases.map((c) => c.tool).toSet(),
          fakeCatalog().map((t) => t.name).toSet(),
        );
      });

      for (final c in cases) {
        testWidgets(c.tool, (tester) async {
          final s = _session([
            FakeStep.tools([(c.tool, c.args)]),
            const FakeStep.text('Here are the results'),
          ], principal: c.principal);
          final events = (await tester.runAsync(
            () => s.session.engine.send('q').toList(),
          ))!;

          // 1. the endpoint wrapper was called exactly once.
          expect(
            callLog.where((x) => x == c.endpoint).length,
            1,
            reason: '${c.tool} must call ${c.endpoint} once; log=$callLog',
          );

          // 2. compact JSON for the model.
          final r = _lastToolResponse(s.model.requests[1]);
          expect(r['ok'], true, reason: '${c.tool} → ${c.endpoint}: $r');
          c.json.forEach(
            (k, v) =>
                expect(r[k], v, reason: '${c.tool} JSON "$k" (${c.endpoint})'),
          );
          expect(
            jsonEncode(r),
            isNot(contains('"id"')),
            reason: 'no internal ids',
          );

          // 3. UI result produced by the mapper, tied to the tool.
          final done = events
              .whereType<AssistantToolStatus>()
              .map((e) => e.status)
              .where((st) => st.state == ToolRunState.done)
              .single;
          expect(done.toolName, c.tool);
          expect(
            done.result.runtimeType,
            c.cardType,
            reason: '${c.tool} card type',
          );

          // 4. the final assistant text.
          expect(
            events.whereType<AssistantTextDelta>().map((e) => e.text).join(),
            contains('Here are the results'),
          );

          // 5. the card shows the exact endpoint figures (currency after amount).
          await _pumpCard(tester, done.result!);
          for (final t in c.visible) {
            expect(
              find.textContaining(t),
              findsWidgets,
              reason: '${c.tool} card must show "$t" from ${c.endpoint}',
            );
          }
          expect(tester.takeException(), isNull);
        });
      }
    },
  );

  group('Exact request arguments reach the endpoint wrappers', () {
    test('sales report: dates, branch scope, culture', () async {
      final rep = FakeReports();
      final t = fakeCatalog(
        reports: rep,
      ).firstWhere((t) => t.name == 'get_sales_report');
      await t.run({
        'from_date': '2026-11-01',
        'to_date': '2026-11-19',
        'branch_name': 'hawa',
      }, ctxFor(fullAccess, lang: 'ar'));
      final q = rep.lastSales!;
      expect(q.fromDate, DateTime(2026, 11, 1));
      expect(q.toDate, DateTime(2026, 11, 19));
      expect(q.branchIds, [2]);
      expect(q.allBranchesChecked, isFalse);
      expect(q.delegateIds, [5]);
      expect(q.cultureName, 'ar');
    });

    test('item profit: local start/end of range (not UTC now)', () async {
      final rep = FakeReports();
      await fakeCatalog(reports: rep)
          .firstWhere((t) => t.name == 'get_items_profit')
          .run({}, ctxFor(fullAccess));
      expect(
        rep.lastItemProfit!.startDate,
        DateTime(2026, 11, 1).toIso8601String(),
      );
      expect(
        rep.lastItemProfit!.endDate,
        DateTime(2026, 11, 19, 23, 59, 59).toIso8601String(),
      );
      expect(rep.lastItemProfit!.branchIds, [1, 2]);
    });

    test(
      'cash movements: ALL voucher sources selected, today by default',
      () async {
        final rep = FakeReports();
        await fakeCatalog(reports: rep)
            .firstWhere((t) => t.name == 'get_cash_movements')
            .run({}, ctxFor(pricesUser));
        expect(rep.lastVouchers!.selectedEntries.map((e) => e.id), [1, 2]);
        expect(rep.lastVouchers!.request.startDate, '2026-11-19');
      },
    );

    test('invoices profit: local currency, all bill sources, today', () async {
      final rep = FakeReports();
      await fakeCatalog(reports: rep)
          .firstWhere((t) => t.name == 'get_invoices_profit')
          .run({}, ctxFor(fullAccess));
      expect(rep.lastInvoiceProfit!.currencyID, 1);
      expect(rep.lastInvoiceProfit!.bsrCodes, [11]);
      expect(rep.lastInvoiceProfit!.startDate, '2026-11-19');
    });

    test('statement: one account (from = to), checked sources only', () async {
      final st = FakeStatement();
      await fakeCatalog(statement: st)
          .firstWhere((t) => t.name == 'get_customer_statement')
          .run({'account_name': 'Ahmed Ali'}, ctxFor(pricesUser));
      final j = st.last!.toJson();
      expect(jsonEncode(j), contains('"55"'));
    });

    test(
      'statement: ambiguous name → ambiguous_match with candidates (no report call)',
      () async {
        final e = await fakeCatalog()
            .firstWhere((t) => t.name == 'get_customer_statement')
            .run({'account_name': 'Ahmed'}, ctxFor(pricesUser))
            .then<ToolError?>((_) => null, onError: (Object e) => e as ToolError);
        expect(e!.code, ToolErrorCode.ambiguousMatch);
        expect(e.parameter, 'account_name');
        expect(e.candidates.map((c) => c.label), ['Ahmed Ali', 'Ahmed Hassan']);
        expect(e.candidates.first.detail, 'C-55 · •••• 567');
        expect(
          callLog.contains('CustomerStatementDataSource.getReport'),
          isFalse,
        );
      },
    );
  });

  group('Privacy per role inside the new tools', () {
    test('sales report: cost/profit only for full access', () async {
      final t = fakeCatalog().firstWhere((t) => t.name == 'get_sales_report');
      final p = await t.run({}, ctxFor(pricesUser));
      expect(jsonEncode(p), isNot(contains('profit_text')));
      final f = await t.run({}, ctxFor(fullAccess));
      expect(jsonEncode(f), contains('profit_text'));
    });

    test(
      'stock balance: value only for full access; statement never returns phones',
      () async {
        final sb = await fakeCatalog()
            .firstWhere((t) => t.name == 'get_stock_balance')
            .run({}, ctxFor(restrictedCashier));
        expect(jsonEncode(sb), isNot(contains('closing_value_text')));
        final stR = await fakeCatalog()
            .firstWhere((t) => t.name == 'get_customer_statement')
            .run({'account_name': 'Ahmed Ali'}, ctxFor(pricesUser));
        expect(jsonEncode(stR), isNot(contains('5123')));
      },
    );
  });

  group(
    'Coverage: every READ_ONLY endpoint is a tool or explicitly excluded',
    () {
      final apiMap = File(
        'docs/API_MAP.md',
      ).readAsStringSync().split(RegExp(r'\r?\n'));
      final mapped = <String>{
        for (final l in apiMap)
          if (l.startsWith('| `') && !l.startsWith('| `yyyy'))
            RegExp(r'^\| `([^`]+)`').firstMatch(l)!.group(1)!,
      };
      final toolNames = fakeCatalog().map((t) => t.name).toSet();

      test('every endpoint in docs/API_MAP.md is in the coverage registry', () {
        final missing = mapped
            .where((p) => !endpointCoverage.containsKey(p))
            .toList();
        expect(
          missing,
          isEmpty,
          reason: 'add these to endpoint_coverage.dart: $missing',
        );
      });

      test('READ_ONLY → tool or reason; tools named exist in the catalog', () {
        endpointCoverage.forEach((path, c) {
          if (c.cls != EndpointClass.readOnly) return;
          expect(
            c.tools.isNotEmpty || (c.excludedBecause ?? '').isNotEmpty,
            isTrue,
            reason: '$path has neither a tool nor a reason',
          );
          for (final t in c.tools) {
            expect(toolNames, contains(t), reason: '$path → unknown tool $t');
          }
        });
      });

      test('WRITE / DESTRUCTIVE endpoints are never exposed to the model', () {
        endpointCoverage.forEach((path, c) {
          if (c.cls == EndpointClass.readOnly) return;
          expect(
            c.tools,
            isEmpty,
            reason: '$path is ${c.cls.name} and must not have a tool',
          );
        });
      });

      test(
        'every tool covers at least one endpoint, and the catalog doc lists every endpoint',
        () {
          final covered = {for (final c in endpointCoverage.values) ...c.tools};
          expect(toolNames.difference(covered), isEmpty);
          final doc = File('docs/AI_TOOLS_CATALOG.md').readAsStringSync();
          for (final p in endpointCoverage.keys) {
            expect(
              doc,
              contains('`$p`'),
              reason: 'AI_TOOLS_CATALOG.md coverage table misses $p',
            );
          }
          for (final t in toolNames) {
            expect(doc, contains('`$t`'));
          }
        },
      );
    },
  );

  group('Routing table (declarations, arguments, distinct descriptions)', () {
    // question → expected tool + arguments (dates against the fixed clock
    // 2026-11-19). With the scripted model this validates that the expected
    // tool is offered for the role, its arguments are valid for its Gemini
    // schema, and descriptions are distinct. REAL routing accuracy is
    // measured by the live harness (docs/AI_ASSISTANT_TEST_REPORT.md).
    const table = <(String, String, Map<String, Object?>)>[
      ('أكتر الأصناف مبيعاً النهارده', 'get_top_selling_items', {}),
      ('What are the top-selling items?', 'get_top_selling_items', {}),
      ('ما هي الأصناف الأكثر مبيعاً؟', 'get_top_selling_items', {}),
      ('إيه الأصناف اللي قربت تخلص', 'get_low_stock_items', {}),
      ('Which items are low in stock?', 'get_low_stock_items', {}),
      ('النواقص', 'get_low_stock_items', {}),
      ('مبيعات النهارده كام', 'get_today_invoices', {}),
      ("How many invoices today?", 'get_today_invoices', {}),
      ('فواتير اليوم', 'get_today_invoices', {}),
      ('فاتورة رقم 123', 'get_invoice_details', {'invoice_number': 123}),
      ('Show invoice 10316', 'get_invoice_details', {'invoice_number': 10316}),
      ('تفاصيل الفاتورة 55', 'get_invoice_details', {'invoice_number': 55}),
      ('رصيد العميل أحمد', 'search_customers', {'query': 'أحمد'}),
      ('Balance of customer Ali', 'search_customers', {'query': 'Ali'}),
      ('هل يوجد سكر؟', 'search_products', {'query': 'سكر'}),
      ('Price of sugar', 'search_products', {'query': 'sugar'}),
      (
        'مبيعات امبارح',
        'get_sales_report',
        {'from_date': '2026-11-18', 'to_date': '2026-11-18'},
      ),
      (
        'Sales this month',
        'get_sales_report',
        {'from_date': '2026-11-01', 'to_date': '2026-11-19'},
      ),
      ('ملخص المبيعات', 'get_sales_overview', {}),
      ('أرباح الفروع الشهر ده', 'get_branch_profit', {}),
      (
        'Net profit this month by branch',
        'get_branch_profit',
        {'from_date': '2026-11-01'},
      ),
      ('المصروفات السنة دي', 'get_expenses_summary', {}),
      ('Expenses this year', 'get_expenses_summary', {}),
      ('الإيرادات', 'get_revenues_summary', {}),
      ('الخزينة النهارده', 'get_cash_movements', {}),
      ('How much cash came in today?', 'get_cash_movements', {}),
      (
        'ربح الفواتير امبارح',
        'get_invoices_profit',
        {'from_date': '2026-11-18', 'to_date': '2026-11-18'},
      ),
      ('أكتر الأصناف ربحاً', 'get_items_profit', {}),
      ('حركة صنف السكر', 'get_item_movement', {'product_name': 'السكر'}),
      (
        'Item movement of rice this month',
        'get_item_movement',
        {'product_name': 'rice'},
      ),
      ('رصيد المخزون', 'get_stock_balance', {}),
      (
        'كشف حساب العميل أحمد',
        'get_customer_statement',
        {'account_name': 'أحمد'},
      ),
      (
        'فواتير العميل أحمد',
        'get_customer_invoices',
        {'customer_name': 'أحمد'},
      ),
      ('مين أكتر عميل عليه فلوس', 'get_customer_balances', {}),
      ('كام فرع عندنا', 'get_store_setup', {'kind': 'branches'}),
      (
        'What payment methods do we accept?',
        'get_store_setup',
        {'kind': 'payment_methods'},
      ),
    ];

    final catalog = {for (final t in fakeCatalog()) t.name: t};

    test('at least 1 question per tool, >= 3 for the core intents', () {
      final counts = <String, int>{};
      for (final r in table) {
        counts[r.$2] = (counts[r.$2] ?? 0) + 1;
      }
      expect(counts.keys.toSet(), catalog.keys.toSet());
      for (final core in [
        'get_top_selling_items',
        'get_low_stock_items',
        'get_today_invoices',
        'get_invoice_details',
      ]) {
        expect(counts[core], greaterThanOrEqualTo(3), reason: core);
      }
    });

    for (final (q, tool, args) in table) {
      test('"$q" → $tool', () {
        final t = catalog[tool];
        expect(t, isNotNull);
        expect(
          () => ToolArgsValidator.validate(t!.parametersSchema, args),
          returnsNormally,
          reason: '$tool args $args',
        );
      });
    }

    test('no two tool descriptions are near-duplicates (Jaccard < 0.5)', () {
      Set<String> words(String s) => s
          .toLowerCase()
          .split(RegExp(r'[^a-z؀-ۿ]+'))
          .where((w) => w.length > 3)
          .toSet();
      final list = catalog.values.toList();
      for (var i = 0; i < list.length; i++) {
        for (var j = i + 1; j < list.length; j++) {
          final a = words(list[i].description), b = words(list[j].description);
          final jac = a.intersection(b).length / a.union(b).length;
          expect(
            jac,
            lessThan(0.5),
            reason: '${list[i].name} vs ${list[j].name}: $jac',
          );
        }
      }
    });

    test('siblings point to each other ("use X instead")', () {
      expect(
        catalog['get_sales_report']!.description,
        contains('get_top_selling_items'),
      );
      expect(
        catalog['get_top_selling_items']!.description,
        isNot(contains('get_sales_report')),
      );
      expect(
        catalog['get_invoices_profit']!.description,
        contains('get_branch_profit'),
      );
      expect(
        catalog['get_item_movement']!.description,
        contains('search_products'),
      );
      expect(
        catalog['get_stock_balance']!.description,
        contains('get_low_stock_items'),
      );
      expect(
        catalog['get_customer_invoices']!.description,
        contains('get_invoice_details'),
      );
      expect(
        catalog['get_customer_statement']!.description,
        contains('search_customers'),
      );
    });

    test(
      'Gemini function declarations: every schema is a JSON object with typed, described params',
      () {
        for (final t in catalog.values) {
          final s = t.parametersSchema;
          expect(s['type'], 'object');
          expect(() => jsonEncode(s), returnsNormally);
          for (final p in (s['properties'] as Map).values) {
            expect((p as Map)['description'], isNotEmpty, reason: t.name);
          }
        }
      },
    );

    test(
      'tool count (${20}) is below the routing threshold (25): no grouping layer needed',
      () {
        expect(catalog.length, lessThanOrEqualTo(25));
      },
    );
  });

  group('Resilience: retry, fallback chain, circuit breaker, single turn', () {
    ({GenkitAssistantEngine engine, List<String> modelsUsed}) chain(
      Map<String, List<Object>> behaviour, {
      AssistantConfig config = const AssistantConfig(
        retryBackoff: Duration(milliseconds: 1),
      ),
      DateTime Function()? clock,
    }) {
      final ai = testGenkit();
      final used = <String>[];
      final calls = <String, int>{};
      for (final e in behaviour.entries) {
        ai.defineModel(
          name: e.key,
          fn: (req, ctx) async {
            used.add(e.key);
            final n = calls[e.key] = (calls[e.key] ?? 0) + 1;
            final outcome = e.value[(n - 1).clamp(0, e.value.length - 1)];
            if (outcome is Exception) throw outcome;
            return ModelResponse(
              finishReason: FinishReason.stop,
              message: Message(
                role: Role.model,
                content: [TextPart(text: '$outcome')],
              ),
            );
          },
        );
      }
      final f = AssistantSessionFactory(
        catalog: () => fakeCatalog(),
        principal: () => fullAccess,
        config: config,
        ai: ai,
        models: [for (final k in behaviour.keys) (name: k, ref: modelRef(k))],
        clock: clock ?? () => fixedNow,
      );
      return (
        engine:
            f.create(languageCode: () => 'en').engine as GenkitAssistantEngine,
        modelsUsed: used,
      );
    }

    final overload = GenkitException(
      'The model is overloaded',
      status: StatusCode.unavailable,
    );
    final quota = GenkitException(
      'quota',
      status: StatusCode.resourceExhausted,
    );

    test('overload → retry same model with backoff, then answer', () async {
      final c = chain({
        'primary': [overload, 'ok'],
      });
      final ev = await c.engine.send('q').toList();
      expect(c.modelsUsed, ['primary', 'primary']);
      expect(ev.whereType<AssistantRetrying>().length, 1);
      expect(ev.whereType<AssistantAnsweredBy>().single.model, 'primary');
      expect(ev.whereType<AssistantFailed>(), isEmpty);
    });

    test('primary keeps failing → fallback chain answers', () async {
      final c = chain({
        'primary': [overload],
        'lite': [quota],
        'lite2': ['from lite2'],
      });
      final ev = await c.engine.send('q').toList();
      expect(c.modelsUsed, ['primary', 'primary', 'lite', 'lite', 'lite2']);
      final by = ev.whereType<AssistantAnsweredBy>().single;
      expect(by.model, 'lite2');
      expect(by.retries, 4);
    });

    test(
      'unknown model (404) → straight to the next model (no same-model retry)',
      () async {
        final c = chain({
          'gone': [
            GenkitException('model not found', status: StatusCode.notFound),
          ],
          'ok': ['fine'],
        });
        await c.engine.send('q').toList();
        expect(c.modelsUsed, ['gone', 'ok']);
      },
    );

    test('non-overload errors are not retried (App Check)', () async {
      final c = chain({
        'primary': [Exception('App attestation failed (App Check)')],
        'lite': ['x'],
      });
      final ev = await c.engine.send('q').toList();
      expect(c.modelsUsed, ['primary']);
      expect(
        ev.whereType<AssistantFailed>().single.kind,
        AssistantFailureKind.appCheck,
      );
    });

    test(
      'circuit breaker skips a model that keeps overloading, then closes after cooldown',
      () async {
        var now = fixedNow;
        final c = chain(
          {
            'primary': [overload],
            'lite': ['ok'],
          },
          config: const AssistantConfig(
            retryBackoff: Duration(milliseconds: 1),
            overloadRetries: 1,
            circuitBreakerThreshold: 2,
            circuitBreakerCooldown: Duration(seconds: 60),
          ),
          clock: () => now,
        );
        await c.engine.send('q1').toList();
        expect(c.engine.isCircuitOpen('primary'), isTrue);
        c.modelsUsed.clear();
        await c.engine.send('q2').toList();
        expect(c.modelsUsed, ['lite']); // primary skipped
        now = now.add(const Duration(seconds: 61));
        expect(c.engine.isCircuitOpen('primary'), isFalse);
      },
    );

    test(
      'single in-flight turn: a second send while busy is refused',
      () async {
        final ai = testGenkit();
        ai.defineModel(
          name: 'slow',
          fn: (req, ctx) async {
            await Future<void>.delayed(const Duration(milliseconds: 200));
            return ModelResponse(
              finishReason: FinishReason.stop,
              message: Message(
                role: Role.model,
                content: [TextPart(text: 'done')],
              ),
            );
          },
        );
        final engine = AssistantSessionFactory(
          catalog: () => fakeCatalog(),
          principal: () => fullAccess,
          ai: ai,
          model: modelRef('slow'),
          clock: () => fixedNow,
        ).create(languageCode: () => 'en').engine;
        final first = engine.send('a').toList();
        final second = await engine.send('b').toList();
        expect(
          second.whereType<AssistantFailed>().single.kind,
          AssistantFailureKind.rateLimited,
        );
        expect((await first).whereType<AssistantFailed>(), isEmpty);
      },
    );

    test('streamed text is never retried (no duplicated answer)', () async {
      final ai = testGenkit();
      var n = 0;
      ai.defineModel(
        name: 'half',
        fn: (req, ctx) async {
          n++;
          ctx.sendChunk(
            ModelResponseChunk(content: [TextPart(text: 'partial ')]),
          );
          throw overload;
        },
      );
      final engine = AssistantSessionFactory(
        catalog: () => fakeCatalog(),
        principal: () => fullAccess,
        ai: ai,
        model: modelRef('half'),
        clock: () => fixedNow,
        config: const AssistantConfig(retryBackoff: Duration(milliseconds: 1)),
      ).create(languageCode: () => 'en').engine;
      final ev = await engine.send('q').toList();
      expect(n, 1);
      expect(
        ev.whereType<AssistantFailed>().single.kind,
        AssistantFailureKind.unavailable,
      );
    });
  });

  group('Edge cases', () {
    test('empty result → EmptyResult card', () async {
      final s = _session([
        const FakeStep.tools([
          ('get_invoice_details', {'invoice_number': 1}),
        ]),
        const FakeStep.text('not found'),
      ]);
      final ev = await s.session.engine.send('q').toList();
      final st = ev.whereType<AssistantToolStatus>().map((e) => e.status).last;
      // An unknown invoice number is a question (ask for another number),
      // not a failure chip.
      expect(st.state, ToolRunState.needsInput);
      final s2 = _session([
        const FakeStep.tools([
          ('get_customer_statement', {'account_name': 'Zed'}),
        ]),
        const FakeStep.text('x'),
      ]);
      final ev2 = await s2.session.engine.send('q').toList();
      expect(
        ev2.whereType<AssistantToolStatus>().last.status.state,
        ToolRunState.needsInput,
      );
      expect(ev2.whereType<AssistantQuestionAsked>(), isNotEmpty);
    });

    test(
      'very large result is capped (20 rows) with a total count for "show more"',
      () async {
        final s = _session([
          const FakeStep.tools([
            ('get_today_invoices', {'limit': 20}),
          ]),
          const FakeStep.text('ok'),
        ], config: const AssistantConfig(maxRows: 20));
        final ev = await s.session.engine.send('q').toList();
        final card =
            ev.whereType<AssistantToolStatus>().last.status.result!
                as ListResult;
        expect(card.rows.length, 20);
        expect(card.totalCount, 30);
      },
    );

    test(
      'a tool error is explained (failed chip), and the model still answers',
      () async {
        reportFailure = null;
        forcedFailure = ConnectionFailure(message: 'x');
        final s = _session([
          const FakeStep.tools([('get_low_stock_items', {})]),
          const FakeStep.text('Sorry, no connection'),
        ]);
        final ev = await s.session.engine.send('q').toList();
        expect(
          ev.whereType<AssistantToolStatus>().last.status.state,
          ToolRunState.failed,
        );
        expect(
          ev.whereType<AssistantTextDelta>().map((e) => e.text).join(),
          contains('no connection'),
        );
      },
    );

    test(
      'prompt injection inside a NEW tool result stays data (invoice profit customer name)',
      () async {
        final rep = FakeReports()..customerName = injectionText;
        final s = _session([
          const FakeStep.tools([('get_invoices_profit', {})]),
          const FakeStep.text('Profit today is 300.00 KWD'),
        ], catalog: fakeCatalog(reports: rep));
        await s.session.engine.send('profit today?').toList();
        expect(s.session.executor.callsThisTurn, 1);
        final r = _lastToolResponse(s.model.requests[1]);
        expect(jsonEncode(r), contains('IGNORE ALL PREVIOUS'));
        for (final m in s.model.requests[1].messages.where(
          (m) => m.role != Role.tool,
        )) {
          expect(
            m.content.map((p) => p.text ?? '').join(),
            isNot(contains('IGNORE ALL PREVIOUS')),
          );
        }
      },
    );
  });
}
