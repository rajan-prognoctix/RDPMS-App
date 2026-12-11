import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/mock/mock_models.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/filter_fields.dart';
import '../../../../core/widgets/search_filter.dart';
import '../../../../core/widgets/search_filter_sheet.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../injection_container.dart';
import '../bloc/alert_history_bloc.dart';

/// Alert History (Annex E §7.2): all alerts for selected duration & fields (D05).
class AlertHistoryTab extends StatelessWidget {
  const AlertHistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final start = SearchFilter.start(Jurisdiction.of(context), days: 30);
    return BlocProvider(
      create: (_) => sl<AlertHistoryBloc>()..add(AlertHistoryRequested(SearchFilterRequest.fromFilter(start))),
      child: _AlertHistoryView(start: start),
    );
  }
}

class _AlertHistoryView extends StatefulWidget {
  /// The user's starting filter (last 30 days).
  final SearchFilter start;
  const _AlertHistoryView({required this.start});

  @override
  State<_AlertHistoryView> createState() => _AlertHistoryViewState();
}

class _AlertHistoryViewState extends State<_AlertHistoryView> {
  /// Applied on Search; null = [_AlertHistoryView.start].
  SearchFilter? _filter;

  /// Filters of Alert History (Annex E p.168, design W05): Alert type, Asset
  /// type, Asset number, Cause, Alert status, Alert feedback, From / To.
  static final _fields = [
    FilterFields.alertType(),
    FilterFields.assetType(),
    FilterFields.assetNumber(),
    FilterFields.cause(),
    FilterFields.alertStatus(),
    FilterFields.feedback(),
  ];

  void _search(SearchFilter filter) {
    setState(() => _filter = filter);
    context.read<AlertHistoryBloc>().add(AlertHistoryRequested(SearchFilterRequest.fromFilter(filter)));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlertHistoryBloc>().state;
    // Newest first, as sent by the server.
    final alerts = state.alerts?.map((a) => a.toAlert()).toList();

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
              if (alerts == null && !state.loading)
                EmptyState(state.error ?? 'No data', icon: Icons.error_outline),
              if (!state.loading && alerts != null) ...[
                SectionTitle(
                  '${alerts.length} alerts',
                  trailing: const DownloadButton(),
                ),
                if (alerts.isEmpty) const EmptyState('No alerts in this period'),
                ...alerts.map((a) => _HistoryTile(alert: a)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final RdpmsAlert alert;
  const _HistoryTile({required this.alert});

  @override
  Widget build(BuildContext context) {
    final a = alert;
    final cleared = a.status == AlertStatus.cleared;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push(RouteNames.alertDetail(a.id)),
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${a.zc} / ${a.dc} / ${a.sc}  ·  ${a.assetNumberCode}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  StatusBadge(text: a.type.code, color: alertTypeColor(a.type)),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                a.causeCode,
                style: TextStyle(
                  color: alertTypeColor(a.type),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  _kv('Incidence', DateFormats.dateTime(a.incidence)),
                  _kv(
                    'Rectified',
                    a.rectification == null
                        ? '-----'
                        : DateFormats.dateTime(a.rectification!),
                  ),
                  _kv('Duration', DateFormats.duration(a.duration)),
                  _kv('Status', a.status.code),
                  _kv('Feedback', a.effectiveFeedback?.code ?? '---'),
                  if (cleared && a.maintainerName != null)
                    _kv(
                      'Maintainer',
                      '${a.maintainerName}${a.maintainerDesignation == null ? '' : ' (${a.maintainerDesignation})'}',
                    ),
                ],
              ),
              if (a.remarks != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Remarks: ${a.remarks}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(String k, String v) => RichText(
    text: TextSpan(
      style: const TextStyle(fontSize: 12, color: Colors.black87),
      children: [
        TextSpan(
          text: '$k: ',
          style: const TextStyle(color: AppColors.neutral),
        ),
        TextSpan(
          text: v,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ],
    ),
  );
}
