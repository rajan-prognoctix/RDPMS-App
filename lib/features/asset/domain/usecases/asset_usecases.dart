import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/asset_detail.dart';
import '../entities/asset_utilization.dart';
import '../repositories/asset_repository.dart';

/// J01 — count of assets by type and make, as on today.
class GetAssetDetail implements UseCase<List<AssetDetail>, SearchFilterRequest> {
  final AssetRepository repository;
  GetAssetDetail(this.repository);

  @override
  Future<Either<Failure, List<AssetDetail>>> call(SearchFilterRequest params) =>
      repository.getAssetDetail(params);
}

/// J02 — number of operations per asset in a period.
class GetAssetUtilization implements UseCase<List<AssetUtilization>, SearchFilterRequest> {
  final AssetRepository repository;
  GetAssetUtilization(this.repository);

  @override
  Future<Either<Failure, List<AssetUtilization>>> call(SearchFilterRequest params) =>
      repository.getAssetUtilization(params);
}
