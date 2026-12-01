import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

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
    final locale = context.locale;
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
