import 'dart:math' as math;

import 'package:calc_app/domain/calculators/finance_calculators.dart';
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

class MortgageCalculatorScreen extends StatelessWidget {
  const MortgageCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ипотечный калькулятор')),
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
        child: Consumer<MortgageViewModel>(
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
                  key: ValueKey<String>('property_${vm.propertyPrice}'),
                  initialValue: vm.propertyPrice,
                  decoration: const InputDecoration(
                    labelText: 'Стоимость недвижимости',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: <AmountInputFormatter>[
                    AmountInputFormatter(),
                  ],
                  onChanged: (value) => vm.propertyPrice = value,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: ValueKey<String>('down_${vm.downPayment}'),
                  initialValue: vm.downPayment,
                  decoration: const InputDecoration(
                    labelText: 'Первоначальный взнос',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: <AmountInputFormatter>[
                    AmountInputFormatter(),
                  ],
                  onChanged: (value) => vm.downPayment = value,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: ValueKey<String>('rate_${vm.annualRate}'),
                  initialValue: vm.annualRate,
                  decoration: const InputDecoration(
                    labelText: 'Ставка, % годовых',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (value) => vm.annualRate = value,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: ValueKey<String>('years_${vm.years}'),
                  initialValue: vm.years,
                  decoration: const InputDecoration(labelText: 'Срок, лет'),
                  keyboardType: TextInputType.number,
                  inputFormatters: <AmountInputFormatter>[
                    AmountInputFormatter(),
                  ],
                  onChanged: (value) => vm.years = value,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<PaymentType>(
                  key: ValueKey<PaymentType>(vm.paymentType),
                  initialValue: vm.paymentType,
                  items: const <DropdownMenuItem<PaymentType>>[
                    DropdownMenuItem(
                      value: PaymentType.annuity,
                      child: Text('Аннуитетный'),
                    ),
                    DropdownMenuItem(
                      value: PaymentType.differentiated,
                      child: Text('Дифференцированный'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      vm.paymentType = value;
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Тип платежа',
                    suffixIcon: IconButton(
                      tooltip: 'Что это?',
                      onPressed: () => _showPaymentTypeHelp(context),
                      icon: const Icon(Icons.help_outline),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: vm.calculate,
                  child: const Text('Рассчитать'),
                ),
                const SizedBox(height: 16),
                if (result != null) ...<Widget>[
                  if (vm.paymentType == PaymentType.differentiated) ...<Widget>[
                    LabeledResult(
                      label: 'Платеж (1-й месяц)',
                      value: ValueUtils.formatAmount(result.firstPayment),
                    ),
                    const SizedBox(height: 8),
                    LabeledResult(
                      label: 'Платеж (последний месяц)',
                      value: ValueUtils.formatAmount(result.lastPayment),
                    ),
                    const SizedBox(height: 8),
                  ],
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
                    _MortgageScenarioCompare(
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
                                  color: const Color(0xFF22C55E),
                                  value: principal == 0 ? 1.0 : principal,
                                  radius: 52,
                                  title: '',
                                ),
                                PieChartSectionData(
                                  color: const Color(0xFFF97316),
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
                                color: Color(0xFF22C55E),
                                text: 'Основной долг',
                              ),
                              SizedBox(height: 10),
                              _LegendItem(
                                color: Color(0xFFF97316),
                                text: 'Переплата',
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

  void _showPaymentTypeHelp(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const <Widget>[
              Text(
                'Типы платежей',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 12),
              _PaymentTypeInfo(
                title: 'Аннуитетный',
                description:
                    'Каждый месяц платёж примерно одинаковый. В начале больше процентов, к концу больше основного долга.',
              ),
              SizedBox(height: 10),
              _PaymentTypeInfo(
                title: 'Дифференцированный',
                description:
                    'Основной долг гасится равными частями. Первый платёж выше, затем каждый месяц становится меньше.',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PaymentTypeInfo extends StatelessWidget {
  const _PaymentTypeInfo({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F6FC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(description),
        ],
      ),
    );
  }
}

class _MortgageScenarioCompare extends StatelessWidget {
  const _MortgageScenarioCompare({
    required this.scenarios,
    required this.onApply,
    required this.onRemove,
  });

  final List<MortgageScenario> scenarios;
  final ValueChanged<MortgageScenario> onApply;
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
