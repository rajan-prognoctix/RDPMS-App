import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/lookup_lists.dart';

/// Contract implemented in the data layer.
abstract class LookupsRepository {
  /// B01–B09 — every search list.
  Future<Either<Failure, LookupLists>> getLookups();
}
