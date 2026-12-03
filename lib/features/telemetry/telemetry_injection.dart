import '../../injection_container.dart';
import 'data/datasources/telemetry_remote_datasource.dart';
import 'data/repositories/telemetry_repository_impl.dart';
import 'domain/repositories/telemetry_repository.dart';
import 'domain/usecases/telemetry_usecases.dart';
import 'presentation/bloc/telemetry_history_bloc.dart';
import 'presentation/bloc/telemetry_live_bloc.dart';

/// Registers the Telemetry feature (G01, G02, G03).
void initTelemetry() {
  // Data source
  sl.registerLazySingleton<TelemetryRemoteDataSource>(() => TelemetryRemoteDataSourceImpl(sl()));

  // Repository
  sl.registerLazySingleton<TelemetryRepository>(() => TelemetryRepositoryImpl(remote: sl()));

  // Use cases
  sl.registerLazySingleton(() => GetTelemetryLive(sl()));
  sl.registerLazySingleton(() => GetTelemetryHistory(sl()));
  sl.registerLazySingleton(() => GetParameters(sl()));

  // Blocs (factory: new instance for each page)
  sl.registerFactory(() => TelemetryLiveBloc(getTelemetryLive: sl(), getTelemetryHistory: sl()));
  sl.registerFactory(() => TelemetryHistoryBloc(getParameters: sl(), getTelemetryHistory: sl()));
}
