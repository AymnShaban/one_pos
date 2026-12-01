import 'tool_param_presets.dart';
import 'tool_param_spec.dart';
import 'tool_param_texts.dart';

class ToolParamCatalog {
  const ToolParamCatalog._();

  static final Map<String, List<ParamSpec>> specs = {
    'get_sales_overview': [limitParam(7, name: 'recent_days')],
    'get_today_invoices': [limitParam(10)],
    'get_invoice_details': const [
      ParamSpec(
        'invoice_number',
        kind: ParamKind.integer,
        required: true,
        label: catalogLabel1,
        question: catalogQuestion2,
        validation: 'whole number ≥ 1 that exists',
      ),
    ],
    'search_products': [productQueryParam, limitParam(10)],
    'get_low_stock_items': [limitParam(10)],
    'get_top_selling_items': [
      limitParam(10),
      const ParamSpec(
        'sort_by',
        kind: ParamKind.choice,
        label: catalogLabel3,
        question: catalogQuestion4,
        defaultText: 'quantity',
        options: [
          ParamOption('quantity', 'ai_assistant.option.sort_by.quantity'),
          ParamOption('revenue', 'ai_assistant.option.sort_by.revenue'),
        ],
      ),
    ],
    'search_customers': [customerQueryParam, limitParam(5)],
    'get_branch_profit': [periodParam('this month to date'), branchParam],
    'get_sales_report': [periodParam('today'), branchParam],
    'get_expenses_summary': [
      periodParam('this year to date'),
      accountParam(false),
    ],
    'get_revenues_summary': [
      periodParam('this year to date'),
      accountParam(false),
    ],
    'get_cash_movements': [periodParam('today')],
    'get_invoices_profit': [periodParam('today')],
    'get_items_profit': [periodParam('this month to date')],
    'get_item_movement': [
      productLookupParam(required: true),
      periodParam('this month to date'),
    ],
    'get_stock_balance': [
      productLookupParam(required: false),
      periodParam('this month to date'),
    ],
    'get_customer_statement': [
      const ParamSpec(
        'account_name',
        kind: ParamKind.lookup,
        required: true,
        label: catalogLabel5,
        question: catalogQuestion6,
        lookupVia: 'customer/supplier accounts (several matches → choose)',
        validation: '2–60 characters',
      ),
      periodParam('this month to date'),
    ],
    'get_customer_invoices': const [
      ParamSpec(
        'customer_name',
        kind: ParamKind.text,
        required: true,
        label: catalogLabel7,
        question: catalogQuestion8,
        validation: '2–60 characters',
      ),
    ],
    'get_customer_balances': [
      const ParamSpec(
        'direction',
        kind: ParamKind.choice,
        label: catalogLabel9,
        question: catalogQuestion10,
        defaultText: 'owed_to_us',
        options: [
          ParamOption('owed_to_us', 'ai_assistant.option.direction.owed_to_us'),
          ParamOption('owed_by_us', 'ai_assistant.option.direction.owed_by_us'),
        ],
      ),
      limitParam(10),
    ],
    'get_store_setup': const [
      ParamSpec(
        'kind',
        kind: ParamKind.choice,
        required: true,
        label: catalogLabel11,
        question: catalogQuestion12,
        options: [
          ParamOption('branches', 'ai_assistant.option.kind.branches'),
          ParamOption('stores', 'ai_assistant.option.kind.stores'),
          ParamOption(
            'payment_methods',
            'ai_assistant.option.kind.payment_methods',
          ),
          ParamOption('currencies', 'ai_assistant.option.kind.currencies'),
          ParamOption('categories', 'ai_assistant.option.kind.categories'),
        ],
      ),
    ],
  };

  static List<ParamSpec> of(String tool) => specs[tool] ?? const [];

  static ParamSpec? forKey(String tool, String key) {
    for (final s in of(tool)) {
      if (s.keys.contains(key)) return s;
    }
    return null;
  }

  static Map<String, String> assumedDefaults(
    String tool,
    Map<String, Object?> rawArgs,
  ) => {
    for (final s in of(tool))
      if (s.defaultText != null &&
          !s.keys.any((k) => _present(rawArgs[k])) &&
          s.kind != ParamKind.integer)
        s.name: s.defaultText!,
  };

  static bool _present(Object? v) =>
      v != null && !(v is String && v.trim().isEmpty);

  static String describe(String tool) {
    final list = of(tool);
    if (list.isEmpty) return '';
    final parts = [
      for (final s in list)
        s.required
            ? '${s.name}: REQUIRED (${s.kind.name}) — if the user has not '
                  'given it, do NOT guess: ask them with ask_user'
            : s.defaultText != null
            ? '${s.name}: optional, default ${s.defaultText} (use it without '
                  'asking and say so)'
            : '${s.name}: optional',
    ];
    return ' Parameters — ${parts.join('; ')}.';
  }

  static Map<String, Object?> augmentSchema(
    String tool,
    Map<String, Object?> schema,
  ) {
    final props = (schema['properties'] as Map?)?.cast<String, Object?>();
    if (props == null || props.isEmpty) return schema;
    final out = <String, Object?>{};
    props.forEach((key, value) {
      final spec = forKey(tool, key);
      final p = Map<String, Object?>.from(value as Map);
      if (spec != null) {
        final extra = spec.required
            ? 'REQUIRED. Never invent it: if the user did not say it, ask.'
            : spec.kind == ParamKind.lookup
            ? 'A NAME, resolved by lookup; several matches → the user chooses.'
            : null;
        if (extra != null) {
          p['description'] = '${p['description'] ?? ''} $extra'.trim();
        }
      }
      out[key] = p;
    });
    return {...schema, 'properties': out};
  }
}
