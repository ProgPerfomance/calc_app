import 'package:calc_app/domain/calculators/unit_converter.dart';
import 'package:calc_app/presentation/widgets/labeled_result.dart';
import 'package:calc_app/view_models/unit_converter_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UnitConverterScreen extends StatelessWidget {
  const UnitConverterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Конвертер единиц')),
      body: Consumer<UnitConverterViewModel>(
        builder: (context, vm, _) {
          final units = vm.units;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              DropdownButtonFormField<UnitCategory>(
                key: ValueKey<UnitCategory>(vm.category),
                initialValue: vm.category,
                items: UnitCategory.values
                    .map(
                      (category) => DropdownMenuItem<UnitCategory>(
                        value: category,
                        child: Text(_categoryLabel(category)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    vm.changeCategory(value);
                  }
                },
                decoration: const InputDecoration(labelText: 'Категория'),
              ),
              const SizedBox(height: 10),
              TextField(
                decoration: const InputDecoration(labelText: 'Значение'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (value) {
                  vm.value = value;
                  vm.convert();
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: ValueKey<String>('from_${vm.fromUnit}'),
                      initialValue: units.contains(vm.fromUnit)
                          ? vm.fromUnit
                          : units.first,
                      items: units
                          .map(
                            (unit) => DropdownMenuItem<String>(
                              value: unit,
                              child: Text(unit),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          vm.setFromUnit(value);
                        }
                      },
                      decoration: const InputDecoration(labelText: 'Из'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: ValueKey<String>('to_${vm.toUnit}'),
                      initialValue: units.contains(vm.toUnit)
                          ? vm.toUnit
                          : units.last,
                      items: units
                          .map(
                            (unit) => DropdownMenuItem<String>(
                              value: unit,
                              child: Text(unit),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          vm.setToUnit(value);
                        }
                      },
                      decoration: const InputDecoration(labelText: 'В'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              LabeledResult(label: 'Результат', value: vm.result),
            ],
          );
        },
      ),
    );
  }

  String _categoryLabel(UnitCategory category) {
    return switch (category) {
      UnitCategory.length => 'Длина',
      UnitCategory.weight => 'Вес',
      UnitCategory.temperature => 'Температура',
      UnitCategory.speed => 'Скорость',
      UnitCategory.area => 'Площадь',
      UnitCategory.volume => 'Объем',
      UnitCategory.pressure => 'Давление',
    };
  }
}
