import 'package:flutter/material.dart';

import '../../../../core/routes/route_names.dart';
import '../../../../core/routes/sub_tabs.dart';
import '../../../../core/widgets/rdpms_app_bar.dart';
import '../../../../core/widgets/keep_alive_tab.dart';
import '../../../lookups/domain/entities/lookup_lists.dart';
import '../../../lookups/presentation/widgets/lookups_gate.dart';
import '../../../auth/presentation/bloc/auth_context.dart';
import 'alert_history_tab.dart';
import 'alert_live_tab.dart';
import 'alert_summary_tab.dart';
import 'maintenance_mode_tab.dart';
import 'pt_f_review_tab.dart';
import 'repeat_alerts_tab.dart';

/// Alerts (Annex E §7): Alert Live · Alert History · Alert Summary · Maintenance mode
/// · PT / F review · Repeat alerts (Annex D §13.2).
/// Tabs follow the user's role (§11.6): History and Summary are reports (not for
/// Guest users); Maintenance mode is shown to HQ, Division and Station — only
/// Station users can activate or clear it (control function), the others see it
/// read-only; PT / F review (Annex D §6–7, Annex E §7.4 note) is read-only for
/// all but JE/SSE, who give the final feedback, as on the web app.
class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  /// Lists the alert filters and the PT cause list use: places (B01–B03),
  /// asset types (B04), asset numbers (B05) and causes (B07).
  static const _lookups = {
    ...LookupKind.places,
    LookupKind.assetTypes,
    LookupKind.assets,
    LookupKind.causes,
  };

  @override
  Widget build(BuildContext context) {
    final role = context.watchRole();
    final tabs = <(String, String, Widget)>[
      (SubTabs.live, 'Alert Live', const AlertLiveTab()),
      if (role.canViewReports) ...[
        (SubTabs.history, 'Alert History', const AlertHistoryTab()),
        (SubTabs.summary, 'Alert Summary', const AlertSummaryTab()),
      ],
      if (role.canViewMaintenance)
        (SubTabs.maintenance, 'Maintenance mode', const MaintenanceModeTab()),
      if (role.canViewReports) ...[
        (SubTabs.review, 'PT / F review', const PtFReviewTab()),
        (SubTabs.repeats, 'Repeat alerts', const RepeatAlertsTab()),
      ],
    ];

    if (tabs.length == 1) {
      return Scaffold(
        appBar: const RdpmsAppBar(title: 'Alerts'),
        body: LookupsGate(kinds: _lookups, child: tabs.first.$3),
      );
    }

    return DefaultTabController(
      key: ValueKey(tabs.length),
      length: tabs.length,
      child: SubTabJump(
        route: RouteNames.alerts,
        tabs: [for (final (key, _, _) in tabs) key],
        child: Scaffold(
          appBar: RdpmsAppBar(
            title: 'Alerts',
            bottom: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [for (final (_, label, _) in tabs) Tab(text: label)],
            ),
          ),
          body: LookupsGate(
            kinds: _lookups,
            child: TabBarView(
              children: [
                for (final (_, _, view) in tabs) KeepAliveTab(child: view),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
