import '../../injection_container.dart';
import 'data/datasources/health_remote_datasource.dart';
import 'data/repositories/health_repository_impl.dart';
import 'domain/repositories/health_repository.dart';
import 'domain/usecases/health_usecases.dart';
import 'presentation/bloc/health_live_bloc.dart';
import 'presentation/bloc/health_summary_bloc.dart';

/// Registers the RDPMS Health feature (H01, H02, H03).
void initHealth() {
  // Data source
  sl.registerLazySingleton<HealthRemoteDataSource>(() => HealthRemoteDataSourceImpl(sl()));

  // Repository
  sl.registerLazySingleton<HealthRepository>(() => HealthRepositoryImpl(remote: sl()));

  // Use cases
  sl.registerLazySingleton(() => GetHealthLive(sl()));
  sl.registerLazySingleton(() => GetHealthPictorial(sl()));
  sl.registerLazySingleton(() => GetHealthSummary(sl()));

  // Blocs (factory: new instance for each page)
  sl.registerFactory(() => HealthLiveBloc(getHealthLive: sl(), getHealthPictorial: sl()));
  sl.registerFactory(() => HealthSummaryBloc(getHealthSummary: sl()));
}
