import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/mock/mock_models.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/filter_fields.dart';
import '../../../../core/widgets/search_filter.dart';
import '../../../../core/widgets/search_filter_sheet.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/bloc/auth_context.dart';
import '../../../connectivity/presentation/bloc/connectivity_context.dart';
import '../../../connectivity/presentation/widgets/reload_when_online.dart';
import '../../domain/entities/alert.dart';
import '../bloc/alert_live_bloc.dart';
import '../widgets/alert_card.dart';
import '../widgets/feedback_sheet.dart';
import '../../../../core/widgets/stale_data_note.dart';

/// Alert Live (Annex E §7.1): only "pending" alerts (D01).
class AlertLiveTab extends StatelessWidget {
  const AlertLiveTab({super.key});

  @override
  Widget build(BuildContext context) {
    final start = SearchFilter.start(Jurisdiction.of(context));
    return BlocProvider(
      create: (_) =>
          sl<AlertLiveBloc>()
            ..add(AlertLiveRequested(SearchFilterRequest.fromFilter(start))),
      child: BlocListener<AlertLiveBloc, AlertLiveState>(
        listenWhen: (prev, curr) =>
            curr.action == AlertLiveAction.acknowledge &&
            prev.actionStatus != curr.actionStatus &&
            (curr.actionStatus.isSuccess || curr.actionStatus.isFailure),
        listener: _showAckResult,
        child: ReloadWhenOnline(
          // Back online: reload D01 with the current filter.
          onReconnect: (context) =>
              context.read<AlertLiveBloc>().add(const AlertLiveReloaded()),
          child: _NewAlertsPoller(child: _AlertLiveView(start: start)),
        ),
      ),
    );
  }

  /// Ack result (D03): "{asset number} alert acknowledged" or the error.
  static void _showAckResult(BuildContext context, AlertLiveState state) {
    final alert = state.live?.alerts
        .where((a) => a.id == state.actionAlertId)
        .firstOrNull;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            state.actionStatus.isFailure
                ? state.actionError ?? ''
                : '${alert?.toAlert().assetNumberCode ?? ''} alert acknowledged',
          ),
        ),
      );
  }
}

/// While Alert Live is on screen and the app is in front, asks F02 every
/// [AppConstants.newAlertsPollInterval] for new alerts (§11.3: within
/// 1 minute). Skipped on another bottom tab or with the app in background.
class _NewAlertsPoller extends StatefulWidget {
  final Widget child;
  const _NewAlertsPoller({required this.child});

  @override
  State<_NewAlertsPoller> createState() => _NewAlertsPollerState();
}

class _NewAlertsPollerState extends State<_NewAlertsPoller> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(AppConstants.newAlertsPollInterval, (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    final inFront =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    // Another bottom tab is shown: its branch has tickers switched off.
    final onScreen = TickerMode.valuesOf(context).enabled;
    if (inFront && onScreen) {
      context.read<AlertLiveBloc>().add(const AlertLiveNewAlertsChecked());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _AlertLiveView extends StatefulWidget {
  /// The user's starting filter (their jurisdiction, ALL).
  final SearchFilter start;
  const _AlertLiveView({required this.start});

  @override
  State<_AlertLiveView> createState() => _AlertLiveViewState();
}

class _AlertLiveViewState extends State<_AlertLiveView> {
  /// Applied on Search; null = [_AlertLiveView.start].
  SearchFilter? _filter;

  /// Filters of Alert Live (Annex E p.167, Annex G p.210, design W03 / M04).
  static final _fields = [FilterFields.alertType(), FilterFields.assetType()];

  void _search(SearchFilter filter) {
    setState(() => _filter = filter);
    context.read<AlertLiveBloc>().add(
      AlertLiveRequested(SearchFilterRequest.fromFilter(filter)),
    );
  }

  void _ack(String alertId) {
    context.read<AlertLiveBloc>().add(AlertAcknowledged(alertId));
  }

  Future<void> _feedback(RdpmsAlert alert, AlertFeedback? f) async {
    final bloc = context.read<AlertLiveBloc>();
    await showFeedbackSheet<AlertLiveBloc, AlertLiveState>(
      context,
      alert,
      initial: f,
      bloc: bloc,
      status: (s) => s.feedbackStatus,
      error: (s) => s.actionError,
      onSubmit: (request) =>
          bloc.add(AlertFeedbackSubmitted(alert.id, request)),
    );
  }

  /// Feedback may be given on the detail page, so reload on return.
  Future<void> _openDetail(String alertId) async {
    final bloc = context.read<AlertLiveBloc>();
    await context.push(RouteNames.alertDetail(alertId));
    bloc.add(const AlertLiveReloaded());
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlertLiveBloc>().state;
    final live = state.live;
    final alerts = live?.alerts ?? const <Alert>[];
    final canControl = context.watchRole().canControl;
    final online = context.watchIsOnline();

    return ListView(
      children: [
        SearchFilterBar(
          filter: _filter ?? widget.start,
          reset: widget.start,
          fields: _fields,
          onSearch: _search,
        ),
        Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.loading) const AppLoader(),
              if (live == null && !state.loading)
                EmptyState(state.error ?? 'No data', icon: Icons.error_outline),
              if (!state.loading &&
                  state.error != null &&
                  state.loadedAt != null)
                StaleDataNote(loadedAt: state.loadedAt!),
              if (!state.loading && live != null) ...[
                // Counters of the pending alerts (Annex E p.167, design W03):
                // Predictive · Failure · Total.
                Row(
                  children: [
                    CounterChip(
                      label: 'Predictive',
                      count: live.counts.predictive,
                      color: AppColors.predictive,
                    ),
                    const SizedBox(width: 8),
                    CounterChip(
                      label: 'Failure',
                      count: live.counts.failure,
                      color: AppColors.failure,
                    ),
                    const SizedBox(width: 8),
                    CounterChip(
                      label: 'Total',
                      count: live.counts.total,
                      color: AppColors.navy,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (alerts.isEmpty)
                  const EmptyState(
                    'No pending alerts',
                    icon: Icons.check_circle_outline,
                  ),
                ...alerts.map(
                  (a) => AlertCard(
                    source: a,
                    onTap: () => _openDetail(a.id),
                    onAck: () => _ack(a.id),
                    onFeedback: (f) => _feedback(a.toAlert(), f),
                    showActions: canControl,
                    actionsEnabled: online,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
