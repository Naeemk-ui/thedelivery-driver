import 'package:firebase_core/firebase_core.dart';
// The FlutterFire platform package supplies the supported native test doubles.
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart_delivery/helper/registration_analytics.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = BasicMessageChannel<Object?>(
    'dev.flutter.pigeon.firebase_analytics_platform_interface.FirebaseAnalyticsHostApi.logEvent',
    StandardMessageCodec(),
  );

  setUpAll(() async {
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });

  tearDown(() {
    binding.defaultBinaryMessenger.setMockDecodedMessageHandler(channel, null);
  });

  test('reports one signup with only the registration method', () async {
    final messages = <Object?>[];
    binding.defaultBinaryMessenger.setMockDecodedMessageHandler(channel,
        (value) async {
      messages.add(value);
      return <Object?>[null];
    });

    await logSuccessfulRegistration();

    expect(messages, [
      [
        {
          'eventName': 'sign_up',
          'parameters': {'method': 'driver'}
        },
      ],
    ]);
  });

  test('a Firebase error does not interrupt a successful registration',
      () async {
    binding.defaultBinaryMessenger.setMockDecodedMessageHandler(channel,
        (value) async {
      return <Object?>['unavailable', 'Fixture offline', null];
    });

    await expectLater(logSuccessfulRegistration(), completes);
  });
}
