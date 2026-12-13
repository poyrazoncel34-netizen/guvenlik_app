import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guvenlik_app/core/services/trial_offer.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _price(int micros) => {
  'formatted': micros == 0 ? 'Ücretsiz' : '₺49,99',
  'amountMicros': micros,
  'currencyCode': 'TRY',
};

Map<String, dynamic> _phase(
  String iso,
  String unit,
  int value,
  int micros, {
  int cycles = 1,
}) => {
  'billingPeriod': {'unit': unit, 'value': value, 'iso8601': iso},
  'recurrenceMode': micros == 0 ? 2 : 1,
  'billingCycleCount': cycles,
  'price': _price(micros),
  'offerPaymentMode': micros == 0 ? 'FREE_TRIAL' : null,
};

StoreProduct _product({Map<String, dynamic>? freePhase}) {
  final full = _phase('P1M', 'MONTH', 1, 49990000);
  return StoreProduct.fromJson({
    'identifier': 'korubeni_pro_monthly',
    'description': '',
    'title': 'Pro',
    'price': 49.99,
    'priceString': '₺49,99',
    'currencyCode': 'TRY',
    'defaultOption': {
      'id': freePhase == null ? 'monthly' : 'monthly:trial',
      'storeProductId': 'korubeni_pro_monthly:monthly',
      'productId': 'korubeni_pro_monthly',
      'pricingPhases': [?freePhase, full],
      'tags': <String>[],
      'isBasePlan': freePhase == null,
      'billingPeriod': {'unit': 'MONTH', 'value': 1, 'iso8601': 'P1M'},
      'isPrepaid': false,
      'fullPricePhase': full,
      'freePhase': freePhase,
      'introPhase': null,
    },
  });
}

class _TrLoader extends AssetLoader {
  const _TrLoader();
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(File('assets/translations/tr-TR.json').readAsStringSync())
          as Map<String, dynamic>;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('no free phase means no trial line', () {
    expect(TrialOffer.fromProduct(_product()), isNull);
  });

  test('a one-week free phase reads as 7 days', () {
    final trial = TrialOffer.fromProduct(
      _product(freePhase: _phase('P1W', 'WEEK', 1, 0)),
    )!;
    expect(trial.count, 7);
    expect(trial.unit, PeriodUnit.day);
  });

  test('a 7-day free phase stays 7 days, cycles multiply', () {
    expect(
      TrialOffer.fromProduct(
        _product(freePhase: _phase('P7D', 'DAY', 7, 0)),
      )!.count,
      7,
    );
    expect(
      TrialOffer.fromProduct(
        _product(freePhase: _phase('P1M', 'MONTH', 1, 0, cycles: 2)),
      )!.count,
      2,
    );
  });

  testWidgets('the disclosure names the length and the automatic charge', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
    late String text;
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
            home: Builder(
              builder: (context) {
                text = TrialOffer.fromProduct(
                  _product(freePhase: _phase('P1W', 'WEEK', 1, 0)),
                )!.disclosureText();
                return Text(text);
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(text, contains('İlk 7 gün ücretsiz'));
    expect(text, contains('otomatik olarak alınır'));
    expect(text, contains('iptal'));
  });
}
