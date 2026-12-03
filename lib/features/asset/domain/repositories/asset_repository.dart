import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../entities/asset_detail.dart';
import '../entities/asset_utilization.dart';

/// Contract implemented in the data layer.
abstract class AssetRepository {
  Future<Either<Failure, List<AssetDetail>>> getAssetDetail(SearchFilterRequest request);
  Future<Either<Failure, List<AssetUtilization>>> getAssetUtilization(SearchFilterRequest request);
}
