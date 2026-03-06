import 'package:calc_app/domain/calculators/finance_calculators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FinanceCalculators', () {
    test('mortgage annuity schedule is mathematically consistent', () {
      const propertyPrice = 12000000.0;
      const downPayment = 2000000.0;
      const annualRate = 10.0;
      const years = 20;

      final result = FinanceCalculators.calculateMortgage(
        propertyPrice: propertyPrice,
        downPayment: downPayment,
        annualRate: annualRate,
        years: years,
        paymentType: PaymentType.annuity,
      );

      final loan = propertyPrice - downPayment;
      final principalSum = result.schedule.fold<double>(
        0,
        (sum, row) => sum + row.principal,
      );
      final paymentSum = result.schedule.fold<double>(
        0,
        (sum, row) => sum + row.payment,
      );

      expect(result.schedule.length, years * 12);
      expect((principalSum - loan).abs(), lessThan(0.01));
      expect((paymentSum - result.totalPayment).abs(), lessThan(0.01));
      expect(
        (result.totalPayment - loan - result.overpayment).abs(),
        lessThan(0.01),
      );
      expect((result.firstPayment - result.lastPayment).abs(), lessThan(0.01));
      expect(
        (result.monthlyPayment - result.firstPayment).abs(),
        lessThan(0.01),
      );
    });

    test('mortgage differentiated payments decrease over time', () {
      const propertyPrice = 12000000.0;
      const downPayment = 2000000.0;
      const annualRate = 10.0;
      const years = 20;

      final result = FinanceCalculators.calculateMortgage(
        propertyPrice: propertyPrice,
        downPayment: downPayment,
        annualRate: annualRate,
        years: years,
        paymentType: PaymentType.differentiated,
      );

      final loan = propertyPrice - downPayment;
      final principalSum = result.schedule.fold<double>(
        0,
        (sum, row) => sum + row.principal,
      );

      expect(result.firstPayment, greaterThan(result.lastPayment));
      expect((principalSum - loan).abs(), lessThan(0.01));
      expect(
        (result.totalPayment - loan - result.overpayment).abs(),
        lessThan(0.01),
      );
    });

    test('loan annuity known benchmark value', () {
      final result = FinanceCalculators.calculateLoan(
        amount: 1000000,
        annualRate: 12,
        months: 120,
      );

      expect(result.monthlyPayment, closeTo(14347.09, 0.05));
      expect((result.firstPayment - result.lastPayment).abs(), lessThan(0.01));
    });
  });
}
