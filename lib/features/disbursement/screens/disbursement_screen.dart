import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/features/disbursement/controllers/disbursement_controller.dart';
import 'package:sixam_mart_delivery/features/disbursement/domain/models/disbursement_report_model.dart';
import 'package:sixam_mart_delivery/features/disbursement/widgets/disbursement_status_card_widget.dart';
import 'package:sixam_mart_delivery/features/disbursement/widgets/payment_information_dialog_widget.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';

class DisbursementScreen extends StatefulWidget {
  const DisbursementScreen({super.key});
  @override
  State<DisbursementScreen> createState() => _DisbursementScreenState();
}

class _DisbursementScreenState extends State<DisbursementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Get.find<DisbursementController>().getDisbursementReport(1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
        appBar: CustomAppBarWidget(title: 'driver_payouts'.tr),
        body: GetBuilder<DisbursementController>(builder: (controller) {
          final report = controller.disbursementReportModel;
          if (report == null) {
            if (controller.reportFailed) {
              return Center(
                  child: TextButton.icon(
                      onPressed: () => controller.getDisbursementReport(1),
                      icon: const Icon(Icons.refresh),
                      label: Text('retry'.tr)));
            }
            return const Center(child: CircularProgressIndicator());
          }
          final rows = report.disbursements ?? <Disbursements>[];
          return RefreshIndicator(
              onRefresh: () => controller.getDisbursementReport(1),
              child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  itemCount: rows.length + 2,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Card(
                                elevation: 0,
                                color: theme.cardColor,
                                margin: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    side: BorderSide(
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.16))),
                                child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 6),
                                    child: Column(children: [
                                      DisbursementStatusCardWidget(
                                          amount: report.pending,
                                          label: 'pending'.tr,
                                          explanation: 'pending_message'.tr,
                                          icon: Icons.schedule_rounded,
                                          color: theme.primaryColor),
                                      Divider(
                                          height: 1,
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.16)),
                                      DisbursementStatusCardWidget(
                                          amount: report.completed,
                                          label: 'completed'.tr,
                                          explanation: 'completed_message'.tr,
                                          icon: Icons
                                              .check_circle_outline_rounded,
                                          color: theme.brightness ==
                                                  Brightness.dark
                                              ? const Color(0xFF77DCB3)
                                              : const Color(0xFF146447)),
                                      Divider(
                                          height: 1,
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.16)),
                                      DisbursementStatusCardWidget(
                                          amount: report.canceled,
                                          label: 'canceled'.tr,
                                          explanation:
                                              'cancellation_message'.tr,
                                          icon: Icons.block_outlined,
                                          color: theme.colorScheme.error),
                                    ]))),
                            const SizedBox(height: 24),
                            Text('payout_history'.tr,
                                style: theme.textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800)),
                            const SizedBox(height: 8),
                          ]);
                    }
                    if (index == rows.length + 1) {
                      if (controller.reportLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (controller.reportFailed ||
                          rows.length < (report.totalSize ?? rows.length)) {
                        return TextButton.icon(
                            onPressed: () => controller.getDisbursementReport(
                                controller.reportFailedPage ??
                                    controller.reportPage + 1),
                            icon: Icon(controller.reportFailed
                                ? Icons.refresh
                                : Icons.expand_more),
                            label: Text((controller.reportFailed
                                    ? 'retry'
                                    : 'older_payouts')
                                .tr));
                      }
                      return rows.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(24),
                              child: Center(
                                  child: Text('no_history_available'.tr)))
                          : const SizedBox.shrink();
                    }
                    final payout = rows[index - 1];
                    final date = DateTime.tryParse(payout.createdAt ?? '');
                    return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        elevation: 0,
                        color: theme.cardColor,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.16))),
                        child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => showDialog(
                                context: context,
                                builder: (_) => Dialog(
                                    child: PaymentInformationDialogWidget(
                                        disbursement: payout))),
                            child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(children: [
                                        Expanded(
                                            child: Text(
                                                payout.disbursementAmount ==
                                                        null
                                                    ? '—'
                                                    : PriceConverterHelper
                                                        .convertPrice(payout
                                                            .disbursementAmount),
                                                style: theme
                                                    .textTheme.titleMedium
                                                    ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w800))),
                                        const Icon(Icons.chevron_right_rounded),
                                      ]),
                                      Text(
                                          payout.withdrawMethod?.methodName ??
                                              'payment_method_deleted'.tr,
                                          style: theme.textTheme.bodyMedium),
                                      const SizedBox(height: 5),
                                      Wrap(
                                          spacing: 12,
                                          runSpacing: 4,
                                          children: [
                                            if (payout.status?.isNotEmpty ==
                                                true)
                                              Text(payout.status!.tr,
                                                  style: theme
                                                      .textTheme.labelLarge),
                                            if (date != null)
                                              Text(
                                                  DateConverterHelper
                                                      .estimatedDate(date),
                                                  style: theme
                                                      .textTheme.bodySmall),
                                          ]),
                                    ]))));
                  }));
        }));
  }
}
