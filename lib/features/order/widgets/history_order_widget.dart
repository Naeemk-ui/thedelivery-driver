import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/features/order/screens/order_details_screen.dart';
import 'package:sixam_mart_delivery/features/order/widgets/trip_card.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';

class HistoryOrderWidget extends StatelessWidget {
  const HistoryOrderWidget(
      {super.key,
      required this.orderModel,
      required this.isRunning,
      required this.index});
  final OrderModel orderModel;
  final bool isRunning;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parcel = orderModel.orderType == 'parcel';
    final status = orderModel.orderStatus;
    final time = orderModel.createdAt;
    final name =
        parcel ? orderModel.parcelCategory?.name : orderModel.storeName;
    final canceled = status == 'canceled' || status == 'failed';
    final success = status == 'delivered';
    final color = canceled
        ? theme.colorScheme.error
        : success
            ? (theme.brightness == Brightness.dark
                ? const Color(0xFF77DCB3)
                : const Color(0xFF146447))
            : theme.primaryColor;
    return TripCard(
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => OrderDetailsScreen(
                    orderId: orderModel.id,
                    isRunningOrder: isRunning,
                    orderIndex: index))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(
                    '${(parcel ? 'delivery_id' : 'order_id').tr} #${orderModel.id ?? "—"}',
                    style: theme.textTheme.labelLarge
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
            const Icon(Icons.chevron_right_rounded),
          ]),
          const SizedBox(height: 9),
          Text(name ?? (parcel ? 'parcel' : 'no_store_data_found').tr,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800, height: 1.15)),
          const SizedBox(height: 12),
          Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (status?.isNotEmpty == true)
                  TripStatus(
                      label: status!.tr,
                      icon: canceled
                          ? Icons.cancel_outlined
                          : success
                              ? Icons.check_circle_outline_rounded
                              : Icons.local_shipping_outlined,
                      color: color),
                if (time != null && DateTime.tryParse(time) != null)
                  Text(
                      DateConverterHelper.dateTimeStringToDateTime(
                          time.replaceFirst('T', ' ')),
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
              ]),
        ]));
  }
}
