import 'package:calc_app/data/repositories/crypto_repository.dart';
import 'package:calc_app/domain/models/crypto_asset.dart';
import 'package:calc_app/domain/models/crypto_chart_point.dart';
import 'package:calc_app/view_models/value_utils.dart';
import 'package:flutter/material.dart';

enum CryptoDirection { cryptoToFiat, fiatToCrypto }

class CryptoConverterViewModel extends ChangeNotifier {
  CryptoConverterViewModel(this._repository);

  final CryptoRepository _repository;

  String amount = '1';
  String coin = 'BTC';
  String fiat = 'USD';
  int chartDays = 30;
  CryptoDirection direction = CryptoDirection.cryptoToFiat;

  bool isLoading = false;
  bool isLoadingMarket = false;
  String result = '0';
  String? error;
  String? marketError;
  DateTime? updatedAt;

  List<CryptoAsset> assets = <CryptoAsset>[];
  List<CryptoChartPoint> chartPoints = <CryptoChartPoint>[];

  int _convertRequestId = 0;
  int _marketRequestId = 0;

  CryptoAsset? get selectedAsset {
    for (final asset in assets) {
      if (asset.symbol.toUpperCase() == coin.toUpperCase()) {
        return asset;
      }
    }
    return null;
  }

  void setAmount(String value) {
    amount = value;
  }

  void setCoin(String value) {
    coin = value;
    notifyListeners();
    refreshMarket();
    convert();
  }

  void setFiat(String value) {
    fiat = value;
    notifyListeners();
    refreshMarket();
    convert();
  }

  void setChartDays(int value) {
    if (chartDays == value) {
      return;
    }
    chartDays = value;
    notifyListeners();
    _loadChart();
  }

  void setDirection(CryptoDirection value) {
    direction = value;
    notifyListeners();
    convert();
  }

  Future<void> initialize() async {
    await Future.wait<void>(<Future<void>>[refreshMarket(), convert()]);
  }

  Future<void> convert() async {
    final requestId = ++_convertRequestId;
    final localAmount = amount;
    final localCoin = coin;
    final localFiat = fiat;
    final localDirection = direction;

    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final input = ValueUtils.parseDouble(localAmount);
      final output = localDirection == CryptoDirection.cryptoToFiat
          ? await _repository.convertCryptoToFiat(
              amount: input,
              coinSymbol: localCoin,
              fiatCurrency: localFiat,
            )
          : await _repository.convertFiatToCrypto(
              amount: input,
              coinSymbol: localCoin,
              fiatCurrency: localFiat,
            );

      if (requestId != _convertRequestId) {
        return;
      }

      result = ValueUtils.format(output);
      updatedAt = DateTime.now();
      error = null;
    } catch (e) {
      if (requestId != _convertRequestId) {
        return;
      }
      error = e.toString().replaceFirst('Exception: ', '');
    }

    if (requestId != _convertRequestId) {
      return;
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> refreshMarket() async {
    final requestId = ++_marketRequestId;
    final localCoin = coin;
    final localFiat = fiat;
    final localDays = chartDays;

    isLoadingMarket = true;
    marketError = null;
    notifyListeners();

    List<CryptoAsset>? loadedAssets;
    List<CryptoChartPoint>? loadedChart;
    String? lastError;

    try {
      loadedAssets = await _repository.getAssets(fiatCurrency: localFiat);
    } catch (e) {
      lastError = e.toString().replaceFirst('Exception: ', '');
    }

    try {
      loadedChart = await _repository.getChart(
        coinSymbol: localCoin,
        fiatCurrency: localFiat,
        days: localDays,
      );
    } catch (e) {
      if (loadedAssets == null) {
        lastError = e.toString().replaceFirst('Exception: ', '');
      }
    }

    if (requestId != _marketRequestId) {
      return;
    }

    if (loadedAssets != null) {
      assets = loadedAssets;
    }
    if (loadedChart != null) {
      chartPoints = loadedChart;
    }

    if (loadedAssets == null && loadedChart == null) {
      marketError = lastError ?? 'Ошибка получения данных';
    } else {
      marketError = null;
    }

    isLoadingMarket = false;
    notifyListeners();
  }

  Future<void> _loadChart() async {
    final requestId = ++_marketRequestId;
    final localCoin = coin;
    final localFiat = fiat;
    final localDays = chartDays;

    isLoadingMarket = true;
    marketError = null;
    notifyListeners();

    try {
      final loadedChart = await _repository.getChart(
        coinSymbol: localCoin,
        fiatCurrency: localFiat,
        days: localDays,
      );

      if (requestId != _marketRequestId) {
        return;
      }

      chartPoints = loadedChart;
      marketError = null;
    } catch (e) {
      if (requestId != _marketRequestId) {
        return;
      }
      marketError = e.toString().replaceFirst('Exception: ', '');
    }

    if (requestId != _marketRequestId) {
      return;
    }

    isLoadingMarket = false;
    notifyListeners();
  }
}
