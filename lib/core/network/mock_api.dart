import '../constants/app_constants.dart';

/// Used by every remote datasource.
///
/// - [AppConstants.useMockApi] is false: calls [api] and returns its result;
///   errors go up to the repository.
/// - [AppConstants.useMockApi] is true (backend not deployed): returns [mock]
///   without any network call. The placeholder `ApiEndpoints.baseUrl` is a
///   third-party host, so nothing (user ID, password, OTP, device key…) may
///   be sent to it (§2.5, §11.16).
///
/// Going live: set `useMockApi = false` and the real `baseUrl`. Nothing else
/// changes; the `mock()` data can then be deleted.
Future<T> callApi<T>({
  required Future<T> Function() api,
  required T Function() mock,
}) async {
  if (!AppConstants.useMockApi) return api();
  return mock();
}
