import '../../../../core/config/app_config.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final DioClient _client;
  final TokenStorage _tokenStorage;

  AuthRepositoryImpl(this._client, this._tokenStorage);

  @override
  Future<Either<Failure, PublicConfigEntity>> getPublicConfig() async {
    try {
      final res = await _client.dio.get('/config/public');
      final data = res.data['data'] as Map<String, dynamic>;
      return Right(
        PublicConfigEntity(
          otpEnabled: data['otpEnabled'] as bool? ?? false,
          adminPhone:
              (data['adminPhone'] as String?) ?? AppConfig.defaultAdminPhone,
          adminWhatsapp: (data['adminWhatsapp'] as String?) ??
              AppConfig.defaultAdminWhatsapp,
        ),
      );
    } catch (_) {
      return const Right(
        PublicConfigEntity(
          otpEnabled: false,
          adminPhone: AppConfig.defaultAdminPhone,
          adminWhatsapp: AppConfig.defaultAdminWhatsapp,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> restoreSession() async {
    try {
      final access = await _tokenStorage.getAccessToken();
      final refresh = await _tokenStorage.getRefreshToken();
      if ((access == null || access.isEmpty) &&
          (refresh == null || refresh.isEmpty)) {
        return const Right(null);
      }

      final res = await _client.dio.get('/auth/me');
      final userJson = res.data['data']['user'] as Map<String, dynamic>;
      return Right(UserModel.fromJson(userJson));
    } catch (e) {
      final failure = DioClient.mapDioError(e);
      if (failure is UnauthorizedFailure) {
        await _tokenStorage.clearTokens();
        return const Right(null);
      }
      return Left(failure);
    }
  }

  @override
  Future<Either<Failure, UserEntity>> login({
    required String phone,
    required String password,
  }) async {
    try {
      final res = await _client.dio.post(
        '/auth/login',
        data: {'phone': phone, 'password': password},
      );
      final data = res.data['data'] as Map<String, dynamic>;
      await _tokenStorage.saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );
      return Right(UserModel.fromJson(data['user'] as Map<String, dynamic>));
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String phone,
    required String password,
    String? otpCode,
  }) async {
    try {
      final res = await _client.dio.post(
        '/auth/register',
        data: {
          'name': name,
          'phone': phone,
          'password': password,
          if (otpCode != null && otpCode.isNotEmpty) 'otpCode': otpCode,
        },
      );
      final data = res.data['data'] as Map<String, dynamic>;
      await _tokenStorage.saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );
      return Right(UserModel.fromJson(data['user'] as Map<String, dynamic>));
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, void>> sendOtp(String phone) async {
    try {
      await _client.dio.post('/auth/otp/send', data: {'phone': phone});
      return const Right(null);
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> selectRole(UserRole role) async {
    try {
      final roleStr = role == UserRole.merchant ? 'merchant' : 'citizen';
      final res = await _client.dio.patch(
        '/users/me/role',
        data: {'role': roleStr},
      );
      final data = res.data['data'] as Map<String, dynamic>;
      final newAccess = data['accessToken'] as String?;
      if (newAccess != null && newAccess.isNotEmpty) {
        await _tokenStorage.saveAccessToken(newAccess);
      }
      return Right(UserModel.fromJson(data['user'] as Map<String, dynamic>));
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> refreshProfile() async {
    try {
      final res = await _client.dio.get('/auth/me');
      final userJson = res.data['data']['user'] as Map<String, dynamic>;
      return Right(UserModel.fromJson(userJson));
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      final refresh = await _tokenStorage.getRefreshToken();
      await _client.dio.post(
        '/auth/logout',
        data: {'refreshToken': refresh ?? ''},
      );
    } catch (_) {
      // Clear local session regardless of network response
    } finally {
      await _tokenStorage.clearTokens();
    }
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    try {
      await _client.dio.delete('/auth/account');
      await _tokenStorage.clearTokens();
      return const Right(null);
    } catch (e) {
      return Left(DioClient.mapDioError(e));
    }
  }
}
