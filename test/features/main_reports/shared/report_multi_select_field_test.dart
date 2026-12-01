import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/widgets/state_views/state_views.dart';
import 'package:one_pos/features/main_reports/shared/presentation/widgets/report_filter_widgets.dart';

import '../../../helpers/pump_app.dart';

class _Item {
  const _Item(this.id, this.name);
  final int id;
  final String name;
}

const _items = [
  _Item(1, 'Main branch with a fairly long name'),
  _Item(2, 'Second'),
  _Item(3, 'Third'),
];

class _Harness extends StatefulWidget {
  const _Harness({
    this.initial = const {},
    this.items = _items,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.enabled = true,
    this.collapsible = false,
    this.initiallyExpanded = true,
    this.useList = false,
  });

  final Set<int> initial;
  final List<_Item> items;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final bool enabled;
  final bool collapsible;
  final bool initiallyExpanded;
  final bool useList;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late Set<int> selected = {...widget.initial};
  int toggles = 0;
  int selectAlls = 0;
  int clears = 0;

  void _toggle(_Item item) => setState(() {
    toggles++;
    if (!selected.remove(item.id)) selected.add(item.id);
  });

  void _selectAll() => setState(() {
    selectAlls++;
    selected = widget.items.map((e) => e.id).toSet();
  });

  void _clear() => setState(() {
    clears++;
    selected = {};
  });

  @override
  Widget build(BuildContext context) {
    final Widget child = widget.useList
        ? ReportMultiSelectList<_Item, int>(
            items: widget.items,
            idOf: (e) => e.id,
            labelOf: (e) => e.name,
            selectedIds: selected,
            onToggle: _toggle,
            onSelectAll: _selectAll,
            onClear: _clear,
            allLabel: 'ALL',
            isLoading: widget.isLoading,
            errorMessage: widget.errorMessage,
            onRetry: widget.onRetry,
            enabled: widget.enabled,
            disabledHint: 'locked',
          )
        : ReportMultiSelectField<_Item, int>(
            title: 'Branches',
            icon: Icons.store,
            items: widget.items,
            idOf: (e) => e.id,
            labelOf: (e) => e.name,
            selectedIds: selected,
            onToggle: _toggle,
            onSelectAll: _selectAll,
            onClear: _clear,
            showClearButton: true,
            isLoading: widget.isLoading,
            errorMessage: widget.errorMessage,
            onRetry: widget.onRetry,
            enabled: widget.enabled,
            collapsible: widget.collapsible,
            initiallyExpanded: widget.initiallyExpanded,
            twoColumnThreshold: 2,
          );
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: child,
      ),
    );
  }
}

_HarnessState _state(WidgetTester tester) =>
    tester.state<_HarnessState>(find.byType(_Harness));

IconData? _iconFor(WidgetTester tester, String label) {
  final tile = find.ancestor(
    of: find.text(label),
    matching: find.byType(ReportCheckboxTile),
  );
  return tester
      .widget<Icon>(find.descendant(of: tile, matching: find.byType(Icon)))
      .icon;
}

void main() {
  tearDown(() async => GetIt.I.reset());

  testWidgets('shows initial selection and summary', (tester) async {
    await pumpApp(tester, const _Harness(initial: {2}));
    expect(_iconFor(tester, 'Second'), Icons.check_box);
    expect(_iconFor(tester, 'Third'), Icons.check_box_outline_blank);
    expect(find.textContaining('1 / 3'), findsOneWidget);
  });

  testWidgets('toggling one item calls onToggle', (tester) async {
    await pumpApp(tester, const _Harness());
    await tester.tap(find.text('Third'));
    await tester.pump();
    expect(_state(tester).toggles, 1);
    expect(_state(tester).selected, {3});
    expect(_iconFor(tester, 'Third'), Icons.check_box);
  });

  testWidgets('select all then clear via the header button', (tester) async {
    await pumpApp(tester, const _Harness());
    await tester.tap(find.byType(ReportSelectAllButton));
    await tester.pump();
    expect(_state(tester).selectAlls, 1);
    expect(_state(tester).selected, {1, 2, 3});
    await tester.tap(find.byType(ReportSelectAllButton));
    await tester.pump();
    expect(_state(tester).clears, 1);
    expect(_state(tester).selected, isEmpty);
  });

  testWidgets('clear button appears only with a selection', (tester) async {
    await pumpApp(tester, const _Harness());
    expect(find.byIcon(Icons.close), findsNothing);
    await tester.tap(find.text('Second'));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(_state(tester).clears, 1);
    expect(_state(tester).selected, isEmpty);
  });

  testWidgets('collapsible field hides and shows the items', (tester) async {
    await pumpApp(
      tester,
      const _Harness(collapsible: true, initiallyExpanded: false),
    );
    expect(find.text('Second'), findsNothing);
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pump();
    expect(find.text('Second'), findsOneWidget);
  });

  testWidgets('loading state shows a loading field', (tester) async {
    await pumpApp(tester, const _Harness(isLoading: true, items: []));
    expect(find.byType(AppLoadingField), findsOneWidget);
    expect(find.byType(ReportSelectAllButton), findsNothing);
  });

  testWidgets('error state shows retry and calls it', (tester) async {
    var retries = 0;
    await pumpApp(
      tester,
      _Harness(errorMessage: 'boom', items: const [], onRetry: () => retries++),
    );
    expect(find.text('boom'), findsOneWidget);
    await tester.tap(find.byType(TextButton));
    await tester.pump();
    expect(retries, 1);
  });

  testWidgets('empty state shows a message', (tester) async {
    await pumpApp(tester, const _Harness(items: []));
    expect(find.byType(ReportCheckboxTile), findsNothing);
    expect(find.byType(Text), findsWidgets);
  });

  testWidgets('disabled field ignores taps', (tester) async {
    await pumpApp(tester, const _Harness(enabled: false));
    await tester.tap(find.text('Second'), warnIfMissed: false);
    await tester.tap(find.byType(ReportSelectAllButton), warnIfMissed: false);
    await tester.pump();
    expect(_state(tester).toggles, 0);
    expect(_state(tester).selectAlls, 0);
  });

  testWidgets('list: all tile selects all, shows partial, then clears', (
    tester,
  ) async {
    await pumpApp(tester, const _Harness(useList: true, initial: {1}));
    expect(_iconFor(tester, 'ALL'), Icons.indeterminate_check_box);
    await tester.tap(find.text('ALL'));
    await tester.pump();
    expect(_state(tester).selected, {1, 2, 3});
    expect(_iconFor(tester, 'ALL'), Icons.check_box);
    await tester.tap(find.text('ALL'));
    await tester.pump();
    expect(_state(tester).clears, 1);
    expect(_state(tester).selected, isEmpty);
  });

  testWidgets('list: disabled shows the hint and ignores taps', (tester) async {
    await pumpApp(tester, const _Harness(useList: true, enabled: false));
    expect(find.text('locked'), findsOneWidget);
    await tester.tap(find.text('Second'), warnIfMissed: false);
    await tester.pump();
    expect(_state(tester).toggles, 0);
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final size in const [Size(320, 568), Size(412, 915)]) {
      testWidgets('no overflow ${locale.languageCode} '
          '${size.width.toInt()}x${size.height.toInt()}', (tester) async {
        await pumpApp(
          tester,
          const _Harness(initial: {1}),
          locale: locale,
          size: size,
        );
        expect(takeLayoutErrors(tester), isEmpty);
        await pumpApp(
          tester,
          const _Harness(useList: true, initial: {1}),
          locale: locale,
          size: size,
        );
        expect(takeLayoutErrors(tester), isEmpty);
      });
    }
  }
}
