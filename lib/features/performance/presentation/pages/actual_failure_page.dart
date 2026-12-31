import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/bloc/auth_context.dart';
import '../../../lookups/domain/entities/lookup_lists.dart';
import '../../../lookups/presentation/widgets/lookups_gate.dart';
import '../../domain/entities/actual_failures.dart';
import '../../domain/entities/actual_failures_request.dart';
import '../bloc/actual_failure_bloc.dart';

/// Actual failure entry (Annex E §12, §14 (iii)): nominated railway staff enter
/// actual signal failures asset-wise for a station and date (K02 / K03).
/// Opened from the side menu and from the Performance page.
class ActualFailurePage extends StatelessWidget {
  const ActualFailurePage({super.key});

  @override
  Widget build(BuildContext context) {
    final allowed = context.watchRole().canEnterActualFailures;
    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(title: const Text('Actual failure entry')),
        body: allowed
            ? LookupsGate(
                kinds: LookupKind.places,
                child: BlocProvider(
                  create: (_) => sl<ActualFailureBloc>(),
                  child: const _ActualFailureView(),
                ),
              )
            : const EmptyState(
                'Actual failure entry is not available to Guest users.',
                icon: Icons.lock_outline,
              ),
      ),
    );
  }
}

class _ActualFailureView extends StatefulWidget {
  const _ActualFailureView();

  @override
  State<_ActualFailureView> createState() => _ActualFailureViewState();
}

class _ActualFailureViewState extends State<_ActualFailureView> {
  String? _station;
  DateTime _date = DateUtils.dateOnly(DateTime.now());

  /// Changed rows per asset number; null = the failures box is empty.
  final Map<String, ActualFailureEntry?> _entries = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_station != null) return;
    // Stations inside the user's jurisdiction; a Station user has only one.
    final stations = Jurisdiction.of(context).stationsIn(null);
    if (stations.isNotEmpty) {
      _station = stations.first.sc;
      _load();
    }
  }

  void _load() {
    _entries.clear();
    context.read<ActualFailureBloc>().add(
      ActualFailuresRequested(station: _station!, date: _date),
    );
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today, // No future date (K03).
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
    _load();
  }

  /// The row as entered, or as loaded when not changed; null = empty box.
  ActualFailureEntry? _entryOf(ActualFailureRow r) =>
      _entries.containsKey(r.assetNumber)
      ? _entries[r.assetNumber]
      : ActualFailureEntry(
          assetNumber: r.assetNumber,
          failures: r.failures,
          remarks: r.remarks,
        );

  void _save(ActualFailures entry) {
    final rows = entry.rows.map(_entryOf).nonNulls.toList();
    if (rows.length != entry.rows.length) return;
    FocusScope.of(context).unfocus();
    context.read<ActualFailureBloc>().add(ActualFailuresSaved(rows));
  }

  /// K03 finished: show the result; after a save, reload to show who saved it.
  void _onSaved(BuildContext context, ActualFailureState state) {
    final entry = state.entry;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            state.saveStatus.isSuccess
                ? 'Actual failures saved for ${entry?.station} · ${DateFormats.date(_date)}'
                : state.saveError ?? 'Could not save',
          ),
        ),
      );
    if (state.saveStatus.isSuccess) _load();
  }

  /// "2026-12-28" → "28/12/2026".
  static String _day(String? apiDate) {
    final d = DateTime.tryParse(apiDate ?? '');
    return d == null ? '---' : DateFormats.date(d);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ActualFailureBloc>().state;
    final entry = state.entry;
    final stations = Jurisdiction.of(context).stationsIn(null);
    final isPeriod = entry != null && entry.periodDays > 1;

    return BlocListener<ActualFailureBloc, ActualFailureState>(
      listenWhen: (prev, next) =>
          prev.saveStatus != next.saveStatus &&
          (next.saveStatus.isSuccess || next.saveStatus.isFailure),
      listener: _onSaved,
      child: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          AppCard(
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LabeledField(
                  label: 'Station',
                  child: DropdownButtonFormField<String>(
                    initialValue: _station,
                    isExpanded: true,
                    items: [
                      for (final s in stations)
                        DropdownMenuItem(
                          value: s.sc,
                          child: Text(
                            '${s.sc} – ${s.name}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() => _station = v);
                      _load();
                    },
                  ),
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: isPeriod ? 'Period ending on' : 'Date',
                  child: OutlinedButton.icon(
                    onPressed: _station == null ? null : _pickDate,
                    icon: const Icon(Icons.event, size: 18),
                    label: Text(DateFormats.date(_date)),
                    style: OutlinedButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Enter asset-wise for each '
                  '${isPeriod ? '${entry.periodDays}-day period' : 'day'} '
                  '(interval set by the Zonal Railway). Used for performance '
                  'measure (3).',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          if (state.loading) const AppLoader(),
          if (!state.loading && entry == null)
            EmptyState(
              state.error ??
                  (stations.isEmpty
                      ? 'No stations in your jurisdiction'
                      : 'Select a station'),
              icon: Icons.error_outline,
            ),
          if (entry != null) ..._form(state, entry, isPeriod: isPeriod),
        ],
      ),
    );
  }

  List<Widget> _form(
    ActualFailureState state,
    ActualFailures entry, {
    required bool isPeriod,
  }) {
    final rows = entry.rows.map(_entryOf).toList();
    final complete = !rows.contains(null);
    final total = rows.fold(0, (sum, e) => sum + (e?.failures ?? 0));
    final days = isPeriod
        ? '${_day(entry.from)} to ${_day(entry.date)}'
        : _day(entry.date);

    return [
      SectionTitle('Actual signal failures · ${entry.station} · $days'),
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          entry.savedBy == null
              ? 'Not entered yet'
              : 'Last saved by ${entry.savedBy}'
                    '${entry.savedAt == null ? '' : ' · ${DateFormats.dateTime(entry.savedAt!)}'}',
          style: AppTextStyles.caption,
        ),
      ),
      if (entry.rows.isEmpty)
        const EmptyState('No assets at this station')
      else ...[
        for (final r in entry.rows)
          _AssetFailureRow(
            key: ValueKey('${entry.station}|${entry.date}|${r.assetNumber}'),
            row: r,
            onChanged: (e) => setState(() => _entries[r.assetNumber] = e),
          ),
        InfoRow('Total actual failures', '$total'),
        if (!complete)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Enter a whole number (0 or more) for every asset.',
              style: AppTextStyles.caption.copyWith(color: AppColors.failure),
            ),
          ),
        const SizedBox(height: 8),
        GradientButton(
          label: 'Save entry',
          loading: state.saving,
          onPressed: state.saving || !complete ? null : () => _save(entry),
        ),
      ],
    ];
  }
}

/// One asset: name, RDPMS alert of that day, failures count and remarks.
class _AssetFailureRow extends StatefulWidget {
  final ActualFailureRow row;

  /// null when the failures box is empty.
  final ValueChanged<ActualFailureEntry?> onChanged;

  const _AssetFailureRow({
    super.key,
    required this.row,
    required this.onChanged,
  });

  @override
  State<_AssetFailureRow> createState() => _AssetFailureRowState();
}

class _AssetFailureRowState extends State<_AssetFailureRow>
    with AutomaticKeepAliveClientMixin {
  late final _failures = TextEditingController(text: '${widget.row.failures}');
  late final _remarks = TextEditingController(text: widget.row.remarks);

  /// Keeps the typed text when the row scrolls off the screen.
  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _failures.dispose();
    _remarks.dispose();
    super.dispose();
  }

  void _changed() {
    final failures = int.tryParse(_failures.text.trim());
    widget.onChanged(
      failures == null
          ? null
          : ActualFailureEntry(
              assetNumber: widget.row.assetNumber,
              failures: failures,
              remarks: _remarks.text.trim(),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final r = widget.row;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${r.assetNumber} · ${r.assetTypeName}',
            style: AppTextStyles.cardTitle,
          ),
          const SizedBox(height: 2),
          Text(
            'RDPMS failure alert that day: ${r.alerted}',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SizedBox(
                width: 110,
                child: TextField(
                  controller: _failures,
                  decoration: const InputDecoration(labelText: 'Failures'),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  onChanged: (_) => _changed(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _remarks,
                  decoration: const InputDecoration(labelText: 'Remarks'),
                  onChanged: (_) => _changed(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
