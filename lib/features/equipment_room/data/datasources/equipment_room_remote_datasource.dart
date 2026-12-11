import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/mock_api.dart';
import '../../../../core/network/search_filter_request.dart';
import '../models/equipment_room_reading_model.dart';

abstract class EquipmentRoomRemoteDataSource {
  Future<List<EquipmentRoomReadingModel>> getLive(SearchFilterRequest request);
  Future<List<EquipmentRoomReadingModel>> getHistory(
    SearchFilterRequest request,
  );
}

class EquipmentRoomRemoteDataSourceImpl
    implements EquipmentRoomRemoteDataSource {
  final ApiClient client;
  EquipmentRoomRemoteDataSourceImpl(this.client);

  @override
  Future<List<EquipmentRoomReadingModel>> getLive(
    SearchFilterRequest request,
  ) => callApi(
    api: () async {
      final data = await client.post(
        ApiEndpoints.equipmentRoomLive,
        data: request.toJson(),
      );
      return EquipmentRoomReadingModel.listFromJson(data);
    },
    mock: () => EquipmentRoomReadingModel.mockLive(request),
  );

  @override
  Future<List<EquipmentRoomReadingModel>> getHistory(
    SearchFilterRequest request,
  ) => callApi(
    api: () async {
      final data = await client.post(
        ApiEndpoints.equipmentRoomHistory,
        data: request.toJson(),
      );
      return EquipmentRoomReadingModel.listFromJson(data);
    },
    mock: () => EquipmentRoomReadingModel.mockHistory(request),
  );
}
