import 'package:sixam_mart_delivery/features/order/widgets/trip_card.dart';
import 'package:sixam_mart_delivery/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/features/order/widgets/history_order_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _scrollController = ScrollController();
  final _orders = Get.find<OrderController>();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMore);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _orders.getCompletedOrders(1);
    });
  }

  void _loadMore() {
    if (_scrollController.position.extentAfter < 120 &&
        !_orders.paginate &&
        _orders.failedHistoryPage == null &&
        _orders.offset * 10 < (_orders.pageSize ?? 0)) {
      _orders.getCompletedOrders(_orders.offset + 1);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
          title: 'trip_history'.tr, isBackButtonExist: false),
      body: GetBuilder<OrderController>(builder: (controller) {
        final orders = controller.completedOrderList;
        final failedPage = controller.failedHistoryPage;
        if (orders == null && failedPage == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final hasFooter = failedPage != null || controller.paginate;
        final count = orders?.length ?? 0;
        return RefreshIndicator(
          onRefresh: () => controller.getCompletedOrders(1),
          child: ListView.builder(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            itemCount: count == 0 ? 1 : count + (hasFooter ? 1 : 0),
            itemBuilder: (context, index) {
              if (index < count) {
                return HistoryOrderWidget(
                    orderModel: orders![index], isRunning: false, index: index);
              }
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: failedPage != null
                      ? TextButton.icon(
                          icon: const Icon(Icons.refresh),
                          label: Text('retry_order_history'.tr),
                          onPressed: () =>
                              controller.getCompletedOrders(failedPage),
                        )
                      : controller.paginate
                          ? const CircularProgressIndicator()
                          : TripEmptyState(
                              icon: Icons.route_outlined,
                              title: 'no_order_found'.tr,
                              message: 'trip_refresh_hint'.tr),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
