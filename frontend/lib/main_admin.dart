import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/di/injection.dart';
import 'core/localization/app_strings.dart';
import 'core/network/dio_client.dart';
import 'core/theme/app_theme.dart';
import 'features/admin/presentation/cubit/admin_cubit.dart';
import 'features/admin/presentation/screens/admin_login_screen.dart';
import 'features/admin/presentation/screens/admin_shell_screen.dart';
import 'features/auth/domain/entities/user_entity.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/cubit/auth_state.dart';
import 'features/auth/presentation/screens/splash_screen.dart';

/// نقطة دخول لوحة تحكم الإدارة (Flutter Web)
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  final authCubit = sl<AuthCubit>();
  sl<DioClient>().onSessionExpired = authCubit.handleSessionExpired;
  authCubit.initialize();

  runApp(SaerliAdminWebApp(authCubit: authCubit));
}

class SaerliAdminWebApp extends StatelessWidget {
  final AuthCubit authCubit;

  const SaerliAdminWebApp({super.key, required this.authCubit});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: authCubit),
        BlocProvider(create: (_) => sl<AdminCubit>()),
      ],
      child: MaterialApp(
        title: AppStrings.adminPanelTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('ar', 'LY'),
        supportedLocales: const [Locale('ar', 'LY'), Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            if (state.status == AuthStatus.initial ||
                state.status == AuthStatus.loading) {
              return const SplashScreen();
            }
            if (state.status == AuthStatus.authenticated &&
                state.user?.role == UserRole.admin) {
              return const AdminShellScreen();
            }
            return const AdminLoginScreen();
          },
        ),
      ),
    );
  }
}
