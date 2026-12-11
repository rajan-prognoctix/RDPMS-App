import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/services/network_info.dart';

part 'connectivity_event.dart';
part 'connectivity_state.dart';

/// App-wide internet status: drives the "No internet connection" banner and
/// reloads the open pages when the connection comes back
/// (see `OfflineBanner`, `ReloadWhenOnline`).
class ConnectivityBloc extends Bloc<ConnectivityEvent, ConnectivityState> {
  final NetworkInfo networkInfo;
  StreamSubscription<bool>? _subscription;

  ConnectivityBloc({required this.networkInfo})
    : super(const ConnectivityState()) {
    on<ConnectivityStarted>(_onStarted);
    on<_ConnectivityChanged>(_onChanged);
  }

  Future<void> _onStarted(
    ConnectivityStarted event,
    Emitter<ConnectivityState> emit,
  ) async {
    await _subscription?.cancel();
    _subscription = networkInfo.onStatusChanged.listen(
      (online) => add(_ConnectivityChanged(online)),
    );
    final online = await networkInfo.isOnline;
    emit(state.copyWith(status: BlocStatus.success, isOnline: online));
  }

  void _onChanged(_ConnectivityChanged event, Emitter<ConnectivityState> emit) {
    emit(state.copyWith(status: BlocStatus.success, isOnline: event.isOnline));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
