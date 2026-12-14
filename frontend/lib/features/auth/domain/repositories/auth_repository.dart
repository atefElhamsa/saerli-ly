import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, PublicConfigEntity>> getPublicConfig();
  Future<Either<Failure, UserEntity?>> restoreSession();
  Future<Either<Failure, UserEntity>> login({
    required String phone,
    required String password,
  });
  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String phone,
    required String password,
    String? otpCode,
  });
  Future<Either<Failure, void>> sendOtp(String phone);
  Future<Either<Failure, UserEntity>> selectRole(UserRole role);
  Future<Either<Failure, UserEntity>> refreshProfile();
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, void>> deleteAccount();
}
