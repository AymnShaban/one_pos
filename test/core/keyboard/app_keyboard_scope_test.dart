import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/keyboard/keyboard.dart';

final _android = TargetPlatformVariant.only(TargetPlatform.android);
final _iOS = TargetPlatformVariant.only(TargetPlatform.iOS);
const _mobile = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});

Widget app(Widget home, {TextDirection direction = TextDirection.ltr}) =>
    MaterialApp(
      builder: (context, child) => Directionality(
        textDirection: direction,
        child: AppKeyboardScope(child: child!),
      ),
      home: home,
    );

class _Form extends StatefulWidget {
  const _Form({this.onButton, this.onSubmitted});

  final VoidCallback? onButton;
  final ValueChanged<String>? onSubmitted;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final amount = TextEditingController();
  final readOnly = TextEditingController(text: 'fixed');
  final disabled = TextEditingController();
  final discount = TextEditingController();
  final notes = TextEditingController();

  @override
  void dispose() {
    for (final c in [amount, readOnly, disabled, discount, notes]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        key: const ValueKey('scroll'),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              key: const ValueKey('amount'),
              controller: amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onSubmitted: widget.onSubmitted,
            ),
            TextField(
              key: const ValueKey('readOnly'),
              controller: readOnly,
              readOnly: true,
            ),
            TextField(
              key: const ValueKey('disabled'),
              controller: disabled,
              enabled: false,
            ),
            TextField(
              key: const ValueKey('discount'),
              controller: discount,
              keyboardType: TextInputType.number,
            ),
            TextField(
              key: const ValueKey('notes'),
              controller: notes,
              maxLines: 3,
            ),
            ElevatedButton(
              key: const ValueKey('button'),
              onPressed: widget.onButton,
              child: const Text('Save'),
            ),
            const SizedBox(key: ValueKey('blank'), height: 400),
          ],
        ),
      ),
    );
  }
}

EditableTextState _editable(WidgetTester tester, String key) =>
    tester.state<EditableTextState>(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(EditableText),
      ),
    );

bool _focused(WidgetTester tester, String key) =>
    _editable(tester, key).widget.focusNode.hasFocus;

void _showKeyboard(WidgetTester tester, [double logical = 300]) {
  tester.view.viewInsets = FakeViewPadding(
    bottom: logical * tester.view.devicePixelRatio,
  );
}

Future<void> _dragBlank(WidgetTester tester, double dy) =>
    tester.dragFrom(const Offset(795, 300), Offset(0, dy));

void _hideKeyboard(WidgetTester tester) {
  tester.view.viewInsets = FakeViewPadding.zero;
}

void main() {
  tearDown(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.implicitView!;
    view.resetViewInsets();
  });

  group('tap outside', () {
    testWidgets('the first tap focuses the field and opens the keyboard', (
      tester,
    ) async {
      await tester.pumpWidget(app(const _Form()));
      await tester.tap(find.byKey(const ValueKey('amount')));
      await tester.pump();
      expect(_focused(tester, 'amount'), isTrue);
      expect(tester.testTextInput.isVisible, isTrue);
    }, variant: _mobile);

    testWidgets('tapping a blank area closes the keyboard', (tester) async {
      await tester.pumpWidget(app(const _Form()));
      await tester.tap(find.byKey(const ValueKey('amount')));
      await tester.pump();
      await tester.enterText(find.byKey(const ValueKey('amount')), '12.5');

      await tester.tap(find.byKey(const ValueKey('blank')));
      await tester.pump();

      expect(_focused(tester, 'amount'), isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
      expect(_editable(tester, 'amount').widget.controller.text, '12.5');
    }, variant: _mobile);

    testWidgets(
      'tapping another field moves focus without closing the keyboard',
      (tester) async {
        await tester.pumpWidget(app(const _Form()));
        await tester.tap(find.byKey(const ValueKey('amount')));
        await tester.pump();
        tester.testTextInput.log.clear();

        await tester.tap(find.byKey(const ValueKey('discount')));
        await tester.pump();

        expect(_focused(tester, 'discount'), isTrue);
        expect(tester.testTextInput.isVisible, isTrue);
        expect(
          tester.testTextInput.log.map((c) => c.method),
          isNot(contains('TextInput.hide')),
        );
      },
      variant: _mobile,
    );

    testWidgets('a scroll that starts outside keeps the keyboard open', (
      tester,
    ) async {
      await tester.pumpWidget(app(const _Form()));
      await tester.tap(find.byKey(const ValueKey('amount')));
      await tester.pump();

      await _dragBlank(tester, -120);
      await tester.pumpAndSettle();

      expect(_focused(tester, 'amount'), isTrue);
    }, variant: _mobile);

    testWidgets('buttons still work while the keyboard is open, and nothing is '
        'submitted', (tester) async {
      var pressed = 0;
      final submitted = <String>[];
      await tester.pumpWidget(
        app(_Form(onButton: () => pressed++, onSubmitted: submitted.add)),
      );
      await tester.tap(find.byKey(const ValueKey('amount')));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('button')));
      await tester.pump();

      expect(pressed, 1);
      expect(_focused(tester, 'amount'), isFalse);
      expect(submitted, isEmpty);
    }, variant: _mobile);

    testWidgets('tapping inside the field keeps focus and the value', (
      tester,
    ) async {
      await tester.pumpWidget(app(const _Form()));
      await tester.tap(find.byKey(const ValueKey('notes')));
      await tester.pump();
      await tester.enterText(find.byKey(const ValueKey('notes')), 'a\nb');
      await tester.tap(find.byKey(const ValueKey('notes')));
      await tester.pump();
      expect(_focused(tester, 'notes'), isTrue);
      expect(_editable(tester, 'notes').widget.controller.text, 'a\nb');
    }, variant: _mobile);

    testWidgets(
      'inside a dialog: a blank tap closes the keyboard, not the dialog',
      (tester) async {
        await tester.pumpWidget(
          app(
            Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => const AlertDialog(
                        title: Text('Qty', key: ValueKey('title')),
                        content: TextField(
                          key: ValueKey('qty'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('qty')));
        await tester.pump();
        expect(_focused(tester, 'qty'), isTrue);

        await tester.tap(find.byKey(const ValueKey('title')));
        await tester.pump();

        expect(_focused(tester, 'qty'), isFalse);
        expect(find.byType(AlertDialog), findsOneWidget);
      },
      variant: _mobile,
    );

    testWidgets('inside a bottom sheet: a blank tap closes the keyboard', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    builder: (_) => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Search', key: ValueKey('sheetTitle')),
                          TextField(key: ValueKey('search')),
                        ],
                      ),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('search')));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('sheetTitle')));
      await tester.pump();

      expect(_focused(tester, 'search'), isFalse);
      expect(find.byKey(const ValueKey('search')), findsOneWidget);
    }, variant: _mobile);
  });

  group('iOS accessory bar', () {
    final done = find.byKey(const ValueKey('keyboard_accessory_done'));
    final next = find.byKey(const ValueKey('keyboard_accessory_next'));
    final previous = find.byKey(const ValueKey('keyboard_accessory_previous'));

    testWidgets('Next / Previous skip read-only and disabled fields', (
      tester,
    ) async {
      await tester.pumpWidget(app(const _Form()));
      await tester.tap(find.byKey(const ValueKey('amount')));
      _showKeyboard(tester);
      await tester.pump();

      expect(done, findsOneWidget);
      expect(tester.widget<IconButton>(previous).onPressed, isNull);

      await tester.tap(next);
      await tester.pump();
      expect(_focused(tester, 'discount'), isTrue);
      expect(tester.testTextInput.isVisible, isTrue);

      await tester.tap(next);
      await tester.pump();
      expect(_focused(tester, 'notes'), isTrue);
      expect(tester.widget<IconButton>(next).onPressed, isNull);

      await tester.tap(previous);
      await tester.pump();
      expect(_focused(tester, 'discount'), isTrue);
    }, variant: _iOS);

    testWidgets('Done closes the keyboard without submitting', (tester) async {
      final submitted = <String>[];
      await tester.pumpWidget(app(_Form(onSubmitted: submitted.add)));
      await tester.tap(find.byKey(const ValueKey('amount')));
      _showKeyboard(tester);
      await tester.pump();
      await tester.enterText(find.byKey(const ValueKey('amount')), '7');

      await tester.tap(done);
      await tester.pump();

      expect(_focused(tester, 'amount'), isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
      expect(submitted, isEmpty);
      expect(_editable(tester, 'amount').widget.controller.text, '7');
    }, variant: _iOS);

    testWidgets('the bar counts as keyboard: the focused field stays visible', (
      tester,
    ) async {
      await tester.pumpWidget(app(const _Form()));
      await tester.tap(find.byKey(const ValueKey('amount')));
      _showKeyboard(tester);
      await tester.pump();

      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      final bar = tester.getRect(find.byType(KeyboardAccessoryBar));
      expect(bar.bottom, closeTo(screen.height - 300, 0.01));
      final scaffoldBody = tester.getRect(find.byType(SingleChildScrollView));
      expect(scaffoldBody.bottom, lessThanOrEqualTo(bar.top + 0.01));
    }, variant: _iOS);

    testWidgets(
      'a single plain text field gets no bar (return key closes it)',
      (tester) async {
        await tester.pumpWidget(
          app(
            const Scaffold(
              body: Center(child: TextField(key: ValueKey('search'))),
            ),
          ),
        );
        await tester.tap(find.byKey(const ValueKey('search')));
        _showKeyboard(tester);
        await tester.pump();
        expect(find.byType(KeyboardAccessoryBar), findsNothing);
      },
      variant: _iOS,
    );

    testWidgets('a lone number field gets Done only', (tester) async {
      await tester.pumpWidget(
        app(
          const Scaffold(
            body: Center(
              child: TextField(
                key: ValueKey('qty'),
                keyboardType: TextInputType.number,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('qty')));
      _showKeyboard(tester);
      await tester.pump();
      expect(done, findsOneWidget);
      expect(next, findsNothing);
    }, variant: _iOS);

    testWidgets('no bar on Android', (tester) async {
      await tester.pumpWidget(app(const _Form()));
      await tester.tap(find.byKey(const ValueKey('amount')));
      _showKeyboard(tester);
      await tester.pump();
      expect(find.byType(KeyboardAccessoryBar), findsNothing);
    }, variant: _android);

    testWidgets('Next follows RTL reading order', (tester) async {
      await tester.pumpWidget(
        app(
          const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(child: TextField(key: ValueKey('first'))),
                  SizedBox(width: 16),
                  Expanded(child: TextField(key: ValueKey('second'))),
                ],
              ),
            ),
          ),
          direction: TextDirection.rtl,
        ),
      );
      expect(
        tester.getCenter(find.byKey(const ValueKey('first'))).dx,
        greaterThan(tester.getCenter(find.byKey(const ValueKey('second'))).dx),
      );
      await tester.tap(find.byKey(const ValueKey('first')));
      _showKeyboard(tester);
      await tester.pump();
      await tester.tap(next);
      await tester.pump();
      expect(_focused(tester, 'second'), isTrue);
    }, variant: _iOS);
  });

  group('iOS swipe down', () {
    testWidgets(
      'dragging a scroll view down closes the keyboard; up does not',
      (tester) async {
        await tester.pumpWidget(app(const _Form()));
        await _dragBlank(tester, -200);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('discount')));
        await tester.pump();

        await _dragBlank(tester, -60);
        await tester.pumpAndSettle();
        expect(_focused(tester, 'discount'), isTrue);

        await _dragBlank(tester, 80);
        await tester.pumpAndSettle();
        expect(_focused(tester, 'discount'), isFalse);
      },
      variant: _iOS,
    );

    testWidgets('not on Android: scrolling keeps the keyboard', (tester) async {
      await tester.pumpWidget(app(const _Form()));
      await tester.tap(find.byKey(const ValueKey('amount')));
      await tester.pump();
      await _dragBlank(tester, 80);
      await tester.pumpAndSettle();
      expect(_focused(tester, 'amount'), isTrue);
    }, variant: _android);
  });

  group('Android keyboard hidden (system Back)', () {
    testWidgets('closing the keyboard releases focus', (tester) async {
      await tester.pumpWidget(app(const _Form()));
      await tester.tap(find.byKey(const ValueKey('amount')));
      _showKeyboard(tester);
      await tester.pump();
      expect(_focused(tester, 'amount'), isTrue);

      _hideKeyboard(tester);
      await tester.pump();
      await tester.pump();

      expect(_focused(tester, 'amount'), isFalse);
    }, variant: _android);

    testWidgets('Back with the keyboard hidden still pops the route', (
      tester,
    ) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          builder: (context, child) => AppKeyboardScope(child: child!),
          home: const Scaffold(body: Text('home')),
        ),
      );
      navigator.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const _Form()),
      );
      await tester.pumpAndSettle();
      expect(find.text('home'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    }, variant: _android);
  });

  group('KeyboardFocus', () {
    testWidgets('nextOrDone moves on, then closes on the last field', (
      tester,
    ) async {
      await tester.pumpWidget(app(const _Form()));
      await tester.tap(find.byKey(const ValueKey('discount')));
      await tester.pump();
      KeyboardFocus.nextOrDone();
      await tester.pump();
      expect(_focused(tester, 'notes'), isTrue);
      KeyboardFocus.nextOrDone();
      await tester.pump();
      expect(_focused(tester, 'notes'), isFalse);
    });

    test('number / decimal / phone pads have no return key', () {
      EditableText field(TextInputType type) => EditableText(
        controller: TextEditingController(),
        focusNode: FocusNode(),
        style: const TextStyle(),
        cursorColor: const Color(0xFF000000),
        backgroundCursorColor: const Color(0xFF000000),
        keyboardType: type,
      );
      expect(KeyboardFocus.lacksReturnKey(field(TextInputType.number)), isTrue);
      expect(
        KeyboardFocus.lacksReturnKey(
          field(const TextInputType.numberWithOptions(decimal: true)),
        ),
        isTrue,
      );
      expect(KeyboardFocus.lacksReturnKey(field(TextInputType.phone)), isTrue);
      expect(
        KeyboardFocus.lacksReturnKey(
          field(const TextInputType.numberWithOptions(signed: true)),
        ),
        isFalse,
      );
      expect(KeyboardFocus.lacksReturnKey(field(TextInputType.text)), isFalse);
    });
  });
}
