import 'package:flutter/material.dart';

import '../../../../core/routes/route_names.dart';
import '../../../../core/routes/sub_tabs.dart';
import '../../../../core/widgets/rdpms_app_bar.dart';
import '../../../../core/widgets/keep_alive_tab.dart';
import '../../../lookups/domain/entities/lookup_lists.dart';
import '../../../lookups/presentation/widgets/lookups_gate.dart';
import '../../../auth/presentation/bloc/auth_context.dart';
import 'health_live_tab.dart';
import 'health_summary_tab.dart';

/// RDPMS Health (Annex E §9): health of Sensors, IoT, Station Gateway & Network.
/// Guest users (limited monitoring, §11.6) see Health Live only.
class HealthPage extends StatelessWidget {
  const HealthPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (!context.watchRole().canViewReports) {
      return const Scaffold(
        appBar: RdpmsAppBar(title: 'RDPMS Health'),
        body: LookupsGate(kinds: LookupKind.places, child: HealthLiveTab()),
      );
    }
    return const DefaultTabController(
      length: 2,
      child: SubTabJump(
        route: RouteNames.health,
        tabs: [SubTabs.live, SubTabs.summary],
        child: Scaffold(
          appBar: RdpmsAppBar(
            title: 'RDPMS Health',
            bottom: TabBar(
              tabs: [
                Tab(text: 'Health Live'),
                Tab(text: 'Health Summary'),
              ],
            ),
          ),
          body: LookupsGate(
            kinds: LookupKind.places,
            child: TabBarView(
              children: [
                KeepAliveTab(child: HealthLiveTab()),
                KeepAliveTab(child: HealthSummaryTab()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
