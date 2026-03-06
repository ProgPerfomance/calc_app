import 'package:calc_app/view_models/date_calculator_view_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class DateCalculatorScreen extends StatelessWidget {
  const DateCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd.MM.yyyy', 'ru');

    return Scaffold(
      appBar: AppBar(title: const Text('Калькулятор дат')),
      body: Consumer<DateCalculatorViewModel>(
        builder: (context, vm, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Text(
                'Разница между датами',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              _DatePickerTile(
                label: 'Дата начала',
                date: vm.fromDate,
                formatter: formatter,
                onPick: (value) {
                  vm.setFromDate(value);
                },
              ),
              const SizedBox(height: 8),
              _DatePickerTile(
                label: 'Дата конца',
                date: vm.toDate,
                formatter: formatter,
                onPick: (value) {
                  vm.setToDate(value);
                },
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: vm.calculateDifference,
                child: const Text('Рассчитать разницу'),
              ),
              if (vm.differenceResult != null) ...<Widget>[
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Дней: ${vm.differenceResult!.days}'),
                        Text('Месяцев: ${vm.differenceResult!.months}'),
                        Text('Лет: ${vm.differenceResult!.years}'),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'Добавить к дате',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              _DatePickerTile(
                label: 'Базовая дата',
                date: vm.baseDate,
                formatter: formatter,
                onPick: (value) {
                  vm.setBaseDate(value);
                },
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: const InputDecoration(labelText: 'Добавить дней'),
                keyboardType: TextInputType.number,
                onChanged: (value) => vm.addDays = value,
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Добавить месяцев',
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) => vm.addMonths = value,
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: const InputDecoration(labelText: 'Добавить лет'),
                keyboardType: TextInputType.number,
                onChanged: (value) => vm.addYears = value,
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: vm.calculateAddedDate,
                child: const Text('Рассчитать дату'),
              ),
              if (vm.addedDate != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Результат: ${formatter.format(vm.addedDate!)}',
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  const _DatePickerTile({
    required this.label,
    required this.date,
    required this.formatter,
    required this.onPick,
  });

  final String label;
  final DateTime date;
  final DateFormat formatter;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(label),
      subtitle: Text(formatter.format(date)),
      trailing: const Icon(Icons.calendar_month),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(1900),
          lastDate: DateTime(2200),
          locale: const Locale('ru'),
        );

        if (picked != null) {
          onPick(picked);
        }
      },
    );
  }
}
