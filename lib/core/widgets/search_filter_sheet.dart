import 'package:flutter/material.dart';

import '../auth/jurisdiction.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_formats.dart';
import 'gradient_button.dart';
import 'search_filter.dart';

/// Filter summary shown at the top of a page, with a Filter button that opens
/// the Search sheet (design M04). Results change only when Search is tapped in
/// the sheet (Annex E §5).
class SearchFilterBar extends StatelessWidget {
  final SearchFilter filter;

  /// Filter the sheet's Reset button goes back to.
  final SearchFilter reset;
  final List<FilterField> fields;

  /// Offer "-----" for stations (grouped pages only).
  final bool stationsCombined;

  /// Days after today the From / To pickers allow (0 = up to now, for history
  /// pages; more for pages with planned periods, e.g. Maintenance mode).
  final int futureDays;

  /// Offer "Month-wise" under From / To (report pages).
  final bool monthWise;
  final ValueChanged<SearchFilter> onSearch;

  const SearchFilterBar({
    super.key,
    required this.filter,
    required this.reset,
    required this.onSearch,
    this.fields = const [],
    this.stationsCombined = false,
    this.futureDays = 0,
    this.monthWise = false,
  });

  Future<void> _open(BuildContext context) async {
    final result = await showSearchFilterSheet(
      context,
      current: filter,
      reset: reset,
      fields: fields,
      stationsCombined: stationsCombined,
      futureDays: futureDays,
      monthWise: monthWise,
    );
    if (result != null) onSearch(result);
  }

  @override
  Widget build(BuildContext context) {
    final j = Jurisdiction.of(context);
    final parts = <String>[
      filter.zc ?? 'All zones',
      filter.dc ?? 'All divisions',
      filter.stations.isAll
          ? 'All stations'
          : filter.stations.summary((s) => s),
      for (final f in fields)
        if (!filter[f.key].isAll)
          '${f.label}: ${filter[f.key].summary(_labeller(f, filter, j))}',
      if (filter.hasDates) '${_short(filter.from!)} – ${_short(filter.to!)}',
      if (filter.monthWise) 'Month-wise',
    ];
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: () => _open(context),
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            10,
            AppSpacing.screen,
            10,
          ),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.filter_alt_outlined,
                size: 20,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  parts.join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMain,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _open(context),
                icon: const Icon(Icons.tune, size: 18),
                label: const Text('Filter'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _short(DateTime d) =>
      '${DateFormats.date(d).substring(0, 5)} ${DateFormats.time(d)}';
}

String Function(String) _labeller(
  FilterField f,
  SearchFilter draft,
  Jurisdiction j,
) {
  final labels = {for (final o in f.options(draft, j)) o.value: o.label};
  return (v) => labels[v] ?? v;
}

/// Opens the Search sheet (design M04). Returns the new filter when Search is
/// tapped, or null when closed.
Future<SearchFilter?> showSearchFilterSheet(
  BuildContext context, {
  required SearchFilter current,
  required SearchFilter reset,
  List<FilterField> fields = const [],
  bool stationsCombined = false,
  int futureDays = 0,
  bool monthWise = false,
}) {
  return showModalBottomSheet<SearchFilter>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _SearchFilterSheet(
      current: current,
      reset: reset,
      fields: fields,
      stationsCombined: stationsCombined,
      futureDays: futureDays,
      monthWise: monthWise,
    ),
  );
}

class _SearchFilterSheet extends StatefulWidget {
  final SearchFilter current;
  final SearchFilter reset;
  final List<FilterField> fields;
  final bool stationsCombined;
  final int futureDays;
  final bool monthWise;

  const _SearchFilterSheet({
    required this.current,
    required this.reset,
    required this.fields,
    required this.stationsCombined,
    required this.futureDays,
    required this.monthWise,
  });

  @override
  State<_SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<_SearchFilterSheet> {
  late SearchFilter _draft = widget.current;
  String? _error;

  Jurisdiction get _j => Jurisdiction.of(context);

  /// Drops chosen values that no longer fit the choices on their left.
  void _update(SearchFilter next) {
    final j = _j;
    final codes = next.stationsIn(j).map((s) => s.sc).toSet();
    var draft = next.copyWith(
      stations: next.stations.combined
          ? next.stations
          : Pick.of(next.stations.values.where(codes.contains)),
    );
    for (final f in widget.fields) {
      final p = draft[f.key];
      if (p.values.isEmpty) continue;
      final allowed = f.options(draft, j).map((o) => o.value).toSet();
      draft = draft.withPick(f.key, Pick.of(p.values.where(allowed.contains)));
    }
    setState(() {
      _draft = draft;
      _error = null;
    });
  }

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final d = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(
        const Duration(days: 730),
      ), // 2 years storage (§12.2)
      lastDate: DateTime.now().add(Duration(days: widget.futureDays)),
    );
    if (d == null || !mounted) return null;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (t == null) return null;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  void _search() {
    if (_draft.hasDates && _draft.to!.isBefore(_draft.from!)) {
      setState(() => _error = '"To" must be after "From"');
      return;
    }
    Navigator.pop(context, _draft);
  }

  @override
  Widget build(BuildContext context) {
    final j = _j;
    // Levels fixed by the user's jurisdiction stay open but list only the
    // user's own value (no ALL), so nothing outside it can be picked.
    final zones = j.zones;
    final zoneFixed = j.zc != null;
    final zone = zones.where((z) => z.zc == _draft.zc).firstOrNull;
    final divisions = j.divisionsIn(zone);
    final divisionFixed = j.dc != null;
    final stations = _draft.stationsIn(j);
    final anyCombined =
        widget.stationsCombined || widget.fields.any((f) => f.allowCombined);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.screen,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Search',
                    style: AppTextStyles.cardTitle.copyWith(
                      fontSize: 20,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _Labelled(
                    label: 'Zone',
                    child: DropdownButtonFormField<String?>(
                      key: ValueKey('zone-${_draft.zc}'),
                      initialValue: _draft.zc,
                      isExpanded: true,
                      items: [
                        if (!zoneFixed)
                          const DropdownMenuItem(
                            value: null,
                            child: Text('ALL'),
                          ),
                        for (final z in zones)
                          DropdownMenuItem(value: z.zc, child: Text(z.zc)),
                      ],
                      onChanged: (v) => _update(
                        _draft.copyWith(
                          zc: () => v ?? j.zc,
                          dc: () => j.dc,
                          stations: Pick.all,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Labelled(
                    label: 'Division',
                    child: DropdownButtonFormField<String?>(
                      key: ValueKey('div-${_draft.zc}-${_draft.dc}'),
                      initialValue: _draft.dc,
                      isExpanded: true,
                      items: [
                        if (!divisionFixed)
                          const DropdownMenuItem(
                            value: null,
                            child: Text('ALL'),
                          ),
                        for (final d in divisions)
                          DropdownMenuItem(value: d.dc, child: Text(d.dc)),
                      ],
                      onChanged: (v) => _update(
                        _draft.copyWith(dc: () => v ?? j.dc, stations: Pick.all),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Labelled(
              label: 'Stations',
              // A Station user gets ALL + their one station (ALL = that station).
              child: _PickDropdown(
                pick: _draft.stations,
                options: [for (final s in stations) FilterOption(s.sc)],
                allowCombined: widget.stationsCombined,
                onChanged: (p) => _update(_draft.copyWith(stations: p)),
              ),
            ),
            for (final f in widget.fields) ...[
              const SizedBox(height: 16),
              _Labelled(
                label: f.label,
                child: _PickDropdown(
                  pick: _draft[f.key],
                  options: f.options(_draft, j),
                  allowCombined: f.allowCombined,
                  onChanged: (p) => _update(_draft.withPick(f.key, p)),
                ),
              ),
            ],
            if (_draft.hasDates) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _Labelled(
                      label: 'From',
                      child: _DateTimeButton(
                        value: _draft.from!,
                        onTap: () async {
                          final d = await _pickDateTime(_draft.from!);
                          if (d != null) _update(_draft.copyWith(from: d));
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Labelled(
                      label: 'To',
                      child: _DateTimeButton(
                        value: _draft.to!,
                        onTap: () async {
                          final d = await _pickDateTime(_draft.to!);
                          if (d != null) _update(_draft.copyWith(to: d));
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (widget.monthWise)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _draft.monthWise,
                onChanged: (v) =>
                    _update(_draft.copyWith(monthWise: v ?? false)),
                title: const Text('Month-wise', style: AppTextStyles.kvValue),
              ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text.rich(
                TextSpan(
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: AppColors.textMuted,
                  ),
                  children: [
                    const TextSpan(
                      text: 'ALL',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: ' lists each item separately. '),
                    if (anyCombined) ...[
                      const TextSpan(
                        text: kCombined,
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const TextSpan(text: ' combines them into one total. '),
                    ],
                    const TextSpan(
                      text: 'Lists further down only show items that match your earlier choices.',
                    ),
                  ],
                ),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.failure,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () => _update(widget.reset),
                      child: const Text('Reset'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: GradientButton(
                    label: 'Search',
                    leadingIcon: Icons.search,
                    onPressed: _search,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Labelled extends StatelessWidget {
  final String label;
  final Widget child;
  const _Labelled({required this.label, required this.child});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: AppTextStyles.fieldLabel),
      const SizedBox(height: 6),
      child,
    ],
  );
}

/// Multi-select drop-down (Annex E §5: one or more values): ALL · ----- ·
/// each value with a check box. The menu stays open while values are ticked;
/// ALL and ----- close it.
class _PickDropdown extends StatelessWidget {
  final Pick pick;
  final List<FilterOption> options;
  final bool allowCombined;
  final ValueChanged<Pick> onChanged;

  const _PickDropdown({
    required this.pick,
    required this.options,
    required this.allowCombined,
    required this.onChanged,
  });

  /// Text in the closed field: "ALL", "-----" or the chosen values.
  String get _summary {
    if (pick.combined) return kCombined;
    if (pick.values.isEmpty) return 'ALL';
    final labels = [
      for (final o in options)
        if (pick.values.contains(o.value)) o.label,
    ];
    return labels.isEmpty ? pick.values.join(', ') : labels.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return MenuAnchor(
          style: MenuStyle(
            minimumSize: WidgetStatePropertyAll(Size(width, 0)),
            maximumSize: WidgetStatePropertyAll(Size(width, 360)),
            backgroundColor: const WidgetStatePropertyAll(Colors.white),
          ),
          menuChildren: [
            CheckboxMenuButton(
              value: pick.isAll,
              onChanged: (_) => onChanged(Pick.all),
              child: const Text('ALL'),
            ),
            if (allowCombined)
              CheckboxMenuButton(
                value: pick.combined,
                onChanged: (_) => onChanged(Pick.combinedAll),
                child: const Text(kCombined),
              ),
            for (final o in options)
              CheckboxMenuButton(
                value: pick.values.contains(o.value),
                closeOnActivate: false,
                onChanged: (_) => onChanged(pick.toggle(o.value)),
                child: SizedBox(
                  width: width - 72,
                  child: Text(o.label, overflow: TextOverflow.ellipsis),
                ),
              ),
          ],
          builder: (context, controller, _) => InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => controller.isOpen ? controller.close() : controller.open(),
            child: InputDecorator(
              decoration: const InputDecoration(
                suffixIcon: Icon(Icons.arrow_drop_down),
              ),
              child: Text(
                _summary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.inputLabel.copyWith(color: AppColors.textMain),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DateTimeButton extends StatelessWidget {
  final DateTime value;
  final VoidCallback onTap;
  const _DateTimeButton({required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
    onPressed: onTap,
    icon: const Icon(Icons.event, size: 18),
    label: Text(
      '${DateFormats.date(value)}\n${DateFormats.time(value)}',
      textAlign: TextAlign.center,
      style: AppTextStyles.mono.copyWith(fontSize: 13),
    ),
  );
}
