import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/lookups/lookups.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/app_data_table.dart';
import '../../../../core/widgets/app_dropdown.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/simple_line_chart.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/equipment_room_reading.dart';
import '../bloc/equipment_room_history_bloc.dart';

/// Equipment Room History (Annex E §10.2) — readings every 30 min, from I02.
class EquipmentRoomHistoryTab extends StatelessWidget {
  const EquipmentRoomHistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<EquipmentRoomHistoryBloc>(),
      child: const _EquipmentRoomHistoryView(),
    );
  }
}

class _EquipmentRoomHistoryView extends StatefulWidget {
  const _EquipmentRoomHistoryView();

  @override
  State<_EquipmentRoomHistoryView> createState() =>
      _EquipmentRoomHistoryViewState();
}

class _EquipmentRoomHistoryViewState extends State<_EquipmentRoomHistoryView> {
  String _station = '';
  String _room = '';
  DateTimeRange _range = defaultRange(1);
  List<String> _stations = const [];
  String? _loadedKey;

  /// Equipment room types (B08 room-types list).
  List<String> get _rooms => Lookups.roomTypeNames.keys.toList();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Only stations inside the signed-in user's jurisdiction.
    final jurisdiction = Jurisdiction.of(context);
    // Stations from the B01–B03 lists, inside the user's jurisdiction.
    _stations = [for (final s in jurisdiction.stationsIn(null)) s.sc];
    if (_stations.isEmpty || _rooms.isEmpty) return;
    if (!_stations.contains(_station)) _station = _stations.first;
    if (!_rooms.contains(_room)) _room = _rooms.first;
    _load();
  }

  /// I02 for the selected station, room and period; skipped when unchanged.
  void _load() {
    final key = '$_station|$_room|${_range.start}|${_range.end}';
    if (key == _loadedKey) return;
    _loadedKey = key;
    context.read<EquipmentRoomHistoryBloc>().add(
      EquipmentRoomHistoryRequested(
        SearchFilterRequest(
          station: [_station],
          roomType: [_room],
          from: _range.start,
          to: _range.end,
        ),
      ),
    );
  }

  void _select({String? station, String? room, DateTimeRange? range}) {
    setState(() {
      if (station != null) {
        _station = station;
        if (!_rooms.contains(_room)) _room = _rooms.first;
      }
      if (room != null) _room = room;
      if (range != null) _range = range;
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_stations.isEmpty || _rooms.isEmpty) {
      return const EmptyState(
        'No equipment rooms in your jurisdiction',
        icon: Icons.meeting_room_outlined,
      );
    }
    final state = context.watch<EquipmentRoomHistoryBloc>().state;
    final readings = state.readings;

    return ListView(
      children: [
        Container(
          color: Colors.white,
          padding: AppSpacing.screenPadding,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppDropdown<String>(
                label: 'Station',
                allowAll: false,
                value: _station,
                items: _stations,
                itemLabel: (s) => s,
                onChanged: (s) => _select(station: s),
              ),
              AppDropdown<String>(
                label: 'Equipment Room',
                allowAll: false,
                value: _room,
                items: _rooms,
                itemLabel: (r) => Lookups.roomTypeNames[r] ?? r,
                onChanged: (r) => _select(room: r),
              ),
              DateRangeButton(
                range: _range,
                onChanged: (r) => _select(range: r),
              ),
            ],
          ),
        ),
        Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.loading) const AppLoader(),
              if (readings == null && !state.loading)
                EmptyState(state.error ?? 'No data', icon: Icons.error_outline),
              if (!state.loading && readings != null && readings.isEmpty)
                const EmptyState('No readings in this period'),
              if (!state.loading && readings != null && readings.isNotEmpty)
                ..._content(readings),
            ],
          ),
        ),
      ],
    );
  }

  /// [readings] come newest first (I02); the charts run oldest to newest.
  List<Widget> _content(List<EquipmentRoomReading> readings) {
    final oldestFirst = readings.reversed.toList();
    return [
      SectionTitle(
        'Temperature (°C) – ${readings.first.roomName}',
        trailing: const DownloadButton(),
      ),
      Card(
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: SimpleLineChart(
            values: oldestFirst.map((r) => r.temperature).toList(),
            unit: '°C',
            color: AppColors.predictive,
            height: 150,
          ),
        ),
      ),
      const SectionTitle('Humidity (%)'),
      Card(
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: SimpleLineChart(
            values: oldestFirst.map((r) => r.humidity).toList(),
            unit: '%',
            color: AppColors.neutral,
            height: 150,
          ),
        ),
      ),
      const SectionTitle('Readings (every 30 min)'),
      AppDataTable(
        columns: const ['Date & Time', 'Temp (°C)', 'Humidity (%)', 'Door'],
        rows: readings
            .take(10)
            .map(
              (r) => <Object>[
                r.at == null ? '—' : DateFormats.dateTime(r.at!),
                r.temperature,
                r.humidity,
                r.doorOpen == null ? '—' : (r.doorOpen! ? 'Open' : 'Close'),
              ],
            )
            .toList(),
      ),
    ];
  }
}
