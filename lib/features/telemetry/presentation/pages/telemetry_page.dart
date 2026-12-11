import 'package:flutter/material.dart';

import '../../../../core/routes/route_names.dart';
import '../../../../core/routes/sub_tabs.dart';
import '../../../../core/widgets/rdpms_app_bar.dart';
import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/lookups/lookups.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/keep_alive_tab.dart';
import '../../../lookups/domain/entities/lookup_lists.dart';
import '../../../lookups/presentation/widgets/lookups_gate.dart';
import '../../../auth/presentation/bloc/auth_context.dart';
import 'telemetry_history_tab.dart';
import 'telemetry_live_tab.dart';

/// Telemetry (Annex E §8): Telemetry Live · Telemetry History.
/// Guest users (limited monitoring, §11.6) see Live only.
class TelemetryPage extends StatelessWidget {
  const TelemetryPage({super.key});

  /// Asset picker lists: places (B01–B03), asset types (B04), numbers (B05).
  static const _lookups = {
    ...LookupKind.places,
    LookupKind.assetTypes,
    LookupKind.assets,
  };

  @override
  Widget build(BuildContext context) {
    if (!context.watchRole().canViewReports) {
      return const Scaffold(
        appBar: RdpmsAppBar(title: 'Telemetry'),
        body: LookupsGate(
          kinds: _lookups,
          child: _NeedsAssets(child: TelemetryLiveTab()),
        ),
      );
    }
    return const DefaultTabController(
      length: 2,
      child: SubTabJump(
        route: RouteNames.telemetry,
        tabs: [SubTabs.live, SubTabs.history],
        child: Scaffold(
          appBar: RdpmsAppBar(
            title: 'Telemetry',
            bottom: TabBar(
              tabs: [
                Tab(text: 'Telemetry Live'),
                Tab(text: 'Telemetry History'),
              ],
            ),
          ),
          body: LookupsGate(
            kinds: _lookups,
            child: _NeedsAssets(
              child: TabBarView(
                children: [
                  KeepAliveTab(child: TelemetryLiveTab()),
                  KeepAliveTab(child: TelemetryHistoryTab()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows [child] only when the asset list (B05) has an asset inside the
/// user's jurisdiction; the Live and History tabs start from one.
class _NeedsAssets extends StatelessWidget {
  final Widget child;
  const _NeedsAssets({required this.child});

  @override
  Widget build(BuildContext context) {
    final jurisdiction = Jurisdiction.of(context);
    if (!Lookups.assets.any((a) => jurisdiction.allowsStation(a.sc))) {
      return const EmptyState(
        'No assets in your jurisdiction',
        icon: Icons.sensors_off_outlined,
      );
    }
    return child;
  }
}
