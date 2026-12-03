import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/asset_detail.dart';
import '../../domain/entities/asset_utilization.dart';
import '../../domain/repositories/asset_repository.dart';
import '../datasources/asset_remote_datasource.dart';

class AssetRepositoryImpl implements AssetRepository {
  final AssetRemoteDataSource remote;
  AssetRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, List<AssetDetail>>> getAssetDetail(SearchFilterRequest request) =>
      apiCall(() => remote.getAssetDetail(request));

  @override
  Future<Either<Failure, List<AssetUtilization>>> getAssetUtilization(
    SearchFilterRequest request,
  ) =>
      apiCall(() => remote.getAssetUtilization(request));
}
