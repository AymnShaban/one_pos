/// Per-tool parameter metadata: which values are REQUIRED (the assistant must
/// ask for them), which have a default (used without asking, and stated),
/// how each is resolved (free text, enum, period phrase, lookup by name) and
/// the localized label + question.
///
/// The labels and questions here are MODEL-FACING prompt material (sent in
/// `missing_parameters` hints and used as the fallback question text); UI
/// strings such as quick-reply chips live in the translation JSON files
/// (`ai_assistant.option.*`, `ai_assistant.qr_*`).
library;

/// How a parameter value is obtained from the user.
enum ParamKind {
  /// Free text (searched by the endpoint itself).
  text,

  /// A whole number (e.g. an invoice number).
  integer,

  /// One of a fixed set of [ParamSpec.options] (quick-reply chips).
  choice,

  /// A period: natural phrase ("امبارح", "last week") or explicit dates.
  period,

  /// A NAME that must be resolved to one record through a lookup; several
  /// matches → the user chooses ([ToolErrorCode.ambiguousMatch]).
  lookup,
}

/// A localized string (ar / en / fr).
typedef L10n = Map<String, String>;

String pickLang(L10n text, String languageCode) =>
    text[languageCode] ?? text['en'] ?? text.values.first;

class ParamOption {
  const ParamOption(this.value, this.labelKey);

  /// The schema value (sent to the tool).
  final String value;

  /// Translation key of the chip label.
  final String labelKey;
}

class ParamSpec {
  const ParamSpec(
    this.name, {
    required this.kind,
    required this.label,
    required this.question,
    this.required = false,
    this.defaultText,
    this.schemaKeys,
    this.lookupVia,
    this.options = const [],
    this.validation,
  });

  /// Logical name (also the schema key unless [schemaKeys] is given).
  final String name;
  final ParamKind kind;
  final bool required;

  /// Model-facing description of the default (null = no default). A
  /// parameter with a default is NEVER asked for.
  final String? defaultText;

  /// Schema properties covered by this logical parameter (e.g. `period`
  /// covers `period`, `from_date`, `to_date`).
  final List<String>? schemaKeys;

  /// For [ParamKind.lookup]: what resolves the name (shown to the model).
  final String? lookupVia;

  final List<ParamOption> options;

  /// Model-facing validation rule (documentation + hints).
  final String? validation;

  final L10n label;
  final L10n question;

  List<String> get keys => schemaKeys ?? [name];

  Map<String, Object?> hint(String languageCode) => {
    'parameter': name,
    'label': pickLang(label, languageCode),
    'ask': pickLang(question, languageCode),
    'kind': kind.name,
    if (options.isNotEmpty) 'options': [for (final o in options) o.value],
    if (lookupVia != null) 'resolved_via': lookupVia,
    if (validation != null) 'rule': validation,
  };
}

// ── shared specs ───────────────────────────────────────────────────────────

const L10n _periodLabel = {'ar': 'الفترة', 'en': 'Period', 'fr': 'Période'};
const L10n _periodQuestion = {
  'ar': 'لأي فترة؟',
  'en': 'For which period?',
  'fr': 'Pour quelle période ?',
};

ParamSpec _period(String defaultText) => ParamSpec(
  'period',
  kind: ParamKind.period,
  label: _periodLabel,
  question: _periodQuestion,
  defaultText: defaultText,
  schemaKeys: const ['period', 'from_date', 'to_date'],
  validation:
      'natural phrase or yyyy-MM-dd dates; must not start in the future; at most one year',
);

const _limitLabel = {'ar': 'العدد', 'en': 'Count', 'fr': 'Nombre'};
const _limitQuestion = {
  'ar': 'كم عنصراً تريد؟',
  'en': 'How many?',
  'fr': 'Combien ?',
};

ParamSpec _limit(int def, {String name = 'limit'}) => ParamSpec(
  name,
  kind: ParamKind.integer,
  label: _limitLabel,
  question: _limitQuestion,
  defaultText: '$def',
);

const _branch = ParamSpec(
  'branch_name',
  kind: ParamKind.lookup,
  label: {'ar': 'الفرع', 'en': 'Branch', 'fr': 'Succursale'},
  question: {
    'ar': 'أي فرع؟',
    'en': 'Which branch?',
    'fr': 'Quelle succursale ?',
  },
  defaultText: 'all branches this user may see',
  lookupVia: 'branch list (get_store_setup kind=branches)',
);

const _productQuery = ParamSpec(
  'query',
  kind: ParamKind.text,
  required: true,
  label: {'ar': 'الصنف', 'en': 'Product', 'fr': 'Produit'},
  question: {
    'ar': 'أي صنف تقصد؟ (الاسم أو الكود أو الباركود)',
    'en': 'Which product? (name, code or barcode)',
    'fr': 'Quel produit ? (nom, code ou code-barres)',
  },
  validation: '2–60 characters',
);

const _customerQuery = ParamSpec(
  'query',
  kind: ParamKind.text,
  required: true,
  label: {'ar': 'العميل', 'en': 'Customer', 'fr': 'Client'},
  question: {
    'ar': 'أي عميل تقصد؟ (الاسم أو الكود)',
    'en': 'Which customer? (name or code)',
    'fr': 'Quel client ? (nom ou code)',
  },
  validation: '2–60 characters',
);

ParamSpec _productLookup({required bool required}) => ParamSpec(
  'product_name',
  kind: ParamKind.lookup,
  required: required,
  label: const {'ar': 'الصنف', 'en': 'Product', 'fr': 'Produit'},
  question: const {
    'ar': 'أي صنف تقصد؟',
    'en': 'Which product?',
    'fr': 'Quel produit ?',
  },
  defaultText: required ? null : 'all items',
  lookupVia: 'product lookup (several matches → the user chooses)',
  validation: '2–60 characters',
);

/// Every tool's parameters. Tools without an entry take no parameters.
class ToolParamCatalog {
  const ToolParamCatalog._();

  static final Map<String, List<ParamSpec>> specs = {
    'get_sales_overview': [_limit(7, name: 'recent_days')],
    'get_today_invoices': [_limit(10)],
    'get_invoice_details': const [
      ParamSpec(
        'invoice_number',
        kind: ParamKind.integer,
        required: true,
        label: {
          'ar': 'رقم الفاتورة',
          'en': 'Invoice number',
          'fr': 'Numéro de facture',
        },
        question: {
          'ar': 'ما رقم الفاتورة؟',
          'en': 'What is the invoice number?',
          'fr': 'Quel est le numéro de la facture ?',
        },
        validation: 'whole number ≥ 1 that exists',
      ),
    ],
    'search_products': [_productQuery, _limit(10)],
    'get_low_stock_items': [_limit(10)],
    'get_top_selling_items': [
      _limit(10),
      const ParamSpec(
        'sort_by',
        kind: ParamKind.choice,
        label: {'ar': 'الترتيب', 'en': 'Ranking', 'fr': 'Classement'},
        question: {
          'ar': 'الترتيب حسب الكمية أم الإيراد؟',
          'en': 'Rank by quantity or by revenue?',
          'fr': 'Classer par quantité ou par chiffre d\'affaires ?',
        },
        defaultText: 'quantity',
        options: [
          ParamOption('quantity', 'ai_assistant.option.sort_by.quantity'),
          ParamOption('revenue', 'ai_assistant.option.sort_by.revenue'),
        ],
      ),
    ],
    'search_customers': [_customerQuery, _limit(5)],
    'get_branch_profit': [_period('this month to date'), _branch],
    'get_sales_report': [_period('today'), _branch],
    'get_expenses_summary': [_period('this year to date'), _account(false)],
    'get_revenues_summary': [_period('this year to date'), _account(false)],
    'get_cash_movements': [_period('today')],
    'get_invoices_profit': [_period('today')],
    'get_items_profit': [_period('this month to date')],
    'get_item_movement': [
      _productLookup(required: true),
      _period('this month to date'),
    ],
    'get_stock_balance': [
      _productLookup(required: false),
      _period('this month to date'),
    ],
    'get_customer_statement': [
      const ParamSpec(
        'account_name',
        kind: ParamKind.lookup,
        required: true,
        label: {
          'ar': 'الحساب',
          'en': 'Customer or supplier',
          'fr': 'Client ou fournisseur',
        },
        question: {
          'ar': 'كشف حساب أي عميل أو مورد؟',
          'en': 'Statement of which customer or supplier?',
          'fr': 'Relevé de quel client ou fournisseur ?',
        },
        lookupVia: 'customer/supplier accounts (several matches → choose)',
        validation: '2–60 characters',
      ),
      _period('this month to date'),
    ],
    'get_customer_invoices': const [
      ParamSpec(
        'customer_name',
        kind: ParamKind.text,
        required: true,
        label: {'ar': 'العميل', 'en': 'Customer', 'fr': 'Client'},
        question: {
          'ar': 'فواتير أي عميل؟',
          'en': 'Invoices of which customer?',
          'fr': 'Les factures de quel client ?',
        },
        validation: '2–60 characters',
      ),
    ],
    'get_customer_balances': [
      const ParamSpec(
        'direction',
        kind: ParamKind.choice,
        label: {'ar': 'الاتجاه', 'en': 'Direction', 'fr': 'Sens'},
        question: {
          'ar': 'المستحق لنا أم المستحق علينا؟',
          'en': 'Owed to us or owed by us?',
          'fr': 'Ce qu\'on nous doit ou ce que nous devons ?',
        },
        defaultText: 'owed_to_us',
        options: [
          ParamOption(
            'owed_to_us',
            'ai_assistant.option.direction.owed_to_us',
          ),
          ParamOption(
            'owed_by_us',
            'ai_assistant.option.direction.owed_by_us',
          ),
        ],
      ),
      _limit(10),
    ],
    'get_store_setup': const [
      ParamSpec(
        'kind',
        kind: ParamKind.choice,
        required: true,
        label: {'ar': 'النوع', 'en': 'What to list', 'fr': 'Quoi afficher'},
        question: {
          'ar': 'ماذا تريد أن أعرض؟',
          'en': 'What would you like to see?',
          'fr': 'Que voulez-vous afficher ?',
        },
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

  static ParamSpec _account(bool required) => ParamSpec(
    'account_name',
    kind: ParamKind.lookup,
    required: required,
    label: const {'ar': 'الحساب', 'en': 'Account', 'fr': 'Compte'},
    question: const {
      'ar': 'أي حساب؟',
      'en': 'Which account?',
      'fr': 'Quel compte ?',
    },
    defaultText: 'the main account',
    lookupVia: 'account list (several matches → choose)',
  );

  static List<ParamSpec> of(String tool) => specs[tool] ?? const [];

  /// The spec covering schema key [key] of [tool], if any.
  static ParamSpec? forKey(String tool, String key) {
    for (final s in of(tool)) {
      if (s.keys.contains(key)) return s;
    }
    return null;
  }

  /// Specs whose default was applied because the model gave none of their
  /// keys → `{name: default}` (the model must mention the assumption).
  static Map<String, String> assumedDefaults(
    String tool,
    Map<String, Object?> rawArgs,
  ) => {
    for (final s in of(tool))
      if (s.defaultText != null &&
          !s.keys.any((k) => _present(rawArgs[k])) &&
          s.kind != ParamKind.integer) // counts are not worth mentioning
        s.name: s.defaultText!,
  };

  static bool _present(Object? v) =>
      v != null && !(v is String && v.trim().isEmpty);

  /// Appended to the tool description the model sees.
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

  /// [schema] with each property description extended with its rule.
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
