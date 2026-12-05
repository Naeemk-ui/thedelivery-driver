import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

Future<void> logSuccessfulRegistration() async {
  if (kIsWeb) return;
  try {
    await FirebaseAnalytics.instance.logSignUp(signUpMethod: 'driver');
  } catch (error) {
    if (kDebugMode) {
      debugPrint('Registration analytics unavailable: ${error.runtimeType}');
    }
  }
}
