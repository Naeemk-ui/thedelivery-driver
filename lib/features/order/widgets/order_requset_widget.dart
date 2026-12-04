import 'package:sixam_mart_delivery/features/order/widgets/trip_card.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sixam_mart_delivery/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/address/controllers/address_controller.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/features/order/screens/order_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/order/screens/order_location_screen.dart';

class OrderRequestWidget extends StatelessWidget {
  final OrderModel orderModel;
  final int index;
  final bool fromDetailsPage;
  final Function onTap;
  const OrderRequestWidget(
      {super.key,
      required this.orderModel,
      required this.index,
      required this.onTap,
      this.fromDetailsPage = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parcel = orderModel.orderType == 'parcel';
    final profile = Get.find<ProfileController>();
    final pickupLat = double.tryParse(
        (parcel ? orderModel.deliveryAddress?.latitude : orderModel.storeLat) ??
            '');
    final pickupLng = double.tryParse((parcel
            ? orderModel.deliveryAddress?.longitude
            : orderModel.storeLng) ??
        '');
    final location = profile.recordLocationBody;
    final distance = pickupLat != null &&
            pickupLng != null &&
            pickupLat.isFinite &&
            pickupLng.isFinite &&
            pickupLat.abs() <= 90 &&
            pickupLng.abs() <= 180 &&
            location?.latitude != null &&
            location?.longitude != null
        ? Get.find<AddressController>()
            .getRestaurantDistance(LatLng(pickupLat, pickupLng))
        : null;
    final created = orderModel.createdAt?.replaceFirst('T', ' ');
    final showEarnings =
        Get.find<SplashController>().configModel?.showDmEarning == true &&
            profile.profileModel?.earnings == 1;
    final items = orderModel.detailsCount;
    final method = orderModel.paymentMethod;
    final pickup =
        parcel ? orderModel.deliveryAddress?.address : orderModel.storeAddress;
    final destination =
        (parcel ? orderModel.receiverDetails : orderModel.deliveryAddress)
            ?.address;
    final name =
        (parcel ? orderModel.parcelCategory?.name : orderModel.storeName) ??
            (parcel ? 'parcel' : 'no_store_data_found').tr;

    return GetBuilder<OrderController>(
        builder: (orderController) => TripCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                            '${(parcel ? 'delivery_id' : 'order_id').tr} #${orderModel.id ?? "—"}',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800)),
                        if (created != null &&
                            DateTime.tryParse(created) != null)
                          Text(
                              '${DateConverterHelper.timeDistanceInMin(created).clamp(0, 99999999)} ${'mins_ago'.tr}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant)),
                      ]),
                  const SizedBox(height: 18),
                  TripStop(
                      icon: parcel
                          ? Icons.inventory_2_outlined
                          : Icons.storefront_outlined,
                      label: 'pickup_from'.tr,
                      title: name,
                      address: pickup),
                  const SizedBox(height: 14),
                  TripStop(
                      icon: Icons.location_on_outlined,
                      label: 'deliver_to'.tr,
                      title: destination?.isNotEmpty == true
                          ? destination!
                          : 'address_unavailable'.tr),
                  const SizedBox(height: 5),
                  Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TextButton.icon(
                            icon: const Icon(Icons.map_outlined, size: 19),
                            label: Text('view_on_map'.tr),
                            onPressed: () => Get.to(() => OrderLocationScreen(
                                orderModel: orderModel,
                                orderController: orderController,
                                index: index,
                                onTap: onTap))),
                        if (distance != null && distance.isFinite)
                          Text(
                              '${distance > 1000 ? '1000+' : distance.toStringAsFixed(1)} ${'km_away_from_you'.tr}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant)),
                      ]),
                  Divider(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.16)),
                  const SizedBox(height: 5),
                  Wrap(
                      spacing: 9,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (method?.isNotEmpty == true)
                          TripStatus(
                              icon: method == 'cash_on_delivery'
                                  ? Icons.payments_outlined
                                  : Icons.account_balance_wallet_outlined,
                              label: (method == 'cash_on_delivery'
                                      ? 'cash_on_delivery'
                                      : method == 'wallet'
                                          ? 'wallet'
                                          : 'digitally_paid')
                                  .tr),
                        if (!parcel && items != null)
                          Text('$items ${(items == 1 ? 'item' : 'items').tr}',
                              style: theme.textTheme.bodyMedium),
                        if (showEarnings &&
                            orderModel.originalDeliveryCharge != null)
                          Text(
                              '${'earnings'.tr}  ${PriceConverterHelper.convertPrice(orderModel.originalDeliveryCharge! + (orderModel.dmTips ?? 0))}',
                              style: theme.textTheme.labelLarge
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                      ]),
                  const SizedBox(height: 12),
                  LayoutBuilder(builder: (context, constraints) {
                    final ignoreButton = OutlinedButton(
                        onPressed: () => Get.dialog(
                            ConfirmationDialogWidget(
                              icon: Images.warning,
                              title: 'are_you_sure_to_ignore'.tr,
                              description: parcel
                                  ? 'you_want_to_ignore_this_delivery'.tr
                                  : 'you_want_to_ignore_this_order'.tr,
                              onYesPressed: () {
                                if (Get.isSnackbarOpen) {
                                  Get.back();
                                }
                                orderController.ignoreOrder(orderModel.id);
                                Get.back();
                                showCustomSnackBar('order_ignored'.tr,
                                    isError: false);
                              },
                            ),
                            barrierDismissible: false),
                        child: Text('ignore'.tr));
                    final acceptButton = FilledButton(
                        onPressed: () => Get.dialog(
                            ConfirmationDialogWidget(
                              icon: Images.warning,
                              title: 'are_you_sure_to_accept'.tr,
                              description: parcel
                                  ? 'you_want_to_accept_this_delivery'.tr
                                  : 'you_want_to_accept_this_order'.tr,
                              onYesPressed: () {
                                orderController
                                    .acceptOrder(orderModel)
                                    .then((isSuccess) {
                                  if (isSuccess) {
                                    onTap();
                                    orderModel.orderStatus =
                                        (orderModel.orderStatus == 'pending' ||
                                                orderModel.orderStatus ==
                                                    'confirmed')
                                            ? 'accepted'
                                            : orderModel.orderStatus;
                                    Get.toNamed(
                                      RouteHelper.getOrderDetailsRoute(
                                          orderModel.id),
                                      arguments: OrderDetailsScreen(
                                        orderId: orderModel.id,
                                        isRunningOrder: true,
                                        orderIndex: orderController
                                                .currentOrderList!.length -
                                            1,
                                      ),
                                    );
                                  } else {
                                    Get.find<OrderController>()
                                        .getLatestOrders();
                                  }
                                });
                              },
                            ),
                            barrierDismissible: false),
                        child: Text('accept'.tr));
                    if (constraints.maxWidth < 230 ||
                        MediaQuery.textScalerOf(context).scale(14) > 23) {
                      return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            acceptButton,
                            const SizedBox(height: 6),
                            ignoreButton
                          ]);
                    }
                    return Row(children: [
                      Expanded(child: ignoreButton),
                      const SizedBox(width: 10),
                      Expanded(child: acceptButton)
                    ]);
                  }),
                ])));
  }
}
