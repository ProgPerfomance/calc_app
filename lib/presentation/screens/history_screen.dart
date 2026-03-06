import 'package:calc_app/domain/models/calculation_record.dart';
import 'package:calc_app/presentation/screens/calculation_details_screen.dart';
import 'package:calc_app/view_models/main_calculator_view_model.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd.MM.yyyy HH:mm', 'ru');

    return Scaffold(
      appBar: AppBar(
        title: const Text('История вычислений'),
        actions: <Widget>[
          IconButton(
            onPressed: () =>
                context.read<MainCalculatorViewModel>().clearHistory(),
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Очистить',
          ),
        ],
      ),
      body: Consumer<MainCalculatorViewModel>(
        builder: (context, vm, _) {
          final history = vm.history;
          if (history.isEmpty) {
            return const Center(child: Text('История пуста'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: history.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final record = history[index];
              return _HistoryItem(
                record: record,
                timestamp: formatter.format(record.timestamp),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CalculationDetailsScreen(record: record),
                    ),
                  );
                },
                onRestore: () {
                  context.read<MainCalculatorViewModel>().restoreExpression(
                    record.expression,
                  );
                  Navigator.of(context).pop();
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  const _HistoryItem({
    required this.record,
    required this.timestamp,
    required this.onTap,
    required this.onRestore,
  });

  final CalculationRecord record;
  final String timestamp;
  final VoidCallback onTap;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text('${record.expression} = ${record.result}'),
        subtitle: Text(timestamp),
        trailing: IconButton(
          onPressed: onRestore,
          icon: const Icon(Icons.reply),
          tooltip: 'Вернуть в калькулятор',
        ),
      ),
    );
  }
}
