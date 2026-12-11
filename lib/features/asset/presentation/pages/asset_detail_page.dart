import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/lookups/lookups.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/app_data_table.dart';
import '../../../../core/widgets/app_dropdown.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/filter_bar.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../injection_container.dart';
import '../bloc/asset_detail_bloc.dart';
import '../../../lookups/domain/entities/lookup_lists.dart';
import '../../../lookups/presentation/widgets/lookups_gate.dart';

/// Asset Detail (Annex E §11.1): count of assets per type & make as on today (J01).
class AssetDetailPage extends StatelessWidget {
  const AssetDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AssetDetailBloc>(),
      child: const _AssetDetailView(),
    );
  }
}

class _AssetDetailView extends StatefulWidget {
  const _AssetDetailView();

  @override
  State<_AssetDetailView> createState() => _AssetDetailViewState();
}

class _AssetDetailViewState extends State<_AssetDetailView> {
  LocationFilter _location = const LocationFilter();
  String? _type;
  String? _appliedType;

  /// Search: zone / division / station from the filter bar plus the asset type.
  void _search(LocationFilter location) {
    setState(() {
      _location = location;
      _appliedType = _type;
    });
    final place = SearchFilterRequest.fromLocation(location);
    context.read<AssetDetailBloc>().add(
      AssetDetailRequested(
        SearchFilterRequest(
          zone: place.zone,
          division: place.division,
          station: place.station,
          assetType: [?_type],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AssetDetailBloc>().state;
    final rows = state.rows;
    // Asset-wise list: no API yet (J01 returns counts only), so it still
    // comes from the B05 asset list.
    final assets = Lookups.assets
        .where((a) => _location.matches(zc: a.zc, dc: a.dc, sc: a.sc))
        .where((a) => _appliedType == null || a.assetTypeCode == _appliedType)
        .toList();

    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(title: const Text('Asset Detail')),
        body: LookupsGate(
          kinds: const {
            ...LookupKind.places,
            LookupKind.assetTypes,
            LookupKind.assets,
          },
          child: ListView(
            children: [
              FilterBar(
                extraFilters: [
                  AppDropdown<String>(
                    label: 'Asset Type',
                    value: _type,
                    items: Lookups.assetTypeNames.keys.toList(),
                    itemLabel: Lookups.assetTypeName,
                    onChanged: (v) => setState(() => _type = v),
                  ),
                ],
                onSearch: _search,
              ),
              Padding(
                padding: AppSpacing.screenPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionTitle(
                      'As on ${DateFormats.date(DateTime.now())}',
                      trailing: const DownloadButton(),
                    ),
                    if (state.loading) const AppLoader(),
                    if (rows == null && !state.loading)
                      EmptyState(
                        state.error ?? 'No data',
                        icon: Icons.error_outline,
                      ),
                    if (!state.loading && rows != null)
                      AppDataTable(
                        columns: const [
                          'Zone',
                          'Division',
                          'Station',
                          'Asset Type',
                          'Asset make',
                          'Count',
                        ],
                        rows: rows
                            .map(
                              (r) => <Object>[
                                r.zone,
                                r.division,
                                r.station,
                                r.assetTypeName,
                                r.make,
                                r.count,
                              ],
                            )
                            .toList(),
                      ),
                    const SectionTitle('Assets'),
                    ...assets.map(
                      (a) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(
                            '${a.sc} · ${a.assetNumberCode}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${Lookups.assetTypeName(a.assetTypeCode)} (${a.assetTypeCode})\n'
                            'SMMS: ${a.smmsAssetCode} · Make: ${a.make}',
                          ),
                          isThreeLine: true,
                          trailing: StatusBadge(
                            text: statusLabel(a.status),
                            color: statusColor(a.status),
                          ),
                        ),
                      ),
                    ),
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
