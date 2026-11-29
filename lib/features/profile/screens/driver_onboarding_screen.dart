import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/profile/domain/models/driver_onboarding_model.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

class DriverOnboardingScreen extends StatefulWidget {
  const DriverOnboardingScreen({super.key});

  @override
  State<DriverOnboardingScreen> createState() => _DriverOnboardingScreenState();
}

class _DriverOnboardingScreenState extends State<DriverOnboardingScreen> {
  @override
  void initState() {
    super.initState();
    Get.find<ProfileController>().getOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarWidget(title: 'Verification documents'),
      body: GetBuilder<ProfileController>(builder: (controller) {
        final DriverOnboardingModel? onboarding = controller.onboarding;
        if (onboarding == null && controller.onboardingLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (onboarding == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('We couldn’t load your verification status.', textAlign: TextAlign.center),
                TextButton(onPressed: controller.getOnboarding, child: const Text('Try again')),
              ]),
            ),
          );
        }
        final workDocuments = onboarding.documents.where((document) => document.requiredForWork);
        final waitingForReview = workDocuments.isNotEmpty && workDocuments.every(
          (document) => const {'pending', 'manual_review', 'approved'}.contains(document.status),
        );
        final (title, description) = switch ((onboarding.canWork, onboarding.payoutLocked, waitingForReview)) {
          (true, false, _) => ('Verification complete', 'Your documents are approved and payouts are available.'),
          (true, true, _) => ('Withdrawals are locked', 'You can take deliveries. Complete the outstanding verification steps to enable payouts.'),
          (false, _, true) => ('Documents received', 'We’ll update your application here after your documents are checked.'),
          (false, _, false) => ('Verification required to start driving', 'Upload a clear licence photo and proof of address, or replace the files marked for changes.'),
        };

        return Stack(children: [
          RefreshIndicator(
            onRefresh: controller.getOnboarding,
            child: ListView(
              padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
              children: [
                Container(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                  decoration: BoxDecoration(
                    color: onboarding.payoutLocked
                        ? Colors.orange.withValues(alpha: 0.10)
                        : Colors.green.withValues(alpha: 0.10),
                    borderRadius:
                        BorderRadius.circular(Dimensions.radiusDefault),
                    border: Border.all(
                      color: onboarding.payoutLocked
                          ? Colors.orange
                          : Colors.green,
                    ),
                  ),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: robotoBold.copyWith(
                              fontSize: Dimensions.fontSizeLarge),
                        ),
                        const SizedBox(
                            height: Dimensions.paddingSizeExtraSmall),
                        Text(
                          description,
                          style: robotoRegular,
                        ),
                        if (onboarding.daysRemaining != null &&
                            onboarding.payoutLocked)
                          Padding(
                            padding: const EdgeInsets.only(
                                top: Dimensions.paddingSizeExtraSmall),
                            child: Text(
                                '${onboarding.daysRemaining} days remaining',
                                style: robotoMedium),
                          ),
                      ]),
                ),
                const SizedBox(height: Dimensions.paddingSizeLarge),
                ...onboarding.documents.map(
                    (document) => _documentTile(context, controller, document)),
                Container(
                  margin: const EdgeInsets.only(
                      top: Dimensions.paddingSizeExtraSmall),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius:
                        BorderRadius.circular(Dimensions.radiusDefault),
                    border: Border.all(
                      color: Theme.of(context)
                          .disabledColor
                          .withValues(alpha: 0.25),
                    ),
                  ),
                  child: CheckboxListTile(
                    value: onboarding.externalVerificationConsent,
                    onChanged: controller.onboardingLoading
                        ? null
                        : (value) =>
                            controller.setOnboardingConsent(value ?? false),
                    title: const Text('Assisted document checks'),
                    subtitle: const Text(
                      'Allow a limited, redacted text extract to be checked securely. Full document images are not sent.',
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: Dimensions.paddingSizeSmall,
                      vertical: Dimensions.paddingSizeExtraSmall,
                    ),
                  ),
                ),
                if (onboarding.canWork) ...[
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  FilledButton(
                    onPressed: () async {
                      final auth = Get.find<AuthController>();
                      await auth.setDriverReviewRequired(false);
                      auth.updateToken();
                      await controller.getProfile();
                      Get.offAllNamed(RouteHelper.getInitialRoute());
                    },
                    child: const Text('Continue to dashboard'),
                  ),
                ],
                const SizedBox(height: Dimensions.paddingSizeLarge),
                Text(
                  'Documents are stored privately. Only limited extracted text is used for verification. Photos must be clear and show the full document.',
                  style: robotoRegular.copyWith(
                      color: Theme.of(context).disabledColor),
                ),
              ],
            ),
          ),
          if (controller.onboardingLoading)
            const Positioned.fill(
                child: ColoredBox(
              color: Color(0x33000000),
              child: Center(child: CircularProgressIndicator()),
            )),
        ]);
      }),
    );
  }

  Widget _documentTile(BuildContext context, ProfileController controller,
      DriverDocumentModel document) {
    final bool approved = document.status == 'approved';
    final bool queued = document.status == 'pending' || document.status == 'manual_review';
    final Color statusColor = approved
        ? Colors.green
        : queued
            ? Colors.orange
            : Colors.red;
    final statusText = switch (document.status) {
      'pending' || 'manual_review' => 'In review',
      'approved' => 'Approved',
      'rejected' => 'Needs changes',
      _ => 'Upload needed',
    };

    return Container(
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(
            color: Theme.of(context).disabledColor.withValues(alpha: 0.25)),
      ),
      child: Row(children: [
        Icon(approved ? Icons.verified : Icons.description_outlined,
            color: statusColor),
        const SizedBox(width: Dimensions.paddingSizeSmall),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(document.label, style: robotoMedium),
          Text(statusText.capitalizeFirst ?? statusText,
              style: robotoRegular.copyWith(color: statusColor)),
          if (document.rejectionReason?.isNotEmpty == true)
            Text(document.rejectionReason!,
                style: robotoRegular.copyWith(color: Colors.red)),
        ])),
        if (document.uploaded && !approved && !queued)
          IconButton(
            onPressed: () => controller.uploadOnboardingDocument(document.type),
            icon: const Icon(Icons.upload_file),
            tooltip: 'Upload document',
          ),
        if (!document.uploaded)
          TextButton.icon(
            onPressed: () => controller.uploadOnboardingDocument(document.type),
            icon: const Icon(Icons.upload_file),
            label: const Text('Upload'),
          ),
      ]),
    );
  }
}
