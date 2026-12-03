import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_call.dart';
import '../../domain/entities/lookup_lists.dart';
import '../../domain/repositories/lookups_repository.dart';
import '../datasources/lookups_remote_datasource.dart';

class LookupsRepositoryImpl implements LookupsRepository {
  final LookupsRemoteDataSource remote;
  LookupsRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, LookupLists>> getLookups() => apiCall(() async {
        return LookupLists(
          zones: await remote.getZones(),
          divisions: await remote.getDivisions(),
          stations: await remote.getStations(),
          assetTypes: await remote.getAssetTypes(),
          assets: await remote.getAssets(),
          alertTypes: await remote.getAlertTypes(),
          causes: await remote.getCauses(),
          roomTypes: await remote.getRoomTypes(),
          assetMakes: await remote.getAssetMakes(),
        );
      });
}
