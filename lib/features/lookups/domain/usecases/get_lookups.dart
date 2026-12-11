import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/lookup_lists.dart';
import '../repositories/lookups_repository.dart';

/// B01–B09 — loads the search lists a screen needs.
class GetLookups implements UseCase<LookupLists, Set<LookupKind>> {
  final LookupsRepository repository;
  GetLookups(this.repository);

  @override
  Future<Either<Failure, LookupLists>> call(Set<LookupKind> kinds) =>
      repository.getLookups(kinds);
}
