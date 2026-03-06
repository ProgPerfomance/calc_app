class CryptoPriceSnapshot {
  const CryptoPriceSnapshot({
    required this.vsCurrency,
    required this.capturedAt,
    required this.prices,
  });

  final String vsCurrency;
  final DateTime capturedAt;
  final Map<String, double> prices;
}
