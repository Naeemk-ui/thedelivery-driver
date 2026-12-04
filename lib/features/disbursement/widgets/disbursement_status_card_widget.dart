import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';

class DisbursementStatusCardWidget extends StatelessWidget {
  const DisbursementStatusCardWidget(
      {super.key,
      required this.amount,
      required this.label,
      required this.explanation,
      required this.icon,
      required this.color});
  final double? amount;
  final String label;
  final String explanation;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(children: [
          DecoratedBox(
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10)),
              child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(icon, size: 20, color: color))),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(label,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                Text(
                    amount == null
                        ? '—'
                        : PriceConverterHelper.convertPrice(amount),
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ])),
          Tooltip(
              message: explanation,
              triggerMode: TooltipTriggerMode.tap,
              child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(Icons.info_outline,
                      size: 20, color: theme.colorScheme.onSurfaceVariant))),
        ]));
  }
}
