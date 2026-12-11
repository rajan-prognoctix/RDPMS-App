import 'package:connectivity_plus/connectivity_plus.dart';

/// Whether the phone has a network connection (Wi-Fi, mobile data,
/// Ethernet, VPN…). It checks the connection only, not that the server can
/// be reached: on Wi-Fi without internet this still says online, and the
/// API call then fails with its own error.
abstract class NetworkInfo {
  Future<bool> get isOnline;

  /// New value each time the connection changes.
  Stream<bool> get onStatusChanged;
}

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity connectivity;

  NetworkInfoImpl([Connectivity? connectivity])
    : connectivity = connectivity ?? Connectivity();

  static bool _online(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  @override
  Future<bool> get isOnline async =>
      _online(await connectivity.checkConnectivity());

  @override
  Stream<bool> get onStatusChanged =>
      connectivity.onConnectivityChanged.map(_online).distinct();
}
