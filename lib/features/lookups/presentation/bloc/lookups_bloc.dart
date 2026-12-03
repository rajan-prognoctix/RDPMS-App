import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/lookups/lookups.dart';
import '../../../../core/mock/mock_models.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/lookup_lists.dart';
import '../../domain/usecases/get_lookups.dart';

part 'lookups_event.dart';
part 'lookups_state.dart';

/// Loads the search lists (B01–B09) after sign-in and puts them in [Lookups],
/// where every filter reads them. The state keeps the time of the last
/// successful load and the lists themselves.
class LookupsBloc extends Bloc<LookupsEvent, LookupsState> {
  final GetLookups getLookups;

  LookupsBloc({required this.getLookups}) : super(const LookupsState()) {
    on<LookupsRequested>(_onRequested);
    on<LookupsCleared>(_onCleared);
  }

  /// Loads the lists unless they were loaded less than
  /// [AppConstants.lookupsMaxAge] ago. On error the old lists stay.
  Future<void> _onRequested(
    LookupsRequested event,
    Emitter<LookupsState> emit,
  ) async {
    final loadedAt = state.loadedAt;
    if (!event.force &&
        loadedAt != null &&
        DateTime.now().difference(loadedAt) < AppConstants.lookupsMaxAge) {
      return;
    }
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));

    final result = await getLookups(const NoParams());
    result.match(
      (failure) => emit(state.copyWith(
        status: BlocStatus.failure,
        error: () => failure.message,
      )),
      (lists) {
        _apply(lists);
        emit(state.copyWith(
          status: BlocStatus.success,
          loadedAt: () => DateTime.now(),
          lists: lists,
          error: () => null,
        ));
      },
    );
  }

  void _onCleared(LookupsCleared event, Emitter<LookupsState> emit) {
    Lookups.reset();
    emit(const LookupsState());
  }

  /// Converts the API lists into the shapes the filters use.
  void _apply(LookupLists lists) {
    Lookups.zones = [
      for (final z in lists.zones)
        Zone(z.code, z.name, [
          for (final d in lists.divisions.where((d) => d.zoneCode == z.code))
            Division(d.code, d.name, [
              for (final s in lists.stations.where((s) => s.divisionCode == d.code))
                Station(s.code, s.name),
            ]),
        ]),
    ];

    // Zone and division of each station, for the asset list.
    final divisionOf = {for (final s in lists.stations) s.code: s.divisionCode};
    final zoneOf = {for (final d in lists.divisions) d.code: d.zoneCode};
    Lookups.assets = [
      for (final a in lists.assets)
        Asset(
          zc: zoneOf[divisionOf[a.stationCode]] ?? '',
          dc: divisionOf[a.stationCode] ?? '',
          sc: a.stationCode,
          assetTypeCode: a.assetTypeCode,
          assetNumberCode: a.assetNumber,
          smmsAssetCode: '',
          make: '',
          status: AssetStatus.healthy,
        ),
    ];

    if (lists.alertTypes.isNotEmpty) {
      Lookups.alertTypeNames = {for (final t in lists.alertTypes) t.code: t.name};
    }
    Lookups.assetTypeNames = {for (final t in lists.assetTypes) t.code: t.name};

    final causes = <String, List<String>>{};
    for (final c in lists.causes) {
      causes.putIfAbsent(c.assetTypeCode, () => []).add(c.code);
    }
    Lookups.causesByAssetType = causes;
    Lookups.causeDetails = {for (final c in lists.causes) c.code: c.detail};

    Lookups.roomTypeNames = {for (final r in lists.roomTypes) r.code: r.name};

    final makes = <String, List<String>>{};
    for (final m in lists.assetMakes) {
      makes.putIfAbsent(m.assetTypeCode, () => []).add(m.make);
    }
    Lookups.makesByAssetType = makes;
  }
}
