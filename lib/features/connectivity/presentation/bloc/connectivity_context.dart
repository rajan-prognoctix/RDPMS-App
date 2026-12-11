import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'connectivity_bloc.dart';

extension ConnectivityContext on BuildContext {
  /// True while the phone has a connection; rebuilds when it changes.
  /// Actions that need the server (Ack, feedback, maintenance mode) are
  /// disabled while this is false.
  bool watchIsOnline() => select((ConnectivityBloc b) => b.state.isOnline);
}
