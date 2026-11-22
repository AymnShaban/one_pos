// SEC-012 / SEC-013: the REAL ActivationBloc device check, with the REAL
// HiveServiceImpl (temp dir) and a fake AuthDataSource.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:one_pos/core/bloc/paginated_bloc/paginated_bloc.dart';
import 'package:one_pos/core/http/either.dart';
import 'package:one_pos/core/http/failure.dart';
import 'package:one_pos/core/local/hive_service_impl.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/feature/auth/bloc/activation_bloc/activation_bloc.dart';
import 'package:one_pos/feature/auth/bloc/activation_bloc/activation_event.dart';
import 'package:one_pos/feature/auth/data_source/auth_data_source.dart';
import 'package:one_pos/feature/auth/models/activation_model.dart';
import 'package:one_pos/feature/auth/models/user_model.dart';

class _Auth implements AuthDataSource {
  _Auth(this.deviceResult);
  final Either<Failure, void> deviceResult;

  @override
  Future<Either<Failure, void>> checkDeviceActivation({
    required String activationCode,
    required String deviceCode,
    required String deviceWifiMAC,
    required String deviceModel,
    required String deviceName,
  }) async {
    // A real network call completes asynchronously.
    await Future<void>.delayed(const Duration(milliseconds: 10));
    return deviceResult;
  }

  @override
  Future<Either<Failure, ActivationModel>> getDeviceConfig({
    required String key1,
    required String key2,
    required String key3,
    required String key4,
    required String deviceCode,
    required String deviceWifiMAC,
    required String deviceModel,
    required String deviceName,
  }) async =>
      Left(AuthFailure(message: 'unused'));

  @override
  Future<Either<Failure, void>> deactivateDevice({
    required String activationCode,
  }) async =>
      const Right(null);
}

class _Bloc extends ActivationBloc {
  _Bloc(AuthDataSource ds) : super(dataSource: ds);
  @override
  Future<void> initDevice(BuildContext context) async {}
}

void main() {
  late Directory tmp;
  final hive = HiveServiceImpl.instance;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('activation_check');
    await HiveServiceImpl.initAt(tmp.path);
  });
  tearDownAll(() async {
    await Hive.close();
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });

  setUp(() async {
    await hive.saveActivationCode('ABCD-EFGH-IJKL-MNOP');
    await hive.saveAppConfig({'BaseURL': 'https://tenant.example.invalid'});
    await hive.saveJwtToken('token-A');
    await hive.cacheUserModel(UserModel(
      userId: 1,
      userName: 'u',
      fullUserName: 'U',
      token: 'token-A',
    ));
    await hive.saveBasketItem(
        const ItemModel.empty().copyWith(productId: 1, barCode: 'B1'));
  });

  test('SEC-012 device_deactivated: failure is emitted after config is cleared',
      () async {
    final bloc = _Bloc(_Auth(Left(AuthFailure(message: 'device_deactivated'))));
    bloc.add(const CheckDeviceActivation());
    final state = await bloc.stream
        .firstWhere((s) => s.status == Status.failure)
        .timeout(const Duration(seconds: 5));
    expect(state.errorMessage, 'device_deactivated');

    // SEC-013: activation AND the user session are gone.
    expect(hive.getActivationCode(), isNull);
    expect(hive.getAppConfig(), isNull);
    expect(hive.getJwtToken(), isNull);
    expect(hive.getUserModel(), isNull);
    expect(await hive.getBasketItems(), isEmpty);
    await bloc.close();
  });

  test('other failures keep the device activated and the session', () async {
    final bloc = _Bloc(_Auth(Left(ServerFailure(message: 'timeout'))));
    bloc.add(const CheckDeviceActivation());
    final state = await bloc.stream
        .firstWhere((s) => s.status == Status.failure)
        .timeout(const Duration(seconds: 5));
    expect(state.errorMessage, 'timeout');
    expect(hive.getActivationCode(), isNotNull);
    expect(hive.getJwtToken(), 'token-A');
    await bloc.close();
  });

  test('success emits success', () async {
    final bloc = _Bloc(_Auth(const Right(null)));
    bloc.add(const CheckDeviceActivation());
    final state = await bloc.stream
        .firstWhere((s) => s.status == Status.success)
        .timeout(const Duration(seconds: 5));
    expect(state.metadata['isActive'], isTrue);
    await bloc.close();
  });
}
