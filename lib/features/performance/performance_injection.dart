import '../../injection_container.dart';
import 'data/datasources/performance_remote_datasource.dart';
import 'data/repositories/performance_repository_impl.dart';
import 'domain/repositories/performance_repository.dart';
import 'domain/usecases/performance_usecases.dart';
import 'presentation/bloc/actual_failure_bloc.dart';
import 'presentation/bloc/performance_bloc.dart';

/// Registers the Performance feature (K01, K02, K03).
void initPerformance() {
  // Data source
  sl.registerLazySingleton<PerformanceRemoteDataSource>(() => PerformanceRemoteDataSourceImpl(sl()));

  // Repository
  sl.registerLazySingleton<PerformanceRepository>(() => PerformanceRepositoryImpl(remote: sl()));

  // Use cases
  sl.registerLazySingleton(() => GetPerformance(sl()));
  sl.registerLazySingleton(() => GetActualFailures(sl()));
  sl.registerLazySingleton(() => SaveActualFailures(sl()));

  // Blocs (factory: new instance for each page / sheet)
  sl.registerFactory(() => PerformanceBloc(getPerformance: sl()));
  sl.registerFactory(() => ActualFailureBloc(getActualFailures: sl(), saveActualFailures: sl()));
}
