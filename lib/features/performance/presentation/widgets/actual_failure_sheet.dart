import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/actual_failures.dart';
import '../../domain/entities/actual_failures_request.dart';
import '../bloc/actual_failure_bloc.dart';

/// Opens the Actual failure entry sheet (Annex E §12): nominated railway staff
/// enter actual signal failures asset-wise for a station and date (K02 / K03).
Future<void> showActualFailureSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => BlocProvider(
      create: (_) => sl<ActualFailureBloc>(),
      child: const _ActualFailureSheet(),
    ),
  );
}

class _ActualFailureSheet extends StatefulWidget {
  const _ActualFailureSheet();

  @override
  State<_ActualFailureSheet> createState() => _ActualFailureSheetState();
}

class _ActualFailureSheetState extends State<_ActualFailureSheet> {
  String? _station;
  DateTime _date = DateUtils.dateOnly(DateTime.now());

  /// Entered values per asset number.
  final Map<String, ActualFailureEntry> _entries = {};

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

  void _save(ActualFailures entry) {
    final rows = [
      for (final r in entry.rows)
        _entries[r.assetNumber] ??
            ActualFailureEntry(
              assetNumber: r.assetNumber,
              failures: r.failures,
              remarks: r.remarks,
            ),
    ];
    context.read<ActualFailureBloc>().add(ActualFailuresSaved(rows));
  }

  /// K03 finished: close the sheet on success; toast the result either way.
  void _onSaved(BuildContext context, ActualFailureState state) {
    final messenger = ScaffoldMessenger.of(context);
    final error = state.saveError;
    if (state.saveStatus.isSuccess) Navigator.of(context).pop();
    final entry = state.entry;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            error ??
                'Actual failures saved for ${entry?.station} · ${DateFormats.date(_date)}',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ActualFailureBloc>().state;
    final entry = state.entry;
    final stations = Jurisdiction.of(context).stationsIn(null);

    return BlocListener<ActualFailureBloc, ActualFailureState>(
      listenWhen: (prev, next) =>
          prev.saveStatus != next.saveStatus && !next.saveStatus.isLoading,
      listener: _onSaved,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              0,
              AppSpacing.screen,
              AppSpacing.screen,
            ),
            children: [
              const Text(
                'Actual failure entry',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _station,
                      decoration: const InputDecoration(labelText: 'Station'),
                      items: stations
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.sc,
                              child: Text(s.sc),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() => _station = v);
                        _load();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.event, size: 18),
                    label: Text(DateFormats.date(_date)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (state.loading) const AppLoader(),
              if (!state.loading && entry == null)
                EmptyState(
                  state.error ?? 'Select a station',
                  icon: Icons.error_outline,
                ),
              if (entry != null) ...[
                if (entry.savedBy != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Saved by ${entry.savedBy}'
                      '${entry.savedAt == null ? '' : ' · ${DateFormats.dateTime(entry.savedAt!)}'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                for (final r in entry.rows)
                  _AssetFailureRow(
                    key: ValueKey(
                      '${entry.station}|${entry.date}|${r.assetNumber}',
                    ),
                    row: r,
                    onChanged: (e) => _entries[r.assetNumber] = e,
                  ),
                const SizedBox(height: 8),
                GradientButton(
                  label: 'Save',
                  loading: state.saving,
                  onPressed: state.saving ? null : () => _save(entry),
                ),
                const SizedBox(height: 35),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One asset: name, RDPMS alert of that day, failures count and remarks.
class _AssetFailureRow extends StatefulWidget {
  final ActualFailureRow row;
  final ValueChanged<ActualFailureEntry> onChanged;

  const _AssetFailureRow({
    super.key,
    required this.row,
    required this.onChanged,
  });

  @override
  State<_AssetFailureRow> createState() => _AssetFailureRowState();
}

class _AssetFailureRowState extends State<_AssetFailureRow> {
  late final _failures = TextEditingController(text: '${widget.row.failures}');
  late final _remarks = TextEditingController(text: widget.row.remarks);

  @override
  void dispose() {
    _failures.dispose();
    _remarks.dispose();
    super.dispose();
  }

  void _changed() => widget.onChanged(
    ActualFailureEntry(
      assetNumber: widget.row.assetNumber,
      failures: int.tryParse(_failures.text.trim()) ?? 0,
      remarks: _remarks.text.trim(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final r = widget.row;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${r.assetNumber} · ${r.assetTypeName}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              'RDPMS alert: ${r.alerted}',
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                SizedBox(
                  width: 96,
                  child: TextField(
                    controller: _failures,
                    decoration: const InputDecoration(labelText: 'Failures'),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
      ),
    );
  }
}
