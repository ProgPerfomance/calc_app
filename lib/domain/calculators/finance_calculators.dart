import 'dart:math' as math;

enum PaymentType { annuity, differentiated }

class PaymentScheduleEntry {
  const PaymentScheduleEntry({
    required this.month,
    required this.payment,
    required this.principal,
    required this.interest,
    required this.balance,
  });

  final int month;
  final double payment;
  final double principal;
  final double interest;
  final double balance;
}

class MortgageResult {
  const MortgageResult({
    required this.monthlyPayment,
    required this.firstPayment,
    required this.lastPayment,
    required this.totalPayment,
    required this.overpayment,
    required this.schedule,
  });

  final double monthlyPayment;
  final double firstPayment;
  final double lastPayment;
  final double totalPayment;
  final double overpayment;
  final List<PaymentScheduleEntry> schedule;
}

class LoanResult {
  const LoanResult({
    required this.monthlyPayment,
    required this.firstPayment,
    required this.lastPayment,
    required this.totalPayment,
    required this.overpayment,
    required this.schedule,
  });

  final double monthlyPayment;
  final double firstPayment;
  final double lastPayment;
  final double totalPayment;
  final double overpayment;
  final List<PaymentScheduleEntry> schedule;
}

class InvestmentPoint {
  const InvestmentPoint({required this.month, required this.amount});

  final int month;
  final double amount;
}

class InvestmentResult {
  const InvestmentResult({
    required this.finalAmount,
    required this.totalContributions,
    required this.profit,
    required this.growth,
  });

  final double finalAmount;
  final double totalContributions;
  final double profit;
  final List<InvestmentPoint> growth;
}

class FinanceCalculators {
  static MortgageResult calculateMortgage({
    required double propertyPrice,
    required double downPayment,
    required double annualRate,
    required int years,
    required PaymentType paymentType,
  }) {
    final loanAmount = propertyPrice - downPayment;
    final months = years * 12;

    if (loanAmount <= 0 || months <= 0) {
      return const MortgageResult(
        monthlyPayment: 0,
        firstPayment: 0,
        lastPayment: 0,
        totalPayment: 0,
        overpayment: 0,
        schedule: <PaymentScheduleEntry>[],
      );
    }

    final monthlyRate = annualRate / 12 / 100;

    if (paymentType == PaymentType.annuity) {
      if (monthlyRate == 0) {
        final schedule = _buildZeroRateSchedule(
          amount: loanAmount,
          months: months,
        );
        final total = _sumPayments(schedule);

        return MortgageResult(
          monthlyPayment: schedule.first.payment,
          firstPayment: schedule.first.payment,
          lastPayment: schedule.last.payment,
          totalPayment: total,
          overpayment: total - loanAmount,
          schedule: schedule,
        );
      }

      final factor =
          monthlyRate *
          math.pow(1 + monthlyRate, months) /
          (math.pow(1 + monthlyRate, months) - 1);
      final monthlyPayment = loanAmount * factor;

      var rest = loanAmount;
      final schedule = <PaymentScheduleEntry>[];

      for (var month = 1; month <= months; month++) {
        final interest = rest * monthlyRate;
        var principal = monthlyPayment - interest;
        var payment = monthlyPayment;

        if (month == months) {
          principal = rest;
          payment = principal + interest;
        }

        rest -= principal;
        if (rest.abs() < 1e-8) {
          rest = 0;
        }

        schedule.add(
          PaymentScheduleEntry(
            month: month,
            payment: payment,
            principal: principal,
            interest: interest,
            balance: rest,
          ),
        );
      }

      final total = _sumPayments(schedule);
      return MortgageResult(
        monthlyPayment: monthlyPayment,
        firstPayment: schedule.first.payment,
        lastPayment: schedule.last.payment,
        totalPayment: total,
        overpayment: total - loanAmount,
        schedule: schedule,
      );
    }

    final principalPayment = loanAmount / months;
    var rest = loanAmount;
    final schedule = <PaymentScheduleEntry>[];

    for (var month = 1; month <= months; month++) {
      final interest = rest * monthlyRate;
      final principal = month == months ? rest : principalPayment;
      final payment = principal + interest;

      rest -= principal;
      if (rest.abs() < 1e-8) {
        rest = 0;
      }

      schedule.add(
        PaymentScheduleEntry(
          month: month,
          payment: payment,
          principal: principal,
          interest: interest,
          balance: rest,
        ),
      );
    }

    final total = _sumPayments(schedule);
    final monthlyAverage = total / months;

    return MortgageResult(
      monthlyPayment: monthlyAverage,
      firstPayment: schedule.first.payment,
      lastPayment: schedule.last.payment,
      totalPayment: total,
      overpayment: total - loanAmount,
      schedule: schedule,
    );
  }

  static LoanResult calculateLoan({
    required double amount,
    required double annualRate,
    required int months,
  }) {
    if (amount <= 0 || months <= 0) {
      return const LoanResult(
        monthlyPayment: 0,
        firstPayment: 0,
        lastPayment: 0,
        totalPayment: 0,
        overpayment: 0,
        schedule: <PaymentScheduleEntry>[],
      );
    }

    final monthlyRate = annualRate / 12 / 100;

    if (monthlyRate == 0) {
      final schedule = _buildZeroRateSchedule(amount: amount, months: months);
      final total = _sumPayments(schedule);
      return LoanResult(
        monthlyPayment: schedule.first.payment,
        firstPayment: schedule.first.payment,
        lastPayment: schedule.last.payment,
        totalPayment: total,
        overpayment: total - amount,
        schedule: schedule,
      );
    }

    final factor =
        monthlyRate *
        math.pow(1 + monthlyRate, months) /
        (math.pow(1 + monthlyRate, months) - 1);
    final monthlyPayment = amount * factor;

    var rest = amount;
    final schedule = <PaymentScheduleEntry>[];

    for (var month = 1; month <= months; month++) {
      final interest = rest * monthlyRate;
      var principal = monthlyPayment - interest;
      var payment = monthlyPayment;

      if (month == months) {
        principal = rest;
        payment = principal + interest;
      }

      rest -= principal;
      if (rest.abs() < 1e-8) {
        rest = 0;
      }

      schedule.add(
        PaymentScheduleEntry(
          month: month,
          payment: payment,
          principal: principal,
          interest: interest,
          balance: rest,
        ),
      );
    }

    final total = _sumPayments(schedule);
    return LoanResult(
      monthlyPayment: monthlyPayment,
      firstPayment: schedule.first.payment,
      lastPayment: schedule.last.payment,
      totalPayment: total,
      overpayment: total - amount,
      schedule: schedule,
    );
  }

  static InvestmentResult calculateInvestment({
    required double initialCapital,
    required double monthlyContribution,
    required double annualYield,
    required int years,
  }) {
    final months = years * 12;
    final monthlyRate = annualYield / 12 / 100;

    var current = initialCapital;
    final growth = <InvestmentPoint>[
      InvestmentPoint(month: 0, amount: current),
    ];

    for (var month = 1; month <= months; month++) {
      current += monthlyContribution;
      current *= (1 + monthlyRate);
      growth.add(InvestmentPoint(month: month, amount: current));
    }

    final totalContributions = initialCapital + (monthlyContribution * months);
    return InvestmentResult(
      finalAmount: current,
      totalContributions: totalContributions,
      profit: current - totalContributions,
      growth: growth,
    );
  }

  static List<PaymentScheduleEntry> _buildZeroRateSchedule({
    required double amount,
    required int months,
  }) {
    final payment = amount / months;
    var rest = amount;
    final schedule = <PaymentScheduleEntry>[];

    for (var month = 1; month <= months; month++) {
      final principal = month == months ? rest : payment;
      rest -= principal;
      if (rest.abs() < 1e-8) {
        rest = 0;
      }

      schedule.add(
        PaymentScheduleEntry(
          month: month,
          payment: principal,
          principal: principal,
          interest: 0,
          balance: rest,
        ),
      );
    }

    return schedule;
  }

  static double _sumPayments(List<PaymentScheduleEntry> schedule) {
    return schedule.fold(0, (sum, entry) => sum + entry.payment);
  }
}
