import 'tool_param_spec.dart';

const L10n _periodLabel = {
  'ar': 'الفترة',
  'en': 'Period',
  'fr': 'Période',
  'fa': 'دوره',
  'ur': 'مدت',
  'hi': 'अवधि',
};
const L10n _periodQuestion = {
  'ar': 'لأي فترة؟',
  'en': 'For which period?',
  'fr': 'Pour quelle période ?',
  'fa': 'برای کدام دوره؟',
  'ur': 'کس مدت کے لیے؟',
  'hi': 'किस अवधि के लिए?',
};

ParamSpec periodParam(String defaultText) => ParamSpec(
  'period',
  kind: ParamKind.period,
  label: _periodLabel,
  question: _periodQuestion,
  defaultText: defaultText,
  schemaKeys: const ['period', 'from_date', 'to_date'],
  validation:
      'natural phrase or yyyy-MM-dd dates; must not start in the future; at most one year',
);

const _limitLabel = {
  'ar': 'العدد',
  'en': 'Count',
  'fr': 'Nombre',
  'fa': 'تعداد',
  'ur': 'تعداد',
  'hi': 'संख्या',
};
const _limitQuestion = {
  'ar': 'كم عنصراً تريد؟',
  'en': 'How many?',
  'fr': 'Combien ?',
  'fa': 'چند تا؟',
  'ur': 'کتنے؟',
  'hi': 'कितने?',
};

ParamSpec limitParam(int def, {String name = 'limit'}) => ParamSpec(
  name,
  kind: ParamKind.integer,
  label: _limitLabel,
  question: _limitQuestion,
  defaultText: '$def',
);

const branchParam = ParamSpec(
  'branch_name',
  kind: ParamKind.lookup,
  label: {
    'ar': 'الفرع',
    'en': 'Branch',
    'fr': 'Succursale',
    'fa': 'شعبه',
    'ur': 'برانچ',
    'hi': 'शाखा',
  },
  question: {
    'ar': 'أي فرع؟',
    'en': 'Which branch?',
    'fr': 'Quelle succursale ?',
    'fa': 'کدام شعبه؟',
    'ur': 'کون سی برانچ؟',
    'hi': 'कौन सी शाखा?',
  },
  defaultText: 'all branches this user may see',
  lookupVia: 'branch list (get_store_setup kind=branches)',
);

const productQueryParam = ParamSpec(
  'query',
  kind: ParamKind.text,
  required: true,
  label: {
    'ar': 'الصنف',
    'en': 'Product',
    'fr': 'Produit',
    'fa': 'کالا',
    'ur': 'آئٹم',
    'hi': 'उत्पाद',
  },
  question: {
    'ar': 'أي صنف تقصد؟ (الاسم أو الكود أو الباركود)',
    'en': 'Which product? (name, code or barcode)',
    'fr': 'Quel produit ? (nom, code ou code-barres)',
    'fa': 'کدام کالا؟ (نام، کد یا بارکد)',
    'ur': 'کون سا آئٹم؟ (نام، کوڈ یا بارکوڈ)',
    'hi': 'कौन सा उत्पाद? (नाम, कोड या बारकोड)',
  },
  validation: '2–60 characters',
);

const customerQueryParam = ParamSpec(
  'query',
  kind: ParamKind.text,
  required: true,
  label: {
    'ar': 'العميل',
    'en': 'Customer',
    'fr': 'Client',
    'fa': 'مشتری',
    'ur': 'گاہک',
    'hi': 'ग्राहक',
  },
  question: {
    'ar': 'أي عميل تقصد؟ (الاسم أو الكود)',
    'en': 'Which customer? (name or code)',
    'fr': 'Quel client ? (nom ou code)',
    'fa': 'کدام مشتری؟ (نام یا کد)',
    'ur': 'کون سا گاہک؟ (نام یا کوڈ)',
    'hi': 'कौन सा ग्राहक? (नाम या कोड)',
  },
  validation: '2–60 characters',
);

ParamSpec productLookupParam({required bool required}) => ParamSpec(
  'product_name',
  kind: ParamKind.lookup,
  required: required,
  label: const {
    'ar': 'الصنف',
    'en': 'Product',
    'fr': 'Produit',
    'fa': 'کالا',
    'ur': 'آئٹم',
    'hi': 'उत्पाद',
  },
  question: const {
    'ar': 'أي صنف تقصد؟',
    'en': 'Which product?',
    'fr': 'Quel produit ?',
    'fa': 'کدام کالا؟',
    'ur': 'کون سا آئٹم؟',
    'hi': 'कौन सा उत्पाद?',
  },
  defaultText: required ? null : 'all items',
  lookupVia: 'product lookup (several matches → the user chooses)',
  validation: '2–60 characters',
);

ParamSpec accountParam(bool required) => ParamSpec(
  'account_name',
  kind: ParamKind.lookup,
  required: required,
  label: const {
    'ar': 'الحساب',
    'en': 'Account',
    'fr': 'Compte',
    'fa': 'حساب',
    'ur': 'اکاؤنٹ',
    'hi': 'खाता',
  },
  question: const {
    'ar': 'أي حساب؟',
    'en': 'Which account?',
    'fr': 'Quel compte ?',
    'fa': 'کدام حساب؟',
    'ur': 'کون سا اکاؤنٹ؟',
    'hi': 'कौन सा खाता?',
  },
  defaultText: 'the main account',
  lookupVia: 'account list (several matches → choose)',
);
