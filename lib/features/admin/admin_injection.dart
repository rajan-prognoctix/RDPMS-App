import '../../injection_container.dart';
import 'data/datasources/admin_remote_datasource.dart';
import 'data/repositories/admin_repository_impl.dart';
import 'domain/repositories/admin_repository.dart';
import 'domain/usecases/admin_usecases.dart';
import 'presentation/bloc/admin_bloc.dart';

/// Registers the Admin feature (L01, L03, L04, L05).
void initAdmin() {
  // Data source
  sl.registerLazySingleton<AdminRemoteDataSource>(() => AdminRemoteDataSourceImpl(sl()));

  // Repository
  sl.registerLazySingleton<AdminRepository>(() => AdminRepositoryImpl(remote: sl()));

  // Use cases
  sl.registerLazySingleton(() => GetUsers(sl()));
  sl.registerLazySingleton(() => CreateUser(sl()));
  sl.registerLazySingleton(() => UpdateUser(sl()));
  sl.registerLazySingleton(() => ResetDevice(sl()));
  sl.registerLazySingleton(() => ApproveDevice(sl()));
  sl.registerLazySingleton(() => GetConfigSettings(sl()));
  sl.registerLazySingleton(() => UpdateConfigSetting(sl()));
  sl.registerLazySingleton(() => GetAuditLog(sl()));

  // Bloc (factory: new instance for each page)
  sl.registerFactory(() => AdminBloc(
        getUsers: sl(),
        createUser: sl(),
        updateUser: sl(),
        resetDevice: sl(),
        approveDevice: sl(),
        getConfigSettings: sl(),
        updateConfigSetting: sl(),
        getAuditLog: sl(),
      ));
}
