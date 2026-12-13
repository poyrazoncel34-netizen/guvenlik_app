import 'package:flutter_test/flutter_test.dart';
import 'package:guvenlik_app/core/services/contact_message_service.dart';

void main() {
  group('mapsLink', () {
    test('uses a dot and five decimals whatever the locale', () {
      expect(
        ContactMessageService.mapsLink(41.0082376, 28.9783589),
        'https://maps.google.com/?q=41.00824,28.97836',
      );
    });

    test('keeps the sign of southern and western coordinates', () {
      expect(
        ContactMessageService.mapsLink(-33.8688, -151.2093),
        'https://maps.google.com/?q=-33.86880,-151.20930',
      );
    });

    test('rejects coordinates no phone can report', () {
      expect(() => ContactMessageService.mapsLink(91, 0), throwsArgumentError);
      expect(() => ContactMessageService.mapsLink(0, 181), throwsArgumentError);
      expect(
        () => ContactMessageService.mapsLink(double.nan, 0),
        throwsArgumentError,
      );
    });
  });

  group('composerUri', () {
    test('one recipient, body percent-encoded (no + for spaces)', () {
      final uri = ContactMessageService.composerUri(
        '+90 555 111 22 33',
        'ACİL: beni ara & gel?\nKonum: https://maps.google.com/?q=1.00000,2.00000',
      )!;
      expect(uri.scheme, 'sms');
      expect(uri.path, '+905551112233');
      final raw = uri.toString();
      expect(raw, isNot(contains('+beni')));
      expect(raw, contains('%20'));
      expect(raw, contains('%26')); // the & cannot end the body early
      expect(
        uri.queryParameters['body'],
        'ACİL: beni ara & gel?\nKonum: https://maps.google.com/?q=1.00000,2.00000',
      );
    });

    test('refuses what the dialer refuses: short codes, URIs, commands', () {
      for (final bad in [
        '112',
        '',
        'sms:5551112233',
        '*21*5551112233#',
        '5551112233,1',
        'tel:+905551112233',
        '+90 555 111 22 33;+9055',
      ]) {
        expect(
          ContactMessageService.composerUri(bad, 'x'),
          isNull,
          reason: bad,
        );
      }
    });
  });

  test('joinLines drops empty lines and keeps order', () {
    expect(
      ContactMessageService.joinLines(['a', null, '  ', ' b ', 'c']),
      'a\nb\nc',
    );
  });

  group('openComposer', () {
    test('hands the composer address to the launcher', () async {
      Uri? launched;
      final ok = await ContactMessageService.openComposer(
        '05551112233',
        'merhaba',
        launcher: (uri) async {
          launched = uri;
          return true;
        },
      );
      expect(ok, isTrue);
      expect(launched.toString(), 'sms:05551112233?body=merhaba');
    });

    test('never launches for a number that cannot be called', () async {
      var calls = 0;
      final ok = await ContactMessageService.openComposer(
        '112',
        'x',
        launcher: (_) async {
          calls++;
          return true;
        },
      );
      expect(ok, isFalse);
      expect(calls, 0);
    });

    test('a launcher that throws reports false instead of crashing', () async {
      final ok = await ContactMessageService.openComposer(
        '05551112233',
        'x',
        launcher: (_) => throw Exception('no activity'),
      );
      expect(ok, isFalse);
    });
  });
}
