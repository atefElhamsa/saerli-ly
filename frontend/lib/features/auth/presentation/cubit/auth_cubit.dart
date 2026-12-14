import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/storage/local_cache.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  final LocalCache _localCache;

  AuthCubit(this._authRepository, this._localCache) : super(const AuthState());

  Future<void> initialize() async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));

    final configResult = await _authRepository.getPublicConfig();
    final config = configResult.fold((_) => state.publicConfig, (c) => c);

    final showOnboarding = !_localCache.hasSeenOnboarding;
    final sessionResult = await _authRepository.restoreSession();

    // Small branded splash delay for smooth transition
    await Future.delayed(const Duration(milliseconds: 900));

    sessionResult.fold(
      (failure) {
        emit(
          state.copyWith(
            status: AuthStatus.unauthenticated,
            clearUser: true,
            publicConfig: config,
            showOnboarding: showOnboarding,
          ),
        );
      },
      (user) {
        if (user == null) {
          emit(
            state.copyWith(
              status: AuthStatus.unauthenticated,
              clearUser: true,
              publicConfig: config,
              showOnboarding: showOnboarding,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: AuthStatus.authenticated,
              user: user,
              publicConfig: config,
              showOnboarding: false,
            ),
          );
        }
      },
    );
  }

  Future<void> completeOnboarding() async {
    await _localCache.setOnboardingSeen();
    emit(state.copyWith(showOnboarding: false));
  }

  Future<bool> login({
    required String phone,
    required String password,
  }) async {
    emit(state.copyWith(isActionLoading: true, clearError: true));
    final result = await _authRepository.login(phone: phone, password: password);
    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            isActionLoading: false,
            errorMessage: failure.message,
          ),
        );
        return false;
      },
      (user) {
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            user: user,
            isActionLoading: false,
            clearError: true,
          ),
        );
        return true;
      },
    );
  }

  Future<bool> register({
    required String name,
    required String phone,
    required String password,
    String? otpCode,
  }) async {
    emit(state.copyWith(isActionLoading: true, clearError: true));
    final result = await _authRepository.register(
      name: name,
      phone: phone,
      password: password,
      otpCode: otpCode,
    );
    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            isActionLoading: false,
            errorMessage: failure.message,
          ),
        );
        return false;
      },
      (user) {
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            user: user,
            isActionLoading: false,
            clearError: true,
          ),
        );
        return true;
      },
    );
  }

  Future<bool> sendOtp(String phone) async {
    emit(state.copyWith(isActionLoading: true, clearError: true));
    final result = await _authRepository.sendOtp(phone);
    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            isActionLoading: false,
            errorMessage: failure.message,
          ),
        );
        return false;
      },
      (_) {
        emit(state.copyWith(isActionLoading: false));
        return true;
      },
    );
  }

  Future<bool> selectRole(UserRole role) async {
    emit(state.copyWith(isActionLoading: true, clearError: true));
    final result = await _authRepository.selectRole(role);
    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            isActionLoading: false,
            errorMessage: failure.message,
          ),
        );
        return false;
      },
      (user) {
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            user: user,
            isActionLoading: false,
            clearError: true,
          ),
        );
        return true;
      },
    );
  }

  Future<void> refreshUserProfile() async {
    final result = await _authRepository.refreshProfile();
    result.fold(
      (_) {},
      (user) => emit(state.copyWith(user: user)),
    );
  }

  void updateMerchantSummary(MerchantSummaryEntity merchant) {
    final current = state.user;
    if (current == null) return;
    emit(state.copyWith(user: current.copyWith(merchant: merchant)));
  }

  Future<void> logout() async {
    emit(state.copyWith(isActionLoading: true, clearError: true));
    await _authRepository.logout();
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        isActionLoading: false,
      ),
    );
  }

  Future<bool> deleteAccount() async {
    emit(state.copyWith(isActionLoading: true, clearError: true));
    final result = await _authRepository.deleteAccount();
    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            isActionLoading: false,
            errorMessage: failure.message,
          ),
        );
        return false;
      },
      (_) {
        emit(
          state.copyWith(
            status: AuthStatus.unauthenticated,
            clearUser: true,
            isActionLoading: false,
          ),
        );
        return true;
      },
    );
  }

  void handleSessionExpired() {
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        isActionLoading: false,
      ),
    );
  }

  void clearError() {
    emit(state.copyWith(clearError: true));
  }
}
