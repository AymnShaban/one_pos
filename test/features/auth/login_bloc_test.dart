import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:one_pos/core/bloc/paginated_bloc/paginated_bloc.dart';
import 'package:one_pos/core/network/client/api_consumer.dart';
import 'package:one_pos/core/permissions/permissions.dart';
import 'package:one_pos/core/storage/hive/hive_service_impl.dart';
import 'package:one_pos/features/auth/data/datasources/login_data_source.dart';
import 'package:one_pos/features/auth/presentation/manager/log_in_bloc/log_in_bloc.dart';
import 'package:one_pos/features/auth/presentation/manager/log_in_bloc/log_in_event.dart';

class _Server implements HttpClientAdapter {
  int status = 200;
  String body = '{}';
  bool offline = false;
  Completer<void>? gate;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (gate != null) await gate!.future;
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _user(String token) => {
  'usID': 9,
  'usName': 'cashier',
  'fullUserName': 'Cashier Nine',
  'token': token,
  'full_Access': false,
  'showPrice': true,
  'userBranchesList': const [],
};

void main() {
  final hive = HiveServiceImpl.instance;
  late Directory tmp;
  late _Server server;
  late LoginBloc bloc;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('login_bloc_test');
    await HiveServiceImpl.initAt(tmp.path);
  });

  tearDownAll(() async {
    await Hive.close();
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });

  setUp(() async {
    await hive.clearSession();
    GetIt.I.registerSingleton<HiveServiceImpl>(hive);
    GetIt.I.registerSingleton<PermissionService>(
      PermissionService(userReader: hive.getUserModel),
    );
    server = _Server();
    bloc = LoginBloc(
      loginDataSource: LoginDataSourceImpl(
        BaseApiConsumer(
          dio: Dio(BaseOptions(baseUrl: 'https://api.example.invalid'))
            ..httpClientAdapter = server,
          retryDelay: Duration.zero,
        ),
      ),
    );
  });

  tearDown(() async {
    await bloc.close();
    await GetIt.I.reset();
  });

  Future<List<Status>> submit() async {
    final statuses = <Status>[];
    final finished = Completer<void>();
    final sub = bloc.stream.listen((s) {
      statuses.add(s.status);
      if ((s.status == Status.success || s.status == Status.failure) &&
          !finished.isCompleted) {
        finished.complete();
      }
    });
    bloc.add(
      const LoginSubmitted(phone: 'cashier', password: 'pw', rememberMe: true),
    );
    await finished.future.timeout(const Duration(seconds: 5));
    await sub.cancel();
    return statuses;
  }

  test(
    'TEST-005: success persists the token and refreshes permissions',
    () async {
      server.body = jsonEncode(_user('jwt-9'));
      expect(GetIt.I<PermissionService>().isAuthenticated, isFalse);

      expect(await submit(), [Status.loading, Status.success]);
      expect(hive.getJwtToken(), 'jwt-9');
      expect(hive.getUserModel()?.userId, 9);
      expect(GetIt.I<PermissionService>().isAuthenticated, isTrue);
      expect(server.requests.single.method, 'POST');
      expect(server.requests.single.data, {
        'userName': 'cashier',
        'password': 'pw',
        'rememberMe': true,
      });
    },
  );

  test('TEST-005: an empty token is a failure and nothing is stored', () async {
    server.body = jsonEncode(_user(''));
    expect(await submit(), [Status.loading, Status.failure]);
    expect(bloc.state.errorMessage, 'invalid_credentials');
    expect(hive.getJwtToken(), isNull);
    expect(GetIt.I<PermissionService>().isAuthenticated, isFalse);
  });

  test('TEST-005: a rejected login is a failure state', () async {
    server
      ..status = 401
      ..body = '{"message": "wrong password"}';
    expect(await submit(), [Status.loading, Status.failure]);
    expect(hive.getJwtToken(), isNull);
  });

  test('TEST-005: an unexpected body never leaks raw response text', () async {
    server.body = '"<html>secret</html>"';
    expect(await submit(), [Status.loading, Status.failure]);
    expect(bloc.state.errorMessage, isNot(contains('secret')));
    expect(hive.getJwtToken(), isNull);
  });

  test(
    'TEST-005: wrongly typed fields are a parsing failure, nothing stored',
    () async {
      server.body = jsonEncode({..._user('x'), 'token': 12345});
      expect(await submit(), [Status.loading, Status.failure]);
      expect(hive.getJwtToken(), isNull);
      expect(GetIt.I<PermissionService>().isAuthenticated, isFalse);
    },
  );

  test('TEST-005: a network error is a failure, nothing stored', () async {
    server.offline = true;
    expect(await submit(), [Status.loading, Status.failure]);
    expect(bloc.state.errorMessage, isNotEmpty);
    expect(hive.getJwtToken(), isNull);
  });

  test(
    'TEST-005: a failed attempt then a success clears the old error',
    () async {
      server
        ..status = 401
        ..body = '{"message": "wrong password"}';
      await submit();
      expect(bloc.state.errorMessage, isNotNull);

      server
        ..status = 200
        ..body = jsonEncode(_user('jwt-2'));
      expect(await submit(), [Status.loading, Status.success]);
      expect(bloc.state.errorMessage, isNull);
      expect(bloc.state.failure, isNull);
      expect(hive.getJwtToken(), 'jwt-2');
    },
  );

  test(
    'TEST-005: a second submit while one is in flight sends nothing',
    () async {
      server
        ..gate = Completer<void>()
        ..body = jsonEncode(_user('jwt-3'));
      final done = submit();
      await pumpEventQueue();
      bloc.add(
        const LoginSubmitted(
          phone: 'cashier',
          password: 'pw',
          rememberMe: true,
        ),
      );
      await pumpEventQueue();
      server.gate!.complete();
      expect(await done, [Status.loading, Status.success]);
      await pumpEventQueue();
      expect(server.requests, hasLength(1));
    },
  );

  test(
    'TEST-005: if reading permissions fails they fail closed, login still saved',
    () async {
      GetIt.I.unregister<PermissionService>();
      var calls = 0;
      GetIt.I.registerSingleton<PermissionService>(
        PermissionService(
          userReader: () {
            calls++;
            throw StateError('corrupt user box');
          },
        ),
      );
      server.body = jsonEncode(_user('jwt-4'));
      expect(await submit(), [Status.loading, Status.success]);
      expect(calls, 2, reason: 'constructor + refresh() after login');
      expect(GetIt.I<PermissionService>().isAuthenticated, isFalse);
      expect(GetIt.I<PermissionService>().canSeePrices, isFalse);
      expect(hive.getJwtToken(), 'jwt-4');
    },
  );
}
