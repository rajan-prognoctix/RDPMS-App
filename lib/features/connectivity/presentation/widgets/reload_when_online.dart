import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/connectivity_bloc.dart';

/// Calls [onReconnect] when the phone goes from offline back to online, so
/// a page reloads its data with its current filter. Wrap a page's content
/// with it (below the page's `BlocProvider`); [onReconnect] gets a context
/// that can read that bloc and should add the page's usual reload event.
class ReloadWhenOnline extends StatelessWidget {
  final void Function(BuildContext context) onReconnect;
  final Widget child;

  const ReloadWhenOnline({
    super.key,
    required this.onReconnect,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<ConnectivityBloc, ConnectivityState>(
      listenWhen: (prev, curr) => !prev.isOnline && curr.isOnline,
      listener: (context, _) => onReconnect(context),
      child: child,
    );
  }
}
