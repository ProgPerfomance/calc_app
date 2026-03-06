enum UnitCategory { length, weight, temperature, speed, area, volume, pressure }

class UnitConverter {
  static final Map<UnitCategory, Map<String, double>> _factors =
      <UnitCategory, Map<String, double>>{
        UnitCategory.length: <String, double>{
          'м': 1,
          'км': 1000,
          'см': 0.01,
          'мм': 0.001,
          'дюйм': 0.0254,
          'фут': 0.3048,
        },
        UnitCategory.weight: <String, double>{
          'кг': 1,
          'г': 0.001,
          'мг': 0.000001,
          'т': 1000,
          'фунт': 0.45359237,
        },
        UnitCategory.speed: <String, double>{
          'м/с': 1,
          'км/ч': 0.2777777778,
          'миль/ч': 0.44704,
          'узел': 0.514444,
        },
        UnitCategory.area: <String, double>{
          'м²': 1,
          'км²': 1000000,
          'см²': 0.0001,
          'га': 10000,
          'акр': 4046.8564224,
        },
        UnitCategory.volume: <String, double>{
          'м³': 1,
          'л': 0.001,
          'мл': 0.000001,
          'галлон (US)': 0.003785411784,
        },
        UnitCategory.pressure: <String, double>{
          'Па': 1,
          'кПа': 1000,
          'бар': 100000,
          'атм': 101325,
          'psi': 6894.7572932,
        },
      };

  static List<String> units(UnitCategory category) {
    if (category == UnitCategory.temperature) {
      return const <String>['°C', '°F', 'K'];
    }

    return _factors[category]!.keys.toList();
  }

  static double convert({
    required UnitCategory category,
    required double value,
    required String from,
    required String to,
  }) {
    if (from == to) {
      return value;
    }

    if (category == UnitCategory.temperature) {
      return _convertTemperature(value: value, from: from, to: to);
    }

    final categoryFactors = _factors[category];
    if (categoryFactors == null ||
        !categoryFactors.containsKey(from) ||
        !categoryFactors.containsKey(to)) {
      return value;
    }

    final inBase = value * categoryFactors[from]!;
    return inBase / categoryFactors[to]!;
  }

  static double _convertTemperature({
    required double value,
    required String from,
    required String to,
  }) {
    final celsius = switch (from) {
      '°C' => value,
      '°F' => (value - 32) * 5 / 9,
      'K' => value - 273.15,
      _ => value,
    };

    return switch (to) {
      '°C' => celsius,
      '°F' => celsius * 9 / 5 + 32,
      'K' => celsius + 273.15,
      _ => celsius,
    };
  }
}
