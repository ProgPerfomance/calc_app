import 'dart:math' as math;

import 'package:calc_app/data/repositories/crypto_repository.dart';
import 'package:calc_app/domain/models/crypto_asset.dart';
import 'package:calc_app/domain/models/crypto_chart_point.dart';
import 'package:calc_app/presentation/widgets/amount_input_formatter.dart';
import 'package:calc_app/presentation/widgets/glass_chart_card.dart';
import 'package:calc_app/view_models/crypto_converter_view_model.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class CryptoConverterScreen extends StatefulWidget {
  const CryptoConverterScreen({super.key});

  @override
  State<CryptoConverterScreen> createState() => _CryptoConverterScreenState();
}

class _CryptoConverterScreenState extends State<CryptoConverterScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CryptoConverterViewModel>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd.MM.yyyy HH:mm', 'ru');
    final coinSymbols = CryptoRepository.supportedCoins.keys.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Конвертер криптовалют')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFFEAF4FF),
              Color(0xFFF3F7FF),
              Color(0xFFEFFFF8),
            ],
          ),
        ),
        child: Consumer<CryptoConverterViewModel>(
          builder: (context, vm, _) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: <Widget>[
                        TextField(
                          decoration: const InputDecoration(labelText: 'Сумма'),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: <AmountInputFormatter>[
                            AmountInputFormatter(allowDecimal: true),
                          ],
                          onChanged: vm.setAmount,
                        ),
                        const SizedBox(height: 10),
                        _DirectionSwitcher(
                          direction: vm.direction,
                          coin: vm.coin,
                          fiat: vm.fiat,
                          onChanged: vm.setDirection,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                key: ValueKey<String>('coin_${vm.coin}'),
                                initialValue: vm.coin,
                                isExpanded: true,
                                selectedItemBuilder: (_) {
                                  return coinSymbols
                                      .map(
                                        (symbol) => Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            symbol,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                          ),
                                        ),
                                      )
                                      .toList();
                                },
                                items: coinSymbols
                                    .map(
                                      (symbol) => DropdownMenuItem<String>(
                                        value: symbol,
                                        child: _CoinDropdownItem(
                                          symbol: symbol,
                                          asset: _assetBySymbol(
                                            vm.assets,
                                            symbol,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    vm.setCoin(value);
                                  }
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Монета',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                key: ValueKey<String>('fiat_${vm.fiat}'),
                                initialValue: vm.fiat,
                                isExpanded: true,
                                items:
                                    const <String>[
                                          'USD',
                                          'EUR',
                                          'RUB',
                                          'TRY',
                                          'KZT',
                                        ]
                                        .map(
                                          (fiat) => DropdownMenuItem<String>(
                                            value: fiat,
                                            child: Text(fiat),
                                          ),
                                        )
                                        .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    vm.setFiat(value);
                                  }
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Фиат',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: vm.isLoading ? null : vm.convert,
                            child: Text(
                              vm.isLoading ? 'Загрузка...' : 'Конвертировать',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _ResultCard(vm: vm, dateFormat: dateFormat),
                const SizedBox(height: 12),
                _MarketCard(vm: vm, dateFormat: dateFormat),
                if (vm.isLoadingMarket) ...<Widget>[
                  const SizedBox(height: 10),
                  const LinearProgressIndicator(minHeight: 2),
                ],
                if (vm.marketError != null) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    vm.marketError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                _PeriodSwitcher(
                  selectedDays: vm.chartDays,
                  onChanged: vm.setChartDays,
                ),
                if (vm.chartPoints.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  _ChartCard(
                    points: vm.chartPoints,
                    fiat: vm.fiat,
                    days: vm.chartDays,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  static CryptoAsset? _assetBySymbol(List<CryptoAsset> assets, String symbol) {
    for (final asset in assets) {
      if (asset.symbol.toUpperCase() == symbol.toUpperCase()) {
        return asset;
      }
    }
    return null;
  }
}

class _DirectionSwitcher extends StatelessWidget {
  const _DirectionSwitcher({
    required this.direction,
    required this.coin,
    required this.fiat,
    required this.onChanged,
  });

  final CryptoDirection direction;
  final String coin;
  final String fiat;
  final ValueChanged<CryptoDirection> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE6EDF7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _DirectionSegment(
              selected: direction == CryptoDirection.cryptoToFiat,
              label: '$coin → $fiat',
              onTap: () => onChanged(CryptoDirection.cryptoToFiat),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _DirectionSegment(
              selected: direction == CryptoDirection.fiatToCrypto,
              label: '$fiat → $coin',
              onTap: () => onChanged(CryptoDirection.fiatToCrypto),
            ),
          ),
        ],
      ),
    );
  }
}

class _DirectionSegment extends StatelessWidget {
  const _DirectionSegment({
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[Color(0xFF2563EB), Color(0xFF0EA5E9)],
                  )
                : null,
            color: selected ? null : Colors.white.withValues(alpha: 0.72),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: const Color(0xFF2563EB).withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
        ),
      ),
    );
  }
}

class _CoinDropdownItem extends StatelessWidget {
  const _CoinDropdownItem({required this.symbol, required this.asset});

  final String symbol;
  final CryptoAsset? asset;

  @override
  Widget build(BuildContext context) {
    final imageUrl = asset?.imageUrl ?? '';
    final label = asset == null ? symbol : '${asset!.name} ($symbol)';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        CircleAvatar(
          radius: 11,
          backgroundColor: const Color(0xFFE2E8F0),
          backgroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
          child: imageUrl.isEmpty
              ? Text(
                  symbol.substring(0, 1),
                  style: const TextStyle(fontSize: 10),
                )
              : null,
        ),
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 150),
          child: Text(label, overflow: TextOverflow.ellipsis, maxLines: 1),
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.vm, required this.dateFormat});

  final CryptoConverterViewModel vm;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFF2563EB), Color(0xFF0EA5E9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Результат',
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            vm.direction == CryptoDirection.cryptoToFiat
                ? '${vm.result} ${vm.fiat}'
                : '${vm.result} ${vm.coin}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (vm.updatedAt != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              'Обновлено: ${dateFormat.format(vm.updatedAt!)}',
              style: const TextStyle(color: Colors.white70),
            ),
          ],
          if (vm.error != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(vm.error!, style: const TextStyle(color: Color(0xFFFFE4E6))),
          ],
        ],
      ),
    );
  }
}

class _MarketCard extends StatelessWidget {
  const _MarketCard({required this.vm, required this.dateFormat});

  final CryptoConverterViewModel vm;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    final asset = vm.selectedAsset;
    if (asset == null) {
      return const SizedBox.shrink();
    }

    final isPositive = asset.priceChange24h >= 0;
    final bgColor = isPositive
        ? const Color(0xFFDCFCE7)
        : const Color(0xFFFEE2E2);
    final textColor = isPositive
        ? const Color(0xFF166534)
        : const Color(0xFF991B1B);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFE2E8F0),
              backgroundImage: asset.imageUrl.isNotEmpty
                  ? NetworkImage(asset.imageUrl)
                  : null,
              child: asset.imageUrl.isEmpty
                  ? Text(
                      asset.symbol.substring(0, 1),
                      style: const TextStyle(fontSize: 12),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    asset.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${_formatPrice(asset.currentPrice)} ${vm.fiat}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${asset.priceChange24h >= 0 ? '+' : ''}${asset.priceChange24h.toStringAsFixed(2)}%',
                style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(double value) {
    if (value >= 1000) {
      return value.toStringAsFixed(0);
    }
    if (value >= 1) {
      return value.toStringAsFixed(2);
    }
    return value.toStringAsFixed(6);
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.points,
    required this.fiat,
    required this.days,
  });

  final List<CryptoChartPoint> points;
  final String fiat;
  final int days;

  @override
  Widget build(BuildContext context) {
    final spots = points
        .asMap()
        .entries
        .map((entry) => FlSpot(entry.key.toDouble(), entry.value.price))
        .toList();

    final minY = points.map((e) => e.price).reduce(math.min);
    final maxY = points.map((e) => e.price).reduce(math.max);
    final delta = (maxY - minY).abs();
    final chartMinY = minY - (delta == 0 ? minY.abs() * 0.01 : delta * 0.1);
    final chartMaxY = maxY + (delta == 0 ? maxY.abs() * 0.01 : delta * 0.1);

    final isGrowth = points.last.price >= points.first.price;
    final lineColor = isGrowth
        ? const Color(0xFF16A34A)
        : const Color(0xFFDC2626);

    return GlassChartCard(
      height: 280,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Динамика за ${_periodLabel(days)} ($fiat)',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LineChart(
              LineChartData(
                minY: chartMinY.isFinite ? chartMinY : null,
                maxY: chartMaxY.isFinite ? chartMaxY : null,
                gridData: FlGridData(
                  show: true,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: const Color(0xFF94A3B8).withValues(alpha: 0.2),
                    strokeWidth: 1,
                  ),
                  getDrawingVerticalLine: (_) => FlLine(
                    color: const Color(0xFF94A3B8).withValues(alpha: 0.12),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: spots.length > 6 ? spots.length / 3 : 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= points.length) {
                          return const SizedBox.shrink();
                        }
                        final time = points[index].time;
                        return Text(
                          DateFormat('dd.MM').format(time),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF475569),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 46,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          _compact(value),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF475569),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: <LineChartBarData>[
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    barWidth: 3,
                    color: lineColor,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          lineColor.withValues(alpha: 0.26),
                          lineColor.withValues(alpha: 0.02),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _compact(double value) {
    if (value.abs() >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    }
    if (value.abs() >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    if (value.abs() >= 1) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(2);
  }

  String _periodLabel(int days) {
    return switch (days) {
      7 => '7 дней',
      30 => '30 дней',
      90 => '90 дней',
      365 => '1 год',
      _ => '$days дней',
    };
  }
}

class _PeriodSwitcher extends StatelessWidget {
  const _PeriodSwitcher({required this.selectedDays, required this.onChanged});

  final int selectedDays;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: <Widget>[
        _periodChip(7, '7D'),
        _periodChip(30, '30D'),
        _periodChip(90, '90D'),
        _periodChip(365, '1Y'),
      ],
    );
  }

  Widget _periodChip(int days, String label) {
    final selected = selectedDays == days;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onChanged(days),
    );
  }
}
