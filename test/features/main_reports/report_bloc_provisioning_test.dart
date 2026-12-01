import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/cache/lookup_cache.dart';
import 'package:one_pos/core/network/client/api_consumer.dart';
import 'package:one_pos/features/main_reports/shared/branches/branches_import.dart';

class _CountingServer implements HttpClientAdapter {
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    await Future<void>.delayed(Duration.zero);
    return ResponseBody.fromString(
      '[{"braID": 1, "braName": "الرئيسي", "braEName": "Main"}]',
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test(
    'ARCH-003: BranchesBloc is only constructed by dependency injection',
    () {
      final direct = <String>[];
      for (final f in Directory('lib').listSync(recursive: true)) {
        if (f is! File || !f.path.endsWith('.dart')) continue;
        final p = f.path.replaceAll(r'\', '/');
        if (p.contains('lib/core/di/') || p.endsWith('branches_bloc.dart')) {
          continue;
        }
        if (RegExp(r'\bBranchesBloc\(').hasMatch(f.readAsStringSync())) {
          direct.add(p);
        }
      }
      expect(direct, isEmpty);
    },
  );

  test(
    'ARCH-003: two report screens loading branches share one request',
    () async {
      final server = _CountingServer();
      final source = ReportsLookupDataSource(
        genericDataSource: GenericDataSource(
          BaseApiConsumer(
            dio: Dio(BaseOptions(baseUrl: 'https://api.example.invalid'))
              ..httpClientAdapter = server,
            retryDelay: Duration.zero,
          ),
        ),
        cache: LookupCache(),
      );
      final first = BranchesBloc(dataSource: source);
      final second = BranchesBloc(dataSource: source);
      final done = Future.wait([
        first.stream.firstWhere((s) => s.status == Status.success),
        second.stream.firstWhere((s) => s.status == Status.success),
      ]);
      first.add(const LoadBranches());
      second.add(const LoadBranches());
      await done.timeout(const Duration(seconds: 5));
      expect(server.calls, 1);

      second.add(const LoadBranches(forceRefresh: true));
      await second.stream
          .firstWhere((s) => s.status == Status.success)
          .timeout(const Duration(seconds: 5));
      expect(server.calls, 2);
      await first.close();
      await second.close();
    },
  );

  test('ARCH-003: providers only create BranchesBloc; screens load it', () {
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final src = f.readAsStringSync().replaceAll(RegExp(r'\s+'), '');
      if (src.contains('getIt<BranchesBloc>()..add(')) offenders.add(f.path);
    }
    expect(offenders, isEmpty);
  });
}
