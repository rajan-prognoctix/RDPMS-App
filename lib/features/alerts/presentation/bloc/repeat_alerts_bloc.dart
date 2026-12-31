import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/repeat_alert.dart';
import '../../domain/usecases/alerts_usecases.dart';

part 'repeat_alerts_event.dart';
part 'repeat_alerts_state.dart';

/// Repeat alerts: D11 for the searched filter.
class RepeatAlertsBloc extends Bloc<RepeatAlertsEvent, RepeatAlertsState> {
  final GetRepeatAlerts getRepeatAlerts;

  RepeatAlertsBloc({required this.getRepeatAlerts}) : super(const RepeatAlertsState()) {
    on<RepeatAlertsRequested>(_onRequested);
  }

  Future<void> _onRequested(
    RepeatAlertsRequested event,
    Emitter<RepeatAlertsState> emit,
  ) async {
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));
    final result = await getRepeatAlerts(event.request);
    emit(RepeatAlertsState(
      status: result.isRight() ? BlocStatus.success : BlocStatus.failure,
      alerts: result.toNullable(),
      error: result.getLeft().toNullable()?.message,
    ));
  }
}
