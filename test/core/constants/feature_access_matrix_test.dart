import 'package:flutter_test/flutter_test.dart';
import 'package:guvenlik_app/core/constants/feature_access_matrix.dart';

void main() {
  group('FeatureAccessMatrix', () {
    // Owner's product decision (2026-12-12): the SOS call is free for
    // everyone. Reverting that commit restores the old Pro-only pin.
    test('panic SOS is free for everyone', () {
      expect(FeatureAccessMatrix.isFreeFeature(PremiumFeature.panic), isTrue);
      expect(FeatureAccessMatrix.isProFeature(PremiumFeature.panic), isFalse);
      expect(
        FeatureAccessMatrix.proBenefitKeys,
        isNot(contains('subscription_value_panic')),
        reason: 'the paywall must not sell a feature everyone already has',
      );
    });

    test('paywall benefit keys do not sell free contact or siren features', () {
      expect(
        FeatureAccessMatrix.proBenefitKeys,
        isNot(contains('subscription_value_contacts')),
      );
      expect(
        FeatureAccessMatrix.proBenefitKeys.join('\n').toLowerCase(),
        isNot(contains('siren')),
      );
    });
  });
}
