import 'package:fpdart/fpdart.dart';

import '../error/error_messages.dart';
import '../error/exceptions.dart';
import '../error/failures.dart';

/// Used by every repository: runs a datasource call and turns any error into
/// a [Failure], so the UI always gets `Either<Failure, T>` and never hangs.
Future<Either<Failure, T>> apiCall<T>(Future<T> Function() call) async {
  try {
    return right(await call());
  } on ServerException catch (e) {
    return left(ServerFailure(e.message));
  } on NetworkException catch (e) {
    return left(NetworkFailure(e.message));
  } on FormatException catch (e) {
    return left(ServerFailure(ErrorMessages.pick(
      'Unexpected response from server: ${e.message}',
      ErrorMessages.unexpectedResponse,
    )));
  } on TypeError catch (e) {
    // Response JSON didn't match the expected model.
    return left(ServerFailure(ErrorMessages.pick(
      'Unexpected response from server: $e',
      ErrorMessages.unexpectedResponse,
    )));
  } on Exception catch (e) {
    return left(ServerFailure(ErrorMessages.pick(e.toString(), ErrorMessages.server)));
  }
}
