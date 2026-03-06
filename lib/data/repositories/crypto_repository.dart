import 'package:calc_app/data/api/coin_gecko_api.dart';
import 'package:calc_app/domain/models/crypto_asset.dart';
import 'package:calc_app/domain/models/crypto_chart_point.dart';

class CryptoRepository {
  CryptoRepository(this._api);

  final CoinGeckoApi _api;

  static const Map<String, String> supportedCoins = <String, String>{
    'BTC': 'bitcoin',
    'ETH': 'ethereum',
    'USDT': 'tether',
    'BNB': 'binancecoin',
    'SOL': 'solana',
    'XRP': 'ripple',
  };

  final Map<String, _CachedCryptoRates> _cache = <String, _CachedCryptoRates>{};
  final Map<String, _CachedAssets> _assetCache = <String, _CachedAssets>{};
  final Map<String, _CachedChart> _chartCache = <String, _CachedChart>{};

  static const Duration _cacheDuration = Duration(minutes: 15);

  Future<double> convertCryptoToFiat({
    required double amount,
    required String coinSymbol,
    required String fiatCurrency,
  }) async {
    final coinId = supportedCoins[coinSymbol.toUpperCase()];
    if (coinId == null) {
      throw Exception('Монета $coinSymbol недоступна');
    }

    final prices = await _getPrices(fiatCurrency.toUpperCase());
    final price = prices[coinId];
    if (price == null) {
      throw Exception('Курс для $coinSymbol недоступен');
    }

    return amount * price;
  }

  Future<double> convertFiatToCrypto({
    required double amount,
    required String coinSymbol,
    required String fiatCurrency,
  }) async {
    final coinId = supportedCoins[coinSymbol.toUpperCase()];
    if (coinId == null) {
      throw Exception('Монета $coinSymbol недоступна');
    }

    final prices = await _getPrices(fiatCurrency.toUpperCase());
    final price = prices[coinId];
    if (price == null || price == 0) {
      throw Exception('Курс для $coinSymbol недоступен');
    }

    return amount / price;
  }

  Future<List<CryptoAsset>> getAssets({String fiatCurrency = 'USD'}) async {
    final fiat = fiatCurrency.toUpperCase();
    final cached = _assetCache[fiat];
    if (cached != null &&
        DateTime.now().difference(cached.fetchedAt) <= _cacheDuration) {
      return cached.assets;
    }

    final assets = await _api.fetchAssets(
      coinIds: supportedCoins.values.toList(),
      vsCurrency: fiat.toLowerCase(),
    );

    _assetCache[fiat] = _CachedAssets(
      assets: assets,
      fetchedAt: DateTime.now(),
    );
    return assets;
  }

  Future<List<CryptoChartPoint>> getChart({
    required String coinSymbol,
    required String fiatCurrency,
    int days = 30,
  }) async {
    final coinId = supportedCoins[coinSymbol.toUpperCase()];
    if (coinId == null) {
      throw Exception('Монета $coinSymbol недоступна');
    }

    final fiat = fiatCurrency.toUpperCase();
    final key = '${coinId}_${fiat}_$days';
    final cached = _chartCache[key];

    if (cached != null &&
        DateTime.now().difference(cached.fetchedAt) <= _cacheDuration) {
      return cached.points;
    }

    final points = await _api.fetchMarketChart(
      coinId: coinId,
      vsCurrency: fiat.toLowerCase(),
      days: days,
    );

    _chartCache[key] = _CachedChart(points: points, fetchedAt: DateTime.now());
    return points;
  }

  Future<Map<String, double>> _getPrices(String fiat) async {
    final key = fiat.toUpperCase();
    final cached = _cache[key];

    if (cached != null &&
        DateTime.now().difference(cached.fetchedAt) <= _cacheDuration) {
      return cached.prices;
    }

    final snapshot = await _api.fetchPrices(
      coinIds: supportedCoins.values.toList(),
      vsCurrency: fiat.toLowerCase(),
    );

    _cache[key] = _CachedCryptoRates(
      prices: snapshot.prices,
      fetchedAt: snapshot.capturedAt,
    );
    return snapshot.prices;
  }
}

class _CachedCryptoRates {
  _CachedCryptoRates({required this.prices, required this.fetchedAt});

  final Map<String, double> prices;
  final DateTime fetchedAt;
}

class _CachedAssets {
  _CachedAssets({required this.assets, required this.fetchedAt});

  final List<CryptoAsset> assets;
  final DateTime fetchedAt;
}

class _CachedChart {
  _CachedChart({required this.points, required this.fetchedAt});

  final List<CryptoChartPoint> points;
  final DateTime fetchedAt;
}
