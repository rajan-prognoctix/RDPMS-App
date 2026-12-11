import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_data_table.dart';
import '../../../../core/widgets/app_dropdown.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/filter_bar.dart';
import '../../../../core/widgets/stale_data_note.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/equipment_room_reading.dart';
import '../bloc/equipment_room_live_bloc.dart';
import '../../../connectivity/presentation/widgets/reload_when_online.dart';

/// Equipment Room Live (Annex E §10.1, Annex G), from I01.
class EquipmentRoomLiveTab extends StatelessWidget {
  const EquipmentRoomLiveTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<EquipmentRoomLiveBloc>(),
      child: const _EquipmentRoomLiveView(),
    );
  }
}

class _EquipmentRoomLiveView extends StatefulWidget {
  const _EquipmentRoomLiveView();

  @override
  State<_EquipmentRoomLiveView> createState() => _EquipmentRoomLiveViewState();
}

class _EquipmentRoomLiveViewState extends State<_EquipmentRoomLiveView> {
  String _view = 'Cards';
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // FilterBar reports a restricted jurisdiction itself; otherwise load all here.
    if (!_started) {
      _started = true;
      if (!Jurisdiction.of(context).isRestricted) {
        _search(const LocationFilter());
      }
    }
  }

  /// Last searched place, reloaded when the phone is back online.
  LocationFilter? _location;

  void _search(LocationFilter location) {
    _location = location;
    context.read<EquipmentRoomLiveBloc>().add(
      EquipmentRoomLiveRequested(SearchFilterRequest.fromLocation(location)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<EquipmentRoomLiveBloc>().state;
    final rooms = state.readings;

    return ReloadWhenOnline(
      // Back online: reload with the current filter.
      onReconnect: (_) => _search(_location ?? const LocationFilter()),
      child: ListView(
        children: [
          FilterBar(
            extraFilters: [
              ViewToggle(
                options: const ['Cards', 'Table'],
                selected: _view,
                onChanged: (v) => setState(() => _view = v),
              ),
            ],
            onSearch: _search,
          ),
          Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!state.loading &&
                    state.error != null &&
                    state.loadedAt != null)
                  StaleDataNote(loadedAt: state.loadedAt!),
                _body(state, rooms),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(
    EquipmentRoomLiveState state,
    List<EquipmentRoomReading>? rooms,
  ) {
    if (rooms == null) {
      return state.loading
          ? const AppLoader()
          : EmptyState(state.error ?? 'No data', icon: Icons.error_outline);
    }
    if (_view == 'Table') {
      return AppDataTable(
        columns: const [
          'Station',
          'Equipment Room',
          'Temp (°C)',
          'Humidity (%)',
          'Open/Close',
        ],
        rows: rooms
            .map(
              (r) => <Object>[
                r.station,
                r.roomType,
                r.temperature,
                r.humidity,
                r.doorOpen == null ? '—' : (r.doorOpen! ? 'Open' : 'Close'),
              ],
            )
            .toList(),
      );
    }
    return Column(children: rooms.map((r) => _RoomCard(r)).toList());
  }
}

class _RoomCard extends StatelessWidget {
  final EquipmentRoomReading r;
  const _RoomCard(this.r);

  @override
  Widget build(BuildContext context) {
    final hot = r.temperature >= 35;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${r.station} · ${r.roomName}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    r.roomType,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
            _Metric(
              Icons.thermostat,
              '${r.temperature} °C',
              hot ? AppColors.predictive : AppColors.healthy,
            ),
            const SizedBox(width: 14),
            _Metric(
              Icons.water_drop_outlined,
              '${r.humidity.toStringAsFixed(0)} %',
              AppColors.neutral,
            ),
            if (r.doorOpen != null) ...[
              const SizedBox(width: 14),
              _Metric(
                r.doorOpen!
                    ? Icons.door_front_door
                    : Icons.door_front_door_outlined,
                r.doorOpen! ? 'Open' : 'Closed',
                r.doorOpen! ? AppColors.failure : AppColors.healthy,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _Metric(this.icon, this.text, this.color);

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(icon, color: color, size: 20),
      Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}
