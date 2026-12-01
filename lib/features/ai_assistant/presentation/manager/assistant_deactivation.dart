import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/bloc/paginated_bloc/paginated_bloc.dart'
    show BaseState;
import '../../../settings/settings_imports.dart'
    show
        SettingsBloc,
        ResetActivationRequested,
        UserSettingsModel,
        settingsActivationRoute;
import '../../data/engine/assistant_actions.dart';

class AssistantDeactivation {
  const AssistantDeactivation._();

  static const Duration limit = Duration(seconds: 45);

  static bool isFinished(BaseState<UserSettingsModel> s) =>
      s.metadata['action'] == 'reset_activation' ||
      s.metadata['action'] == SettingsBloc.resetFailedAction;

  static Future<ActionOutcome> run(NavigatorState navigator) async {
    final getIt = GetIt.instance;
    if (!getIt.isRegistered<SettingsBloc>()) return ActionOutcome.unavailable;
    final bloc = getIt<SettingsBloc>();
    try {
      final done = bloc.stream.firstWhere(isFinished).timeout(limit);
      bloc.add(const ResetActivationRequested());
      final state = await done;
      if (state.metadata['action'] != 'reset_activation') {
        return ActionOutcome.failed;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (navigator.mounted) {
          navigator.pushAndRemoveUntil(settingsActivationRoute(), (_) => false);
        }
      });
      return ActionOutcome.done;
    } on TimeoutException {
      return ActionOutcome.failed;
    } finally {
      unawaited(bloc.close());
    }
  }
}
