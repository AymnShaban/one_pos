import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/features/support/data/datasources/support_data_source.dart';

import '../../helpers/pump_app.dart';

void main() {
  tearDown(() async => GetIt.I.reset());

  testWidgets('UI-016: FAQ and contact labels follow a language switch', (
    tester,
  ) async {
    late BuildContext ctx;
    await pumpApp(
      tester,
      Builder(
        builder: (context) {
          ctx = context;
          return const SizedBox();
        },
      ),
      locale: const Locale('en'),
    );
    final faq = (await const SupportDataSource().getFaqs()).first;
    final channel = (await const SupportDataSource().getChannels()).first;
    final englishQuestion = faq.question;
    final englishLabel = channel.label;
    expect(englishQuestion, isNot(faq.questionKey));

    await tester.runAsync(() => ctx.setLocale(const Locale('ar')));
    await tester.pumpAndSettle();

    expect(faq.question, isNot(englishQuestion));
    expect(faq.question, isNot(faq.questionKey));
    expect(channel.label, isNot(englishLabel));
  });
}
