import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:guvenlik_app/core/constants/app_constants.dart';
import 'package:guvenlik_app/core/services/android_intent_service.dart';

/// The "112'yi ara" button: one tap to the dialer with 112 typed in, the user
/// presses call. These pin the two halves of that promise: it is reachable,
/// and it never becomes an automatic target.
void main() {
  test('the number is 112 and is not a valid personal contact number', () {
    expect(AppConstants.emergencyServicesNumber, '112');
    // The contact path must keep rejecting short codes.
    expect(
      AndroidIntentService.normalizedCallableOrNull(
        AppConstants.emergencyServicesNumber,
      ),
      isNull,
    );
  });

  test('opens the dialer (tel:), never places a call itself', () {
    final source = File(
      'lib/core/services/android_intent_service.dart',
    ).readAsStringSync();
    final start = source.indexOf('openEmergencyServicesDialer()');
    expect(start, isNot(-1));
    final body = source.substring(start, source.indexOf('\n  }\n', start));
    expect(body, contains("scheme: 'tel'"));
    expect(body, contains('AppConstants.emergencyServicesNumber'));
    expect(body, isNot(contains('ACTION_CALL')));
    expect(body, isNot(contains('placeCall')));
  });

  test('no automatic emergency flow targets the 112 constant', () {
    for (final path in [
      'lib/screens/countdown_screen.dart',
      'lib/core/services/check_in_service.dart',
      'lib/core/services/emergency_dispatch_pipeline.dart',
      'lib/core/services/emergency_platform_service.dart',
      'lib/core/services/contact_service.dart',
    ]) {
      final source = File(path).readAsStringSync();
      expect(
        source.contains('emergencyServicesNumber') ||
            source.contains('openEmergencyServicesDialer'),
        isFalse,
        reason: '$path must not dial or target 112',
      );
    }
  });

  test('every screen that shows the button shows it as a user tap', () {
    for (final path in [
      'lib/core/widgets/emergency_follow_up_actions.dart',
      'lib/screens/home_page.dart',
    ]) {
      final source = File(path).readAsStringSync();
      expect(source, contains('openEmergencyServicesDialer'), reason: path);
      expect(source, contains('onPressed'), reason: path);
    }
  });
}
