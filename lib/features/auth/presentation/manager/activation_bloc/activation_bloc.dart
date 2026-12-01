import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/paginated_bloc.dart';
import '../../../../../core/errors/either.dart';
import '../../../../../core/logging/safe_log.dart';
import '../../../data/datasources/activation_config_store.dart';
import '../../../data/datasources/auth_data_source.dart';
import '../../../data/models/activation_model.dart';
import '../../../data/models/device_info_model.dart';
import '../activation_code_parser.dart';
import 'activation_event.dart';

class ActivationBloc extends Bloc<ActivationEvent, BaseState<ActivationModel>> {
  final AuthDataSource _dataSource;
  final ActivationConfigStore _configStore;
  final DeviceInfoModel _deviceInfo = DeviceInfoModel();

  final key1Controller = TextEditingController();
  final key2Controller = TextEditingController();
  final key3Controller = TextEditingController();
  final key4Controller = TextEditingController();

  final focusNode1 = FocusNode();
  final focusNode2 = FocusNode();
  final focusNode3 = FocusNode();
  final focusNode4 = FocusNode();

  ActivationBloc({
    required AuthDataSource dataSource,
    ActivationConfigStore configStore = const ActivationConfigStore(),
  }) : _dataSource = dataSource,
       _configStore = configStore,
       super(const BaseState()) {
    on<CheckActivationCode>(_onCheck);
    on<CheckDeviceActivation>(_onCheckDevice);
  }

  List<TextEditingController> get keyControllers => [
    key1Controller,
    key2Controller,
    key3Controller,
    key4Controller,
  ];

  List<FocusNode> get keyFocusNodes => [
    focusNode1,
    focusNode2,
    focusNode3,
    focusNode4,
  ];

  String get currentCode => keyControllers.map((c) => c.text.trim()).join('-');

  bool get isCodeComplete => keyControllers.every(
    (c) => c.text.trim().length == kActivationCodeGroupLength,
  );

  static const String failedCodeKey = 'failedCode';

  Future<void>? _deviceInit;

  Future<void> initDevice(BuildContext context) =>
      _deviceInit ??= _deviceInfo.init(context).catchError((Object e) {
        SafeLog.info('Activation', 'device info unavailable: ${e.runtimeType}');
      });

  String? failedCodeOf(BaseState<ActivationModel> state) =>
      state.isFailure ? state.metadata[failedCodeKey] as String? : null;

  bool submitCurrentCode() {
    if (!isCodeComplete || state.isLoading) return false;
    add(
      CheckActivationCode(
        key1: key1Controller.text.trim(),
        key2: key2Controller.text.trim(),
        key3: key3Controller.text.trim(),
        key4: key4Controller.text.trim(),
      ),
    );
    return true;
  }

  Future<void> _onCheck(
    CheckActivationCode event,
    Emitter<BaseState<ActivationModel>> emit,
  ) async {
    if (state.isLoading) return;
    SafeLog.info(
      'Activation',
      'CheckActivationCode received; calling data source',
    );
    emit(state.copyWith(status: Status.loading));
    await _deviceInit;

    final result = await _dataSource.getDeviceConfig(
      key1: event.key1,
      key2: event.key2,
      key3: event.key3,
      key4: event.key4,
      deviceCode: _deviceInfo.deviceCode ?? '',
      deviceWifiMAC: _deviceInfo.wifiMacAddress ?? '',
      deviceModel: _deviceInfo.deviceModel ?? '',
      deviceName: _deviceInfo.deviceName ?? '',
    );

    if (result.isError) {
      final failure = result.throwError();
      SafeLog.info('Activation', 'activation failed: ${failure.message}');
      emit(
        state.copyWith(
          status: Status.failure,
          errorMessage: failure.message,
          metadata: {
            failedCodeKey:
                '${event.key1}-${event.key2}-${event.key3}-${event.key4}',
          },
        ),
      );
      return;
    }

    final config = result.getOrThrow();
    _configStore.logApiResponse(config);

    await _configStore.save(
      config: config,
      activationCode: '${event.key1}-${event.key2}-${event.key3}-${event.key4}',
    );

    emit(state.copyWith(status: Status.success, items: [config]));
  }

  Future<void> _onCheckDevice(
    CheckDeviceActivation event,
    Emitter<BaseState<ActivationModel>> emit,
  ) async {
    final activationCode = _configStore.activationCode;

    if (activationCode.isEmpty) {
      emit(
        state.copyWith(
          status: Status.failure,
          errorMessage: 'no_activation_code',
        ),
      );
      return;
    }

    _configStore.logDeviceCheck(activationCode);
    emit(state.copyWith(status: Status.loading));
    await _deviceInit;

    final result = await _dataSource.checkDeviceActivation(
      activationCode: activationCode,
      deviceCode: _deviceInfo.deviceCode ?? '',
      deviceWifiMAC: _deviceInfo.wifiMacAddress ?? '',
      deviceModel: _deviceInfo.deviceModel ?? '',
      deviceName: _deviceInfo.deviceName ?? '',
    );

    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      if (failure.message == 'device_deactivated') {
        await _configStore.clear();
      }
      emit(
        state.copyWith(status: Status.failure, errorMessage: failure.message),
      );
      return;
    }

    _configStore.logDeviceCheckSucceeded();
    emit(state.copyWith(status: Status.success, metadata: {'isActive': true}));
  }

  void moveToNextField(String value, FocusNode current, FocusNode? next) {
    if (value.length == kActivationCodeGroupLength) {
      next != null ? next.requestFocus() : current.unfocus();
    }
  }

  void fillSegments(List<String> groups) {
    final controllers = keyControllers;
    for (var i = 0; i < controllers.length; i++) {
      controllers[i].text = i < groups.length ? groups[i] : '';
    }
    final next = controllers.indexWhere(
      (c) => c.text.length < kActivationCodeGroupLength,
    );
    if (next != -1) keyFocusNodes[next].requestFocus();
  }

  void pasteFullCode(String value) {
    if (!value.contains('-')) return;

    final parts = value.split('-');
    final controllers = keyControllers;
    for (var i = 0; i < controllers.length && i < parts.length; i++) {
      controllers[i].text = parts[i];
    }

    if (parts.length >= 4) {
      focusNode4.unfocus();
    } else {
      keyFocusNodes[parts.length].requestFocus();
    }
  }

  @override
  Future<void> close() {
    for (final controller in keyControllers) {
      controller.dispose();
    }
    for (final node in keyFocusNodes) {
      node.dispose();
    }
    return super.close();
  }
}
