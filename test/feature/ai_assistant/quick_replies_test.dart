import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/constant/app_colors.dart';
import 'package:one_pos/core/theme/app_font_scale.dart';
import 'package:one_pos/feature/ai_assistant/domain/assistant_config.dart';
import 'package:one_pos/feature/ai_assistant/domain/clarification.dart';
import 'package:one_pos/feature/ai_assistant/presentation/screens/ai_assistant_screen.dart';
import 'package:one_pos/feature/ai_assistant/presentation/widgets/chat/message_widgets.dart';
import 'package:one_pos/feature/ai_assistant/presentation/widgets/chat/quick_replies.dart';
import 'package:one_pos/feature/ai_assistant/presentation/widgets/chat/result_cards.dart';

import 'assistant_screen_test.dart' show fakeFactory, pumpApp, settleTurn, send;
import 'fakes.dart';

const _period = AssistantQuestion(
  text: 'For which period?',
  kind: QuestionKind.period,
);

const _candidates = AssistantQuestion(
  text: 'Which one?',
  kind: QuestionKind.choice,
  choices: [
    QuickReply.text('Ahmed Ali', detail: 'C-55 · •••• 567'),
    QuickReply.text(
      'Ahmed Hassan Abdelrahman Mohamed El-Sayed Trading Company',
      detail: 'C-56',
    ),
  ],
  offerCancel: true,
);

/// The question bubble + its chips, in the real app chrome (theme, locale,
/// ScreenUtil with the production font scaling).
Future<List<String>> pumpQuestion(
  WidgetTester tester,
  AssistantQuestion q, {
  Locale locale = const Locale('en'),
  Size size = const Size(390, 844),
  ThemeData? theme,
}) async {
  final sent = <String>[];
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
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
          minTextAdapt: true,
          fontSizeResolver: AppFontScale.resolveSp,
          builder: (context, _) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            theme: theme,
            home: Scaffold(
              body: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AiAssistantScreen.maxContentWidth,
                  ),
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      AssistantBubble(
                        time: fixedNow,
                        children: [Text(q.text)],
                      ),
                      QuickReplyBar(
                        question: q,
                        onSend: sent.add,
                        clock: () => fixedNow,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 400));
  });
  await tester.pump();
  return sent;
}

void main() {
  group('Question bubble + chips: ar/en/fr × light/dark × phone/small/tablet', () {
    const sizes = {
      'phone': Size(390, 844),
      'small': Size(320, 640),
      'tablet': Size(1024, 768),
    };
    const labels = {
      'ar': ['اليوم', 'أمس', 'هذا الأسبوع', 'هذا الشهر', 'فترة مخصصة…'],
      'en': ['Today', 'Yesterday', 'This week', 'This month', 'Custom…'],
      'fr': ["Aujourd'hui", 'Hier', 'Cette semaine', 'Ce mois-ci', 'Personnalisée…'],
    };
    for (final lang in labels.keys) {
      for (final dark in [false, true]) {
        for (final s in sizes.entries) {
          testWidgets('$lang · ${dark ? 'dark' : 'light'} · ${s.key}', (
            tester,
          ) async {
            await pumpQuestion(
              tester,
              _period,
              locale: Locale(lang),
              size: s.value,
              theme: dark ? ThemeData.dark() : null,
            );
            expect(tester.takeException(), isNull);
            for (final l in labels[lang]!) {
              expect(find.text(l), findsOneWidget, reason: l);
            }
            await pumpQuestion(
              tester,
              _candidates,
              locale: Locale(lang),
              size: s.value,
              theme: dark ? ThemeData.dark() : null,
            );
            expect(tester.takeException(), isNull); // long names: no overflow
            expect(find.text('C-55 · •••• 567'), findsOneWidget);
            expect(
              find.byKey(const ValueKey('ai_quick_reply_qr_cancel')),
              findsOneWidget,
            );
            // Chips sit under the bubble, aligned with it, and inside the
            // capped content width.
            final bar = tester.getRect(
              find.byKey(const ValueKey('ai_quick_replies')),
            );
            final bubble = tester.getRect(find.byType(AssistantBubble));
            expect(bar.top, greaterThanOrEqualTo(bubble.bottom - 1));
            expect(bar.width, lessThanOrEqualTo(AiAssistantScreen.maxContentWidth));
          });
        }
      }
    }
  });

  testWidgets('chips use AppColors (white, primary border/text), ≥44dp', (
    tester,
  ) async {
    await pumpQuestion(tester, _candidates, theme: ThemeData.dark());
    final chip = find.byKey(const ValueKey('ai_quick_reply_0'));
    final material = tester.widget<Material>(
      find.descendant(of: chip, matching: find.byType(Material)).first,
    );
    expect(material.color, AppColors.whiteColor);
    final side = (material.shape! as RoundedRectangleBorder).side;
    expect(side.color, AppColors.mainAppColor);
    final label = tester.widget<Text>(find.text('Ahmed Ali'));
    expect(label.style!.color, AppColors.mainAppColor);
    final detail = tester.widget<Text>(find.text('C-55 · •••• 567'));
    expect(detail.style!.color, AppColors.textMuted);
    expect(tester.getSize(chip).height, greaterThanOrEqualTo(44));
    final cancel = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('ai_quick_reply_qr_cancel')),
        matching: find.byType(Text),
      ),
    );
    expect(cancel.style!.color, AppColors.textMuted);
  });

  testWidgets('tapping a chip sends its localized label as the answer', (
    tester,
  ) async {
    final sent = await pumpQuestion(tester, _period, locale: const Locale('ar'));
    await tester.tap(find.byKey(const ValueKey('ai_quick_reply_qr_yesterday')));
    expect(sent, ['أمس']);
    final sent2 = await pumpQuestion(tester, _candidates);
    await tester.tap(find.text('Ahmed Ali'));
    expect(sent2, ['Ahmed Ali']);
  });

  testWidgets('Custom… opens the app date picker; cancel sends nothing', (
    tester,
  ) async {
    final sent = await pumpQuestion(tester, _period);
    await tester.tap(find.byKey(const ValueKey('ai_quick_reply_qr_custom')));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(sent, isEmpty);
  });

  testWidgets('Custom… range → "From <from> to <to>" is sent', (tester) async {
    final sent = await pumpQuestion(tester, _period);
    await tester.tap(find.byKey(const ValueKey('ai_quick_reply_qr_custom')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5')); // start: 5 Nov (first picker opens on 1 Nov)
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK')); // end: today (initial date)
    await tester.pumpAndSettle();
    expect(sent, ['From 2026-11-05 to 2026-11-19']);
  });

  group('In the chat screen', () {
    testWidgets('missing value → question bubble + chips; tapping a chip '
        'completes the request and the chips disappear', (tester) async {
      final factory = fakeFactory(
        config: const AssistantConfig(minIntervalBetweenMessages: Duration.zero),
        script: const [
          FakeStep.tools([('get_store_setup', {})]),
          FakeStep.text('What would you like to see?'),
          FakeStep.tools([
            ('get_store_setup', {'kind': 'branches'}),
          ]),
          FakeStep.text('Your branches:'),
        ],
      );
      await pumpApp(
        tester,
        AiAssistantScreen(factory: factory),
        locale: const Locale('en'),
      );
      await send(tester, 'list our setup');
      await settleTurn(tester);
      expect(find.textContaining('What would you like to see?'), findsOneWidget);
      expect(find.byKey(const ValueKey('ai_quick_replies')), findsOneWidget);
      expect(find.text('Payment methods'), findsOneWidget);
      // no red "failed" chip for a question
      expect(find.byKey(const ValueKey('ai_tool_chip_get_store_setup_failed')), findsNothing);

      await tester.tap(find.text('Branches'));
      await tester.pump();
      await settleTurn(tester);
      expect(find.byKey(const ValueKey('ai_quick_replies')), findsNothing);
      expect(find.byType(ListCard), findsOneWidget);
      expect(find.textContaining('Your branches'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('typing a free answer still works and removes the chips', (
      tester,
    ) async {
      final factory = fakeFactory(
        config: const AssistantConfig(minIntervalBetweenMessages: Duration.zero),
        script: const [
          FakeStep.tools([
            (
              'ask_user',
              {
                'question': 'For which period?',
                'kind': 'period',
                'tool': 'get_sales_report',
              },
            ),
          ]),
          FakeStep.text('For which period?'),
          FakeStep.tools([
            ('get_sales_report', {'period': 'last week'}),
          ]),
          FakeStep.text('Sales last week:'),
        ],
      );
      await pumpApp(
        tester,
        AiAssistantScreen(factory: factory),
        locale: const Locale('fr'),
      );
      await send(tester, 'rapport des ventes');
      await settleTurn(tester);
      expect(find.text('Hier'), findsOneWidget);
      await send(tester, 'last week');
      await settleTurn(tester);
      expect(find.byKey(const ValueKey('ai_quick_replies')), findsNothing);
      expect(find.text('last week'), findsOneWidget); // the user bubble
      expect(tester.takeException(), isNull);
    });
  });
}
