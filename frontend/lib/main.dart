import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'core/di/injection.dart';
import 'core/localization/app_strings.dart';
import 'core/network/dio_client.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  final authCubit = sl<AuthCubit>();
  sl<DioClient>().onSessionExpired = authCubit.handleSessionExpired;
  authCubit.initialize();

  final router = createMobileRouter(authCubit);

  runApp(SaerliMobileApp(authCubit: authCubit, router: router));
}

class SaerliMobileApp extends StatelessWidget {
  final AuthCubit authCubit;
  final GoRouter router;

  const SaerliMobileApp({
    super.key,
    required this.authCubit,
    required this.router,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: authCubit,
      child: MaterialApp.router(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.light,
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
        routerConfig: router,
      ),
    );
  }
}
