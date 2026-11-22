# AI Assistant — Tool Catalog (v2 + clarifying questions)

TheOne POS (`one_pos`) · 2026-11-19 · source of truth: `lib/feature/ai_assistant/data/tools/*.dart`
and `lib/feature/ai_assistant/domain/tool_parameters.dart` (parameter metadata).
The parameter and coverage tables below are **generated from that code**;
`tools_and_executor_test.dart`, `tool_pipeline_test.dart` and `clarification_test.dart` check
that every tool, endpoint and required parameter appears here and matches the schemas.

## Rules applied

- **READ-ONLY.** No create / update / delete / refund / void / pay / print / close tools. Write
  actions are a documented, disabled extension point ("propose → confirm", see the end).
- **Existing datasources only**, resolved from get_it (`AiAssistantServiceLocator`): same Dio,
  auth interceptor and `Either<Failure,T>` mapping as the screens. No raw HTTP. (The app has no
  use-case/repository layer — blocs call datasources directly — so tools do the same.)
- **Permissions** use the app's only *verified* signals (`PermissionService`):

  | Access | Rule |
  |---|---|
  | `authenticated` | logged-in user |
  | `prices` | `fullAccess` **or** `showPrice` |
  | `fullAccess` | `fullAccess` only (costs, profit, cash and account balances) |

  A tool is registered only if the user's access allows it, and `ToolExecutor` re-checks at
  execution time. `ask_user` can never ask for data of a tool the user cannot use, nor for secrets.
- **Small outputs:** row cap 20, no internal ids, no addresses, phones masked to the last 3
  digits, money pre-formatted (`*_text`, currency after the amount).
- **Per-turn limits** (`AssistantConfig`): ≤ 5 tool calls per message (clarification errors and
  `ask_user` count), ≤ 6 model turns, ≤ 2 invalid answers per question (`maxClarifications`),
  20 s timeout per attempt, 1 retry for network/timeout.

## Asking instead of guessing

- **Required** parameters are declared in each JSON schema's `required` list, and the tool and
  property descriptions the model sees say "REQUIRED … if the user has not given it, do NOT guess:
  ask them with ask_user".
- **Defaults** (period, limit, sort, branch = all permitted branches) are applied **without
  asking**. Successful results carry `assumed_defaults` and the model states them in one short
  phrase ("Showing today's sales").
- **Defense in depth:** if the model calls a tool anyway without a required value, or with an invalid
  one, the executor does **not** call the endpoint and returns one of these structured errors:

  | Error | When | Extra fields |
  |---|---|---|
  | `missing_parameters` | required value(s) absent — ALL listed at once | `missing`, `hints` (label, localized question, kind, options), `known_arguments` |
  | `invalid_arguments` + `parameter` | bad number / date / unknown period / start in the future | `detail`, `hints` |
  | `ambiguous_match` | a NAME matched several records (customer, product, branch, account) | `candidates` [{label, detail: code · masked phone}] |
  | `not_found` + `parameter` | a NAME / number matched nothing | `detail` (ask for another spelling) |

  A matching question (with chips for options, candidates or periods) is emitted to the chat, and the
  pending request is recorded. The same error twice in one message tells the model to stop calling
  tools. After 2 invalid answers the model is told to offer to cancel, and a Cancel chip is shown.
- **`ask_user`** (built in, no endpoint): `{question, kind: free_text|choice|period, choices[≤8],
  tool, parameters[]}`. It shows the question as a normal assistant bubble with quick-reply chips,
  and the model then replies with only that question.
- **Pending request:** the tool, the arguments collected so far and the values still needed are
  re-sent in the system instruction on every attempt, so retries and fallback models keep them.
  Cleared on completion, cancel, topic change and "clear chat". The last successful call is also
  sent, so "and yesterday?" reuses it.

## Tools

| Tool | Access | What it answers | Parameters and how the assistant asks |
|---|---|---|---|
| `get_sales_overview` | `prices` | Home-dashboard sales totals, recent days, months | `recent_days` = 7 (not asked) |
| `get_today_invoices` | `prices` | Today's invoices: count, total, latest | `limit` = 10 (not asked) |
| `get_invoice_details` | `prices` | ONE invoice by number: items, totals, payments | **`invoice_number` required** — asks: “What is the invoice number?” |
| `search_products` | `authenticated` | Find products: stock, category, price (if allowed) | **`query` required** — asks: “Which product? (name, code or barcode)”<br>`limit` = 10 (not asked) |
| `get_low_stock_items` | `authenticated` | Items running low | `limit` = 10 (not asked) |
| `get_top_selling_items` | `authenticated` | Best sellers by quantity / revenue | `limit` = 10 (not asked)<br>`sort_by` = quantity (not asked, stated) |
| `search_customers` | `authenticated` | Find customers + balance (if allowed) | **`query` required** — asks: “Which customer? (name or code)”<br>`limit` = 5 (not asked) |
| `get_branch_profit` | `fullAccess` | Sales, cost, gross / net profit per branch | `period` = this month to date (not asked, stated)<br>`branch_name` = all branches this user may see (not asked, stated); name → lookup, several → user chooses |
| `get_sales_report` | `prices` | Sales for any date range / one branch | `period` = today (not asked, stated)<br>`branch_name` = all branches this user may see (not asked, stated); name → lookup, several → user chooses |
| `get_expenses_summary` | `fullAccess` | Expense analysis by account | `period` = this year to date (not asked, stated)<br>`account_name` = the main account (not asked, stated); name → lookup, several → user chooses |
| `get_revenues_summary` | `fullAccess` | Revenue analysis by account | `period` = this year to date (not asked, stated)<br>`account_name` = the main account (not asked, stated); name → lookup, several → user chooses |
| `get_cash_movements` | `prices` | Receipts / payments / net for a range | `period` = today (not asked, stated) |
| `get_invoices_profit` | `fullAccess` | Profit per sales invoice | `period` = today (not asked, stated) |
| `get_items_profit` | `fullAccess` | Profit per item | `period` = this month to date (not asked, stated) |
| `get_item_movement` | `authenticated` | In / out / balance of ONE product | **`product_name` required** — asks; name → lookup, several → user chooses<br>`period` = this month to date (not asked, stated) |
| `get_stock_balance` | `authenticated` | Opening / in / out / closing stock | `product_name` = all items (not asked, stated); name → lookup, several → user chooses<br>`period` = this month to date (not asked, stated) |
| `get_customer_statement` | `prices` | Account statement of ONE customer / supplier | **`account_name` required** — asks; name → lookup, several → user chooses<br>`period` = this month to date (not asked, stated) |
| `get_customer_invoices` | `prices` | Invoices of a customer (by name) | **`customer_name` required** — asks: “Invoices of which customer?” |
| `get_customer_balances` | `prices` | Top debtor / creditor balances | `direction` = owed_to_us (not asked, stated)<br>`limit` = 10 (not asked) |
| `get_store_setup` | `authenticated` | Branches, stores, payment methods, currencies, categories | **`kind` required** — asks with option chips |
| `ask_user` | `authenticated` | Built in: asks the user ONE short question (+ quick replies) | `question` required; `kind`, `choices`, `tool`, `parameters` optional; never secrets |

## Parameter details

### `get_sales_overview`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `recent_days` | no | 7 | integer | العدد · Count · Nombre | كم عنصراً تريد؟ · How many? · Combien ? | — |

### `get_today_invoices`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `limit` | no | 10 | integer | العدد · Count · Nombre | كم عنصراً تريد؟ · How many? · Combien ? | — |

### `get_invoice_details`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `invoice_number` | **yes** — never guessed | — | integer | رقم الفاتورة · Invoice number · Numéro de facture | ما رقم الفاتورة؟ · What is the invoice number? · Quel est le numéro de la facture ? | whole number ≥ 1 that exists |

### `search_products`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `query` | **yes** — never guessed | — | text | الصنف · Product · Produit | أي صنف تقصد؟ (الاسم أو الكود أو الباركود) · Which product? (name, code or barcode) · Quel produit ? (nom, code ou code-barres) | 2–60 characters |
| `limit` | no | 10 | integer | العدد · Count · Nombre | كم عنصراً تريد؟ · How many? · Combien ? | — |

### `get_low_stock_items`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `limit` | no | 10 | integer | العدد · Count · Nombre | كم عنصراً تريد؟ · How many? · Combien ? | — |

### `get_top_selling_items`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `limit` | no | 10 | integer | العدد · Count · Nombre | كم عنصراً تريد؟ · How many? · Combien ? | — |
| `sort_by` | no | quantity | choice; options: `quantity`, `revenue` | الترتيب · Ranking · Classement | الترتيب حسب الكمية أم الإيراد؟ · Rank by quantity or by revenue? · Classer par quantité ou par chiffre d'affaires ? | — |

### `search_customers`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `query` | **yes** — never guessed | — | text | العميل · Customer · Client | أي عميل تقصد؟ (الاسم أو الكود) · Which customer? (name or code) · Quel client ? (nom ou code) | 2–60 characters |
| `limit` | no | 5 | integer | العدد · Count · Nombre | كم عنصراً تريد؟ · How many? · Combien ? | — |

### `get_branch_profit`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `period` (`period`, `from_date`, `to_date`) | no | this month to date | period; phrase resolved by `PeriodResolver`; chips Today / Yesterday / This week / This month / Custom | الفترة · Period · Période | لأي فترة؟ · For which period? · Pour quelle période ? | natural phrase or yyyy-MM-dd dates; must not start in the future; at most one year |
| `branch_name` | no | all branches this user may see | lookup; via branch list (get_store_setup kind=branches) | الفرع · Branch · Succursale | أي فرع؟ · Which branch? · Quelle succursale ? | — |

### `get_sales_report`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `period` (`period`, `from_date`, `to_date`) | no | today | period; phrase resolved by `PeriodResolver`; chips Today / Yesterday / This week / This month / Custom | الفترة · Period · Période | لأي فترة؟ · For which period? · Pour quelle période ? | natural phrase or yyyy-MM-dd dates; must not start in the future; at most one year |
| `branch_name` | no | all branches this user may see | lookup; via branch list (get_store_setup kind=branches) | الفرع · Branch · Succursale | أي فرع؟ · Which branch? · Quelle succursale ? | — |

### `get_expenses_summary`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `period` (`period`, `from_date`, `to_date`) | no | this year to date | period; phrase resolved by `PeriodResolver`; chips Today / Yesterday / This week / This month / Custom | الفترة · Period · Période | لأي فترة؟ · For which period? · Pour quelle période ? | natural phrase or yyyy-MM-dd dates; must not start in the future; at most one year |
| `account_name` | no | the main account | lookup; via account list (several matches → choose) | الحساب · Account · Compte | أي حساب؟ · Which account? · Quel compte ? | — |

### `get_revenues_summary`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `period` (`period`, `from_date`, `to_date`) | no | this year to date | period; phrase resolved by `PeriodResolver`; chips Today / Yesterday / This week / This month / Custom | الفترة · Period · Période | لأي فترة؟ · For which period? · Pour quelle période ? | natural phrase or yyyy-MM-dd dates; must not start in the future; at most one year |
| `account_name` | no | the main account | lookup; via account list (several matches → choose) | الحساب · Account · Compte | أي حساب؟ · Which account? · Quel compte ? | — |

### `get_cash_movements`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `period` (`period`, `from_date`, `to_date`) | no | today | period; phrase resolved by `PeriodResolver`; chips Today / Yesterday / This week / This month / Custom | الفترة · Period · Période | لأي فترة؟ · For which period? · Pour quelle période ? | natural phrase or yyyy-MM-dd dates; must not start in the future; at most one year |

### `get_invoices_profit`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `period` (`period`, `from_date`, `to_date`) | no | today | period; phrase resolved by `PeriodResolver`; chips Today / Yesterday / This week / This month / Custom | الفترة · Period · Période | لأي فترة؟ · For which period? · Pour quelle période ? | natural phrase or yyyy-MM-dd dates; must not start in the future; at most one year |

### `get_items_profit`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `period` (`period`, `from_date`, `to_date`) | no | this month to date | period; phrase resolved by `PeriodResolver`; chips Today / Yesterday / This week / This month / Custom | الفترة · Period · Période | لأي فترة؟ · For which period? · Pour quelle période ? | natural phrase or yyyy-MM-dd dates; must not start in the future; at most one year |

### `get_item_movement`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `product_name` | **yes** — never guessed | — | lookup; via product lookup (several matches → the user chooses) | الصنف · Product · Produit | أي صنف تقصد؟ · Which product? · Quel produit ? | 2–60 characters |
| `period` (`period`, `from_date`, `to_date`) | no | this month to date | period; phrase resolved by `PeriodResolver`; chips Today / Yesterday / This week / This month / Custom | الفترة · Period · Période | لأي فترة؟ · For which period? · Pour quelle période ? | natural phrase or yyyy-MM-dd dates; must not start in the future; at most one year |

### `get_stock_balance`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `product_name` | no | all items | lookup; via product lookup (several matches → the user chooses) | الصنف · Product · Produit | أي صنف تقصد؟ · Which product? · Quel produit ? | 2–60 characters |
| `period` (`period`, `from_date`, `to_date`) | no | this month to date | period; phrase resolved by `PeriodResolver`; chips Today / Yesterday / This week / This month / Custom | الفترة · Period · Période | لأي فترة؟ · For which period? · Pour quelle période ? | natural phrase or yyyy-MM-dd dates; must not start in the future; at most one year |

### `get_customer_statement`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `account_name` | **yes** — never guessed | — | lookup; via customer/supplier accounts (several matches → choose) | الحساب · Customer or supplier · Client ou fournisseur | كشف حساب أي عميل أو مورد؟ · Statement of which customer or supplier? · Relevé de quel client ou fournisseur ? | 2–60 characters |
| `period` (`period`, `from_date`, `to_date`) | no | this month to date | period; phrase resolved by `PeriodResolver`; chips Today / Yesterday / This week / This month / Custom | الفترة · Period · Période | لأي فترة؟ · For which period? · Pour quelle période ? | natural phrase or yyyy-MM-dd dates; must not start in the future; at most one year |

### `get_customer_invoices`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `customer_name` | **yes** — never guessed | — | text | العميل · Customer · Client | فواتير أي عميل؟ · Invoices of which customer? · Les factures de quel client ? | 2–60 characters |

### `get_customer_balances`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `direction` | no | owed_to_us | choice; options: `owed_to_us`, `owed_by_us` | الاتجاه · Direction · Sens | المستحق لنا أم المستحق علينا؟ · Owed to us or owed by us? · Ce qu'on nous doit ou ce que nous devons ? | — |
| `limit` | no | 10 | integer | العدد · Count · Nombre | كم عنصراً تريد؟ · How many? · Combien ? | — |

### `get_store_setup`

| Parameter | Required | Default | Kind / how it is resolved | Label (ar · en · fr) | Question asked (ar · en · fr) | Validation |
|---|---|---|---|---|---|---|
| `kind` | **yes** — never guessed | — | choice; options: `branches`, `stores`, `payment_methods`, `currencies`, `categories` | النوع · What to list · Quoi afficher | ماذا تريد أن أعرض؟ · What would you like to see? · Que voulez-vous afficher ? | — |

## Natural periods (`period` argument → `PeriodResolver`)

Resolved against the app clock; the week starts on **Saturday**. A future end is clamped to today; a
future start, an impossible date or an unknown phrase → `invalid_arguments` on `period` (the
assistant asks again with period chips).

| Phrase (examples) | Range on Thu 2026-11-19 |
|---|---|
| النهارده · اليوم · today · aujourd'hui | 19/11 |
| امبارح · أمس · yesterday · hier · "وامبارح؟" | 18/11 |
| أول امبارح · the day before yesterday · avant-hier | 17/11 |
| الأسبوع ده · this week · cette semaine | 14/11 – 19/11 |
| الأسبوع اللي فات · last week · la semaine dernière | 07/11 – 13/11 |
| الشهر ده · this month · ce mois-ci | 01/11 – 19/11 |
| الشهر اللي فات · last month · le mois dernier | 01/10 – 31/10 |
| السنة اللي فاتت · last year | 2025 |
| آخر ٧ أيام · last 7 days · les 7 derniers jours | 13/11 – 19/11 |
| من ١ لـ ١٥ · from 1 to 15 · du 1 au 15 (+ "الشهر اللي فات") | 01/11 – 15/11 (01/10 – 15/10) |
| 2026-11-01 to 2026-11-15 · 01/11/2026 - 15/11/2026 | as given |

## Endpoint coverage (generated from `endpoint_coverage.dart`)

| Endpoint | Class | Tool(s) / reason it is excluded |
|---|---|---|
| `Device/GetDeviceConfig` | write | never exposed (write) |
| `Device/CheckDeviceActivate` | readOnly | activation-server technical check (device licence), not business data |
| `Device/DeviceDeactivate` | destructive | never exposed (destructive) |
| `/api/Auth/login` | readOnly | authentication with credentials — never exposed to a model |
| `/api/Areas` | readOnly | address lookup of an unreachable registration widget (dead UI) |
| `/api/Areas/GetAreaByGovernorateId` | readOnly | address lookup of an unreachable registration widget (dead UI) |
| `/api/Governorates` | readOnly | address lookup of an unreachable registration widget (dead UI) |
| `/api/Dashboard/balances` | readOnly | `get_sales_overview`, `get_cash_movements` |
| `/api/BLI/GetTodayBills` | readOnly | `get_today_invoices` |
| `/api/MTI/GetLowStockItems` | readOnly | `get_low_stock_items` |
| `/api/MTI/GetTopSellingItems` | readOnly | `get_top_selling_items` |
| `/api/Category/GetMainCategory` | readOnly | `get_store_setup` |
| `/api/Category/GetSubCategory` | readOnly | POS browsing lookup (needs parent/branch ids); categories are covered by get_store_setup |
| `/api/Product/GetByCategory` | readOnly | POS paging by category + customer account id; duplicate of search_products |
| `/api/Product/GetProductsByPatternIdAndGroupIdV1` | readOnly | POS grid by pattern/group ids; duplicate of search_products |
| `/api/Product/GetAllProductsByFilterToAllGroups` | readOnly | `search_products` |
| `/api/Product/by-barcode/{barcode}` | readOnly | `search_products` |
| `/api/GBranch/GetCompanyBranchesByUserIDV2` | readOnly | `get_sales_report`, `get_store_setup` |
| `/api/BSR/GetInvoiceSettingByBranchID` | readOnly | configuration/picker used only by WRITE screens (creating vouchers/entries/invoices); not business data |
| `/api/Currency/GetCurrencies` | readOnly | `get_store_setup`, `get_invoices_profit` |
| `/api/PayWay/GetPayWays` | readOnly | `get_store_setup` |
| `/api/SalesInvoice/PostInvoice` | write | never exposed (write) |
| `/api/SalesInvoice/GetLastInvoiceByInvoiceID` | readOnly | next-number preview used while creating an invoice (WRITE flow helper) |
| `/api/SalesInvoice/Edit` | write | never exposed (write) |
| `/api/SalesInvoice/GetInvoiceForEdit` | readOnly | `get_invoice_details` |
| `/api/ACI/GetCustomersAccountToEmployee` | readOnly | `search_customers` |
| `api/Voucher/InvoiceCollecting` | write | never exposed (write) |
| `api/Voucher/UpdateInvoiceCollecting` | write | never exposed (write) |
| `api/VoucherSettings/GetReceiptsVouchersTypes` | readOnly | configuration/picker used only by WRITE screens (creating vouchers/entries/invoices); not business data |
| `api/VoucherSettings/GetReceiptsVouchersTypesByBranchID` | readOnly | configuration/picker used only by WRITE screens (creating vouchers/entries/invoices); not business data |
| `api/SalesInvoice/GetSalesInvoiceByNumber` | readOnly | `get_invoice_details` |
| `api/SalesInvoice/GetSalesInvoiceByCustomerName` | readOnly | `get_customer_invoices` |
| `api/SalesInvoice/GetAllSalesInvoicesByCustomerID` | readOnly | needs an internal customer id; the same data by name is get_customer_invoices |
| `/api/Invoices` | readOnly | legacy invoices list; its screen is unreachable and the contract is unverified |
| `/api/Invoices/Delete/{id}` | destructive | never exposed (destructive) |
| `/api/Reports` | readOnly | legacy summary report; its screen is unreachable and the contract is unverified |
| `/api/BLI/add` | write | never exposed (write) |
| `/api/Store/GetStores` | readOnly | `get_store_setup` |
| `/api/CustomerAccounts/main-accounts` | readOnly | account-tree picker for statement filters (internal lookup) |
| `/api/CustomerAccounts/all-customers-suppliers` | readOnly | `get_customer_statement`, `get_customer_balances` |
| `/api/CustomerAccounts/report-sources` | readOnly | `get_customer_statement` |
| `/api/CustomerAccounts/report` | readOnly | `get_customer_statement` |
| `/api/Entry/EtsTypes` | readOnly | configuration/picker used only by WRITE screens (creating vouchers/entries/invoices); not business data |
| `/api/Entry/Vouchers` | readOnly | configuration/picker used only by WRITE screens (creating vouchers/entries/invoices); not business data |
| `/api/Entry/EtsDetails/{frmNum}` | readOnly | configuration/picker used only by WRITE screens (creating vouchers/entries/invoices); not business data |
| `/api/Entry/AllAccounts` | readOnly | configuration/picker used only by WRITE screens (creating vouchers/entries/invoices); not business data |
| `/api/Entry/FillAccountList` | readOnly | configuration/picker used only by WRITE screens (creating vouchers/entries/invoices); not business data |
| `/api/Entry/AccountBalance/{acId}` | readOnly | needs an internal account id; balances are covered by search_customers / get_customer_balances / get_customer_statement |
| `/api/Entry/PostEntry` | write | never exposed (write) |
| `/api/EntryJour/SaveJournalEntry` | write | never exposed (write) |
| `/api/EntryJour/EtsPatterns/by-voucher-type` | readOnly | configuration/picker used only by WRITE screens (creating vouchers/entries/invoices); not business data |
| `/api/SalMov1Reports` | readOnly | `get_sales_report` |
| `/api/AccountMenu/GetReport` | readOnly | `get_branch_profit` |
| `/api/BillRevenue/report` | readOnly | `get_invoices_profit` |
| `/api/BillRevenue/Material-profit-report` | readOnly | `get_items_profit` |
| `/api/ExpendedAnalysis/report-details` | readOnly | `get_expenses_summary` |
| `/api/RevenuesAnalysis/BuildReports` | readOnly | `get_revenues_summary` |
| `/api/MTI/GetMaterialMotion` | readOnly | `get_item_movement` |
| `/api/ProductMnu/GetGroupMotion` | readOnly | `get_stock_balance` |
| `/api/EtMovement/report` | readOnly | `get_cash_movements` |
| `/api/GBranch` | readOnly | `get_branch_profit`, `get_items_profit` |
| `/api/CostCenter/GetCostCenters` | readOnly | internal filter lookup for report screens (ids for request building); no business question needs it, and it exposes staff/customer lists |
| `/api/Employee` | readOnly | internal filter lookup for report screens (ids for request building); no business question needs it, and it exposes staff/customer lists |
| `/api/BillRevenue/customers` | readOnly | internal filter lookup for report screens (ids for request building); no business question needs it, and it exposes staff/customer lists |
| `/api/BillRevenue/users` | readOnly | internal filter lookup for report screens (ids for request building); no business question needs it, and it exposes staff/customer lists |
| `/api/BillRevenue/bill-sources` | readOnly | `get_invoices_profit` |
| `/api/BillRevenue/parent-accounts` | readOnly | internal filter lookup for report screens (ids for request building); no business question needs it, and it exposes staff/customer lists |
| `/api/Category/Groups` | readOnly | internal filter lookup for report screens (ids for request building); no business question needs it, and it exposes staff/customer lists |
| `/api/ProductMnu/GetAllItems` | readOnly | `get_item_movement`, `get_stock_balance` |
| `/api/EtMovement/ReportSources` | readOnly | `get_cash_movements` |
| `/api/BSR/GetMaterialGroupMotionReportSources` | readOnly | internal filter lookup for report screens (ids for request building); no business question needs it, and it exposes staff/customer lists |
| `/api/MTI/GetReportSources?arabic=true` | readOnly | internal filter lookup for report screens (ids for request building); no business question needs it, and it exposes staff/customer lists |
| `/api/EtMovement/delegates` | readOnly | `get_sales_report` |
| `/api/EtMovement/DeliveredTo` | readOnly | internal filter lookup for report screens (ids for request building); no business question needs it, and it exposes staff/customer lists |
| `/api/EtMovement/ReceivedFrom` | readOnly | internal filter lookup for report screens (ids for request building); no business question needs it, and it exposes staff/customer lists |
| `/api/ExpendedAnalysis/AllExpendedAccounts` | readOnly | `get_expenses_summary` |
| `/api/RevenuesAnalysis/AllRevenuesAccounts` | readOnly | `get_revenues_summary` |
## Not available (and why)

| Capability | Reason |
|---|---|
| Shifts / cash drawer | **no such API exists** in the app |
| Purchases / returns screens | not present in the app |
| Every WRITE / DESTRUCTIVE endpoint | out of scope by design (read-only assistant) |

## Extension point: "propose then confirm" (designed, NOT enabled)

Documented in `lib/feature/ai_assistant/domain/tool_registry.dart` (`ProposedAction`):

1. The model may only call `propose_<action>`; the handler validates and returns the exact details
   with **no side effect** (genkit `ToolResult.interrupt(proposal)` pauses the loop).
2. The UI shows a confirmation dialog with those exact details.
3. Only the user's explicit tap executes it through the screen's normal datasource/bloc path;
   the outcome is returned to the model with genkit `interruptRespond`.
