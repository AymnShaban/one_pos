// End-to-end tests for session expiration on HTTP 401 (SEC-006 / API-013 /
// SEC-013 / API-005). Uses the REAL BaseApiConsumer + Dio (with a fake HTTP
// adapter), the REAL SessionManager and the REAL HiveServiceImpl (opened in a
// temp directory) and LookupCache.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:one_pos/core/cache/lookup_cache.dart';
import 'package:one_pos/core/constant/end_points.dart';
import 'package:one_pos/core/http/api_consumer.dart';
import 'package:one_pos/core/http/either.dart';
import 'package:one_pos/core/http/failure.dart';
import 'package:one_pos/core/local/hive_service_impl.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/permissions/permissions.dart';
import 'package:one_pos/core/session/session_manager.dart';
import 'package:one_pos/feature/auth/models/user_model.dart';

typedef _Handler = Future<ResponseBody> Function(RequestOptions options);

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);
  _Handler handler;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    calls++;
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _body(String text, int status, {String type = 'application/json'}) =>
    ResponseBody.fromString(
      text,
      status,
      headers: {
        Headers.contentTypeHeader: [type],
      },
    );

UserModel _user(int id, String token) => UserModel(
      userId: id,
      userName: 'u$id',
      fullUserName: 'User $id',
      token: token,
      fullAccess: false,
      showPrice: true,
      userBranchesList: const [],
    );

final _activationConfig = <String, dynamic>{
  // Placeholder only — not a real endpoint.
  'BaseURL': 'https://tenant.example.invalid/api',
  'Server': 'srv',
};

void main() {
  late Directory tmp;
  final hive = HiveServiceImpl.instance;

  late _FakeAdapter adapter;
  late BaseApiConsumer consumer;
  late PermissionService permissions;
  late SessionManager session;
  late int clears;
  late int navigations;
  late int notifications;
  late Completer<void> navigated;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('session_expiry_test');
    await HiveServiceImpl.initAt(tmp.path);
  });

  tearDownAll(() async {
    await Hive.close();
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });

  Future<void> loginAs(UserModel user) async {
    await hive.saveJwtToken(user.token);
    await hive.cacheUserModel(user);
    await hive.saveUserId(user.userId);
    permissions.refresh();
    session.onAuthenticated();
  }

  setUp(() async {
    // Installation-level state that must survive any session expiry.
    await hive.saveActivationCode('ABCD-EFGH-IJKL-MNOP');
    await hive.saveAppConfig(_activationConfig);
    await hive.clearSession();
    LookupCache.instance.clear();

    clears = 0;
    navigations = 0;
    notifications = 0;
    navigated = Completer<void>();

    permissions = PermissionService(userReader: hive.getUserModel);
    session = SessionManager(
      clearStoredSession: () async {
        clears++;
        await hive.clearSession();
      },
      permissions: permissions,
      currentToken: hive.getJwtToken,
      notifySessionExpired: () => notifications++,
      navigateToLogin: () {
        navigations++;
        if (!navigated.isCompleted) navigated.complete();
      },
    );

    adapter = _FakeAdapter((_) async => _body('{}', 200));
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.invalid'))
      ..httpClientAdapter = adapter
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            // Same rule as the production interceptor in service_locator.dart.
            final token = hive.getJwtToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            handler.next(options);
          },
        ),
      );
    consumer = BaseApiConsumer(
      dio: dio,
      retryDelay: Duration.zero,
      onUnauthorized: ({String? requestAuthHeader}) =>
          session.handleUnauthorized(requestAuthHeader: requestAuthHeader),
      publicEndpoints: const {EndPoints.logIn},
    );

    await loginAs(_user(1, 'token-A'));
    await hive.saveBasketItem(
      const ItemModel.empty().copyWith(productId: 7, barCode: 'B7', price: 5),
    );
  });

  Future<void> expectExpired() async {
    await navigated.future.timeout(const Duration(seconds: 5));
    expect(navigations, 1);
    expect(notifications, 1);
    expect(clears, 1);
    expect(hive.getJwtToken(), isNull);
    expect(hive.getUserModel(), isNull);
    expect(permissions.isAuthenticated, isFalse);
  }

  Future<void> expectStillLoggedIn() async {
    // Give any (wrong) async logout a chance to run.
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(navigations, 0);
    expect(clears, 0);
    expect(hive.getJwtToken(), 'token-A');
    expect(hive.getUserModel()?.userId, 1);
  }

  group('401 on an authenticated request expires the session', () {
    test('1. empty body', () async {
      adapter.handler = (_) async => _body('', 401);
      final r = await consumer.get('/api/protected');
      expect(r, isA<Left<Failure, dynamic>>());
      expect((r as Left).value, isA<UnauthorizedFailure>());
      await expectExpired();
      expect(adapter.calls, 1, reason: '401 must never be retried');
    });

    test('2. JSON body', () async {
      adapter.handler =
          (_) async => _body('{"message":"Token expired"}', 401);
      final r = await consumer.post('/api/protected', data: {'a': 1});
      expect((r as Left).value, isA<UnauthorizedFailure>());
      await expectExpired();
    });

    test('3. plain-text body', () async {
      adapter.handler =
          (_) async => _body('Unauthorized', 401, type: 'text/plain');
      final r = await consumer.get('/api/protected');
      expect((r as Left).value, isA<UnauthorizedFailure>());
      await expectExpired();
    });

    test('3b. malformed JSON body', () async {
      adapter.handler = (_) async => _body('{not json', 401, type: 'text/plain');
      await consumer.get('/api/protected');
      await expectExpired();
    });
  });

  test('4. simultaneous 401s trigger exactly one logout/navigation', () async {
    adapter.handler = (_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return _body('', 401);
    };
    await Future.wait([
      consumer.get('/api/a'),
      consumer.get('/api/b'),
      consumer.post('/api/c'),
      consumer.get('/api/d'),
    ]);
    await expectExpired();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(navigations, 1);
    expect(notifications, 1);
    expect(clears, 1);
  });

  group('5. login endpoint 401 is not a session expiry', () {
    test('logged out user, wrong credentials', () async {
      await hive.clearSession();
      permissions.refresh();
      adapter.handler = (_) async => _body('', 401);
      final r = await consumer.post(EndPoints.logIn, data: {'userName': 'x'});
      expect((r as Left).value, isA<UnauthorizedFailure>());
      await Future<void>.delayed(const Duration(milliseconds: 150));
      expect(navigations, 0);
      expect(clears, 0);
      expect(notifications, 0);
    });

    test('even if a token is still stored', () async {
      adapter.handler = (_) async => _body('', 401);
      await consumer.post(EndPoints.logIn, data: {'userName': 'x'});
      await expectStillLoggedIn();
    });
  });

  test('6. HTTP 403 does not log out', () async {
    adapter.handler = (_) async => _body('{"message":"forbidden"}', 403);
    final r = await consumer.get('/api/protected');
    expect((r as Left).value, isA<ForbiddenFailure>());
    expect(adapter.calls, 1, reason: '403 must not be retried');
    await expectStillLoggedIn();
  });

  test('7. HTTP 500 does not log out (and is not retried)', () async {
    adapter.handler = (_) async => _body('', 500);
    final r = await consumer.get('/api/protected');
    expect((r as Left).value, isA<ServerFailure>());
    expect(adapter.calls, 1);
    await expectStillLoggedIn();
  });

  test('8. network timeout does not log out (and is retried)', () async {
    adapter.handler = (o) async => throw DioException(
          requestOptions: o,
          type: DioExceptionType.connectionTimeout,
        );
    final r = await consumer.get('/api/protected');
    expect((r as Left).value, isA<RequestTimeOutFailure>());
    expect(adapter.calls, 3, reason: '1 attempt + 2 retries for transient');
    await expectStillLoggedIn();
  });

  test('8b. connection error does not log out', () async {
    adapter.handler = (o) async => throw DioException(
          requestOptions: o,
          type: DioExceptionType.connectionError,
        );
    final r = await consumer.get('/api/protected');
    expect((r as Left).value, isA<NetworkFailure>());
    await expectStillLoggedIn();
  });

  test('9 & 10. user data cleared; activation and Base URL preserved', () async {
    expect(await hive.getBasketItems(), isNotEmpty);
    adapter.handler = (_) async => _body('', 401);
    await consumer.get('/api/protected');
    await expectExpired();

    expect(hive.getUserId(), isNull);
    expect(await hive.getBasketItems(), isEmpty);
    // Installation-level settings survive.
    expect(hive.getActivationCode(), 'ABCD-EFGH-IJKL-MNOP');
    expect(hive.getBaseUrl(), _activationConfig['BaseURL']);
    expect(hive.getAppConfig()?['Server'], 'srv');
  });

  test('11. stale in-flight request cannot repopulate the cache after logout',
      () async {
    final stale = Completer<Either<Failure, String>>();
    final pending = LookupCache.instance.resolve<String>(
      'branches',
      () => stale.future,
    );

    adapter.handler = (_) async => _body('', 401);
    await consumer.get('/api/protected');
    await expectExpired();

    // The previous user's request finishes only now.
    stale.complete(const Right('user-A-branches'));
    expect(await pending, isA<Right<Failure, String>>());

    var fetched = false;
    final next = await LookupCache.instance.resolve<String>('branches', () async {
      fetched = true;
      return const Right('user-B-branches');
    });
    expect(fetched, isTrue, reason: 'stale result must not have been cached');
    expect((next as Right).value, 'user-B-branches');
  });

  test('12. a new login starts clean and a stale 401 cannot log it out',
      () async {
    LookupCache.instance.resolve<String>(
      'customers',
      () async => const Right('user-A-customers'),
    );
    adapter.handler = (_) async => _body('', 401);
    await consumer.get('/api/protected');
    await expectExpired();

    // New user logs in.
    await loginAs(_user(2, 'token-B'));
    expect(hive.getUserModel()?.userId, 2);
    expect(await hive.getBasketItems(), isEmpty);
    expect(session.isSessionExpired, isFalse);

    var fetched = false;
    await LookupCache.instance.resolve<String>('customers', () async {
      fetched = true;
      return const Right('user-B-customers');
    });
    expect(fetched, isTrue, reason: 'previous user cache must be gone');

    // A late 401 for user A's token must not log out user B.
    await session.handleUnauthorized(requestAuthHeader: 'Bearer token-A');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(hive.getJwtToken(), 'token-B');
    expect(navigations, 1);

    // But a real 401 for user B does expire B's session once more.
    navigated = Completer<void>();
    await consumer.get('/api/protected');
    await navigated.future.timeout(const Duration(seconds: 5));
    expect(navigations, 2);
    expect(hive.getJwtToken(), isNull);
  });
}
