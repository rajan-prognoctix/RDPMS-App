import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../entities/equipment_room_reading.dart';

/// Contract implemented in the data layer.
abstract class EquipmentRoomRepository {
  Future<Either<Failure, List<EquipmentRoomReading>>> getLive(
    SearchFilterRequest request,
  );
  Future<Either<Failure, List<EquipmentRoomReading>>> getHistory(
    SearchFilterRequest request,
  );
}
