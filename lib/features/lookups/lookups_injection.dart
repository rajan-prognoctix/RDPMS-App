import '../../injection_container.dart';
import 'data/datasources/lookups_remote_datasource.dart';
import 'data/repositories/lookups_repository_impl.dart';
import 'domain/repositories/lookups_repository.dart';
import 'domain/usecases/get_lookups.dart';
import 'presentation/bloc/lookups_bloc.dart';

/// Registers the search lists feature (B01–B09).
void initLookups() {
  // Data source
  sl.registerLazySingleton<LookupsRemoteDataSource>(
    () => LookupsRemoteDataSourceImpl(sl()),
  );

  // Repository
  sl.registerLazySingleton<LookupsRepository>(
    () => LookupsRepositoryImpl(remote: sl()),
  );

  // Use case
  sl.registerLazySingleton(() => GetLookups(sl()));

  // Bloc (one for the app, provided in App)
  sl.registerFactory(() => LookupsBloc(getLookups: sl()));
}
