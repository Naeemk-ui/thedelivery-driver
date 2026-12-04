import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/disbursement/domain/models/disbursement_report_model.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';

class PaymentInformationDialogWidget extends StatelessWidget {
  const PaymentInformationDialogWidget({super.key, required this.disbursement});
  final Disbursements disbursement;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = disbursement.disbursementAmount;
    final details = [
      (
        'payment_method',
        disbursement.withdrawMethod?.methodName ?? 'payment_method_deleted'.tr
      ),
      if (amount != null) ('amount', PriceConverterHelper.convertPrice(amount)),
      if (disbursement.disbursementId != null)
        ('disbursement_id', '#${disbursement.disbursementId}'),
      if (disbursement.status?.isNotEmpty == true)
        ('status', disbursement.status!.tr),
    ];
    return SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                    child: Text('payment_information'.tr,
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800))),
                IconButton(
                    tooltip:
                        MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close)),
              ]),
              for (final detail in details)
                Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(detail.$1.tr,
                              style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant)),
                          Text(detail.$2, style: theme.textTheme.titleMedium),
                        ])),
              if (disbursement.status == 'completed')
                Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                        'you_payment_has_been_completed_your_will_receive_the_amount_within_7_day_please_wait_till_then'
                            .tr,
                        style: theme.textTheme.bodyMedium)),
            ]));
  }
}
