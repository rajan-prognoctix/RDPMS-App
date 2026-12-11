import 'package:flutter/material.dart';

import '../../../../core/routes/route_names.dart';
import '../../../../core/routes/sub_tabs.dart';
import '../../../../core/widgets/rdpms_app_bar.dart';
import '../../../../core/widgets/keep_alive_tab.dart';
import '../../../lookups/domain/entities/lookup_lists.dart';
import '../../../lookups/presentation/widgets/lookups_gate.dart';
import '../../../auth/presentation/bloc/auth_context.dart';
import 'equipment_room_history_tab.dart';
import 'equipment_room_live_tab.dart';

/// Equipment Room (Annex E §10): temperature, humidity and relay-room door.
/// Guest users (limited monitoring, §11.6) see Live only.
class EquipmentRoomPage extends StatelessWidget {
  const EquipmentRoomPage({super.key});

  /// Places (B01–B03) and equipment room types (B08).
  static const _lookups = {...LookupKind.places, LookupKind.roomTypes};

  @override
  Widget build(BuildContext context) {
    if (!context.watchRole().canViewReports) {
      return const Scaffold(
        appBar: RdpmsAppBar(title: 'Equipment Room'),
        body: LookupsGate(kinds: _lookups, child: EquipmentRoomLiveTab()),
      );
    }
    return const DefaultTabController(
      length: 2,
      child: SubTabJump(
        route: RouteNames.equipmentRoom,
        tabs: [SubTabs.live, SubTabs.history],
        child: Scaffold(
          appBar: RdpmsAppBar(
            title: 'Equipment Room',
            bottom: TabBar(
              tabs: [
                Tab(text: 'Live'),
                Tab(text: 'History'),
              ],
            ),
          ),
          body: LookupsGate(
            kinds: _lookups,
            child: TabBarView(
              children: [
                KeepAliveTab(child: EquipmentRoomLiveTab()),
                KeepAliveTab(child: EquipmentRoomHistoryTab()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
