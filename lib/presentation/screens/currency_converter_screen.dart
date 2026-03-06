import 'package:calc_app/presentation/widgets/amount_input_formatter.dart';
import 'package:calc_app/view_models/currency_converter_view_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class CurrencyConverterScreen extends StatefulWidget {
  const CurrencyConverterScreen({super.key});

  @override
  State<CurrencyConverterScreen> createState() =>
      _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState extends State<CurrencyConverterScreen> {
  static const Map<String, String> _flags = <String, String>{
    'USD': '🇺🇸',
    'EUR': '🇪🇺',
    'RUB': '🇷🇺',
    'GBP': '🇬🇧',
    'CNY': '🇨🇳',
    'JPY': '🇯🇵',
    'KZT': '🇰🇿',
    'AED': '🇦🇪',
    'TRY': '🇹🇷',
    'UAH': '🇺🇦',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CurrencyConverterViewModel>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd.MM.yyyy HH:mm', 'ru');

    return Scaffold(
      appBar: AppBar(title: const Text('Конвертер валют')),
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
        child: Consumer<CurrencyConverterViewModel>(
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
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                key: ValueKey<String>('from_${vm.from}'),
                                initialValue: vm.from,
                                isExpanded: true,
                                items: CurrencyConverterViewModel.currencies
                                    .map(
                                      (currency) => DropdownMenuItem<String>(
                                        value: currency,
                                        child: Row(
                                          children: <Widget>[
                                            Text(_flags[currency] ?? '🏳️'),
                                            const SizedBox(width: 8),
                                            Text(currency),
                                          ],
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    vm.setFrom(value);
                                  }
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Из',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filledTonal(
                              onPressed: vm.isLoading
                                  ? null
                                  : () {
                                      vm.swap();
                                      vm.convert();
                                    },
                              icon: const Icon(Icons.swap_horiz),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                key: ValueKey<String>('to_${vm.to}'),
                                initialValue: vm.to,
                                isExpanded: true,
                                items: CurrencyConverterViewModel.currencies
                                    .map(
                                      (currency) => DropdownMenuItem<String>(
                                        value: currency,
                                        child: Row(
                                          children: <Widget>[
                                            Text(_flags[currency] ?? '🏳️'),
                                            const SizedBox(width: 8),
                                            Text(currency),
                                          ],
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    vm.setTo(value);
                                  }
                                },
                                decoration: const InputDecoration(
                                  labelText: 'В',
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
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      colors: <Color>[Color(0xFF0EA5E9), Color(0xFF14B8A6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: const Color(0xFF0EA5E9).withValues(alpha: 0.25),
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
                        '${vm.result} ${vm.to}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (vm.updatedAt != null)
                        Text(
                          'Обновлено: ${dateFormat.format(vm.updatedAt!)}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      if (vm.error != null) ...<Widget>[
                        const SizedBox(height: 6),
                        Text(
                          vm.error!,
                          style: const TextStyle(color: Color(0xFFFFE4E6)),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
