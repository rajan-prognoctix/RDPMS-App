import 'package:flutter/material.dart';

/// Keys of the sub-tabs inside the bottom-bar tab pages, so the side menu can
/// open a page on one of its sub-tabs (Annex E sidebar: Alerts ▸ Alert
/// History, Telemetry ▸ History, …).
abstract final class SubTabs {
  static const live = 'live';
  static const history = 'history';
  static const summary = 'summary';
  static const maintenance = 'maintenance';
  static const review = 'review';
  static const repeats = 'repeats';
}

/// The sub-tab the side menu asked for, kept until the page shows it.
/// A request for the same tab twice still notifies (the user may have moved
/// to another sub-tab in between).
class SubTabRequests extends ChangeNotifier {
  String? _route;
  String? _tab;

  /// Asks the page at [route] to show its [tab] sub-tab.
  void request(String route, String tab) {
    _route = route;
    _tab = tab;
    notifyListeners();
  }

  /// The pending sub-tab for [route], removed once taken.
  String? take(String route) {
    if (_route != route) return null;
    final tab = _tab;
    _route = null;
    _tab = null;
    return tab;
  }
}

final subTabRequests = SubTabRequests();

/// Place directly under a [DefaultTabController]: switches to the sub-tab the
/// side menu asked for, both when the page is first built and while it is
/// already open (the tab pages stay alive in the bottom-bar shell).
class SubTabJump extends StatefulWidget {
  /// The page's route, e.g. `RouteNames.alerts`.
  final String route;

  /// The sub-tab keys ([SubTabs]) in the order of the page's tabs.
  final List<String> tabs;

  final Widget child;

  const SubTabJump({
    super.key,
    required this.route,
    required this.tabs,
    required this.child,
  });

  @override
  State<SubTabJump> createState() => _SubTabJumpState();
}

class _SubTabJumpState extends State<SubTabJump> {
  @override
  void initState() {
    super.initState();
    subTabRequests.addListener(_jump);
    WidgetsBinding.instance.addPostFrameCallback((_) => _jump());
  }

  @override
  void dispose() {
    subTabRequests.removeListener(_jump);
    super.dispose();
  }

  void _jump() {
    if (!mounted) return;
    final tab = subTabRequests.take(widget.route);
    if (tab == null) return;
    final index = widget.tabs.indexOf(tab);
    final controller = DefaultTabController.maybeOf(context);
    if (index < 0 || controller == null) return;
    controller.animateTo(index);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
