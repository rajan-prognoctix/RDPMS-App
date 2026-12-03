import '../../injection_container.dart';
import 'data/datasources/asset_remote_datasource.dart';
import 'data/repositories/asset_repository_impl.dart';
import 'domain/repositories/asset_repository.dart';
import 'domain/usecases/asset_usecases.dart';
import 'presentation/bloc/asset_detail_bloc.dart';
import 'presentation/bloc/asset_utilization_bloc.dart';

/// Registers the Asset feature (J01, J02).
void initAsset() {
  // Data source
  sl.registerLazySingleton<AssetRemoteDataSource>(() => AssetRemoteDataSourceImpl(sl()));

  // Repository
  sl.registerLazySingleton<AssetRepository>(() => AssetRepositoryImpl(remote: sl()));

  // Use cases
  sl.registerLazySingleton(() => GetAssetDetail(sl()));
  sl.registerLazySingleton(() => GetAssetUtilization(sl()));

  // Blocs (factory: new instance for each page)
  sl.registerFactory(() => AssetDetailBloc(getAssetDetail: sl()));
  sl.registerFactory(() => AssetUtilizationBloc(getAssetUtilization: sl()));
}
