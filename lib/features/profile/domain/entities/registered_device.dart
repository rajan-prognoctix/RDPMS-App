import 'package:equatable/equatable.dart';

enum DeviceKind {
  mobile('Mobile'),
  desktop('Desktop');

  const DeviceKind(this.label);
  final String label;
}

/// A device bound to the user's account (§11.7 device binding, §11.8: one
/// mobile and one desktop per user). Shown under "My devices" (design W23).
/// Comes from the backend; hard-coded until that API is connected.
class RegisteredDevice extends Equatable {
  final DeviceKind kind;

  /// Operating system, e.g. "Android", "iOS", "Windows".
  final String platform;

  /// "RDPMS app" for mobile, the browser name for desktop.
  final String client;

  final DateTime registeredOn;

  /// True for the device this app is running on.
  final bool isThisDevice;

  const RegisteredDevice({
    required this.kind,
    required this.platform,
    required this.client,
    required this.registeredOn,
    this.isThisDevice = false,
  });

  @override
  List<Object?> get props => [
        kind,
        platform,
        client,
        registeredOn,
        isThisDevice,
      ];
}
