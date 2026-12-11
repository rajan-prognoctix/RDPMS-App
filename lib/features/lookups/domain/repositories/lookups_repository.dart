import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/lookup_lists.dart';

/// Contract implemented in the data layer.
abstract class LookupsRepository {
  /// Loads only the [kinds] search lists (B01–B09); the others stay empty.
  Future<Either<Failure, LookupLists>> getLookups(Set<LookupKind> kinds);
}
