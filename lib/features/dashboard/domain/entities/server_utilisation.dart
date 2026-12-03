import 'package:equatable/equatable.dart';

/// C02 — server utilisation in %. Must stay within [limit] (§11.4).
class ServerUtilisation extends Equatable {
  final double cpu;
  final double ram;
  final double storage;
  final double limit;

  const ServerUtilisation({
    required this.cpu,
    required this.ram,
    required this.storage,
    required this.limit,
  });

  @override
  List<Object?> get props => [cpu, ram, storage, limit];
}
