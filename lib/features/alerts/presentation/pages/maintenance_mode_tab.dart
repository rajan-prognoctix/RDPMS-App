import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/lookups/lookups.dart';
import '../../../../core/mock/mock_data.dart';
import '../../../../core/mock/mock_models.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/filter_fields.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/search_filter.dart';
import '../../../../core/widgets/search_filter_sheet.dart';
import '../../../../core/widgets/zone_division_header.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/bloc/auth_context.dart';
import '../../../connectivity/presentation/bloc/connectivity_context.dart';
import '../../../connectivity/presentation/widgets/reload_when_online.dart';
import '../../domain/entities/alert_requests.dart';
import '../../domain/entities/maintenance_entry.dart';
import '../bloc/maintenance_bloc.dart';
import '../../../../core/widgets/stale_data_note.dart';

/// How far ahead a maintenance period can be planned (Activate form and filter).
const _maxDaysAhead = 30;

/// Maintenance mode (Annex D §5, Annex E §7.4, Annex G p.211, designs W07 / M10):
/// stop alerts during maintenance. Fields: Zone, Division, Station, Asset type,
/// Asset number, From date, From time, To date, To time → ACTIVATE.
/// Station users activate and clear it (control function, §11.6). Head Quarter
/// and Division users see the active maintenance modes read-only.
/// APIs: E01 active list, E02 activate / change, E03 clear.
class MaintenanceModeTab extends StatelessWidget {
  const MaintenanceModeTab({super.key});

  /// Starting filter: the user's whole area, From today 00:00 To the last
  /// day a maintenance period can end.
  static SearchFilter _startFilter(Jurisdiction j) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return SearchFilter.start(j).copyWith(
      from: today,
      to: today.add(
        const Duration(days: _maxDaysAhead, hours: 23, minutes: 59),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final start = _startFilter(Jurisdiction.of(context));
    return BlocProvider(
      create: (_) =>
          sl<MaintenanceBloc>()
            ..add(MaintenanceRequested(SearchFilterRequest.fromFilter(start))),
      child: BlocListener<MaintenanceBloc, MaintenanceState>(
        // Change shows its result from the change sheet.
        listenWhen: (prev, curr) =>
            curr.action != MaintenanceAction.change &&
            prev.actionStatus != curr.actionStatus &&
            (curr.actionStatus.isSuccess || curr.actionStatus.isFailure),
        listener: _showResult,
        child: _MaintenanceModeView(start: start),
      ),
    );
  }

  /// Result of ACTIVATE (E02) or Clear (E03): the message or the error.
  static void _showResult(BuildContext context, MaintenanceState state) {
    final asset = state.actionAssetNumber ?? '';
    final text = state.actionStatus.isFailure
        ? state.actionError ?? ''
        : state.action == MaintenanceAction.clear
        ? 'Maintenance mode cleared for $asset'
        : 'Maintenance mode active for $asset';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

class _MaintenanceModeView extends StatefulWidget {
  final SearchFilter start;
  const _MaintenanceModeView({required this.start});

  @override
  State<_MaintenanceModeView> createState() => _MaintenanceModeViewState();
}

class _MaintenanceModeViewState extends State<_MaintenanceModeView> {
  String? _zc;
  String? _dc;
  String? _station;
  String? _assetType;
  Asset? _asset;
  DateTime _from = DateTime.now();
  DateTime _to = DateTime.now().add(const Duration(hours: 1));

  /// Filter of the active list, applied on Search; null = [_MaintenanceModeView.start].
  SearchFilter? _filter;

  void _search(SearchFilter filter) {
    setState(() => _filter = filter);
    context.read<MaintenanceBloc>().add(
      MaintenanceRequested(SearchFilterRequest.fromFilter(filter)),
    );
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Filters of the active list (Annex E §7.4): Zone, Division, Station
  /// (built in) + Asset type, Asset number.
  static final _fields = [FilterFields.assetType(), FilterFields.assetNumber()];

  Future<DateTime?> _pickDate(DateTime initial) async {
    // An existing period may start before yesterday or end after the limit
    // (Change sheet): widen the range so the picker can open on it.
    final day = DateTime(initial.year, initial.month, initial.day);
    final earliest = DateTime.now().subtract(const Duration(days: 1));
    final latest = DateTime.now().add(const Duration(days: _maxDaysAhead));
    final d = await showDatePicker(
      context: context,
      initialDate: day,
      firstDate: day.isBefore(earliest) ? day : earliest,
      lastDate: day.isAfter(latest) ? day : latest,
    );
    if (d == null) return null;
    return DateTime(d.year, d.month, d.day, initial.hour, initial.minute);
  }

  Future<DateTime?> _pickTime(DateTime initial) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (t == null) return null;
    return DateTime(initial.year, initial.month, initial.day, t.hour, t.minute);
  }

  /// The result is shown by [MaintenanceModeTab._showResult].
  void _activate() {
    final asset = _asset;
    if (asset == null) {
      return _showMessage('Select station, asset type and asset number');
    }
    if (!_to.isAfter(_from)) return _showMessage('"To" must be after "From"');

    // Re-activating the same asset modifies its period (Annex D §5.3).
    context.read<MaintenanceBloc>().add(
      MaintenanceActivated(
        MaintenanceRequest(
          station: asset.sc,
          assetNumber: asset.assetNumberCode,
          from: _from,
          to: _to,
        ),
      ),
    );
  }

  Widget _dateButton(String label, String value, VoidCallback onTap) =>
      OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
        onPressed: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: AppTextStyles.caption),
            Text(value, style: AppTextStyles.mono.copyWith(fontSize: 14)),
          ],
        ),
      );

  /// Change the period of an active maintenance mode (Annex D §5.3).
  Future<void> _change(MaintenanceEntry m) async {
    final bloc = context.read<MaintenanceBloc>();
    var from = m.from;
    var to = m.to;
    String? error;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: StatefulBuilder(
          builder: (sheetContext, setSheet) =>
              BlocListener<MaintenanceBloc, MaintenanceState>(
                listenWhen: (prev, curr) =>
                    prev.changeStatus != curr.changeStatus,
                listener: (_, state) {
                  if (state.changeStatus.isSuccess) {
                    Navigator.of(sheetContext).pop(true);
                  }
                  if (state.changeStatus.isFailure) {
                    setSheet(() => error = state.actionError);
                  }
                },
                child: SafeArea(
                  child: Padding(
                    padding: AppSpacing.screenPadding,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Change maintenance time',
                          style: AppTextStyles.cardTitle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${m.station} · ${m.assetTypeName} · ${m.assetNumber}',
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _dateButton(
                                'From date',
                                DateFormats.date(from),
                                () async {
                                  final d = await _pickDate(from);
                                  if (d != null) setSheet(() => from = d);
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _dateButton(
                                'From time',
                                DateFormats.time(from),
                                () async {
                                  final d = await _pickTime(from);
                                  if (d != null) setSheet(() => from = d);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _dateButton(
                                'To date',
                                DateFormats.date(to),
                                () async {
                                  final d = await _pickDate(to);
                                  if (d != null) setSheet(() => to = d);
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _dateButton(
                                'To time',
                                DateFormats.time(to),
                                () async {
                                  final d = await _pickTime(to);
                                  if (d != null) setSheet(() => to = d);
                                },
                              ),
                            ),
                          ],
                        ),
                        if (error != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            error!,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.failure,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        GradientButton(
                          label: 'SAVE',
                          leadingIcon: Icons.check,
                          onPressed: () {
                            if (!to.isAfter(from)) {
                              setSheet(
                                () => error = '"To" must be after "From"',
                              );
                              return;
                            }
                            // E02 with the same asset changes its period. The
                            // listener above closes the sheet or shows the error.
                            bloc.add(
                              MaintenanceChanged(
                                MaintenanceRequest(
                                  station: m.station,
                                  assetNumber: m.assetNumber,
                                  from: from,
                                  to: to,
                                ),
                              ),
                            );
                          },
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          child: const Text('Cancel'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
    if (saved != true || !mounted) return;
    _showMessage('Maintenance mode updated for ${m.assetNumber}');
  }

  /// Ask before clearing: alerts for the asset start again right away.
  Future<void> _confirmClear(MaintenanceEntry m) async {
    final bloc = context.read<MaintenanceBloc>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear maintenance mode?'),
        content: Text(
          '${m.station} · ${m.assetTypeName} · '
          '${m.assetNumber}\n\nAlerts for this asset will start again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.failure),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    // The result is shown by [MaintenanceModeTab._showResult].
    bloc.add(MaintenanceCleared(m.id));
  }

  /// One active maintenance mode (design M10): station · asset number,
  /// asset type, period; Change and Clear side by side for Station users.
  Widget _activeCard(MaintenanceEntry m, bool canControl) {
    // Change / Clear need the server: disabled while offline.
    final online = context.watchIsOnline();
    Widget action({
      required String label,
      required IconData icon,
      required Color color,
      required VoidCallback? onPressed,
    }) => Expanded(
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          foregroundColor: color,
          side: BorderSide(color: color),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
      ),
    );

    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.build_circle_outlined,
                  color: AppColors.maintenance,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        style: AppTextStyles.cardTitle,
                        children: [
                          TextSpan(text: '${m.station} · '),
                          TextSpan(
                            text: m.assetNumber,
                            style: AppTextStyles.mono.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMain,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      m.assetTypeName,
                      style: AppTextStyles.caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${DateFormats.date(m.from)} ${DateFormats.time(m.from)}  →  '
                      '${DateFormats.date(m.to)} ${DateFormats.time(m.to)}',
                      style: AppTextStyles.mono.copyWith(
                        fontSize: 12,
                        color: AppColors.maintenance,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (canControl) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                action(
                  label: 'Change',
                  icon: Icons.edit_outlined,
                  color: AppColors.primary,
                  onPressed: online ? () => _change(m) : null,
                ),
                const SizedBox(width: 10),
                action(
                  label: 'Clear',
                  icon: Icons.close,
                  color: AppColors.failure,
                  onPressed: online ? () => _confirmClear(m) : null,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _form(Jurisdiction j) {
    // Levels fixed by the user's jurisdiction are pre-filled; their drop-down
    // still opens but lists only that one value.
    final zones = j.zones;
    final zc = j.zc ?? _zc;
    final zone = zones.where((z) => z.zc == zc).firstOrNull;
    final divisions = zone == null ? const <Division>[] : j.divisionsIn(zone);
    final dc = j.dc ?? _dc;
    final division = divisions.where((d) => d.dc == dc).firstOrNull;
    final stations = division == null
        ? const <Station>[]
        : j.stationsIn(division, zone: zone);
    final sc = j.sc ?? _station;
    final assetsHere = Lookups.assets.where((a) => a.sc == sc).toList();
    final types = assetsHere.map((a) => a.assetTypeCode).toSet().toList()
      ..sort();
    final numbers = assetsHere
        .where((a) => a.assetTypeCode == _assetType)
        .toList();

    Widget dropdown<T>({
      required String label,
      required T? value,
      required List<T> items,
      required String Function(T) text,
      required ValueChanged<T?> onChanged,
    }) => DropdownButtonFormField<T>(
      key: ValueKey('$label-$value-${items.length}'),
      initialValue: items.contains(value) ? value : null,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final i in items)
          DropdownMenuItem(
            value: i,
            child: Text(text(i), overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    );

    final dateButton = _dateButton;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Stop alerts during maintenance',
              style: AppTextStyles.cardTitle,
            ),
            const SizedBox(height: 4),
            const Text(
              'Re-enter the times and tap Activate again to modify.',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: dropdown<String>(
                    label: 'Zone',
                    value: zc,
                    items: [for (final z in zones) z.zc],
                    text: (s) => s,
                    onChanged: (v) {
                      if (v == zc) return;
                      setState(() {
                        _zc = v;
                        _dc = null;
                        _station = null;
                        _assetType = null;
                        _asset = null;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: dropdown<String>(
                    label: 'Division',
                    value: dc,
                    items: [for (final d in divisions) d.dc],
                    text: (s) => s,
                    onChanged: (v) {
                      if (v == dc) return;
                      setState(() {
                        _dc = v;
                        _station = null;
                        _assetType = null;
                        _asset = null;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            dropdown<String>(
              label: 'Station',
              value: sc,
              items: [for (final s in stations) s.sc],
              text: (s) => s,
              onChanged: (v) {
                if (v == sc) return;
                setState(() {
                  _station = v;
                  _assetType = null;
                  _asset = null;
                });
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: dropdown<String>(
                    label: 'Asset type',
                    value: _assetType,
                    items: types,
                    text: Lookups.assetTypeName,
                    onChanged: (v) => setState(() {
                      _assetType = v;
                      _asset = null;
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: dropdown<Asset>(
                    label: 'Asset number',
                    value: _asset,
                    items: numbers,
                    text: (a) => a.assetNumberCode,
                    onChanged: (v) => setState(() => _asset = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: dateButton(
                    'From date',
                    DateFormats.date(_from),
                    () async {
                      final d = await _pickDate(_from);
                      if (d != null) setState(() => _from = d);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: dateButton(
                    'From time',
                    DateFormats.time(_from),
                    () async {
                      final d = await _pickTime(_from);
                      if (d != null) setState(() => _from = d);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: dateButton('To date', DateFormats.date(_to), () async {
                    final d = await _pickDate(_to);
                    if (d != null) setState(() => _to = d);
                  }),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: dateButton('To time', DateFormats.time(_to), () async {
                    final d = await _pickTime(_to);
                    if (d != null) setState(() => _to = d);
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GradientButton(
              label: 'ACTIVATE',
              leadingIcon: Icons.power_settings_new,
              loading: context.select(
                (MaintenanceBloc b) => b.state.activating,
              ),
              // Needs the server: disabled while offline.
              onPressed: context.watchIsOnline() ? _activate : null,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final jurisdiction = Jurisdiction.of(context);
    final canControl = context.watchRole().canControl;
    final state = context.watch<MaintenanceBloc>().state;
    final active = state.entries;
    final isFiltered = _filter != null;

    return ReloadWhenOnline(
      // Back online: reload the active list with the current filter.
      onReconnect: (_) => _search(_filter ?? widget.start),
      child: ListView(
        children: [
          Padding(
            padding: AppSpacing.screenPadding,
            child: !canControl
                ? const Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      leading: Icon(
                        Icons.visibility_outlined,
                        color: AppColors.textMuted,
                      ),
                      title: Text('View only', style: AppTextStyles.cardTitle),
                      subtitle: Text(
                        'Station users activate and clear maintenance mode. You can see the active ones in your area.',
                        style: AppTextStyles.caption,
                      ),
                    ),
                  )
                : _form(jurisdiction),
          ),
          // Search the active maintenance cards below (design M04).
          const Divider(height: 1, color: AppColors.border),
          SearchFilterBar(
            filter: _filter ?? widget.start,
            reset: widget.start,
            fields: _fields,
            futureDays: _maxDaysAhead,
            onSearch: _search,
          ),
          Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(
                  'Active maintenance modes (${active?.length ?? 0})',
                  trailing: const DownloadButton(),
                ),
                // "Zone XYZ / Division ABC" above the table (Annex G p.211).
                ZoneDivisionHeader(jurisdiction: jurisdiction),
                const SizedBox(height: 8),
                if (state.loading) const AppLoader(),
                if (active == null && !state.loading)
                  EmptyState(
                    state.error ?? 'No data',
                    icon: Icons.error_outline,
                  ),
                if (!state.loading &&
                    state.error != null &&
                    state.loadedAt != null)
                  StaleDataNote(loadedAt: state.loadedAt!),
                if (!state.loading && active != null && active.isEmpty)
                  EmptyState(
                    isFiltered
                        ? 'No maintenance mode matches the filter'
                        : 'No asset is in maintenance mode',
                    icon: Icons.build_outlined,
                  ),
                if (!state.loading)
                  ...?active?.map((m) => _activeCard(m, canControl)),
                const SizedBox(height: 8),
                Text(
                  'Clears automatically at end time. If left active, a reminder alert is sent every '
                  '${MockData.maintenanceReminder['EOP']} (point machine), ${MockData.maintenanceReminder['DCT']} '
                  '(track circuit), ${MockData.maintenanceReminder['LED']} (signal).',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
