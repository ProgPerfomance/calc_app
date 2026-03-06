import 'dart:convert';

import 'package:calc_app/domain/models/exchange_rate_snapshot.dart';
import 'package:http/http.dart' as http;

class ExchangeRateApi {
  ExchangeRateApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<ExchangeRateSnapshot> fetchLatest({String base = 'USD'}) async {
    final uri = Uri.parse(
      'https://open.er-api.com/v6/latest/${base.toUpperCase()}',
    );
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Ошибка получения курсов валют');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final ratesRaw = Map<String, dynamic>.from(
      json['rates'] as Map? ?? <String, dynamic>{},
    );
    final rates = <String, double>{};

    for (final entry in ratesRaw.entries) {
      final value = entry.value;
      if (value is num) {
        rates[entry.key.toUpperCase()] = value.toDouble();
      }
    }

    if (rates.isEmpty) {
      throw Exception('Курсы валют недоступны');
    }

    return ExchangeRateSnapshot(
      base: (json['base_code'] ?? base).toString().toUpperCase(),
      capturedAt: DateTime.now(),
      rates: rates,
    );
  }
}
