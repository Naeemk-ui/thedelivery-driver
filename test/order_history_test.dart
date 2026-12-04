import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart_delivery/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/features/order/domain/services/order_service_interface.dart';

class _Orders extends Fake implements OrderServiceInterface {
  final calls = <int>[];
  final results = <Completer<PaginatedOrderModel?>>[];

  @override
  Future<PaginatedOrderModel?> getCompletedOrderList(int offset) {
    calls.add(offset);
    final request = Completer<PaginatedOrderModel?>();
    results.add(request);
    return request.future;
  }
}

PaginatedOrderModel _page(int id) =>
    PaginatedOrderModel(totalSize: 30, orders: [OrderModel(id: id)]);

void main() {
  test('retry keeps loaded history and reuses the failed offset', () async {
    final service = _Orders();
    final orders = OrderController(orderServiceInterface: service);
    final first = orders.getCompletedOrders(1);
    await orders.getCompletedOrders(1);
    service.results.single.complete(_page(12));
    await first;
    final failed = orders.getCompletedOrders(2);
    service.results.last.complete(null);
    await failed;
    expect(orders.completedOrderList!.single.id, 12);
    expect(orders.failedHistoryPage, 2);
    expect(orders.paginate, isFalse);
    final retry = orders.getCompletedOrders(2);
    service.results.last.complete(_page(24));
    await retry;
    expect(service.calls, [1, 2, 2]);
    expect(orders.completedOrderList!.map((order) => order.id), [12, 24]);
    expect(orders.failedHistoryPage, isNull);
  });

  test('an old next page cannot overwrite a refreshed history', () async {
    final service = _Orders();
    final orders = OrderController(orderServiceInterface: service);
    final initial = orders.getCompletedOrders(1);
    service.results.first.complete(_page(1));
    await initial;
    final older = orders.getCompletedOrders(2);
    final refresh = orders.getCompletedOrders(1);
    service.results[2].complete(_page(7));
    await refresh;
    service.results[1].complete(_page(2));
    await older;
    expect(orders.completedOrderList!.single.id, 7);
    expect(orders.offset, 1);
  });
}
