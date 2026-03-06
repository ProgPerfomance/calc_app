import 'package:calc_app/presentation/widgets/glass_chart_card.dart';
import 'package:calc_app/presentation/widgets/amount_input_formatter.dart';
import 'package:calc_app/presentation/widgets/labeled_result.dart';
import 'package:calc_app/view_models/finance_view_models.dart';
import 'package:calc_app/view_models/value_utils.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class InvestmentCalculatorScreen extends StatelessWidget {
  const InvestmentCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Инвестиционный калькулятор')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFFF0F7FF),
              Color(0xFFF7F2FF),
              Color(0xFFEAF9F3),
            ],
          ),
        ),
        child: Consumer<InvestmentViewModel>(
          builder: (context, vm, _) {
            final result = vm.result;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Стартовый капитал',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: <AmountInputFormatter>[
                    AmountInputFormatter(),
                  ],
                  onChanged: (value) => vm.initialCapital = value,
                ),
                const SizedBox(height: 10),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Ежемесячное пополнение',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: <AmountInputFormatter>[
                    AmountInputFormatter(),
                  ],
                  onChanged: (value) => vm.monthlyContribution = value,
                ),
                const SizedBox(height: 10),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Доходность, % годовых',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (value) => vm.annualYield = value,
                ),
                const SizedBox(height: 10),
                TextField(
                  decoration: const InputDecoration(labelText: 'Срок, лет'),
                  keyboardType: TextInputType.number,
                  inputFormatters: <AmountInputFormatter>[
                    AmountInputFormatter(),
                  ],
                  onChanged: (value) => vm.years = value,
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: vm.calculate,
                  child: const Text('Рассчитать'),
                ),
                if (result != null) ...<Widget>[
                  const SizedBox(height: 16),
                  LabeledResult(
                    label: 'Итоговая сумма',
                    value: ValueUtils.formatAmount(result.finalAmount),
                  ),
                  const SizedBox(height: 8),
                  LabeledResult(
                    label: 'Вложено',
                    value: ValueUtils.formatAmount(result.totalContributions),
                  ),
                  const SizedBox(height: 8),
                  LabeledResult(
                    label: 'Прибыль',
                    value: ValueUtils.formatAmount(result.profit),
                  ),
                  const SizedBox(height: 14),
                  GlassChartCard(
                    height: 260,
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          getDrawingHorizontalLine: (_) => FlLine(
                            color: const Color(
                              0xFF94A3B8,
                            ).withValues(alpha: 0.22),
                            strokeWidth: 1,
                          ),
                          getDrawingVerticalLine: (_) => FlLine(
                            color: const Color(
                              0xFF94A3B8,
                            ).withValues(alpha: 0.15),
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
                              getTitlesWidget: (value, meta) {
                                if (value == 0 ||
                                    value ==
                                        result.growth.last.month.toDouble()) {
                                  return Text(
                                    value == 0
                                        ? '0 мес'
                                        : '${value.toInt()} мес',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF475569),
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 44,
                              getTitlesWidget: (value, meta) => Text(
                                _compact(value),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ),
                          ),
                        ),
                        lineBarsData: <LineChartBarData>[
                          LineChartBarData(
                            isCurved: true,
                            barWidth: 3,
                            gradient: const LinearGradient(
                              colors: <Color>[
                                Color(0xFF2563EB),
                                Color(0xFF10B981),
                              ],
                            ),
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: <Color>[
                                  const Color(
                                    0xFF2563EB,
                                  ).withValues(alpha: 0.28),
                                  const Color(
                                    0xFF10B981,
                                  ).withValues(alpha: 0.05),
                                ],
                              ),
                            ),
                            spots: result.growth
                                .map(
                                  (point) => FlSpot(
                                    point.month.toDouble(),
                                    point.amount,
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  static String _compact(double value) {
    if (value.abs() >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    }
    if (value.abs() >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }
}
