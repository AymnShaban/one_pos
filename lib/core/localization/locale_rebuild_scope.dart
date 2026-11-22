import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

/// Rebuilds the whole subtree when the app locale changes.
///
/// easy_localization only notifies widgets that read `context.locale`. Text
/// produced with `'key'.tr()` inside a `const` widget, or on a page lower in
/// the navigation stack, would otherwise keep showing the previous language
/// until something else rebuilt it. Placed in `MaterialApp.builder`, this
/// covers every route, dialog and bottom sheet.
///
/// It only marks existing elements dirty — no remount — so all state
/// (navigation stack, form fields, scroll positions, blocs) is preserved.
class LocaleRebuildScope extends StatefulWidget {
  const LocaleRebuildScope({super.key, required this.child});

  final Widget child;

  @override
  State<LocaleRebuildScope> createState() => _LocaleRebuildScopeState();
}

class _LocaleRebuildScopeState extends State<LocaleRebuildScope> {
  Locale? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = context.locale; // registers the dependency
    if (_locale != null && _locale != locale) {
      void markAll(Element e) {
        e.markNeedsBuild();
        e.visitChildren(markAll);
      }

      (context as Element).visitChildren(markAll);
    }
    _locale = locale;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
