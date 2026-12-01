import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/core/constants/end_points.dart';
import '../../../../core/network/client/api_consumer.dart';
import '../../../../core/network/handlers/dio_failure_mapper.dart';
import '../../../../core/di/services_imports.dart';
import '../../../../core/permissions/permissions.dart';
import '../../../../core/session/session_manager.dart';
import '../models/user_model.dart';

abstract interface class LoginDataSource {
  Future<Either<Failure, UserModel>> login({
    required String userName,
    required String password,
    required bool rememberMe,
  });
}

class LoginDataSourceImpl implements LoginDataSource {
  final ApiConsumer _apiConsumer;

  LoginDataSourceImpl(this._apiConsumer);

  @override
  Future<Either<Failure, UserModel>> login({
    required String userName,
    required String password,
    required bool rememberMe,
  }) async {
    final result = await _apiConsumer.post(
      EndPoints.logIn,
      data: {
        'userName': userName,
        'password': password,
        'rememberMe': rememberMe,
      },
    );

    return result.fold((failure) => Left(failure), (response) async {
      try {
        if (response is! Map) {
          return Left(
            ServerFailure(message: DioFailureMapper.unexpectedMessage()),
          );
        }
        final map = Map<String, dynamic>.from(response);
        final token = map['token'] as String?;
        if (token == null || token.isEmpty) {
          return Left(ServerFailure(message: 'invalid_credentials'));
        }
        final user = UserModel.fromJson(map);
        await _persist(user, rememberMe: rememberMe);
        loggerInfo('Login success for ${user.userName} (uid=${user.userId})');
        return Right(user);
      } catch (e) {
        loggerError('login response rejected: ${e.runtimeType}');
        return Left(
          ParsingFailure(message: DioFailureMapper.unexpectedMessage()),
        );
      }
    });
  }

  Future<void> _persist(UserModel user, {required bool rememberMe}) async {
    final hive = getIt<HiveServiceImpl>();
    await hive.setSessionPersistence(rememberMe);
    await hive.saveJwtToken(user.token);
    await hive.cacheUserModel(user);
    await hive.saveLoggedInUser(user.toJson());
    await hive.saveUserId(user.userId);
    await hive.saveSellerName(user.userName);
    await hive.saveHaveDiscount(user.haveDiscount);
    if (getIt.isRegistered<PermissionService>()) {
      getIt<PermissionService>().refresh();
    }
    if (getIt.isRegistered<SessionManager>()) {
      getIt<SessionManager>().onAuthenticated();
    }
  }
}
