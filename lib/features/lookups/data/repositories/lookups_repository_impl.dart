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
  Future<Either<Failure, LookupLists>> getLookups(Set<LookupKind> kinds) =>
      apiCall(() async {
        // Calls only the requested lists, all at the same time; a list not
        // asked for is not called and stays empty.
        Future<List<T>> load<T>(
          LookupKind kind,
          Future<List<T>> Function() call,
        ) => kinds.contains(kind) ? call() : Future.value(<T>[]);

        final zones = load(LookupKind.zones, remote.getZones);
        final divisions = load(LookupKind.divisions, remote.getDivisions);
        final stations = load(LookupKind.stations, remote.getStations);
        final assetTypes = load(LookupKind.assetTypes, remote.getAssetTypes);
        final assets = load(LookupKind.assets, remote.getAssets);
        final alertTypes = load(LookupKind.alertTypes, remote.getAlertTypes);
        final causes = load(LookupKind.causes, remote.getCauses);
        final roomTypes = load(LookupKind.roomTypes, remote.getRoomTypes);
        final assetMakes = load(LookupKind.assetMakes, remote.getAssetMakes);

        // Wait for all of them; the first error goes to apiCall.
        await Future.wait([
          zones,
          divisions,
          stations,
          assetTypes,
          assets,
          alertTypes,
          causes,
          roomTypes,
          assetMakes,
        ]);

        return LookupLists(
          zones: await zones,
          divisions: await divisions,
          stations: await stations,
          assetTypes: await assetTypes,
          assets: await assets,
          alertTypes: await alertTypes,
          causes: await causes,
          roomTypes: await roomTypes,
          assetMakes: await assetMakes,
        );
      });
}
