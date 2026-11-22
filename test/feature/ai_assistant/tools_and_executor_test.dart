import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/http/failure.dart';
import 'package:one_pos/feature/ai_assistant/data/tools/local_currency_resolver.dart';
import 'package:one_pos/feature/ai_assistant/data/tools/tool_support.dart';
import 'package:one_pos/feature/ai_assistant/domain/assistant_config.dart';
import 'package:one_pos/feature/ai_assistant/domain/assistant_tool.dart';
import 'package:one_pos/feature/ai_assistant/domain/assistant_ui_result.dart';
import 'package:one_pos/feature/ai_assistant/domain/tool_executor.dart';
import 'package:one_pos/feature/ai_assistant/domain/tool_registry.dart';

import 'fakes.dart';

ToolExecutor executorFor(
  AssistantPrincipal Function() p, {
  List<AssistantTool>? catalog,
  AssistantConfig config = const AssistantConfig(),
  String lang = 'en',
}) => ToolExecutor(
  tools: ToolRegistry.forPrincipal(catalog ?? fakeCatalog(), p()),
  principal: p,
  config: config,
  languageCode: () => lang,
  clock: () => fixedNow,
);

/// A configurable test tool.
class _ProbeTool implements AssistantTool {
  _ProbeTool(this.behaviour);
  final Future<Map<String, Object?>> Function(int attempt) behaviour;
  @override
  ToolAccess get access => ToolAccess.authenticated;
  int attempts = 0;
  @override
  String get name => 'probe';
  @override
  String get description => 'probe';
  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {},
    'additionalProperties': false,
  };
  @override
  Future<Map<String, Object?>> run(Map<String, Object?> a, ToolCallContext c) =>
      behaviour(++attempts);
  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext c) => null;
}

void main() {
  tearDown(() => forcedFailure = null);

  group('Catalog schemas', () {
    final catalog = fakeCatalog();

    test('names are unique, stable snake_case', () {
      final names = catalog.map((t) => t.name).toList();
      expect(names.toSet().length, names.length);
      for (final n in names) {
        expect(n, matches(RegExp(r'^[a-z][a-z0-9_]{2,40}$')));
      }
      expect(names, [
        'get_sales_overview',
        'get_today_invoices',
        'get_invoice_details',
        'search_products',
        'get_low_stock_items',
        'get_top_selling_items',
        'search_customers',
        'get_branch_profit',
        'get_sales_report',
        'get_expenses_summary',
        'get_revenues_summary',
        'get_cash_movements',
        'get_invoices_profit',
        'get_items_profit',
        'get_item_movement',
        'get_stock_balance',
        'get_customer_statement',
        'get_customer_invoices',
        'get_customer_balances',
        'get_store_setup',
      ]);
    });

    for (final t in catalog) {
      test('${t.name}: schema is a strict, well-formed object', () {
        final s = t.parametersSchema;
        expect(s['type'], 'object');
        expect(s['additionalProperties'], false);
        final props = (s['properties'] as Map).cast<String, Object?>();
        for (final r in (s['required'] as List? ?? const [])) {
          expect(props.containsKey(r), isTrue, reason: 'required "$r"');
        }
        for (final e in props.entries) {
          final p = (e.value as Map).cast<String, Object?>();
          expect([
            'string',
            'integer',
            'number',
            'boolean',
          ], contains(p['type']));
          expect(
            (p['description'] as String?)?.isNotEmpty,
            isTrue,
            reason: '${e.key} needs a description for the model',
          );
          if (p['type'] == 'integer') {
            expect(p['maximum'] != null || p['minimum'] != null, isTrue);
            final d = p['default'] as int?;
            if (d != null) {
              expect(
                d,
                inInclusiveRange(
                  p['minimum'] as int? ?? d,
                  p['maximum'] as int? ?? d,
                ),
              );
            }
          }
          if (p['enum'] != null) {
            expect((p['enum'] as List), isNotEmpty);
            if (p['default'] != null) {
              expect(p['enum'] as List, contains(p['default']));
            }
          }
          if (p['type'] == 'string' && !(p['enum'] != null)) {
            expect(
              p['maxLength'] != null || p['pattern'] != null,
              isTrue,
              reason: 'free text must be bounded',
            );
          }
        }
        // JSON-serializable (sent verbatim to Gemini).
        expect(() => jsonEncode(s), returnsNormally);
        expect(t.description.length, greaterThan(40));
      });
    }

    test('every catalog tool is documented in docs/AI_TOOLS_CATALOG.md', () {
      final doc = File('docs/AI_TOOLS_CATALOG.md').readAsStringSync();
      for (final t in catalog) {
        expect(doc, contains('`${t.name}`'));
      }
    });

    test('v1 is read-only: no write/delete-sounding tool names', () {
      for (final t in catalog) {
        expect(
          t.name,
          isNot(
            matches(
              RegExp(
                r'(create|add|update|edit|delete|remove|void|refund|pay|print|close|post)',
              ),
            ),
          ),
        );
      }
    });
  });

  group('Registry per role', () {
    Set<String> names(AssistantPrincipal p) =>
        ToolRegistry.forPrincipal(fakeCatalog(), p).keys.toSet();

    test('guest gets nothing', () => expect(names(guest), isEmpty));

    test('restricted cashier: no money tools at all', () {
      expect(names(restrictedCashier), {
        'search_products',
        'get_low_stock_items',
        'get_top_selling_items',
        'search_customers',
        'get_item_movement',
        'get_stock_balance',
        'get_store_setup',
      });
    });

    test('price user: + sales/invoice tools, but no profit', () {
      final n = names(pricesUser);
      expect(
        n,
        containsAll([
          'get_sales_overview',
          'get_today_invoices',
          'get_invoice_details',
        ]),
      );
      expect(n, isNot(contains('get_branch_profit')));
    });

    test('full access: everything', () {
      expect(names(fullAccess).length, fakeCatalog().length);
    });

    test('duplicate names are rejected', () {
      final c = fakeCatalog();
      expect(
        () => ToolRegistry.forPrincipal([...c, c.first], fullAccess),
        throwsStateError,
      );
    });
  });

  group('Executor', () {
    test('valid call returns ok + data', () async {
      final r = await executorFor(
        () => fullAccess,
      ).execute('get_low_stock_items', {'limit': 3});
      expect(r['ok'], true);
      expect((r['items'] as List).length, 3);
    });

    test('defaults are applied', () async {
      final r = await executorFor(
        () => fullAccess,
      ).execute('get_low_stock_items', null);
      expect((r['items'] as List).length, 10);
    });

    group('argument validation', () {
      Future<Map<String, Object?>> call(String tool, Object? args) =>
          executorFor(() => fullAccess).execute(tool, args);

      test('missing required', () async {
        final r = await call('search_products', {});
        // A question for the user, not a failure (endpoint never called).
        expect(r['error'], 'missing_parameters');
        expect(r['missing'], ['query']);
        expect(r['detail'], contains('query'));
      });
      test('unknown argument', () async {
        final r = await call('get_low_stock_items', {
          'limit': 2,
          'drop_table': true,
        });
        expect(r['error'], 'invalid_arguments');
      });
      test('out of range', () async {
        expect(
          (await call('get_low_stock_items', {'limit': 500}))['error'],
          'invalid_arguments',
        );
        expect(
          (await call('get_low_stock_items', {'limit': 0}))['error'],
          'invalid_arguments',
        );
      });
      test('wrong type', () async {
        expect(
          (await call('get_invoice_details', {
            'invoice_number': 'abc',
          }))['error'],
          'invalid_arguments',
        );
      });
      test('bad enum', () async {
        expect(
          (await call('get_top_selling_items', {'sort_by': 'profit'}))['error'],
          'invalid_arguments',
        );
      });
      test('bad date pattern', () async {
        expect(
          (await call('get_branch_profit', {
            'from_date': '19/11/2026',
          }))['error'],
          'invalid_arguments',
        );
      });
      test('too short / too long text', () async {
        expect(
          (await call('search_products', {'query': 'a'}))['error'],
          'invalid_arguments',
        );
        expect(
          (await call('search_products', {'query': 'x' * 61}))['error'],
          'invalid_arguments',
        );
      });
      test('non-object arguments', () async {
        expect(
          (await call('search_products', 'sugar'))['error'],
          'invalid_arguments',
        );
      });
      test('numeric strings are normalized', () async {
        final r = await call('get_low_stock_items', {'limit': '2'});
        expect((r['items'] as List).length, 2);
      });
    });

    test('unknown tool', () async {
      final r = await executorFor(
        () => fullAccess,
      ).execute('drop_database', {});
      expect(r['error'], 'unknown_tool');
    });

    test(
      'a tool not registered for the role is unknown to that executor',
      () async {
        final r = await executorFor(
          () => restrictedCashier,
        ).execute('get_branch_profit', {});
        expect(r['error'], 'unknown_tool');
      },
    );

    test('permission re-checked at execution time (user changed)', () async {
      var who = fullAccess;
      final ex = executorFor(() => who); // registered as full access
      who = restrictedCashier; // e.g. logout / different user
      final r = await ex.execute('get_branch_profit', {});
      expect(r['error'], 'permission_denied');
      who = guest;
      expect(
        (await ex.execute('get_low_stock_items', {}))['error'],
        'permission_denied',
      );
    });

    test('per-turn tool call cap', () async {
      final ex = executorFor(
        () => fullAccess,
        config: const AssistantConfig(maxToolCallsPerTurn: 2),
      );
      ex.startTurn();
      expect((await ex.execute('get_low_stock_items', {}))['ok'], true);
      expect((await ex.execute('get_low_stock_items', {}))['ok'], true);
      final third = await ex.execute('get_low_stock_items', {});
      expect(third['error'], 'too_many_tool_calls');
      ex.startTurn();
      expect((await ex.execute('get_low_stock_items', {}))['ok'], true);
    });

    test('row cap truncates any list and reports it', () async {
      final ex = executorFor(
        () => fullAccess,
        config: const AssistantConfig(maxRows: 5),
      );
      final r = await ex.execute('get_today_invoices', {'limit': 20});
      expect((r['invoices'] as List).length, 5);
      expect(r['invoices_truncated'], true);
      expect(r['invoices_total_count'], 20);
    });

    test('timeout → timeout error after one retry', () async {
      final probe = _ProbeTool((_) => Completer<Map<String, Object?>>().future);
      final ex = executorFor(
        () => fullAccess,
        catalog: [probe],
        config: const AssistantConfig(
          toolTimeout: Duration(milliseconds: 20),
          toolRetries: 1,
        ),
      );
      final r = await ex.execute('probe', {});
      expect(r['error'], 'timeout');
      expect(probe.attempts, 2);
    });

    test('transient failure is retried, then succeeds', () async {
      final probe = _ProbeTool((attempt) async {
        if (attempt == 1) throw const ToolError(ToolErrorCode.network);
        return {'value': attempt};
      });
      final r = await executorFor(
        () => fullAccess,
        catalog: [probe],
      ).execute('probe', {});
      expect(r['ok'], true);
      expect(r['value'], 2);
    });

    test('non-transient failure is not retried', () async {
      final probe = _ProbeTool(
        (_) async => throw const ToolError(ToolErrorCode.notFound),
      );
      final r = await executorFor(
        () => fullAccess,
        catalog: [probe],
      ).execute('probe', {});
      expect(r['error'], 'not_found');
      expect(probe.attempts, 1);
    });

    test('a crashing tool never leaks its exception text', () async {
      final probe = _ProbeTool(
        (_) async => throw StateError('secret token abc123 at http://10.0.0.1'),
      );
      final r = await executorFor(
        () => fullAccess,
        catalog: [probe],
      ).execute('probe', {});
      expect(r['error'], 'internal_error');
      expect(jsonEncode(r), isNot(contains('abc123')));
      expect(jsonEncode(r), isNot(contains('10.0.0.1')));
    });

    test('activity listener brackets the call', () async {
      final events = <String>[];
      final ex = executorFor(() => fullAccess)
        ..onActivity = (n, run) => events.add('$n:$run');
      await ex.execute('get_low_stock_items', {});
      expect(events, ['get_low_stock_items:true', 'get_low_stock_items:false']);
    });

    group('Failure → error mapping (datasource Left)', () {
      final cases = <Failure, String>{
        ConnectionFailure(message: 'x'): 'network_unavailable',
        NetworkFailure(message: 'x'): 'network_unavailable',
        RequestTimeOutFailure(message: 'x'): 'timeout',
        UnauthorizedFailure(message: 'x'): 'session_expired',
        ServerFailure(message: 'Internal SQL error at db01'): 'server_error',
      };
      cases.forEach((failure, code) {
        test('${failure.runtimeType} → $code', () async {
          forcedFailure = failure;
          final r = await executorFor(
            () => fullAccess,
          ).execute('get_low_stock_items', {});
          expect(r['ok'], false);
          expect(r['error'], code);
          expect(jsonEncode(r), isNot(contains('db01')));
        });
      });
    });
  });

  group('Tool outputs: privacy for restricted roles', () {
    String dump(Map<String, Object?> m) => jsonEncode(m);

    test('products: no price for a user without showPrice', () async {
      final r = await executorFor(
        () => restrictedCashier,
      ).execute('search_products', {'query': 'sugar'});
      expect(r['ok'], true);
      expect(dump(r), isNot(contains('price_text')));
      expect(dump(r), isNot(contains('2.50')));
      expect(r['prices_hidden'], isNotNull);
      expect((r['products'] as List).single['stock_quantity'], 42);
    });

    test(
      'products: price shown (currency after amount) when allowed',
      () async {
        final r = await executorFor(
          () => pricesUser,
        ).execute('search_products', {'query': 'sugar'});
        expect((r['products'] as List).single['price_text'], '2.50 KWD');
      },
    );

    test(
      'customers: balance hidden, phone masked, address never returned',
      () async {
        final r = await executorFor(
          () => restrictedCashier,
        ).execute('search_customers', {'query': 'moh'});
        final s = dump(r);
        expect(s, isNot(contains('balance_text')));
        expect(s, isNot(contains('120.75')));
        expect(s, isNot(contains('5123')));
        expect(s, isNot(contains('Hawally')));
        expect((r['customers'] as List).single['phone_masked'], '•••• 567');
      },
    );

    test(
      'customers: balance shown when allowed, still no address / id',
      () async {
        final r = await executorFor(
          () => pricesUser,
        ).execute('search_customers', {'query': 'moh'});
        final c = (r['customers'] as List).single as Map;
        expect(c['balance_text'], '120.75 KWD');
        expect(dump(r), isNot(contains('Hawally')));
        expect(c.containsKey('AccountID'), isFalse);
        expect(dump(r), isNot(contains('"55"')));
      },
    );

    test(
      'top selling: revenue hidden / revenue ranking refused without prices',
      () async {
        final ex = executorFor(() => restrictedCashier);
        final r = await ex.execute('get_top_selling_items', {});
        expect(dump(r), isNot(contains('revenue_text')));
        final byRev = await ex.execute('get_top_selling_items', {
          'sort_by': 'revenue',
        });
        expect(byRev['error'], 'permission_denied');
      },
    );

    test(
      'top selling: revenue ranking done app-side (server only sees qty)',
      () async {
        final top = FakeTopSelling();
        final r = await executorFor(
          () => pricesUser,
          catalog: fakeCatalog(topSelling: top),
        ).execute('get_top_selling_items', {'sort_by': 'revenue'});
        expect(top.lastSortBy, 'qty');
        expect(((r['items'] as List).first as Map)['name'], 'Oil');
      },
    );

    test(
      'sales overview: cash/account balances only for full access',
      () async {
        final p = await executorFor(
          () => pricesUser,
        ).execute('get_sales_overview', {});
        expect(dump(p), isNot(contains('cash_on_hand_text')));
        expect(dump(p), isNot(contains('suppliers_balance_text')));
        final f = await executorFor(
          () => fullAccess,
        ).execute('get_sales_overview', {});
        expect(f['cash_on_hand_text'], '900.00 KWD');
      },
    );

    test(
      'invoice details: no customer phone, no internal invoice id',
      () async {
        final r = await executorFor(
          () => pricesUser,
        ).execute('get_invoice_details', {'invoice_number': 10316});
        final s = dump(r);
        expect(s, isNot(contains('0500000000')));
        expect(s, isNot(contains('"invoiceId"')));
        expect(s, isNot(contains('99')));
      },
    );
  });

  group('Tool outputs: data and money formatting', () {
    test(
      'invoice details resolve id from number; money uses the invoice currency after the amount',
      () async {
        final inv = FakeInvoices();
        final r = await executorFor(
          () => pricesUser,
          catalog: fakeCatalog(invoices: inv),
        ).execute('get_invoice_details', {'invoice_number': 10316});
        expect(inv.lastId, 99);
        expect(r['total_text'], '9.00 د.ك');
        expect(r['subtotal_text'], '9.25 د.ك');
        expect(r['discount_text'], '0.25 د.ك');
        expect(r['paid_text'], '10.00 د.ك');
        expect(r['date'], '19/11/2026');
        expect(r['payment_methods'], ['Cash']);
        expect((r['items'] as List).length, 20); // capped
        expect(r['items_truncated'], true);
        expect(r['item_count'], 30);
      },
    );

    test('unknown invoice number → not_found (no invented invoice)', () async {
      final r = await executorFor(
        () => pricesUser,
      ).execute('get_invoice_details', {'invoice_number': 1});
      expect(r['error'], 'not_found');
    });

    test('Arabic names in Arabic, English in English', () async {
      final ar = await executorFor(
        () => pricesUser,
        lang: 'ar',
      ).execute('get_invoice_details', {'invoice_number': 10316});
      expect(((ar['items'] as List).first as Map)['name'], 'صنف 0');
      expect(ar['payment_methods'], ['نقدي']);
    });

    test('every *_text money field is "amount currency"', () async {
      final ex = executorFor(() => fullAccess);
      final results = [
        await ex.execute('get_sales_overview', {}),
        await ex.execute('get_today_invoices', {}),
        await ex.execute('get_branch_profit', {}),
      ];
      final moneyRe = RegExp(r'^-?\d+\.\d{2} KWD$');
      void walk(Object? v, String key) {
        if (v is Map) {
          v.forEach((k, x) => walk(x, k as String));
        } else if (v is List) {
          for (final x in v) {
            walk(x, key);
          }
        } else if (key.endsWith('_text')) {
          expect(v, matches(moneyRe), reason: key);
        }
      }

      for (final r in results) {
        expect(r['ok'], true, reason: '$r');
        walk(r, '');
      }
    });

    test(
      'no local currency known → amount only, never an invented currency',
      () async {
        final ex = executorFor(
          () => fullAccess,
          catalog: fakeCatalog(currency: LocalCurrencyResolver.fixed('')),
        );
        final r = await ex.execute('get_sales_overview', {});
        expect(r['sales_total_text'], '1250.50');
      },
    );

    test(
      'branch profit: defaults to month-to-date, skips deactivated / filters by name',
      () async {
        final reports = FakeReports();
        final ex = executorFor(
          () => fullAccess,
          catalog: fakeCatalog(reports: reports),
        );
        final r = await ex.execute('get_branch_profit', {});
        expect(reports.last!.fromDate, DateTime(2026, 11, 1));
        expect(reports.last!.toDate, DateTime(2026, 11, 19));
        expect(reports.last!.branchIDs, [1, 2]);
        expect(r['net_profit_text'], '300.00 KWD');
        await ex.execute('get_branch_profit', {'branch_name': 'hawa'});
        expect(reports.last!.branchIDs, [2]);
        final none = await ex.execute('get_branch_profit', {
          'branch_name': 'zzz',
        });
        expect(none['error'], 'not_found');
        final bad = await ex.execute('get_branch_profit', {
          'from_date': '2026-11-10',
          'to_date': '2026-11-01',
        });
        expect(bad['error'], 'invalid_arguments');
      },
    );

    test('branch scope: only allowed branches are queried', () async {
      final reports = FakeReports();
      const scoped = AssistantPrincipal(
        isAuthenticated: true,
        isFullAccess: false,
        canSeePrices: true,
        allowedBranchIds: {2},
      );
      final tool = fakeCatalog(
        reports: reports,
      ).firstWhere((t) => t.name == 'get_branch_profit');
      await tool.run({}, ctxFor(scoped));
      expect(reports.last!.branchIDs, [2]);
    });
  });

  test('ToolSupport helpers', () {
    expect(ToolSupport.maskPhone(null), isNull);
    expect(ToolSupport.maskPhone('12'), '•••');
    expect(ToolSupport.ymd(DateTime(2026, 1, 5)), '2026-01-05');
    expect(ToolSupport.name('', 'Rice', 'ar'), 'Rice');
  });
}
