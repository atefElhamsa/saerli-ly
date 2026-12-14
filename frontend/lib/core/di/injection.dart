import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/admin/data/repositories/admin_repository_impl.dart';
import '../../features/admin/domain/repositories/admin_repository.dart';
import '../../features/admin/presentation/cubit/admin_cubit.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/citizen/data/repositories/citizen_repository_impl.dart';
import '../../features/citizen/domain/repositories/citizen_repository.dart';
import '../../features/citizen/presentation/cubit/citizen_search_cubit.dart';
import '../../features/merchant/data/repositories/merchant_repository_impl.dart';
import '../../features/merchant/domain/repositories/merchant_repository.dart';
import '../../features/merchant/presentation/cubit/merchant_cubit.dart';
import '../network/dio_client.dart';
import '../services/location_service.dart';
import '../storage/local_cache.dart';
import '../storage/token_storage.dart';

final GetIt sl = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() async {
  if (sl.isRegistered<SharedPreferences>()) return;

  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerLazySingleton<LocalCache>(() => LocalCache(sl()));
  sl.registerLazySingleton<TokenStorage>(() => TokenStorage(prefs: sl()));
  sl.registerLazySingleton<LocationService>(() => LocationService());
  sl.registerLazySingleton<DioClient>(() => DioClient(tokenStorage: sl()));

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<CitizenRepository>(
    () => CitizenRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<MerchantRepository>(
    () => MerchantRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<AdminRepository>(
    () => AdminRepositoryImpl(sl()),
  );

  // Cubits
  sl.registerLazySingleton<AuthCubit>(() => AuthCubit(sl(), sl()));
  sl.registerFactory<CitizenSearchCubit>(() => CitizenSearchCubit(sl(), sl()));
  sl.registerFactory<MerchantCubit>(() => MerchantCubit(sl(), sl()));
  sl.registerFactory<AdminCubit>(() => AdminCubit(sl()));
}
