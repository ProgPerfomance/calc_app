class ExchangeRateSnapshot {
  const ExchangeRateSnapshot({
    required this.base,
    required this.capturedAt,
    required this.rates,
  });

  final String base;
  final DateTime capturedAt;
  final Map<String, double> rates;
}
