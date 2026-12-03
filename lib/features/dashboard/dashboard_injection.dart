import '../../injection_container.dart';
import 'data/datasources/dashboard_remote_datasource.dart';
import 'data/repositories/dashboard_repository_impl.dart';
import 'domain/repositories/dashboard_repository.dart';
import 'domain/usecases/dashboard_usecases.dart';
import 'presentation/bloc/dashboard_bloc.dart';

/// Registers the Dashboard feature (C01, C02).
void initDashboard() {
  // Data source
  sl.registerLazySingleton<DashboardRemoteDataSource>(() => DashboardRemoteDataSourceImpl(sl()));

  // Repository
  sl.registerLazySingleton<DashboardRepository>(() => DashboardRepositoryImpl(remote: sl()));

  // Use cases
  sl.registerLazySingleton(() => GetDashboardSummary(sl()));
  sl.registerLazySingleton(() => GetServerUtilisation(sl()));

  // Bloc (factory: new instance for each page)
  sl.registerFactory(() => DashboardBloc(
        getDashboardSummary: sl(),
        getServerUtilisation: sl(),
      ));
}
