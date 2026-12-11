import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/equipment_room_reading.dart';
import '../../domain/repositories/equipment_room_repository.dart';
import '../datasources/equipment_room_remote_datasource.dart';

class EquipmentRoomRepositoryImpl implements EquipmentRoomRepository {
  final EquipmentRoomRemoteDataSource remote;
  EquipmentRoomRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, List<EquipmentRoomReading>>> getLive(
    SearchFilterRequest request,
  ) => apiCall(() => remote.getLive(request));

  @override
  Future<Either<Failure, List<EquipmentRoomReading>>> getHistory(
    SearchFilterRequest request,
  ) => apiCall(() => remote.getHistory(request));
}
