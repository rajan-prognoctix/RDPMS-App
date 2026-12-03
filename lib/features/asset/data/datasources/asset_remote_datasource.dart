import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/mock_api.dart';
import '../../../../core/network/search_filter_request.dart';
import '../models/asset_detail_model.dart';
import '../models/asset_utilization_model.dart';

abstract class AssetRemoteDataSource {
  Future<List<AssetDetailModel>> getAssetDetail(SearchFilterRequest request);
  Future<List<AssetUtilizationModel>> getAssetUtilization(SearchFilterRequest request);
}

class AssetRemoteDataSourceImpl implements AssetRemoteDataSource {
  final ApiClient client;
  AssetRemoteDataSourceImpl(this.client);

  @override
  Future<List<AssetDetailModel>> getAssetDetail(SearchFilterRequest request) => callApi(
        api: () async {
          final data = await client.post(ApiEndpoints.assetDetail, data: request.toJson());
          return AssetDetailModel.listFromJson(data);
        },
        mock: AssetDetailModel.mock,
      );

  @override
  Future<List<AssetUtilizationModel>> getAssetUtilization(SearchFilterRequest request) => callApi(
        api: () async {
          final data = await client.post(ApiEndpoints.assetUtilization, data: request.toJson());
          return AssetUtilizationModel.listFromJson(data);
        },
        mock: AssetUtilizationModel.mock,
      );
}
