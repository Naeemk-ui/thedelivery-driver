import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/models/config_model.dart';
import 'package:sixam_mart_delivery/features/address/controllers/address_controller.dart';
import 'package:sixam_mart_delivery/features/address/domain/models/record_location_body_model.dart';
import 'package:sixam_mart_delivery/features/address/domain/services/address_service_interface.dart';
import 'package:sixam_mart_delivery/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_delivery/features/auth/domain/services/auth_service_interface.dart';
import 'package:sixam_mart_delivery/features/disbursement/controllers/disbursement_controller.dart';
import 'package:sixam_mart_delivery/features/disbursement/domain/models/disbursement_report_model.dart';
import 'package:sixam_mart_delivery/features/disbursement/domain/services/disbursement_service_interface.dart';
import 'package:sixam_mart_delivery/features/disbursement/screens/disbursement_screen.dart';
import 'package:sixam_mart_delivery/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/features/order/domain/services/order_service_interface.dart';
import 'package:sixam_mart_delivery/features/order/widgets/history_order_widget.dart';
import 'package:sixam_mart_delivery/features/order/widgets/order_requset_widget.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/profile/domain/models/profile_model.dart';
import 'package:sixam_mart_delivery/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_delivery/theme/light_theme.dart';
import 'package:sixam_mart_delivery/features/home/widgets/earning_widget.dart';

class _SplashService extends Fake implements SplashServiceInterface {}

class _Splash extends SplashController {
  _Splash() : super(splashServiceInterface: _SplashService());
  @override
  ConfigModel get configModel => ConfigModel(
      currencySymbol: 'R',
      digitAfterDecimalPoint: 2,
      timeformat: '24',
      showDmEarning: true);
  @override
  DateTime get currentTime => DateTime(2026, 12, 4, 9, 30);
}

class _Auth extends Fake implements AuthServiceInterface {
  @override
  bool isNotificationActive() => false;
  @override
  bool isLoggedIn() => false;
}

class _ProfileService extends Fake implements ProfileServiceInterface {}

class _Profile extends ProfileController {
  _Profile() : super(profileServiceInterface: _ProfileService());
  @override
  ProfileModel get profileModel => ProfileModel(earnings: 1);
  @override
  RecordLocationBodyModel get recordLocationBody =>
      RecordLocationBodyModel(latitude: -26.21, longitude: 28.04);
}

class _Address extends Fake implements AddressServiceInterface {}

class _Orders extends Fake implements OrderServiceInterface {}

class _Payouts extends Fake implements DisbursementServiceInterface {
  @override
  Future<DisbursementReportModel?> getDisbursementReport(int offset) async =>
      DisbursementReportModel(
          pending: 480,
          completed: 1925.75,
          canceled: 0,
          disbursements: [
            Disbursements(
                id: 1102,
                disbursementAmount: 480,
                status: 'pending',
                createdAt: '2026-12-04T09:20:00.000Z',
                withdrawMethod: WithdrawMethod(methodName: 'Bank transfer')),
            Disbursements(
                id: 1101,
                disbursementAmount: 1925.75,
                status: 'completed',
                createdAt: '2026-11-27T09:20:00.000Z',
                withdrawMethod: WithdrawMethod(methodName: 'Bank transfer')),
          ]);
}

final sample = OrderModel(
    id: 10482,
    storeName: 'Parkview Fresh Market',
    storeAddress: '14 Market Street, Parkview',
    storeLat: '-26.206',
    storeLng: '28.052',
    detailsCount: 3,
    paymentMethod: 'cash_on_delivery',
    originalDeliveryCharge: 35,
    dmTips: 7.5,
    createdAt: '2026-12-04 09:26:00',
    orderStatus: 'delivered',
    deliveryAddress: DeliveryAddress(address: '42 Greenway Road, Greenside'));
final parcel = OrderModel(
    id: 10471,
    orderType: 'parcel',
    parcelCategory: ParcelCategory(name: 'Documents'),
    createdAt: '2026-12-03 14:20:00',
    orderStatus: 'canceled');
void main() {
  const output = String.fromEnvironment('DRIVER_SHOTS');
  const phase = String.fromEnvironment('DRIVER_PHASE', defaultValue: 'after');
  bool fontsLoaded = false;
  for (final page in ['requests', 'trips', 'payouts', 'earnings']) {
    testWidgets('driver $page stays readable', (tester) async {
      final size = double.parse(
          const String.fromEnvironment('DRIVER_WIDTH', defaultValue: '320'));
      final scale = double.parse(
          const String.fromEnvironment('DRIVER_SCALE', defaultValue: '1.5'));
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(size, 820);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(Get.reset);
      Get.testMode = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (call) async => Directory.systemTemp.path,
      );
      Get.put<SplashController>(_Splash());
      Get.put<ProfileController>(_Profile());
      Get.put(AuthController(authServiceInterface: _Auth()));
      Get.put(AddressController(addressServiceInterface: _Address()));
      Get.put(OrderController(orderServiceInterface: _Orders()));
      Get.put(DisbursementController(disbursementServiceInterface: _Payouts()));
      final english = Map<String, String>.from(
          jsonDecode(File('assets/language/en.json').readAsStringSync()));
      Get.addTranslations({'en_US': english});
      if (!fontsLoaded) {
        await tester.runAsync(() async {
          fontsLoaded = true;
          for (final entry in {
            'Roboto': 'Roboto-Regular.ttf',
            'MaterialIcons': 'MaterialIcons-Regular.otf'
          }.entries) {
            final loader = FontLoader(entry.key)
              ..addFont(rootBundle.load(entry.key == 'Roboto'
                  ? 'assets/font/${entry.value}'
                  : 'fonts/${entry.value}'));
            await loader.load();
          }
        });
      }
      final boundary = GlobalKey();
      final home = page == 'payouts'
          ? const DisbursementScreen()
          : Scaffold(
              appBar: AppBar(
                  title: Builder(
                      builder: (_) => Text((page == 'requests'
                              ? 'delivery_requests'
                              : page == 'earnings'
                                  ? 'earnings'
                                  : 'trip_history')
                          .tr))),
              body: ListView(
                  padding: const EdgeInsets.all(12),
                  children: page == 'earnings'
                      ? [
                          const EarningWidget(
                              balance: 2430.75,
                              today: 280.5,
                              week: 1094.25,
                              month: 2430.75)
                        ]
                      : page == 'requests'
                          ? [
                              OrderRequestWidget(
                                  orderModel: sample, index: 0, onTap: () {})
                            ]
                          : [
                              HistoryOrderWidget(
                                  orderModel: sample,
                                  isRunning: false,
                                  index: 0),
                              HistoryOrderWidget(
                                  orderModel: parcel,
                                  isRunning: false,
                                  index: 1)
                            ]));
      await tester.pumpWidget(RepaintBoundary(
          key: boundary,
          child: GetMaterialApp(
              debugShowCheckedModeBanner: false,
              theme: light,
              locale: const Locale('en', 'US'),
              builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!),
              home: home)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      if (phase == 'before') {
        tester.takeException();
      } else {
        expect(tester.takeException(), isNull);
      }
      expect(
          find.text(page == 'payouts'
              ? 'R 480.00'
              : page == 'earnings'
                  ? 'R 1,094.25'
                  : 'Parkview Fresh Market'),
          findsWidgets);
      if (output.isNotEmpty) {
        await tester.runAsync(() async {
          final image = await (boundary.currentContext!.findRenderObject()
                  as RenderRepaintBoundary)
              .toImage(pixelRatio: 1.5);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File('$output/driver-$phase-$page-${size.toInt()}.png');
          await file.writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }
      if (phase != 'before' && page == 'requests') {
        expect(find.text('Accept'), findsOneWidget);
        expect(find.text('Ignore'), findsOneWidget);
        for (final label in ['Accept', 'Ignore']) {
          final button = find.text(label);
          await tester.dragUntilVisible(button.hitTestable(),
              find.byType(ListView), const Offset(0, -130));
          await tester.pumpAndSettle();
          await tester.tap(button.hitTestable());
          await tester.pumpAndSettle();
          expect(find.text('No'), findsOneWidget);
          await tester.tap(find.text('No'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
      if (phase != 'before' && page == 'payouts') {
        final method = find.text('Bank transfer').first;
        await tester.ensureVisible(method);
        await tester.tap(method);
        await tester.pumpAndSettle();
        expect(find.text('Payment Information'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
}
