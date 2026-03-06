import 'dart:convert';

import 'package:calc_app/domain/models/crypto_asset.dart';
import 'package:calc_app/domain/models/crypto_chart_point.dart';
import 'package:calc_app/domain/models/crypto_price_snapshot.dart';
import 'package:http/http.dart' as http;

class CoinGeckoApi {
  CoinGeckoApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<CryptoPriceSnapshot> fetchPrices({
    required List<String> coinIds,
    String vsCurrency = 'usd',
  }) async {
    final uri = Uri.https(
      'api.coingecko.com',
      '/api/v3/simple/price',
      <String, String>{
        'ids': coinIds.join(','),
        'vs_currencies': vsCurrency.toLowerCase(),
      },
    );

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Ошибка получения курсов криптовалют');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final prices = <String, double>{};

    for (final coinId in coinIds) {
      final coinData = json[coinId];
      if (coinData is Map<String, dynamic>) {
        final raw = coinData[vsCurrency.toLowerCase()];
        if (raw is num) {
          prices[coinId] = raw.toDouble();
        }
      }
    }

    if (prices.isEmpty) {
      throw Exception('Курсы криптовалют недоступны');
    }

    return CryptoPriceSnapshot(
      vsCurrency: vsCurrency.toUpperCase(),
      capturedAt: DateTime.now(),
      prices: prices,
    );
  }

  Future<List<CryptoAsset>> fetchAssets({
    required List<String> coinIds,
    String vsCurrency = 'usd',
  }) async {
    final uri = Uri.https(
      'api.coingecko.com',
      '/api/v3/coins/markets',
      <String, String>{
        'vs_currency': vsCurrency.toLowerCase(),
        'ids': coinIds.join(','),
        'price_change_percentage': '24h',
      },
    );

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Ошибка получения данных монет');
    }

    final list = jsonDecode(response.body) as List<dynamic>;
    final assets = <CryptoAsset>[];

    for (final item in list) {
      if (item is! Map<String, dynamic>) {
        continue;
      }

      final id = (item['id'] ?? '').toString();
      final symbol = (item['symbol'] ?? '').toString().toUpperCase();
      final name = (item['name'] ?? symbol).toString();
      final image = (item['image'] ?? '').toString();
      final currentPrice = (item['current_price'] is num)
          ? (item['current_price'] as num).toDouble()
          : 0.0;
      final change24h = (item['price_change_percentage_24h'] is num)
          ? (item['price_change_percentage_24h'] as num).toDouble()
          : 0.0;

      if (id.isEmpty || symbol.isEmpty) {
        continue;
      }

      assets.add(
        CryptoAsset(
          id: id,
          symbol: symbol,
          name: name,
          imageUrl: image,
          currentPrice: currentPrice,
          priceChange24h: change24h,
        ),
      );
    }

    if (assets.isEmpty) {
      throw Exception('Не удалось загрузить список монет');
    }

    return assets;
  }

  Future<List<CryptoChartPoint>> fetchMarketChart({
    required String coinId,
    String vsCurrency = 'usd',
    int days = 30,
  }) async {
    final uri = Uri.https(
      'api.coingecko.com',
      '/api/v3/coins/$coinId/market_chart',
      <String, String>{
        'vs_currency': vsCurrency.toLowerCase(),
        'days': days.toString(),
        'interval': 'daily',
      },
    );

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Ошибка получения графика криптовалюты');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final rawPrices = json['prices'];

    if (rawPrices is! List<dynamic> || rawPrices.isEmpty) {
      throw Exception('Данные графика недоступны');
    }

    final points = <CryptoChartPoint>[];

    for (final item in rawPrices) {
      if (item is! List || item.length < 2) {
        continue;
      }

      final timestamp = item[0];
      final price = item[1];
      if (timestamp is! num || price is! num) {
        continue;
      }

      points.add(
        CryptoChartPoint(
          time: DateTime.fromMillisecondsSinceEpoch(timestamp.toInt()),
          price: price.toDouble(),
        ),
      );
    }

    if (points.isEmpty) {
      throw Exception('График недоступен');
    }

    return points;
  }
}
