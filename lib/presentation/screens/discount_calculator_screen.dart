import 'package:calc_app/presentation/widgets/amount_input_formatter.dart';
import 'package:calc_app/presentation/widgets/labeled_result.dart';
import 'package:calc_app/view_models/discount_calculator_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DiscountCalculatorScreen extends StatelessWidget {
  const DiscountCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Калькулятор скидки')),
      body: Consumer<DiscountCalculatorViewModel>(
        builder: (context, vm, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              TextField(
                decoration: const InputDecoration(labelText: 'Цена'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: <AmountInputFormatter>[AmountInputFormatter()],
                onChanged: (value) => vm.price = value,
              ),
              const SizedBox(height: 10),
              TextField(
                decoration: const InputDecoration(labelText: 'Скидка %'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (value) => vm.discount = value,
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: vm.calculate,
                child: const Text('Рассчитать'),
              ),
              const SizedBox(height: 14),
              LabeledResult(label: 'Итоговая цена', value: vm.finalPrice),
              const SizedBox(height: 8),
              LabeledResult(label: 'Экономия', value: vm.saving),
            ],
          );
        },
      ),
    );
  }
}
