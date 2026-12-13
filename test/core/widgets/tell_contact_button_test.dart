import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guvenlik_app/core/widgets/tell_contact_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TrLoader extends AssetLoader {
  const _TrLoader();
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(File('assets/translations/tr-TR.json').readAsStringSync())
          as Map<String, dynamic>;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
  });

  Future<void> pump(
    WidgetTester tester, {
    String name = 'Ayşe',
    String phone = '0555 111 22 33',
    required Future<bool> Function(String, String) opener,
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
              body: TellContactButton(
                contactName: name,
                contactPhone: phone,
                composerOpener: opener,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('opens the composer for that contact with the ready text', (
    tester,
  ) async {
    final calls = <List<String>>[];
    await pump(
      tester,
      opener: (n, b) async {
        calls.add([n, b]);
        return true;
      },
    );
    expect(find.text('Ayşe kişisine haber ver'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tell_contact_button')));
    await tester.pumpAndSettle();
    expect(calls, hasLength(1));
    expect(calls.single.first, '0555 111 22 33');
    expect(calls.single.last, contains('acil durum kişim'));
    expect(calls.single.last, contains('112'));
    expect(
      find.text(
        "Mesaj uygulaması Ayşe için hazır açıldı. Gitmesi için orada "
        "Gönder'e basman gerekiyor.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('nothing is sent until the user taps', (tester) async {
    var calls = 0;
    await pump(
      tester,
      opener: (_, _) async {
        calls++;
        return true;
      },
    );
    expect(calls, 0);
  });

  testWidgets('says so when the messaging app cannot open', (tester) async {
    await pump(tester, opener: (_, _) async => false);
    await tester.tap(find.byKey(const Key('tell_contact_button')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Mesaj uygulaması açılamadı. Kişine kendin haber verebilirsin.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('hidden when the number cannot be messaged', (tester) async {
    await pump(tester, phone: '12', opener: (_, _) async => true);
    expect(find.byKey(const Key('tell_contact_button')), findsNothing);
  });

  testWidgets('falls back to a generic name when none is saved', (
    tester,
  ) async {
    await pump(tester, name: '  ', opener: (_, _) async => true);
    expect(find.text('Kişine haber ver'), findsOneWidget);
  });
}
