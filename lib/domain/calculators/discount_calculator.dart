class DiscountResult {
  const DiscountResult({required this.finalPrice, required this.saving});

  final double finalPrice;
  final double saving;
}

class DiscountCalculator {
  static DiscountResult calculate({
    required double price,
    required double discountPercent,
  }) {
    final saving = price * discountPercent / 100;
    return DiscountResult(finalPrice: price - saving, saving: saving);
  }
}
