import 'dart:math' as math;

import 'package:calc_app/presentation/widgets/amount_input_formatter.dart';
import 'package:calc_app/presentation/widgets/glass_chart_card.dart';
import 'package:calc_app/presentation/widgets/labeled_result.dart';
import 'package:calc_app/presentation/widgets/payment_schedule_card.dart';
import 'package:calc_app/view_models/finance_view_models.dart';
import 'package:calc_app/view_models/value_utils.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class LoanCalculatorScreen extends StatelessWidget {
  const LoanCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Кредитный калькулятор')),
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
        child: Consumer<LoanViewModel>(
          builder: (context, vm, _) {
            final result = vm.result;
            final principal = result == null
                ? 0.0
                : math.max(0.0, result.totalPayment - result.overpayment);
            final overpayment = result == null
                ? 0.0
                : math.max(0.0, result.overpayment);

            return ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                TextFormField(
                  key: ValueKey<String>('loan_amount_${vm.amount}'),
                  initialValue: vm.amount,
                  decoration: const InputDecoration(labelText: 'Сумма кредита'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: <AmountInputFormatter>[
                    AmountInputFormatter(),
                  ],
                  onChanged: (value) => vm.amount = value,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: ValueKey<String>('loan_rate_${vm.annualRate}'),
                  initialValue: vm.annualRate,
                  decoration: const InputDecoration(
                    labelText: 'Процент, % годовых',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (value) => vm.annualRate = value,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: ValueKey<String>('loan_months_${vm.months}'),
                  initialValue: vm.months,
                  decoration: const InputDecoration(labelText: 'Срок, месяцев'),
                  keyboardType: TextInputType.number,
                  inputFormatters: <AmountInputFormatter>[
                    AmountInputFormatter(),
                  ],
                  onChanged: (value) => vm.months = value,
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: vm.calculate,
                  child: const Text('Рассчитать'),
                ),
                const SizedBox(height: 16),
                if (result != null) ...<Widget>[
                  LabeledResult(
                    label: 'Ежемесячный платеж',
                    value: ValueUtils.formatAmount(result.monthlyPayment),
                  ),
                  const SizedBox(height: 8),
                  LabeledResult(
                    label: 'Общая выплата',
                    value: ValueUtils.formatAmount(result.totalPayment),
                  ),
                  const SizedBox(height: 8),
                  LabeledResult(
                    label: 'Переплата',
                    value: ValueUtils.formatAmount(result.overpayment),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            vm.addScenario();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Сценарий добавлен'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.bookmark_add_outlined),
                          label: const Text('В сценарии'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _share(vm.buildShareText()),
                          icon: const Icon(Icons.share_outlined),
                          label: const Text('Поделиться'),
                        ),
                      ),
                    ],
                  ),
                  if (vm.scenarios.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 12),
                    _LoanScenarioCompare(
                      scenarios: vm.scenarios,
                      onApply: vm.applyScenario,
                      onRemove: vm.removeScenario,
                    ),
                  ],
                  const SizedBox(height: 14),
                  GlassChartCard(
                    height: 250,
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          flex: 5,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: 34,
                              sections: <PieChartSectionData>[
                                PieChartSectionData(
                                  color: const Color(0xFF0EA5E9),
                                  value: principal == 0 ? 1.0 : principal,
                                  radius: 52,
                                  title: '',
                                ),
                                PieChartSectionData(
                                  color: const Color(0xFFEF4444),
                                  value: overpayment == 0 ? 1.0 : overpayment,
                                  radius: 52,
                                  title: '',
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          flex: 4,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              _LegendItem(
                                color: Color(0xFF0EA5E9),
                                text: 'Тело кредита',
                              ),
                              SizedBox(height: 10),
                              _LegendItem(
                                color: Color(0xFFEF4444),
                                text: 'Проценты',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  PaymentScheduleCard(entries: result.schedule),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _share(String text) {
    return SharePlus.instance.share(ShareParams(text: text));
  }
}

class _LoanScenarioCompare extends StatelessWidget {
  const _LoanScenarioCompare({
    required this.scenarios,
    required this.onApply,
    required this.onRemove,
  });

  final List<LoanScenario> scenarios;
  final ValueChanged<LoanScenario> onApply;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Сравнение сценариев',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ...scenarios.map(
              (scenario) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(scenario.title),
                subtitle: Text(
                  'Платеж: ${ValueUtils.formatAmount(scenario.result.monthlyPayment)} | '
                  'Переплата: ${ValueUtils.formatAmount(scenario.result.overpayment)}',
                ),
                trailing: Wrap(
                  spacing: 6,
                  children: <Widget>[
                    TextButton(
                      onPressed: () => onApply(scenario),
                      child: const Text('К расчётам'),
                    ),
                    IconButton(
                      onPressed: () => onRemove(scenario.id),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Flexible(child: Text(text, style: const TextStyle(fontSize: 13))),
      ],
    );
  }
}
