import '../../domain/entities/server_utilisation.dart';

/// C02 — server utilisation in % (GET /system/utilisation). Must stay within
/// [limit] (§11.4).
class ServerUtilisationModel extends ServerUtilisation {
  const ServerUtilisationModel({
    required super.cpu,
    required super.ram,
    required super.storage,
    required super.limit,
  });

  factory ServerUtilisationModel.fromJson(Map<String, dynamic> json) {
    return ServerUtilisationModel(
      cpu: (json['cpu'] as num? ?? 0).toDouble(),
      ram: (json['ram'] as num? ?? 0).toDouble(),
      storage: (json['storage'] as num? ?? 0).toDouble(),
      limit: (json['limit'] as num? ?? 70).toDouble(),
    );
  }

  /// Mock reply, in the same shape as the API document.
  factory ServerUtilisationModel.mock() => ServerUtilisationModel.fromJson(const {
        'cpu': 42,
        'ram': 58,
        'storage': 35,
        'limit': 70,
      });
}
