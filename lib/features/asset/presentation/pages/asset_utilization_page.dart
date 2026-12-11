import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/search_filter_request.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_data_table.dart';
import '../../../../core/widgets/app_dropdown.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/filter_bar.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/asset_utilization.dart';
import '../bloc/asset_utilization_bloc.dart';
import '../../../lookups/domain/entities/lookup_lists.dart';
import '../../../lookups/presentation/widgets/lookups_gate.dart';

/// Asset Utilization (Annex E §11.2): number of operations for the selected
/// duration (J02).
class AssetUtilizationPage extends StatelessWidget {
  const AssetUtilizationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AssetUtilizationBloc>(),
      child: const _AssetUtilizationView(),
    );
  }
}

class _AssetUtilizationView extends StatefulWidget {
  const _AssetUtilizationView();

  @override
  State<_AssetUtilizationView> createState() => _AssetUtilizationViewState();
}

class _AssetUtilizationViewState extends State<_AssetUtilizationView> {
  DateTimeRange _range = defaultRange(30);
  String _view = 'Table';

  void _search(LocationFilter location) {
    context.read<AssetUtilizationBloc>().add(
      AssetUtilizationRequested(
        SearchFilterRequest.fromLocation(
          location,
          from: _range.start,
          to: _range.end,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AssetUtilizationBloc>().state;
    final rows = state.rows;

    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(title: const Text('Asset Utilization')),
        body: LookupsGate(
          kinds: LookupKind.places,
          child: ListView(
            children: [
              FilterBar(
                extraFilters: [
                  DateRangeButton(
                    range: _range,
                    onChanged: (r) => setState(() => _range = r),
                  ),
                  ViewToggle(
                    options: const ['Table', 'Bar'],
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
                    const SectionTitle(
                      'Number of operations',
                      trailing: DownloadButton(),
                    ),
                    if (state.loading) const AppLoader(),
                    if (rows == null && !state.loading)
                      EmptyState(
                        state.error ?? 'No data',
                        icon: Icons.error_outline,
                      ),
                    if (!state.loading && rows != null && _view == 'Table')
                      AppDataTable(
                        columns: const [
                          'Zone',
                          'Division',
                          'Station',
                          'Asset Type',
                          'Asset No.',
                          'Operations',
                        ],
                        rows: rows
                            .map(
                              (r) => <Object>[
                                r.zone,
                                r.division,
                                r.station,
                                r.assetTypeName,
                                r.assetNumber,
                                r.operations,
                              ],
                            )
                            .toList(),
                      ),
                    if (!state.loading && rows != null && _view == 'Bar')
                      _OperationsBars(rows: rows),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bar view: one bar per asset, scaled to the busiest asset.
class _OperationsBars extends StatelessWidget {
  final List<AssetUtilization> rows;
  const _OperationsBars({required this.rows});

  @override
  Widget build(BuildContext context) {
    final maxOps = rows.fold<int>(
      1,
      (m, r) => r.operations > m ? r.operations : m,
    );
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          children: rows
              .map(
                (r) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(
                          '${r.station} ${r.assetNumber}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: r.operations / maxOps,
                          minHeight: 14,
                          color: AppColors.primary,
                          backgroundColor: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      SizedBox(
                        width: 40,
                        child: Text(
                          '${r.operations}',
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
