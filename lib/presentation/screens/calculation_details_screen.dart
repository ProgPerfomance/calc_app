import 'package:calc_app/domain/models/calculation_record.dart';
import 'package:flutter/material.dart';

class CalculationDetailsScreen extends StatelessWidget {
  const CalculationDetailsScreen({super.key, required this.record});

  final CalculationRecord record;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Детали вычисления')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Выражение',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(record.expression),
                  const SizedBox(height: 12),
                  const Text(
                    'Результат',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    record.result,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Шаги', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (record.steps.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: Text('Пошаговый trace отсутствует'),
              ),
            )
          else
            ...record.steps.asMap().entries.map((entry) {
              final index = entry.key + 1;
              final step = entry.value;
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('$index')),
                  title: Text(step.expression),
                  subtitle: Text('= ${step.result}'),
                ),
              );
            }),
        ],
      ),
    );
  }
}
