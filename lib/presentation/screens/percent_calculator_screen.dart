import 'package:calc_app/presentation/widgets/labeled_result.dart';
import 'package:calc_app/view_models/percent_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PercentCalculatorScreen extends StatelessWidget {
  const PercentCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Калькулятор процентов')),
      body: Consumer<PercentViewModel>(
        builder: (context, vm, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              TextField(
                decoration: const InputDecoration(labelText: 'Число X'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (value) => vm.number = value,
              ),
              const SizedBox(height: 10),
              TextField(
                decoration: const InputDecoration(labelText: 'Процент %'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (value) => vm.percent = value,
              ),
              const SizedBox(height: 10),
              TextField(
                decoration: const InputDecoration(labelText: 'Второе число Y'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (value) => vm.secondNumber = value,
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: vm.calculate,
                child: const Text('Рассчитать'),
              ),
              const SizedBox(height: 14),
              LabeledResult(label: 'X % от числа', value: vm.percentOfResult),
              const SizedBox(height: 8),
              LabeledResult(label: 'число + X %', value: vm.addResult),
              const SizedBox(height: 8),
              LabeledResult(label: 'число - X %', value: vm.subtractResult),
              const SizedBox(height: 8),
              LabeledResult(
                label: 'какой % X от Y',
                value: vm.whatPercentResult,
              ),
              const SizedBox(height: 8),
              LabeledResult(
                label: 'изменение в % (X -> Y)',
                value: vm.changeResult,
              ),
            ],
          );
        },
      ),
    );
  }
}
