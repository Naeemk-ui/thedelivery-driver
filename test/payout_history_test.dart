import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart_delivery/features/disbursement/controllers/disbursement_controller.dart';
import 'package:sixam_mart_delivery/features/disbursement/domain/models/disbursement_report_model.dart';
import 'package:sixam_mart_delivery/features/disbursement/domain/services/disbursement_service_interface.dart';

class _PayoutService extends Fake implements DisbursementServiceInterface {
  final pages = <int>[];
  final requests = <Completer<DisbursementReportModel?>>[];

  @override
  Future<DisbursementReportModel?> getDisbursementReport(int offset) {
    pages.add(offset);
    final result = Completer<DisbursementReportModel?>();
    requests.add(result);
    return result.future;
  }
}

void main() {
  test('payout API accepts decimal strings and numeric page metadata', () {
    final report = DisbursementReportModel.fromJson({
      'total_size': '1',
      'limit': 10,
      'offset': 1,
      'pending': '22.50',
      'completed': 10,
      'disbursements': [
        {'id': 10, 'disbursement_amount': '22.50'}
      ]
    });
    expect(report.totalSize, 1);
    expect(report.offset, '1');
    expect(report.pending, 22.5);
    expect(report.completed, 10);
    expect(report.disbursements!.single.disbursementAmount, 22.5);
  });

  test(
      'payouts keep the first page through retry and merge an overlapping next page once',
      () async {
    final service = _PayoutService();
    final controller =
        DisbursementController(disbursementServiceInterface: service);
    final first = controller.getDisbursementReport(1);
    await controller.getDisbursementReport(1);
    service.requests.last.complete(DisbursementReportModel(
        totalSize: 2, disbursements: [Disbursements(id: 10)]));
    await first;
    final failed = controller.getDisbursementReport(2);
    service.requests.last.complete(null);
    await failed;
    expect(controller.reportFailedPage, 2);
    expect(controller.disbursementReportModel!.disbursements!.single.id, 10);
    final retry = controller.getDisbursementReport(2);
    service.requests.last.complete(DisbursementReportModel(
        totalSize: 2,
        disbursements: [Disbursements(id: 10), Disbursements(id: 9)]));
    await retry;
    expect(controller.reportFailed, isFalse);
    expect(controller.reportPage, 2);
    expect(
        controller.disbursementReportModel!.disbursements!.map((row) => row.id),
        [10, 9]);
    expect(service.pages, [1, 2, 2]);
  });
}
