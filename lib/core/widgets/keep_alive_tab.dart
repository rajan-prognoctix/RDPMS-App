import 'package:flutter/widgets.dart';

/// Keeps a `TabBarView` page alive when the user moves to another tab, so
/// coming back doesn't build the page again and repeat its API calls. The
/// page keeps its filter and data; it reloads on Search, pull to refresh or
/// when back online.
class KeepAliveTab extends StatefulWidget {
  final Widget child;
  const KeepAliveTab({super.key, required this.child});

  @override
  State<KeepAliveTab> createState() => _KeepAliveTabState();
}

class _KeepAliveTabState extends State<KeepAliveTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
