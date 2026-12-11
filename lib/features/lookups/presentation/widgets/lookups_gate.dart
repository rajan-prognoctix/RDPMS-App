import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../connectivity/presentation/widgets/reload_when_online.dart';
import '../../domain/entities/lookup_lists.dart';
import '../bloc/lookups_bloc.dart';

/// Loads the search lists (B01–B09) a screen's filters use when the screen
/// opens, and shows [child] once they are there. Lists another screen loaded
/// a short time ago are reused, not called again.
///
/// While loading: the loader. If loading failed: the error and Retry (also
/// retried when the phone is back online).
class LookupsGate extends StatefulWidget {
  /// Lists the screen needs, e.g. `LookupKind.places`.
  final Set<LookupKind> kinds;
  final Widget child;

  /// False: request the lists but show [child] at once (for a screen that
  /// can show its data before the lists are there, e.g. Alert details).
  final bool wait;

  const LookupsGate({
    super.key,
    required this.kinds,
    required this.child,
    this.wait = true,
  });

  @override
  State<LookupsGate> createState() => _LookupsGateState();
}

class _LookupsGateState extends State<LookupsGate> {
  @override
  void initState() {
    super.initState();
    _request();
  }

  void _request() =>
      context.read<LookupsBloc>().add(LookupsRequested(widget.kinds));

  @override
  Widget build(BuildContext context) {
    final kinds = widget.kinds;
    if (!widget.wait) {
      return ReloadWhenOnline(
        onReconnect: (_) => _request(),
        child: widget.child,
      );
    }
    return ReloadWhenOnline(
      onReconnect: (_) => _request(),
      child: BlocBuilder<LookupsBloc, LookupsState>(
        buildWhen: (prev, curr) =>
            prev.hasAll(kinds) != curr.hasAll(kinds) ||
            prev.failedAny(kinds) != curr.failedAny(kinds),
        builder: (context, state) {
          if (state.hasAll(kinds)) return widget.child;
          if (state.failedAny(kinds)) {
            return ListView(
              children: [
                EmptyState(
                  state.error ?? 'Could not load the search lists',
                  icon: Icons.error_outline,
                ),
                Center(
                  child: OutlinedButton.icon(
                    onPressed: _request,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ),
              ],
            );
          }
          return const AppLoader();
        },
      ),
    );
  }
}
