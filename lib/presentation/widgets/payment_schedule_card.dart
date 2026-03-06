import 'package:calc_app/domain/calculators/finance_calculators.dart';
import 'package:calc_app/view_models/value_utils.dart';
import 'package:flutter/material.dart';

class PaymentScheduleCard extends StatelessWidget {
  const PaymentScheduleCard({
    super.key,
    required this.entries,
    this.title = 'График платежей (помесячно)',
  });

  final List<PaymentScheduleEntry> entries;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFE8EEF6),
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: const Row(
                children: <Widget>[
                  SizedBox(
                    width: 36,
                    child: Text('№', style: TextStyle(fontSize: 12)),
                  ),
                  Expanded(
                    child: Text('Платеж', style: TextStyle(fontSize: 12)),
                  ),
                  Expanded(child: Text('Долг', style: TextStyle(fontSize: 12))),
                  Expanded(
                    child: Text('Проц.', style: TextStyle(fontSize: 12)),
                  ),
                  Expanded(
                    child: Text('Остаток', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: entries.length,
              separatorBuilder: (_, _) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final item = entries[index];
                final isEven = index.isEven;

                return Container(
                  decoration: BoxDecoration(
                    color: isEven ? const Color(0xFFF7FAFF) : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE6EDF5)),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: Row(
                    children: <Widget>[
                      SizedBox(width: 36, child: Text('${item.month}')),
                      Expanded(
                        child: Text(
                          ValueUtils.formatAmount(item.payment),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          ValueUtils.formatAmount(item.principal),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          ValueUtils.formatAmount(item.interest),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          ValueUtils.formatAmount(item.balance),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
