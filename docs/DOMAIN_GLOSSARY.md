# Domain Glossary & Business Flows — TheOne POS (`one_pos`)

Companion to `docs/API_MAP.md` (section numbers like §2.6 refer to it). Verified
against code and `assets/translation/ar.json` on 2026-11-19. Items marked
**unverified** could not be confirmed client-side.

## 1. Big picture

TheOne POS is a mobile front-end for a per-customer **TheOne ERP** backend. A device is
**activated** once (activation code → activation server → tenant `BaseURL`). A user then
**logs in** (JWT), and every call goes to that tenant's ERP API (§1.1). App shell
(`MainScreen`) tabs: **Home** (dashboard + reports grid), **POS/Sales**, **Entries
(السندات)**, **Employee Affairs** (placeholder), **Settings**.

Key ERP concepts the API exposes:
- **Pattern (النمط)**: an invoice template per branch (`InvoicePatternModel`). Its
  `supposeType` says which operation it is: 1 purchase, 2 sale, 3 sales return,
  4 purchase return, 7 order, 8 price quote, 9/10 store transfer, 11 opening stock,
  12–15 adjustments. Its `patternType` says the stock effect: 1 in, 2 out, 3 transfer,
  4 none. A pattern brings the default store, currency, cost center and GL accounts.
- **Account (حساب)**: customers, suppliers, cash boxes, banks, expense and revenue
  accounts are all GL accounts (`acID`, `acCode`, `acName`, `acEName`). A customer
  is an account, so "customer balance" is the account's balance.
- **Branch (فرع)** = `GBranch`/company branch. **Store (مخزن)** = warehouse, belongs to a branch.
- **Pay way (طريقة الدفع)** = payment method (`code_PW`, `name_PW`), linked to a GL account.
- **Delegate / seller (مندوب / بائع)** = employee who sells (`empId`, `empName`).

## 2. Business flows and their endpoints

### 2.1 Activation & login
1. Activation screen: code typed, scanned (barcode) or read from an NFC tag →
   `POST Device/GetDeviceConfig` → tenant `BaseURL` saved in Hive. Re-checked with
   `POST Device/CheckDeviceActivate`. Settings → reset calls `GET Device/DeviceDeactivate`.
2. Login → `POST /api/Auth/login` → JWT + user flags (`showPrice`, `full_Access`,
   allowed branches/stores, `employeeID`).

### 2.2 Sale (new invoice → basket → checkout → details/print)
1. **Setup**: branches `GET /api/GBranch/GetCompanyBranchesByUserIDV2` → patterns of the
   branch `GET /api/BSR/GetInvoiceSettingByBranchID?branchId=` → currencies
   `GET /api/Currency/GetCurrencies` → pay ways `GET /api/PayWay/GetPayWays`.
2. **Browse / find items**: category chips `GET /api/Category/GetSubCategory`; products of a
   group `GET /api/Product/GetProductsByPatternIdAndGroupIdV1?patternId&groupId`; text
   search `GET /api/Product/GetAllProductsByFilterToAllGroups?patternId&Search&Page&PageSize`;
   barcode `GET /api/Product/by-barcode/{barcode}`. New-invoice path: main categories
   `GET /api/Category/GetMainCategory`, sub-categories `?Parent&GBranchID`, products
   `GET /api/Product/GetByCategory?categoryId&ACID`.
3. **Basket (السلة)**: local state (`BasketBloc` singleton). Optional customer via
   `GET /api/ACI/GetCustomersAccountToEmployee?search&EmployeeID`. Next number preview
   `GET /api/SalesInvoice/GetLastInvoiceByInvoiceID?InvoiceID={patternId}`.
4. **Checkout**: `POST /api/SalesInvoice/PostInvoice` (WRITE: posts sale + stock).
5. **Invoice details / print**: `GET /api/SalesInvoice/GetInvoiceForEdit?invoiceId&invoiceNo`.
   Printing is local: ESC/POS Bluetooth, built-in PAX printer or PDF, using the receipt
   designer layout.
6. **Edit**: `PUT /api/SalesInvoice/Edit` (lines flagged `rowSate` N/U/D).

### 2.3 Returns (مرتجع)
No dedicated screen. A sales return is an invoice whose pattern has `supposeType = 3`.
It goes through the same create endpoint if the branch exposes such a pattern
(**unverified**; the client does not filter patterns by type). `InvoiceDetailsModel.invoiceTypeID != 1`
is printed as "مرتجع مبيعات". Reports expose returns: `salesReturnTotal` (dashboard),
`isReturn` (invoice/item profit), `showReturn` filter (item profit).

### 2.4 Purchases (مشتريات)
No purchase UI. `getPurchasesTypes` exists but is unused. A comment says purchase
invoices reuse `PostInvoice` with a `PurchaseInvoicePayWays` key (**unverified**). The
`ar.json` key `order_saved_successfully` = "تم حفظ فاتورة المشتريات بنجاح" is a leftover.

### 2.5 Stock: items, low stock, movement, balance, stock taking
- Dashboard cards: `GET /api/MTI/GetLowStockItems?top`, `GET /api/MTI/GetTopSellingItems?top&sortBy`.
- Item lookup for questions like "how many X do we have": `GET /api/Product/by-barcode/{barcode}`
  (`qty`), product search (`stockQuantity`/`qty` in `ItemModel`), report product list
  `GET /api/ProductMnu/GetAllItems?search`.
- **Items movement (حركة الأصناف)**: `POST /api/MTI/GetMaterialMotion` (read-only), with
  sources `GET /api/MTI/GetReportSources?arabic=true`.
- **Items balance (تقرير أرصدة الأصناف)**: `POST /api/ProductMnu/GetGroupMotion` (read-only):
  opening / in / out / closing qty and cost per item. Sources
  `GET /api/BSR/GetMaterialGroupMotionReportSources`, groups `GET /api/Category/Groups`,
  stores `GET /api/Store/GetStores`.
- **Stock taking (جرد الأصناف / جرد المخزون)**: pick store `GET /api/Store/GetStores`, scan
  items (barcode endpoint), submit `POST /api/BLI/add` `{storeCode, items:[{mtid,qty,barcode}]}` (WRITE).
- Store transfers / expiry monitoring appear as translation strings only. No endpoints.

### 2.6 Customers & account statement (العملاء / كشف الحساب)
- Customer pick for a sale: `GET /api/ACI/GetCustomersAccountToEmployee` (returns `Balance`, `Phone1`, `FullAddress`).
- Report-side customer list: `GET /api/BillRevenue/customers?search`.
- **Account statement**: main accounts `GET /api/CustomerAccounts/main-accounts`,
  customers/suppliers `GET /api/CustomerAccounts/all-customers-suppliers` (with `balance`,
  `debit`, `credit`, phones), sources `GET /api/CustomerAccounts/report-sources`, then
  `POST /api/CustomerAccounts/report` (read-only) → movement lines with
  debit/credit/running balance.
- Dashboard totals: `customersBalance`, `suppliersBalance` in `GET /api/Dashboard/balances`.

### 2.7 Expenses & revenues (المصروفات / الإيرادات)
- Expense analysis: accounts `GET /api/ExpendedAnalysis/AllExpendedAccounts?search` →
  `POST /api/ExpendedAnalysis/report-details {accountId, startDate, endDate}`.
- Revenue analysis: accounts `GET /api/RevenuesAnalysis/AllRevenuesAccounts?Search` →
  `POST /api/RevenuesAnalysis/BuildReports {mainAcID, startDate, endDate, …}`.
- Branch net profit also lists expense lines (`showExpenses`).
- Recording an expense = a payment voucher (سند صرف) in Entries (§2.8).

### 2.8 Vouchers: receipts & payments, journal (السندات)
- Create (Entries tab): types `GET /api/Entry/EtsTypes` → `GET /api/Entry/Vouchers?vouchTypeId`
  / `GET /api/Entry/EtsDetails/{frmNum}` → accounts `GET /api/Entry/AllAccounts`,
  `GET /api/Entry/FillAccountList?entryType&branchId…`, balance
  `GET /api/Entry/AccountBalance/{acId}` → save `POST /api/Entry/PostEntry` (WRITE,
  `isPosted: true`). Types include "سند قبض نقدي", "سند قبض شيك", "سند صرف نقدي",
  "سند صرف شيك". Journal entry (قيد يومية): `POST /api/EntryJour/SaveJournalEntry` (WRITE).
- Collection against an invoice (تحصيل فاتورة): `POST api/Voucher/InvoiceCollecting`.
  Module present, screen **not reachable** (§2.8 of the API map).
- Report: **Receipts & payments movement (حركة سندات القبض والصرف)**
  `POST /api/EtMovement/report` (+ lookups `ReportSources`, `ReceivedFrom`, `DeliveredTo`).

### 2.9 Shifts / cash drawer / daily operation (الوردية / الخزينة)
- **No shift, cash-drawer, or daily-close endpoints.**
- Closest data: `GET /api/BLI/GetTodayBills` ("العمليات اليومية", today's bills) and
  `GET /api/Dashboard/balances` (`cashOnHandParentBalance`, `cashBanksParentBalance`,
  `sumCashBanks`, today's `dailySales`).
- Cash/bank account movements can be read through the account statement or the vouchers report.

### 2.10 Reports (Home grid → `homeReportEntries`)
| Card (ar) | Endpoint (POST, read-only) | Answers |
|---|---|---|
| المبيعات الحية | `/api/SalMov1Reports` | Sales per branch/seller for a period: qty, value, cost, profit, payment methods |
| صافي أرباح الفروع | `/api/AccountMenu/GetReport` | Sales, cost, gross profit, expenses, net profit per branch |
| أرباح الفواتير | `/api/BillRevenue/report` | Per-invoice total/discount/cost/profit, remainder, salesman |
| أرباح أصناف الفواتير | `/api/BillRevenue/Material-profit-report` | Per-item profit inside invoices, by branch |
| تحليل الإيرادات | `/api/RevenuesAnalysis/BuildReports` | Revenue accounts by period |
| تحليل المصروفات | `/api/ExpendedAnalysis/report-details` | Expense accounts by period |
| حركة الأصناف | `/api/MTI/GetMaterialMotion` | Item in/out lines, min/max/avg buy & sell |
| حركة سندات القبض والصرف | `/api/EtMovement/report` | Receipts/payments list + totals |
| جرد الأصناف | (stock taking, WRITE `/api/BLI/add`) | Count submission |
| تقرير أرصدة الأصناف | `/api/ProductMnu/GetGroupMotion` | Opening/in/out/closing qty & cost |
| كشف الحساب | `/api/CustomerAccounts/report` | Account movements & balance |

### 2.11 Settings & receipt designer (إعدادات الطباعة)
Settings: language (local), logout (local session clear), reset activation
(`Device/DeviceDeactivate`). Receipt designer ("إعدادات الطباعة" / `receipt_designer`) stores
the layout locally (Hive). No endpoint.

### 2.12 Employee affairs (شؤون الموظفين)
Placeholder screen ("لا يوجد محتوى متاح حالياً"). No endpoint. Employee names appear only
as report lookups (`GET /api/Employee`, `GET /api/EtMovement/delegates`).

## 3. Bilingual glossary

Arabic is quoted from `assets/translation/ar.json` (key in parentheses). Where a term is
domain vocabulary not present in `ar.json`, it is marked *(not in ar.json)*.

| Arabic (ar.json key) | English | App concept / endpoint |
|---|---|---|
| فاتورة (`home.invoice_unit`), الفواتير (`home.invoices`) | Invoice(s) | Sales invoice: `PostInvoice`, `GetInvoiceForEdit`, `Edit`. `blNo`/`invoiceNo` = number |
| فاتورة مبيعات جديدة (`home.new_sales_invoice`) | New sales invoice | New-invoice / POS flow §2.2 |
| مبيعات اليوم (`home.today_sales`) | Today's sales | `Dashboard/balances` → `dailySales[today]` (`todayTotal`) |
| المبيعات (`home.sales`), المبيعات اليومية (`home.daily_sales`) | Sales / daily sales | `salesTotal`, `dailySales`, `monthlySales`; live sales report |
| المبيعات الحية (`home.live_sales`) | Live sales | `POST /api/SalMov1Reports` |
| مرتجع (`return`), مرتجع مبيعات (`receipt_designer.sales_return`), إظهار المرتجعات (`show_returns`) | Return / sales return | Pattern `supposeType=3`; `isReturn`, `salesReturnTotal` |
| عرض أسعار (`home.price_quote`), عرض سعر (`…quote`) | Price quote | Pattern `supposeType=8`. `getQuotePatterns` unused |
| الطلبية (`order_saved_successfully`) | Order | Pattern `supposeType=7` (no dedicated flow) |
| النمط (`pattern`), اختر النمط (`select_pattern`) | Invoice pattern / template | `GET /api/BSR/GetInvoiceSettingByBranchID` |
| السلة (`view_basket`, `basket_details`) | Basket / cart | Local `BasketBloc`. Submitted via `PostInvoice` |
| نقطة البيع (`home.pos`) | Point of sale | Sales tab |
| الكاشير (`home.cashier`) | Cashier | Invoice `createdBy` |
| الصنف (`item`), أصناف (`items_count`) | Item / product | `ItemModel` (`mtid`/`productID`, `mtName`). Search / barcode endpoints |
| المنتجات (`home.products`) | Products | Same as item |
| الأقسام (`no_categories`), أقسام فرعية (`no_sub_categories`) | Categories / sub-categories | `GetMainCategory`, `GetSubCategory` |
| المجموعة (`group`) | Item group | `GET /api/Category/Groups`; `groupId` |
| الوحدة (`unit`) | Unit of measure | `unitID`, `unitName` |
| الباركود (`barcode`), مسح الباركود (`scan_barcode`) | Barcode / scan | `GET /api/Product/by-barcode/{barcode}` |
| الكمية (`quantity`) | Quantity | `qty`, `quantity`, `totalQty` |
| السعر (`price`) | Price | `price`, `sale`, `retail`, `whole`. Hidden by `PriceGuard` when `showPrice=false` |
| الخصم (`…discount`), نسبة الخصم (`discount_percentage`) | Discount | `totalDiscount`, `discountPercent` |
| المخزون (`home.stock_taking` "الجرد والمخزون"), مخزون منخفض (`low_stock`) | Stock / low stock | `GET /api/MTI/GetLowStockItems` |
| الأصناف الأكثر مبيعاً (`home.top_selling_items`) | Top-selling items | `GET /api/MTI/GetTopSellingItems` |
| جرد (`stock_taking_button`), جرد الأصناف (`home.items_inventory`), جرد المخزون | Stock taking / inventory count | `POST /api/BLI/add` |
| المخزن (`store`), اختر المخزن (`…select_store`) | Store / warehouse | `GET /api/Store/GetStores`; `storeCode`/`storeId` |
| حركة الأصناف (`home.items_movement`) | Item movement | `POST /api/MTI/GetMaterialMotion` |
| تقرير أرصدة الأصناف (`home.items_balance_report`) | Item balances report | `POST /api/ProductMnu/GetGroupMotion` |
| تحويلات المخزون (`home.stock_transfers`) | Stock transfers | Pattern `supposeType=9/10`. No screen/endpoint |
| العميل (`…customer`), العملاء (`home.customers`), هاتف العميل (`…customerPhone`) | Customer(s) / phone | `GetCustomersAccountToEmployee`; `BillRevenue/customers` |
| المورد *(not in ar.json)* | Supplier | Account in `all-customers-suppliers`; `suppliersBalance` |
| كشف الحساب (`home.account_statement`), كشف حساب العميل (`client_statement`) | Account statement | `POST /api/CustomerAccounts/report` |
| الحساب الرئيسي (`main_account`) | Main / parent account | `GET /api/CustomerAccounts/main-accounts`; `mainAcID` |
| الحسابات (`accounts`) | Accounts | `GET /api/Entry/AllAccounts`, `FillAccountList` |
| الرصيد (`balance`), صافي الرصيد (`net_balance`), رصيد افتتاحي (`opening_balance`) | Balance / net / opening balance | `balance` fields; `GET /api/Entry/AccountBalance/{acId}` |
| مدين (`debit`), دائن (`credit`) | Debit / credit | Statement lines, voucher accounts |
| المدفوع (`…paid`), المتبقي (`…remaining`) | Paid / remaining | `prePaid`, `remainder` |
| نقدي / نقدا (`cash`), آجل (`deferred`) | Cash / on credit (deferred) | Pay way / `payingType` |
| طريقة الدفع (`pay_way`, `payment_method`) | Payment method | `GET /api/PayWay/GetPayWays` |
| العملة (`currency`) | Currency | `GET /api/Currency/GetCurrencies`; `currencyID` + `rate` |
| الفرع (`…branch`), توزيع المبيعات حسب الفروع (`home.branches_distribution`) | Branch | `GetCompanyBranchesByUserIDV2` (POS), `/api/GBranch` (reports) |
| صافي أرباح الفروع (`home.branch_profit`) | Branch net profit | `POST /api/AccountMenu/GetReport` |
| أرباح الفواتير (`home.invoice_profit`) | Invoice profit | `POST /api/BillRevenue/report` |
| أرباح أصناف الفواتير (`home.invoice_items_profit`) | Invoice items profit | `POST /api/BillRevenue/Material-profit-report` |
| الربح (`…sum_profit`), إجمالي الربح (`…total_profit`), صافي الأرباح (`home.net_profit`) | Profit / total / net profit | Report profit fields. Home "net profit" is **not** a real profit (sales − supplier balance) |
| التكلفة (`…sum_cost`), إجمالي التكلفة (`…total_cost`) | Cost | `cost`, `costSum`, `bliCost` |
| المصروفات / تحليل المصروفات (`home.expenses_analysis`), إجمالي المصاريف (`home.total_expenses`) | Expenses / expense analysis | `POST /api/ExpendedAnalysis/report-details` |
| الإيرادات / تحليل الإيرادات (`home.revenue_analysis`), إجمالي الإيرادات (`home.total_revenue`) | Revenues / revenue analysis | `POST /api/RevenuesAnalysis/BuildReports` |
| مركز التكلفة (`cost_center`) | Cost center | `GET /api/CostCenter/GetCostCenters`; `costCenterId` |
| السندات (`entries`, `nav_entries`), إنشاء سند (`create_voucher`) | Vouchers / entries | Entries tab; `POST /api/Entry/PostEntry` |
| سند قبض نقدي / شيك (`cash_receipt`, `check_receipt`), سند القبض (`collection_voucher`) | Cash / cheque receipt voucher | `PostEntry` with the receipt `frmNum` |
| سند صرف نقدي / شيك (`cash_payment`, `check_payment`) | Cash / cheque payment voucher | `PostEntry` with the payment `frmNum` |
| نوع السند (`voucher_type`) | Voucher type | `GET /api/Entry/EtsTypes` (`frmNum`) |
| قيد يومية (`journal_entry`) | Journal entry | `POST /api/EntryJour/SaveJournalEntry` |
| حركة سندات القبض والصرف (`home.vouchers_movement`), المقبوضات والمدفوعات | Receipts & payments movement | `POST /api/EtMovement/report` |
| مستلم من (`received_from`), مسلم إلى (`delivered_to`) | Received from / delivered to | `GET /api/EtMovement/ReceivedFrom`, `/DeliveredTo` |
| رقم الشيك (`check_number`), تاريخ استحقاق الشيك (`check_due_date`) | Cheque number / due date | `checkNumber`, `checkDueDate` |
| تحصيل فاتورة (`home.invoice_collection`), تحصيل فواتير | Invoice collection | `POST api/Voucher/InvoiceCollecting` (screen unreachable) |
| مصدر الفاتورة (`bill_source`), مصدر التقرير (`report_source`) | Bill source / report source | `BillRevenue/bill-sources`, `EtMovement/ReportSources`, `CustomerAccounts/report-sources` |
| المندوب (`rep`), المندوبين (`…sellers`), البائع (`…seller`) | Sales rep / seller (delegate) | `GET /api/EtMovement/delegates`; `selectedDelegateDtos` |
| المستخدم (`user`), اسم المستخدم (`…username`) | User | Login; `GET /api/BillRevenue/users` |
| شؤون الموظفين (`employee_affairs.title`) | Employee affairs | Placeholder, no API. Employees: `GET /api/Employee` |
| العمليات اليومية (`daily_operations`) | Daily operations | `GET /api/BLI/GetTodayBills` |
| الفترة الزمنية (`…period`), من تاريخ (`…from_date`) | Period / from date | Report date ranges (formats in API map §1.7) |
| التقارير (`home.reports`), التقارير الرئيسية (`home.main_reports`) | Reports / main reports | §2.10 |
| إعدادات الطباعة (`…receipt_designer`, `print_settings`), طباعة (`print`) | Print settings / print | Local receipt designer & print pipeline. No API |
| كود التفعيل (`auth.enter_activation_code`), التفعيل عبر NFC (`auth.nfc_activation`) | Activation code / NFC activation | `Device/GetDeviceConfig` |
| الوردية *(not in ar.json)* | Shift | **Not implemented** |
| الخزينة / الصندوق *(not in ar.json)* | Cash box / treasury / drawer | No endpoint. Nearest: `cashOnHandParentBalance` in `Dashboard/balances`; cash accounts in the statement |
| مشتريات / فاتورة المشتريات (`order_saved_successfully` text) | Purchases / purchase invoice | Pattern `supposeType=1`. No UI; `getPurchasesTypes` unused |
| الضريبة *(not in ar.json)*; فاتورة ضريبية مبسطة (`receipt_designer.simplified_tax_invoice`) | Tax / simplified tax invoice | `taxBill` flag in `InvoiceDetailsModel` (print title only) |

Translation quirk: `parent_account` is rendered "مركز التكلفة" in `ar.json`, but the
field is a *parent account* (`/api/BillRevenue/parent-accounts`).
