import 'package:flutter/widgets.dart';

import '../../../../core/bloc/paginated_bloc/paginated_bloc.dart';
import '../../../../core/di/services_imports.dart';
import '../../../../core/logging/safe_log.dart';
import '../../../../core/storage/hive/hive_service_impl.dart';
import '../../../auth/presentation/manager/activation_bloc/activation_bloc.dart';
import '../../../auth/presentation/manager/activation_bloc/activation_event.dart';

// enum SplashDestination { login, activation, home }
//
// class SplashDestinationResolver {
//   const SplashDestinationResolver();
//
//   static const Duration _deviceCheckTimeout = Duration(seconds: 45);
//
//   Future<SplashDestination> resolve(BuildContext context) async {
//     final hive = getIt<HiveServiceImpl>();
//     final config = hive.getActivationCode();
//     final appCfg = hive.getAppConfig();
//     final cachedUser = getIt<IUserCache>().getUserModel();
//
//     SafeLog.info(
//       'Splash',
//       'hasActivationCode=${config != null} hasAppConfig=${appCfg != null} '
//           'hasUser=${cachedUser != null} '
//           'persistent=${hive.isSessionPersistent} '
//           'openFailures=${HiveServiceImpl.openFailures.length}',
//     );
//
//     if (config == null && appCfg == null) return SplashDestination.login;
//     if (cachedUser == null) return SplashDestination.login;
//
//     final deviceCheckError = await _checkDevice(context);
//     return deviceCheckError == 'device_deactivated'
//         ? SplashDestination.activation
//         : SplashDestination.home;
//   }
//
//   Future<String?> _checkDevice(BuildContext context) async {
//     final activationBloc = getIt<ActivationBloc>();
//     try {
//       await activationBloc.initDevice(context);
//       activationBloc.add(const CheckDeviceActivation());
//       final result = await activationBloc.stream
//           .firstWhere(
//             (s) => s.status == Status.success || s.status == Status.failure,
//           )
//           .timeout(_deviceCheckTimeout);
//       return result.errorMessage;
//     } catch (e) {
//       SafeLog.info('Splash', 'device check did not complete: ${e.runtimeType}');
//       return null;
//     } finally {
//       await activationBloc.close();
//     }
//   }
// }


//----

import 'package:flutter/widgets.dart';

import '../../../../core/bloc/paginated_bloc/paginated_bloc.dart';
import '../../../../core/di/services_imports.dart';
import '../../../../core/logging/safe_log.dart';
import '../../../../core/storage/hive/hive_service_impl.dart';
import '../../../auth/presentation/manager/activation_bloc/activation_bloc.dart';
import '../../../auth/presentation/manager/activation_bloc/activation_event.dart';

enum SplashDestination { login, activation, home }

class SplashDestinationResolver {
  const SplashDestinationResolver();

  static const Duration _deviceCheckTimeout =
  Duration(seconds: 45);

  Future<SplashDestination> resolve(BuildContext context) async {
    final hive = getIt<HiveServiceImpl>();
    final config = hive.getActivationCode();
    final appCfg = hive.getAppConfig();
    final cachedUser = getIt<IUserCache>().getUserModel();

    SafeLog.info(
      'Splash',
      'hasActivationCode=${config != null} '
          'hasAppConfig=${appCfg != null} '
          'hasUser=${cachedUser != null} '
          'persistent=${hive.isSessionPersistent} '
          'openFailures=${HiveServiceImpl.openFailures.length}',
    );

    // No activation data: open activation screen.
    if (config == null || appCfg == null) {
      return SplashDestination.activation;
    }

    // Verify device activation before allowing access.
    final deviceCheckError = await _checkDevice(context);

    // Device is explicitly deactivated or not paid.
    if (deviceCheckError == 'device_deactivated') {
      return SplashDestination.activation;
    }

    // Any unverified result must not grant application access.
    if (deviceCheckError != null) {
      return SplashDestination.activation;
    }

    // Device is verified: decide based on login session.
    if (cachedUser == null) {
      return SplashDestination.login;
    }

    return SplashDestination.home;
  }

  Future<String?> _checkDevice(BuildContext context) async {
    final activationBloc = getIt<ActivationBloc>();

    try {
      await activationBloc.initDevice(context);
      activationBloc.add(const CheckDeviceActivation());

      final result = await activationBloc.stream
          .firstWhere(
            (s) =>
        s.status == Status.success ||
            s.status == Status.failure,
      )
          .timeout(_deviceCheckTimeout);

      if (result.status != Status.success) {
        return result.errorMessage ?? 'device_verification_failed';
      }

      return result.errorMessage == 'device_deactivated'
          ? 'device_deactivated'
          : null;
    } catch (e) {
      SafeLog.info(
        'Splash',
        'device check did not complete: ${e.runtimeType}',
      );
      return 'device_verification_failed';
    } finally {
      await activationBloc.close();
    }
  }
}
