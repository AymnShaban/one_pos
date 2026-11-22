import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:genkit/genkit.dart';
import 'package:one_pos/core/constant/app_colors.dart';
import 'package:one_pos/core/firebase/firebase_bootstrap.dart';
import 'package:one_pos/core/theme/app_font_scale.dart';
import 'package:one_pos/feature/ai_assistant/data/assistant_session_factory.dart';
import 'package:one_pos/feature/ai_assistant/domain/assistant_availability.dart';
import 'package:one_pos/feature/ai_assistant/domain/assistant_config.dart';
import 'package:one_pos/feature/ai_assistant/domain/assistant_tool.dart';
import 'package:one_pos/feature/ai_assistant/presentation/assistant_suggestions.dart';
import 'package:one_pos/feature/ai_assistant/presentation/screens/ai_assistant_screen.dart';
import 'package:one_pos/feature/ai_assistant/presentation/widgets/assistant_entry_button.dart';
import 'package:one_pos/feature/ai_assistant/presentation/widgets/chat/chat_chrome.dart';
import 'package:one_pos/feature/ai_assistant/presentation/widgets/chat/message_widgets.dart';
import 'package:one_pos/feature/ai_assistant/presentation/widgets/chat/result_cards.dart';

import 'fakes.dart';

AssistantSessionFactory fakeFactory({
  List<FakeStep> script = const [FakeStep.text('ok')],
  AssistantPrincipal principal = fullAccess,
  AssistantConfig config = const AssistantConfig(),
  bool hang = false,
}) {
  final ai = testGenkit();
  final model = ScriptedModel(ai, script, hang: hang);
  return AssistantSessionFactory(
    catalog: () => fakeCatalog(),
    principal: () => principal,
    config: config,
    ai: ai,
    model: model.ref,
    clock: () => fixedNow,
  );
}

Future<void> pumpApp(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(390, 844),
  Locale locale = const Locale('ar'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.runAsync(() async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
        path: 'assets/translation',
        fallbackLocale: const Locale('ar'),
        startLocale: locale,
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          // Same font scaling as main.dart (phone 1.0 / tablet 1.15–1.25),
          // not ScreenUtil's linear default (×2.7 on a 1024dp tablet).
          minTextAdapt: true,
          fontSizeResolver: AppFontScale.resolveSp,
          builder: (context, _) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: home,
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 400));
  });
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pump();
}

/// Lets the genkit loop (real async) progress while the UI pumps.
Future<void> settleTurn(WidgetTester tester, {int rounds = 12}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('ai_input')), text);
  await tester.tap(find.byKey(const ValueKey('ai_send_button')));
  await tester.pump();
}

bool _decoColor(Widget w, Color c) =>
    w is Container &&
    w.decoration is BoxDecoration &&
    (w.decoration! as BoxDecoration).color == c;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Layout: ar/en/fr × phone/small/tablet', () {
    const sizes = {
      'phone': Size(390, 844),
      'small phone': Size(320, 640),
      'tablet': Size(1024, 768),
    };
    for (final locale in const [Locale('ar'), Locale('en'), Locale('fr')]) {
      for (final e in sizes.entries) {
        testWidgets('${locale.languageCode} · ${e.key}', (tester) async {
          await pumpApp(
            tester,
            AiAssistantScreen(factory: fakeFactory()),
            size: e.value,
            locale: locale,
          );
          expect(tester.takeException(), isNull);
          expect(find.byType(AssistantHeader), findsOneWidget);
          expect(find.byKey(const ValueKey('ai_welcome')), findsOneWidget);
          expect(find.byType(AssistantInputBar), findsOneWidget);
          final list = find.byKey(const ValueKey('ai_messages'));
          expect(
            Directionality.of(tester.element(list)),
            locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
          final w = tester.getSize(list).width;
          expect(w, lessThanOrEqualTo(AiAssistantScreen.maxContentWidth));
          if (e.key == 'tablet') {
            expect(
              tester.getTopLeft(list).dx,
              closeTo((e.value.width - w) / 2, 1),
            );
          }
        });
      }
    }
  });

  testWidgets(
    'header: white, primary back arrow, avatar, title, green status dot',
    (tester) async {
      await pumpApp(tester, AiAssistantScreen(factory: fakeFactory()));
      final header = find.byType(AssistantHeader);
      final material = tester.widget<Material>(
        find.descendant(of: header, matching: find.byType(Material)).first,
      );
      expect(material.color, AppColors.whiteColor);
      expect(
        tester.widget<IconButton>(find.byKey(const ValueKey('ai_back'))).color,
        AppColors.mainAppColor,
      );
      expect(
        find.descendant(of: header, matching: find.byType(AssistantAvatar)),
        findsOneWidget,
      );
      expect(find.text('المساعد الذكي'), findsOneWidget);
      expect(find.text('جاهز للإجابة من بيانات متجرك'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).color == AppColors.green &&
              (w.decoration! as BoxDecoration).shape == BoxShape.circle,
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'welcome state: Today chip, welcome bubble, permitted suggestions only',
    (tester) async {
      await pumpApp(
        tester,
        AiAssistantScreen(factory: fakeFactory(principal: restrictedCashier)),
      );
      expect(find.text('اليوم'), findsOneWidget);
      expect(find.textContaining('مرحباً'), findsOneWidget);
      expect(find.text('مبيعات اليوم'), findsNothing); // money: not allowed
      expect(find.text('النواقص'), findsOneWidget);
      expect(find.text('الأكثر مبيعاً'), findsOneWidget);
    },
  );

  test('suggestions: priority order, max 5, only permitted tools', () {
    expect(AssistantSuggestions.keysFor(['search_products']), [
      'ai_assistant.suggestion_find_product',
    ]);
    expect(
      AssistantSuggestions.keysFor(fakeCatalog().map((t) => t.name)).length,
      AssistantSuggestions.max,
    );
    expect(AssistantSuggestions.keysFor(const []), isEmpty);
  });

  testWidgets(
    'answered: done chip, intro, list card with exact figures, follow-up; RTL sides',
    (tester) async {
      final factory = fakeFactory(
        script: [
          const FakeStep.tools([
            ('get_low_stock_items', {'limit': 3}),
          ]),
          const FakeStep.text(
            'وجدت 3 أصناف قاربت على النفاد:\nتحب أعرض لك تفاصيل أحدها؟',
          ),
        ],
      );
      await pumpApp(tester, AiAssistantScreen(factory: factory));
      await send(tester, 'ما الأصناف التي قاربت على النفاد؟');
      await settleTurn(tester);

      expect(
        find.byKey(const ValueKey('ai_tool_chip_get_low_stock_items_done')),
        findsOneWidget,
      );
      expect(find.text('تم الاستعلام عن المخزون'), findsOneWidget);
      expect(find.textContaining('وجدت 3 أصناف'), findsOneWidget);
      expect(find.textContaining('تحب أعرض لك'), findsOneWidget);
      expect(find.byType(ListCard), findsOneWidget);
      // Figures come from the endpoint data (FakeLowStock), not the model.
      expect(find.text('صنف 2'), findsOneWidget);
      expect(find.text('متبقي 0'), findsOneWidget);
      // Card order inside the bubble: chip → intro → card → follow-up.
      final chipY = tester.getTopLeft(find.text('تم الاستعلام عن المخزون')).dy;
      final introY = tester.getTopLeft(find.textContaining('وجدت 3 أصناف')).dy;
      final cardY = tester.getTopLeft(find.byType(ListCard)).dy;
      final followY = tester.getTopLeft(find.textContaining('تحب أعرض لك')).dy;
      expect(chipY < introY && introY < cardY && cardY < followY, isTrue);
      // RTL: user bubble on the left (end), assistant on the right (start).
      final user = tester.getCenter(
        find.text('ما الأصناف التي قاربت على النفاد؟'),
      );
      expect(user.dx, lessThan(tester.getCenter(find.byType(ListCard)).dx));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'thinking: dots inside an assistant bubble; send becomes stop; stop works',
    (tester) async {
      final factory = fakeFactory(
        script: const [FakeStep.text('never')],
        hang: true,
      );
      await pumpApp(tester, AiAssistantScreen(factory: factory));
      await send(tester, 'مبيعات النهارده كام');
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const ValueKey('ai_typing_dots')), findsOneWidget);
      expect(find.byKey(const ValueKey('ai_stop_button')), findsOneWidget);
      expect(find.byKey(const ValueKey('ai_send_button')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('ai_stop_button')));
      await settleTurn(tester, rounds: 3);
      expect(find.byKey(const ValueKey('ai_send_button')), findsOneWidget);
      // Flush the fake "hanging" model's 30 s timer (test double only).
      await tester.pump(const Duration(seconds: 31));
    },
  );

  testWidgets('a finished tool shows its chip while the model still writes', (
    tester,
  ) async {
    final gate = Completer<void>();
    final ai = testGenkit();
    var calls = 0;
    ai.defineModel(
      name: 'gated',
      fn: (req, ctx) async {
        calls++;
        if (calls == 1) {
          return ModelResponse(
            finishReason: FinishReason.stop,
            message: Message(
              role: Role.model,
              content: [
                ToolRequestPart(
                  toolRequest: ToolRequest(
                    name: 'get_low_stock_items',
                    input: const {},
                  ),
                ),
              ],
            ),
          );
        }
        await gate.future;
        return ModelResponse(
          finishReason: FinishReason.stop,
          message: Message(
            role: Role.model,
            content: [TextPart(text: 'done')],
          ),
        );
      },
    );
    final factory = AssistantSessionFactory(
      catalog: () => fakeCatalog(),
      principal: () => fullAccess,
      ai: ai,
      model: modelRef('gated'),
      clock: () => fixedNow,
    );
    await pumpApp(tester, AiAssistantScreen(factory: factory));
    await send(tester, 'النواقص');
    await settleTurn(tester, rounds: 6);
    expect(
      find.byKey(const ValueKey('ai_tool_chip_get_low_stock_items_done')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('ai_typing_dots')), findsOneWidget);
    gate.complete();
    await settleTurn(tester, rounds: 4);
  });

  testWidgets(
    'error: friendly bubble + Retry, no raw exception; retry keeps ONE user message',
    (tester) async {
      final factory = fakeFactory(
        script: [
          for (var i = 0; i < 4; i++)
            const FakeStep.tools([('get_low_stock_items', {})]),
          const FakeStep.text('recovered'),
        ],
        config: const AssistantConfig(
          maxModelTurns: 1,
          maxToolCallsPerTurn: 50,
        ),
      );
      await pumpApp(
        tester,
        AiAssistantScreen(factory: factory),
        locale: const Locale('en'),
      );
      await send(tester, 'low stock?');
      await settleTurn(tester);
      expect(find.byKey(const ValueKey('ai_error_banner')), findsOneWidget);
      expect(
        find.text(
          'This question needs too many steps. Please ask something more specific.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Exception'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('ai_retry')));
      await settleTurn(tester);
      expect(find.text('low stock?'), findsOneWidget);
    },
  );

  testWidgets('clear chat empties the conversation; welcome remains', (
    tester,
  ) async {
    await pumpApp(
      tester,
      AiAssistantScreen(
        factory: fakeFactory(script: const [FakeStep.text('hello there')]),
      ),
      locale: const Locale('en'),
    );
    await send(tester, 'hi');
    await settleTurn(tester);
    expect(find.textContaining('hello there'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ai_clear_chat')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ai_clear_confirm')));
    await tester.pumpAndSettle();
    expect(find.textContaining('hello there'), findsNothing);
    expect(find.byKey(const ValueKey('ai_welcome')), findsOneWidget);
  });

  testWidgets('user bubble + input use AppColors; send icon mirrors in RTL', (
    tester,
  ) async {
    await pumpApp(
      tester,
      AiAssistantScreen(
        factory: fakeFactory(script: const [FakeStep.text('ok')]),
      ),
    );
    await send(tester, 'سؤال');
    await settleTurn(tester);
    final bubble = tester.widget<Container>(
      find
          .ancestor(of: find.text('سؤال'), matching: find.byType(Container))
          .first,
    );
    expect((bubble.decoration! as BoxDecoration).color, AppColors.mainAppColor);
    final icon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const ValueKey('ai_send_button')),
        matching: find.byType(Icon),
      ),
    );
    expect(icon.icon!.matchTextDirection, isTrue);
    expect(
      find.byWidgetPredicate((w) => _decoColor(w, AppColors.backgroundColor)),
      findsWidgets,
    );
  });

  testWidgets('not available → localized message, no input bar', (
    tester,
  ) async {
    await pumpApp(
      tester,
      AiAssistantScreen(factory: fakeFactory(), available: false),
      locale: const Locale('fr'),
    );
    expect(find.byType(AssistantInputBar), findsNothing);
    expect(
      find.text("L'assistant n'est pas disponible sur cet appareil."),
      findsOneWidget,
    );
  });

  group('Entry point guard', () {
    testWidgets('hidden when unavailable', (tester) async {
      await pumpApp(
        tester,
        Scaffold(
          floatingActionButton: AssistantEntryButton(
            available: false,
            factory: fakeFactory,
          ),
        ),
      );
      expect(find.byKey(const ValueKey('ai_assistant_fab')), findsNothing);
    });

    testWidgets('shown when available: ≥48dp, primary, opens the chat', (
      tester,
    ) async {
      await pumpApp(
        tester,
        Scaffold(
          floatingActionButton: AssistantEntryButton(
            available: true,
            factory: fakeFactory,
          ),
        ),
        locale: const Locale('en'),
      );
      final fab = find.byKey(const ValueKey('ai_assistant_fab'));
      expect(tester.getSize(fab).width, greaterThanOrEqualTo(48));
      expect(
        tester.widget<FloatingActionButton>(fab).backgroundColor,
        AppColors.mainAppColor,
      );
      await tester.tap(fab);
      await tester.pumpAndSettle();
      expect(find.byType(AiAssistantScreen), findsOneWidget);
    });

    test('availability: platform × Firebase × auth', () {
      for (final p in [
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      ]) {
        expect(
          AssistantAvailability.isAvailable(
            firebaseReady: true,
            isAuthenticated: true,
            isWeb: false,
            platform: p,
          ),
          isTrue,
        );
      }
      for (final p in [TargetPlatform.windows, TargetPlatform.linux]) {
        expect(
          AssistantAvailability.isAvailable(
            firebaseReady: true,
            isAuthenticated: true,
            isWeb: false,
            platform: p,
          ),
          isFalse,
        );
      }
      expect(
        FirebaseBootstrap.platformHasFirebase(
          isWeb: false,
          platform: TargetPlatform.linux,
        ),
        isFalse,
      );
    });
  });

  testWidgets(
    'cards render exact endpoint figures (entity, stats, long list with "show more")',
    (tester) async {
      final factory = fakeFactory(
        script: [
          const FakeStep.tools([
            ('get_invoice_details', {'invoice_number': 10316}),
            ('get_cash_movements', {}),
            ('get_today_invoices', {'limit': 20}),
          ]),
          const FakeStep.text('Here you go'),
        ],
      );
      await pumpApp(
        tester,
        AiAssistantScreen(factory: factory),
        locale: const Locale('en'),
        size: const Size(430, 3200),
      );
      await send(tester, 'invoice 10316, cash and invoices');
      await settleTurn(tester, rounds: 16);
      expect(find.byType(EntityCard), findsOneWidget);
      expect(find.text('#10316'), findsOneWidget);
      expect(find.text('9.00 د.ك'), findsOneWidget); // currency after amount
      expect(find.byType(StatsCard), findsOneWidget);
      expect(find.text('150.00 KWD'), findsOneWidget); // 250 receipts − 100
      expect(find.byType(ListCard), findsOneWidget);
      expect(find.byKey(const ValueKey('ai_card_show_more')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
