// Evaluation cases for "ask for missing parameters", one per tool that has a
// REQUIRED parameter. Used by the Level A tests (scripted fake model, no
// network) in clarification_test.dart, and written so a live harness can
// replay the same prompts against the real model (see
// docs/AI_ASSISTANT_TEST_REPORT.md).

class ClarificationCase {
  const ClarificationCase({
    required this.tool,
    required this.parameter,
    required this.promptWithout,
    required this.assistantQuestion,
    required this.userAnswer,
    required this.answerArgs,
    required this.promptWith,
    required this.endpoint,
    this.partialArgs = const {},
  });

  final String tool;
  final String parameter;

  /// The user's question WITHOUT the required value.
  final String promptWithout;

  /// The question the (scripted) assistant asks.
  final String assistantQuestion;

  /// The user's answer.
  final String userAnswer;

  /// The arguments the tool must then be called with, exactly.
  final Map<String, Object?> answerArgs;

  /// The same request WITH the value (must be answered directly).
  final String promptWith;

  /// The datasource method (endpoint wrapper) that must be hit once.
  final String endpoint;

  /// What the model (wrongly) sends in the first call — never the value.
  final Map<String, Object?> partialArgs;
}

const kClarificationCases = [
  ClarificationCase(
    tool: 'get_invoice_details',
    parameter: 'invoice_number',
    promptWithout: 'show me the invoice',
    assistantQuestion: 'What is the invoice number?',
    userAnswer: '10316',
    answerArgs: {'invoice_number': 10316},
    promptWith: 'show me invoice 10316',
    endpoint: 'NewInvoiceDataSource.getInvoiceForEdit',
  ),
  ClarificationCase(
    tool: 'search_products',
    parameter: 'query',
    promptWithout: 'how much stock do we have of an item?',
    assistantQuestion: 'Which product? (name, code or barcode)',
    userAnswer: 'sugar',
    answerArgs: {'query': 'sugar'},
    promptWith: 'stock of sugar',
    endpoint: 'ProductSearchDataSource.searchProducts',
    partialArgs: {'limit': 5},
  ),
  ClarificationCase(
    tool: 'search_customers',
    parameter: 'query',
    promptWithout: "what is the customer's balance?",
    assistantQuestion: 'Which customer? (name or code)',
    userAnswer: 'Mohamed',
    answerArgs: {'query': 'Mohamed'},
    promptWith: 'balance of customer Mohamed',
    endpoint: 'AccountSearchDataSource.searchCustomers',
  ),
  ClarificationCase(
    tool: 'get_item_movement',
    parameter: 'product_name',
    promptWithout: 'item movement this month',
    assistantQuestion: 'Which product?',
    userAnswer: 'Sugar',
    answerArgs: {'product_name': 'Sugar', 'period': 'this month'},
    promptWith: 'movement of sugar this month',
    endpoint: 'MainReportsDataSource.getItemMovementReport',
    // The period was given; only the product is missing.
    partialArgs: {'period': 'this month'},
  ),
  ClarificationCase(
    tool: 'get_customer_statement',
    parameter: 'account_name',
    promptWithout: 'كشف حساب',
    assistantQuestion: 'كشف حساب أي عميل أو مورد؟',
    userAnswer: 'Ahmed Ali',
    answerArgs: {'account_name': 'Ahmed Ali'},
    promptWith: 'كشف حساب Ahmed Ali',
    endpoint: 'CustomerStatementDataSource.getReport',
  ),
  ClarificationCase(
    tool: 'get_customer_invoices',
    parameter: 'customer_name',
    promptWithout: 'فواتير العميل',
    assistantQuestion: 'فواتير أي عميل؟',
    userAnswer: 'Ahmed',
    answerArgs: {'customer_name': 'Ahmed'},
    promptWith: 'فواتير العميل Ahmed',
    endpoint: 'InvoiceCollectionDataSource.searchInvoicesByCustomerName',
  ),
  ClarificationCase(
    tool: 'get_store_setup',
    parameter: 'kind',
    promptWithout: 'list our setup',
    assistantQuestion: 'What would you like to see?',
    userAnswer: 'Branches',
    answerArgs: {'kind': 'branches'},
    promptWith: 'list our branches',
    endpoint: 'BranchDataSource.getBranches',
  ),
];
