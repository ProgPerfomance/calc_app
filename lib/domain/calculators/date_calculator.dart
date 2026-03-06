class DateDifferenceResult {
  const DateDifferenceResult({
    required this.days,
    required this.months,
    required this.years,
  });

  final int days;
  final int months;
  final int years;
}

class DateCalculator {
  static DateDifferenceResult difference(DateTime from, DateTime to) {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);

    final days = end.difference(start).inDays.abs();

    final min = start.isBefore(end) ? start : end;
    final max = start.isBefore(end) ? end : start;

    var years = max.year - min.year;
    var months = max.month - min.month;

    if (max.day < min.day) {
      months -= 1;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }

    return DateDifferenceResult(
      days: days,
      months: years * 12 + months,
      years: years,
    );
  }

  static DateTime add({
    required DateTime date,
    int years = 0,
    int months = 0,
    int days = 0,
  }) {
    final shifted = DateTime(date.year + years, date.month + months, date.day);

    return shifted.add(Duration(days: days));
  }
}
