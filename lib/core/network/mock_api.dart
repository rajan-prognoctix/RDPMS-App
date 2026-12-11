import '../constants/app_constants.dart';
import 'api_logger.dart';

/// Used by every remote datasource.
///
/// - [AppConstants.useMockApi] is false: calls [api] and returns its result;
///   errors go up to the repository. `ApiClient` logs the real call.
/// - [AppConstants.useMockApi] is true (backend not deployed): nothing is
///   sent. The placeholder `ApiEndpoints.baseUrl` is a third-party host, so
///   nothing (user ID, password, OTP, device key…) may be sent to it
///   (§2.5, §11.16). The call is logged, waits [AppConstants.mockApiDelay]
///   like a real server (so the loader is visible), and returns [mock].
///
/// Going live: set `useMockApi = false` and the real `baseUrl`. Nothing else
/// changes; the `mock()` data can then be deleted.
Future<T> callApi<T>({
  required Future<T> Function() api,
  required T Function() mock,
}) async {
  // Real backend: ApiClient sends the call and logs it.
  if (!AppConstants.useMockApi) return api();

  // Step 1: run [api] only to learn which call it would make. In mock mode
  // ApiClient doesn't send it; it throws a [MockRequest] with the details.
  // An endpoint already in `ApiEndpoints.live` is sent for real: its reply
  // (or error) is the result and the mock is not used.
  final MockRequest request;
  try {
    return await api();
  } on MockRequest catch (r) {
    request = r;
  }
  final method = request.method;
  final url = request.url;

  // Step 2: wait like a real server, so the screen shows its loader.
  await Future<void>.delayed(AppConstants.mockApiDelay);

  // Step 3: build the mock reply and log the call with it (or with the
  // error it throws, e.g. "Invalid User ID or password").
  try {
    final response = mock();
    ApiLogger.log(
      method: method,
      url: url,
      request: request.body,
      response: response,
      statusCode: 200,
      mock: true,
    );
    return response;
  } catch (e) {
    ApiLogger.log(method: method, url: url, request: request.body, error: e, mock: true);
    rethrow;
  }
}

/// Thrown by `ApiClient` in mock mode instead of sending a request: tells
/// [callApi] which call the datasource would have made.
class MockRequest implements Exception {
  final String method;
  final String url;
  final Object? body;

  const MockRequest({required this.method, required this.url, this.body});

  @override
  String toString() => 'MockRequest($method $url)';
}
