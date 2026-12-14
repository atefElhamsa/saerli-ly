import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/profile_settings_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/role_selection_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/citizen/domain/entities/product_entity.dart';
import '../../features/citizen/presentation/cubit/citizen_search_cubit.dart';
import '../../features/citizen/presentation/screens/citizen_home_screen.dart';
import '../../features/citizen/presentation/screens/product_details_screen.dart';
import '../../features/merchant/domain/entities/merchant_profile_entity.dart';
import '../../features/merchant/presentation/cubit/merchant_cubit.dart';
import '../../features/merchant/presentation/screens/merchant_blocked_screen.dart';
import '../../features/merchant/presentation/screens/merchant_dashboard_screen.dart';
import '../../features/merchant/presentation/screens/product_form_screen.dart';
import '../../features/merchant/presentation/screens/shop_setup_screen.dart';
import '../di/injection.dart';
import '../widgets/legal_screen.dart';
import '../../features/admin/presentation/cubit/admin_cubit.dart';
import '../../features/admin/presentation/screens/admin_shell_screen.dart';

class _GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  _GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

CustomTransitionPage<T> _fadePage<T>({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (_, animation, _, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}

GoRouter createMobileRouter(AuthCubit authCubit) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: _GoRouterRefreshStream(authCubit.stream),
    redirect: (context, state) {
      final authState = authCubit.state;
      final loc = state.matchedLocation;

      if (loc.startsWith('/legal/')) {
        return null;
      }

      if (authState.status == AuthStatus.initial ||
          authState.status == AuthStatus.loading) {
        return loc == '/splash' ? null : '/splash';
      }

      if (authState.status == AuthStatus.unauthenticated) {
        if (authState.showOnboarding) {
          return loc == '/onboarding' ? null : '/onboarding';
        }
        if (loc == '/login' || loc == '/register') return null;
        return '/login';
      }

      // Authenticated user
      final user = authState.user!;

      if (user.needsRoleSelection) {
        return loc == '/choose-role' ? null : '/choose-role';
      }

      if (user.role == UserRole.citizen) {
        if (loc.startsWith('/citizen') || loc == '/settings') return null;
        return '/citizen';
      }

      if (user.role == UserRole.merchant) {
        if (user.needsShopSetup) {
          return loc == '/merchant/setup' ? null : '/merchant/setup';
        }
        if (user.isMerchantBlocked) {
          if (loc == '/merchant/blocked' || loc == '/settings') return null;
          return '/merchant/blocked';
        }
        if (loc.startsWith('/merchant') &&
            loc != '/merchant/setup' &&
            loc != '/merchant/blocked') {
          return null;
        }
        if (loc == '/settings') return null;
        return '/merchant';
      }

      if (user.role == UserRole.admin) {
        if (loc == '/admin' || loc == '/settings') return null;
        return '/admin';
      }

      if (loc == '/settings') return null;
      return '/settings';
    },
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (_, s) => _fadePage(key: s.pageKey, child: const SplashScreen()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (_, s) =>
            _fadePage(key: s.pageKey, child: const OnboardingScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (_, s) => _fadePage(key: s.pageKey, child: const LoginScreen()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (_, s) =>
            _fadePage(key: s.pageKey, child: const RegisterScreen()),
      ),
      GoRoute(
        path: '/choose-role',
        pageBuilder: (_, s) =>
            _fadePage(key: s.pageKey, child: const RoleSelectionScreen()),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (_, s) =>
            _fadePage(key: s.pageKey, child: const ProfileSettingsScreen()),
      ),
      GoRoute(
        path: '/admin',
        pageBuilder: (_, s) => _fadePage(
          key: s.pageKey,
          child: BlocProvider(
            create: (_) => sl<AdminCubit>(),
            child: const AdminShellScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/legal/privacy',
        pageBuilder: (_, s) =>
            _fadePage(key: s.pageKey, child: LegalScreen.privacy()),
      ),
      GoRoute(
        path: '/legal/terms',
        pageBuilder: (_, s) =>
            _fadePage(key: s.pageKey, child: LegalScreen.terms()),
      ),
      // Citizen Routes
      GoRoute(
        path: '/citizen',
        pageBuilder: (_, s) => _fadePage(
          key: s.pageKey,
          child: BlocProvider(
            create: (_) => sl<CitizenSearchCubit>(),
            child: const CitizenHomeScreen(),
          ),
        ),
        routes: [
          GoRoute(
            path: 'product/:id',
            pageBuilder: (_, s) {
              final id = int.tryParse(s.pathParameters['id'] ?? '') ?? 0;
              final extra = s.extra is ProductEntity
                  ? s.extra as ProductEntity
                  : null;
              return _fadePage(
                key: s.pageKey,
                child: ProductDetailsScreen(
                  productId: id,
                  initialProduct: extra,
                ),
              );
            },
          ),
        ],
      ),
      // Merchant Routes
      ShellRoute(
        builder: (_, _, child) => BlocProvider(
          create: (_) => sl<MerchantCubit>(),
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/merchant',
            pageBuilder: (_, s) => _fadePage(
              key: s.pageKey,
              child: const MerchantDashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/merchant/setup',
            pageBuilder: (_, s) => _fadePage(
              key: s.pageKey,
              child: const ShopSetupScreen(isEditing: false),
            ),
          ),
          GoRoute(
            path: '/merchant/shop/edit',
            pageBuilder: (_, s) => _fadePage(
              key: s.pageKey,
              child: const ShopSetupScreen(isEditing: true),
            ),
          ),
          GoRoute(
            path: '/merchant/blocked',
            pageBuilder: (_, s) => _fadePage(
              key: s.pageKey,
              child: const MerchantBlockedScreen(),
            ),
          ),
          GoRoute(
            path: '/merchant/product/new',
            pageBuilder: (_, s) => _fadePage(
              key: s.pageKey,
              child: const ProductFormScreen(),
            ),
          ),
          GoRoute(
            path: '/merchant/product/edit/:id',
            pageBuilder: (_, s) {
              final existing = s.extra is MerchantProductEntity
                  ? s.extra as MerchantProductEntity
                  : null;
              return _fadePage(
                key: s.pageKey,
                child: ProductFormScreen(existingProduct: existing),
              );
            },
          ),
        ],
      ),
    ],
  );
}
