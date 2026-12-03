import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/mock/mock_models.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../domain/entities/alert_requests.dart';
import '../bloc/alert_review_bloc.dart';

/// Sends the final feedback (D09) by adding [AlertReviewSubmitted].
typedef FinalFeedbackSave = void Function(ReviewRequest request);

/// JE/SSE final feedback on a PT / F alert (Annex D §6.1–6.2, §7): the
/// reviewer picks the final T / PT / F / M after reading the maintainer's and
/// the vendor's remarks, and adds their own remarks. The system takes this as
/// the final feedback. [alert] carries the maintainer's feedback. Returns true
/// when saved. The result is read from [bloc]'s state: the sheet closes on
/// success and shows the error on failure.
Future<bool> showFinalFeedbackSheet(
  BuildContext context,
  RdpmsAlert alert, {
  required AlertReviewBloc bloc,
  required FinalFeedbackSave onSave,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: _FinalFeedbackSheet(alert: alert, onSave: onSave),
    ),
  );
  return result ?? false;
}

class _FinalFeedbackSheet extends StatefulWidget {
  final RdpmsAlert alert;
  final FinalFeedbackSave onSave;

  const _FinalFeedbackSheet({required this.alert, required this.onSave});

  @override
  State<_FinalFeedbackSheet> createState() => _FinalFeedbackSheetState();
}

class _FinalFeedbackSheetState extends State<_FinalFeedbackSheet> {
  // Starts at the maintainer's feedback; the reviewer may keep or change it.
  late AlertFeedback? _feedback = widget.alert.feedback;
  final _remarks = TextEditingController();
  String? _error;

  /// Feedback of the last save, for the success message.
  AlertFeedback? _sent;

  @override
  void dispose() {
    _remarks.dispose();
    super.dispose();
  }

  void _save() {
    if (_feedback == null) {
      return setState(
        () => _error = 'Select the final feedback T / PT / F / M',
      );
    }
    if (_remarks.text.trim().isEmpty) {
      return setState(
        () => _error = 'Remarks are required with the final feedback',
      );
    }
    final feedback = _feedback!;
    setState(() {
      _sent = feedback;
      _error = null;
    });
    widget.onSave(
      ReviewRequest(feedback: feedback.code, remarks: _remarks.text.trim()),
    );
  }

  /// Result of the save, from the bloc state.
  void _onResult(BuildContext context, AlertReviewState state) {
    if (state.reviewStatus.isFailure) {
      setState(() => _error = state.actionError);
    } else if (state.reviewStatus.isSuccess && _sent != null) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context, true);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Final feedback "${_sent!.code}" saved for ${widget.alert.assetNumberCode}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AlertReviewBloc, AlertReviewState>(
      listenWhen: (prev, curr) => prev.reviewStatus != curr.reviewStatus,
      listener: _onResult,
      builder: (context, state) =>
          _content(context, saving: state.reviewStatus.isLoading),
    );
  }

  Widget _content(BuildContext context, {required bool saving}) {
    final a = widget.alert;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.screen,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Final feedback – ${a.sc} ${a.assetNumberCode}',
              style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
            ),
            Text(
              '${a.type.code} · ${a.causeCode}',
              style: AppTextStyles.mono.copyWith(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Maintainer gave ${a.feedback?.code ?? '-'}. Keep it or change it after reading the vendor remark.',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 16),
            SegmentedButton<AlertFeedback>(
              segments: AlertFeedback.values
                  .map(
                    (f) => ButtonSegment(
                      value: f,
                      label: Text(f.code),
                      tooltip: f.label,
                    ),
                  )
                  .toList(),
              selected: {?_feedback},
              emptySelectionAllowed: true,
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() {
                _feedback = s.isEmpty ? null : s.first;
                _error = null;
              }),
            ),
            if (_feedback != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _feedback!.label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption,
                ),
              ),
            const SizedBox(height: 12),
            TextField(
              controller: _remarks,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'JE/SSE remarks',
                alignLabelWithHint: true,
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.failure,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            const Text(
              'The system takes this as the final feedback for reports and performance (Annex D §6).',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 12),
            GradientButton(
              label: 'Save final feedback',
              loading: saving,
              onPressed: _save,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
