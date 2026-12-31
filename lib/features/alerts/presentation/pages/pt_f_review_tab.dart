import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/mock/mock_models.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/stale_data_note.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/bloc/auth_context.dart';
import '../../../connectivity/presentation/bloc/connectivity_context.dart';
import '../../domain/entities/alert.dart';
import '../../domain/entities/review_item.dart';
import '../bloc/alert_review_bloc.dart';
import '../widgets/final_feedback_sheet.dart';
import '../../../connectivity/presentation/widgets/reload_when_online.dart';

/// PT / F review: JE/SSE give the final feedback, other users (not Guest) see
/// it read-only (Annex D §6.1–6.2, §7; Annex E §7.1 and §7.4 note;
/// fields from design W08). When the maintainer gives PT or F, the vendor adds
/// a remark, then JE/SSE gives the final feedback with remarks (D07, D09).
class PtFReviewTab extends StatelessWidget {
  const PtFReviewTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AlertReviewBloc>()..add(const AlertReviewsRequested()),
      child: ReloadWhenOnline(
        onReconnect: (context) =>
            context.read<AlertReviewBloc>().add(const AlertReviewsRequested()),
        child: const _PtFReviewView(),
      ),
    );
  }
}

class _PtFReviewView extends StatefulWidget {
  const _PtFReviewView();

  @override
  State<_PtFReviewView> createState() => _PtFReviewViewState();
}

class _PtFReviewViewState extends State<_PtFReviewView> {
  ReviewStage _stage = ReviewStage.awaitingReview;

  Future<void> _review(ReviewItem item) async {
    final bloc = context.read<AlertReviewBloc>();
    await showFinalFeedbackSheet<AlertReviewBloc, AlertReviewState>(
      context,
      item.toAlert(),
      bloc: bloc,
      status: (s) => s.reviewStatus,
      error: (s) => s.actionError,
      onSave: (request) =>
          bloc.add(AlertReviewSubmitted(item.alert.id, request)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlertReviewBloc>().state;
    final canReview = context.watchCanReviewFeedback();
    final online = context.watchIsOnline();
    int count(ReviewStage s) => state.items(ReviewStages.of(s)).length;
    final shown = state.items(ReviewStages.of(_stage));

    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        const AppCard(
          margin: EdgeInsets.zero,
          child: Text(
            'When a maintainer gives PT (partially true) or F (false), the vendor adds a '
            'technical remark within the configured time. JE/SSE then gives the final '
            'feedback with remarks. The final feedback is what counts in reports and Performance.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textLabel,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in ReviewStage.values)
              ChoiceChip(
                label: Text('${s.label} · ${count(s)}'),
                selected: _stage == s,
                onSelected: (_) => setState(() => _stage = s),
              ),
          ],
        ),
        const SizedBox(height: 4),
        if (!state.loading && state.error != null && state.loadedAt != null)
          StaleDataNote(loadedAt: state.loadedAt!),
        if (state.loading)
          const AppLoader()
        else if (state.byStage.isEmpty && state.error != null)
          EmptyState(state.error!, icon: Icons.error_outline)
        else if (shown.isEmpty)
          EmptyState(
            'No alerts ${_stage.label.toLowerCase()}',
            icon: Icons.fact_check_outlined,
          )
        else
          for (final item in shown)
            _ReviewCard(
              item: item,
              canReview: canReview,
              // Needs the server: disabled while offline.
              onReview: online ? () => _review(item) : null,
            ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewItem item;
  final bool canReview;
  final VoidCallback? onReview;

  const _ReviewCard({
    required this.item,
    required this.canReview,
    required this.onReview,
  });

  /// "PT" → "PT – Partially True".
  static String _feedbackText(String? code) {
    final f = Alert.feedbackOf(code);
    return f == null ? (code ?? '-') : '${f.code} – ${f.label}';
  }

  @override
  Widget build(BuildContext context) {
    final a = item.alert;
    final type = Alert.alertTypeOf(a.alertType);
    final stage = item.stage;
    final now = DateTime.now();
    final vendorOverdue = item.vendorDueBy?.isBefore(now) ?? false;
    // After this time the maintainer's feedback stands (Annex D §6).
    final reviewEnded =
        stage == ReviewStages.awaitingReview &&
        (item.reviewDueBy?.isBefore(now) ?? false);

    return AppCard(
      margin: const EdgeInsets.only(top: 10),
      onTap: () => context.push(RouteNames.alertDetail(a.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              StatusBadge(text: type.code, color: alertTypeColor(type)),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
                    children: [
                      TextSpan(text: '${a.station} · '),
                      TextSpan(
                        text: a.assetNumber,
                        style: AppTextStyles.mono.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${a.assetTypeName} · ${DateFormats.dateTime(a.incidence)}',
            style: AppTextStyles.caption,
          ),
          Text(
            a.causeCode,
            style: AppTextStyles.mono.copyWith(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
          const Divider(height: 20),
          _Block(
            title: 'Maintainer feedback',
            heading:
                '${_feedbackText(item.maintainerFeedback)}'
                '${item.maintainerBy == null ? '' : ' · ${item.maintainerBy}'}',
            body: item.maintainerRemarks,
            time: item.feedbackAt,
          ),
          const SizedBox(height: 10),
          _Block(
            title: 'Vendor remark',
            heading: item.vendorRemark,
            body: item.vendorRemark != null
                ? null
                : item.vendorMissed
                ? "No remark: the vendor's time ended. JE/SSE decides."
                : item.vendorDueBy == null
                ? 'Awaited, no time limit.'
                : 'Waiting for the vendor remark.',
            by: item.vendorRemark == null && item.vendorDueBy != null
                ? (item.vendorMissed
                      ? 'Time ended'
                      : vendorOverdue
                      ? 'Overdue, due by'
                      : 'Due by')
                : null,
            alert: item.vendorRemark == null && vendorOverdue,
            time: item.vendorRemark == null ? item.vendorDueBy : item.vendorAt,
          ),
          const SizedBox(height: 10),
          if (stage == ReviewStages.closed)
            _Block(
              title: 'JE/SSE final feedback',
              heading:
                  '${_feedbackText(item.finalFeedback)}'
                  '${item.finalBy == null ? '' : ' · ${item.finalBy}'}',
              body: item.finalRemarks,
            )
          else if (reviewEnded)
            _Block(
              title: 'JE/SSE final feedback',
              body: "Time for change ended. The maintainer's feedback stands.",
              by: 'Ended',
              time: item.reviewDueBy,
            )
          else if (stage == ReviewStages.awaitingReview && canReview) ...[
            GradientButton(label: 'Give final feedback', onPressed: onReview),
            if (item.reviewDueBy != null) ...[
              const SizedBox(height: 6),
              Text(
                'Change by ${DateFormats.dateTime(item.reviewDueBy!)}',
                style: AppTextStyles.caption,
              ),
            ],
          ] else
            _Block(
              title: 'JE/SSE final feedback',
              body: stage == ReviewStages.awaitingVendor
                  ? 'Given after the vendor remark.'
                  : 'Pending with JE/SSE.',
              by: item.reviewDueBy == null ? null : 'Due by',
              time: item.reviewDueBy,
            ),
        ],
      ),
    );
  }
}

/// One labelled part of a review card (maintainer, vendor, JE/SSE).
class _Block extends StatelessWidget {
  final String title;
  final String? heading;
  final String? body;

  /// Who wrote it (e.g. the vendor's name), shown before [time].
  final String? by;
  final DateTime? time;

  /// Show [by] in red (time over).
  final bool alert;

  const _Block({
    required this.title,
    this.heading,
    this.body,
    this.by,
    this.time,
    this.alert = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: AppTextStyles.caption.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 2),
        if (heading != null)
          Text(
            heading!,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textMain,
            ),
          ),
        if (body != null && body!.isNotEmpty)
          Text(body!, style: AppTextStyles.caption.copyWith(fontSize: 13)),
        if (by != null || time != null)
          Text.rich(
            TextSpan(
              children: [
                if (by != null)
                  TextSpan(
                    text: time == null ? by : '$by · ',
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: alert ? AppColors.failure : null,
                    ),
                  ),
                if (time != null)
                  TextSpan(
                    text: DateFormats.dateTime(time!),
                    style: AppTextStyles.mono.copyWith(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
