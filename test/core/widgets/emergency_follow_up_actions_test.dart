import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guvenlik_app/core/services/contact_service.dart';
import 'package:guvenlik_app/core/services/help_message_builder.dart';
import 'package:guvenlik_app/core/widgets/emergency_follow_up_actions.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TrLoader extends AssetLoader {
  const _TrLoader();
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(File('assets/translations/tr-TR.json').readAsStringSync())
          as Map<String, dynamic>;
}

class _FakeInputs implements HelpMessageInputs {
  _FakeInputs({this.silent, this.prompted, this.battery});

  final HelpMessageLocation? silent;
  final HelpMessageLocation? prompted;
  final int? battery;
  final calls = <bool>[];

  @override
  Future<HelpMessageLocation?> location({required bool mayPrompt}) async {
    calls.add(mayPrompt);
    return mayPrompt ? prompted : silent;
  }

  @override
  Future<int?> batteryPercent() async => battery;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
  });

  final now = DateTime(2026, 12, 13, 14, 30);

  Future<void> pump(
    WidgetTester tester, {
    required HelpMessageInputs inputs,
    String phone = '+905551112233',
    List<EmergencyContact> contacts = const [],
    ComposerOpener? composer,
    Future<bool> Function(String)? dialer,
    Future<bool> Function()? emergencyDialer,
  }) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('tr', 'TR')],
        path: 'assets/translations',
        assetLoader: const _TrLoader(),
        startLocale: const Locale('tr', 'TR'),
        fallbackLocale: const Locale('tr', 'TR'),
        child: Builder(
          builder: (context) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: Scaffold(
              body: SingleChildScrollView(
                child: EmergencyFollowUpActions(
                  primaryName: 'Ayşe',
                  primaryPhone: phone,
                  inputs: inputs,
                  contactsLoader: () async => contacts,
                  composerOpener: composer ?? (_, _) async => true,
                  dialerOpener: dialer ?? (_) async => true,
                  emergencyDialerOpener: emergencyDialer ?? () async => true,
                  clock: () => now,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'send uses the early fix and opens the composer for the primary',
    (tester) async {
      final inputs = _FakeInputs(
        silent: HelpMessageLocation(
          latitude: 41.0082376,
          longitude: 28.9783589,
          measuredAt: DateTime(2026, 12, 13, 14, 29),
        ),
        battery: 40,
      );
      String? number;
      String? body;
      await pump(
        tester,
        inputs: inputs,
        composer: (n, b) async {
          number = n;
          body = b;
          return true;
        },
      );

      await tester.tap(find.byKey(const Key('followup_send_location')));
      await tester.pumpAndSettle();

      expect(number, '+905551112233');
      expect(body, contains('https://maps.google.com/?q=41.00824,28.97836'));
      expect(body, contains('Pilim: %40'));
      // No permission prompt when the early, silent read already had a fix.
      expect(inputs.calls, [false]);
      expect(find.textContaining("Gönder'e basman gerekiyor"), findsOneWidget);
    },
  );

  testWidgets('no early fix: asks for location only after the press', (
    tester,
  ) async {
    final inputs = _FakeInputs(
      prompted: const HelpMessageLocation(latitude: 1, longitude: 2),
    );
    String? body;
    await pump(
      tester,
      inputs: inputs,
      composer: (_, b) async {
        body = b;
        return true;
      },
    );
    expect(inputs.calls, [false]);

    await tester.tap(find.byKey(const Key('followup_send_location')));
    await tester.pumpAndSettle();

    expect(inputs.calls, [false, true]);
    expect(body, contains('q=1.00000,2.00000'));
  });

  testWidgets('no location at all still opens a message that says so', (
    tester,
  ) async {
    String? body;
    await pump(
      tester,
      inputs: _FakeInputs(),
      composer: (_, b) async {
        body = b;
        return true;
      },
    );
    await tester.tap(find.byKey(const Key('followup_send_location')));
    await tester.pumpAndSettle();
    expect(body, contains('Konumumu alamadım.'));
  });

  testWidgets('composer that does not open is reported, not hidden', (
    tester,
  ) async {
    await pump(tester, inputs: _FakeInputs(), composer: (_, _) async => false);
    await tester.tap(find.byKey(const Key('followup_send_location')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Mesaj uygulaması açılamadı'), findsOneWidget);
  });

  testWidgets('other saved contacts can be called or texted, primary is not '
      'repeated and unusable numbers are hidden', (tester) async {
    final called = <String>[];
    final texted = <String>[];
    await pump(
      tester,
      inputs: _FakeInputs(),
      contacts: const [
        EmergencyContact(
          name: 'Ayşe',
          phone: '+90 555 111 22 33',
          isPrimary: true,
        ),
        EmergencyContact(name: 'Mehmet', phone: '05324445566'),
        EmergencyContact(name: 'Bozuk', phone: '112'),
      ],
      dialer: (n) async {
        called.add(n);
        return true;
      },
      composer: (n, _) async {
        texted.add(n);
        return true;
      },
    );

    expect(find.text('Mehmet'), findsOneWidget);
    expect(find.text('Bozuk'), findsNothing);

    await tester.tap(find.byTooltip('Mehmet kişisini ara'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mehmet kişisine konumumu gönder'));
    await tester.pumpAndSettle();

    expect(called, ['05324445566']);
    expect(texted, ['05324445566']);
  });

  testWidgets('112 button only opens the dialer', (tester) async {
    var opened = 0;
    await pump(
      tester,
      inputs: _FakeInputs(),
      emergencyDialer: () async {
        opened++;
        return true;
      },
    );
    await tester.tap(find.byKey(const Key('followup_call_112')));
    await tester.pumpAndSettle();
    expect(opened, 1);
    expect(find.text("112'yi ara"), findsOneWidget);
  });

  testWidgets('a primary number that cannot be called offers no send button', (
    tester,
  ) async {
    await pump(tester, inputs: _FakeInputs(), phone: '');
    expect(find.byKey(const Key('followup_send_location')), findsNothing);
    expect(find.byKey(const Key('followup_call_112')), findsOneWidget);
  });
}
