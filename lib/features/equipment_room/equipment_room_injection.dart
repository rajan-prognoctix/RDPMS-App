import '../../injection_container.dart';
import 'data/datasources/equipment_room_remote_datasource.dart';
import 'data/repositories/equipment_room_repository_impl.dart';
import 'domain/repositories/equipment_room_repository.dart';
import 'domain/usecases/equipment_room_usecases.dart';
import 'presentation/bloc/equipment_room_history_bloc.dart';
import 'presentation/bloc/equipment_room_live_bloc.dart';

/// Registers the Equipment room feature (I01, I02).
void initEquipmentRoom() {
  // Data source
  sl.registerLazySingleton<EquipmentRoomRemoteDataSource>(
    () => EquipmentRoomRemoteDataSourceImpl(sl()),
  );

  // Repository
  sl.registerLazySingleton<EquipmentRoomRepository>(
    () => EquipmentRoomRepositoryImpl(remote: sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetEquipmentRoomLive(sl()));
  sl.registerLazySingleton(() => GetEquipmentRoomHistory(sl()));

  // Blocs (factory: new instance for each page)
  sl.registerFactory(() => EquipmentRoomLiveBloc(getEquipmentRoomLive: sl()));
  sl.registerFactory(
    () => EquipmentRoomHistoryBloc(getEquipmentRoomHistory: sl()),
  );
}
