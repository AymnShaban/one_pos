import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/core/storage/hive/hive_service_impl.dart';
import 'package:one_pos/features/auth/data/datasources/auth_data_source.dart';
import 'package:one_pos/features/settings/settings_imports.dart';

import '../../helpers/pump_app.dart';

class _Auth extends Fake implements AuthDataSource {
  Completer<Either<Failure, void>> pending = Completer();
  int calls = 0;

  @override
  Future<Either<Failure, void>> deactivateDevice({
    required String activationCode,
  }) {
    calls++;
    return pending.future;
  }
}

void main() {
  late Directory tmp;
  final hive = HiveServiceImpl.instance;

  setUpAll(() async {
    PackageInfo.setMockInitialValues(
      appName: 'one_pos',
      packageName: 'test',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    tmp = await Directory.systemTemp.createTemp('settings_reset_ui');
    await HiveServiceImpl.initAt(tmp.path);
    await hive.saveActivationCode('AAAA-BBBB-CCCC-DDDD');
  });

  tearDownAll(() async {
    await Hive.close();
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });

  tearDown(() async => GetIt.I.reset());

  Finder progress() => find.byKey(const ValueKey('settings_reset_progress'));

  testWidgets(
    'UI-009: reset shows a blocking progress layer, then recovers on failure',
    (tester) async {
      final auth = _Auth();
      final bloc = SettingsBloc(hiveService: hive, authDataSource: auth);
      await pumpApp(
        tester,
        BlocProvider.value(value: bloc, child: const SettingsTab()),
      );
      for (var i = 0; i < 5 && bloc.state.items.isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(bloc.state.items, isNotEmpty);
      expect(progress(), findsNothing);

      bloc.add(const ResetActivationRequested());
      await tester.pump();
      await tester.pump();
      expect(progress(), findsOneWidget);
      final absorbing = tester
          .widgetList<AbsorbPointer>(find.byType(AbsorbPointer))
          .where((w) => w.absorbing);
      expect(absorbing, isNotEmpty);

      bloc.add(const ResetActivationRequested());
      await tester.pump();
      expect(auth.calls, 1);

      auth.pending.complete(Left(ServerFailure(message: 'deactivation_error')));
      await tester.pump();
      await tester.pump();
      expect(progress(), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(hive.getActivationCode(), isNotNull);
      expect(
        tester
            .widgetList<AbsorbPointer>(find.byType(AbsorbPointer))
            .where((w) => w.absorbing),
        isEmpty,
      );

      auth.pending = Completer();
      bloc.add(const ResetActivationRequested());
      await tester.pump();
      await tester.pump();
      expect(progress(), findsOneWidget);
      expect(auth.calls, 2);
      auth.pending.complete(Left(ServerFailure(message: 'deactivation_error')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
      await tester.runAsync(bloc.close);
    },
  );
}
