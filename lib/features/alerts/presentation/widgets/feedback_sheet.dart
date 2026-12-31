import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/lookups/lookups.dart';
import '../../../../core/mock/mock_models.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../domain/entities/alert_requests.dart';

/// Sends the feedback (D04) by adding the bloc's feedback event.
typedef FeedbackSubmit = void Function(FeedbackRequest request);

/// Alert feedback (Annex D §6–7): T / PT / F / M + remarks + rectification date & time.
/// PT shows a dropdown of all causes for the asset type. Returns true when submitted.
///
/// [bloc] is the screen's Bloc (Alert Live or Alert detail): [onSubmit] adds
/// its feedback event, and [status] / [error] read the feedback result from
/// its state. The sheet closes on success and shows the error on failure.
Future<bool> showFeedbackSheet<B extends StateStreamableSource<S>, S>(
  BuildContext context,
  RdpmsAlert alert, {
  AlertFeedback? initial,
  required B bloc,
  required BlocStatus Function(S state) status,
  required String? Function(S state) error,
  required FeedbackSubmit onSubmit,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => BlocProvider<B>.value(
      value: bloc,
      child: _FeedbackSheet<B, S>(
        alert: alert,
        initial: initial,
        status: status,
        error: error,
        onSubmit: onSubmit,
      ),
    ),
  );
  return result ?? false;
}

class _FeedbackSheet<B extends StateStreamableSource<S>, S> extends StatefulWidget {
  final RdpmsAlert alert;
  final AlertFeedback? initial;
  final BlocStatus Function(S state) status;
  final String? Function(S state) error;
  final FeedbackSubmit onSubmit;
  const _FeedbackSheet({
    required this.alert,
    this.initial,
    required this.status,
    required this.error,
    required this.onSubmit,
  });

  @override
  State<_FeedbackSheet<B, S>> createState() => _FeedbackSheetState<B, S>();
}

class _FeedbackSheetState<B extends StateStreamableSource<S>, S>
    extends State<_FeedbackSheet<B, S>> {
  late AlertFeedback? _feedback = widget.initial;
  String? _actualCause;

  /// Optional; starts at the time RDPMS found, if any.
  late DateTime? _rectification = widget.alert.rectification;
  final _remarks = TextEditingController();
  String? _error;

  /// Feedback code of the last submit, for the success message.
  AlertFeedback? _sent;

  @override
  void dispose() {
    _remarks.dispose();
    super.dispose();
  }

  /// Not asked for F: nothing was put right (D04).
  bool get _asksRectification =>
      _feedback != null && _feedback != AlertFeedback.f;

  Future<void> _pickRectification() async {
    final start = _rectification ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: widget.alert.incidence,
      lastDate: DateTime.now(),
      initialDate: start,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(start));
    if (time == null) return;
    setState(() => _rectification = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  void _submit() {
    if (_feedback == null) return setState(() => _error = 'Select feedback T / PT / F / M');
    if (_feedback == AlertFeedback.pt && _actualCause == null) {
      return setState(() => _error = 'Select the actual cause found at site');
    }
    if (_remarks.text.trim().isEmpty) return setState(() => _error = 'Remarks are required');

    final rectifiedAt = _asksRectification ? _rectification : null;
    if (rectifiedAt != null) {
      // The same minute as the incidence is allowed.
      final i = widget.alert.incidence;
      if (rectifiedAt.isBefore(DateTime(i.year, i.month, i.day, i.hour, i.minute))) {
        return setState(() => _error = 'Rectification cannot be before the incidence time');
      }
      if (rectifiedAt.isAfter(DateTime.now())) {
        return setState(() => _error = 'Rectification cannot be in the future');
      }
    }

    final feedback = _feedback!;
    setState(() {
      _sent = feedback;
      _error = null;
    });
    widget.onSubmit(FeedbackRequest(
      feedback: feedback.code,
      causeCode: feedback == AlertFeedback.pt ? _actualCause : null,
      remarks: _remarks.text.trim(),
      rectifiedAt: rectifiedAt,
    ));
  }

  /// Result of the submit, from the bloc state.
  void _onResult(BuildContext context, S state) {
    final status = widget.status(state);
    if (status.isFailure) {
      setState(() => _error = widget.error(state));
    } else if (status.isSuccess && _sent != null) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context, true);
      messenger.showSnackBar(
        SnackBar(content: Text('Feedback "${_sent!.code}" submitted for ${widget.alert.assetNumberCode}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<B, S>(
      listenWhen: (prev, curr) => widget.status(prev) != widget.status(curr),
      listener: _onResult,
      builder: (context, state) => _content(context, sending: widget.status(state).isLoading),
    );
  }

  Widget _content(BuildContext context, {required bool sending}) {
    final causes = Lookups.causesByAssetType[widget.alert.assetTypeCode] ?? [widget.alert.causeCode];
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
            Text('Feedback – ${widget.alert.sc} ${widget.alert.assetNumberCode}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            Text('${widget.alert.type.code} · ${widget.alert.causeCode}',
                style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 16),
            SegmentedButton<AlertFeedback>(
              segments: AlertFeedback.values
                  .map((f) => ButtonSegment(value: f, label: Text(f.code), tooltip: f.label))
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
                child: Text(_feedback!.label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
              ),
            if (_feedback == AlertFeedback.pt) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _actualCause,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Actual cause found at site'),
                items: causes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _actualCause = v),
              ),
            ],
            const SizedBox(height: 12),
            if (_asksRectification) ...[
              OutlinedButton.icon(
                onPressed: _pickRectification,
                icon: const Icon(Icons.event_available),
                label: Text(
                  _rectification == null
                      ? 'Rectification date & time (optional)'
                      : 'Rectification: ${DateFormats.dateTime(_rectification!)}',
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _remarks,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Remarks', alignLabelWithHint: true),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 8),
            const Text(
              'Feedback cannot be changed by the maintainer after submission. JE/SSE can modify it with remarks.',
              style: TextStyle(fontSize: 11, color: Colors.black45),
            ),
            const SizedBox(height: 12),
            GradientButton(label: 'Submit feedback', loading: sending, onPressed: _submit),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
