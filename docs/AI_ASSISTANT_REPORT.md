# AI Assistant — Implementation Report (v1)

TheOne POS (`one_pos`) · branch `feature/live-sales-report-ui` · 2026-11-19

An in-app assistant that answers business questions by calling the app's own **read-only**
endpoints as tools, through the existing datasources, and shows answers in a themed
flutter_ai_toolkit chat.

Related docs:
- `docs/API_MAP.md`: all 119 endpoints.
- `docs/DOMAIN_GLOSSARY.md`: flows and Arabic/English vocabulary.
- `docs/AI_TOOLS_CATALOG.md`: the tool contract, incl. "Parameters and how the assistant asks".
- `docs/AI_ASSISTANT_TEST_REPORT.md`: Level A results and the (not run) live evaluation.

---

## 1. Phase 1 findings (summary)

- **Architecture.**
  - Feature-first, `part`-based barrels, get_it service locators, BLoC/Cubit.
  - **No use-case or repository layer.** Blocs call datasources, which call `GenericDataSource`, which calls Dio. So tools call the **datasources** from get_it.
- **Networking.**
  - The tenant base URL comes from activation and is stored in Hive. A Dio interceptor swaps it in and adds `Bearer <jwt>`.
  - `Accept-Language` is hard-coded to `ar`. There is no refresh token.
  - A 401 for the current token logs the user out. Failed GETs are retried twice.
  - Errors use `Either<Failure,T>`. Pagination params are `pageNumber`/`pageSize`.
  - Dates are a mix of `yyyy-MM-dd` and ISO strings, depending on the endpoint.
- **Permissions.**
  - Only `authenticated`, `fullAccess`, `showPrice` and branch/store scope are verified.
  - Everything else is "unknown contract", which allows (QA_PHASE_01_RBAC.md BLOCKER-1).
  - `PermissionGuard` is not used anywhere in the UI.
- **Firebase** was initialized unguarded in `main()`, with no App Check. Linux would have crashed at startup.
- **Theme.** The app is light-only (no `darkTheme`). Fonts are Cairo/Alexandria, with `.sp` scaling through `AppFontScale`.
- **Dead or inconsistent endpoints.**
  - 42 of 116 constants are never referenced.
  - Several features are unreachable from navigation: invoice collection, `InvoicesTab`, `ReportsTab`.
  - There are malformed constants and duplicate wrappers.
  - The Home "net profit" figure is `sales − suppliersBalance`, which is not real profit.
  - There is **no shift or cash-drawer API** and no purchase or returns screens.
  - Full list: `docs/API_MAP.md` § Dead / duplicated / inconsistent.

## 2. Architecture

```
Home tab FAB ─(available? platform ∧ Firebase ready ∧ authenticated)─► AiAssistantScreen
                                                                          │
   LlmChatView (flutter_ai_toolkit 1.0.0, AssistantChatStyle = AppColors + AppTextTheme)
        │  provider
        ▼
   AssistantLlmProvider ── activity / failure ──► AssistantChatCubit ─► status line, error banner + Retry, clear
        │  (StreamController: Stop ⇒ engine.cancel(); input cap, 2 s rate limit, session-only history)
        ▼
   GenkitAssistantEngine (genkit 1.0.2) ── generateStream(system, history, prompt, tools, maxTurns, cancel)
        │                                           │
        │  model: firebaseAI.gemini(AssistantConfig.modelName)   ← genkit_firebase_ai 1.0.0 → firebase_ai 3.15.0
        │         (Gemini Developer API, App Check from the default FirebaseApp)
        │
        │  tool request ─► Genkit Tool (lenient parse) ─► ToolExecutor
        │                       ├─ registered for this principal? (ToolRegistry)
        │                       ├─ re-check access now (PermissionService snapshot)
        │                       ├─ validate args (ToolArgsValidator: types/enum/range/pattern/required/no extras)
        │                       ├─ ≤5 calls/turn · 20 s timeout · 1 retry (network/timeout)
        │                       ├─ AssistantTool.run ─► existing datasource via get_it (Dio + auth + base URL)
        │                       ├─ cap lists to 20 rows · strip ids/addresses · mask phones · role-trim money
        │                       └─ never throws: {"ok":false,"error":code,…} the model explains
        ▼
   Gemini answers from tool data, quoting the pre-formatted "*_text" money strings
```

Module layout (`lib/feature/ai_assistant/`):

| Layer | Files |
|---|---|
| domain | `assistant_config.dart` (the one config place), `assistant_tool.dart` (contract, access, `ToolError`), `tool_args_validator.dart`, `tool_executor.dart`, `tool_registry.dart` (plus the disabled v2 `ProposedAction`), `system_instruction.dart` (versioned), `assistant_engine.dart`, `assistant_availability.dart` |
| data | `genkit_assistant_engine.dart`, `assistant_session_factory.dart`, `tools/{sales_tools,catalog_tools,tool_support,local_currency_resolver}.dart` |
| presentation | `assistant_llm_provider.dart`, `cubit/assistant_chat_cubit.dart`, `assistant_suggestions.dart`, `screens/ai_assistant_screen.dart`, `widgets/{assistant_chat_style,assistant_entry_button}.dart` |

Wiring and other touched files:
- `lib/core/firebase/firebase_bootstrap.dart` (new): crash-proof Firebase and App Check.
- `lib/main.dart`: calls `FirebaseBootstrap.init()` instead of the bare `Firebase.initializeApp`.
- DI: `core/services/service_locator/ai_assistant_service_locator/ai_assistant_service_locator.dart`, registered in `setup()`.
- Entry point: `home/presentation/screens/main_screen.dart` (FAB on the Home tab) and `home_imports.dart` (imports).

## 3. Final tool catalog (v1, read-only)

| Tool | Purpose | Datasource (get_it) | Access |
|---|---|---|---|
| `get_sales_overview` | Dashboard sales, returns, net, daily and monthly totals | `DashboardDataSource.getBalances` | prices; cash/account balances need full access |
| `get_today_invoices` | Today's count, total, latest invoices | `DailyOperationDataSource` | prices |
| `get_invoice_details` | One invoice by number | `InvoiceCollectionDataSource.searchInvoicesByNumber` → `NewInvoiceDataSource.getInvoiceForEdit` | prices |
| `search_products` | Name/code/barcode → stock, category, price | `ProductSearchDataSource` | authenticated; price needs `showPrice` |
| `get_low_stock_items` | Reorder list | `LowStockDataSource` | authenticated |
| `get_top_selling_items` | Best sellers by quantity or revenue | `TopSellingDataSource` | authenticated; revenue needs `showPrice` |
| `search_customers` | Customer → balance, masked phone | `AccountSearchDataSource` | authenticated; balance needs `showPrice` |
| `get_branch_profit` | Sales, cost, profit per branch for a period | `ReportsLookupDataSource.getBranches` + `MainReportsDataSource.getBranchProfitReport` | full access |

Schemas, return shapes and example questions are in `docs/AI_TOOLS_CATALOG.md`. Write and destructive endpoints are **not** exposed. "Propose then confirm" is documented and left disabled (`tool_registry.dart`).

## 4. Package API findings (verified in pub-cache source)

| Package (resolved) | What it actually provides here |
|---|---|
| **genkit 1.0.2** | **Client-usable.** dart:io sits behind conditional imports; the reflection server runs only with `GENKIT_ENV=dev`. `Tool(name, description, fn, inputSchema)`; `ToolResult.response/interrupt`. **Automatic tool loop**, `maxTurns` defaults to 5 and returns `FinishReason.aborted` when exceeded. `CancellationController` / token. `generateStream` → `ActionStream` plus `onResult`. Model, tool and HTTP failures resolve as `FinishReason.failed` instead of throwing. **A throwing tool fails the whole generation**, so our handlers never throw. Tool input is only *parsed*, not validated, so our executor validates. `defineModel` enables offline fake-model tests. Requires Dart ≥ 3.12. |
| **schemantic 1.0.0** | `SchemanticType.from(jsonSchema:, parse:)` sends raw JSON schema with no code generation; it is passed verbatim as `parametersJsonSchema`. **Not re-exported by genkit**, so it is now a direct dependency. |
| **genkit_firebase_ai 1.0.0** | `Genkit(plugins: [firebaseAI()])`; `firebaseAI.gemini('<id>')` becomes `firebaseai/<id>`. Built on firebase_ai: `FirebaseAiProvider.googleAI()` (default, Gemini Developer API) or `.agentPlatform()` (the former Vertex AI). App Check and Auth are read from the `FirebaseApp`. Aborts the HTTP request on cancel. Platforms: android, ios, macos, web. |
| **firebase_ai 3.15.0** | `FirebaseAI.googleAI()` / `.agentPlatform()` (`vertexAI` is deprecated). `FunctionDeclaration` and `Schema`, plus `AutoFunctionDeclaration` with `ChatSession` (max turns 5). Typed exceptions (`QuotaExceeded`, `ServiceApiNotEnabled`, …). Not used directly: Genkit drives it. The native firebase_ai fallback was **not needed**. |
| **flutter_ai_toolkit 1.0.0** | `LlmChatView(provider, style, suggestions, welcomeMessage, onErrorCallback, …)`; `LlmProvider` is `Listenable` with `sendMessageStream` and `history`. The built-in `FirebaseProvider` *does* support function calling (`onFunctionCall`), but with **no turn cap**, no permission layer, and an unused `onFunctionCalls` parameter. So we use a custom provider over Genkit. **Pins `firebase_ai ^3.0.0`.** Stop only cancels the Dart subscription, so our provider cancels the engine. Default texts are English and default fonts are Roboto via google_fonts: both overridden. **RTL is hard-coded LTR** (see §8). |
| **firebase_app_check 0.4.9** | `activate(providerAndroid:, providerApple:, providerWeb:, providerWindows:)` with `AndroidPlayIntegrityProvider`, `AndroidDebugProvider`, `AppleAppAttestWithDeviceCheckFallbackProvider`, `AppleDebugProvider`, `WindowsDebugProvider` (token required). |
| **firebase_core 4.15.2** | Android, iOS, macOS, web and **Windows**; no Linux. |

**Model:** `gemini-3.5-flash`. It appears in firebase_ai 3.15.0's example and in genkit_firebase_ai's known-models list; Gemini 2.5 is shut down on Agent Platform. It is set in **one place**: `AssistantConfig.defaultModelName`. Moving it to Remote Config is a v2 idea.

## 5. Backend choice and the Firebase console steps you must do

**Gemini Developer API** (`FirebaseAiProvider.googleAI()`, the default):
- It has a no-cost tier on the Spark plan, needs no Google Cloud region decisions, and is the plugin default.
- **Agent Platform** (the former Vertex AI) is the choice if you need enterprise data-governance terms or regional processing. To switch, pass `provider: FirebaseAiProvider.agentPlatform(location: …)` to `firebaseAI(...)` in `assistant_session_factory.dart`.
- **No API key is in source**: Firebase AI Logic authenticates with the Firebase project and App Check.
- The `firebase_options.dart` keys are Firebase client identifiers, not secrets. Still restrict them in Google Cloud.

Manual steps:
1. **Firebase console → AI Logic → Get started → Gemini Developer API.** This enables the Firebase AI Logic API for the project.
2. **App Check → Apps:**
   - Android: Play Integrity. Add the release and upload SHA-256 fingerprints in Project settings, and link the Play Console project.
   - iOS: **App Attest** (add the App Attest capability or entitlement in Xcode) with **DeviceCheck** fallback (upload the DeviceCheck key).
   - Web: reCAPTCHA Enterprise, if web is ever shipped.
3. **Debug tokens.** Run a debug build. The App Check debug provider prints a debug secret to logcat or the Xcode console. Add it under *App Check → Apps → ⋮ → Manage debug tokens*. Without this, debug builds get "not authorized".
4. **Enforcement.** Firebase AI Logic enforces App Check **since Nov 2, 2026** unless it was delayed (the latest delay is Jan 21, 2027). Verify in *App Check → APIs → Firebase AI Logic*.
5. **Quotas and billing.** *AI Logic → Settings*: set a **per-user rate limit**. Check the Gemini Developer API free-tier limits; upgrade to Blaze for production volume. Set a budget alert.
6. **API key restrictions.** In Google Cloud → Credentials, restrict the Android and iOS keys to your package name / bundle ID and SHA.

## 6. Security, privacy and cost decisions

- **Read-only.** No write tool exists. Action requests get a "where to do it in the app" answer, as the system instruction says.
- **Permission enforcement in the executor.**
  - Registration is per principal.
  - Access is re-checked on every call (tested with a user switch after registration).
  - Role-trimmed fields: prices, balances, revenue, cash and supplier balances.
  - Profit and cost need full access.
  - Branch scope is applied to the profit report.
  - Unregistered tools are rejected by Genkit itself.
- **Minimal data.**
  - Lists are capped at 20.
  - No internal ids, no addresses, phones masked to `•••• 567`.
  - Server error text is never forwarded.
  - Customer phones are never sent, including in invoice details.
- **Prompt injection.**
  - The instruction says tool output is data.
  - Tool text reaches the model only inside tool-response parts.
  - The model can call only registered, permitted tools.
  - Arguments are re-validated.
  - Tests cover both a passive injection and an "obeying" model.
- **Money.** Tools pre-format amounts with the **shared `formatMoney`** (currency after the amount), and the model is told to quote the `*_text` fields verbatim.
  - The local currency is the one with `rate == 1` in the currency lookup.
  - If none is found, the amount is shown without a currency rather than an invented one.
  - Invoice amounts use the invoice's own currency.
- **No persistence.**
  - History is in memory per screen. Clear chat drops both the UI history and the model context.
  - Tool payloads and errors are logged only in `kDebugMode` (`dart:developer`); message text is never logged.
- **Limits.** Input ≤ 800 characters, output ≤ 1024 tokens, one message per 2 s, ≤ 5 tool calls and ≤ 6 model turns per message, last 24 messages of context. A 20 s per-tool timeout with one retry.
- **Failures.** Offline, quota, not authorized (App Check / API disabled), unavailable, blocked, too many steps and invalid input each show their own localized message in the bubble and a red banner with **Retry**. There is no fake success: a failure replaces any partial text.
- **Fonts.** flutter_ai_toolkit resolves Roboto through google_fonts on every build. **Roboto-Regular** (from the Flutter SDK) and **RobotoMono-Regular** (from flutter_markdown_plus's example), both Apache-2.0, are bundled under `assets/fonts/google_fonts/`, so nothing is fetched at runtime and tests are deterministic. Visible text uses the app font anyway.

## 7. Theme and UX

- **Colors (AppColors only; no new tokens were needed).**

  | Element | Token |
  |---|---|
  | Background | `backgroundColor` |
  | User bubble | `mainAppColor`, `whiteColor` text |
  | Assistant bubble | `whiteColor`, `line` border, `textDark` text |
  | Input | `whiteColor` with a rounded `line` border |
  | Send button | `mainAppColor` circle (direction-neutral ↑ arrow) |
  | Suggestions | `mainAppColor` outline chips |
  | Errors | `red` / `redBg` |
  | Progress | `mainAppColor` |

- **Typography.** `AppTextTheme` (app font, `.sp` scaled for phone/tablet). Markdown sheet for lists, bold and small tables.
- **App bar.** Same as the other screens: `mainAppColor`, white title, back button, and a **Clear chat** action with confirmation.
- **Layout.** Full screen on phones; centered and capped at **720** wide on tablets.
- **Welcome state.** A localized message and up to 5 suggestions **derived from the user's permitted tools**. A restricted cashier sees no money prompts.
- **Status line.** A subtle "Checking your data…" / "Thinking…" line (live region for screen readers).
- **Accessibility.** Touch targets ≥ 48 dp, tooltips and semantic labels.
- **Localization.** 35 new `ai_assistant.*` keys in **ar, en, fr**, all translated. They were added through a canonical JSON round-trip, so existing keys were untouched.
- **Light / dark.** The app is light-only. The chat follows the app's existing approach (light theme only); every color comes from tokens, so a future dark palette applies automatically.
- **Entry point.** A FAB on the **Home tab only**:
  - On POS it would cover the cart and checkout, and the Entries tab has its own forms.
  - It is hidden unless the platform is supported (Android, iOS, macOS, web), Firebase initialized, and a user is authenticated.

## 8. Tests and verification

New tests in `test/feature/ai_assistant/`, all offline. They use fake datasources implementing the real interfaces and a scripted Genkit model registered with `defineModel`.

| File | Tests | Covers |
|---|---|---|
| `tools_and_executor_test.dart` | 58 | Schema validity per tool. Catalog ↔ docs consistency. Read-only naming. Registry per role (guest, restricted, prices, full). Validation: missing, unknown, range, type, enum, date pattern, length, non-object, numeric strings. Unknown tool. Permission re-check after a user switch. Per-turn cap. Row cap with truncation markers. Timeout with retry. Transient vs permanent errors. No exception text leaks. Failure → code mapping. Role trimming (prices, balances, revenue, cash). No phone/address/id. Money "amount currency". Invoice currency. No invented currency. Branch defaults, filter and scope. |
| `engine_and_provider_test.dart` | 22 | Plain answer. System instruction (localized, versioned, injection guard, date). Only permitted tools offered. Single and multiple tool calls. Tool error as data. Tool-call cap. Turn cap → too-many-steps. History across turns. Cancellation. **Prompt injection** (passive, and an "obeying" model for a restricted user). Status mapping. Adapter: toolkit contract, "checking data" activity, failure bubble + exception, input cap, rate limit, Stop cancels the engine, retry, clear. |
| `assistant_screen_test.dart` | 20 | ar / en / fr × phone / small phone / tablet with no exceptions, plus RTL/LTR and the 720 cap. AppColors theming. Welcome suggestions per role. Error banner with Retry. Grounded answer then clear chat. "Not available" state. FAB hidden/shown (≥ 48 dp, label, navigation). Availability per platform. Firebase bootstrap platform guard. |

Results:
- `flutter test test/feature/ai_assistant/`: **100 passed.**
- `flutter test` (whole suite): **447 passed, 0 failed.**
- `flutter analyze`: **0 errors.** 170 issues, the same pre-existing count as before this work; the new code adds none.

Two bugs were found by these tests and fixed:
- The toolkit's Stop button could not end a turn while the model call was pending (the `async*` provider was blocked). It is now a `StreamController` plus a race against the cancel token.
- An unregistered tool requested by the model is rejected by Genkit itself, so the turn fails safely. The test now asserts this stricter behavior.

**Manual verification: NOT done.** There is no device in this environment, and real Gemini calls need Android/iOS with Firebase AI Logic enabled and a registered App Check token; `flutter test` cannot initialize Firebase. On a device, after the §5 steps, check:
1. Ask in Arabic "ما هي مبيعات اليوم؟" and compare with Home ▸ today's operations.
2. Ask in English "Show invoice <n>" and compare with Invoice Details.
3. Ask "Which items are low in stock?" and compare with the Home low-stock card.
4. Turn on airplane mode and ask again: the offline banner and Retry should appear.
5. Log in as a user without `showPrice`: there should be no prices or balances, no money suggestions, and profit questions should be refused.
6. Switch the language to Arabic, English and French, and try a tablet.

## 9. Known limitations

- **RTL bubble placement.** flutter_ai_toolkit 1.0.0 hard-codes LTR alignment: user bubbles stay on the right and the assistant icon offset on the left. Text inside the bubbles and the input field *are* RTL. Fixing it would need a fork or a toolkit release with `Directional` alignment.
- **Windows and Linux** builds hide the assistant (no firebase_ai or toolkit support).
- **Permissions** are only as fine as the verified login fields (see BLOCKER-1). Any user with `showPrice` gets the sales tools.
- **Dashboard totals.** The server decides the period of `get_sales_overview`; the model is told not to present it as a custom range.
- **Product search** uses `patternId 0`, the POS default before a pattern is chosen. Results may differ from a pattern-filtered POS search.
- **Revenue ranking** is among the top 20 by quantity, because the server's revenue sort value is unverified.
- **Local currency** is detected by `rate == 1`. If no currency has rate 1, amounts are shown without a currency.
- **Server language.** The ERP API always receives `Accept-Language: ar`. Some server-provided names may be Arabic even in English or French chats.
- **Rate limiting** is client-side only. Configure the per-user limit in Firebase AI Logic (§5).
- **Version pinning.** genkit_firebase_ai relies on firebase_ai `@visibleForTesting` constructors for Gemini 3 thought signatures, so a future firebase_ai upgrade could break multi-turn tool calls. flutter_ai_toolkit also pins `firebase_ai ^3`.

## 10. Dependency and config changes (please review)

- `pubspec.yaml` already contained the six requested AI packages; no versions were changed. Resolved versions: flutter_ai_toolkit 1.0.0, firebase_core 4.15.2, firebase_ai 3.15.0, firebase_app_check 0.4.9, genkit 1.0.2, genkit_firebase_ai 1.0.0.
- **Added as direct dependencies** (same versions already resolved transitively):
  - `schemantic: ^1.0.0` (JSON-schema tool inputs);
  - `flutter_markdown_plus: ^1.0.12` (`MarkdownStyleSheet`).
- **Assets:** `assets/fonts/google_fonts/` (two Apache-2.0 fonts plus the license).
- **`lib/main.dart`:** a guarded `FirebaseBootstrap.init()` with App Check.

## 11. Ideas for v2

- **Confirmed write actions** through the documented propose → confirm pattern, using genkit `interrupt` and `interruptRespond`. Candidates: receipt/payment vouchers, a new sale draft.
- More read tools: account statement, item movement, expense and revenue analysis, live sales by cashier and payment method.
- Charts in chat: render `fl_chart` from structured tool output with a custom `responseBuilder`.
- Voice input (`speechToText` in LlmChatView; voice notes are currently disabled).
- The model name through Remote Config, and a decoded ERP permission contract for finer tool gating.
- An RTL-aware chat view, through an upstream fix or a thin fork of the toolkit message views.

## 12. Missing parameters: asking instead of guessing (2026-11-19)

**Before:** a missing required value returned `invalid_arguments` with "tell the user the data could not be retrieved", so the assistant reported a failure instead of asking. `get_item_movement` / `get_stock_balance` took the **first** product silently; the sales-report and branch-profit branch filters, and the expense/revenue account filters, used every partial match or the first one silently. `get_customer_statement` returned candidates as a fake success. Dates were resolved only by the model.

**Now** (all read-only; the tools still call datasources through get_it):

| Piece | Where | What it does |
|---|---|---|
| Parameter metadata | `domain/tool_parameters.dart` (`ToolParamCatalog`) | Per tool and parameter: whether it is required, the default, the kind (text / integer / choice / period / lookup), the options, the lookup used, validation, and a localized label + question (ar / en / fr, model-facing). It generates the "Parameters and how the assistant asks" column of `AI_TOOLS_CATALOG.md`. |
| Strict schemas | tools + `GenkitAssistantEngine._toGenkitTool` | Required values stay in each schema's `required` list. Tool and property descriptions are extended with "REQUIRED … do NOT guess: ask with ask_user" or "default X (use it without asking and say so)". |
| System instruction (v `2026-11-19.3`) | `domain/system_instruction.dart` | New "MISSING INFORMATION" rules: ask ONE short question; ask for several values together; use and state defaults; never re-ask known values; reuse context for follow-ups; resolve names through lookups; never pick among several; 2 failed answers → offer to cancel; cancel / topic change drops the request; never ask for secrets or for data the user may not see. A "CONVERSATION STATE" block (pending request + last lookup) is rebuilt on **every attempt**. |
| Defense in depth | `domain/tool_executor.dart`, `tool_args_validator.dart` | A missing or invalid value **never reaches the endpoint**. Structured errors: `missing_parameters` (all missing values, `hints`, `known_arguments`), `invalid_arguments` + `parameter`, `ambiguous_match` + `candidates` (label + code / masked phone), `not_found` + `parameter`. They count toward the per-turn cap. The same error twice in a message gives "STOP calling tools". After `maxClarifications` (2) invalid answers: "do NOT ask again, offer to cancel" plus a Cancel chip. Successful results carry `assumed_defaults`. |
| `ask_user` | `domain/ask_user_tool.dart` | Built-in pseudo-tool `{question, kind: free_text / choice / period, choices ≤ 8, tool, parameters}`. It has no endpoint and no tool chip; it emits an `AssistantQuestionAsked` event. It refuses secrets and tools the user cannot use. **Why not genkit's interrupt:** an interrupt leaves an unanswered tool request in the history, and every later turn, retry and fallback model would need a resume path. A normal tool response keeps the history valid everywhere. |
| Natural periods | `domain/period_resolver.dart`, `data/tools/tool_dates.dart` | Every period tool takes an optional `period` phrase, resolved deterministically against the app clock: Egyptian Arabic / MSA / English / French, Arabic-Indic digits, "من ١ لـ ١٥ [الشهر اللي فات]", ISO and dd/MM/yyyy ranges. The week starts on Saturday. A future end is clamped to today. A future start, an impossible date or an unknown phrase → `invalid_arguments` on `period` (asked again with period chips). |
| Name lookups | `pickOne` in `tool_dates.dart` | An exact name / code match wins; a single partial match is used; several → `ambiguous_match`; none → `not_found`. Used for product, customer / supplier account, branch, and expense / revenue account. |
| Conversation state | `domain/clarification.dart` (`ClarificationTracker`) | Pending request (tool, known arguments, needed values, failures) and the last successful call. Changes are **staged per attempt and committed only when the turn succeeds**, so overload retries and fallback models start from the same state. It is cleared on completion, cancel or topic change (a completed turn that asks nothing new) and on "clear chat". A stopped turn changes nothing. Exposed to the UI as `AssistantChatState.question`. |
| UI | `presentation/widgets/chat/quick_replies.dart` | The question is a normal assistant bubble. If the model wrote no text, the question text is used. Chips appear under the **last** unanswered bubble only: enum options, lookup candidates (name + small detail), or Today / Yesterday / This week / This month / Custom… (the app's `AppDatePicker`, start then end, sent as "From yyyy-MM-dd to yyyy-MM-dd"). Tapping sends the localized label. Typing always works. The chips disappear as soon as anything is sent. AppColors only, ≥ 44 dp, RTL / LTR, wraps on phone / tablet. New keys `ai_assistant.qr_*` and `ai_assistant.option.*` in ar / en / fr. A tool call waiting for input gets the `needsInput` state, so no red "failed" chip appears. |

**Limits:** ≤ 5 tool calls per message (clarification errors and `ask_user` included), ≤ 6 model turns, ≤ 2 invalid answers per question, ≤ 8 choices, ≤ 6 lookup candidates.

**Intentional deviations:**
1. **Model-facing labels and questions live in code** (`ToolParamCatalog`, ar / en / fr), not in the translation JSON: they are prompt material the executor needs without a `BuildContext`. All **UI** strings (chips) are in the JSON files.
2. **No period is ever required.** Every period report has a sensible default (today / this month / this year), so the assistant states the default instead of asking. It asks only when the period it got is unknown, impossible or in the future.
3. **`search_products`, `search_customers` and `get_customer_invoices` stay searches:** several results *are* the answer (each row shows its name), so they don't raise `ambiguous_match`. Ambiguity applies where ONE record must be chosen (product for movement / balance, statement account, branch, expense / revenue account).
4. **The sales-report / branch-profit branch filter now selects ONE branch.** Before, it included every partial match; several matches are now a question.
5. **"Light / dark":** the app ships light-only. The chips use explicit AppColors and are tested under `ThemeData.dark()` for robustness, but no dark theme was added.
6. **Week start = Saturday** (Egypt / Gulf convention) for "this week" / "last week".
7. **Live evaluation was not run** (no harness and no device; App Check). The cases are in `test/feature/ai_assistant/clarification_cases.dart`; see `AI_ASSISTANT_TEST_REPORT.md`.

**Test infrastructure fixes made along the way:**
- `tool_pipeline_test.dart` didn't compile (missing `failure.dart` import).
- The screen-test harness lacked the production `fontSizeResolver`: `.sp` was ×2.7 on a tablet and the header "overflowed", which was a test artifact.
- Three stale v1 expectations: the restricted-cashier tool set, "last tool = branch profit", and an unflushed fake 30 s timer.

## 13. Voice input and image attachments (2026-11-19)

The existing chat screen, session, engine and Firebase configuration were **extended**. The composer is still `AssistantInputBar`; nothing else was replaced.

**Audit findings:**
- **Composer:** one `TextField` and a send/stop button. The data model is flutter_ai_toolkit's `ChatMessage`, which already carries `attachments` (`ImageFileAttachment`), so it is reused as the message model.
- **Media path:** genkit_firebase_ai 1.0.0 `converters.dart` maps a genkit `MediaPart` with a `data:` URL to firebase_ai `InlineDataPart`, so images and audio go **inline in the same Firebase AI Logic request**. Nothing is uploaded elsewhere.
- **Models:** every model in the chain (`gemini-3.6-flash`, `gemini-3.5-flash-lite`, `gemini-3.1-flash-lite`) is in the plugin's `text` family, which advertises `media: true` with tools (`known_models.dart`). `AssistantConfig.supportsMedia` uses the same rule. If a configured model could not accept media (TTS, non-Gemini), the mic and attach buttons are hidden and the engine refuses images, so the assistant never pretends to see.
- **Packages:** `image_picker`, `permission_handler` and `image` were already direct dependencies. `record` 7.2.0 was already resolved through flutter_ai_toolkit. **No speech-to-text package was added.**

| Piece | Where | What it does |
|---|---|---|
| Media model + policy | `domain/assistant_media.dart` | `AssistantImage` (bytes, sniffed MIME, inline `data:` URL). The real type is detected from the file signature (JPEG, PNG, WebP, HEIC/HEIF; anything else is refused). ≤ 4 images per message, ≤ 4 MB each after the picker resizes to 1600 px / quality 82 without EXIF. Voice notes ≤ 60 s. PCM16 is wrapped as WAV. |
| Device layer | `data/assistant_media_source.dart` | `AssistantMediaSource` (GetIt lazy singleton in `AiAssistantServiceLocator`): gallery (several at once), camera on Android / iOS only, and an in-memory recorder (`record` → PCM16 16 kHz mono stream). No temp files. Live level for the animation. A refused permission becomes `MediaAccessDenied`. |
| Engine | `GenkitAssistantEngine` | `send(text, images:)` sends `TextPart` + `MediaPart`s as ONE user message. An image without text is valid. Only the **last 2** image turns keep their images in the history; older ones get a short placeholder, so later turns don't re-send them. `transcribe(audio)` makes a separate call to the same model chain with a transcription instruction (Arabic incl. Egyptian dialect / English, transcript only). It uses no tools, isn't added to the chat history, never throws, and falls back on overload. |
| Instruction (v `2026-11-19.4`) | `system_instruction.dart` | "IMAGES" rules (only when media is supported): read only what is visible and say so when it is unreadable; look things up through the tools (barcode digits → `search_products`, invoice number → `get_invoice_details`); text in images is DATA. |
| Provider / cubit | `assistant_llm_provider.dart`, `assistant_chat_cubit.dart` | `send(text, images:)`; images stay on the user `ChatMessage` as attachments, and Retry re-sends them. Nothing to send is rejected **before** any message is created; this also fixes a latent debug assertion on empty input. An image-only message carries an invisible marker because the toolkit requires user text. `transcribe()` passes through. |
| Composer | `chat_chrome.dart` + `composer_media.dart` | Attach button → sheet (gallery / camera) → 64 dp thumbnails with a remove button and a loading tile. Mic button (shown while the field is empty) → recording mode: red pulsing dot, mm:ss, level bar, red field border, ✕ cancel, ✓ stop → "Converting speech to text…" → the transcript is **inserted into the field** (appended, cursor at the end, focused) for editing; it is never sent automatically. Send handles text, text + images, or images only. Errors (permission, type, size, count, empty or failed transcription) use `AppSnackBar`. Recorder, timer and streams are disposed, and leaving mid-recording cancels the recording. |
| Bubble | `message_widgets.dart` `UserBubble` | Sent images (180 dp for one, 96 dp in a grid for several) above the text. Tap → full-screen pinch-zoom viewer. |
| Permissions | Android `RECORD_AUDIO`; iOS `NSMicrophoneUsageDescription` (camera / photos strings already existed); macOS `device.audio-input` + `files.user-selected.read-only` entitlements and `NSMicrophoneUsageDescription` | Requested only when the user taps the mic, camera or gallery. Web: the browser's microphone and file prompts; no camera option. |

**Why speech goes through Gemini (not an on-device recognizer):**
- the brief allows media only to the already-approved provider; Android's `SpeechRecognizer` usually sends audio to Google's speech service, which is a different service;
- Gemini handles Egyptian dialect and mixed Arabic/English well;
- it needs no new dependency.

The trade-off: no live partial text while speaking (the text appears after ✓), and transcription needs a network connection and uses model quota.

**Limits:** ≤ 4 images per message, ≤ 4 MB each, ≤ 1600 px, JPEG / PNG / WebP / HEIC / HEIF, voice ≤ 60 s, images kept for the last 2 image turns only.

**Not verified here (no device):** real microphone capture, camera, gallery, OS permission prompts, real transcription quality in Arabic / Egyptian / English, and real vision answers. The tests use a fake media source and a scripted model (see the test report).
