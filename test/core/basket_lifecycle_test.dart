import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/di/services_imports.dart';
import 'package:one_pos/features/basket/basket_imports.dart';

class _Basket extends Fake implements IBasket {}

void main() {
  late GetIt getIt;

  setUp(() async {
    getIt = GetIt.asNewInstance();
    getIt.registerSingleton<IBasket>(_Basket());
    await BasketServiceLocator.init(getIt: getIt);
  });

  tearDown(() => getIt.reset());

  test(
    'ARCH-004: a session reset closes the previous BasketBloc exactly once',
    () async {
      final previous = getIt<BasketBloc>();
      expect(previous.isClosed, isFalse);

      await getIt.resetLazySingleton<BasketBloc>();
      expect(previous.isClosed, isTrue);

      final next = getIt<BasketBloc>();
      expect(identical(next, previous), isFalse);
      expect(next.isClosed, isFalse);

      await getIt.resetLazySingleton<BasketBloc>();
      expect(next.isClosed, isTrue);
      await previous.close();
    },
  );

  test(
    'ARCH-004: a reset before first use does not create or close a bloc',
    () async {
      await getIt.resetLazySingleton<BasketBloc>();
      expect(getIt<BasketBloc>().isClosed, isFalse);
    },
  );

  test(
    'ARCH-004: providers never close shared blocs nor leak factory blocs',
    () {
      final sources = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .map(
            (f) =>
                (f.path, f.readAsStringSync().replaceAll(RegExp(r'\s+'), ' ')),
          )
          .toList();
      final kinds = <String, String>{};
      final reg = RegExp(
        r'register(Factory|LazySingleton|Singleton)<(\w+Bloc)>',
      );
      for (final (_, s) in sources) {
        for (final m in reg.allMatches(s)) {
          kinds[m.group(2)!] = m.group(1)!;
        }
      }
      expect(kinds['BasketBloc'], 'LazySingleton');
      final violations = <String>[];
      for (final (path, s) in sources) {
        for (final m in RegExp(
          r'create: \(_\) => getIt<(\w+Bloc)>\(\)',
        ).allMatches(s)) {
          final kind = kinds[m.group(1)];
          if (kind != null && kind != 'Factory') {
            violations.add('$path ${m.group(1)}');
          }
        }
        for (final m in RegExp(
          r'\.value\(value: getIt<(\w+Bloc)>\(\)',
        ).allMatches(s)) {
          if (kinds[m.group(1)] == 'Factory') {
            violations.add('$path ${m.group(1)}');
          }
        }
      }
      expect(violations, isEmpty);
    },
  );
}
