import 'package:calc_app/data/api/exchange_rate_api.dart';

class CurrencyRepository {
  CurrencyRepository(this._api);

  final ExchangeRateApi _api;

  final Map<String, _CachedRates> _cache = <String, _CachedRates>{};
  static const Duration _cacheDuration = Duration(hours: 3);

  Future<double> convert({
    required double amount,
    required String from,
    required String to,
  }) async {
    if (from.toUpperCase() == to.toUpperCase()) {
      return amount;
    }

    final rates = await _getRates(from.toUpperCase());
    final targetRate = rates[to.toUpperCase()];
    if (targetRate == null) {
      throw Exception('Валюта ${to.toUpperCase()} недоступна');
    }

    return amount * targetRate;
  }

  Future<Map<String, double>> _getRates(String base) async {
    final cached = _cache[base];
    if (cached != null &&
        DateTime.now().difference(cached.fetchedAt) <= _cacheDuration) {
      return cached.rates;
    }

    final snapshot = await _api.fetchLatest(base: base);
    final rates = <String, double>{base: 1, ...snapshot.rates};
    _cache[base] = _CachedRates(rates: rates, fetchedAt: snapshot.capturedAt);
    return rates;
  }
}

class _CachedRates {
  _CachedRates({required this.rates, required this.fetchedAt});

  final Map<String, double> rates;
  final DateTime fetchedAt;
}
