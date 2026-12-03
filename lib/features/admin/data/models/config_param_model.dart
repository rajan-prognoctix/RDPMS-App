import '../../domain/entities/config_setting.dart';

/// L04 — one configurable parameter (GET / PUT /admin/config):
/// `{ key, name, value, unit, min, max, rdso }`.
///
/// The app shows the 23 Annex D §17 rows, most of them with one value per
/// asset type or hierarchy level. Each of those values is one ConfigParam;
/// three extra optional fields (not in the API document) say where it
/// belongs: `row` (§17 row number), `scope` ("Asset type wise" / "Asset wise"
/// / "All") and `column` (e.g. "PM", "JE/SE"). Without them every parameter is
/// shown as its own row.
///
/// `value`: a number, `null` = not set yet (left to the Zonal Railway), or
/// [noTimeLimit] = "No time limit" (Annex D §17).
class ConfigParamModel {
  /// Value text for "No time limit", in GET replies and PUT bodies.
  static const noTimeLimit = 'NO_TIME_LIMIT';

  final String key;
  final String name;
  final ConfigValue value;
  final String unit;
  final num? min;
  final num? max;
  final String rdso;
  final int? row;
  final String? scope;
  final String? column;

  const ConfigParamModel({
    required this.key,
    required this.name,
    required this.value,
    required this.unit,
    this.min,
    this.max,
    required this.rdso,
    this.row,
    this.scope,
    this.column,
  });

  factory ConfigParamModel.fromJson(Map<String, dynamic> json) {
    return ConfigParamModel(
      key: json['key'] ?? '',
      name: json['name'] ?? '',
      value: _valueFromJson(json['value']),
      unit: json['unit'] ?? '',
      min: json['min'],
      max: json['max'],
      rdso: json['rdso'] ?? '',
      row: json['row'],
      scope: json['scope'],
      column: json['column'],
    );
  }

  /// Reads the L04 list.
  static List<ConfigParamModel> listFromJson(dynamic data) =>
      (data as List).map((e) => ConfigParamModel.fromJson(e)).toList();

  static ConfigValue _valueFromJson(Object? v) {
    if (v == noTimeLimit) return const ConfigValue.noTimeLimit();
    if (v is num) return ConfigValue(v.toDouble());
    return const ConfigValue.notSet();
  }

  /// JSON value of [v] for the PUT body.
  static Object? valueToJson(ConfigValue v) {
    if (v.noTimeLimit) return noTimeLimit;
    final a = v.amount;
    if (a == null) return null;
    return a == a.roundToDouble() ? a.toInt() : a;
  }

  /// Groups the flat API list into §17 rows, in the order received.
  static List<ConfigSetting> toSettings(List<ConfigParamModel> params) {
    // Group by `row`; a parameter without `row` is a row of its own.
    final groups = <Object, List<ConfigParamModel>>{};
    for (final p in params) {
      groups.putIfAbsent(p.row ?? p.key, () => []).add(p);
    }
    final list = groups.values.toList();
    return [
      for (var i = 0; i < list.length; i++) _toSetting(list[i].first.row ?? i + 1, list[i]),
    ];
  }

  static ConfigSetting _toSetting(int number, List<ConfigParamModel> params) {
    final first = params.first;
    String columnOf(ConfigParamModel p) => p.column ?? (params.length == 1 ? 'Value' : p.key);
    return ConfigSetting(
      number: number,
      title: first.name,
      scope: first.scope ?? 'All',
      unit: first.unit,
      source: first.rdso,
      keys: [for (final p in params) columnOf(p)],
      values: {for (final p in params) columnOf(p): p.value},
      apiKeys: {for (final p in params) columnOf(p): p.key},
    );
  }

  /// PUT body for one edited §17 row: `{ key: value, ... }`.
  static Map<String, dynamic> changesOf(ConfigSetting setting) => {
        for (final column in setting.keys)
          if (setting.apiKeys[column] != null)
            setting.apiKeys[column]!: valueToJson(setting.valueOf(column)),
      };

  // ---------------------------------------------------------------------------
  // Mock
  // ---------------------------------------------------------------------------

  static const _assetTypes = ['PM', 'LC', 'IPS', 'Signal', 'TC/AC'];
  static const _levels = ['JE/SE', 'SSE', 'ASTE/DSTE', 'Higher officer'];

  /// Indicative values of Annex D §17 ("Zonal Railway may decide the
  /// durations"); null = not set yet.
  /// (row, key, name, scope, unit, rdso, columns, values)
  static const _mockRows = <(int, String, String, String, String, String, List<String>, List<Object?>)>[
    (1, 'maintReminder', 'Repeat alert advising maintainer staff that maintenance mode is active', 'Asset type wise', 'min', 'Annex D §5', _assetTypes, [60, null, null, 45, 60]),
    (2, 'failFeedbackMaintainer', 'Failure alert feedback duration by Maintainer', 'Asset type wise', 'h', 'Annex D §6 ("*")', _assetTypes, [null, null, null, null, null]),
    (3, 'predFeedbackMaintainer', 'Predictive alert feedback duration by Maintainer', 'Asset type wise', 'h', 'Annex D §6 ("*")', _assetTypes, [null, null, null, null, null]),
    (4, 'failVendorComment', 'Failure alert comment duration by Vendor after PT/F feedback by Maintainer', 'Asset type wise', 'h', 'Annex D §6.1', _assetTypes, [null, null, null, null, null]),
    (5, 'predVendorComment', 'Predictive alert comment duration by Vendor after PT/F feedback by Maintainer', 'Asset type wise', 'h', 'Annex D §6.2', _assetTypes, [null, null, null, null, null]),
    (6, 'failReviewJeSse', 'Failure alert feedback modification duration by JE/SSE after Vendor comment on PT/F', 'Asset type wise', 'h', 'Annex D §6.1', _assetTypes, [null, null, null, null, null]),
    (7, 'predReviewJeSse', 'Predictive alert feedback modification duration by JE/SSE after Vendor comment on PT/F', 'Asset type wise', 'h', 'Annex D §6.2', _assetTypes, [null, null, null, null, null]),
    (8, 'failFirstPush', 'Delay before the first Failure alert is pushed to higher hierarchy', 'Asset wise', 'min', 'Annex D §13.3', _levels, [30, 60, 120, null]),
    (9, 'predFirstPush', 'Delay before the first Predictive alert is pushed to higher hierarchy', 'Asset wise', 'min', 'Annex D §13.3', _levels, [30, 60, 120, null]),
    (10, 'repeatFailMaintainer', 'Repeat Failure alert frequency to Maintainer', 'Asset type wise', 'h', 'Annex D §13.2', _assetTypes, [2, 2, 1, 3, 3]),
    (11, 'repeatFailJeSe', 'Repeat Failure alert frequency to JE/SE', 'Asset type wise', 'h', 'Annex D §13.3', _assetTypes, [3, 3, 1, 4, 4]),
    (12, 'repeatFailSse', 'Repeat Failure alert frequency to SSE', 'Asset type wise', 'h', 'Annex D §13.3', _assetTypes, [6, 6, 1, 8, 8]),
    (13, 'repeatFailAsteDste', 'Repeat Failure alert frequency to ASTE/DSTE', 'Asset type wise', 'h', 'Annex D §13.3', _assetTypes, [9, 9, 2, 12, 12]),
    (14, 'repeatFailHigher', 'Repeat Failure alert frequency to higher Officer', 'Asset type wise', 'h', 'Annex D §17', _assetTypes, [null, null, null, null, null]),
    (15, 'repeatPredMaintainer', 'Repeat Predictive alert frequency to Maintainer', 'Asset type wise', 'h', 'Annex D §13.2', _assetTypes, [12, 12, 12, 12, 12]),
    (16, 'repeatPredJeSe', 'Repeat Predictive alert frequency to JE/SE', 'Asset type wise', 'h', 'Annex D §13.3', _assetTypes, [18, 18, 18, 18, 18]),
    (17, 'repeatPredSse', 'Repeat Predictive alert frequency to SSE', 'Asset type wise', 'h', 'Annex D §13.3', _assetTypes, [24, 24, 24, 24, 24]),
    (18, 'repeatPredAsteDste', 'Repeat Predictive alert frequency to ASTE/DSTE', 'Asset type wise', 'h', 'Annex D §13.3', _assetTypes, [36, 36, 36, 36, 36]),
    (19, 'repeatPredHigher', 'Repeat Predictive alert frequency to higher Officer', 'Asset type wise', 'h', 'Annex D §17', _assetTypes, [null, null, null, null, null]),
    (20, 'avgDays', 'Number of days for the average operating parameter value', 'All', 'days', 'Annex A, Annex C', ['Value'], [15]),
    (21, 'timeSyncDays', 'Time sync data packet sending frequency', 'All', 'days', 'Annex B ¶1.1.3', ['Value'], [7]),
    (22, 'infoRequestDays', 'Information request data packet sending frequency', 'All', 'days', 'Annex B ¶1.1.5', ['Value'], [30]),
    (23, 'imageRequestDays', 'Image request data packet sending frequency', 'All', 'days', 'Annex B ¶1.1.6', ['Value'], [7]),
  ];

  static const _maxByUnit = {'min': 1440, 'h': 168, 'days': 365};

  /// API key of one value, e.g. "repeatFailMaintainer.TCAC".
  static String _mockKey(String base, String column, int columns) =>
      columns == 1 ? base : '$base.${column.replaceAll(RegExp(r'[^A-Za-z0-9]'), '')}';

  /// Mock reply of GET /admin/config, in the same shape as the API document.
  /// [changes] (a PUT body) are applied first, so the PUT mock can echo them.
  static List<ConfigParamModel> mock([Map<String, dynamic> changes = const {}]) {
    final json = <Map<String, dynamic>>[
      for (final (row, base, name, scope, unit, rdso, columns, values) in _mockRows)
        for (var i = 0; i < columns.length; i++)
          {
            'key': _mockKey(base, columns[i], columns.length),
            'name': name,
            'value': values[i],
            'unit': unit,
            'min': 1,
            'max': _maxByUnit[unit],
            'rdso': rdso,
            'row': row,
            'scope': scope,
            'column': columns[i],
          },
    ];
    for (final item in json) {
      if (changes.containsKey(item['key'])) item['value'] = changes[item['key']];
    }
    return listFromJson(json);
  }
}
