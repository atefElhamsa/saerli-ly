import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

enum AuthStatus {
  initial,
  loading,
  unauthenticated,
  authenticated,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final UserEntity? user;
  final PublicConfigEntity publicConfig;
  final bool isActionLoading;
  final String? errorMessage;
  final bool showOnboarding;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.publicConfig = const PublicConfigEntity(
      otpEnabled: false,
      adminPhone: '+218910000000',
      adminWhatsapp: '+218910000000',
    ),
    this.isActionLoading = false,
    this.errorMessage,
    this.showOnboarding = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserEntity? user,
    bool clearUser = false,
    PublicConfigEntity? publicConfig,
    bool? isActionLoading,
    String? errorMessage,
    bool clearError = false,
    bool? showOnboarding,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      publicConfig: publicConfig ?? this.publicConfig,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      showOnboarding: showOnboarding ?? this.showOnboarding,
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        publicConfig,
        isActionLoading,
        errorMessage,
        showOnboarding,
      ];
}
