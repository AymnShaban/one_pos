import '../../../basket/basket_imports.dart' show PayWaysDataSource;
import '../../../invoice_setup/invoice_setup_imports.dart'
    show BranchDataSource;
import '../../../main_reports/shared/data/datasources/reports_lookup_data_source.dart';
import '../../../new_invoice/new_invoice_imports.dart' show CategoryDataSource;
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'tool_support.dart';

class StoreSetupTool implements AssistantTool {
  StoreSetupTool(this._branches, this._lookup, this._payWays, this._categories);
  final BranchDataSource _branches;
  final ReportsLookupDataSource _lookup;
  final PayWaysDataSource _payWays;
  final CategoryDataSource _categories;

  @override
  String get name => 'get_store_setup';

  @override
  String get description =>
      'Lists the business setup: branches, stores/warehouses, payment '
      'methods, currencies or product categories (names only). Use for "كام '
      'فرع عندنا", "what payment methods do we accept", "list categories". '
      'Not for figures.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'kind': {
        'type': 'string',
        'description': 'What to list.',
        'enum': [
          'branches',
          'stores',
          'payment_methods',
          'currencies',
          'categories',
        ],
      },
    },
    'required': ['kind'],
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.authenticated;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final lang = ctx.languageCode;
    final kind = args['kind'] as String;
    final List<String> names = switch (kind) {
      'branches' => [
        for (final b in ToolSupport.unwrap(await _branches.getBranches()))
          if (!b.deactivated && ctx.principal.isBranchAllowed(b.branchId))
            ToolSupport.name(b.branchArName, b.branchEnName, lang),
      ],
      'stores' => [
        for (final s in ToolSupport.unwrap(await _lookup.getStores()))
          if (!s.stoped)
            ToolSupport.name(s.codeAndArabicName, s.codeAndEnglishName, lang),
      ],
      'payment_methods' => [
        for (final p in ToolSupport.unwrap(await _payWays.getPayWays()))
          if (p.showInSales) ToolSupport.name(p.arName, p.enName, lang),
      ],
      'currencies' => [
        for (final c in ToolSupport.unwrap(await _lookup.getCurrencies()))
          '${ToolSupport.name(c.currencyName, c.currencyEName, lang)} (${c.currencySymbol.trim()})',
      ],
      _ => [
        for (final c in ToolSupport.unwrap(
          await _categories.getMainCategories(),
        ))
          ToolSupport.name(c.categoryArName, c.categoryEnName, lang),
      ],
    };
    final clean = names.where((n) => n.trim().isNotEmpty).toList();
    return {'kind': kind, 'count': clean.length, 'names': clean};
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) {
    final names = (r['names'] as List? ?? const []).cast<Object?>();
    final kind = '${r['kind']}';
    if (names.isEmpty) {
      return EmptyResult(titleKey: 'ai_assistant.card_setup_$kind');
    }
    final icon = switch (kind) {
      'branches' => ResultIcon.branch,
      'stores' => ResultIcon.store,
      'payment_methods' => ResultIcon.payment,
      'currencies' => ResultIcon.money,
      _ => ResultIcon.category,
    };
    return ListResult(
      titleKey: 'ai_assistant.card_setup_$kind',
      titleArgs: {'count': '${r['count']}'},
      totalCount: r['count'] as int?,
      rows: [for (final n in names) ListRow(icon: icon, title: '$n')],
    );
  }
}
