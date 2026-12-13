import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:guvenlik_app/core/services/location_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:guvenlik_app/core/services/help_message_builder.dart';

/// Real translations, so the test fails if a key is missing or renamed.
HelpMessageTranslate _translator(String file) {
  final map =
      jsonDecode(File('assets/translations/$file').readAsStringSync())
          as Map<String, dynamic>;
  return (key, args) {
    final template = map[key];
    if (template is! String) throw StateError('missing key $key in $file');
    var out = template;
    args.forEach((name, value) => out = out.replaceAll('{$name}', value));
    return out;
  };
}

void main() {
  final tr = _translator('tr-TR.json');
  final now = DateTime(2026, 12, 13, 14, 30);

  test('fresh fix: intro, timed link, battery, 112 line', () {
    final text = HelpMessageBuilder.build(
      tr: tr,
      now: now,
      location: HelpMessageLocation(
        latitude: 41.0082376,
        longitude: 28.9783589,
        measuredAt: DateTime(2026, 12, 13, 14, 29),
      ),
      batteryPercent: 23,
    );
    expect(
      text,
      'ACİL: Yardıma ihtiyacım var, lütfen beni hemen ara.\n'
      'Konumum (14:29): https://maps.google.com/?q=41.00824,28.97836\n'
      'Pilim: %23\n'
      "Bana ulaşamazsan 112'yi ara.",
    );
  });

  test('a last-known fix is never presented as current', () {
    final text = HelpMessageBuilder.build(
      tr: tr,
      now: now,
      location: HelpMessageLocation(
        latitude: 41,
        longitude: 29,
        measuredAt: DateTime(2026, 12, 13, 14, 25),
        isCurrent: false,
      ),
    );
    expect(text, contains('Son bilinen konumum (14:25)'));
  });

  test('an old timestamp is labelled last known even if flagged current', () {
    final text = HelpMessageBuilder.build(
      tr: tr,
      now: now,
      location: HelpMessageLocation(
        latitude: 41,
        longitude: 29,
        measuredAt: DateTime(2026, 12, 12, 9, 5),
      ),
    );
    expect(text, contains('Son bilinen konumum (12.12 09:05)'));
  });

  test('no fix: says so instead of inventing a place', () {
    final text = HelpMessageBuilder.build(tr: tr, now: now);
    expect(text, contains('Konumumu alamadım.'));
    expect(text, isNot(contains('maps.google.com')));
    expect(text, isNot(contains('Pilim')));
  });

  test('impossible coordinates fall back to "could not get"', () {
    final text = HelpMessageBuilder.build(
      tr: tr,
      now: now,
      location: const HelpMessageLocation(latitude: 200, longitude: 0),
    );
    expect(text, contains('Konumumu alamadım.'));
  });

  test('out-of-range battery is left out', () {
    for (final level in [-1, 101]) {
      final text = HelpMessageBuilder.build(
        tr: tr,
        now: now,
        batteryPercent: level,
      );
      expect(text, isNot(contains('Pilim')));
    }
  });

  test('untimed fix still carries the link', () {
    final text = HelpMessageBuilder.build(
      tr: tr,
      now: now,
      location: const HelpMessageLocation(latitude: 1, longitude: 2),
    );
    expect(
      text,
      contains('Konumum: https://maps.google.com/?q=1.00000,2.00000'),
    );
  });

  test('English wording exists for every line', () {
    final en = _translator('en-US.json');
    final text = HelpMessageBuilder.build(
      tr: en,
      now: now,
      location: HelpMessageLocation(
        latitude: 1,
        longitude: 2,
        measuredAt: DateTime(2026, 12, 13, 14, 29),
      ),
      batteryPercent: 50,
    );
    expect(text, contains('URGENT'));
    expect(text, contains('Battery: 50%'));
  });

  test('the message never carries the word the Play SMS gate forbids', () {
    final text = HelpMessageBuilder.build(tr: tr, now: now);
    expect(text, isNot(contains('SMS')));
  });

  group('HelpMessageInputs location consent', () {
    test('without the in-app location consent no position is read', () async {
      final service = _CountingLocationService();
      final inputs = HelpMessageInputs(
        locationService: service,
        locationConsent: () => false,
      );
      expect(await inputs.location(mayPrompt: false), isNull);
      expect(await inputs.location(mayPrompt: true), isNull);
      expect(service.permissionChecks, 0);
      expect(service.reads, 0);
    });

    test(
      'with consent the silent read still needs the OS permission',
      () async {
        final service = _CountingLocationService(
          permission: LocationPermission.denied,
        );
        final inputs = HelpMessageInputs(
          locationService: service,
          locationConsent: () => true,
        );
        expect(await inputs.location(mayPrompt: false), isNull);
        expect(service.permissionChecks, 1);
        expect(service.reads, 0);
      },
    );
  });
}

class _CountingLocationService extends LocationService {
  _CountingLocationService({this.permission = LocationPermission.whileInUse})
    : super.forTesting();

  final LocationPermission permission;
  int permissionChecks = 0;
  int reads = 0;

  @override
  Future<LocationPermission> checkPermission() async {
    permissionChecks++;
    return permission;
  }

  @override
  Future<LocationResult> getCurrentLocation({bool highAccuracy = true}) {
    reads++;
    throw StateError('must not read a position in this test');
  }
}
