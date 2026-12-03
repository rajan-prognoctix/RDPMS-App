import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/lookup_lists.dart';
import '../repositories/lookups_repository.dart';

/// B01–B09 — loads every search list.
class GetLookups implements UseCase<LookupLists, NoParams> {
  final LookupsRepository repository;
  GetLookups(this.repository);

  @override
  Future<Either<Failure, LookupLists>> call(NoParams params) => repository.getLookups();
}
