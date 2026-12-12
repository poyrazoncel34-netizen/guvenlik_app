import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:guvenlik_app/core/services/funnel_metrics_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  FunnelMetricsService at(DateTime day) =>
      FunnelMetricsService(clock: () => day);

  test('records the first day and counts every occurrence', () async {
    await at(DateTime(2026, 12, 12, 23, 59)).record(FunnelStep.paywallViewed);
    await at(DateTime(2026, 12, 14, 8)).record(FunnelStep.paywallViewed);

    final snapshot = await FunnelMetricsService().snapshot();
    expect(snapshot, <String, Object?>{
      'paywall_viewed': <String, Object?>{'first': '2026-12-12', 'count': 2},
    });
  });

  test('recordOnce keeps the first occurrence only', () async {
    final service = at(DateTime(2026, 1, 2));
    await service.recordOnce(FunnelStep.firstOpen);
    await service.recordOnce(FunnelStep.firstOpen);

    final snapshot = await service.snapshot();
    expect(snapshot['first_open'], <String, Object?>{
      'first': '2026-01-02',
      'count': 1,
    });
  });

  test('the snapshot follows funnel order and skips unreached steps', () async {
    final service = at(DateTime(2026, 12, 12));
    await service.record(FunnelStep.purchaseCompleted);
    await service.record(FunnelStep.firstOpen);

    expect((await service.snapshot()).keys, <String>[
      'first_open',
      'purchase_completed',
    ]);
  });

  test('a corrupt record is replaced, never thrown', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      FunnelMetricsService.prefKey: '{not json',
    });
    final service = at(DateTime(2026, 12, 12));

    expect(await service.snapshot(), isEmpty);
    await service.record(FunnelStep.onboardingCompleted);
    expect(
      (await service.snapshot())['onboarding_completed'],
      <String, Object?>{'first': '2026-12-12', 'count': 1},
    );
  });

  test('a failing preference store never breaks the caller', () async {
    final service = FunnelMetricsService(
      preferencesLoader: () async => throw StateError('store down'),
    );

    await service.record(FunnelStep.purchaseStarted);
    await service.recordOnce(FunnelStep.firstOpen);
    expect(await service.snapshot(), isEmpty);
  });

  test('stores day-precision dates and counts only', () async {
    await at(
      DateTime(2026, 12, 12, 21, 37, 5),
    ).record(FunnelStep.rehearsalCompleted);
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(FunnelMetricsService.prefKey)!;
    final entry =
        (jsonDecode(raw) as Map<String, dynamic>)['rehearsal_completed']
            as Map<String, dynamic>;

    expect(entry.keys.toSet(), <String>{'first', 'count'});
    expect(raw, isNot(contains('21:37')));
  });

  // Contract: the counters never leave the device. The service must not
  // import any network, analytics or platform-channel API.
  test('the service has no way to send anything off the device', () {
    final source = File(
      'lib/core/services/funnel_metrics_service.dart',
    ).readAsStringSync();
    for (final forbidden in <String>[
      'package:http',
      'dart:io',
      'HttpClient',
      'MethodChannel',
      'purchases_flutter',
      'firebase',
    ]) {
      expect(source, isNot(contains(forbidden)), reason: forbidden);
    }
  });

  test('every funnel step is wired to a real call site', () {
    final wiring = <FunnelStep, String>{
      FunnelStep.firstOpen: 'lib/main.dart',
      FunnelStep.onboardingCompleted: 'lib/screens/onboarding_screen.dart',
      FunnelStep.rehearsalCompleted:
          'lib/core/services/rehearsal_record_service.dart',
      FunnelStep.paywallViewed: 'lib/screens/subscription/paywall_screen.dart',
      FunnelStep.purchaseStarted:
          'lib/presentation/providers/subscription_provider.dart',
      FunnelStep.purchaseCompleted:
          'lib/presentation/providers/subscription_provider.dart',
    };
    expect(wiring.keys.toSet(), FunnelStep.values.toSet());
    for (final MapEntry(key: step, value: path) in wiring.entries) {
      expect(
        File(path).readAsStringSync(),
        contains('FunnelStep.${step.name}'),
        reason: '$step is never recorded in $path',
      );
    }
  });
}
