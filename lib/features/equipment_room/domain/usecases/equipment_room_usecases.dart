import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/equipment_room_reading.dart';
import '../repositories/equipment_room_repository.dart';

/// I01 — latest temperature, humidity and relay room door per room.
class GetEquipmentRoomLive
    implements UseCase<List<EquipmentRoomReading>, SearchFilterRequest> {
  final EquipmentRoomRepository repository;
  GetEquipmentRoomLive(this.repository);

  @override
  Future<Either<Failure, List<EquipmentRoomReading>>> call(
    SearchFilterRequest params,
  ) => repository.getLive(params);
}

/// I02 — past readings (one per room every 30 min), newest first.
class GetEquipmentRoomHistory
    implements UseCase<List<EquipmentRoomReading>, SearchFilterRequest> {
  final EquipmentRoomRepository repository;
  GetEquipmentRoomHistory(this.repository);

  @override
  Future<Either<Failure, List<EquipmentRoomReading>>> call(
    SearchFilterRequest params,
  ) => repository.getHistory(params);
}
