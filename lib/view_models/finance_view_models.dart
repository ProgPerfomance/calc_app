import 'package:calc_app/domain/calculators/finance_calculators.dart';
import 'package:calc_app/view_models/value_utils.dart';
import 'package:flutter/material.dart';

class MortgageScenario {
  const MortgageScenario({
    required this.id,
    required this.title,
    required this.paymentType,
    required this.propertyPrice,
    required this.downPayment,
    required this.annualRate,
    required this.years,
    required this.result,
  });

  final String id;
  final String title;
  final PaymentType paymentType;
  final double propertyPrice;
  final double downPayment;
  final double annualRate;
  final int years;
  final MortgageResult result;
}

class LoanScenario {
  const LoanScenario({
    required this.id,
    required this.title,
    required this.amount,
    required this.annualRate,
    required this.months,
    required this.result,
  });

  final String id;
  final String title;
  final double amount;
  final double annualRate;
  final int months;
  final LoanResult result;
}

class MortgageViewModel extends ChangeNotifier {
  String propertyPrice = '';
  String downPayment = '';
  String annualRate = '';
  String years = '';
  PaymentType paymentType = PaymentType.annuity;

  MortgageResult? result;
  final List<MortgageScenario> scenarios = <MortgageScenario>[];

  int _scenarioCounter = 1;

  void calculate() {
    result = FinanceCalculators.calculateMortgage(
      propertyPrice: ValueUtils.parseDouble(propertyPrice),
      downPayment: ValueUtils.parseDouble(downPayment),
      annualRate: ValueUtils.parseDouble(annualRate),
      years: ValueUtils.parseInt(years),
      paymentType: paymentType,
    );
    notifyListeners();
  }

  void addScenario() {
    if (result == null) {
      return;
    }

    scenarios.insert(
      0,
      MortgageScenario(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: 'Сценарий ${_scenarioCounter++}',
        paymentType: paymentType,
        propertyPrice: ValueUtils.parseDouble(propertyPrice),
        downPayment: ValueUtils.parseDouble(downPayment),
        annualRate: ValueUtils.parseDouble(annualRate),
        years: ValueUtils.parseInt(years),
        result: result!,
      ),
    );

    notifyListeners();
  }

  void applyScenario(MortgageScenario scenario) {
    propertyPrice = ValueUtils.formatInputAmount(scenario.propertyPrice);
    downPayment = ValueUtils.formatInputAmount(scenario.downPayment);
    annualRate = ValueUtils.formatRate(scenario.annualRate);
    years = scenario.years.toString();
    paymentType = scenario.paymentType;
    result = scenario.result;
    notifyListeners();
  }

  void removeScenario(String id) {
    scenarios.removeWhere((scenario) => scenario.id == id);
    notifyListeners();
  }

  String buildShareText() {
    if (result == null) {
      return 'Ипотечный калькулятор\nНет рассчитанных данных';
    }

    final current = result!;
    final schedulePreview = _buildSchedulePreview(current.schedule);

    return [
      'Ипотечный калькулятор',
      'Стоимость: ${ValueUtils.formatAmount(ValueUtils.parseDouble(propertyPrice))}',
      'Первоначальный взнос: ${ValueUtils.formatAmount(ValueUtils.parseDouble(downPayment))}',
      'Ставка: ${annualRate.trim().isEmpty ? '0' : annualRate.trim()}%',
      'Срок: ${years.trim().isEmpty ? '0' : years.trim()} лет',
      'Тип: ${paymentType == PaymentType.annuity ? 'аннуитетный' : 'дифференцированный'}',
      '',
      'Ежемесячный платеж: ${ValueUtils.formatAmount(current.monthlyPayment)}',
      'Общая выплата: ${ValueUtils.formatAmount(current.totalPayment)}',
      'Переплата: ${ValueUtils.formatAmount(current.overpayment)}',
      '',
      'Первые платежи:',
      ...schedulePreview,
    ].join('\n');
  }
}

class LoanViewModel extends ChangeNotifier {
  String amount = '';
  String annualRate = '';
  String months = '';

  LoanResult? result;
  final List<LoanScenario> scenarios = <LoanScenario>[];

  int _scenarioCounter = 1;

  void calculate() {
    result = FinanceCalculators.calculateLoan(
      amount: ValueUtils.parseDouble(amount),
      annualRate: ValueUtils.parseDouble(annualRate),
      months: ValueUtils.parseInt(months),
    );
    notifyListeners();
  }

  void addScenario() {
    if (result == null) {
      return;
    }

    scenarios.insert(
      0,
      LoanScenario(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: 'Сценарий ${_scenarioCounter++}',
        amount: ValueUtils.parseDouble(amount),
        annualRate: ValueUtils.parseDouble(annualRate),
        months: ValueUtils.parseInt(months),
        result: result!,
      ),
    );

    notifyListeners();
  }

  void applyScenario(LoanScenario scenario) {
    amount = ValueUtils.formatInputAmount(scenario.amount);
    annualRate = ValueUtils.formatRate(scenario.annualRate);
    months = scenario.months.toString();
    result = scenario.result;
    notifyListeners();
  }

  void removeScenario(String id) {
    scenarios.removeWhere((scenario) => scenario.id == id);
    notifyListeners();
  }

  String buildShareText() {
    if (result == null) {
      return 'Кредитный калькулятор\nНет рассчитанных данных';
    }

    final current = result!;
    final schedulePreview = _buildSchedulePreview(current.schedule);

    return [
      'Кредитный калькулятор',
      'Сумма: ${ValueUtils.formatAmount(ValueUtils.parseDouble(amount))}',
      'Ставка: ${annualRate.trim().isEmpty ? '0' : annualRate.trim()}%',
      'Срок: ${months.trim().isEmpty ? '0' : months.trim()} мес',
      '',
      'Ежемесячный платеж: ${ValueUtils.formatAmount(current.monthlyPayment)}',
      'Общая выплата: ${ValueUtils.formatAmount(current.totalPayment)}',
      'Переплата: ${ValueUtils.formatAmount(current.overpayment)}',
      '',
      'Первые платежи:',
      ...schedulePreview,
    ].join('\n');
  }
}

class InvestmentViewModel extends ChangeNotifier {
  String initialCapital = '';
  String monthlyContribution = '';
  String annualYield = '';
  String years = '';

  InvestmentResult? result;

  void calculate() {
    result = FinanceCalculators.calculateInvestment(
      initialCapital: ValueUtils.parseDouble(initialCapital),
      monthlyContribution: ValueUtils.parseDouble(monthlyContribution),
      annualYield: ValueUtils.parseDouble(annualYield),
      years: ValueUtils.parseInt(years),
    );
    notifyListeners();
  }
}

List<String> _buildSchedulePreview(List<PaymentScheduleEntry> schedule) {
  if (schedule.isEmpty) {
    return const <String>['Нет данных'];
  }

  final previewCount = schedule.length < 5 ? schedule.length : 5;
  final preview = schedule.take(previewCount);

  return preview
      .map(
        (entry) =>
            '${entry.month}. платеж ${ValueUtils.formatAmount(entry.payment)}, '
            'проценты ${ValueUtils.formatAmount(entry.interest)}, '
            'долг ${ValueUtils.formatAmount(entry.principal)}',
      )
      .toList();
}
