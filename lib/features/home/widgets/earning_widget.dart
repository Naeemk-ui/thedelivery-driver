import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';

class EarningWidget extends StatelessWidget {
  const EarningWidget(
      {super.key,
      required this.balance,
      required this.today,
      required this.week,
      required this.month});
  final double? balance;
  final double? today;
  final double? week;
  final double? month;

  String money(double? value) =>
      value == null ? '—' : PriceConverterHelper.convertPrice(value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
        width: double.infinity,
        decoration: BoxDecoration(
            color: const Color(0xFF103648),
            borderRadius: BorderRadius.circular(18)),
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.account_balance_wallet_outlined,
                color: Color(0xFFBEEADD), size: 22),
            const SizedBox(width: 9),
            Expanded(
                child: Text('balance'.tr,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(color: Colors.white))),
          ]),
          const SizedBox(height: 6),
          Text(money(balance),
              style: theme.textTheme.headlineMedium
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFF426170)),
          LayoutBuilder(builder: (context, constraints) {
            final columns = constraints.maxWidth >= 450 &&
                    MediaQuery.textScalerOf(context).scale(14) < 20
                ? 3
                : 1;
            final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
            return Wrap(spacing: 10, runSpacing: 8, children: [
              for (final period in [
                ('today', today),
                ('this_week', week),
                ('this_month', month)
              ])
                SizedBox(
                    width: width,
                    child: columns == 1
                        ? Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: 10,
                            runSpacing: 2,
                            children: [
                                Text(period.$1.tr,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                        color: const Color(0xFFCBE4E2))),
                                Text(money(period.$2),
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700)),
                              ])
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                                Text(period.$1.tr,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                        color: const Color(0xFFCBE4E2))),
                                Text(money(period.$2),
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700)),
                              ])),
            ]);
          }),
        ]));
  }
}
