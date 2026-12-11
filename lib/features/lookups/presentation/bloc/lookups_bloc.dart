import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/lookups/lookups.dart';
import '../../../../core/mock/mock_models.dart';
import '../../domain/entities/lookup_lists.dart';
import '../../domain/usecases/get_lookups.dart';

part 'lookups_event.dart';
part 'lookups_state.dart';

/// Loads the search lists (B01–B09) a screen needs when it opens
/// (`LookupsGate`) and puts them in [Lookups], where the filters read them.
/// One bloc for the app, so a list loaded by one screen is reused by the
/// next one for [AppConstants.lookupsMaxAge].
class LookupsBloc extends Bloc<LookupsEvent, LookupsState> {
  final GetLookups getLookups;

  LookupsBloc({required this.getLookups}) : super(const LookupsState()) {
    on<LookupsRequested>(_onRequested);
    on<LookupsCleared>(_onCleared);
  }

  /// Bumped on sign-out, so a reply that arrives after it is dropped.
  int _generation = 0;

  /// Loads the requested lists that are missing, old or failed. On error
  /// the old lists stay.
  Future<void> _onRequested(
    LookupsRequested event,
    Emitter<LookupsState> emit,
  ) async {
    final now = DateTime.now();
    bool fresh(LookupKind kind) {
      final at = state.loadedAt[kind];
      return at != null && now.difference(at) < AppConstants.lookupsMaxAge;
    }

    final kinds = {
      for (final kind in event.kinds)
        if (!state.loading.contains(kind) && (event.force || !fresh(kind)))
          kind,
    };
    if (kinds.isEmpty) return;

    final generation = _generation;
    emit(
      state.copyWith(
        status: BlocStatus.loading,
        loading: {...state.loading, ...kinds},
        failed: state.failed.difference(kinds),
        error: () => null,
      ),
    );

    final result = await getLookups(kinds);
    if (generation != _generation) return;

    final loading = state.loading.difference(kinds);
    result.match(
      (failure) => emit(
        state.copyWith(
          status: BlocStatus.failure,
          loading: loading,
          failed: {...state.failed, ...kinds},
          error: () => failure.message,
        ),
      ),
      (loaded) {
        final lists = state.lists.merge(loaded, kinds);
        final loadedAt = {...state.loadedAt};
        _apply(lists, loadedAt.keys.toSet()..addAll(kinds));
        final at = DateTime.now();
        for (final kind in kinds) {
          loadedAt[kind] = at;
        }
        emit(
          state.copyWith(
            status: loading.isEmpty ? BlocStatus.success : BlocStatus.loading,
            loading: loading,
            loadedAt: loadedAt,
            lists: lists,
            error: () => null,
          ),
        );
      },
    );
  }

  void _onCleared(LookupsCleared event, Emitter<LookupsState> emit) {
    _generation++;
    Lookups.reset();
    emit(const LookupsState());
  }

  /// Converts the [loaded] API lists into the shapes the filters use.
  void _apply(LookupLists lists, Set<LookupKind> loaded) {
    final hasPlaces = loaded.containsAll(LookupKind.places);
    if (hasPlaces) _applyPlaces(lists);
    // Asset numbers need the stations' zone and division.
    if (hasPlaces && loaded.contains(LookupKind.assets)) _applyAssets(lists);
    if (loaded.contains(LookupKind.alertTypes) && lists.alertTypes.isNotEmpty) {
      Lookups.alertTypeNames = {
        for (final t in lists.alertTypes) t.code: t.name,
      };
    }
    if (loaded.contains(LookupKind.assetTypes)) {
      Lookups.assetTypeNames = {
        for (final t in lists.assetTypes) t.code: t.name,
      };
    }
    if (loaded.contains(LookupKind.causes)) {
      final causes = <String, List<String>>{};
      for (final c in lists.causes) {
        causes.putIfAbsent(c.assetTypeCode, () => []).add(c.code);
      }
      Lookups.causesByAssetType = causes;
      Lookups.causeDetails = {for (final c in lists.causes) c.code: c.detail};
    }
    if (loaded.contains(LookupKind.roomTypes)) {
      Lookups.roomTypeNames = {for (final r in lists.roomTypes) r.code: r.name};
    }
    if (loaded.contains(LookupKind.assetMakes)) {
      final makes = <String, List<String>>{};
      for (final m in lists.assetMakes) {
        makes.putIfAbsent(m.assetTypeCode, () => []).add(m.make);
      }
      Lookups.makesByAssetType = makes;
    }
  }

  void _applyPlaces(LookupLists lists) {
    Lookups.zones = [
      for (final z in lists.zones)
        Zone(z.code, z.name, [
          for (final d in lists.divisions.where((d) => d.zoneCode == z.code))
            Division(d.code, d.name, [
              for (final s in lists.stations.where(
                (s) =>
                    s.divisionCode == d.code &&
                    (s.zoneCode.isEmpty || s.zoneCode == z.code),
              ))
                Station(s.code, s.name),
            ]),
        ]),
    ];
  }

  void _applyAssets(LookupLists lists) {
    // Zone and division of each station, for the asset list.
    final divisionOf = {for (final s in lists.stations) s.code: s.divisionCode};
    final stationZone = {
      for (final s in lists.stations)
        if (s.zoneCode.isNotEmpty) s.code: s.zoneCode,
    };
    final zoneOf = {for (final d in lists.divisions) d.code: d.zoneCode};
    Lookups.assets = [
      for (final a in lists.assets)
        Asset(
          zc:
              stationZone[a.stationCode] ??
              zoneOf[divisionOf[a.stationCode]] ??
              '',
          dc: divisionOf[a.stationCode] ?? '',
          sc: a.stationCode,
          assetTypeCode: a.assetTypeCode,
          assetNumberCode: a.assetNumber,
          smmsAssetCode: '',
          make: '',
          status: AssetStatus.healthy,
        ),
    ];
  }
}
