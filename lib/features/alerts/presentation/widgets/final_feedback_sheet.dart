import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/lookups/lookups.dart';
import '../../../../core/mock/mock_models.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../domain/entities/alert_requests.dart';

/// Sends the final feedback (D09) or the change of feedback (D10) by adding the
/// bloc's event.
typedef FinalFeedbackSave = void Function(ReviewRequest request);

/// JE/SSE final feedback on a PT / F alert (Annex D §6.1–6.2, §7): the
/// reviewer picks the final T / PT / F / M after reading the maintainer's and
/// the vendor's remarks, and adds their own remarks. The system takes this as
/// the final feedback. [alert] carries the maintainer's feedback and remarks,
/// which the reviewer may correct (§7). Returns true when saved. [status] and
/// [error] read the result from [bloc]'s state: the sheet closes on success and
/// shows the error on failure.
Future<bool> showFinalFeedbackSheet<B extends StateStreamableSource<S>, S>(
  BuildContext context,
  RdpmsAlert alert, {
  required B bloc,
  required BlocStatus Function(S state) status,
  required String? Function(S state) error,
  required FinalFeedbackSave onSave,
  String title = 'Final feedback',
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => BlocProvider<B>.value(
      value: bloc,
      child: _FinalFeedbackSheet<B, S>(
        alert: alert,
        title: title,
        status: status,
        error: error,
        onSave: onSave,
      ),
    ),
  );
  return result ?? false;
}

class _FinalFeedbackSheet<B extends StateStreamableSource<S>, S>
    extends StatefulWidget {
  final RdpmsAlert alert;
  final String title;
  final BlocStatus Function(S state) status;
  final String? Function(S state) error;
  final FinalFeedbackSave onSave;

  const _FinalFeedbackSheet({
    required this.alert,
    required this.title,
    required this.status,
    required this.error,
    required this.onSave,
  });

  @override
  State<_FinalFeedbackSheet<B, S>> createState() =>
      _FinalFeedbackSheetState<B, S>();
}

class _FinalFeedbackSheetState<B extends StateStreamableSource<S>, S>
    extends State<_FinalFeedbackSheet<B, S>> {
  // Starts at the maintainer's feedback; the reviewer may keep or change it.
  late AlertFeedback? _feedback = widget.alert.feedback;
  final _remarks = TextEditingController();
  late final _maintainerRemarks = TextEditingController(
    text: widget.alert.remarks,
  );

  /// Causes of the asset type, for PT.
  late final List<String> _causes =
      Lookups.causesByAssetType[widget.alert.assetTypeCode] ??
      [widget.alert.causeCode];
  String? _cause;
  String? _error;

  /// Feedback of the last save, for the success message.
  AlertFeedback? _sent;

  @override
  void dispose() {
    _remarks.dispose();
    _maintainerRemarks.dispose();
    super.dispose();
  }

  void _save() {
    if (_feedback == null) {
      return setState(
        () => _error = 'Select the final feedback T / PT / F / M',
      );
    }
    if (_feedback == AlertFeedback.pt && _cause == null) {
      return setState(() => _error = 'Select the cause for Partially True');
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
    // Sent only when corrected.
    final corrected = _maintainerRemarks.text.trim();
    final changed =
        corrected.isNotEmpty &&
        corrected != (widget.alert.remarks ?? '').trim();
    widget.onSave(
      ReviewRequest(
        feedback: feedback.code,
        remarks: _remarks.text.trim(),
        causeCode: feedback == AlertFeedback.pt ? _cause : null,
        maintainerRemarks: changed ? corrected : null,
      ),
    );
  }

  /// Result of the save, from the bloc state.
  void _onResult(BuildContext context, S state) {
    final status = widget.status(state);
    if (status.isFailure) {
      setState(() => _error = widget.error(state));
    } else if (status.isSuccess && _sent != null) {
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
    return BlocConsumer<B, S>(
      listenWhen: (prev, curr) => widget.status(prev) != widget.status(curr),
      listener: _onResult,
      builder: (context, state) =>
          _content(context, saving: widget.status(state).isLoading),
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
              '${widget.title} – ${a.sc} ${a.assetNumberCode}',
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
              'Feedback now: ${a.feedback?.code ?? '-'}. Keep it or change it.',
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
            if (_feedback == AlertFeedback.pt) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _cause,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Cause (needed for PT)',
                ),
                items: [
                  for (final c in _causes)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (v) => setState(() => _cause = v),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _maintainerRemarks,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Maintainer remarks (correct if needed)',
                alignLabelWithHint: true,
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
