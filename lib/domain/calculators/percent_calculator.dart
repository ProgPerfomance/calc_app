class PercentCalculator {
  static double percentOf({required double base, required double percent}) {
    return base * percent / 100;
  }

  static double addPercent({required double base, required double percent}) {
    return base + percentOf(base: base, percent: percent);
  }

  static double subtractPercent({
    required double base,
    required double percent,
  }) {
    return base - percentOf(base: base, percent: percent);
  }

  static double whatPercent({required double part, required double whole}) {
    if (whole == 0) {
      return 0;
    }
    return part / whole * 100;
  }

  static double percentChange({required double from, required double to}) {
    if (from == 0) {
      return 0;
    }
    return (to - from) / from * 100;
  }
}
