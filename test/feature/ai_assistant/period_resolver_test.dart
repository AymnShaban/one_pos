import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/ai_assistant/domain/period_resolver.dart';

void main() {
  // Thursday 19 Nov 2026, 10:30 (fixed clock). Week starts on Saturday.
  final r = PeriodResolver(DateTime(2026, 11, 19, 10, 30));
  DateTime d(int m, int day, [int y = 2026]) => DateTime(y, m, day);

  void ok(String phrase, DateTime from, DateTime to) {
    final res = r.resolve(phrase);
    expect(res.isOk, isTrue, reason: '"$phrase" → $res');
    expect(res.from, from, reason: '"$phrase" from');
    expect(res.to, to, reason: '"$phrase" to');
  }

  void fails(String phrase, PeriodFailure why) {
    final res = r.resolve(phrase);
    expect(res.failure, why, reason: '"$phrase" → $res');
  }

  group('Arabic (Egyptian dialect + MSA)', () {
    test('days', () {
      ok('النهارده', d(11, 19), d(11, 19));
      ok('النهاردة', d(11, 19), d(11, 19));
      ok('اليوم', d(11, 19), d(11, 19));
      ok('امبارح', d(11, 18), d(11, 18));
      ok('إمبارح', d(11, 18), d(11, 18));
      ok('أمس', d(11, 18), d(11, 18));
      ok('وامبارح؟', d(11, 18), d(11, 18)); // follow-up form
      ok('أول امبارح', d(11, 17), d(11, 17));
    });

    test('weeks / months / years', () {
      ok('الأسبوع ده', d(11, 14), d(11, 19)); // Sat 14 → today
      ok('هذا الأسبوع', d(11, 14), d(11, 19));
      ok('الأسبوع اللي فات', d(11, 7), d(11, 13));
      ok('الشهر ده', d(11, 1), d(11, 19));
      ok('الشهر اللي فات', d(10, 1), d(10, 31));
      ok('الشهر الماضي', d(10, 1), d(10, 31));
      ok('السنة دي', d(1, 1), d(11, 19));
      ok('السنة اللي فاتت', d(1, 1, 2025), d(12, 31, 2025));
    });

    test('ranges with Arabic-Indic digits', () {
      ok('من ١ لـ ١٥', d(11, 1), d(11, 15));
      ok('من 1 ل 15', d(11, 1), d(11, 15));
      ok('من ١ الى ١٥ الشهر اللي فات', d(10, 1), d(10, 15));
      ok('آخر ٧ أيام', d(11, 13), d(11, 19));
      ok('من 2026-11-01 إلى 2026-11-15', d(11, 1), d(11, 15));
    });
  });

  group('English / French', () {
    test('relative', () {
      ok('today', d(11, 19), d(11, 19));
      ok('Yesterday?', d(11, 18), d(11, 18));
      ok('and yesterday?', d(11, 18), d(11, 18));
      ok('this week', d(11, 14), d(11, 19));
      ok('last week', d(11, 7), d(11, 13));
      ok('This month', d(11, 1), d(11, 19));
      ok('last month', d(10, 1), d(10, 31));
      ok('last 7 days', d(11, 13), d(11, 19));
      ok('from 1 to 15', d(11, 1), d(11, 15));
      ok("aujourd'hui", d(11, 19), d(11, 19));
      ok('hier', d(11, 18), d(11, 18));
      ok('Ce mois-ci', d(11, 1), d(11, 19));
      ok('le mois dernier', d(10, 1), d(10, 31));
      ok('du 1 au 15', d(11, 1), d(11, 15));
    });

    test('explicit dates (incl. the Custom chip value)', () {
      ok('From 2026-11-01 to 2026-11-15', d(11, 1), d(11, 15));
      ok('Du 2026-11-01 au 2026-11-15', d(11, 1), d(11, 15));
      ok('01/11/2026 - 15/11/2026', d(11, 1), d(11, 15));
      ok('2026-11-03', d(11, 3), d(11, 3));
    });

    test('quick-reply chip labels resolve (ar / en / fr)', () {
      for (final p in ['اليوم', 'Today', "Aujourd'hui"]) {
        ok(p, d(11, 19), d(11, 19));
      }
      for (final p in ['أمس', 'Yesterday', 'Hier']) {
        ok(p, d(11, 18), d(11, 18));
      }
      for (final p in ['هذا الأسبوع', 'This week', 'Cette semaine']) {
        ok(p, d(11, 14), d(11, 19));
      }
      for (final p in ['هذا الشهر', 'This month', 'Ce mois-ci']) {
        ok(p, d(11, 1), d(11, 19));
      }
    });
  });

  group('ambiguous / invalid → asked again, never guessed', () {
    test('future start', () {
      fails('من 20 لـ 25', PeriodFailure.future);
      fails('2026-12-01', PeriodFailure.future);
    });
    test('future end is clamped to today', () {
      ok('من 10 لـ 25', d(11, 10), d(11, 19));
    });
    test('invalid', () {
      fails('من 15 لـ 10', PeriodFailure.invalid);
      fails('31/02/2026', PeriodFailure.invalid);
      fails('last 0 days', PeriodFailure.invalid);
    });
    test('unknown', () {
      fails('banana', PeriodFailure.unknown);
      fails('', PeriodFailure.unknown);
      fails('من 1 لـ 15 رمضان', PeriodFailure.unknown);
    });
  });

  test('normalize: digits, alef, ta marbuta, tashkeel, accents', () {
    expect(PeriodResolver.normalize('النَّهارْدة؟'), 'النهارده');
    expect(PeriodResolver.normalize('١٢٣ ۴۵'), '123 45');
    expect(PeriodResolver.normalize('Ce Mois-Ci'), 'ce mois-ci');
    expect(PeriodResolver.normalize('année'), 'annee');
  });
}
