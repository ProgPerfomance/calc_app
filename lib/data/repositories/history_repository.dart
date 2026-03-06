import 'dart:convert';

import 'package:calc_app/domain/models/calculation_record.dart';
import 'package:hive/hive.dart';

class HistoryRepository {
  HistoryRepository(this._box);

  final Box<dynamic> _box;

  static const String _recordsKey = 'records';

  List<CalculationRecord> load() {
    final raw =
        _box.get(_recordsKey, defaultValue: <dynamic>[]) as List<dynamic>;
    final records = <CalculationRecord>[];

    for (final item in raw) {
      if (item is String) {
        final map = jsonDecode(item) as Map<String, dynamic>;
        records.add(CalculationRecord.fromJson(map));
      } else if (item is Map) {
        records.add(
          CalculationRecord.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }

    records.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return records;
  }

  Future<void> add(CalculationRecord record) async {
    final current =
        _box.get(_recordsKey, defaultValue: <dynamic>[]) as List<dynamic>;
    current.insert(0, jsonEncode(record.toJson()));
    await _box.put(_recordsKey, current);
  }

  Future<void> clear() async {
    await _box.put(_recordsKey, <dynamic>[]);
  }
}
