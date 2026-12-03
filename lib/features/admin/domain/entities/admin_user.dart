import 'package:equatable/equatable.dart';

import '../../../../core/auth/user_role.dart';

/// Account state shown on the Admin user list (M20, API L01 `status`).
enum UserStatus {
  /// Created by Admin; temporary password not changed yet (first sign-in, A11).
  notActivated('First sign-in pending'),

  /// Signed in and mobile linked (§11.7).
  active('Active'),

  /// A new mobile / desktop waits for admin approval (L03).
  devicePending('Device pending'),

  /// Locked after 5 wrong passwords; an admin can unlock it.
  locked('Locked'),

  /// Can't sign in until an admin enables the account again.
  disabled('Disabled');

  const UserStatus(this.label);
  final String label;
}

/// A user managed on the Admin page (§11.6 assign users, §11.7 authorised
/// mobile + device, §11.8 one account per mobile no / email id).
///
/// Which location fields are set depends on [role]:
/// - Head Quarter: [zc]
/// - Division: [zc] + [dc]
/// - Station: [zc] + [dc] + [sc]
/// - Guest: [zc] + [dc] (area they may monitor) + [organisation], optional [validUntil]
class AdminUser extends Equatable {
  final String userId;
  final String name;
  final UserRole role;
  final String designation;

  /// Authorised mobile number (§11.7) — also the account identity (§11.8).
  final String mobile;

  /// Empty when the user has no email.
  final String email;

  final String zc;
  final String? dc;
  final String? sc;

  final UserStatus status;

  /// True once the user's mobile device is linked/approved (§11.7). Kept while
  /// the account is disabled, so enabling it restores the right status.
  final bool deviceLinked;

  /// A desktop is registered for the user (one desktop per user, §11.8).
  final bool desktopRegistered;

  /// Linked phone as the server describes it, e.g. "Android · ...41AF".
  final String? mobileDevice;

  /// Last successful sign-in; null if the user never signed in.
  final DateTime? lastSignIn;

  /// Station / Division users nominated by the Zonal Railway to enter actual
  /// failures on the Performance page (Annex E §12).
  final bool nominatedForFailureEntry;

  /// Guest only: organisation the guest belongs to (e.g. RDSO, vendor).
  final String? organisation;

  /// Guest only: last day of access; null = no end date.
  final DateTime? validUntil;

  const AdminUser({
    required this.userId,
    required this.name,
    required this.role,
    required this.designation,
    required this.mobile,
    required this.email,
    required this.zc,
    this.dc,
    this.sc,
    this.status = UserStatus.notActivated,
    this.deviceLinked = false,
    this.desktopRegistered = false,
    this.mobileDevice,
    this.lastSignIn,
    this.nominatedForFailureEntry = false,
    this.organisation,
    this.validUntil,
  });

  /// "NCR", "NCR / PYRJ" or "NCR / PYRJ / PRYJ".
  String get jurisdiction => [zc, dc, sc].whereType<String>().join(' / ');

  /// Lowest location code, as shown on the user card (e.g. "PRYJ").
  String get location => sc ?? dc ?? zc;

  bool get isDisabled => status == UserStatus.disabled;

  bool get isLocked => status == UserStatus.locked;

  /// Status to return to when the account is enabled again.
  UserStatus get enabledStatus {
    if (deviceLinked) return UserStatus.active;
    return lastSignIn == null ? UserStatus.notActivated : UserStatus.devicePending;
  }

  /// [clearMobileDevice] removes the linked phone (device reset).
  AdminUser copyWith({
    UserStatus? status,
    bool? deviceLinked,
    String? mobileDevice,
    bool clearMobileDevice = false,
  }) =>
      AdminUser(
        userId: userId,
        name: name,
        role: role,
        designation: designation,
        mobile: mobile,
        email: email,
        zc: zc,
        dc: dc,
        sc: sc,
        status: status ?? this.status,
        deviceLinked: deviceLinked ?? this.deviceLinked,
        desktopRegistered: desktopRegistered,
        mobileDevice: clearMobileDevice ? null : (mobileDevice ?? this.mobileDevice),
        lastSignIn: lastSignIn,
        nominatedForFailureEntry: nominatedForFailureEntry,
        organisation: organisation,
        validUntil: validUntil,
      );

  @override
  List<Object?> get props => [
        userId,
        name,
        role,
        designation,
        mobile,
        email,
        zc,
        dc,
        sc,
        status,
        deviceLinked,
        desktopRegistered,
        mobileDevice,
        lastSignIn,
        nominatedForFailureEntry,
        organisation,
        validUntil,
      ];
}
